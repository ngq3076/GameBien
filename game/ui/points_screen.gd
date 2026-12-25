class_name PointsScreen
extends CanvasLayer
## Màn chia điểm thuộc tính trước lượt hai.

signal done(gifts: Dictionary)

var total: int = 0
var gifts: Dictionary = {}
var _counts: Dictionary[String, Label] = {}
var _more: Dictionary[String, Button] = {}
var _less: Dictionary[String, Button] = {}
var _left: Label
var _go: Button


func setup(points: int) -> void:
	layer = 66
	total = points
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.94)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	box.add_child(_text(Words.of("points", "title"), 40, Color(0.95, 0.98, 1.0), true))
	box.add_child(_text(Words.of("points", "why"), 18, Color(0.80, 0.90, 0.92), true))
	_left = _text("", 22, Water.GOLD, true)
	box.add_child(_left)
	for key: String in DataFiles.read("attributes").order:
		gifts[key] = 0
		box.add_child(_row(key))
	_go = Buttons.make("")
	_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_go.pressed.connect(_finish)
	box.add_child(_go)
	Buttons.shield(self)
	_refresh()


## Bấm hai lần lúc máy khựng thì cả hai cú tới cùng một lúc, nên khóa nút trước rồi mới báo.
func _finish() -> void:
	if _go.disabled:
		return
	_go.disabled = true
	done.emit(gifts)


func _row(key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = 715.0
	words.add_child(_text(Words.of("points", key), 22, Color(0.95, 0.98, 1.0), false))
	words.add_child(_text(Words.of("points", key + "_does"), 17, Color(0.72, 0.86, 0.88), false))
	row.add_child(words)
	_less[key] = Buttons.make("−", Vector2(52.0, 52.0), 24)
	_less[key].pressed.connect(change.bind(key, -1))
	row.add_child(_less[key])
	_counts[key] = _text("0", 26, Water.GOLD, true)
	_counts[key].custom_minimum_size.x = 40.0
	_counts[key].size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_counts[key])
	_more[key] = Buttons.make("+", Vector2(52.0, 52.0), 24)
	_more[key].pressed.connect(change.bind(key, 1))
	row.add_child(_more[key])
	return row


func left() -> int:
	return total - gifts.values().reduce(func(sum: int, one: int) -> int: return sum + one, 0)


func change(key: String, by: int) -> void:
	if gifts[key] + by < 0 or by > left():
		return
	gifts[key] += by
	_refresh()


func _refresh() -> void:
	_left.text = Words.of("points", "left") % [left(), total]
	_go.text = Words.of("points", "go" if left() == 0 else "go_early")
	for key in _counts:
		_counts[key].text = str(gifts[key])
		_less[key].disabled = gifts[key] == 0
		_more[key].disabled = left() == 0


func _text(text: String, size: int, color: Color, middle: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", Buttons.PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if middle:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
