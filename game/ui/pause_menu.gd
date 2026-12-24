class_name PauseMenu
extends CanvasLayer
## Tạm dừng và vài lựa chọn. Lựa chọn được nhớ giữa các lần mở game.

signal changed
signal replay

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")
const FILE := "user://lua-chon.cfg"
const KEYS: Array[String] = ["guide", "sound", "motion", "big_text"]

var guide: bool = true
var sound: bool = true
var motion: bool = true
var big_text: bool = false
var _box := VBoxContainer.new()
var _dim := ColorRect.new()
var _gear := Button.new()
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
	_button(Words.of("screen", "again"), func() -> void:
		toggle()
		replay.emit())
	_box.add_child(_line(Words.of("screen", "keys"), 14, Color(0.66, 0.80, 0.82)))
	_gear.text = "II"
	_gear.flat = true
	_gear.focus_mode = Control.FOCUS_NONE
	_gear.add_theme_font_override("font", PLAIN)
	_gear.add_theme_font_size_override("font_size", 20)
	_gear.add_theme_color_override("font_color", Color(0.72, 0.86, 0.88, 0.75))
	_gear.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	add_child(_gear)
	_gear.offset_left = -72.0
	_gear.offset_top = 20.0
	_gear.offset_right = -22.0
	_gear.offset_bottom = 70.0
	_gear.pressed.connect(toggle)
	_show(false)
	_refresh()


func toggle() -> void:
	_show(not _box.visible)
	get_tree().paused = _box.visible
	if _box.visible:
		_buttons["guide"].grab_focus()


func _show(on: bool) -> void:
	_box.visible = on
	_dim.visible = on
	_gear.visible = not on


func _line(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, act: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(300.0, 46.0)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_override("font", PLAIN)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color(0.86, 0.95, 0.96))
	button.add_theme_color_override("font_hover_color", Water.GOLD)
	button.add_theme_color_override("font_focus_color", Water.GOLD)
	var plain := StyleBoxFlat.new()
	plain.bg_color = Color(0.03, 0.09, 0.12, 0.85)
	plain.set_corner_radius_all(6)
	var lit: StyleBoxFlat = plain.duplicate()
	lit.border_color = Color(Water.GOLD, 0.8)
	lit.set_border_width_all(2)
	for state in ["normal", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, plain)
	for state in ["hover", "focus"]:
		button.add_theme_stylebox_override(state, lit)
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
		toggle()
		get_viewport().set_input_as_handled()
