class_name PreviewView
extends Node2D
## Rê chuột vào một ô là thấy trước mùa sau: mình đi đâu, máu trôi tới đâu, bầy săn tìm tới đâu.

## Quầng sáng chạy vào đàn mất mấy giây, và chữ nổi ở lại mấy giây.
const GATHER := 1.0
const RISE := 1.5
## Màu của nhà.
const HOME := Color(0.52, 1.0, 0.62)
## Tên né một khung thì đi xa chừng này điểm màn hình là cùng, tính cho mỗi chiều.
const DODGE := 130.0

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
var _crack: float = 0.0
var _crack_at: Vector2
var _snare: float = 0.0
var _snare_at: Vector2
var _snare_wide: float = 0.0
## Bẫy đã sập hay còn đang há chờ.
var _snare_shut: bool = false
## Quầng sáng của một ô đang chạy vào đàn: {at, reach, to, age}.
var _flows: Array[Dictionary] = []
## Chữ nổi lên rồi tan, như "+1": {at, text, age}.
var _rises: Array[Dictionary] = []
## Chỗ đã có chữ trong khung hình này, để tên sau né tên trước.
var _taken: Array[Rect2] = []
## Chỗ sắp lao vọt qua, rỗng là bơi thẳng.
var _via: String = ""
var _tap: float = 0.0
var _tap_at: Vector2
## Độ phóng của máy quay, để chữ và nét vẽ luôn to như nhau trên màn hình.
var zoom: float = 1.0
var big_text: bool = false
## Chỗ người dẫn đường đang chỉ vào. INF là không chỉ.
var pointer: Vector2 = Vector2.INF
var pointer_reach: float = 60.0
## Nhóm của mình đang ở đâu, để vẽ vòng nét đứt quanh nó. INF là không vẽ.
var me: Vector2 = Vector2.INF
## Những ô là nhà của thân đang nuôi, có quầng sáng riêng.
var homes: Array[String] = []

## Những ô luôn hiện tên, và tên đó rõ tới đâu: chỗ bơi tới được thì rõ nhất.
var places: Dictionary[String, float] = {}
## Dòng nhỏ dưới tên ô: kiểu nước, hoặc lao tới được.
var notes: Dictionary[String, String] = {}
## Chữ gắn vào thứ không phải ô: bầy săn, và những thứ được gọi tên trong cảnh truyện. {at, name, note, tone}
var labels: Array[Dictionary] = []
## Bảng và khung chữ trên màn hình mà tên phải né, tính bằng điểm màn hình.
var walls: Array[Rect2] = []

## Tên chỗ, tên bầy và số nhóm. Đứng trước tấm kính của Lens nên hạ độ nét của biển thì chữ vẫn sắc.
var captions := Node2D.new()

const PLAIN := preload("res://art/fonts/BeVietnamPro-Regular.ttf")


func setup(board: Board) -> void:
	_board = board
	captions.draw.connect(_write)


func offer(from: String, choices: Array[String]) -> void:
	_from = from
	_choices = choices


## via là ô sẽ lao vọt qua, rỗng là bơi thẳng.
func show_forecast(target: String, forecast: Dictionary, refused: String, via: String = "") -> void:
	if target != _target:
		_shown = 0.0
	_via = via
	_target = target
	_forecast = forecast
	_refused = refused


## Một vòng gợn ở chỗ vừa bấm.
func tap(at: Vector2) -> void:
	_tap_at = at
	_tap = 1.0


## Quầng sáng quanh một ô co lại rồi chạy vào đàn.
func gather(at: Vector2, reach: float, to: Vector2) -> void:
	_flows.append({"at": at, "reach": reach, "to": to, "age": 0.0})


func rise(at: Vector2, text: String) -> void:
	_rises.append({"at": at, "text": text, "age": 0.0})


func clear() -> void:
	_target = ""
	_forecast = {}
	_choices = []


func _process(delta: float) -> void:
	_clock += delta
	_shown = minf(_shown + delta * 5.0, 1.0)
	_tap = move_toward(_tap, 0.0, delta * 1.8)
	_wall = move_toward(_wall, 0.0, delta * 0.7)
	_crack = move_toward(_crack, 0.0, delta * 0.45)
	_snare = move_toward(_snare, 0.0, delta * 0.8)
	_flows = _older(_flows, delta, GATHER)
	_rises = _older(_rises, delta, RISE)
	queue_redraw()
	captions.queue_redraw()


