class_name BattlePanel
extends CanvasLayer
## Chữ và nút của màn trận: hai thanh ở trên, tên ba nhóm, đồng hồ đáp đòn, và hàng nút ở dưới.

signal ordered(order: String)
signal asked
signal shaped(shape: String)
signal started
signal helped

const ORDERS: Array[String] = [Battle.PRESS, Battle.HOLD, Battle.FLANK, Battle.LEADER_SKILL, Battle.RETREAT]

## Ba lệnh có nhóm riêng để gọi.
const CALLED: Array[String] = [Battle.PRESS, Battle.HOLD, Battle.FLANK]

var big_text: bool = false
var morale: float = 1.0
var health: float = 1.0
var beat: String = ""
var flow: String = ""
## Tên và chỗ của từng nhóm, {lines, at, hot}. Màn trận tính sẵn mỗi khung hình.
var names: Array[Dictionary] = []
var fighting: bool = false
## Buổi tập thì có nút Gợi ý, trận thật thì không.
var can_ask: bool = false
## Mỗi lệnh gọi nhóm nào: {lệnh: tên}. Lệnh của nhóm chưa nuôi thì không có ở đây, và nút của nó chưa hiện.
var callers: Dictionary[String, String] = {}
## Buổi tập ngắn: nút Rút thành nút Bỏ qua, chưa có Dốc sức, không chọn đội hình.
var lesson: bool = false
## Nó đã nổi điên thì tên thanh máu nói luôn.
var raging: bool = false
## Nút mà lời dẫn đang bảo bấm.
var wanted: String = ""
## Phần thời gian còn lại để đáp đòn, từ 1 xuống 0. Âm là không đếm.
var left: float = -1.0
## Đội hình đang chọn, nút của nó sáng viền.
var shape: String = ""
var _shapes: Dictionary[String, Button] = {}
var _shown_morale: float = 1.0
var _shown_health: float = 1.0
var _clock: float = 0.0
var _bars := Control.new()
var _row := HBoxContainer.new()
var _buttons: Dictionary[String, Button] = {}
var _ask: Button
var _plain: StyleBox
var _start: Button
var _help: Button


func _ready() -> void:
	layer = 62
	_row.visible = false
	_bars.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bars.draw.connect(_draw_bars)
	add_child(_bars)
	_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_row.offset_bottom = -20.0
	_row.offset_top = -20.0
	_row.add_theme_constant_override("separation", 8)
	add_child(_row)
	for order in ORDERS:
		_buttons[order] = _add("", func() -> void: ordered.emit(order), 140.0 if order == Battle.RETREAT else 186.0)
	_plain = _buttons[Battle.PRESS].get_theme_stylebox("normal")
	_ask = _add(Words.of("tip", "button"), func() -> void: asked.emit(), 140.0)
	for one in Formations.new().names():
		_shapes[one] = _add("%s\n%s" % [Words.of("formation", one), Words.of("formation", one + "_note")], func() -> void: shaped.emit(one))
	_start = Buttons.make_main(Words.of("battle", "fight"), Vector2(190.0, 70.0))
	_start.focus_mode = Control.FOCUS_NONE
	_start.pressed.connect(started.emit)
	_row.add_child(_start)
	# Ngay dưới bảng ba đòn, để bấm xong là thấy ba số phần trăm đổi theo
	_help = Buttons.make(Words.of("line_up", "help"), Vector2(170.0, 42.0), 16)
	_help.focus_mode = Control.FOCUS_NONE
	_help.pressed.connect(helped.emit)
	_help.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_help.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_help.offset_right = -24.0
	_help.offset_top = 198.0
	_help.visible = false
	add_child(_help)


func _add(text: String, act: Callable, wide: float = 186.0) -> Button:
	var button := Buttons.make(text, Vector2(wide, 70.0), 16)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(act)
	_row.add_child(button)
	return button


## notes là {lệnh: chữ dưới nút}, lệnh vắng mặt thì dùng chữ thường của nó.
func show_orders(open: Array[String], notes: Dictionary, on: bool) -> void:
	_row.visible = true
	for order in ORDERS:
		var button := _buttons[order]
		button.visible = fighting and (not order in CALLED or callers.has(order)) and not (lesson and order == Battle.LEADER_SKILL)
		button.disabled = not on or not order in open
		# Màn cảm ứng: chạm xong thì nút khỏi giữ viền sáng, kẻo tưởng lời dẫn đang chỉ vào nó
		button.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE
		var word := "skip" if lesson and order == Battle.RETREAT else order
		var head := Words.of("battle", word)
		if callers.has(order):
			head = Words.fill(Words.of("battle", "caller"), {"order": head, "name": callers[order]})
		button.text = "%d. %s\n%s" % [ORDERS.find(order) + 1, head, notes.get(order, Words.of("battle", word + "_note"))]
	for one in _shapes:
		_shapes[one].visible = not fighting and not lesson
	_ask.visible = fighting and can_ask
	_ask.disabled = not on
	_start.visible = not fighting and not lesson
	_help.visible = _start.visible
	_row.reset_size()


