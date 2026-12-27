class_name PauseMenu
extends CanvasLayer
## Tạm dừng và vài lựa chọn. Lựa chọn được nhớ giữa các lần mở game.

signal changed
signal replay
signal left
## Bỏ chuyến nuôi thêm, về bảng đội.
signal gave_up
## Vừa đóng bảng, về lại màn bên dưới.
signal closed

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")
## Phần tự kiểm đổi sang file khác để không đụng vào lựa chọn thật.
static var file_path: String = "user://lua-chon.cfg"
const KEYS: Array[String] = ["guide", "music", "sound", "motion", "big_text", "calm", "edges", "clarity"]
## Nhạc và tiếng động có bốn mức, bấm là xuống một mức, hết thì vòng lại to nhất.
const LEVELS: Array[String] = ["off", "low", "middle", "loud"]

## Đặt trước khi vào cây: đang ở chuyến nuôi thêm thì có thêm nút bỏ chuyến.
var can_quit_trip: bool = false
## Đặt trước khi vào cây: màn vừa tải xong chỉ cần các lựa chọn, chưa có ván nào để tạm dừng.
var only_settings: bool = false
## Màn đi từng mùa thì có thêm nút tốc độ cạnh nút Hướng dẫn, phím V.
var with_tempo: bool = false:
	set(value):
		with_tempo = value
		_tempo.visible = value and _gear.visible
var guide: bool = true
## Từ 0 là tắt tới 3 là to.
var music: int = 3
var sound: int = 3
var motion: bool = true
var big_text: bool = false
## Trận thật cho nhiều thời gian đáp đòn hơn.
var calm: bool = false
## Đẩy chuột ra mép màn hình thì lia bản đồ.
var edges: bool = true
## Mức đồ họa, theo số của Looks. Chữ và nút lúc nào cũng nét.
var clarity: int = Looks.AUTO
var _box := VBoxContainer.new()
var _dim := ColorRect.new()
var _gear := Button.new()
var _help := Button.new()
var _tempo := Button.new()
## Nút tốc độ nằm trong bảng, chỉ có khi mở từ màn vừa tải xong.
var _pace: Button
var _book := HowTo.new()
var _art := GraphicsSheet.new()
var _buttons: Dictionary[String, Button] = {}


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_dim.color = Color(0.008, 0.027, 0.043, 1.0) if only_settings else Color(0.0, 0.02, 0.035, 0.84)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	_box.set_anchors_preset(Control.PRESET_CENTER)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_box.add_theme_constant_override("separation", 7)
	add_child(_box)
	_box.add_child(_line(Words.of("boot", "settings") if only_settings else Words.of("screen", "menu"), 26, Color(0.95, 0.98, 1.0)))
	# Xếp hai cột, một cột thì dài quá màn hình
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 7)
	_box.add_child(grid)
	for key in KEYS:
		_buttons[key] = _button("", _toggle.bind(key), grid, 350.0)
	if only_settings:
		_pace = _button("", change_tempo, _box, 350.0)
	_box.add_child(HSeparator.new())
	if only_settings:
		_button(Words.of("boot", "settings_done"), toggle)
	else:
		_ways_out()
	_corner(_gear, "II", 50.0, 22.0, toggle)
	_corner(_help, Words.of("how_to", "button"), 134.0, 78.0, open_book)
	_corner(_tempo, Tempo.label(), 64.0, 216.0, change_tempo)
	_tempo.tooltip_text = Words.of("screen", "tempo")
	add_child(_book)
	_book.closed.connect(func() -> void: get_tree().paused = _box.visible)
	add_child(_art)
	_art.level = clarity
	_art.parts = Lens.pace.parts.duplicate()
	_art.picked.connect(func() -> void:
		clarity = _art.level
		Lens.pace.parts = _art.parts.duplicate()
		_refresh()
		_save())
	_art.closed.connect(func() -> void:
		_show(true)
		_buttons["clarity"].grab_focus())
	_show(false)
	_refresh()


