class_name DrifterView
extends Node2D
## Hạt Trôi trong các ô: thứ duy nhất trên màn hình mang màu xanh bạc hà, tức là ăn được.

const SHADER := preload("res://ui/shaders/drifter.gdshader")
const SIZE := 150.0

var _board: Board
var _by_area: Dictionary[String, Array] = {}
var _clock: float = 0.0
## Mọi con dùng chung một chất liệu, nên máy vẽ cả bầy trong một lượt.
var _skin := ShaderMaterial.new()


func setup(board: Board, prey: Dictionary[String, int]) -> void:
	_board = board
	_skin.shader = SHADER
	for area in prey:
		_by_area[area] = []
		for i in prey[area]:
			_spawn(area)


func _spawn(area: String) -> void:
	var index: int = _by_area[area].size()
	var rect := ColorRect.new()
	rect.size = Vector2(SIZE, SIZE)
	rect.pivot_offset = rect.size * 0.5
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = _skin
	var spin := area.hash() % 628 / 100.0 + index * 2.3
	rect.color = Color(fposmod(spin * 0.37, 1.0), 0.0, 0.0)
	rect.scale = Vector2.ZERO
	add_child(rect)
	create_tween().tween_property(rect, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_by_area[area].append({"node": rect, "home": Vector2.from_angle(spin) * (118.0 + 26.0 * index), "seed": spin})


## Lấy ra một con để ăn. Con gần chỗ đó nhất bị chọn.
func take(area: String, near: Vector2) -> Dictionary:
	var best := {}
	for one: Dictionary in _by_area.get(area, []):
		if best.is_empty() or _place(area, one).distance_to(near) < _place(area, best).distance_to(near):
			best = one
	if not best.is_empty():
		_by_area[area].erase(best)
	return best


func place(area: String, one: Dictionary) -> Vector2:
	return _place(area, one)


func swallow(one: Dictionary, target: Vector2) -> void:
	var node: ColorRect = one.node
	var tween := create_tween().set_parallel()
	tween.tween_property(node, "position", target - node.size * 0.5, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(node, "scale", Vector2(0.1, 0.1), 0.28).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(node.queue_free)


func sync(prey: Dictionary[String, int]) -> void:
	for area in prey:
		while _by_area.get(area, []).size() < prey[area]:
			_spawn(area)
		# Lùi lại một mùa thì có khi phải bớt đi
		while _by_area.get(area, []).size() > prey[area]:
			(_by_area[area].pop_back().node as ColorRect).queue_free()


func count(area: String) -> int:
	return _by_area.get(area, []).size()


## Vị trí mấy con gần một điểm nhất, để đặt đèn.
func spots(near: Vector2, count: int) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for area in _by_area:
		for one: Dictionary in _by_area[area]:
			found.append(_place(area, one))
	found.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(near) < b.distance_squared_to(near))
	return found.slice(0, count)


func _place(area: String, one: Dictionary) -> Vector2:
	var s: float = one.seed
	var wander := Vector2(sin(_clock * 0.41 + s), cos(_clock * 0.33 + s * 1.7)) * 24.0 + Vector2(0.0, sin(_clock * 1.9 + s)) * 5.0
	return _board.position(area) + (one.home as Vector2) + wander


func _process(delta: float) -> void:
	_clock += delta
	_skin.set_shader_parameter("clock", _clock)
	for area in _by_area:
		for one: Dictionary in _by_area[area]:
			var node: ColorRect = one.node
			node.position = _place(area, one) - node.size * 0.5
			node.rotation = sin(_clock * 0.5 + one.seed) * 0.4
