class_name MiniMap
extends Control
## Bản đồ nhỏ ở góc dưới bên trái: cả vùng biển, đàn, Bầy Mút, tổ, chỗ Kẻ Nuốt nằm và khung đang nhìn. Bấm hoặc rê thì máy tới đó.

const PICTURE := preload("res://art/zone_1/mini.webp")
const WIDE := 208.0
const RIM := 24.0

var _stage: Stage
var _held: bool = false
## Máu và nọc trên bản đồ chỉ đổi khi mùa đã diễn xong, không báo trước kết quả. Phải chép ra, vì luật sửa thẳng trên sổ.
var _blood: Dictionary[String, int] = {}
var _venom: Dictionary[String, int] = {}


func setup(stage: Stage) -> void:
	_stage = stage
	var world: Array = stage.turn.board.data.size
	custom_minimum_size = Vector2(WIDE, WIDE * float(world[1]) / float(world[0]))
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = RIM
	offset_right = RIM + WIDE
	offset_top = -RIM - custom_minimum_size.y
	offset_bottom = -RIM
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _process(_delta: float) -> void:
	visible = _stage.steerable() and _stage.eaten >= 2
	if not visible:
		_held = false
		return
	if not _stage.playing:
		_blood = _stage.state.blood.duplicate()
		_venom = _stage.state.venom.duplicate()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
		if _held:
			_stage.go_to(_world((event as InputEventMouseButton).position))
	elif event is InputEventMouseMotion and _held:
		_stage.go_to(_world((event as InputEventMouseMotion).position))


func _notification(what: int) -> void:
	if what in [NOTIFICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_held = false


func _scale() -> float:
	return size.x / float(_stage.turn.board.data.size[0])


func _world(at: Vector2) -> Vector2:
	return at.clamp(Vector2.ZERO, size) / _scale()


func _draw() -> void:
	if _stage == null:
		return
	var k := _scale()
	var board := _stage.turn.board
	draw_rect(Rect2(Vector2.ZERO, size).grow(3.0), Color(0.01, 0.05, 0.075, 0.9))
	draw_texture_rect(PICTURE, Rect2(Vector2.ZERO, size), false)
	for id in _blood:
		Soft.dot(self, board.position(id) * k, 5.0 + 1.6 * _blood[id], Color(0.75, 0.05, 0.08, 0.55))
	for id in _venom:
		Soft.dot(self, board.position(id) * k + Vector2(4.0, 0.0), 4.0 + 1.6 * _venom[id], Color(0.72, 0.58, 1.0, 0.60))
	var nest := board.position(board.data.nest) * k
	draw_arc(nest, 6.0, 0.0, TAU, 24, Water.GOLD, 2.0, true)
	if _stage.boss != null:
		draw_arc(board.position("abyss_door") * k, 6.0, 0.0, TAU, 24, Water.RED, 2.0, true)
	for pack: LeechPackView in _stage.packs.values():
		Soft.dot(self, pack.middle() * k, 5.0, Water.RED)
	for i in _stage.flocks.size():
		var flock := _stage.flocks[i]
		if not flock.cells.is_empty():
			var tone := Water.GOLD.lightened(0.25) if i == _stage.lead else Color(0.95, 0.90, 0.75)
			Soft.dot(self, flock.center * k, 6.5 if i == _stage.lead else 5.0, Color(0.0, 0.03, 0.05, 0.9))
			Soft.dot(self, flock.center * k, 5.0 if i == _stage.lead else 3.6, tone)
	var view := _stage.sea.view_size()
	var frame := Rect2((_stage.sea.camera.position - view * 0.5) * k, view * k).intersection(Rect2(Vector2.ZERO, size))
	draw_rect(frame, Color(0.95, 1.0, 1.0, 0.9), false, 1.6)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.45, 0.65, 0.68, 0.6), false, 1.0)
