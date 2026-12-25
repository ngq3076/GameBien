class_name Hud
extends CanvasLayer
## Chữ trên màn hình. Đàn nói bằng chữ mềm ở giữa, máy ghi bằng chữ đều nét ở góc.

signal chosen(key: String)

const VOICE := preload("res://art/fonts/Literata-Italic.ttf")
const MACHINE := preload("res://art/fonts/JetBrainsMono.ttf")
const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")

var cells: int = 1
var food: int = 0
var season: int = 0
var shown: float = 0.0
## Việc lớn phải làm, luôn nằm ở giữa mép trên. Rỗng là không hiện.
var objective: String = "":
	set(value):
		objective = value
		_goal.text = value
		_goal_box.reset_size()
## Chỗ của tổ trên màn hình. Nằm ngoài màn hình thì có mũi tên ở mép chỉ về đó. INF là không chỉ.
var nest_at: Vector2 = Vector2.INF
var nest_name: String = ""
var big_text: bool = false:
	set(value):
		big_text = value
		var k := 1.4 if value else 1.0
		_voice.add_theme_font_size_override("font_size", int(30 * k))
		_log.add_theme_font_size_override("font_size", int(15 * k))
		_hint.add_theme_font_size_override("font_size", int(19 * k))
		_line.add_theme_font_size_override("font_size", int(22 * k))
		_goal.add_theme_font_size_override("font_size", int(18 * k))
var _voice := Label.new()
var _log := Label.new()
var _hint := Label.new()
var _line := Label.new()
var _goal := Label.new()
var _goal_box := PanelContainer.new()
var _panel := PanelContainer.new()
var _task: String = ""
var _tip: String = ""
var _marks := Control.new()
var _voice_tween: Tween
var _log_tween: Tween
var _panel_on: bool = false
var _opening: VBoxContainer
var _ending: VBoxContainer
var _clock: float = 0.0


func _ready() -> void:
	layer = 60
	_style(_voice, VOICE, 30, Color(0.90, 0.97, 0.98))
	_style(_log, MACHINE, 15, Color(0.60, 0.80, 0.76))
	_voice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_voice, Control.PRESET_CENTER_BOTTOM, Vector2(900, 50), Vector2(-450, -222))
	_place(_log, Control.PRESET_BOTTOM_LEFT, Vector2(760, 26), Vector2(36, -190))
	_add_panel()
	_add_goal()
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


## Khung lời dẫn ở đáy màn hình: dòng trên là lời, dòng dưới là việc cần làm ngay.
func _add_panel() -> void:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.01, 0.05, 0.075, 0.80)
	skin.set_corner_radius_all(12)
	skin.set_content_margin_all(14)
	skin.content_margin_left = 26
	skin.content_margin_right = 26
	_panel.add_theme_stylebox_override("panel", skin)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_bottom = -26.0
	_panel.offset_top = -26.0
	_panel.modulate.a = 0.0
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 6)
	_style(_line, PLAIN, 22, Color(0.95, 0.98, 1.0))
	_style(_hint, PLAIN, 19, Water.PALE)
	for label: Label in [_line, _hint]:
		label.modulate.a = 1.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 740.0
		box.add_child(label)
	_panel.add_child(box)
	add_child(_panel)


func _add_goal() -> void:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.01, 0.05, 0.075, 0.72)
	skin.set_corner_radius_all(10)
	skin.set_content_margin_all(8)
	skin.content_margin_left = 20
	skin.content_margin_right = 20
	_goal_box.add_theme_stylebox_override("panel", skin)
	_goal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_goal_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_goal_box.offset_top = 16.0
	_goal_box.modulate.a = 0.0
	_style(_goal, PLAIN, 18, Water.GOLD.lightened(0.35))
	_goal.modulate.a = 1.0
	_goal_box.add_child(_goal)
	add_child(_goal_box)


## Dưới đáy có hàng nút thì nâng khung lời dẫn lên cho khỏi che, và nới ngang ra cho nó thấp lại.
func make_room_below(by: float, wide: float) -> void:
	_line.custom_minimum_size.x = wide
	_hint.custom_minimum_size.x = wide
	_panel.offset_bottom = -by
	_panel.offset_top = -by


## Bên trái có bảng các nhóm thì dời dòng mục tiêu sang phải một chút.
func make_room_left(by: float) -> void:
	_goal_box.offset_left = by
	_goal_box.offset_right = by


func _style(label: Label, font: Font, size: int, color: Color) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("shadow_outline_size", 9)
	label.modulate.a = 0.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _place(label: Label, preset: Control.LayoutPreset, size: Vector2, from: Vector2) -> void:
	label.set_anchors_preset(preset)
	add_child(label)
	label.offset_left = from.x
	label.offset_top = from.y
	label.offset_right = from.x + size.x
	label.offset_bottom = from.y + size.y


func say(text: String, hold: float = 2.2) -> void:
	if _voice_tween != null:
		_voice_tween.kill()
	_voice.text = text
	_voice_tween = create_tween()
	_voice_tween.tween_property(_voice, "modulate:a", 1.0, 0.7)
	_voice_tween.tween_interval(hold)
	_voice_tween.tween_property(_voice, "modulate:a", 0.0, 1.1)


func machine(text: String, hold: float = 4.2) -> void:
	if _log_tween != null:
		_log_tween.kill()
	_log.text = text
	_log.visible_ratio = 0.0
	_log.modulate.a = 0.85
	_log_tween = create_tween()
	_log_tween.tween_property(_log, "visible_ratio", 1.0, text.length() / 38.0)
	_log_tween.tween_interval(hold)
	_log_tween.tween_property(_log, "modulate:a", 0.0, 0.9)