static func _older(things: Array[Dictionary], delta: float, most: float) -> Array[Dictionary]:
	for one in things:
		one.age += delta
	return things.filter(func(one: Dictionary) -> bool: return one.age < most)


func _draw() -> void:
	for id in homes:
		_halo(_board.position(id), float(_board.areas[id].radius))
	for one in _flows:
		_flow_in(one)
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
	if me != Vector2.INF:
		_ring(me)
	if _target != "":
		_flow(_target)
	if _target != "" and _refused != "":
		_no_way(_board.position(_target))
	elif _target != "" and _target != _from:
		_dots(Water.route(_board, [_from, _target] if _via == "" else [_from, _via, _target]), Water.GOLD, 0.20, 1.0)
	for one: Dictionary in _forecast.get("report", []):
		match one.type:
			"drift":
				_drift_step(one, Color(1.0, 0.36, 0.34))
			"hunter", "scared":
				_hunter_step(one)
			"clean":
				_drain(_board.position(one.at))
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
	_taken.assign(walls)
	if _target != "":
		_name(_target, Color(0.90, 0.97, 0.98), _shown)
	for id in places:
		if id != _target:
			_name(id, Water.GOLD if id == _board.data.nest else Color(0.80, 0.92, 0.95), 0.86 * places[id])
	for one in labels:
		_words(one.at, one.name, one.tone, 0.9, one.note)
	for one in _rises:
		var t: float = one.age / RISE
		_words(one.at + Vector2(0.0, -60.0 - 70.0 * t) / zoom, one.text, Water.GOLD.lightened(0.3), smoothstep(1.0, 0.6, t), "", 1.7)


## Vòng nét đứt quay chầm chậm quanh nhóm đang chọn.
func _ring(at: Vector2) -> void:
	for i in 16:
		var a := i * TAU / 16.0 + _clock * 0.25
		Soft.line(self, at + Vector2.from_angle(a) * 132.0, at + Vector2.from_angle(a + 0.24) * 132.0, Color(Water.GOLD, 0.95), 3.2 / zoom)


## Nhà của thân đang nuôi: một quầng rộng thở chầm chậm quanh ô, khác hẳn viền của chỗ bơi tới được.
func _halo(at: Vector2, wide: float) -> void:
	var breath := 1.0 + 0.02 * sin(_clock * 1.4 + at.x)
	for i in 4:
		draw_arc(at, wide * (0.80 + 0.07 * i) * breath, 0.0, TAU, 72, Color(HOME, 0.018 - 0.004 * i), wide * 0.09, true)
	draw_arc(at, wide * 0.80 * breath, 0.0, TAU, 72, Color(HOME, 0.55), 2.4, true)


func _flow_in(one: Dictionary) -> void:
	var t := smoothstep(0.0, 1.0, float(one.age) / GATHER)
	for i in 26:
		var a := i * TAU / 26.0 + 0.8 * t
		var late := clampf(t * 1.35 - 0.35 * fposmod(i * 0.618, 1.0), 0.0, 1.0)
		var spot: Vector2 = (one.at + Vector2.from_angle(a) * float(one.reach) * 0.80).lerp(one.to, late)
		var power := sin(PI * clampf(t * 0.94 + 0.06, 0.0, 1.0))
		Soft.dot(self, spot, 16.0, Color(HOME, 0.16 * power))
		Soft.dot(self, spot, 5.5, Color(HOME, 0.95 * power))


## Tên ô, đặt ở mép trên của ô.
func _name(id: String, tone: Color, alpha: float) -> void:
	var middle := _board.position(id)
	var at := middle + Vector2(0.0, -minf(float(_board.areas[id].radius) * 0.62, 150.0))
	var note: String = notes.get(id, "")
	var line := (22.0 if note != "" else 0.0) / zoom
	if pointer.distance_to(middle) < 5.0 or (pointer != Vector2.INF and pointer.distance_to(me) < 5.0 and pointer.distance_to(middle) < 200.0):
		# Mũi tên đang đứng ở phía trên, tên ô xuống dưới cho khỏi đè
		at = pointer + Vector2(0.0, maxf(pointer_reach, 132.0 if me.distance_to(middle) < 200.0 else 0.0) + 30.0 / zoom)
	elif me.distance_to(middle) < 200.0:
		at.y = me.y - 132.0 - 14.0 / zoom - line
	_words(at, _board.areas[id].name, tone, alpha, note)


