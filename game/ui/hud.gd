class_name Hud
extends CanvasLayer
## Chữ trên màn hình. Đàn nói bằng chữ mềm ở giữa, máy ghi bằng chữ đều nét ở góc. Ai được nói lúc nào thì hỏi Voices.

signal chosen(key: String)

const VOICE := preload("res://art/fonts/Literata-Italic.ttf")
const MACHINE := preload("res://art/fonts/JetBrainsMono.ttf")
const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")
## Phao dò chỗ trống dọc mép màn hình, mỗi bước chừng này.
const RIM_STEP := 12.0
const KEPT := 58.0
## Dòng máy gõ ra mỗi giây chừng này chữ.
const TYPING := 38.0
const BAR := 62.0

var cells: int = 1
var food: int = 0
var season: int = 0
var shown: float = 0.0
## Việc lớn phải làm, luôn nằm ở giữa mép trên. Rỗng là không hiện.
var objective: String = "":
	set(value):
		objective = value
		_goal.text = value
		_goal_box.reset_size()
## Mọi thứ có phao khi nằm ngoài khung: {at (chỗ trong biển), spot (chỗ trên màn hình), name, tone, loud}.
var beacons: Array[Dictionary] = []
## Chỗ trên màn hình đang chờ một cú bấm. Phao đậu đè lên thì bấm chỗ đó thành bấm phao (L-025).
var kept: Array[Vector2] = []
## Những bảng mà phao phải tránh.
var crowded: Array[Control] = []
var voices := Voices.new()
var big_text: bool = false:
	set(value):
		big_text = value
		var k := 1.4 if value else 1.0
		_voice.add_theme_font_size_override("font_size", int(30 * k))
		_log.add_theme_font_size_override("font_size", int(15 * k))
		_hint.add_theme_font_size_override("font_size", int(19 * k))
		_line.add_theme_font_size_override("font_size", int(22 * k))
		_goal.add_theme_font_size_override("font_size", int(18 * k))
## Hai dải đen trên dưới lúc chiếu cảnh truyện.
var _bars: Array[ColorRect] = []
var _voice := Label.new()
var _log := Label.new()
var _hint := Label.new()
var _line := Label.new()
var _goal := Label.new()
var _goal_box := PanelContainer.new()
var _panel := PanelContainer.new()
var _task: String = ""
var _tip: String = ""
var _marks := Control.new()
## Phao đang nổi: {at (chỗ trong biển), pin (chỗ vẽ trên màn hình), way (hướng), name, tone, loud}.
var _afloat: Array[Dictionary] = []
var _float_skin := StyleBoxFlat.new()
var _panel_on: bool = false
var _opening: VBoxContainer
var _ending: VBoxContainer
var _clock: float = 0.0


func _ready() -> void:
	layer = 60
	_float_skin.bg_color = Color(0.01, 0.05, 0.075, 0.82)
	_float_skin.set_corner_radius_all(8)
	for i in 2:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		add_child(bar)
		_bars.append(bar)
	_style(_voice, VOICE, 30, Color(0.90, 0.97, 0.98))
	_style(_log, MACHINE, 15, Color(0.60, 0.80, 0.76))
	_voice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_voice, Control.PRESET_CENTER_BOTTOM, Vector2(900, 50), Vector2(-450, -222))
	_place(_log, Control.PRESET_BOTTOM_LEFT, Vector2(760, 26), Vector2(36, -190))
	_add_panel()
	_add_goal()
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	# Đổi cỡ cửa sổ lúc đang dừng thì _process không chạy, phao phải tự xếp lại (L-014)
	_marks.resized.connect(_refloat.call_deferred)
	add_child(_marks)


## Khung lời dẫn ở đáy màn hình: dòng trên là lời, dòng dưới là việc cần làm ngay.
func _add_panel() -> void:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.01, 0.05, 0.075, 0.80)
	skin.set_corner_radius_all(12)
	skin.set_content_margin_all(14)
	skin.content_margin_left = 26
	skin.content_margin_right = 26
	_panel.add_theme_stylebox_override("panel", skin)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_bottom = -26.0
	_panel.offset_top = -26.0
	_panel.modulate.a = 0.0
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 6)
	_style(_line, PLAIN, 22, Color(0.95, 0.98, 1.0))
	_style(_hint, PLAIN, 19, Water.PALE)
	for label: Label in [_line, _hint]:
		label.modulate.a = 1.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 740.0
		box.add_child(label)
	_panel.add_child(box)
	add_child(_panel)


