class_name PuzzleScreen
extends Node
## Chọn thế cờ, rồi chọn phái để giải. Thế nào cũng giải được bằng cả hai phái, theo hai đường khác nhau.

const LEVELS: Array[String] = ["puzzle_1", "puzzle_2", "puzzle_3"]


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var back := ColorRect.new()
	back.color = Color(0.0, 0.02, 0.035)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(back)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 20)
	layer.add_child(box)
	box.add_child(_text(Words.of("puzzle", "title"), 40, Color(0.95, 0.98, 1.0), true))
	box.add_child(_text(Words.of("puzzle", "why"), 18, Color(0.80, 0.90, 0.92), true))
	for level in LEVELS:
		box.add_child(_row(level))
	var home := Buttons.make(Words.of("screen", "home"))
	home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home.pressed.connect(func() -> void: Passage.go(get_tree(), "res://main.tscn"))
	box.add_child(home)
	Buttons.shield(layer)


func _row(level: String) -> HBoxContainer:
	var rules := DataFiles.read(level)
	var kins := DataFiles.read("kins")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = 540.0
	words.add_child(_text(Words.of("puzzle", level + "_name"), 22, Color(0.95, 0.98, 1.0), false))
	words.add_child(_text(Words.of("puzzle", "rule") % [int(rules.need), int(rules.limit)], 17, Color(0.72, 0.86, 0.88), false))
	row.add_child(words)
	for kin: String in [Kins.LANCE, Kins.ROOT]:
		var done := "%s:%s" % [level, kin] in Progress.solved()
		var button := Buttons.make(str(kins[kin].name) + (", " + Words.of("puzzle", "done") if done else ""), Vector2(210.0, 52.0))
		if done:
			button.add_theme_color_override("font_color", Water.GOLD)
		button.pressed.connect(_open.bind(level, kin))
		row.add_child(button)
	return row


func _open(level: String, kin: String) -> void:
	SecondRun.level = level
	SecondRun.kin = kin
	Passage.go(get_tree(), "res://second_run.tscn")


func _text(text: String, size: int, color: Color, middle: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", Buttons.PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if middle:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
