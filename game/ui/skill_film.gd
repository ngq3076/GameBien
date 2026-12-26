class_name SkillFilm
extends VBoxContainer
## Cảnh mẫu của một chiêu: diễn đi diễn lại bằng chính sinh vật trong game, có ba câu ngắn chạy theo.

const NOISE := preload("res://art/water/noise.png")
const PUFF := preload("res://art/water/puff.png")
const SHARP := 2
## Ba chỗ nằm ngang trong cảnh. Nước chảy từ trái sang phải.
const LEFT := Vector2(-340.0, 0.0)
const MIDDLE := Vector2(0.0, 0.0)
const RIGHT := Vector2(340.0, 0.0)
const REACH := 128.0
const STEP := 2.1
## Đàn và bầy săn vẽ nhỏ lại một chút cho vừa vòng.
const SMALL := 0.74

var kin: String
## Đang ở câu thứ mấy, để phép thử và ảnh chụp biết.
var step: int = -1
var _frame := SubViewport.new()
var _world: Node2D
var _view: Transform2D
var _flock: CellGroupView
var _pack: LeechPackView
var _marks: PreviewView
var _puffs: Array[Dictionary] = []
var _line := Buttons.words("", 16, Water.GOLD.lightened(0.25), true)
var _tween: Tween


func setup(of: String, wide: Vector2) -> void:
	kin = of
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)
	var picture := TextureRect.new()
	picture.custom_minimum_size = wide
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.disable_3d = true
	_frame.size = Vector2i(wide) * SHARP
	_frame.size_2d_override = Vector2i(wide)
	_frame.size_2d_override_stretch = true
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var under := CanvasLayer.new()
	under.layer = -1
	var back := ColorRect.new()
	back.color = Color(0.005, 0.045, 0.065)
	back.size = wide
	under.add_child(back)
	_frame.add_child(under)
	picture.add_child(_frame)
	picture.texture = _frame.get_texture()
	add_child(picture)
	add_child(_line)
	var close := wide.x / 1060.0
	_view = Transform2D(0.0, Vector2(close, close), 0.0, wide * 0.5)


func _ready() -> void:
	_frame.canvas_transform = _view
	_begin()


func _begin() -> void:
	if _world != null:
		_world.queue_free()
	_puffs.clear()
	_world = Node2D.new()
	_world.draw.connect(_draw_places)
	_frame.add_child(_world)
	_marks = PreviewView.new()
	_marks.setup(Board.new("zone_1"))
	_world.add_child(_marks)
	# Cảnh mẫu đã có câu chạy phía dưới, nên chữ viết lên biển thì giấu đi, nhưng vẫn phải gắn vào để được dọn theo
	_marks.captions.visible = false
	_marks.add_child(_marks.captions)
	_pack = LeechPackView.new()
	_pack.setup({"id": "x", "size": 3}, (MIDDLE if kin == Kins.LANCE else RIGHT) / SMALL, NOISE)
	_pack.scale = Vector2(SMALL, SMALL)
	_world.add_child(_pack)
	_flock = CellGroupView.new()
	var body := ""
	for one: String in Trips.ORDER:
		if kin in DataFiles.read("kins").bodies[one].kins:
			body = one
	_flock.scale = Vector2(SMALL, SMALL)
	_flock.setup(LEFT / SMALL, NOISE, 3, Trips.number(body), true)
	_flock.wear(body, kin)
	for cell in _flock.cells:
		cell.merge({"body": 1.0, "kin": 1.0}, true)
	_world.add_child(_flock)
	_tween = create_tween()
	for i in 3:
		_tween.tween_callback(_go.bind(i))
		_tween.tween_interval(STEP if i < 2 else STEP + 0.9)
	_tween.tween_callback(_begin)