func _add_goal() -> void:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(0.01, 0.05, 0.075, 0.72)
	skin.set_corner_radius_all(10)
	skin.set_content_margin_all(8)
	skin.content_margin_left = 20
	skin.content_margin_right = 20
	_goal_box.add_theme_stylebox_override("panel", skin)
	_goal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_goal_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_goal_box.offset_top = 16.0
	_goal_box.modulate.a = 0.0
	_style(_goal, PLAIN, 18, Water.GOLD.lightened(0.35))
	_goal.modulate.a = 1.0
	_goal_box.add_child(_goal)
	add_child(_goal_box)


## Dưới đáy có hàng nút thì nâng khung lời dẫn lên cho khỏi che, và nới ngang ra cho nó thấp lại.
func make_room_below(by: float, wide: float) -> void:
	_line.custom_minimum_size.x = wide
	_hint.custom_minimum_size.x = wide
	_panel.offset_bottom = -by
	_panel.offset_top = -by


## Bên trái có bảng các nhóm thì dời dòng mục tiêu sang phải một chút.
func make_room_left(by: float) -> void:
	_goal_box.offset_left = by
	_goal_box.offset_right = by


func _style(label: Label, font: Font, size: int, color: Color) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("shadow_outline_size", 9)
	label.modulate.a = 0.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _place(label: Label, preset: Control.LayoutPreset, size: Vector2, from: Vector2) -> void:
	label.set_anchors_preset(preset)
	add_child(label)
	label.offset_left = from.x
	label.offset_top = from.y
	label.offset_right = from.x + size.x
	label.offset_bottom = from.y + size.y


## Đàn nói. Chưa tới lượt thì đợi, đợi lâu quá thì câu mất luôn.
func say(text: String, hold: float = 2.2) -> void:
	voices.speak(Voices.FLOCK, text, hold)


## Máy ghi một dòng, gõ xong thì để lại chừng hold giây.
func machine(text: String, hold: float = 4.2) -> void:
	voices.speak(Voices.MACHINE, text, hold + text.length() / TYPING)


## Lời dẫn đường: ở lại tới khi có câu khác thay, để ai đọc chậm cũng kịp. Hai chuỗi rỗng là cất khung đi.
func tell(line: String, task: String) -> void:
	_line.text = line if line != "" else _line.text
	_task = task
	_tip = ""
	_refresh_panel(line != "")


## Chú thích ngắn khi rê vào chỗ không đi được, tạm thay cho dòng việc cần làm.
func hint(text: String) -> void:
	_tip = text
	_refresh_panel(_line.visible and _panel_on)


func _refresh_panel(with_line: bool) -> void:
	var below := _tip if _tip != "" else _task
	voices.guiding = with_line
	_panel_on = with_line or below != ""
	if not _panel_on:
		return
	_line.visible = with_line
	_hint.text = below
	_hint.visible = below != ""
	_panel.reset_size()


func quiet() -> void:
	tell("", "")
	objective = ""
	create_tween().tween_property(self, "shown", 0.0, 0.8)


func _process(delta: float) -> void:
	_clock += delta
	_speak(delta)
	_goal_box.modulate.a = move_toward(_goal_box.modulate.a, 1.0 if objective != "" and not hides_kept(_goal_box) else 0.0, delta * 3.0)
	_float_beacons()
	_marks.queue_redraw()


## Dòng tên chuyến không được nằm đè lên đàn hay lên chỗ đang chờ bấm.
func hides_kept(box: Control) -> bool:
	var room := box.get_global_rect().grow_individual(30.0, 0.0, 30.0, 30.0)
	return kept.any(func(at: Vector2) -> bool: return room.has_point(at))


## Khung chỉ có chú thích, không có lời dẫn, thì không tính là một giọng.
func _speak(delta: float) -> void:
	# Mùa có chạy nhanh thì lời vẫn đứng đủ lâu để đọc
	voices.step(delta / maxf(Engine.time_scale, 0.01))
	_voice.text = voices.said[Voices.FLOCK]
	_voice.modulate.a = voices.shown[Voices.FLOCK]
	_log.text = voices.said[Voices.MACHINE]
	_log.modulate.a = 0.85 * voices.shown[Voices.MACHINE]
	_log.visible_ratio = clampf(voices.age * TYPING / maxf(_log.text.length(), 1.0), 0.0, 1.0)
	_panel.modulate.a = voices.shown[Voices.GUIDE] if _line.visible else move_toward(_panel.modulate.a, float(_panel_on), delta * 3.0)


