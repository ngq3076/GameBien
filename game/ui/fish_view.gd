class_name FishView
extends Node2D
## Con cá bị thương trôi qua. Nó là người thầy đầu tiên: máu đi đâu, bầy săn đi đó.

const SHADER := preload("res://ui/shaders/strand.gdshader")

const SIZE := Vector2(178.0, 37.0)

var body: Swimmer
## Thịt đã bị xé mất bao nhiêu, 1 là trơ xương.
var eaten: float = 0.0
var _scraps: Array[Dictionary] = []
var _bits := Node2D.new()
var _skin: ShaderMaterial
var _clock: float = 0.0


func setup(at: Vector2, facing: float, noise: Texture2D) -> void:
	_skin = ShaderMaterial.new()
	_skin.shader = SHADER
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("look", 1)
	_skin.set_shader_parameter("body", SIZE)
	material = _skin
	body = Swimmer.new(at, facing, SIZE.x, SIZE.y, 0.31)
	body.sway = 0.22
	body.beat = 13.0
	body.alert = 1.0
	_bits.draw.connect(_draw_bits)
	_bits.z_index = 2
	add_child(_bits)


func travel(points: PackedVector2Array, seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		var limp := Vector2(sin(_clock * 5.0), cos(_clock * 3.7)) * 6.0
		body.lead(Water.along(points, t) + limp, get_process_delta_time()), 0.0, 1.0, seconds)
	return tween.finished


## Một miếng cắn: thịt mất thêm, vụn thịt và vảy bắn ra.
func bite(to: float) -> void:
	create_tween().tween_property(self, "eaten", to, 0.22).set_ease(Tween.EASE_OUT)
	var away := Vector2.from_angle(randf() * TAU)
	body.lead(body.head + away * 14.0, 0.05)
	for i in 13:
		var from := body.spot(randf_range(0.3, 0.8), randf_range(-18.0, 18.0))
		_scraps.append({"at": from, "go": Vector2.from_angle(randf() * TAU) * randf_range(40.0, 210.0), "turn": randf() * TAU,
			"spin": randf_range(-5.0, 5.0), "big": randf_range(3.0, 9.0) if i % 3 > 0 else randf_range(1.6, 3.0), "scale": i % 3 == 0, "age": 0.0})


## Còn bộ xương chìm xuống đáy.
func sink() -> void:
	body.alert = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", position + Vector2(6.0, 46.0), 2.2).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate", Color(0.35, 0.45, 0.5, 0.0), 2.2).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)


func _process(delta: float) -> void:
	_clock += delta
	body.width = SIZE.y * (1.0 if cos(body.angle) >= 0.0 else -1.0)
	body.sway = 0.22 * (1.0 - eaten)
	_skin.set_shader_parameter("clock", _clock)
	_skin.set_shader_parameter("eaten", eaten)
	body.opacity = modulate.a
	for one in _scraps:
		one.age += delta
		one.go *= exp(-2.4 * delta)
		one.at += (one.go + Vector2(0.0, 16.0)) * delta
		one.turn += one.spin * delta
	_scraps = _scraps.filter(func(one: Dictionary) -> bool: return one.age < 2.4)
	queue_redraw()
	_bits.queue_redraw()


func _draw() -> void:
	var up := signf(body.width)
	var beat := sin(_clock * 6.0) * 4.0
	_fin(0.30, 0.66, -0.80, [16.0, 27.0, 25.0, 19.0, 12.0, 6.0], 15.0, up)
	_fin(0.60, 0.80, 0.70, [13.0, 15.0, 10.0, 5.0], 10.0, up)
	_fin(0.40, 0.48, 0.80, [17.0, 13.0, 8.0], 11.0, up)
	_tail(up, beat)
	body.draw_on(get_canvas_item(), 44, _profile)
	_side_fin(up, beat)


## Vây mọc trên lưng hay dưới bụng: chân vây bám theo mép thân, ngọn ngả về đuôi.
func _fin(from: float, to: float, at: float, tall: Array, lean: float, up: float) -> void:
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in tall.size():
		var u := lerpf(from, to, i / (tall.size() - 1.0))
		var edge := -at * _profile(u) * SIZE.y * up
		roots.append(body.spot(u, edge))
		tips.append(body.spot(minf(u + lean / SIZE.x, 1.0), edge - signf(at) * up * float(tall[i])))
	_sheet(roots, tips)


func _tail(up: float, beat: float) -> void:
	var root := body.spot(0.93, 0.0)
	var back := (body.spot(0.97, 0.0) - body.spot(0.86, 0.0)).normalized()
	var side := back.orthogonal() * up
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in 9:
		var k := i / 4.0 - 1.0
		roots.append(root + side * k * 6.0)
		tips.append(root + back * (19.0 + 30.0 * absf(k) + beat * 0.4) + side * (k * 36.0 + beat * 0.7))
	_sheet(roots, tips)


func _side_fin(up: float, beat: float) -> void:
	var root := body.spot(0.285, -8.0 * up)
	var back := (body.spot(0.40, 0.0) - body.spot(0.25, 0.0)).normalized()
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in 5:
		var spread := (0.05 + 0.24 * i + beat * 0.02) * up
		roots.append(root + back.orthogonal() * (i - 2.0) * 1.8 * up)
		tips.append(root + back.rotated(spread) * (30.0 - 3.0 * absf(i - 1.5)))
	_sheet(roots, tips)


func _sheet(roots: PackedVector2Array, tips: PackedVector2Array) -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in roots.size():
		var v := i / (roots.size() - 1.0)
		points.append_array([roots[i], tips[i]])
		uvs.append_array([Vector2(0.0, v), Vector2(1.0, v)])
		colors.append_array([Color(body.alert, 0.3, 1.0, body.opacity), Color(body.alert, 0.3, 1.0, body.opacity)])
		if i > 0:
			var b := i * 2
			indices.append_array([b - 2, b - 1, b, b - 1, b + 1, b])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors, uvs)


func _draw_bits() -> void:
	for one in _scraps:
		var fade: float = clampf((2.4 - one.age) / 1.2, 0.0, 1.0) * modulate.a
		var big: float = one.big
		var shape := PackedVector2Array()
		for k in 9:
			var a := k * TAU / 9.0
			shape.append(one.at + (Vector2.from_angle(a) * big * (0.8 + 0.28 * sin(a * 2.0 + one.spin * 3.0) + 0.16 * sin(a * 3.0 + one.spin * 7.0)) * Vector2(1.25, 0.62)).rotated(one.turn))
		_bits.draw_colored_polygon(shape, Color(0.72, 0.88, 0.90, 0.85 * fade) if one.scale else Color(0.40 + 0.03 * big, 0.045, 0.055, 0.9 * fade))


static func _profile(u: float) -> float:
	# Đầu tù, thân dày nhất ở một phần ba, thót lại ở cuống đuôi
	return pow(clampf(u / 0.30, 0.0, 1.0), 0.42) * (1.0 - 0.83 * smoothstep(0.32, 0.93, u)) * lerpf(1.0, 0.72, smoothstep(0.93, 1.0, u))
