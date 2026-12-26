class_name GraphicsSheet
extends CanvasLayer
## Bảng đồ họa: chọn một mức có sẵn, hoặc chỉnh từng thứ. Đứng nép bên trái để thấy biển đổi ngay bên phải.

signal picked
signal closed

var level: int = Looks.AUTO
var parts: Dictionary = Lens.pace.parts.duplicate()
var _levels: Dictionary[int, Button] = {}
## Mỗi thứ một hàng nút, mỗi nút một nấc.
var _rows: Dictionary[String, Array] = {}
var _about := Buttons.words("", 15, Color(0.72, 0.86, 0.88))
var _machine := Buttons.words("", 14, Color(0.60, 0.74, 0.77))


func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var sheet := PanelContainer.new()
	var paper := Buttons.sheet(Color(Water.PALE, 0.16), 1)
	paper.bg_color.a = 0.96
	sheet.add_theme_stylebox_override("panel", paper)
	sheet.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	sheet.grow_vertical = Control.GROW_DIRECTION_BOTH
	sheet.offset_left = 24.0
	add_child(sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	sheet.add_child(box)
	box.add_child(Buttons.words(Words.of("graphics", "title"), 26, Color(0.95, 0.98, 1.0)))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	box.add_child(grid)
	for one in Looks.ORDER:
		_levels[one] = _button(Words.of("graphics", Looks.NAMES[one]), 124.0, grid, pick.bind(one))
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size = Vector2(517.0, 46.0)
	box.add_child(_about)
	for part in Looks.PARTS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		box.add_child(row)
		var name_ := Buttons.words(Words.of("graphics", part), 16, Color(0.86, 0.94, 0.96))
		name_.custom_minimum_size.x = 142.0
		row.add_child(name_)
		var steps: Array[Button] = []
		var many: int = Looks.PARTS[part]
		for i in many:
			steps.append(_button(Words.of("graphics", "%s_%d" % [part, i]), (375.0 - 6.0 * (many - 1)) / many, row, turn.bind(part, i)))
		_rows[part] = steps
	box.add_child(_machine)
	var leave := Buttons.make(Words.of("graphics", "done"), Vector2(200.0, 46.0))
	leave.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	leave.pressed.connect(close)
	box.add_child(leave)


func _button(text: String, wide: float, into: Container, act: Callable) -> Button:
	var button := Buttons.make(text, Vector2(wide, 40.0), 15)
	for state: String in ["normal", "pressed", "hover", "focus"]:
		var skin: StyleBoxFlat = button.get_theme_stylebox(state)
		skin.content_margin_left = 4
		skin.content_margin_right = 4
	button.pressed.connect(act)
	into.add_child(button)
	return button


func open() -> void:
	visible = true
	_refresh()
	_levels[level].grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func pick(which: int) -> void:
	if which == Looks.CUSTOM and level != Looks.CUSTOM:
		parts = Looks.parts_of(Lens.pace.look())
	level = which
	_levels[level].grab_focus()
	_tell()


## Chạm vào một thứ là chuyển sang Tự chọn, những thứ khác giữ như hình đang thấy.
func turn(part: String, to: int) -> void:
	if level != Looks.CUSTOM:
		pick(Looks.CUSTOM)
	parts[part] = to
	_rows[part][to].grab_focus()
	_tell()


func _tell() -> void:
	picked.emit()
	_refresh()


func _refresh() -> void:
	var shown := parts if level == Looks.CUSTOM else Looks.parts_of(Lens.pace.look())
	for one in _levels:
		_mark(_levels[one], one == level)
	for part in _rows:
		for i in _rows[part].size():
			_mark(_rows[part][i], i == int(shown[part]))
	_about.text = Words.of("graphics", Looks.NAMES[level] + "_about")
	_machine.text = Words.of("graphics", "machine") % roundi(Lens.pace.rate()) if Lens.pace.rate() > 0.0 else ""


func _mark(button: Button, on: bool) -> void:
	button.add_theme_color_override("font_color", Water.GOLD if on else Color(0.86, 0.95, 0.96, 0.72))
	var skin: StyleBoxFlat = button.get_theme_stylebox("normal").duplicate()
	skin.border_color = Color(Water.GOLD, 0.65)
	skin.set_border_width_all(1 if on else 0)
	button.add_theme_stylebox_override("normal", skin)