## Bật tắt hai dải đen của cảnh truyện.
func film(on: bool) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_bars[0], "offset_bottom", BAR if on else 0.0, 0.7)
	tween.tween_property(_bars[1], "offset_top", -BAR if on else 0.0, 0.7)


## Những khung đang hiện, để tên trên biển và phao né ra.
func walls() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for box: Control in crowded + ([_goal_box, _panel] if _panel_on else [_goal_box] as Array[Control]):
		if is_instance_valid(box) and box.is_visible_in_tree() and (box != _goal_box or objective != ""):
			found.append(box.get_global_rect())
	return found


func _refloat() -> void:
	_float_beacons()
	_marks.queue_redraw()


## Xếp phao dọc mép màn hình, tránh các bảng và tránh nhau.
func _float_beacons() -> void:
	_afloat.clear()
	if objective == "":
		return
	var view := _marks.size
	var room := Rect2(46.0, 84.0, view.x - 92.0, view.y - 140.0)
	var shut: Array[Rect2] = []
	var seen := walls()
	for wall in seen:
		shut.append(wall.grow(34.0))
	for spot in kept:
		shut.append(Rect2(spot, Vector2.ZERO).grow(KEPT))
	for one in beacons:
		if not needs_buoy(one.spot, one.loud, view, seen):
			continue
		var pin := _free_rim(_to_rim(one.spot, room), shut, room)
		shut.append(Rect2(pin, Vector2.ZERO).grow_individual(62.0, 62.0, 62.0, 62.0))
		_afloat.append({"at": one.at, "pin": pin, "way": pin.direction_to(one.spot), "name": one.name, "tone": one.tone, "loud": one.loud})


## Nằm ngoài màn hình thì cần phao. Chỗ đang mời bấm mà khuất sau một bảng thì cũng cần.
static func needs_buoy(spot: Vector2, loud: bool, view: Vector2, seen: Array[Rect2]) -> bool:
	return not Rect2(Vector2.ZERO, view).grow(-24.0).has_point(spot) or (loud and seen.any(func(wall: Rect2) -> bool: return wall.has_point(spot)))


## Chỗ đường thẳng từ giữa màn hình tới đích cắt mép.
static func _to_rim(spot: Vector2, room: Rect2) -> Vector2:
	var middle := room.get_center()
	var off := spot - middle
	var half := room.size * 0.5
	var by := minf(half.x / maxf(absf(off.x), 0.001), half.y / maxf(absf(off.y), 0.001))
	return middle + off * minf(by, 1.0)


## Chỗ trống gần nhất dọc mép, dò dần ra hai phía. Né từng bảng một thì có lúc bị đẩy qua đẩy lại giữa hai bảng (L-014).
static func _free_rim(pin: Vector2, shut: Array[Rect2], room: Rect2) -> Vector2:
	var whole := 2.0 * (room.size.x + room.size.y)
	var from := _along(pin, room)
	for i in int(whole / RIM_STEP) + 1:
		# 0, +1, -1, +2, -2 bước
		var spot := pin if i == 0 else _rim_at(from + RIM_STEP * ceilf(i * 0.5) * (1.0 if i % 2 == 1 else -1.0), room)
		if not shut.any(func(wall: Rect2) -> bool: return wall.has_point(spot)):
			return spot
	return pin


## Quãng đường từ góc trên trái tới một điểm trên mép, đi theo chiều kim đồng hồ.
static func _along(pin: Vector2, room: Rect2) -> float:
	var at := pin - room.position
	if at.y <= 0.5:
		return at.x
	if at.x >= room.size.x - 0.5:
		return room.size.x + at.y
	if at.y >= room.size.y - 0.5:
		return 2.0 * room.size.x + room.size.y - at.x
	return 2.0 * (room.size.x + room.size.y) - at.y


static func _rim_at(along: float, room: Rect2) -> Vector2:
	var wide := room.size.x
	var tall := room.size.y
	var s := fposmod(along, 2.0 * (wide + tall))
	if s < wide:
		return room.position + Vector2(s, 0.0)
	if s < wide + tall:
		return room.position + Vector2(wide, s - wide)
	if s < 2.0 * wide + tall:
		return room.position + Vector2(2.0 * wide + tall - s, tall)
	return room.position + Vector2(0.0, 2.0 * (wide + tall) - s)