## Một hoặc hai dòng chữ gắn vào một chỗ trong biển, tự né các khung trên màn hình và né những tên đã viết.
func _words(at: Vector2, text: String, tone: Color, alpha: float, note: String = "", grow: float = 1.0) -> void:
	var size := int((24 if big_text else 18) * grow)
	var small := 19 if big_text else 15
	var wide := PLAIN.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var under := PLAIN.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x if note != "" else 0.0
	var room := Vector2(maxf(wide, under) + 12.0, size + 8.0 + (small + 5.0 if note != "" else 0.0))
	var pin := captions.transform * at
	var box := Rect2(pin - Vector2(room.x * 0.5, size + 2.0), room)
	at += dodge(box, _taken, captions.get_viewport_rect().size) / zoom
	_taken.append(Rect2(captions.transform * at - Vector2(room.x * 0.5, size + 2.0), room))
	captions.draw_set_transform(at, 0.0, Vector2.ONE / zoom)
	_line(Vector2(-wide * 0.5, 0.0), text, size, tone, alpha)
	if note != "":
		_line(Vector2(-under * 0.5, small + 5.0), note, small, tone.lerp(Color(0.72, 0.86, 0.88), 0.5), alpha * 0.72)
	captions.draw_set_transform(Vector2.ZERO)


func _line(at: Vector2, text: String, size: int, tone: Color, alpha: float) -> void:
	captions.draw_string_outline(PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, Color(0.0, 0.03, 0.05, 0.8 * alpha))
	captions.draw_string(PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(tone, alpha))


## Dời một khung chữ quãng ngắn nhất để nó không nằm dưới tấm nào mà vẫn trong màn hình. Không có chỗ thì đứng yên.
static func dodge(box: Rect2, away: Array[Rect2], view: Vector2) -> Vector2:
	if not away.any(func(one: Rect2) -> bool: return one.intersects(box)):
		return Vector2.ZERO
	var near := away.filter(func(one: Rect2) -> bool: return one.grow(DODGE).intersects(box))
	var across: Array[float] = [0.0]
	var down: Array[float] = [0.0]
	for one: Rect2 in near:
		across.append_array([one.position.x - box.end.x - 0.05, one.end.x - box.position.x + 0.05])
		down.append_array([one.position.y - box.end.y - 0.05, one.end.y - box.position.y + 0.05])
	var best := Vector2.INF
	var screen := Rect2(Vector2.ZERO, view)
	for x in across:
		for y in down:
			var by := Vector2(x, y)
			if by.length() >= best.length() or by.length() > 2.0 * DODGE:
				continue
			var there := Rect2(box.position + by, box.size)
			if screen.encloses(there) and not near.any(func(one: Rect2) -> bool: return one.intersects(there)):
				best = by
	return best if best != Vector2.INF else Vector2.ZERO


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
	_crack = 0.0


## Bầy săn vừa đâm vào vòng đá ở chỗ này: mấy phiến gần đó thụt vào, nứt và lóe lên.
func crack(at: Vector2) -> void:
	_crack = 1.0
	_crack_at = at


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
		var struck := _crack * smoothstep(0.95, 0.25, absf(angle_difference(a, (_crack_at - at).angle())))
		var shove := Transform2D(0.30 * struck * (1.0 if i % 2 == 0 else -1.0), Vector2.ZERO)
		var heart := at + Vector2.from_angle(a) * ring
		for k in 4:
			block[k] = heart + shove * (block[k] - heart) - Vector2.from_angle(a) * 24.0 * struck
		draw_colored_polygon(block, Color(0.30, 0.37, 0.40, 0.62 * power).lerp(Color(0.62, 0.42, 0.34, 0.85), struck))
		if struck > 0.05:
			heart -= Vector2.from_angle(a) * 24.0 * struck
			for k in 3:
				draw_line(heart, block[k] * 0.9 + heart * 0.1, Color(1.0, 0.86, 0.72, struck), 2.2, true)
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
