class_name FishView
extends Node2D
## Con cá bị thương trôi qua. Nó là người thầy đầu tiên: máu đi đâu, bầy săn đi đó.

const SHADER := preload("res://ui/shaders/strand.gdshader")

var body: Swimmer
var _skin: ShaderMaterial
var _clock: float = 0.0


func setup(at: Vector2, facing: float, noise: Texture2D) -> void:
	_skin = ShaderMaterial.new()
	_skin.shader = SHADER
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("look", 1)
	_skin.set_shader_parameter("body", Vector2(152.0, 30.0))
	material = _skin
	body = Swimmer.new(at, facing, 152.0, 30.0, 0.31)
	body.sway = 0.22
	body.beat = 13.0
	body.alert = 1.0


func travel(points: PackedVector2Array, seconds: float) -> Signal:
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		var limp := Vector2(sin(_clock * 5.0), cos(_clock * 3.7)) * 6.0
		body.lead(Water.along(points, t) + limp, get_process_delta_time()), 0.0, 1.0, seconds)
	return tween.finished


func vanish() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_clock += delta
	_skin.set_shader_parameter("clock", _clock)
	body.opacity = modulate.a
	queue_redraw()


func _draw() -> void:
	body.draw_on(get_canvas_item(), 18, _profile)


static func _profile(u: float) -> float:
	if u > 0.84:
		return lerpf(0.16, 0.85, (u - 0.84) / 0.16)
	return pow(sin(PI * pow(clampf(u / 0.92, 0.0, 1.0), 0.62)), 0.85) + 0.05
