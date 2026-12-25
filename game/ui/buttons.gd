class_name Buttons
## Kiểu nút dùng chung cho mọi màn hình.

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")

const SHIELD := "shield"
## Nút chính của một màn: đúng một cái, viền vàng. Có phép thử đếm nhóm này.
const MAIN := "main"
const SHIELD_TIME := 0.6


static func make(text: String, least := Vector2(300.0, 46.0), size: int = 18) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = least
	button.add_theme_font_override("font", PLAIN)
	button.add_theme_font_size_override("font_size", size)
	button.add_theme_color_override("font_color", Color(0.86, 0.95, 0.96))
	button.add_theme_color_override("font_hover_color", Water.GOLD)
	button.add_theme_color_override("font_focus_color", Water.GOLD)
	button.add_theme_color_override("font_disabled_color", Color(0.86, 0.95, 0.96, 0.35))
	var plain := StyleBoxFlat.new()
	plain.bg_color = Color(0.03, 0.09, 0.12, 0.85)
	plain.set_corner_radius_all(6)
	plain.content_margin_left = 14
	plain.content_margin_right = 14
	var lit: StyleBoxFlat = plain.duplicate()
	lit.border_color = Color(Water.GOLD, 0.8)
	lit.set_border_width_all(2)
	for state: String in ["normal", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, plain)
	for state: String in ["hover", "focus"]:
		button.add_theme_stylebox_override(state, lit)
	return button


## Nút chính: to hơn, viền vàng sẵn, không cần rê chuột vào mới sáng.
static func make_main(text: String, least := Vector2(320.0, 56.0)) -> Button:
	var button := make(text, least, 21)
	button.add_theme_color_override("font_color", Water.GOLD.lightened(0.25))
	var skin := sheet(Color(Water.GOLD, 0.85), 2)
	skin.bg_color = Color(0.10, 0.09, 0.05, 0.92)
	button.add_theme_stylebox_override("normal", skin)
	button.add_to_group(MAIN)
	return button


## Chữ thường, chữ nhỏ, chữ đầu mục: cùng một phông, chỉ khác cỡ và màu.
static func words(text: String, size: int, color: Color, middle: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", PLAIN)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if middle:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Dấu xong việc, vẽ bằng nét vì phông chữ không có sẵn.
static func tick(tone: Color) -> Control:
	var mark := Control.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.custom_minimum_size = Vector2(18.0, 18.0)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.draw.connect(func() -> void:
		mark.draw_polyline(PackedVector2Array([Vector2(3.0, 9.0), Vector2(7.5, 14.0), Vector2(16.0, 3.0)]), tone, 2.6, true))
	return mark


## Nền tối bo góc cho bảng và thẻ. Không cho màu viền thì không có viền.
static func sheet(border: Color = Color.TRANSPARENT, wide: int = 0) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.01, 0.05, 0.075, 0.84)
	skin.set_corner_radius_all(10)
	skin.set_content_margin_all(14)
	skin.border_color = border
	skin.set_border_width_all(wide)
	return skin


## Che cả lớp này một nhịp ngắn khi vừa hiện lựa chọn mới. Người chơi hay bấm dồn cho nhanh qua cảnh diễn,
## không che thì cú bấm thừa rơi trúng nút vừa hiện ra dưới chuột, có khi là Làm lại từ đầu.
static func shield(layer: CanvasLayer) -> void:
	var cover := Control.new()
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	cover.add_to_group(SHIELD)
	layer.add_child(cover)
	var tween := cover.create_tween().set_ignore_time_scale().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_interval(SHIELD_TIME)
	tween.tween_callback(cover.queue_free)


## Đã chọn rồi thì cả nhóm nút thôi nhận bấm.
static func lock(box: Node) -> void:
	for one in box.find_children("*", "Button", true, false):
		(one as Button).disabled = true