func _ways_out() -> void:
	_button(Words.of("screen", "resume"), toggle)
	_button(Words.of("how_to", "title"), open_book)
	_button(Words.of("screen", "again"), func() -> void:
		toggle()
		replay.emit())
	if can_quit_trip:
		_button(Words.of("screen", "quit_trip"), func() -> void:
			toggle()
			gave_up.emit())
	_button(Words.of("screen", "home"), func() -> void:
		toggle()
		left.emit())
	_box.add_child(_line(Words.of("screen", "keys"), 14, Color(0.66, 0.80, 0.82)))


## Nút nhỏ ở góc trên bên phải, cách mép phải một khoảng.
func _corner(button: Button, text: String, wide: float, right: float, act: Callable) -> void:
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", PLAIN)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.80, 0.92, 0.94, 0.9))
	button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	add_child(button)
	button.offset_left = -right - wide
	button.offset_top = 14.0
	button.offset_right = -right
	button.offset_bottom = 58.0
	button.pressed.connect(act)


func open_book() -> void:
	get_tree().paused = true
	_book.open()


func change_tempo() -> void:
	Tempo.next()
	_tempo.text = Tempo.label()
	_refresh()
	_save()


func toggle() -> void:
	_show(not _box.visible)
	get_tree().paused = _box.visible
	if _box.visible:
		_buttons["guide"].grab_focus()
	else:
		closed.emit()


## Rời cửa sổ giữa trận thì tự dừng, khỏi bị đánh lúc không nhìn.
func hold() -> void:
	if not _box.visible and not _book.visible and not _art.visible:
		toggle()


func _show(on: bool) -> void:
	_box.visible = on
	_dim.visible = on
	_gear.visible = not on and not only_settings
	_help.visible = not on and not only_settings
	_tempo.visible = with_tempo and not on


func _line(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, act: Callable, into: Container = _box, wide: float = 300.0) -> Button:
	var button := Buttons.make(text, Vector2(wide, 46.0))
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(act)
	into.add_child(button)
	return button


func _toggle(key: String) -> void:
	if key == "clarity":
		_show(false)
		_gear.visible = false
		_help.visible = false
		_tempo.visible = false
		_art.open()
		return
	if get(key) is int:
		set(key, posmod(int(get(key)) - 1, LEVELS.size()))
	else:
		set(key, not get(key))
	_refresh()
	_save()


func _refresh() -> void:
	for key in KEYS:
		_buttons[key].text = "%s: %s" % [Words.of("screen", key), Words.of("graphics", Looks.NAMES[clarity]) if key == "clarity" else Words.of("screen", _state_of(key))]
	if _pace != null:
		_pace.text = "%s: %s" % [Words.of("boot", "settings_tempo"), Tempo.label()]
	Lens.pace.choice = clarity
	changed.emit()


func _state_of(key: String) -> String:
	return LEVELS[get(key)] if get(key) is int else ("on" if get(key) else "off")


func _load() -> void:
	var file := ConfigFile.new()
	if file.load(file_path) == OK:
		for key in KEYS:
			var kept: Variant = file.get_value("lua_chon", key, get(key))
			if get(key) is int and kept is bool:
				# Bản 4.3 trở về trước chỉ có một nút bật tắt chung
				kept = 3 if kept else 0
				music = kept
			set(key, clampi(kept, 0, Looks.CUSTOM if key == "clarity" else 3) if get(key) is int else kept)
		Tempo.level = clampi(int(file.get_value("lua_chon", "tempo", 0)), 0, Tempo.STEPS.size() - 1)
		for part in Looks.PARTS:
			Lens.pace.parts[part] = clampi(int(file.get_value("do_hoa", part, Lens.pace.parts[part])), 0, Looks.PARTS[part] - 1)
	var forced := Lens.forced()
	if forced >= 0:
		clarity = forced


## Trả mọi lựa chọn về lúc mới cài.
static func forget() -> void:
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)


func _save() -> void:
	var file := ConfigFile.new()
	for key in KEYS:
		file.set_value("lua_chon", key, get(key))
	file.set_value("lua_chon", "tempo", Tempo.level)
	for part in Looks.PARTS:
		file.set_value("do_hoa", part, Lens.pace.parts[part])
	file.save(file_path)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _book.visible:
			_book.close()
		elif _art.visible:
			_art.close()
		else:
			toggle()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V and _tempo.visible and not get_tree().paused:
		change_tempo()
		get_viewport().set_input_as_handled()
