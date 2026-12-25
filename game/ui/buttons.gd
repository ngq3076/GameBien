class_name Buttons
## Kiểu nút dùng chung cho mọi màn hình.

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")

const SHIELD := "shield"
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
