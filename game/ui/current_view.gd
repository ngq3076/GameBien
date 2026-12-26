class_name CurrentView
extends Node2D
## Dòng nước: ở mỗi ô thỉnh thoảng có một đường mảnh hiện dần theo chiều nước chảy rồi tan.
## Hướng của đường đúng là hướng mà luật dùng để đẩy vết.
##
## Mọi đường có thể có được dựng một lần thành một lưới. Lúc chơi chỉ chọn mỗi ô đang hiện đường nào.

const SHADER := preload("res://ui/shaders/current.gdshader")
const MOST := 16
## Mỗi ô có chừng này đường để chọn, mỗi lúc chỉ hiện một, nên không lần nào giống lần trước.
const PER_AREA := 7
## Hai điểm liền nhau trên một sợi cách chừng này.
const STEP := 26.0
## Nửa bề ngang của cả chùm ở chỗ hẹp giữa hai ô.
const WAIST := 58.0
## Nhạt và xanh hơn viền các ô bơi tới được, để hai thứ không tranh nhau.
const WATER := Color(0.66, 0.84, 0.88)
const BLOOD := Color(1.0, 0.36, 0.34)
const VENOM := Color(0.80, 0.70, 1.0)
const CALM := 0.56
const BRIGHT := 0.95
const MARKED := 0.92
## Một đường sống bao lâu và nghỉ bao lâu, tính bằng giây lúc nước chảy bình thường.
const LIFE := Vector2(4.2, 6.4)
const REST := Vector2(1.6, 4.6)
## Sống tới phần này là lúc đường hiện đủ từ đầu tới cuối.
const WHOLE := 0.55
## Biển trôi được chừng này trong một giây bình thường.
const PACE := 0.42

## Ô đang rê chuột vào: nước từ đó chảy đi đâu thì sáng hẳn lên.
var asked: String = ""
## Ô đang có máu, có nọc trên màn hình: đường chảy ra từ đó nhuốm màu của vết.
var stained: Dictionary[String, Color] = {}
var _board: Board
var _order: Array[String] = []
var _tone: Array[Vector4] = []
## Mỗi ô: đường đang hiện, đã sống được mấy phần, và độ rõ lúc này.
var _now: Array[Vector4] = []
var _age: Array[float] = []
var _life: Array[float] = []
var _dice := RandomNumberGenerator.new()
var _flowed: float = 0.0
var _skin := ShaderMaterial.new()


func setup(board: Board) -> void:
	_board = board
	_dice.seed = 23
	_order.assign(board.areas.keys())
	for i in MOST:
		_tone.append(Vector4(WATER.r, WATER.g, WATER.b, CALM))
		_now.append(Vector4(_dice.randi_range(0, PER_AREA - 1), 0.0, 0.0, 0.0))
		_life.append(_dice.randf_range(LIFE.x, LIFE.y))
		# Mỗi ô bắt đầu lệch nhau, để không cùng hiện cùng tan
		_age.append(-_dice.randf_range(0.0, 5.0))
	_skin.shader = SHADER
	material = _skin
	var web := MeshInstance2D.new()
	web.mesh = _weave(_strands(threads(board)))
	web.use_parent_material = true
	add_child(web)


## drift và clock lấy từ biển. Qua mùa nước chảy nhanh thì đường cũng hiện và tan nhanh theo.
func frame(drift: float, clock: float, zoom: float, delta: float) -> void:
	var passed := maxf(0.0, drift - _flowed) / PACE
	_flowed = drift
	for i in _order.size():
		var id := _order[i]
		var tint: Color = stained.get(id, WATER)
		var want := Vector4(tint.r, tint.g, tint.b, BRIGHT if id == asked else (MARKED if stained.has(id) else CALM))
		_tone[i] = _tone[i].lerp(want, 1.0 - exp(-5.0 * delta))
		_live(i, passed)
	_skin.set_shader_parameter("tone", _tone)
	_skin.set_shader_parameter("now", _now)
	_skin.set_shader_parameter("clock", clock)
	_skin.set_shader_parameter("thick", 1.0 / zoom)


## Đường ở ô này đang rõ tới đâu, 0 là không có gì.
func strength(id: String) -> float:
	var i := _order.find(id)
	return _tone[i].w * _now[i].z


## Tuổi âm là đang nghỉ. Hết nghỉ thì bốc một đường khác với lần trước.
func _live(i: int, passed: float) -> void:
	if _order[i] == asked:
		# Đang hỏi thì đường mọc ra cho đủ rồi ở yên đó, đang tan dở thì hiện lại
		_age[i] = move_toward(maxf(_age[i], 0.0), _life[i] * WHOLE, passed * 2.5)
	else:
		_age[i] += passed
	if _age[i] >= _life[i]:
		_age[i] = -_dice.randf_range(REST.x, REST.y)
		_life[i] = _dice.randf_range(LIFE.x, LIFE.y)
		_now[i].x = float((int(_now[i].x) + _dice.randi_range(1, PER_AREA - 1)) % PER_AREA)
	if _age[i] < 0.0:
		_now[i].z = 0.0
		return
	var part := _age[i] / _life[i]
	_now[i].y = part
	_now[i].z = smoothstep(0.0, 0.16, part) * smoothstep(1.0, 0.62, part)


