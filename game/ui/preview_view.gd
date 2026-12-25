class_name PreviewView
extends Node2D
## Rê chuột vào một ô là thấy trước mùa sau: mình đi đâu, máu trôi tới đâu, bầy săn tìm tới đâu.

var _board: Board
var _forecast: Dictionary = {}
var _from: String = ""
var _target: String = ""
var _choices: Array[String] = []
var _refused: String = ""
var _shown: float = 0.0
var _clock: float = 0.0
var _wall: float = 0.0
var _wall_at: Vector2
var _wall_wide: float = 0.0
var _snare: float = 0.0
var _snare_at: Vector2
var _snare_wide: float = 0.0
## Bẫy đã sập hay còn đang há chờ.
var _snare_shut: bool = false
var _tap: float = 0.0
var _tap_at: Vector2
## Độ phóng của máy quay, để chữ và nét vẽ luôn to như nhau trên màn hình.
var zoom: float = 1.0
var big_text: bool = false
## Chỗ người dẫn đường đang chỉ vào. INF là không chỉ.
var pointer: Vector2 = Vector2.INF
var pointer_reach: float = 60.0
## Lượt nhiều nhóm: đường của mọi nước đã đặt, mỗi cái {from, to}.
var routes: Array[Dictionary] = []
## Số và tên đầu đàn của từng nhóm: {at, text, name, lit (đang chọn), ghost (chỗ sẽ tới)}.
var tags: Array[Dictionary] = []

## Những ô luôn hiện tên: chỗ bơi tới được và tổ.
var places: Array[String] = []
## Bầy săn đang nhìn thấy, để ghi tên: {at, name}.
var beasts: Array[Dictionary] = []

## Tên chỗ, tên bầy và số nhóm. Đứng trước tấm kính của Lens nên hạ độ nét của biển thì chữ vẫn sắc.
var captions := Node2D.new()

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")


func setup(board: Board) -> void:
	_board = board
	captions.draw.connect(_write)


func offer(from: String, choices: Array[String]) -> void:
	_from = from
	_choices = choices


func show_forecast(target: String, forecast: Dictionary, refused: String) -> void:
	if target != _target:
		_shown = 0.0
	_target = target
	_forecast = forecast
	_refused = refused


## Một vòng gợn ở chỗ vừa bấm.
func tap(at: Vector2) -> void:
	_tap_at = at
	_tap = 1.0


func clear() -> void:
	_target = ""
	_forecast = {}
	_choices = []


func _process(delta: float) -> void:
	_clock += delta
	_shown = minf(_shown + delta * 5.0, 1.0)
	_tap = move_toward(_tap, 0.0, delta * 1.8)
	_wall = move_toward(_wall, 0.0, delta * 0.7)
	_snare = move_toward(_snare, 0.0, delta * 0.8)
	queue_redraw()
	captions.queue_redraw()


func _draw() -> void:
	if _tap > 0.0:
		var wide := 1.0 - pow(_tap, 2.0)
		draw_arc(_tap_at, 26.0 + 74.0 * wide, 0.0, TAU, 56, Color(Water.GOLD, 0.85 * _tap), 3.5 * _tap + 0.5, true)
	if _wall > 0.0:
		_stones(_wall_at, _wall_wide, minf(1.0, _wall))
	if _snare > 0.0:
		_teeth(_snare_at, _snare_wide, 0.8 if _snare_shut else 0.0, minf(1.0, _snare))
	if pointer != Vector2.INF:
		_point(pointer)
	for id in _choices:
		if id != _target:
			_beckon(_board.position(id))
	for route in routes:
		if route.from != route.to:
			_dots(Water.route(_board, [route.from, route.to] if route.via == "" else [route.from, route.via, route.to]), Water.GOLD, 0.12, 1.0)
	for tag in tags:
		if tag.lit:
			_ring(tag.at)
	if _target != "":
		_flow(_target)
	if _target != "" and _refused != "":
		_no_way(_board.position(_target))
	elif _target != "" and routes.is_empty() and _target != _from:
		_dots(Water.path(_board, _from, _target), Water.GOLD, 0.20, 1.0)
	for one: Dictionary in _forecast.get("report", []):
		match one.type:
			"drift":
				_drift_step(one, Color(1.0, 0.36, 0.34))
			"hunter":
				_hunter_step(one)
			"clean":
				for tag in tags:
					if tag.text == str(one.group + 1) and not tag.ghost:
						_drain(tag.at)
			"seal":
				_stones(_board.position(one.at), float(_board.areas[one.at].radius), _shown)
			"trap":
				# Có bầy sẽ mắc thì vòng răng khép dần cho thấy
				var full: bool = _forecast.report.any(func(other: Dictionary) -> bool: return other.type == "caught" and other.at == one.at)
				_teeth(_board.position(one.at), float(_board.areas[one.at].radius), (0.4 + 0.4 * sin(_clock * 3.0)) if full else 0.0, _shown)
			"venom_drift":
				_drift_step(one, Color(0.80, 0.70, 1.0))
			"attack":
				_jaws(_board.position(one.at), one.blocked)


