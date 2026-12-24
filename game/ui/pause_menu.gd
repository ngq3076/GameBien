class_name PauseMenu
extends CanvasLayer
## Tạm dừng và vài lựa chọn. Lựa chọn được nhớ giữa các lần mở game.

signal changed
signal replay
signal left

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")
const FILE := "user://lua-chon.cfg"
const KEYS: Array[String] = ["guide", "sound", "motion", "big_text", "calm"]

var guide: bool = true
var sound: bool = true
var motion: bool = true
var big_text: bool = false
## Trận thật cho nhiều thời gian đáp đòn hơn.
var calm: bool = false
var _box := VBoxContainer.new()
var _dim := ColorRect.new()
var _gear := Button.new()
var _help := Button.new()
var _book := HowTo.new()
var _buttons: Dictionary[String, Button] = {}


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_dim.color = Color(0.0, 0.02, 0.035, 0.72)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	_box.set_anchors_preset(Control.PRESET_CENTER)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)
	_box.add_child(_line(Words.of("screen", "menu"), 26, Color(0.95, 0.98, 1.0)))
	for key in KEYS:
		_buttons[key] = _button("", _toggle.bind(key))
	_button(Words.of("screen", "resume"), toggle)
	_button(Words.of("how_to", "title"), open_book)
	_button(Words.of("screen", "again"), func() -> void:
		toggle()
		replay.emit())
	_button(Words.of("screen", "home"), func() -> void:
		toggle()
		left.emit())
	_box.add_child(_line(Words.of("screen", "keys"), 14, Color(0.66, 0.80, 0.82)))
	_corner(_gear, "II", 50.0, 22.0, toggle)
	_corner(_help, Words.of("how_to", "button"), 134.0, 78.0, open_book)
	add_child(_book)
	_book.closed.connect(func() -> void: get_tree().paused = _box.visible)
	_show(false)
	_refresh()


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


func toggle() -> void:
	_show(not _box.visible)
	get_tree().paused = _box.visible
	if _box.visible:
		_buttons["guide"].grab_focus()


## Rời cửa sổ giữa trận thì tự dừng, khỏi bị đánh lúc không nhìn.
func hold() -> void:
	if not _box.visible and not _book.visible:
		toggle()


func _show(on: bool) -> void:
	_box.visible = on
	_dim.visible = on
	_gear.visible = not on
	_help.visible = not on


func _line(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, act: Callable) -> Button:
	var button := Buttons.make(text)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(act)
	_box.add_child(button)
	return button


func _toggle(key: String) -> void:
	set(key, not get(key))
	_refresh()
	_save()


func _refresh() -> void:
	for key in KEYS:
		_buttons[key].text = "%s: %s" % [Words.of("screen", key), Words.of("screen", "on" if get(key) else "off")]
	changed.emit()


func _load() -> void:
	var file := ConfigFile.new()
	if file.load(FILE) == OK:
		for key in KEYS:
			set(key, file.get_value("lua_chon", key, get(key)))


func _save() -> void:
	var file := ConfigFile.new()
	for key in KEYS:
		file.set_value("lua_chon", key, get(key))
	file.save(FILE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _book.visible:
			_book.close()
		else:
			toggle()
		get_viewport().set_input_as_handled()