## Lời dẫn đường: ở lại tới khi có câu khác thay, để ai đọc chậm cũng kịp. Hai chuỗi rỗng là cất khung đi.
func tell(line: String, task: String) -> void:
	_line.text = line if line != "" else _line.text
	_task = task
	_tip = ""
	_refresh_panel(line != "")


## Chú thích ngắn khi rê vào chỗ không đi được, tạm thay cho dòng việc cần làm.
func hint(text: String) -> void:
	_tip = text
	_refresh_panel(_line.visible and _panel_on)


func _refresh_panel(with_line: bool) -> void:
	var below := _tip if _tip != "" else _task
	_panel_on = with_line or below != ""
	if not _panel_on:
		return
	_line.visible = with_line
	_hint.text = below
	_hint.visible = below != ""
	_panel.reset_size()


func quiet() -> void:
	tell("", "")
	objective = ""
	create_tween().tween_property(self, "shown", 0.0, 0.8)


func _process(delta: float) -> void:
	_clock += delta
	_panel.modulate.a = move_toward(_panel.modulate.a, 1.0 if _panel_on else 0.0, delta * 3.0)
	_goal_box.modulate.a = move_toward(_goal_box.modulate.a, 1.0 if objective != "" else 0.0, delta * 3.0)
	_marks.queue_redraw()


## Góc trên trái: mỗi đốm vàng là một con, đốm xanh nhỏ là đã ăn được một nửa để tách.
func _draw_marks() -> void:
	if objective != "" and nest_at != Vector2.INF:
		_draw_way_home()
	if shown <= 0.0:
		return
	for i in cells:
		var at := Vector2(46.0 + i * 24.0, 44.0)
		_marks.draw_circle(at, 13.0, Color(Water.GOLD, 0.10 * shown), true, -1.0, true)
		_marks.draw_circle(at, 6.0, Color(Water.GOLD, 0.95 * shown), true, -1.0, true)
	for i in food:
		_marks.draw_circle(Vector2(46.0 + cells * 24.0 + i * 16.0, 44.0), 3.6, Color(Water.MINT, 0.9 * shown), true, -1.0, true)
	_marks.draw_string(PLAIN, Vector2(39.0, 78.0), Words.of("screen", "status") % [cells, season], HORIZONTAL_ALIGNMENT_LEFT, -1, 21 if big_text else 16, Color(0.80, 0.92, 0.94, 0.85 * shown))


## Tổ còn ở ngoài màn hình thì mũi tên vàng ở mép chỉ hướng về, kèm tên tổ.
func _draw_way_home() -> void:
	var view := _marks.size
	if Rect2(Vector2.ZERO, view).grow(-30.0).has_point(nest_at):
		return
	var room := Rect2(56.0, 130.0, view.x - 112.0, view.y - 360.0)
	var at := nest_at.clamp(room.position, room.end)
	var way := (nest_at - at).normalized()
	at += way * 5.0 * sin(_clock * 3.0)
	_marks.draw_colored_polygon(PackedVector2Array([at + way * 22.0, at - way * 6.0 + way.orthogonal() * 15.0, at - way * 6.0 - way.orthogonal() * 15.0]), Water.GOLD)
	var size := 24 if big_text else 18
	var wide := PLAIN.get_string_size(nest_name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var words := Vector2(clampf(at.x - wide * 0.5, 12.0, view.x - wide - 12.0), at.y + 46.0)
	_marks.draw_string_outline(PLAIN, words, nest_name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0.0, 0.03, 0.05, 0.85))
	_marks.draw_string(PLAIN, words, nest_name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Water.GOLD)


## Màn mở đầu: tên bản chơi và một dòng mời bấm. Bấm xong thì tan đi.
func opening(name_: String, invite: String, keys: String, choices: Dictionary = {}) -> void:
	_opening = _stack([name_, invite, keys], [60, 20, 14])
	_add_choices(_opening, choices)
	(_opening.get_child(1) as Label).add_theme_color_override("font_color", Water.GOLD)
	create_tween().tween_property(_opening, "modulate:a", 1.0, 0.9)


func close_opening() -> void:
	Buttons.lock(_opening)
	var tween := create_tween()
	tween.tween_property(_opening, "modulate:a", 0.0, 0.7)
	tween.tween_callback(_opening.queue_free)


func _stack(lines: Array, sizes: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 14)
	box.modulate.a = 0.0
	add_child(box)
	for i in lines.size():
		var label := Label.new()
		_style(label, VOICE if i == 0 else PLAIN, sizes[i], Color(0.95, 0.98, 1.0) if i == 0 else Color(0.72, 0.86, 0.88))
		label.modulate.a = 1.0
		label.text = lines[i]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
	return box


## Màn kết. choices là {tên lựa chọn: chữ trên nút}, bấm nút nào thì báo tên đó qua tín hiệu chosen.
func title(lines: Array[String], choices: Dictionary) -> void:
	var box := _stack(lines, [60, 18, 18, 18, 18, 18])
	_ending = box
	_add_choices(box, choices)
	create_tween().tween_property(box, "modulate:a", 1.0, 1.8)


func _add_choices(box: VBoxContainer, choices: Dictionary) -> void:
	for key: String in choices:
		var button := Buttons.make(choices[key])
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(_choose.bind(box, key))
		box.add_child(button)
	Buttons.shield(self)


## Mỗi màn chỉ được chọn một lần. Riêng sách hướng dẫn đọc xong còn quay lại chọn tiếp.
func _choose(box: VBoxContainer, key: String) -> void:
	if key != "book":
		Buttons.lock(box)
	chosen.emit(key)


func clear_title() -> void:
	if is_instance_valid(_ending):
		_ending.queue_free()
