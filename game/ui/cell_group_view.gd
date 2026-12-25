class_name CellGroupView
extends Node2D
## Nhóm của người chơi. Con dẫn đầu to và sáng hơn, những con khác bám quanh nó bằng lò xo mềm.

const SIZE := 236.0
const CREST := preload("res://ui/shaders/crest.gdshader")
const CREST_SIZE := 640.0
const BELOW_NAMES := 2
const SHADER := preload("res://ui/shaders/cell.gdshader")

var center: Vector2
var heading: Vector2 = Vector2.RIGHT
var fear: float = 0.0
## Dáng của đầu đàn: 0 tròn như Bản 1, 1 con thoi có đuôi, 2 ba thùy, 3 sao gai.
var form: int = 0
## Tên đầu đàn đang hiện trên màn hình. Luật tính xong cả mùa trước, nên tên chỉ đổi khi diễn tới đó.
var title: String = ""
## Thân của nhóm: Trườn có chân, Vòm có mũ dù, Lướt có cánh. Rỗng là còn là vi khuẩn.
var body: String = ""
## Phái của nhóm. Cả nhóm mọc lao, mọc rễ hoặc mọc mai dần dần.
var kin: String = ""
## Lớn hơn 0 thì cả nhóm đứng thành một hàng dọc, cách nhau chừng này. Bằng 0 là quây quanh đầu đàn.
var rank_gap: float = 0.0
## Hàng đó nằm theo hướng nào.
var rank_way: Vector2 = Vector2.DOWN
var cells: Array[Dictionary] = []
## Đầu đàn đã hóa hình sau khi hạ Kẻ Nuốt: 0 là chưa, 1 là dáng mới đã xòe hết.
var risen: float = 0.0
var flare: float = 0.0
var _crest: ColorRect
var _noise: Texture2D
var _clock: float = 0.0
var _speed: float = 0.0


func setup(at: Vector2, noise: Texture2D, count: int = 1, shape: int = 0, led: bool = true) -> void:
	center = at
	_noise = noise
	form = shape
	for i in count:
		_add_cell(at + Vector2.from_angle(i * 2.39) * 60.0 * float(i > 0), 1.0)
	if led and count > 0:
		_crown_now()


## Khoác thân và phái có sẵn. Thứ nào mới đổi thì mọc ra từ từ.
func wear(new_body: String, new_kin: String) -> void:
	for cell in cells:
		cell.body = 0.0 if new_body != body else cell.body
		cell.kin = 0.0 if new_kin != kin else cell.kin
	body = new_body
	kin = new_kin


## Nhóm mới gây lại từ một con ở nhóm khác bơi sang.
func found(from: Vector2, to: Vector2) -> void:
	center = to
	title = ""
	_add_cell(from, 0.8).pulse = 1.0


func _add_cell(at: Vector2, grown: float) -> Dictionary:
	var rect := ColorRect.new()
	rect.size = Vector2(SIZE, SIZE)
	rect.pivot_offset = rect.size * 0.5
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := ShaderMaterial.new()
	skin.shader = SHADER
	skin.set_shader_parameter("noise_tex", _noise)
	skin.set_shader_parameter("seed", 3.7 + cells.size() * 2.31)
	rect.material = skin
	skin.set_shader_parameter("form", form)
	add_child(rect)
	var cell := {"node": rect, "skin": skin, "at": at, "speed": Vector2.ZERO, "grown": grown,
		"pulse": 0.0, "pinch": 0.0, "turn": Vector2.RIGHT, "crown": 0.0, "crown_to": 0.0, "body": 0.0, "kin": 0.0}
	cells.append(cell)
	return cell


func _crown_now() -> void:
	cells[0].crown = 1.0
	cells[0].crown_to = 1.0


## Con đứng đầu lớn lên và đổi dáng, thành đầu đàn mới.
func crown() -> void:
	if cells.is_empty():
		return
	cells[0].crown_to = 1.0
	cells[0].pulse = 1.0


## Vẽ thêm dáng mới sau lưng đầu đàn. Đầu đàn chết thì dáng đó mất theo.
func _show_crest() -> void:
	var on: bool = risen > 0.0 and not cells.is_empty() and cells[0].crown > 0.5
	if on and _crest == null:
		_crest = ColorRect.new()
		_crest.size = Vector2(CREST_SIZE, CREST_SIZE)
		_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var skin := ShaderMaterial.new()
		skin.shader = CREST
		skin.set_shader_parameter("noise_tex", _noise)
		skin.set_shader_parameter("form", form)
		_crest.material = skin
		add_child(_crest)
		move_child(_crest, 0)
		# Nằm dưới lớp đường đi, để vây không che số và tên của nhóm
		if z_index > BELOW_NAMES:
			_crest.z_index = BELOW_NAMES - z_index
	if _crest == null:
		return
	_crest.visible = on
	if on:
		_crest.position = cells[0].at - _crest.size * 0.5
		var skin: ShaderMaterial = _crest.material
		skin.set_shader_parameter("clock", _clock)
		skin.set_shader_parameter("grown", risen)
		skin.set_shader_parameter("flare", flare)
		skin.set_shader_parameter("heading", cells[0].turn)


