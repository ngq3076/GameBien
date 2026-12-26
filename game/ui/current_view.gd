class_name CurrentView
extends Node2D
## Dòng nước: những sợi mờ chạy từ ô này sang ô kế, đúng theo hướng nước mà luật dùng để đẩy vết.
##
## Cả bản đồ là một lưới dựng một lần, shader lo phần chuyển động, nên không tốn thêm gì khi chơi.

const SHADER := preload("res://ui/shaders/current.gdshader")
const MOST := 16
const PER_AREA := 8
## Hai điểm liền nhau trên một sợi cách chừng này.
const STEP := 26.0
## Nửa bề ngang của cả chùm ở chỗ hẹp giữa hai ô.
const WAIST := 58.0
## Nhạt và xanh hơn viền các ô bơi tới được, để hai thứ không tranh nhau.
const WATER := Color(0.52, 0.86, 0.93)
const BLOOD := Color(1.0, 0.36, 0.34)
const VENOM := Color(0.80, 0.70, 1.0)
const CALM := 0.46
const BRIGHT := 0.80

## Ô đang rê chuột vào: nước từ đó chảy đi đâu thì sáng hẳn lên.
var asked: String = ""
## Ô đang có máu, có nọc trên màn hình: sợi chảy ra từ đó nhuốm màu của vết.
var stained: Dictionary[String, Color] = {}
var _board: Board
var _order: Array[String] = []
var _tone: Array[Vector4] = []
var _skin := ShaderMaterial.new()


func setup(board: Board) -> void:
	_board = board
	_order.assign(board.areas.keys())
	for i in MOST:
		_tone.append(Vector4(WATER.r, WATER.g, WATER.b, CALM))
	_skin.shader = SHADER
	material = _skin
	var web := MeshInstance2D.new()
	web.mesh = _weave(threads(board))
	web.use_parent_material = true
	add_child(web)


## drift và clock lấy từ biển để sợi nước và bụi chạy cùng một nhịp.
func frame(drift: float, clock: float, zoom: float, delta: float) -> void:
	for i in _order.size():
		var id := _order[i]
		var tint: Color = stained.get(id, WATER)
		var want := Vector4(tint.r, tint.g, tint.b, BRIGHT if id == asked else (0.62 if stained.has(id) else CALM))
		_tone[i] = _tone[i].lerp(want, 1.0 - exp(-5.0 * delta))
	_skin.set_shader_parameter("tone", _tone)
	_skin.set_shader_parameter("drift", drift)
	_skin.set_shader_parameter("clock", clock)
	_skin.set_shader_parameter("thick", 1.0 / zoom)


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
			all.append({"from": id, "points": points, "seed": rng.randf(), "weight": 0.55 if still else 1.0})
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
		for i in range(1, rng.randi_range(6, 11)):
			spine.append(onward[i])
	spine = _soften(_even(spine), 5)
	var points := PackedVector2Array()
	var wave := rng.randf() * TAU
	for i in spine.size():
		var ahead := (spine[mini(i + 1, spine.size() - 1)] - spine[maxi(i - 1, 0)]).normalized()
		# Trong ô thì chùm xòe theo bề rộng của ô, giữa hai ô thì thắt lại
		var wide := maxf(WAIST, maxf(here * 0.66 * _near(spine[i], road[0], here), there * 0.60 * _near(spine[i], middle, there)))
		points.append(spine[i] + ahead.orthogonal() * (side * wide + 9.0 * sin(i * 0.22 + wave)))
	if board.flows_to(to) == "":
		points = _swallow(points, middle, there * rng.randf_range(0.55, 0.85), rng.randf_range(0.5, 0.9))
	return _soften(points, 3)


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
			var fade := Color(1.0, 1.0, 1.0, thread.weight * smoothstep(0.0, 0.22, t) * smoothstep(1.0, 0.70, t))
			if i > 0:
				gone += points[i].distance_to(points[i - 1])
				var last := spots.size()
				order.append_array(PackedInt32Array([last - 2, last - 1, last, last - 1, last + 1, last]))
			for side: float in [-1.0, 1.0]:
				spots.append(points[i])
				marks.append(Vector2(gone, side))
				fades.append(fade)
				extra.append_array(PackedFloat32Array([ahead.x, ahead.y, _order.find(thread.from), thread.seed]))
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