func shape_names() -> Array[String]:
	return _shapes.keys()


func hide_all() -> void:
	_row.visible = false
	_help.visible = false
	fighting = false


func _process(delta: float) -> void:
	_clock += delta
	_shown_morale = lerpf(_shown_morale, morale, 1.0 - exp(-4.0 * delta))
	_shown_health = lerpf(_shown_health, health, 1.0 - exp(-4.0 * delta))
	for order in ORDERS:
		var lit := order == wanted and not _buttons[order].disabled
		_buttons[order].add_theme_stylebox_override("normal", _buttons[order].get_theme_stylebox("hover") if lit else _plain)
		_buttons[order].modulate = Color.WHITE.lerp(Color(1.5, 1.25, 0.8), 0.5 + 0.5 * sin(_clock * 4.0)) if lit else Color.WHITE
	for one in _shapes:
		_shapes[one].add_theme_stylebox_override("normal", _shapes[one].get_theme_stylebox("hover") if one == shape else _plain)
		_shapes[one].add_theme_color_override("font_color", Water.GOLD if one == shape else Color(0.86, 0.95, 0.96))
	_bars.queue_redraw()


func _draw_bars() -> void:
	var view := _bars.size
	if fighting:
		_bar(Vector2(28.0, 58.0), 300.0, _shown_morale, Water.GOLD, Words.of("battle", "morale"))
		_bar(Vector2(view.x - 328.0, 84.0), 300.0, _shown_health, Water.RED, Words.of("battle", "health_rage" if raging else "health"))
		_say(Vector2(28.0, 100.0), beat, Color(0.80, 0.92, 0.94), 16)
		_say(Vector2(28.0, 124.0), flow, Water.PALE, 16)
	if left >= 0.0:
		_draw_clock(view)
	for one in names:
		var tint := Water.RED.lightened(0.45) if one.hot else Water.GOLD.lightened(0.3)
		# Chữ to thì khung lời dẫn cao lên, chỉ còn chỗ cho một dòng
		var lines: Array = one.lines
		if big_text and fighting:
			lines = ["%s, %s" % [lines[0], (lines[1] as String).get_slice(", ", 1)]]
		for i in lines.size():
			var size := int(16 * (1.15 if big_text else 1.0))
			var wide := Buttons.PLAIN.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			_say(one.at + Vector2(-wide * 0.5, i * size * 1.25), lines[i], tint, 14 if big_text else 16)


## Vạch thời gian ngay trên hàng nút: ngắn dần từ hai đầu vào giữa, sắp hết thì đỏ và nháy.
func _draw_clock(view: Vector2) -> void:
	var hot := left < 0.34
	var tint := Water.RED.lightened(0.2) if hot else Water.PALE
	var power := 0.65 + 0.35 * sin(_clock * 18.0) if hot else 0.95
	var wide := 940.0
	var at := Vector2(view.x * 0.5, view.y - 104.0)
	_bars.draw_rect(Rect2(at - Vector2(wide * 0.5, 0.0), Vector2(wide, 8.0)), Color(0.0, 0.03, 0.05, 0.75))
	_bars.draw_rect(Rect2(at - Vector2(wide * 0.5 * left, 0.0), Vector2(wide * left, 8.0)), Color(tint, power))


func _bar(at: Vector2, wide: float, part: float, tint: Color, title: String) -> void:
	_say(at + Vector2(0.0, -10.0), title, Color(0.90, 0.96, 0.97), 16)
	_bars.draw_rect(Rect2(at, Vector2(wide, 14.0)), Color(0.0, 0.03, 0.05, 0.82))
	_bars.draw_rect(Rect2(at + Vector2(2.0, 2.0), Vector2((wide - 4.0) * clampf(part, 0.0, 1.0), 10.0)), tint)
	_bars.draw_rect(Rect2(at, Vector2(wide, 14.0)), Color(tint, 0.55), false, 1.5)


func _say(at: Vector2, text: String, tint: Color, size: int) -> void:
	size = int(size * (1.3 if big_text else 1.0))
	_bars.draw_string_outline(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0.0, 0.03, 0.05, 0.85))
	_bars.draw_string(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
