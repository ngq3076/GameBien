extends CanvasLayer
## Hộp đen: nhớ những việc vừa làm và những lỗi vừa gặp. Game trục trặc thì mời người chơi bấm F8,
## cả bản báo lỗi nằm sẵn trong bộ nhớ tạm, dán vào tin nhắn là gửi được.
##
## Chỉ ghi chuyện trong game. Không ghi tên máy, đường dẫn hay bất cứ thứ gì của người chơi, và không tự gửi đi đâu.

const KEPT := 30
const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")

var _did: Array[String] = []
var _ears := Ears.new()
var _note := Label.new()
var _told: int = 0
var _was: Node


class Ears extends Logger:
	var heard: Array[String] = []

	# Có thể được gọi từ luồng khác, nên chỉ cất chữ rồi thôi
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, kind: int, _traces: Array[ScriptBacktrace]) -> void:
		if kind != ERROR_TYPE_WARNING and heard.size() < KEPT:
			heard.append("%s (%s:%d %s)" % [rationale if rationale != "" else code, file.get_file(), line, function])


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	OS.add_logger(_ears)
	_note.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_note.offset_bottom = -4.0
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.add_theme_font_override("font", PLAIN)
	_note.add_theme_font_size_override("font_size", 14)
	_note.add_theme_color_override("font_color", Water.GOLD)
	_note.add_theme_color_override("font_outline_color", Color(0.0, 0.03, 0.05))
	_note.add_theme_constant_override("outline_size", 8)
	_note.visible = false
	add_child(_note)


func _exit_tree() -> void:
	OS.remove_logger(_ears)


func _process(_delta: float) -> void:
	var here := get_tree().current_scene
	if here != _was and here != null:
		_was = here
		_write("tới " + here.scene_file_path.get_file().get_basename())
	if _ears.heard.size() > _told:
		_told = _ears.heard.size()
		_say("fault")


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var over := get_viewport().gui_get_hovered_control()
		_write("bấm \"%s\"" % over.text.get_slice("\n", 0) if over is Button else "bấm %s" % Vector2i(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F8:
			DisplayServer.clipboard_set(report())
			_say("copied")
			get_viewport().set_input_as_handled()
		else:
			_write("phím " + OS.get_keycode_string(event.keycode))


func _write(what: String) -> void:
	_did.append("%.1f %s" % [Time.get_ticks_msec() / 1000.0, what])
	if _did.size() > KEPT:
		_did.pop_front()


func _say(key: String) -> void:
	_note.text = Words.of("black_box", key)
	_note.visible = true
	get_tree().create_timer(12.0, true, false, true).timeout.connect(func() -> void: _note.visible = false)


## Cả bản báo lỗi, viết cho người đọc.
func report() -> String:
	var lines: Array[String] = ["Báo lỗi The Abyss, bản %s, tiếng %s" % [version(), Tongue.now()], "Đang ở: " + _where(),
		"Máy: %s, %s, cửa sổ %s, %d hình/giây" % [OS.get_name(), RenderingServer.get_video_adapter_name(), get_window().size, roundi(Lens.pace.rate())]]
	lines.append("Lỗi: " + ("không có" if _ears.heard.is_empty() else ""))
	lines.append_array(_ears.heard)
	lines.append("Vừa làm:")
	lines.append_array(_did)
	return "\n".join(lines)


func _where() -> String:
	var here := get_tree().current_scene
	if here == null:
		return "đang đổi màn"
	var words := here.scene_file_path.get_file().get_basename()
	if here is TripScreen and here.state != null:
		var state: RunState = here.state
		words += " %s, mùa %d, nhóm %s" % [here.level if here.level != "" else here.body, state.season, state.groups.map(func(one: Dictionary) -> String: return "%s %s %d con" % [one.at, one.kin, one.size])]
	elif here is FirstMinutes:
		words += ", mùa %d, %s, %d con" % [here.state.season, here.state.group_at, here.state.group_size]
	elif here is BattleScreen and here.state != null:
		words += "%s, seed %d, nhịp %d, lệnh %s" % [" tập" if BattleScreen.drill else "", here.seed_, here.state.beat, here._orders]
	return words


func version() -> String:
	return ProjectSettings.get_setting("application/config/version", "?")
