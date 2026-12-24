class_name Hud
extends CanvasLayer
## Chữ trên màn hình. Đàn nói bằng chữ mềm ở giữa, máy ghi bằng chữ đều nét ở góc.

signal replay

const VOICE := preload("res://art/fonts/Literata-Italic.ttf")
const MACHINE := preload("res://art/fonts/JetBrainsMono.ttf")
const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")

var cells: int = 1
var food: int = 0
var season: int = 0
var shown: float = 0.0
var big_text: bool = false:
	set(value):
		big_text = value
		var k := 1.4 if value else 1.0
		_voice.add_theme_font_size_override("font_size", int(30 * k))
		_log.add_theme_font_size_override("font_size", int(15 * k))
		_hint.add_theme_font_size_override("font_size", int(17 * k))
var _voice := Label.new()
var _log := Label.new()
var _hint := Label.new()
var _marks := Control.new()
var _voice_tween: Tween
var _log_tween: Tween
var _hint_on: bool = false
var _opening: VBoxContainer
var _clock: float = 0.0


func _ready() -> void:
	layer = 60
	_style(_voice, VOICE, 30, Color(0.90, 0.97, 0.98))
	_style(_log, MACHINE, 15, Color(0.60, 0.80, 0.76))
	_style(_hint, PLAIN, 17, Color(0.80, 0.90, 0.92))
	_voice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_voice, Control.PRESET_CENTER_BOTTOM, Vector2(900, 50), Vector2(-450, -150))
	_place(_hint, Control.PRESET_CENTER_BOTTOM, Vector2(900, 30), Vector2(-450, -58))
	_place(_log, Control.PRESET_BOTTOM_LEFT, Vector2(760, 26), Vector2(36, -58))
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


func _style(label: Label, font: Font, size: int, color: Color) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("shadow_outline_size", 9)
	label.modulate.a = 0.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _place(label: Label, preset: Control.LayoutPreset, size: Vector2, offset: Vector2) -> void:
	label.set_anchors_preset(preset)
	add_child(label)
	label.offset_left = offset.x
	label.offset_top = offset.y
	label.offset_right = offset.x + size.x
	label.offset_bottom = offset.y + size.y


func say(text: String, hold: float = 2.2) -> void:
	if _voice_tween != null:
		_voice_tween.kill()
	_voice.text = text
	_voice_tween = create_tween()
	_voice_tween.tween_property(_voice, "modulate:a", 1.0, 0.7)
	_voice_tween.tween_interval(hold)
	_voice_tween.tween_property(_voice, "modulate:a", 0.0, 1.1)


func machine(text: String, hold: float = 4.2) -> void:
	if _log_tween != null:
		_log_tween.kill()
	_log.text = text
	_log.visible_ratio = 0.0
	_log.modulate.a = 0.85
	_log_tween = create_tween()
	_log_tween.tween_property(_log, "visible_ratio", 1.0, text.length() / 38.0)
	_log_tween.tween_interval(hold)
	_log_tween.tween_property(_log, "modulate:a", 0.0, 0.9)


func hint(text: String) -> void:
	_hint_on = text != ""
	if _hint_on:
		_hint.text = text


func quiet() -> void:
	hint("")
	create_tween().tween_property(self, "shown", 0.0, 0.8)


func _process(delta: float) -> void:
	_clock += delta
	_hint.modulate.a = move_toward(_hint.modulate.a, 0.82 if _hint_on else 0.0, delta * 1.6)
	_marks.queue_redraw()


## Góc trên trái: mỗi đốm vàng là một con, đốm xanh nhỏ là đã ăn được một nửa để tách.
func _draw_marks() -> void:
	if shown <= 0.0:
		return
	for i in cells:
		var at := Vector2(46.0 + i * 24.0, 44.0)
		_marks.draw_circle(at, 13.0, Color(Water.GOLD, 0.10 * shown), true, -1.0, true)
		_marks.draw_circle(at, 6.0, Color(Water.GOLD, 0.95 * shown), true, -1.0, true)
	for i in food:
		_marks.draw_circle(Vector2(46.0 + cells * 24.0 + i * 16.0, 44.0), 3.6, Color(Water.MINT, 0.9 * shown), true, -1.0, true)
	_marks.draw_string(PLAIN, Vector2(39.0, 78.0), Words.of("screen", "season") % season, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.72, 0.86, 0.88, 0.70 * shown))


## Màn mở đầu: tên bản chơi và một dòng mời bấm. Bấm xong thì tan đi.
func opening(name_: String, invite: String, keys: String) -> void:
	_opening = _stack([name_, invite, keys], [60, 20, 14])
	(_opening.get_child(1) as Label).add_theme_color_override("font_color", Water.GOLD)
	create_tween().tween_property(_opening, "modulate:a", 1.0, 0.9)


func close_opening() -> void:
	var tween := create_tween()
	tween.tween_property(_opening, "modulate:a", 0.0, 0.7)
	tween.tween_callback(_opening.queue_free)


func _stack(lines: Array, sizes: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 14)
	box.modulate.a = 0.0
	add_child(box)
	for i in lines.size():
		var label := Label.new()
		_style(label, VOICE if i == 0 else PLAIN, sizes[i], Color(0.95, 0.98, 1.0) if i == 0 else Color(0.72, 0.86, 0.88))
		label.modulate.a = 1.0
		label.text = lines[i]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
	return box


func title(lines: Array[String]) -> void:
	var box := _stack(lines, [60, 18, 18])
	var again := Button.new()
	again.text = Words.of("screen", "again")
	again.flat = true
	again.add_theme_font_override("font", PLAIN)
	again.add_theme_font_size_override("font_size", 18)
	again.add_theme_color_override("font_color", Water.GOLD)
	again.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.75))
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func() -> void: replay.emit())
	box.add_child(again)
	create_tween().tween_property(box, "modulate:a", 1.0, 1.8)
