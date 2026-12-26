class_name RimView
extends Node2D
## Miệng hố ở Cửa Vực: nứt ra, đá vỡ bật lên, bụi đáy tỏa ra mỗi lần Kẻ Nuốt cố chui. Vẽ bằng nét, không dùng ảnh.

## Bán kính miệng hố trên bản đồ.
const HOLE := 300.0
## Đã nứt tới đâu, 1 là nứt hẳn.
var crack: float = 0.0
var _middle: Vector2
var _soft: GradientTexture2D
var _stones: Array[Dictionary] = []
## Thân nó, bề rộng dọc thân và quãng đã chui ra, để đổ bóng đúng dưới thân.
var body: Swimmer
var wide: Callable
var pushed: float = 0.0
## Đá kẹp hai bên bụng nó, nằm trên thân.
var wedge := Node2D.new()
var _rng := RandomNumberGenerator.new()


func setup(middle: Vector2) -> void:
	_middle = middle
	position = middle
	_rng.seed = 7
	wedge.z_index = 3
	wedge.draw.connect(_draw_wedge)
	add_child(wedge)
	_soft = GradientTexture2D.new()
	_soft.width = 128
	_soft.height = 128
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	ramp.add_point(0.45, Color(1, 1, 1, 0.42))
	_soft.gradient = ramp


## Một cú va: nứt thêm, bụi và đá bật ra hai bên.
func hit(to: float) -> void:
	create_tween().tween_property(self, "crack", to, 0.22).set_ease(Tween.EASE_OUT)
	for side: float in [-1.0, 1.0]:
		var at := Vector2.from_angle(PI + side * 0.95) * HOLE
		dust(at, 5, 1.0)
		for i in 4:
			_throw(at)


func dust(at: Vector2, many: int, strong: float) -> void:
	for i in many:
		var puff := Sprite2D.new()
		puff.texture = _soft
		puff.position = at + Vector2(_rng.randf_range(-70, 70), _rng.randf_range(-70, 70))
		puff.modulate = Color(0.34, 0.42, 0.44, 0.0)
		puff.scale = Vector2.ONE * _rng.randf_range(0.6, 1.0)
		puff.z_index = 4
		add_child(puff)
		var away := at.normalized() * _rng.randf_range(60, 190) + Vector2(_rng.randf_range(-50, 50), _rng.randf_range(-70, 20))
		var long := _rng.randf_range(1.5, 2.6)
		var t := create_tween().set_parallel()
		t.tween_property(puff, "position", puff.position + away, long).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(puff, "scale", puff.scale * _rng.randf_range(2.2, 3.4), long).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(puff, "modulate:a", 0.42 * strong, 0.16)
		t.tween_property(puff, "modulate:a", 0.0, long - 0.2).set_delay(0.2)
		t.chain().tween_callback(puff.queue_free)


