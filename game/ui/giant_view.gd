class_name GiantView
extends Node2D
## Kẻ Nuốt chui lên từ Cửa Vực rồi lướt ngang phía trên: đầu bẹt, hai vây như cánh, hai hàng đèn, khe mang đỏ.

const SHADER := preload("res://ui/shaders/strand.gdshader")
const LENGTH := 3300.0
const WIDTH := 232.0
## Chỗ gốc vây dọc theo thân, độ dài vây, và độ rộng gốc vây.
var fins: Array[Vector3] = [Vector3(0.235, 640.0, 250.0), Vector3(0.52, 330.0, 170.0)]

var body: Swimmer
## Bề rộng thân từ đầu tới đuôi.
var shape: Callable = _profile
var _skin: ShaderMaterial
var _fins: Node2D
var _clock: float = 0.0
var _eye_layer: Node2D
var _eyes: Dictionary[float, Array] = {}


func setup(at: Vector2, facing: float, noise: Texture2D) -> void:
	_skin = _make_skin(2, noise)
	material = _skin
	body = Swimmer.new(at, facing, LENGTH, WIDTH, 0.5)
	body.sway = 0.13
	body.beat = 0.55
	body.hidden_until = 0.0
	_fins = Node2D.new()
	_fins.material = _make_skin(3, noise)
	_fins.show_behind_parent = true
	_fins.draw.connect(_draw_fins)
	add_child(_fins)
	_eye_layer = Node2D.new()
	_eye_layer.draw.connect(_draw_eyes)
	add_child(_eye_layer)


func _make_skin(look: int, noise: Texture2D) -> ShaderMaterial:
	var skin := ShaderMaterial.new()
	skin.shader = SHADER
	skin.set_shader_parameter("noise_tex", noise)
	skin.set_shader_parameter("look", look)
	skin.set_shader_parameter("body", Vector2(LENGTH, WIDTH))
	return skin


func swim(points: PackedVector2Array, seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void: body.lead(Water.along(points, t), get_process_delta_time()), 0.0, 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween.finished


func _process(delta: float) -> void:
	_clock += delta
	_skin.set_shader_parameter("clock", _clock)
	queue_redraw()
	_fins.queue_redraw()


func _draw() -> void:
	body.draw_on(get_canvas_item(), 96, shape)
	# Hai mắt to như cả đàn của người chơi, đặt hai bên đầu
	var seen := body.shown_at(0.045)
	var along := (body.point_at(0.030) - body.point_at(0.060)).normalized()
	for side: float in [-1.0, 1.0]:
		var at := body.point_at(0.045) + along.orthogonal() * side * WIDTH * 0.62
		_eyes[side] = [at, seen, along]
	_eye_layer.queue_redraw()


## Đầu rộng và bẹt, cổ thắt lại sau mang, thân thuôn dài về phía đuôi.
static func _profile(u: float) -> float:
	var jaw := pow(clampf(u / 0.050, 0.0, 1.0), 0.42)
	var neck := 1.0 - 0.27 * smoothstep(0.055, 0.115, u) + 0.20 * smoothstep(0.115, 0.23, u)
	return jaw * neck * (1.0 - 0.95 * smoothstep(0.24, 1.0, u))


func _draw_fins() -> void:
	for fin in fins:
		var root := body.point_at(fin.x)
		var seen := body.shown_at(fin.x)
		if seen <= 0.01:
			continue
		var along := (body.point_at(fin.x - 0.01) - body.point_at(fin.x + 0.01)).normalized()
		for side: float in [-1.0, 1.0]:
			var out := along.orthogonal() * side
			var flap := sin(_clock * 0.75 + fin.x * 5.0) * 0.16
			var points := PackedVector2Array()
			var uvs := PackedVector2Array()
			var colors := PackedColorArray()
			var indices := PackedInt32Array()
			var rows := 9
			for i in rows + 1:
				var u := i / float(rows)
				# Vây quét ra sau như cánh cá đuối
				var spine := root + out * (WIDTH * 0.55 + fin.y * u) * (1.0 - 0.10 * u + flap * u) - along * fin.y * (0.62 * u * u + flap * 0.5 * u)
				var wide := along * fin.z * (1.0 - 0.80 * pow(u, 1.4))
				points.append(spine + wide)
				points.append(spine - wide)
				uvs.append(Vector2(u, 0.0))
				uvs.append(Vector2(u, 1.0))
				var tint := Color(0.0, 0.1 + 0.3 * float(side > 0.0) + fin.x * 0.2, 0.0, seen * 0.95)
				colors.append(tint)
				colors.append(tint)
				if i > 0:
					var b := i * 2
					indices.append_array([b - 2, b - 1, b, b - 1, b + 1, b])
			RenderingServer.canvas_item_add_triangle_array(_fins.get_canvas_item(), indices, points, colors, uvs)


func _draw_eyes() -> void:
	var blink := smoothstep(0.0, 0.05, absf(sin(_clock * 0.42)))
	for side in _eyes:
		var at: Vector2 = _eyes[side][0]
		var seen: float = _eyes[side][1]
		var along: Vector2 = _eyes[side][2]
		_eye_layer.draw_circle(at, 27.0, Color(0.0, 0.006, 0.010, 0.95 * seen), true, -1.0, true)
		_eye_layer.draw_circle(at, 19.0, Color(0.10, 0.34, 0.41, 0.95 * seen * blink), true, -1.0, true)
		_eye_layer.draw_circle(at, 12.0, Color(0.30, 0.72, 0.80, 0.80 * seen * blink), true, -1.0, true)
		_eye_layer.draw_line(at - along * 16.0, at + along * 16.0, Color(0.0, 0.004, 0.008, seen), 7.5, true)
		_eye_layer.draw_circle(at + Vector2(-6.0, -7.0), 2.6, Color(0.92, 1.0, 1.0, 0.95 * seen * blink), true, -1.0, true)
		for ring in 4:
			_eye_layer.draw_circle(at, 34.0 + 15.0 * ring, Color(0.30, 0.76, 0.90, 0.020 * seen * blink), true, -1.0, true)
