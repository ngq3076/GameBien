class_name NameCard
extends CanvasLayer
## Đặt tên cho đầu đàn, đúng một lần, lúc nó vừa mọc thân. Gõ tên hoặc bấm một tên gợi ý.

signal named(name_: String)

const LONGEST := 12

## Nháp: "the" là thẻ giữa màn, "bien" là gõ thẳng dưới con vật trong biển.
static var look: String = "the"

var field := LineEdit.new()
var _go: Button
var _done: bool = false


func setup(picture: Portrait, title: String, ideas: Array[String]) -> void:
	layer = 66
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.60 if look == "the" else 0.18)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 13)
	if look == "the":
		var card := PanelContainer.new()
		var skin := Buttons.sheet(Color(Water.GOLD, 0.70), 2)
		skin.bg_color.a = 0.94
		skin.set_content_margin_all(24)
		card.add_theme_stylebox_override("panel", skin)
		card.set_anchors_preset(Control.PRESET_CENTER)
		card.grow_horizontal = Control.GROW_DIRECTION_BOTH
		card.grow_vertical = Control.GROW_DIRECTION_BOTH
		add_child(card)
		card.add_child(box)
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(picture)
	else:
		var shade := ColorRect.new()
		shade.color = Color(0.0, 0.02, 0.035, 0.72)
		shade.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		shade.offset_top = -286.0
		add_child(shade)
		box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		box.grow_horizontal = Control.GROW_DIRECTION_BOTH
		box.grow_vertical = Control.GROW_DIRECTION_BEGIN
		box.offset_bottom = -26.0
		box.offset_top = -26.0
		add_child(box)
	box.add_child(Buttons.words(title, 29, Water.GOLD.lightened(0.2), true))
	box.add_child(Buttons.words(Words.of("naming", "line"), 18, TripPanel.BRIGHT, true))
	box.add_child(_entry())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.add_child(Buttons.words(Words.of("naming", "ideas"), 15, TripPanel.DIM))
	for idea in ideas:
		var chip := Buttons.make(idea, Vector2(0.0, 36.0), 17)
		chip.pressed.connect(func() -> void:
			field.text = idea
			_check(idea))
		row.add_child(chip)
	box.add_child(row)
	box.add_child(Buttons.words(Words.of("naming", "once"), 15, TripPanel.DIM, true))


func _entry() -> HBoxContainer:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 12)
	field.placeholder_text = Words.of("naming", "hint")
	field.max_length = LONGEST
	field.custom_minimum_size = Vector2(320.0, 54.0)
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.caret_blink = true
	field.add_theme_font_override("font", Buttons.PLAIN)
	field.add_theme_font_size_override("font_size", 25)
	field.add_theme_color_override("font_color", TripPanel.BRIGHT)
	field.add_theme_color_override("caret_color", Water.GOLD)
	for state: String in ["normal", "focus"]:
		var skin := Buttons.sheet(Color(Water.GOLD, 0.9 if state == "focus" else 0.4), 2)
		skin.bg_color = Color(0.0, 0.025, 0.04, 0.95)
		field.add_theme_stylebox_override(state, skin)
	field.text_changed.connect(_check)
	field.text_submitted.connect(func(_text: String) -> void: _finish())
	line.add_child(field)
	_go = Buttons.make_main(Words.of("naming", "go"), Vector2(150.0, 54.0))
	_go.pressed.connect(_finish)
	line.add_child(_go)
	_check("")
	return line


func _ready() -> void:
	field.grab_focus()


func _check(text: String) -> void:
	_go.disabled = text.strip_edges() == ""


func _finish() -> void:
	if _done or field.text.strip_edges() == "":
		return
	_done = true
	named.emit(field.text.strip_edges())


func _exit_tree() -> void:
	Tidy.sweep(self)
