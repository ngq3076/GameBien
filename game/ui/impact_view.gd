class_name ImpactView
extends Node2D
## Một cú đâm vào vách đá: vòng sóng, bụi, mảnh đá văng, vết nứt ở chỗ trúng.

const LONG := 1.5
var _age: float = 0.0
var _off: Vector2
var _chips: Array[Dictionary] = []
var _cracks: Array[PackedVector2Array] = []


func strike(at: Vector2, off: Vector2) -> void:
	position = at
	_off = off
	for i in 26:
		_chips.append({"at": off.orthogonal() * randf_range(-70.0, 70.0), "go": off.rotated(randf_range(-1.15, 1.15)) * randf_range(60.0, 420.0),
			"turn": randf() * TAU, "big": randf_range(4.0, 15.0), "soft": i % 3 == 0})
	for i in 6:
		var line := PackedVector2Array([off.orthogonal() * randf_range(-22.0, 22.0)])
		var way := (-off).rotated(-1.1 + 0.44 * i)
		for k in 4:
			line.append(line[k] + way.rotated(randf_range(-0.5, 0.5)) * randf_range(12.0, 26.0))
		_cracks.append(line)


func _process(delta: float) -> void:
	_age += delta
	for one in _chips:
		one.go *= exp(-3.2 * delta)
		one.at += one.go * delta
		one.turn += delta * 4.0
	queue_redraw()
	if _age > LONG:
		queue_free()


func _draw() -> void:
	var left := 1.0 - _age / LONG
	var burst := clampf(1.0 - _age / 0.30, 0.0, 1.0)
	draw_circle(Vector2.ZERO, 60.0 + 60.0 * (1.0 - burst), Color(1.0, 0.86, 0.70, 0.45 * burst))
	for k in 2:
		draw_arc(Vector2.ZERO, 40.0 + _age * (520.0 - 170.0 * k), _off.angle() - 1.5, _off.angle() + 1.5, 32, Color(0.75, 0.92, 0.95, 0.55 * left * left), 7.0 - 3.0 * k, true)
	for line in _cracks:
		draw_polyline(line, Color(0.02, 0.03, 0.04, 0.9 * left), 5.0, true)
		draw_polyline(line, Color(1.0, 0.80, 0.62, 0.75 * left * left), 1.8, true)
	for one in _chips:
		var shape := PackedVector2Array()
		for k in 5:
			shape.append(one.at + Vector2.from_angle(one.turn + k * TAU / 5.0) * one.big * (1.0 if k % 2 == 0 else 0.7))
		if one.soft:
			draw_circle(one.at, one.big * (2.2 + 3.0 * _age), Color(0.42, 0.50, 0.52, 0.20 * left))
		else:
			draw_colored_polygon(shape, Color(0.36, 0.43, 0.46, 0.95 * left))
			draw_polyline(shape, Color(0.74, 0.85, 0.88, 0.7 * left), 1.6, true)
