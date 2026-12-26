class_name BloodView
extends Node2D
## Một loại vết, Máu hoặc nọc của Hoa Nọc. Mỗi ô có vết là một đám khói mực gồm nhiều cụm nhỏ, trôi đúng theo luật vết.
##
## Các cụm được cộng dồn vào một khung hình phụ, rồi shader xé mép và tô màu.

const PUFF := preload("res://art/water/puff.png")
const SHADER := preload("res://ui/shaders/blood.gdshader")
const PER_LEVEL := 17
const MAX_PUFFS := 420
## Những cụm không thuộc ô nào, chỉ chảy trong cảnh ở Cửa Vực.
const STREAM := "stream"
## Cụm to nhất rộng 128 × 1,65 × 1,1, nửa đường chéo là chừng này, cộng 90 cho khói uốn.
const REACH := 255.0

class Puff:
	var at: Vector2
	var anchor: Vector2
	var offset: Vector2
	var path: PackedVector2Array
	var t: float = 1.0
	var pace: float = 1.0
	var lag: float = 0.0
	var strength: float = 0.0
	var target: float = 0.0
	var size: float = 1.0
	var phase: float = 0.0
	var area: String = ""

var _board: Board
var _puffs: Array[Puff] = []
var _mesh: MultiMesh
var _viewport: SubViewport
var _cover: ColorRect
var _skin: ShaderMaterial
var _clock: float = 0.0
## Khung chứa hết các cụm máu, đã nới thêm phần mép bị khói kéo ra.
var _bounds: Rect2
var _rng := RandomNumberGenerator.new()


## poison là nọc: tím nhạt, có gai lấp lánh, để không lẫn với máu kể cả khi người chơi không phân biệt được màu đỏ.
func setup(board: Board, noise: Texture2D, poison: bool = false) -> void:
	_board = board
	_rng.seed = 5
	_viewport = SubViewport.new()
	_viewport.disable_3d = true
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.size = Vector2i(640, 360)
	add_child(_viewport)
	var quad := QuadMesh.new()
	quad.size = Vector2(128.0, 128.0)
	_mesh = MultiMesh.new()
	_mesh.transform_format = MultiMesh.TRANSFORM_2D
	_mesh.use_colors = true
	_mesh.mesh = quad
	_mesh.instance_count = MAX_PUFFS
	_mesh.visible_instance_count = 0
	var cloud := MultiMeshInstance2D.new()
	cloud.multimesh = _mesh
	cloud.texture = PUFF
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	cloud.material = add
	_viewport.add_child(cloud)
	_cover = ColorRect.new()
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skin = ShaderMaterial.new()
	_skin.shader = SHADER
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("smoke_tex", preload("res://art/water/smoke.png"))
	_skin.set_shader_parameter("density_tex", _viewport.get_texture())
	if poison:
		_skin.set_shader_parameter("thin", Vector3(0.62, 0.50, 0.95))
		_skin.set_shader_parameter("thick", Vector3(0.20, 0.10, 0.42))
		_skin.set_shader_parameter("edge", Vector3(0.80, 0.78, 0.95))
		_skin.set_shader_parameter("sting", 1.0)
	_cover.material = _skin
	add_child(_cover)


## Máu loang ra từ một chỗ cho tới khi ô đó đậm đúng bằng số luật báo về.
func raise(area: String, from: Vector2, level: int) -> void:
	var have := _puffs.filter(func(puff: Puff) -> bool: return puff.area == area and puff.target > 0.0).size()
	for i in maxi(level * PER_LEVEL - have, 0):
		var puff := _new_puff(area)
		puff.at = from
		puff.anchor = from.lerp(_board.position(area), 0.45)


## Dòng máu chảy tới Cửa Vực đã làm xong việc dẫn mắt thì tan đi.
func fade_stream() -> void:
	for puff in _puffs:
		if puff.area == STREAM:
			puff.target = 0.0


## Rễ Xương rút máu: cả đám bị hút về một chỗ rồi tan.
func drain(area: String, to: Vector2) -> void:
	for puff in _puffs:
		if puff.area == area and puff.target > 0.0:
			puff.path = PackedVector2Array([puff.at, to])
			puff.offset *= 0.12
			puff.t = 0.0
			puff.pace = 1.0 / 0.9
			puff.lag = _rng.randf() * 0.4
			puff.target = 0.0


## Lùi lại một mùa: xóa hết rồi đặt lại đúng như luật nhớ.
func reset(levels: Dictionary[String, int]) -> void:
	for puff in _puffs:
		puff.target = 0.0
	for area in levels:
		raise(area, _board.position(area), levels[area])


## Cả đám trôi theo dòng tới ô kế. after là số vết luật tính cho mùa sau, trên màn hình phải đúng bằng vậy.
func drift(moves: Array[Dictionary], seconds: float, after: Dictionary[String, int]) -> void:
	# Chia đám trước rồi mới dời. Vừa chia vừa dời thì đám ở trên trôi xuống lại bị đám dưới cuốn đi tiếp
	var clouds: Array = moves.map(func(move: Dictionary) -> Array:
		return _puffs.filter(func(puff: Puff) -> bool: return puff.area == move.from and puff.target > 0.0))
	for k in moves.size():
		var move := moves[k]
		var path := PackedVector2Array()
		if move.to != "":
			path = Water.path(_board, move.from, move.to)
		for puff: Puff in clouds[k]:
			puff.area = move.to if move.to != "" else "gone"
			if path.size() > 1:
				puff.path = path
				puff.t = 0.0
				puff.pace = 1.0 / seconds
				puff.lag = _rng.randf() * 0.30
			else:
				puff.anchor += Vector2(_rng.randf_range(-70.0, 70.0), _rng.randf_range(-20.0, 90.0))
	_trim(after)