func _write() -> void:
	_marks()
	for id in places:
		if id != _target:
			_name(id, Water.GOLD if id == _board.data.nest else Color(0.80, 0.92, 0.95), 0.82)
	for beast in beasts:
		_words(beast.at + Vector2(0.0, 96.0 + 18.0 / zoom), beast.name, Water.RED.lightened(0.45), 0.9)
	for tag in tags:
		_tag(tag)
	if _target != "":
		_name(_target, Color(0.90, 0.97, 0.98), _shown)


## Vòng nét đứt quay chầm chậm quanh nhóm đang chọn.
func _ring(at: Vector2) -> void:
	for i in 16:
		var a := i * TAU / 16.0 + _clock * 0.25
		Soft.line(self, at + Vector2.from_angle(a) * 132.0, at + Vector2.from_angle(a + 0.24) * 132.0, Color(Water.GOLD, 0.95), 3.2 / zoom)


## Số của nhóm trong một vòng tròn nhỏ.
func _tag(tag: Dictionary) -> void:
	var k := 1.0 / zoom
	var at: Vector2 = tag.at
	if not tag.ghost:
		at += Vector2(0.0, -96.0 - 22.0 * k)
	var tone := Color(Water.GOLD, 0.6 if tag.ghost else 1.0)
	Soft.dot(captions, at, 15.0 * k, Color(0.0, 0.05, 0.08, 0.85))
	captions.draw_arc(at, 15.0 * k, 0.0, TAU, 32, tone, 2.0 * k, true)
	captions.draw_set_transform(at, 0.0, Vector2(k, k))
	captions.draw_string(PLAIN, Vector2(-14.0, 7.0), tag.text, HORIZONTAL_ALIGNMENT_CENTER, 28.0, 19, tone)
	if tag.name != "":
		captions.draw_string_outline(PLAIN, Vector2(22.0, 7.0), tag.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24 if big_text else 18, 8, Color(0.0, 0.03, 0.05, 0.8))
		captions.draw_string(PLAIN, Vector2(22.0, 7.0), tag.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24 if big_text else 18, tone)
	captions.draw_set_transform(Vector2.ZERO)


## Tên ô, đặt ở mép trên của ô.
func _name(id: String, tone: Color, alpha: float) -> void:
	var at := _board.position(id) + Vector2(0.0, -minf(float(_board.areas[id].radius) * 0.62, 150.0))
	if tags.any(func(tag: Dictionary) -> bool: return tag.at.distance_to(at) < 220.0):
		at.y = minf(at.y, _board.position(id).y - 150.0 - 34.0 / zoom)
	if pointer.distance_to(_board.position(id)) < 5.0:
		# Mũi tên đang đứng ở phía trên, tên ô xuống dưới cho khỏi đè
		at = pointer + Vector2(0.0, pointer_reach + 30.0 / zoom)
	_words(at, _board.areas[id].name, tone, alpha)