## Chỗ trong biển mà phao dưới điểm này chỉ tới. INF là không bấm trúng phao nào.
func beacon_under(screen: Vector2) -> Vector2:
	for one in _afloat:
		if Rect2(one.pin, Vector2.ZERO).grow_individual(34.0, 26.0, 34.0, 40.0).has_point(screen):
			return one.at
	return Vector2.INF


## Góc trên trái: mỗi đốm vàng là một con, đốm xanh nhỏ là đã ăn được một nửa để tách.
func _draw_marks() -> void:
	for one in _afloat:
		_draw_beacon(one)
	if shown <= 0.0:
		return
	for i in cells:
		var at := Vector2(46.0 + i * 24.0, 44.0)
		_marks.draw_circle(at, 13.0, Color(Water.GOLD, 0.10 * shown), true, -1.0, true)
		_marks.draw_circle(at, 6.0, Color(Water.GOLD, 0.95 * shown), true, -1.0, true)
	for i in food:
		_marks.draw_circle(Vector2(46.0 + cells * 24.0 + i * 16.0, 44.0), 3.6, Color(Water.MINT, 0.9 * shown), true, -1.0, true)
	_marks.draw_string(PLAIN, Vector2(39.0, 78.0), Words.of("screen", "status") % [cells, season], HORIZONTAL_ALIGNMENT_LEFT, -1, 21 if big_text else 16, Color(0.80, 0.92, 0.94, 0.85 * shown))


## Phao: mũi tên chỉ hướng và tên của thứ nằm ngoài khung.
func _draw_beacon(one: Dictionary) -> void:
	var way: Vector2 = one.way
	var tone: Color = one.tone
	var pin: Vector2 = one.pin + way * (5.0 * sin(_clock * 4.0) if one.loud else 0.0)
	if one.loud:
		_marks.draw_circle(pin, 21.0 + 3.0 * sin(_clock * 4.0), Color(tone, 0.20), true, -1.0, true)
	_marks.draw_colored_polygon(PackedVector2Array([pin + way * 18.0, pin - way * 9.0 + way.orthogonal() * 14.0, pin - way * 3.0, pin - way * 9.0 - way.orthogonal() * 14.0]), tone)
	var size := 22 if big_text else 16
	var wide := PLAIN.get_string_size(one.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var words := Vector2(clampf(pin.x - wide * 0.5, 14.0, _marks.size.x - wide - 14.0), pin.y + 38.0)
	_marks.draw_style_box(_float_skin, Rect2(words.x - 9.0, words.y - size - 2.0, wide + 18.0, size + 11.0))
	_marks.draw_string(PLAIN, words, one.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tone)


## Màn mở đầu: tên bản chơi và một dòng mời bấm. Bấm xong thì tan đi.
func opening(name_: String, invite: String, keys: String, choices: Dictionary = {}) -> void:
	_opening = _stack([name_, invite, keys], [60, 20, 14])
	_add_choices(_opening, choices)
	(_opening.get_child(1) as Label).add_theme_color_override("font_color", Water.GOLD)
	create_tween().tween_property(_opening, "modulate:a", 1.0, 0.9)


## Bấm Chơi lại thì vào thẳng ván mới, không qua màn mở đầu, nên lúc đó chẳng có gì để đóng.
func close_opening() -> void:
	if _opening == null:
		return
	Buttons.lock(_opening)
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


## Màn kết. choices là {tên lựa chọn: chữ trên nút}, bấm nút nào thì báo tên đó qua tín hiệu chosen.
func title(lines: Array[String], choices: Dictionary) -> void:
	var box := _stack(lines, [60, 18, 18, 18, 18, 18])
	_ending = box
	_add_choices(box, choices)
	create_tween().tween_property(box, "modulate:a", 1.0, 1.8)


func _add_choices(box: VBoxContainer, choices: Dictionary) -> void:
	for key: String in choices:
		# Lựa chọn đầu là việc nên làm tiếp, nên to và sáng hơn hẳn
		var button := Buttons.make_main(choices[key]) if key == choices.keys()[0] else Buttons.make(choices[key])
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(_choose.bind(box, key))
		box.add_child(button)
	Buttons.shield(self)


## Mỗi màn chỉ được chọn một lần. Riêng sách hướng dẫn đọc xong còn quay lại chọn tiếp.
func _choose(box: VBoxContainer, key: String) -> void:
	if key != "book":
		Buttons.lock(box)
	chosen.emit(key)


func clear_title() -> void:
	if is_instance_valid(_ending):
		_ending.queue_free()