## Bớt cho đúng số luật báo. Hai đám gặp nhau thì luật lấy đám đậm hơn chứ không cộng lại.
func _trim(after: Dictionary[String, int]) -> void:
	var left: Dictionary[String, int] = {}
	for id in after:
		left[id] = after[id] * PER_LEVEL
	for puff in _puffs:
		if puff.target > 0.0 and puff.area != STREAM:
			var room: int = left.get(puff.area, 0)
			if room > 0:
				left[puff.area] = room - 1
			else:
				puff.target = 0.0
	for id in left:
		for i in left[id]:
			var puff := _new_puff(id)
			puff.at = _board.position(id)
			puff.anchor = puff.at


## Những ô đang có vết trên màn hình. Hỏi hình chứ không hỏi sổ, vì lúc diễn thì sổ đã đi trước.
func lying() -> Array[String]:
	var found: Array[String] = []
	for puff in _puffs:
		if puff.target > 0.0 and puff.t >= 1.0 and not puff.area in found and _board.areas.has(puff.area):
			found.append(puff.area)
	return found


## Vệt máu mỏng rỉ ra sau con cá, chỉ để nhìn, không tính vào luật.
func bleed(at: Vector2) -> void:
	var puff := _new_puff("trail")
	puff.at = at
	puff.anchor = at
	puff.offset *= 0.16
	puff.size *= 0.55
	puff.strength = 0.13
	puff.target = 0.0


func _new_puff(area: String) -> Puff:
	if _puffs.size() >= MAX_PUFFS:
		_puffs.pop_front()
	var puff := Puff.new()
	puff.area = area
	puff.phase = _rng.randf() * TAU
	puff.offset = Vector2.from_angle(_rng.randf() * TAU) * 104.0 * sqrt(_rng.randf()) * Vector2(1.0, 0.82)
	puff.size = _rng.randf_range(0.75, 1.65)
	puff.target = _rng.randf_range(0.10, 0.19)
	_puffs.append(puff)
	return puff


func frame(camera_at: Vector2, view: Vector2) -> void:
	# Chỉ phủ chỗ có máu, phần biển còn lại khỏi phải tính khói
	var seen := Rect2(camera_at - view * 0.5, view)
	var cloud := _bounds.intersection(seen)
	_cover.visible = cloud.has_area()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if _cover.visible else SubViewport.UPDATE_DISABLED
	_cover.position = cloud.position
	_cover.size = cloud.size
	_skin.set_shader_parameter("camera_at", camera_at)
	_skin.set_shader_parameter("view_size", view)
	var k := 640.0 / view.x
	_viewport.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(320.0, 180.0) - camera_at * k)


func _process(delta: float) -> void:
	_clock += delta
	_skin.set_shader_parameter("clock", _clock)
	var alive: Array[Puff] = []
	for puff in _puffs:
		if puff.t < 1.0:
			puff.t = minf(puff.t + delta * puff.pace, 1.0)
			var t := smoothstep(0.0, 1.0, clampf((puff.t - puff.lag) / (1.0 - puff.lag), 0.0, 1.0))
			puff.anchor = Water.along(puff.path, t)
		var wander := Vector2(sin(_clock * 0.43 + puff.phase * 3.0), cos(_clock * 0.37 + puff.phase * 5.0)) * 17.0
		var goal := puff.anchor + puff.offset * (1.0 - 0.45 * sin(PI * puff.t) * float(puff.t < 1.0)) + wander
		puff.at = puff.at.lerp(goal, 1.0 - exp(-(5.0 if puff.t < 1.0 else 1.5) * delta))
		puff.strength = lerpf(puff.strength, puff.target, 1.0 - exp(-(1.0 if puff.target == 0.0 else 1.7) * delta))
		if puff.target > 0.0 or puff.strength > 0.004:
			alive.append(puff)
	_puffs = alive
	_mesh.visible_instance_count = _puffs.size()
	_bounds = Rect2(_puffs[0].at, Vector2.ZERO) if not _puffs.is_empty() else Rect2()
	for puff in _puffs:
		_bounds = _bounds.expand(puff.at)
	if not _puffs.is_empty():
		_bounds = _bounds.grow(REACH)
	for i in _puffs.size():
		var puff := _puffs[i]
		var grow := puff.size * (1.0 + 0.10 * sin(_clock * 0.6 + puff.phase))
		_mesh.set_instance_transform_2d(i, Transform2D(puff.phase + _clock * 0.05, Vector2(grow, grow), 0.0, puff.at))
		_mesh.set_instance_color(i, Color(1.0, 0.0, 0.0, puff.strength))


## Chỉ để nhìn: một dải máu mỏng chạy dọc một đường, không tính vào luật. Dùng ở đoạn kết.
func stream(path: PackedVector2Array, count: int, seconds: float) -> void:
	for i in count:
		var puff := _new_puff(STREAM)
		puff.path = path
		puff.t = 0.0
		puff.lag = _rng.randf() * 0.55
		puff.pace = 1.0 / seconds
		puff.at = path[0]
		puff.anchor = path[0]
		puff.offset *= 0.55
		puff.target = _rng.randf_range(0.07, 0.14)