func _words(at: Vector2, text: String, tone: Color, alpha: float) -> void:
	var size := 24 if big_text else 18
	var wide := PLAIN.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	captions.draw_set_transform(at, 0.0, Vector2.ONE / zoom)
	captions.draw_string_outline(PLAIN, Vector2(-wide * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0.0, 0.03, 0.05, 0.8 * alpha))
	captions.draw_string(PLAIN, Vector2(-wide * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(tone, alpha))
	captions.draw_set_transform(Vector2.ZERO)


## Nước ở ô này chảy về đâu. Đây là điều duy nhất cần biết để đoán máu sẽ trôi tới chỗ nào.
func _flow(id: String) -> void:
	var to := _board.flows_to(id)
	if to == "":
		return
	var path := Water.path(_board, id, to)
	for i in 7:
		var t := fposmod(i / 7.0 + _clock * 0.09, 1.0)
		var fade := smoothstep(0.02, 0.22, t) * smoothstep(0.98, 0.78, t) * _shown * 0.62
		var at := Water.along(path, t)
		var way := (Water.along(path, minf(t + 0.02, 1.0)) - Water.along(path, t - 0.02)).normalized()
		for side: float in [-1.0, 1.0]:
			Soft.line(self, at, at - way.rotated(0.62 * side) * 14.0, Color(Water.PALE, fade), 2.6)


## Mũi tên nhún xuống và một vòng thở: bấm vào đây. Nét to như nhau dù máy quay gần hay xa.
func _point(at: Vector2) -> void:
	var k := 1.0 / zoom
	var hop := (8.0 + 8.0 * sin(_clock * 4.0)) * k
	var tip := at - Vector2(0.0, pointer_reach + 8.0 * k + hop)
	var arrow := PackedVector2Array([tip, tip + Vector2(-17.0, -24.0) * k, tip + Vector2(-6.0, -20.0) * k, tip + Vector2(-6.0, -44.0) * k,
		tip + Vector2(6.0, -44.0) * k, tip + Vector2(6.0, -20.0) * k, tip + Vector2(17.0, -24.0) * k])
	draw_colored_polygon(arrow, Color(0.94, 0.99, 1.0, 0.95))
	arrow.append(arrow[0])
	draw_polyline(arrow, Color(0.0, 0.05, 0.08, 0.85), 2.0 * k, true)
	draw_arc(at, pointer_reach + 4.0 * k * sin(_clock * 4.0), 0.0, TAU, 56, Color(Water.PALE, 0.75), 2.6 * k, true)


## Ba đốm sáng quay chầm chậm: chỗ này bơi tới được.
func _beckon(at: Vector2) -> void:
	for i in 3:
		var p := at + Vector2.from_angle(_clock * 0.7 + i * TAU / 3.0) * (17.0 + 3.0 * sin(_clock * 1.7))
		Soft.dot(self, p, 9.0, Color(Water.PALE, 0.05))
		Soft.dot(self, p, 3.0, Color(Water.PALE, 0.55 + 0.25 * sin(_clock * 2.0 + i)))


func _dots(path: PackedVector2Array, color: Color, start: float, end: float) -> void:
	for i in 12:
		var t := fposmod(i / 12.0 + _clock * 0.16, 1.0)
		if t < start or t > end:
			continue
		var fade := smoothstep(start, start + 0.12, t) * smoothstep(end, end - 0.10, t) * _shown
		Soft.dot(self, Water.along(path, t), 8.0, Color(color, 0.10 * fade))
		Soft.dot(self, Water.along(path, t), 3.4, Color(color, 0.90 * fade))


## Vết sẽ trôi theo đường này. Dấu ở đầu kia do _marks vẽ.
func _drift_step(move: Dictionary, tone: Color) -> void:
	if move.to != "":
		_dots(Water.path(_board, move.from, move.to), tone, 0.08, 0.86)


## Dấu của vết nằm ở lớp chữ, vì ở lớp này thì đám máu đang có sẵn trong ô che mất.
func _marks() -> void:
	for one: Dictionary in _forecast.get("report", []):
		if one.type == "venom":
			_venom_mark(_board.position(one.at), int(one.level))
		elif one.type in ["drift", "venom_drift"] and one.to != "" and int(one.left) > 0:
			if one.type == "drift":
				_blood_mark(one)
			else:
				_venom_mark(_board.position(one.to), int(one.left))


## Giọt máu: nơi vết sẽ nằm sau mùa này. Số vạch dưới giọt là độ đậm còn lại.
func _blood_mark(move: Dictionary) -> void:
	var at := _board.position(move.to) + Vector2(0.0, -10.0 + 4.0 * sin(_clock * 2.2))
	var drop := PackedVector2Array()
	for i in 25:
		var a := i / 24.0 * TAU
		var r := 21.0 * (1.0 + 0.62 * pow(maxf(0.0, -sin(a)), 5.0))
		drop.append(at + Vector2(cos(a) * r * (1.0 - 0.42 * maxf(0.0, -sin(a))), sin(a) * r))
	captions.draw_colored_polygon(drop, Color(0.55, 0.02, 0.05, 0.55 * _shown))
	drop.append(drop[0])
	captions.draw_polyline(drop, Color(1.0, 0.42, 0.40, 0.95 * _shown), 2.4, true)
	for i in int(move.left):
		var x := (i - (int(move.left) - 1) * 0.5) * 13.0
		Soft.line(captions, at + Vector2(x - 4.0, 36.0), at + Vector2(x + 4.0, 36.0), Color(1.0, 0.45, 0.42, _shown), 3.0)


func _hunter_step(one: Dictionary) -> void:
	if (one.path as Array).is_empty():
		return
	var stops: Array = [one.from]
	stops.append_array(one.path)
	var route := Water.route(_board, stops)
	var steps := 40
	for i in steps:
		if i % 2 == 0:
			var a := Water.along(route, i / float(steps))
			var b := Water.along(route, (i + 1) / float(steps))
			Soft.line(self, a, b, Color(Water.RED, 0.85 * _shown * smoothstep(0.0, 0.2, i / float(steps))), 3.6)
	var end := Water.along(route, 1.0)
	var way := (end - Water.along(route, 0.93)).normalized()
	for side: float in [-1.0, 1.0]:
		Soft.line(self, end, end - way.rotated(0.55 * side) * 30.0, Color(Water.RED, 0.95 * _shown), 3.8)
	draw_arc(end, 58.0 + 3.0 * sin(_clock * 3.0), 0.0, TAU, 48, Color(Water.RED, 0.45 * _shown), 2.2, true)


## Mai Đá vừa bịt ô này: vòng đá đứng đó một lúc rồi tan.
func wall(at: Vector2, wide: float) -> void:
	_wall = 2.4
	_wall_at = at
	_wall_wide = wide


## Vòng đá quanh ô: máu và kẻ săn không qua được.
func _stones(at: Vector2, wide: float, power: float) -> void:
	var ring := wide * 0.86
	var many := maxi(9, int(ring * TAU / 74.0))
	for i in many:
		var a := i * TAU / many
		var half := TAU / many * 0.40
		var thick := 20.0 + 6.0 * sin(i * 2.3)
		var block := PackedVector2Array([at + Vector2.from_angle(a - half) * (ring - thick), at + Vector2.from_angle(a + half) * (ring - thick),
			at + Vector2.from_angle(a + half * 0.86) * (ring + thick), at + Vector2.from_angle(a - half * 0.86) * (ring + thick)])
		draw_colored_polygon(block, Color(0.30, 0.37, 0.40, 0.62 * power))
		block.append(block[0])
		draw_polyline(block, Color(0.80, 0.90, 0.92, 0.85 * power), 2.6, true)


## Hàm Cát giăng bẫy ở đây: vòng răng cát đứng đó một lúc rồi chìm. shut là bẫy vừa sập.
func snare(at: Vector2, wide: float, shut: bool = false) -> void:
	_snare = 2.2
	_snare_at = at
	_snare_wide = wide
	_snare_shut = shut


## Vòng răng cong chĩa vào giữa ô. closed là 0 thì há, gần 1 thì khép.
func _teeth(at: Vector2, wide: float, closed: float, power: float) -> void:
	var ring := wide * 0.80
	draw_arc(at, ring + 7.0, 0.0, TAU, 72, Color(0.96, 0.84, 0.62, 0.35 * power), 3.0, true)
	for i in 14:
		var root := i * TAU / 14.0 + 0.12
		var long := ring * lerpf(0.34, 0.66, closed) * (0.86 + 0.14 * sin(i * 2.7))
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		var tones := PackedColorArray()
		for k in 7:
			# Răng cong như lưỡi câu: càng gần đầu càng lệch và càng thon
			var t := k / 6.0
			var middle := root + 0.34 * t * t
			var half := 0.066 * (1.0 - t * t) + 0.004
			outer.append(at + Vector2.from_angle(middle + half) * (ring + 9.0 - long * t))
			inner.append(at + Vector2.from_angle(middle - half) * (ring + 9.0 - long * t))
			tones.append(Color(0.42, 0.30, 0.20, 0.45 * power).lerp(Color(1.0, 0.92, 0.74, 0.90 * power), t))
		var edge := outer.duplicate()
		inner.reverse()
		edge.append_array(inner)
		var lit := tones.duplicate()
		lit.reverse()
		tones.append_array(lit)
		draw_polygon(edge, tones)
		draw_polyline(outer, Color(1.0, 0.95, 0.82, 0.90 * power), 2.2, true)


## Nơi nọc sẽ nằm sau mùa này. Gai nhọn chứ không tròn như giọt máu, và đứng lệch sang phải để cả hai cùng đọc được.
func _venom_mark(area: Vector2, level: int) -> void:
	var at := area + Vector2(58.0, -10.0 + 4.0 * sin(_clock * 2.2 + 1.0))
	var star := PackedVector2Array()
	for i in 16:
		star.append(at + Vector2.from_angle(i * TAU / 16.0 + _clock * 0.15) * (27.0 if i % 2 == 0 else 13.0))
	captions.draw_colored_polygon(star, Color(0.24, 0.12, 0.44, 0.65 * _shown))
	star.append(star[0])
	captions.draw_polyline(star, Color(0.86, 0.78, 1.0, 0.95 * _shown), 2.4, true)
	for i in level:
		var x := (i - (level - 1) * 0.5) * 13.0
		Soft.line(captions, at + Vector2(x - 4.0, 36.0), at + Vector2(x + 4.0, 36.0), Color(0.86, 0.78, 1.0, _shown), 3.0)


## Ô này sẽ sạch máu: ba vòng nhạt co vào giữa.
func _drain(at: Vector2) -> void:
	for i in 3:
		var t := fposmod(_clock * 0.45 + i / 3.0, 1.0)
		draw_arc(at, lerpf(150.0, 40.0, t), 0.0, TAU, 60, Color(Water.PALE, sin(PI * t) * 0.8 * _shown), 3.0 / zoom, true)


## Hàm răng khép lại: chỗ này sẽ có con bị cắn.
func _jaws(at: Vector2, blocked: bool) -> void:
	if blocked:
		# Còn Giáp thì có một vòng vàng đứng giữa hàm răng và đàn
		draw_arc(at, 60.0, 0.0, TAU, 60, Color(Water.GOLD, 0.95 * _shown), 7.0, true)
	var bite := 0.5 + 0.5 * sin(_clock * 6.5)
	Soft.dot(self, at, 74.0, Color(0.6, 0.0, 0.03, 0.20 * _shown))
	draw_arc(at, 74.0, 0.0, TAU, 60, Color(Water.RED, _shown), 4.0, true)
	for i in 10:
		var a := i * TAU / 10.0
		var out := Vector2.from_angle(a)
		var wide := Vector2.from_angle(a + 0.15)
		var thin := Vector2.from_angle(a - 0.15)
		draw_colored_polygon(PackedVector2Array([at + wide * 71.0, at + thin * 71.0, at + out * lerpf(56.0, 43.0, bite)]), Color(1.0, 0.30, 0.30, 0.95 * _shown))


func _no_way(at: Vector2) -> void:
	draw_arc(at, 62.0, 0.0, TAU, 48, Color(Water.RED, 0.75 * _shown), 3.0, true)
	Soft.line(self, at + Vector2(-42.0, -42.0), at + Vector2(42.0, 42.0), Color(Water.RED, 0.75 * _shown), 3.0)
