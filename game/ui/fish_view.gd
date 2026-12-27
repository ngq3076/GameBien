class_name FishView
extends Node2D
## Con cá bị thương trôi qua. Nó là người thầy đầu tiên: máu đi đâu, bầy săn đi đó.

const SHADER := preload("res://ui/shaders/strand.gdshader")

const SIZE := Vector2(178.0, 37.0)

var body: Swimmer
## Thịt đã bị xé mất bao nhiêu, 1 là trơ xương.
var eaten: float = 0.0
## 0 là đang bơi, nhìn từ trên xuống thấy lưng và hai mắt. 1 là đã bị cắn lật ngang, lộ cả sườn (D-097).
var roll: float = 0.0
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
	body = Swimmer.new(at, facing, SIZE.x, SIZE.y if cos(facing) >= 0.0 else -SIZE.y, 0.31)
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
	var first := roll < 0.5
	if first:
		# Miếng đầu giật mạnh tới mức cả thân lật ngang ra
		create_tween().tween_property(self, "roll", 1.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(self, "eaten", to, 0.22).set_ease(Tween.EASE_OUT).set_delay(0.20 if first else 0.0)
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
	body.sway = 0.22 * (1.0 - eaten)
	_skin.set_shader_parameter("clock", _clock)
	_skin.set_shader_parameter("eaten", eaten)
	_skin.set_shader_parameter("roll", clampf(roll, 0.0, 1.0))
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
	var beat := sin(_clock * 6.0) * 4.0
	var over := clampf(roll, 0.0, 1.0)
	# Vây nào mọc ở góc nào quanh thân thì lật tới đâu hiện ra tới đó
	_fin(0.30, 0.66, 0.0, [16.0, 27.0, 25.0, 19.0, 12.0, 6.0], 15.0, over)
	_fin(0.60, 0.80, PI, [13.0, 15.0, 10.0, 5.0], 10.0, over)
	_fin(0.40, 0.48, PI, [17.0, 13.0, 8.0], 11.0, over)
	_wing(0.60, -1.0, 19.0, beat, over)
	_wing(0.60, 1.0, 19.0, beat, over)
	_wing(0.27, -1.0, 46.0, beat, over)
	if over < 0.6:
		_wing(0.27, 1.0, 46.0, beat, over)
	_tail(beat, over)
	body.draw_on(get_canvas_item(), 44, _shape)
	if over < 1.0:
		_ridge(beat, over)
		for side: float in [-1.0, 1.0]:
			_eye(side, over)
	if over >= 0.6:
		_wing(0.27, 1.0, 34.0, beat, over)


## Chỗ trên thân: u dọc thân, turn là góc tính từ sống lưng. Trả về cách trục giữa bao nhiêu.
func _across(u: float, turn: float) -> float:
	return sin(turn - roll * PI * 0.5) * _shape(u) * body.width


## Vây mọc trên lưng (turn 0) hay dưới bụng (turn PI): nhìn từ trên thì nó đứng, phải lật ngang mới xòe ra.
func _fin(from: float, to: float, turn: float, tall: Array, lean: float, over: float) -> void:
	if over < 0.05:
		return
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in tall.size():
		var u := lerpf(from, to, i / (tall.size() - 1.0))
		var edge := _across(u, turn)
		roots.append(body.spot(u, edge * 0.8))
		tips.append(body.spot(minf(u + lean / SIZE.x, 1.0), edge + signf(edge) * over * float(tall[i])))
	_sheet(roots, tips)


## Đuôi: nhìn từ trên là một lá mỏng quẫy qua lại, lật ngang thì xòe thành hai thùy.
func _tail(beat: float, over: float) -> void:
	var root := body.spot(0.93, 0.0)
	var back := (body.spot(0.97, 0.0) - body.spot(0.86, 0.0)).normalized()
	var side := back.orthogonal() * signf(body.width)
	var flap := beat * lerpf(2.6, 0.7, over)
	var open_ := lerpf(0.34, 1.0, over)
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in 9:
		var k := i / 4.0 - 1.0
		roots.append(root + side * k * 6.0 * open_)
		tips.append(root + back * (lerpf(44.0, 19.0, over) + 30.0 * absf(k) * over - 9.0 * absf(k) * (1.0 - over) + beat * 0.4) + side * (k * 36.0 * open_ + flap))
	_sheet(roots, tips)


## Vây đôi hai bên thân. side là bên nào. Nhìn từ trên thì cả hai xòe như quạt, lật ngang thì ép dọc sườn.
func _wing(at: float, side: float, long: float, beat: float, over: float) -> void:
	var root := body.spot(at, _across(at, side * PI * 0.55) * 0.86)
	var back := (body.spot(at + 0.12, 0.0) - body.spot(at - 0.04, 0.0)).normalized()
	var hand := side * signf(body.width)
	var roots := PackedVector2Array()
	var tips := PackedVector2Array()
	for i in 7:
		var k := i / 6.0
		var open_ := lerpf(0.98 - 0.80 * k + beat * 0.035, 0.35 - 0.62 * k + beat * 0.02, over)
		var far := long * (1.0 - 0.42 * k * k) * (0.80 + 0.20 * sin(k * PI))
		roots.append(root + back * (k * long * 0.24))
		tips.append(root + back * (k * long * 0.24) + back.rotated(-open_ * hand) * far)
	_sheet(roots, tips)


## Vây lưng nhìn từ trên: một sống mỏng uốn theo nhịp bơi.
func _ridge(beat: float, over: float) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 9:
		var u := lerpf(0.32, 0.70, i / 8.0)
		var thick := 3.4 * sin(PI * (0.12 + 0.88 * i / 8.0)) * (1.0 - over)
		var lean := _across(u, 0.0) + beat * 0.7 * sin(i * 0.7) * (1.0 - over)
		left.append(body.spot(u, lean - thick))
		right.append(body.spot(u, lean + thick))
	_sheet(left, right)


func _eye(side: float, over: float) -> void:
	var middle := body.spot(0.118, _across(0.118, side * PI * 0.40))
	var way := (body.spot(0.04, 0.0) - body.spot(0.18, 0.0)).normalized()
	var big := 6.4 * (1.0 - smoothstep(0.75, 1.0, over)) * (1.0 if side > 0.0 or over < 0.25 else 0.0)
	var points := PackedVector2Array()
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
		points.append(middle + (way * corner.x * 1.12 + way.orthogonal() * corner.y * 0.92) * big)
	var tint := Color(body.alert, 0.3, 0.5, body.opacity)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), [0, 1, 2, 0, 2, 3], points, [tint, tint, tint, tint],
		PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)]))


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


## Bề ngang của thân lúc này: lưng thì hẹp mà đầu bè, sườn thì cao.
func _shape(u: float) -> float:
	return lerpf(_above(u), _profile(u), clampf(roll, 0.0, 1.0))


static func _above(u: float) -> float:
	# Mõm tròn, đầu bè, vai rộng nhất ở một phần ba, đuôi thon hẳn
	return 0.72 * pow(clampf(u / 0.26, 0.0, 1.0), 0.50) * (1.0 - 0.90 * smoothstep(0.30, 0.98, u))


static func _profile(u: float) -> float:
	# Đầu tù, thân dày nhất ở một phần ba, thót lại ở cuống đuôi
	return pow(clampf(u / 0.30, 0.0, 1.0), 0.42) * (1.0 - 0.83 * smoothstep(0.32, 0.93, u)) * lerpf(1.0, 0.72, smoothstep(0.93, 1.0, u))