func _go(index: int) -> void:
	step = index
	_line.text = "%d. %s" % [index + 1, Words.of("skill_card", "%s_%d" % [kin, index + 1])]
	match [kin, index]:
		[Kins.ROOT, 0], [Kins.MAW, 0], [Kins.SHELL, 0]:
			_spill(Water.RED, LEFT, 16)
			_flock.gulp()
			if kin != Kins.ROOT:
				_pack.sniff()
		[Kins.ROOT, 1]:
			_flock.answer()
			_marks.tap(LEFT)
			for one in _puffs:
				one.to = LEFT
				one.fade = true
		[Kins.ROOT, 2]:
			_pack.set_mood("fed")
		[Kins.SHELL, 1]:
			_flock.answer()
			_marks.wall(LEFT, REACH * 1.04)
		[Kins.SHELL, 2]:
			_marks.wall(LEFT, REACH * 1.04)
			_pack.set_mood("follow")
			await _pack.travel(_road([RIGHT, LEFT + Vector2(270.0, 0.0)]), 0.8)
			if is_inside_tree():
				_pack.set_mood("held")
		[Kins.MAW, 1]:
			_flock.answer()
			_marks.snare(LEFT, REACH * 1.12)
		[Kins.MAW, 2]:
			_pack.set_mood("follow")
			await _pack.travel(_road([RIGHT, LEFT + Vector2(135.0, 0.0)]), 0.8)
			if is_inside_tree():
				_marks.snare(LEFT, REACH * 1.12, true)
				_pack.set_mood("held")
		[Kins.BLOOM, 1]:
			_flock.answer()
			_marks.tap(LEFT)
			_spill(Color(0.66, 0.46, 1.0), LEFT, 22)
			for one in _puffs:
				one.to = LEFT + Vector2(120.0 + 620.0 * randf(), randf_range(-70.0, 70.0))
				one.size *= 1.5
		[Kins.BLOOM, 2]:
			_pack.set_mood("search")
			_pack.travel(_road([RIGHT, RIGHT + Vector2(230.0, 40.0)]), 1.1)
		[Kins.LANCE, 1]:
			_marks.tap(RIGHT)
		[Kins.LANCE, 2]:
			_flock.answer()
			_flock.travel(_road([LEFT, Vector2(0.0, -60.0), RIGHT]), 0.65)


func _road(stops: Array[Vector2]) -> PackedVector2Array:
	return PackedVector2Array(stops.map(func(at: Vector2) -> Vector2: return at / SMALL))


func _spill(tone: Color, at: Vector2, many: int) -> void:
	for i in many:
		_puffs.append({"at": at, "to": at + Vector2.from_angle(i * 2.4) * (25.0 + 6.0 * i), "tone": tone, "power": 0.0, "size": 90.0 + 13.0 * (i % 5), "fade": false})


func _process(delta: float) -> void:
	for one in _puffs:
		one.at = (one.at as Vector2).lerp(one.to, 1.0 - exp(-(3.4 if one.fade else 1.5) * delta))
		one.power = move_toward(one.power, 0.0 if one.fade else 0.30, delta * (0.30 if one.fade else 0.6))
	if _world != null:
		_world.queue_redraw()


func _draw_places() -> void:
	for at: Vector2 in [LEFT, MIDDLE, RIGHT]:
		_world.draw_circle(at, REACH, Color(0.25, 0.75, 0.85, 0.045), true, -1.0, true)
		_world.draw_arc(at, REACH, 0.0, TAU, 72, Color(Water.PALE, 0.22), 2.6, true)
	for i in 2:
		var from := Vector2(-340.0 + 340.0 * i + REACH + 14.0, 0.0)
		_world.draw_line(from, from + Vector2(56.0, 0.0), Color(Water.PALE, 0.30), 2.6, true)
		_world.draw_polyline(PackedVector2Array([from + Vector2(42.0, -11.0), from + Vector2(56.0, 0.0), from + Vector2(42.0, 11.0)]), Color(Water.PALE, 0.30), 2.6, true)
	for one in _puffs:
		_world.draw_texture_rect(PUFF, Rect2(one.at - Vector2.ONE * one.size * 0.5, Vector2.ONE * one.size), false, Color(one.tone, one.power))
