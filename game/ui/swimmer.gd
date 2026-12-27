class_name Swimmer
extends RefCounted
## Một thân dài. Đầu lái tới đích, thân bám theo đúng vệt đầu đã đi qua, nên rẽ lúc nào cũng mềm.

var head: Vector2
var angle: float = 0.0
var speed: float = 0.0
var length: float
var width: float
var phase_seed: float
var sway: float = 0.10
var beat: float = 6.0
var alert: float = 0.0
var opacity: float = 1.0
## Quãng đầu đã bơi, và mốc mà từ đó thân mới ló ra khỏi chỗ tối. Dùng cho con chui lên từ vực.
var travelled: float = 0.0
var hidden_until: float = -INF
var _trail: PackedVector2Array = PackedVector2Array()
var _phase: float = 0.0

const STEP := 5.0


func _init(at: Vector2, facing: float, body_length: float, body_width: float, own_seed: float) -> void:
	head = at
	angle = facing
	length = body_length
	width = body_width
	phase_seed = own_seed
	var back := Vector2.from_angle(facing + PI) * STEP
	for i in int(length / STEP) + 4:
		_trail.append(at + back * i)


func steer(goal: Vector2, top_speed: float, turn: float, delta: float) -> void:
	var wanted := (goal - head).angle()
	angle += clampf(angle_difference(angle, wanted), -turn * delta, turn * delta)
	speed = lerpf(speed, top_speed * clampf(head.distance_to(goal) / 60.0, 0.25, 1.0), 1.0 - exp(-(3.0 if top_speed < 150.0 else 9.0) * delta))
	_advance(head + Vector2.from_angle(angle) * speed * delta, delta)


## Đặt thẳng đầu vào một chỗ, dùng khi đường đi đã tính sẵn.
func lead(to: Vector2, delta: float) -> void:
	if to.distance_squared_to(head) > 0.01:
		angle = (to - head).angle()
	speed = head.distance_to(to) / maxf(delta, 0.001)
	_advance(to, delta)


func _advance(to: Vector2, delta: float) -> void:
	travelled += head.distance_to(to)
	head = to
	_phase += delta * (beat * (0.35 + speed / 160.0))
	while head.distance_to(_trail[0]) >= STEP:
		_trail.insert(0, _trail[0] + (head - _trail[0]).normalized() * STEP)
		_trail.remove_at(_trail.size() - 1)


## Nằm đúng theo một đường cong từ đầu tới đuôi, dùng cho con đứng tạo dáng thay vì bơi.
func lie(along: Curve2D, delta: float) -> void:
	_phase += delta * beat
	var total := along.get_baked_length()
	for i in _trail.size():
		_trail[i] = along.sample_baked(total * i / (_trail.size() - 1))
	angle = (_trail[0] - _trail[3]).angle()
	head = _trail[0]


## Điểm trên thân tại u, 0 là đầu, 1 là chót đuôi.
func point_at(u: float) -> Vector2:
	var place := clampf(u, 0.0, 1.0) * length / STEP
	var k := mini(int(place), _trail.size() - 2)
	return _trail[k].lerp(_trail[k + 1], place - k)


## Một chỗ trên thân đang uốn: u dọc thân, across là lệch sang bên bao nhiêu điểm.
func spot(u: float, across: float) -> Vector2:
	var along := (point_at(u - 0.04) - point_at(u + 0.04)).normalized()
	var bend := sin(u * 7.5 - _phase + phase_seed * 6.0) * sway * length * 0.16 * (0.12 + 0.88 * u)
	return point_at(u) + along.orthogonal() * (bend + across)


## Khúc thân tại u đã ló ra khỏi chỗ tối bao nhiêu, 0 tới 1.
func shown_at(u: float) -> float:
	return smoothstep(hidden_until, hidden_until + 420.0, travelled - u * length) if hidden_until > -INF else 1.0


## Dựng dải tam giác cho thân. profile(u) cho bề rộng tại u, 0 là đầu, 1 là chót đuôi.
func draw_on(item: RID, count: int, profile: Callable) -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var spine := PackedVector2Array()
	for i in count:
		var u := float(i) / (count - 1)
		var k := mini(int(u * length / STEP), _trail.size() - 2)
		var point := head if i == 0 else point_at(u)
		var along := (_trail[maxi(k - 1, 0)] - _trail[mini(k + 2, _trail.size() - 1)]).normalized()
		var bend := sin(u * 7.5 - _phase + phase_seed * 6.0) * sway * length * 0.16 * (0.12 + 0.88 * u)
		spine.append(point + along.orthogonal() * bend)
	for i in count:
		var u := float(i) / (count - 1)
		var along := (spine[maxi(i - 1, 0)] - spine[mini(i + 1, count - 1)]).normalized()
		var out := shown_at(u)
		var side: Vector2 = along.orthogonal() * width * float(profile.call(u)) * (0.6 + 0.4 * out)
		var tint := Color(alert, fposmod(phase_seed, 1.0), 0.0, opacity * out)
		points.append(spine[i] + side)
		points.append(spine[i] - side)
		uvs.append(Vector2(u, 0.0))
		uvs.append(Vector2(u, 1.0))
		colors.append(tint)
		colors.append(tint)
		if i > 0:
			var b := i * 2
			indices.append_array([b - 2, b - 1, b, b - 1, b + 1, b])
	RenderingServer.canvas_item_add_triangle_array(item, indices, points, colors, uvs)