func _throw(at: Vector2) -> void:
	var shape := PackedVector2Array()
	var big := _rng.randf_range(11, 30)
	var many := _rng.randi_range(5, 7)
	for k in many:
		shape.append(Vector2.from_angle(TAU * k / many + _rng.randf_range(-0.3, 0.3)) * big * _rng.randf_range(0.65, 1.1))
	var stone := {"shape": shape, "at": at, "turn": _rng.randf() * TAU, "up": 0.0}
	_stones.append(stone)
	var goal := at + at.normalized().rotated(_rng.randf_range(-0.9, 0.9)) * _rng.randf_range(50, 190)
	var t := create_tween().set_parallel()
	t.tween_method(func(k: float) -> void:
		stone.at = at.lerp(goal, k)
		stone.up = sin(k * PI) * 60.0
		stone.turn += 0.05 * (1.0 - k), 0.0, 1.0, _rng.randf_range(0.7, 1.2)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	queue_redraw()
	wedge.queue_redraw()


## Bóng của phần thân đã nằm lên đáy biển.
func _draw_shade() -> void:
	if body == null or pushed < 320.0:
		return
	var near := PackedVector2Array()
	var far := PackedVector2Array()
	for i in 24:
		var u := i / 23.0 * (pushed - 250.0) / 2300.0
		var at := body.point_at(u) - _middle
		var side := (body.point_at(maxf(u - 0.01, 0.0)) - body.point_at(u + 0.01)).normalized().orthogonal() * 262.0 * float(wide.call(u))
		near.append(at + side + Vector2(-14.0, 44.0))
		far.append(at - side + Vector2(-14.0, 44.0))
	far.reverse()
	near.append_array(far)
	draw_colored_polygon(near, Color(0.0, 0.003, 0.008, 0.55))


## Hai vành đá vỡ ép vào hai bên bụng. Nó càng cố chui thì đá càng bật cao và ken chặt.
func _draw_wedge() -> void:
	if crack < 0.05:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for side: float in [-1.0, 1.0]:
		for i in 9:
			var angle := side * (PI * 0.5 + (i - 3.5) * 0.155) + rng.randf_range(-0.07, 0.07)
			var big := rng.randf_range(30.0, 92.0) * smoothstep(0.0, 1.0, crack * 1.5 - 0.07 * absf(i - 4.0))
			var turn := rng.randf_range(-0.6, 0.6)
			var tall := rng.randf_range(0.8, 1.5)
			var tone := rng.randf_range(0.75, 1.15)
			var lean := rng.randf_range(-20.0, 30.0)
			if big < 6.0:
				continue
			var at := Vector2.from_angle(angle) * (HOLE + 8.0 + lean)
			var slab := PackedVector2Array([Vector2(-0.55, -0.42) * big, Vector2(0.30, -0.50) * big, Vector2(0.62, -0.10) * big, Vector2(0.40, 0.46) * big, Vector2(-0.35, 0.52) * big])
			var lit := PackedVector2Array([slab[0], slab[1], slab[2], Vector2(0.05, -0.02) * big])
			wedge.draw_set_transform(at + Vector2(-6.0, 12.0), angle + turn, Vector2(1.0, tall))
			wedge.draw_colored_polygon(slab, Color(0.0, 0.004, 0.01, 0.75))
			wedge.draw_set_transform(at, angle + turn, Vector2(1.0, tall))
			wedge.draw_colored_polygon(slab, Color(0.085, 0.135, 0.165) * tone)
			wedge.draw_colored_polygon(lit, Color(0.155, 0.235, 0.275) * tone)
			wedge.draw_line(slab[0], slab[1], Color(0.36, 0.54, 0.60, 0.85), 2.5, true)
	wedge.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	_draw_shade()
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 11:
		var angle := PI + (i - 5) * 0.30 + rng.randf_range(-0.08, 0.08)
		var long := rng.randf_range(90, 210) * clampf(crack * 1.4 - 0.05 * absf(i - 5), 0.0, 1.0)
		var points := PackedVector2Array([Vector2.from_angle(angle) * (HOLE - 14.0)])
		for k in 5:
			angle += rng.randf_range(-0.07, 0.07)
			points.append(Vector2.from_angle(angle) * (HOLE - 14.0 + long * (k + 1) / 5.0))
		if long < 8.0:
			continue
		for k in 5:
			var fat := 9.0 * (1.0 - k / 5.0) + 1.5
			draw_line(points[k] + Vector2(2, 3), points[k + 1] + Vector2(2, 3), Color(0.34, 0.52, 0.58, 0.40), fat, true)
			draw_line(points[k], points[k + 1], Color(0.0, 0.008, 0.014, 0.92), fat, true)
	for stone in _stones:
		var up := Vector2(0, -stone.up)
		draw_set_transform(stone.at + Vector2(5, 7), stone.turn, Vector2.ONE)
		draw_colored_polygon(stone.shape, Color(0, 0.004, 0.01, 0.5))
		draw_set_transform(stone.at + up, stone.turn, Vector2.ONE)
		draw_colored_polygon(stone.shape, Color(0.085, 0.135, 0.165))
		var edge: PackedVector2Array = stone.shape.duplicate()
		edge.append(edge[0])
		draw_polyline(edge, Color(0.22, 0.35, 0.41, 0.9), 2.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
