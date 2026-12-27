class_name LeechPackView
extends Node2D
## Bầy Mút: vài thân dài quấn nhau chắn khe. Ngửi thấy máu thì đèn đỏ chạy dọc thân, rồi cả bầy đi.
## Mắc bẫy của Hàm Cát thì cả bầy bị ghìm thành một búi, giãy mà không đi được.

const SHADER := preload("res://ui/shaders/strand.gdshader")

var id: String
var center: Vector2
var mood: String = "guard"
var alert: float = 0.0
var eels: Array[Swimmer] = []
var _skin: ShaderMaterial
var _clock: float = 0.0
var _route: PackedVector2Array
var _progress: float = 1.0
var _swimming: Tween
var _want_alert: float = 0.0
## Chỗ cả bầy đang xúm vào cắn, hoặc vách đá đang lao tới. off là hướng từ vách ra chỗ bầy.
var _aim: Vector2
## Đang diễn động tác gì, rỗng là bơi theo tâm trạng thường ngày.
var act: String = ""
var _off: Vector2
## Còn run bao nhiêu, 1 là run bần bật.
var fear: float = 0.0
## Hướng cả bầy đang bơi.
var _way: Vector2 = Vector2.RIGHT


func setup(hunter: Dictionary, at: Vector2, noise: Texture2D) -> void:
	id = hunter.id
	center = at
	_skin = ShaderMaterial.new()
	_skin.shader = SHADER
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("look", 0)
	_skin.set_shader_parameter("body", Vector2(285.0, 17.5))
	material = _skin
	for i in int(hunter.size):
		var spin := i * 2.4
		eels.append(Swimmer.new(at + Vector2.from_angle(spin) * 60.0, spin + 1.2, 262.0 + 26.0 * (i % 3), 17.0 + 1.5 * (i % 2), 0.13 * i + 0.07))
	for i in 160:
		_swim(0.03)


func sniff() -> void:
	_want_alert = 1.0


func set_mood(value: String) -> void:
	mood = value
	act = ""
	_want_alert = {"follow": 1.0, "held": 0.7, "search": 0.45, "return": 0.25, "guard": 0.12}.get(value, 0.0)


func travel(points: PackedVector2Array, seconds: float) -> Signal:
	# Mùa trước chưa bơi tới nơi mà đã có lệnh mới thì bơi tiếp từ chỗ đang đứng
	if _swimming != null and _swimming.is_running():
		_swimming.kill()
		points = PackedVector2Array([center]) + points.slice(1)
	_route = points
	_progress = 0.0
	_swimming = create_tween()
	_swimming.tween_method(func(t: float) -> void:
		_progress = t
		var to := Water.along(_route, t)
		if to.distance_squared_to(center) > 0.5:
			_way = _way.slerp((to - center).normalized(), 0.25).normalized()
		center = to, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return _swimming.finished


## Chỗ cả bầy đang thật sự ở, để đặt đèn và để biết có trong khung hình không.
func middle() -> Vector2:
	var sum := Vector2.ZERO
	for eel in eels:
		sum += eel.head
	return sum / eels.size()


## Cả bầy lao vào một chỗ rồi tản ra.
func lunge(at: Vector2) -> void:
	for eel in eels:
		eel.speed = 420.0
		eel.angle = (at - eel.head).angle()


## Xúm quanh con mồi, mỗi con lao vào giật một miếng rồi bật ra.
func feed(at: Vector2) -> void:
	act = "feast"
	_want_alert = 1.0
	_aim = at


## Lấy đà rồi cả bầy lao đầu vào vách. Trả về lúc vừa chạm.
func ram(edge: Vector2, off: Vector2) -> Signal:
	_aim = edge
	_off = off
	_want_alert = 1.0
	act = "wind"
	var tween := create_tween()
	tween.tween_interval(0.42)
	tween.tween_callback(func() -> void: act = "ram")
	tween.tween_interval(0.34)
	return tween.finished


## Bật ngược ra, mỗi con văng một hướng.
func reel() -> void:
	act = "reel"
	_want_alert = 0.2
	for i in eels.size():
		eels[i].angle = _off.angle() + (i - (eels.size() - 1) * 0.5) * 0.55
		eels[i].speed = 700.0


func _process(delta: float) -> void:
	_swim(minf(delta, 0.05))
	# Bầy ở ngoài khung hình vẫn bơi, chỉ là khỏi dựng thân
	if visible:
		queue_redraw()


func _swim(delta: float) -> void:
	_clock += delta
	alert = lerpf(alert, _want_alert, 1.0 - exp(-4.0 * delta))
	_skin.set_shader_parameter("clock", _clock)
	var moving := _progress < 1.0
	for i in eels.size():
		var eel := eels[i]
		var spin := _clock * (0.55 if mood == "guard" else 0.8) * (1.0 if i % 2 == 0 else -1.0) + i * 2.1
		var wide := Vector2(cos(spin) * (62.0 + 9.0 * i), sin(spin * 1.31 + i) * (54.0 + 6.0 * i))
		if mood == "fed":
			wide = Vector2(cos(spin * 0.35), sin(spin * 0.35)) * (38.0 + 11.0 * i)
		elif mood == "held":
			wide = Vector2.from_angle(i * TAU / eels.size() + 0.5 * sin(_clock * 6.0 + i * 1.7)) * (26.0 + 8.0 * sin(_clock * 9.0 + i * 2.9))
		# Lúc đuổi thì xòe ra thành hàng, mỗi con một nhịp, không dính vào nhau thành một khúc
		var rank := i - (eels.size() - 1) * 0.5
		var fan := _way.orthogonal() * rank * 44.0 - _way * (absf(rank) * 46.0 + 14.0 * sin(_clock * 5.0 + i * 1.9))
		var goal := center + (fan if moving else wide)
		var tight := 0.0
		match act:
			"feast":
				goal = _aim + Vector2.from_angle(i * TAU / eels.size() + _clock * 0.5) * (20.0 + 78.0 * absf(sin(_clock * 5.2 + i * 1.3)))
				tight = 520.0
			"wind":
				goal = _aim + _off * (250.0 + 18.0 * absf(rank)) + _off.orthogonal() * rank * 46.0
				tight = 520.0
			"ram":
				goal = _aim - _off * 60.0 + _off.orthogonal() * rank * 40.0
				tight = 1250.0
			"reel":
				goal = _aim + _off * (170.0 + 36.0 * (i % 3)) + _off.orthogonal() * rank * 92.0
				tight = 170.0
		if fear > 0.0:
			goal = center + Vector2.from_angle(i * TAU / eels.size()) * 34.0 + Vector2(sin(_clock * 61.0 + i * 2.0), cos(_clock * 53.0 + i)) * 22.0 * fear
		var far := goal.distance_to(eel.head)
		var fast := 22.0 if mood == "fed" else 62.0 + 34.0 * alert
		if moving or far > 220.0:
			fast = clampf(far * 5.5, 150.0, 1500.0)
		if tight > 0.0:
			fast = tight
		eel.alert = alert
		eel.sway = 0.13 if moving else 0.075
		eel.steer(goal, fast, 15.0 if tight > 400.0 else 9.0 if moving or far > 160.0 else 2.7, delta)


func _draw() -> void:
	for eel in eels:
		eel.draw_on(get_canvas_item(), 30, _profile)


static func _profile(u: float) -> float:
	return pow(clampf(u / 0.055, 0.0, 1.0), 0.45) * (1.0 - 0.80 * pow(u, 1.6)) * (0.90 + 0.10 * sin(u * 9.0))
