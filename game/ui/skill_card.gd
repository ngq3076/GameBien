class_name SkillCard
extends VBoxContainer
## Tờ mô tả một chiêu, dùng y như nhau ở mọi chỗ: cảnh mẫu, rồi ba dòng Làm gì, Dùng lúc nào, Nhớ là.


## rows là những dòng cần hiện, theo thứ tự.
func setup(kin: String, wide: float, tall: float, rows: Array[String] = ["does", "when", "mind"]) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 8)
	var film := SkillFilm.new()
	film.setup(kin, Vector2(wide, tall))
	add_child(film)
	for what in rows:
		add_child(row(Words.of("skill_card", what), Words.of("skill_card", "%s_%s" % [kin, what])))


static func row(head: String, text: String) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 12)
	var first := Buttons.words(head, 15, TripPanel.DIM)
	first.custom_minimum_size.x = 96.0
	first.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	line.add_child(first)
	var rest := Buttons.words(text, 16, TripPanel.BRIGHT)
	rest.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rest.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(rest)
	return line