## Bơi theo đường, chậm lúc bắt đầu và lúc tới nơi.
func travel(points: PackedVector2Array, seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void: _go(Water.along(points, t)), 0.0, 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween.finished


func _go(to: Vector2) -> void:
	if to.distance_squared_to(center) > 0.5:
		heading = heading.slerp((to - center).normalized(), 0.18).normalized()
	center = to


func gulp() -> void:
	cells[0].pulse = 1.0


## Cả nhóm nháy nhẹ ngay lúc bấm, để biết lệnh đã tới, trước khi kịp bơi.
func answer() -> void:
	for cell in cells:
		cell.pulse = maxf(cell.pulse, 0.45)


## Con dẫn đầu thắt eo rồi tách làm hai.
func split() -> void:
	var parent := cells[0]
	var tween := create_tween()
	tween.tween_method(func(q: float) -> void: parent.pinch = q, 0.0, 1.0, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	var side: Vector2 = parent.turn * SIZE * 0.5 * 0.30
	parent.pinch = 0.0
	var child := _add_cell(parent.at - side, 0.80)
	child.speed = -side * 2.0
	child.pulse = 0.8
	parent.at += side
	parent.speed = side * 2.0
	parent.grown = 0.84


## Bớt đi mấy con, nếu mất đầu đàn thì nó đi trước. Trả về chỗ chúng vừa ở để máu loang ra từ đó.
## into là miệng kẻ nuốt chúng, INF là tan ra tại chỗ.
func lose(count: int, leader_first: bool = false, into: Vector2 = Vector2.INF) -> Array[Vector2]:
	var places: Array[Vector2] = []
	for i in count:
		if cells.is_empty():
			break
		var cell: Dictionary = cells.pop_front() if leader_first and i == 0 else cells.pop_back()
		places.append(cell.at)
		var tween := create_tween()
		if into != Vector2.INF:
			tween.tween_property(cell.node, "position", into - cell.node.size * 0.5, 0.28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(cell.node, "modulate:a", 0.0, 1.5 if leader_first and i == 0 else 0.35)
		tween.tween_callback(cell.node.queue_free)
	return places


## Thêm một con từ một chỗ khác bơi về với nhóm.
func join(at: Vector2) -> void:
	_add_cell(at, 0.6).pulse = 1.0


func reborn(at: Vector2) -> void:
	center = at
	var cell := _add_cell(at, 0.05)
	cell.pulse = 1.0
	_crown_now()


func _process(delta: float) -> void:
	_clock += delta
	var before := center
	for i in cells.size():
		var cell := cells[i]
		var ring := 0.0 if i == 0 else (84.0 if form == 0 else 100.0) + 10.0 * i
		var spin := _clock * 0.16 + i * 2.39
		var place := center + Vector2.from_angle(spin) * ring * (1.0 - 0.28 * fear)
		place += Vector2(sin(_clock * 0.9 + i * 1.7), cos(_clock * 0.7 + i * 2.3)) * 7.0
		if rank_gap > 0.0:
			place = center + rank_way * (i - (cells.size() - 1) * 0.5) * rank_gap * (1.0 - 0.22 * fear) + rank_way.orthogonal() * sin(_clock * 0.9 + i * 1.7) * 9.0
		cell.speed += (place - cell.at) * (34.0 if i == 0 else 15.0 - i) * delta
		cell.speed *= exp(-(9.0 if i == 0 else 5.2) * delta)
		cell.at += cell.speed * delta * 3.2
		cell.grown = lerpf(cell.grown, 1.0, 1.0 - exp(-0.9 * delta))
		cell.pulse = move_toward(cell.pulse, 0.0, delta * 1.5)
		var fast := clampf(cell.speed.length() / 150.0, 0.0, 1.0)
		if cell.speed.length() > (60.0 if rank_gap > 0.0 else 6.0):
			cell.turn = (cell.turn as Vector2).slerp(cell.speed.normalized(), 1.0 - exp(-5.0 * delta)).normalized()
		elif rank_gap > 0.0:
			cell.turn = (cell.turn as Vector2).slerp(Vector2.RIGHT, 1.0 - exp(-6.0 * delta)).normalized()
		cell.crown = move_toward(cell.crown, cell.crown_to, delta * 0.7)
		cell.body = move_toward(cell.body, float(body != ""), delta * 0.8)
		cell.kin = move_toward(cell.kin, float(kin != ""), delta * 0.8)
		var big: float = lerpf(0.70, 1.0 if form == 0 else 1.18, smoothstep(0.0, 1.0, cell.crown)) * (1.0 + 0.30 * risen * cell.crown) * cell.grown * (1.0 + 0.10 * cell.pulse)
		var node: ColorRect = cell.node
		node.position = cell.at - node.size * 0.5
		node.scale = Vector2(big, big)
		var skin: ShaderMaterial = cell.skin
		skin.set_shader_parameter("clock", _clock)
		skin.set_shader_parameter("heading", cell.turn)
		skin.set_shader_parameter("speed", fast)
		skin.set_shader_parameter("pinch", cell.pinch)
		skin.set_shader_parameter("pulse", cell.pulse)
		skin.set_shader_parameter("fear", fear)
		skin.set_shader_parameter("leader", cell.crown)
		skin.set_shader_parameter("crawler", cell.body if body == "crawler" else 0.0)
		skin.set_shader_parameter("dome", cell.body if body == "dome" else 0.0)
		skin.set_shader_parameter("glider", cell.body if body == "glider" else 0.0)
		skin.set_shader_parameter("carapace", cell.kin if kin == Kins.SHELL else 0.0)
		skin.set_shader_parameter("lance", cell.kin if kin == Kins.LANCE else 0.0)
		skin.set_shader_parameter("root", cell.kin if kin == Kins.ROOT else 0.0)
		skin.set_shader_parameter("maw", cell.kin if kin == Kins.MAW else 0.0)
		skin.set_shader_parameter("bloom", cell.kin if kin == Kins.BLOOM else 0.0)
	_show_crest()
	_speed = before.distance_to(center) / maxf(delta, 0.001)