## Mọi sợi nước của một bản đồ: chảy ra từ ô nào, và đi qua những điểm nào theo đúng chiều chảy.
static func threads(board: Board) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var all: Array[Dictionary] = []
	for id: String in board.areas:
		for i in PER_AREA:
			var side := (i + rng.randf_range(0.15, 0.85)) / PER_AREA * 2.0 - 1.0
			var still := board.flows_to(id) == ""
			var points := _pool(board, id, side, rng) if still else _run(board, id, side, rng)
			all.append({"from": id, "points": points, "index": i, "seed": rng.randf(), "weight": 0.8 if still else 1.0})
	return all


## Nước đứng thì chỉ xoay quanh chỗ của nó, không sợi nào đi ra.
static func _pool(board: Board, id: String, side: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var reach := float(board.areas[id].radius) * lerpf(0.36, 0.82, (side + 1.0) * 0.5)
	var middle := board.position(id) + Vector2.from_angle(rng.randf() * TAU) * reach * 0.16
	var points := _coil(middle, reach, reach * rng.randf_range(0.62, 0.80), rng.randf() * TAU, rng.randf_range(0.22, 0.42))
	# Méo đi một chút, tròn vành vạnh thì trông như vòng của một cái nút
	for i in points.size():
		points[i] += (points[i] - middle) * 0.13 * sin((points[i] - middle).angle() * 2.0 + side * 5.0)
	return points


## Một sợi đi từ trong ô, thắt lại ở giữa đường, xòe ra ở ô kế rồi lượn tiếp theo nước ở đó.
static func _run(board: Board, id: String, side: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var to := board.flows_to(id)
	var here := float(board.areas[id].radius)
	var there := float(board.areas[to].radius)
	var road := Water.path(board, id, to)
	var spine := PackedVector2Array([road[0] - (road[1] - road[0]).normalized() * here * rng.randf_range(0.30, 0.75)])
	spine.append_array(road)
	var middle := board.position(to)
	if board.flows_to(to) != "":
		var onward := Water.path(board, to, board.flows_to(to))
		for i in range(1, rng.randi_range(3, 9)):
			spine.append(onward[i])
	spine = _soften(_even(spine), 5)
	var points := PackedVector2Array()
	var wave := rng.randf() * TAU
	for i in spine.size():
		var ahead := (spine[mini(i + 1, spine.size() - 1)] - spine[maxi(i - 1, 0)]).normalized()
		# Trong ô thì chùm xòe theo bề rộng của ô, giữa hai ô thì thắt lại
		var wide := maxf(WAIST, maxf(here * 0.66 * _near(spine[i], road[0], here), there * 0.60 * _near(spine[i], middle, there)))
		var next := spine[i] + ahead.orthogonal() * (side * wide + 16.0 * sin(i * 0.19 + wave))
		# Ở phía trong chỗ ngoặt, điểm lệch có thể lùi ngược chiều nước. Bỏ những điểm đó, kẻo đường gập thành móc
		if points.is_empty() or (next - points[-1]).dot(ahead) > STEP * 0.35:
			points.append(next)
	if board.flows_to(to) == "":
		points = _swallow(points, middle, there * rng.randf_range(0.55, 0.85), rng.randf_range(0.5, 0.9))
	return _soften(_even(_soften(_even(points), 14)), 8)


static func _near(at: Vector2, middle: Vector2, reach: float) -> float:
	return smoothstep(1.35, 0.35, at.distance_to(middle) / reach)


## Tới chỗ nước đứng thì cuộn vào trong rồi tan.
static func _swallow(points: PackedVector2Array, middle: Vector2, reach: float, turns: float) -> PackedVector2Array:
	for i in points.size():
		var out := points[i] - middle
		if out.length() < reach:
			var kept := points.slice(0, i)
			kept.append_array(_coil(middle, out.length(), out.length() * 0.35, out.angle(), turns))
			return kept
	return points


static func _coil(middle: Vector2, from: float, to: float, angle: float, turns: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var count := maxi(8, int(turns * TAU * (from + to) * 0.5 / STEP))
	for i in count + 1:
		var t := float(i) / count
		points.append(middle + Vector2.from_angle(angle + t * turns * TAU) * lerpf(from, to, t))
	return points


static func _even(points: PackedVector2Array) -> PackedVector2Array:
	var total := 0.0
	for i in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	var count := maxi(2, int(total / STEP))
	var out := PackedVector2Array()
	for i in count + 1:
		out.append(Water.along(points, float(i) / count))
	return out


static func _soften(points: PackedVector2Array, times: int) -> PackedVector2Array:
	for k in times:
		var before := points.duplicate()
		for i in range(1, points.size() - 1):
			points[i] = (before[i - 1] + before[i] * 2.0 + before[i + 1]) * 0.25
	return points


## BẢN NHÁP. Mỗi sợi: lệch ngang lúc xòe, bắt đầu và kết thúc ở phần nào của đường, trễ bao nhiêu, đậm bao nhiêu, dày bao nhiêu.
const LOOKS: Dictionary[String, Array] = {
	"0": [[0.0, 0.0, 1.0, 0.0, 1.0, 1.0]],
	"A": [[-27.0, 0.10, 0.84, 0.12, 0.75, 0.85], [0.0, 0.0, 1.0, 0.0, 1.0, 1.0], [23.0, 0.24, 0.95, 0.20, 0.7, 0.8]],
	"B": [[-54.0, 0.18, 0.72, 0.18, 0.55, 0.75], [-31.0, 0.04, 0.90, 0.06, 0.85, 0.9], [-11.0, 0.26, 1.0, 0.22, 0.7, 0.8], [8.0, 0.0, 0.82, 0.0, 1.0, 1.0], [30.0, 0.32, 0.97, 0.26, 0.65, 0.75], [52.0, 0.10, 0.64, 0.12, 0.5, 0.7]],
	"C": [[0.0, 0.0, 1.0, 0.0, 0.42, 9.0], [-30.0, 0.12, 0.88, 0.12, 0.6, 0.8], [3.0, 0.02, 1.0, 0.03, 0.75, 0.9], [31.0, 0.25, 0.95, 0.20, 0.55, 0.75]],
}


static func _look() -> String:
	for one in OS.get_cmdline_user_args():
		if one.begins_with("kieu="):
			return one.get_slice("=", 1)
	return "B"


static func _strands(all: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for thread in all:
		var points: PackedVector2Array = thread.points
		var last := points.size() - 1
		var flip := 1.0 if thread.seed > 0.5 else -1.0
		var number := 0
		var wide: float = {"B1": 1.4, "B2": 1.85}.get(_look(), 1.0)
		for strand: Array in LOOKS[_look().left(1)]:
			var line := PackedVector2Array()
			for i in range(int(strand[1] * last), int(strand[2] * last) + 1):
				var t := float(i) / last
				var ahead := (points[mini(i + 1, last)] - points[maxi(i - 1, 0)]).normalized()
				# Xòe ở hai đầu, chụm lại ở giữa đường, và không sợi nào song song hẳn với sợi kia
				var spread: float = strand[0] * flip * wide * (lerpf(1.0, 0.42 if wide == 1.0 else 0.62, sin(t * PI)) + 0.22 * sin(t * 7.0 + number * 2.1 + thread.seed * 9.0))
				var next := points[i] + ahead.orthogonal() * spread
				if line.is_empty() or (next - line[-1]).dot(ahead) > 4.0:
					line.append(next)
			if line.size() > 4:
				var one := thread.duplicate()
				one.points = _soften(_even(_soften(line, 4)), 4)
				one.weight = thread.weight * strand[4]
				one.late = strand[3]
				one.stout = strand[5]
				one.seed = thread.seed + number * 0.012
				out.append(one)
			number += 1
	return out


func _weave(all: Array[Dictionary]) -> ArrayMesh:
	var spots := PackedVector2Array()
	var marks := PackedVector2Array()
	var fades := PackedColorArray()
	var extra := PackedFloat32Array()
	var order := PackedInt32Array()
	for thread in all:
		var points: PackedVector2Array = thread.points
		var gone := 0.0
		for i in points.size():
			var ahead := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized().orthogonal()
			var t := float(i) / (points.size() - 1)
			var fade := Color(t, thread.late, thread.stout / 12.0, thread.weight * smoothstep(0.0, 0.25, t) * smoothstep(1.0, 0.72, t))
			if i > 0:
				gone += points[i].distance_to(points[i - 1])
				var last := spots.size()
				order.append_array(PackedInt32Array([last - 2, last - 1, last, last - 1, last + 1, last]))
			for side: float in [-1.0, 1.0]:
				spots.append(points[i])
				marks.append(Vector2(gone, side))
				fades.append(fade)
				extra.append_array(PackedFloat32Array([ahead.x, ahead.y, _order.find(thread.from) * PER_AREA + thread.index, thread.seed]))
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = spots
	parts[Mesh.ARRAY_TEX_UV] = marks
	parts[Mesh.ARRAY_COLOR] = fades
	parts[Mesh.ARRAY_CUSTOM0] = extra
	parts[Mesh.ARRAY_INDEX] = order
	var web := ArrayMesh.new()
	web.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return web
