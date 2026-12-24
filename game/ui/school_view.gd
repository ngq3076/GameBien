class_name SchoolView
extends Node2D
## Đàn cá nhỏ lấp lánh ở Khoảng Trời. Không ăn được, không đánh được, chỉ để đẹp và để thấy mình có thật:
## tới gần thì chúng rẽ ra.

var center: Vector2
var scare: Array[Vector2] = []
var _at: PackedVector2Array
var _way: PackedVector2Array
var _clock: float = 0.0
const COUNT := 84


func setup(at: Vector2) -> void:
	center = at
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in COUNT:
		_at.append(at + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(120.0, 260.0))
		_way.append(Vector2.from_angle(rng.randf() * TAU) * 70.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	delta = minf(delta, 0.05)
	var lead := center + Vector2(cos(_clock * 0.31) * 215.0, sin(_clock * 0.47) * 140.0)
	for i in COUNT:
		var p := _at[i]
		var orbit := lead + Vector2.from_angle(i * 2.399 + _clock * 0.22) * (28.0 + 9.5 * sqrt(i) * 1.4)
		var push := (orbit - p) * 1.3
		var other := _at[(i * 7 + 3) % COUNT]
		var gap := p - other
		if gap.length_squared() < 900.0:
			push += gap * 4.0
		for danger in scare:
			var off := p - danger
			var far := off.length()
			if far < 190.0:
				push += off / maxf(far, 1.0) * (190.0 - far) * 7.0
		_way[i] = (_way[i] + push * delta * 2.2).limit_length(210.0) * (1.0 - 0.5 * delta)
		_at[i] = p + _way[i] * delta
	queue_redraw()


func _draw() -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in COUNT:
		var way := _way[i].normalized()
		var side := way.orthogonal()
		var flash := pow(absf(way.dot(Vector2(0.55, 0.83))), 5.0)
		var color := Color(0.26, 0.52, 0.60).lerp(Color(0.92, 1.0, 1.0), flash)
		color.a = 0.55 + 0.45 * flash
		var bend := side * sin(_clock * 13.0 + i * 1.7) * 2.6
		var first := points.size()
		points.append_array([_at[i] + way * 12.0, _at[i] + way * 4.0 + side * 2.3, _at[i] + way * 4.0 - side * 2.3,
			_at[i] - way * 11.0 + bend * 0.6, _at[i] - way * 16.0 + bend + side * 2.0, _at[i] - way * 16.0 + bend - side * 2.0])
		var tail := Color(color, color.a * 0.18)
		colors.append_array([color, color, color, Color(color, color.a * 0.8), tail, tail])
		indices.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2, first + 3, first + 4, first + 5])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)
