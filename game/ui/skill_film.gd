class_name SkillFilm
extends VBoxContainer
## Cảnh mẫu của một chiêu: ba khung cạnh nhau như truyện tranh, mỗi khung là một bước và có câu ngay bên dưới.
## Cả ba khung luôn hiện, sinh vật chỉ bơi tại chỗ, nên nhìn lúc nào cũng đọc được từ đầu tới cuối.

const NOISE := preload("res://art/water/noise.png")
const PUFF := preload("res://art/water/puff.png")
const SHARP := 2
const STEPS := 3
## Khe giữa hai khung, vừa một mũi tên.
const GAP := 26.0
## Bề ngang của một khung, tính bằng đơn vị của biển.
const SPAN := 480.0
const ME := Vector2(-104.0, 44.0)
const THEM := Vector2(138.0, -74.0)
## Đột kích cần ba chỗ thẳng hàng: mình, Bầy Mút chắn giữa, chỗ lao tới.
const ROW: Array[Vector2] = [Vector2(-164.0, 40.0), Vector2(0.0, 40.0), Vector2(164.0, 40.0)]
const REACH := 118.0
const VENOM := Color(0.66, 0.46, 1.0)

var kin: String
var _frame := SubViewport.new()
var _wide: float
var _tall: float
var _clock: float = 0.0
var _seas: Array[Dictionary] = []


func setup(of: String, wide: Vector2) -> void:
	kin = of
	_wide = (wide.x - GAP * (STEPS - 1)) / STEPS
	_tall = wide.y
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)
	var picture := TextureRect.new()
	picture.custom_minimum_size = wide
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.disable_3d = true
	_frame.transparent_bg = true
	_frame.size = Vector2i(wide) * SHARP
	_frame.size_2d_override = Vector2i(wide)
	_frame.size_2d_override_stretch = true
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	picture.add_child(_frame)
	picture.texture = _frame.get_texture()
	add_child(picture)
	var lines := HBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", int(GAP) - 12)
	add_child(lines)
	for i in STEPS:
		var line := Buttons.words("%d. %s" % [i + 1, Words.of("skill_card", "%s_%d" % [kin, i + 1])], 15, Water.GOLD.lightened(0.25), true)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x = _wide + 6.0
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lines.add_child(line)
	for i in STEPS:
		_seas.append(_sea(i))
	var arrows := Node2D.new()
	arrows.draw.connect(_draw_arrows.bind(arrows))
	_frame.add_child(arrows)


## Một khung: nền, máu hoặc nọc, Bầy Mút, đàn mình, rồi vòng đá, bẫy và mũi tên.
func _sea(index: int) -> Dictionary:
	var pane := Panel.new()
	pane.position = Vector2(index * (_wide + GAP), 0.0)
	pane.size = Vector2(_wide, _tall)
	pane.clip_contents = true
	var skin := Buttons.sheet(Color(Water.PALE, 0.32), 1)
	skin.bg_color = Color(0.005, 0.055, 0.08)
	pane.add_theme_stylebox_override("panel", skin)
	_frame.add_child(pane)
	var world := Node2D.new()
	var close := _wide / SPAN
	world.position = pane.size * 0.5
	world.scale = Vector2(close, close)
	pane.add_child(world)
	var sea := {"index": index, "puffs": [] as Array[Dictionary], "me": ME, "them": THEM, "mood": "guard", "small": 0.76}
	_lay(sea)
	var under := Node2D.new()
	under.draw.connect(_draw_under.bind(under, sea))
	world.add_child(under)
	var pack := LeechPackView.new()
	pack.setup({"id": "x", "size": 3}, (sea.them as Vector2) / sea.small, NOISE)
	pack.set_mood(sea.mood)
	pack.scale = Vector2.ONE * sea.small
	world.add_child(pack)
	if index > 0 and kin in [Kins.SHELL, Kins.MAW]:
		var marks := PreviewView.new()
		marks.setup(Board.new("zone_1"))
		marks.captions.visible = false
		marks.add_child(marks.captions)
		world.add_child(marks)
		sea.marks = marks
	# Con mắc bẫy phải thấy rõ, nên nó nằm trên vòng răng
	if kin == Kins.MAW and index == 2:
		world.move_child(pack, -1)
	var body := ""
	for one: String in Trips.ORDER:
		if kin in DataFiles.read("kins").bodies[one].kins:
			body = one
	var flock := CellGroupView.new()
	var big := 0.62 if kin == Kins.LANCE else 0.86
	flock.scale = Vector2(big, big)
	flock.setup((sea.me as Vector2) / big, NOISE, 1, Trips.number(body), true)
	flock.wear(body, kin)
	flock.cells[0].merge({"body": 1.0, "kin": 1.0}, true)
	world.add_child(flock)
	var over := Node2D.new()
	over.draw.connect(_draw_over.bind(over, sea))
	world.add_child(over)
	sea.under = under
	sea.over = over
	if index == 0:
		_name(pane, world, Words.of("skill_card", "you"), sea.me, 104.0, Water.PALE)
		_name(pane, world, Words.of("skill_card", "them"), sea.them, 92.0, Color(1.0, 0.62, 0.55))
	return sea


func _name(pane: Control, world: Node2D, text: String, at: Vector2, below: float, tone: Color) -> void:
	var label := Buttons.words(text, 13, tone, true)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.03, 0.05, 0.9))
	label.add_theme_constant_override("outline_size", 5)
	label.size = Vector2(80.0, 18.0)
	label.position = world.position + (at + Vector2(0.0, below)) * world.scale - Vector2(40.0, 4.0)
	pane.add_child(label)


## Ai ở đâu, và nước có gì, ở từng bước của từng chiêu.
func _lay(sea: Dictionary) -> void:
	match [kin, sea.index]:
		[Kins.ROOT, 1]:
			_spill(sea, Water.RED, ME, 5, 14.0)
		[Kins.ROOT, 2]:
			sea.mood = "fed"
		[Kins.ROOT, 0], [Kins.SHELL, 0], [Kins.MAW, 0]:
			_spill(sea, Water.RED, ME, 15, 30.0)
			sea.mood = "follow"
		[Kins.SHELL, 1], [Kins.MAW, 1]:
			sea.mood = "follow"
		[Kins.SHELL, 2]:
			sea.mood = "held"
			sea.them = ME + Vector2(200.0, -52.0)
		[Kins.MAW, 2]:
			sea.mood = "held"
			sea.them = ME + Vector2(112.0, -30.0)
			sea.small = 0.66
		[Kins.BLOOM, 1]:
			for i in 14:
				_drop(sea, VENOM, ME.lerp(THEM, i / 16.0) + Vector2.from_angle(i * 2.4) * 34.0, i)
		[Kins.BLOOM, 2]:
			for i in 16:
				_drop(sea, VENOM, Vector2(-10.0, 8.0) + Vector2.from_angle(i * 2.4) * (22.0 + 5.5 * i), i)
			sea.mood = "search"
			sea.them = Vector2(168.0, -112.0)
	if kin == Kins.LANCE:
		sea.small = 0.56
		sea.them = ROW[1]
		sea.me = ROW[2 if sea.index == 2 else 0]


func _spill(sea: Dictionary, tone: Color, at: Vector2, many: int, wide: float) -> void:
	for i in many:
		_drop(sea, tone, at + Vector2.from_angle(i * 2.4) * (wide + 7.0 * i), i)


func _drop(sea: Dictionary, tone: Color, at: Vector2, i: int) -> void:
	sea.puffs.append({"at": at, "tone": tone, "size": 150.0 + 16.0 * (i % 5), "beat": i * 1.7})


func _process(delta: float) -> void:
	_clock += delta
	for sea in _seas:
		# Vòng đá và bẫy vốn tự tan, nên hình nào cũng dựng lại để chúng đứng yên
		if sea.has("marks") and kin == Kins.SHELL:
			sea.marks.wall(sea.me, REACH * 1.06)
		elif sea.has("marks"):
			sea.marks.snare(sea.me, REACH * 1.28, sea.index == 2)
		sea.under.queue_redraw()
		sea.over.queue_redraw()


func _draw_under(on: Node2D, sea: Dictionary) -> void:
	for one: Dictionary in sea.puffs:
		var at: Vector2 = one.at + Vector2(sin(_clock * 0.7 + one.beat), cos(_clock * 0.6 + one.beat)) * 6.0
		on.draw_texture_rect(PUFF, Rect2(at - Vector2.ONE * one.size * 0.5, Vector2.ONE * one.size), false, Color(one.tone, 0.24))


func _draw_over(on: Node2D, sea: Dictionary) -> void:
	match [kin, sea.index]:
		[Kins.ROOT, 1]:
			# Máu bị hút vào mình từ mọi phía
			for i in 8:
				var way := Vector2.from_angle(i * TAU / 8.0 + 0.2)
				_arrow(on, PackedVector2Array([ME + way * 148.0, ME + way * 96.0]), Water.RED.lightened(0.25))
		[Kins.ROOT, 0], [Kins.SHELL, 0], [Kins.MAW, 0], [Kins.SHELL, 1], [Kins.MAW, 1]:
			_arrow(on, _bow(THEM + Vector2(-62.0, 34.0), ME + Vector2(132.0, -36.0), 0.0), Water.RED.lightened(0.25))
		[Kins.BLOOM, 1]:
			_arrow(on, _bow(ME + Vector2(96.0, 62.0), THEM + Vector2(20.0, 112.0), 14.0), VENOM.lightened(0.35))
		[Kins.BLOOM, 2]:
			_arrow(on, _bow(Vector2(60.0, 6.0), Vector2(116.0, -54.0), 0.0), VENOM.lightened(0.35))
		[Kins.LANCE, 1]:
			on.draw_arc(ROW[2], 58.0, 0.0, TAU, 48, Water.GOLD, 5.0, true)
			on.draw_circle(ROW[2], 10.0, Water.GOLD, true, -1.0, true)
		[Kins.LANCE, 2]:
			_arrow(on, _bow(ROW[0] + Vector2(10.0, -26.0), ROW[2] + Vector2(-16.0, -66.0), -140.0), Water.GOLD)


func _bow(from: Vector2, to: Vector2, lift: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		line.append(from.lerp(to, t) + Vector2(0.0, lift * 4.0 * t * (1.0 - t)))
	return line


func _arrow(on: Node2D, line: PackedVector2Array, tone: Color) -> void:
	on.draw_polyline(line, tone, 6.0, true)
	var tip := line[-1]
	var way := (tip - line[-2]).normalized()
	on.draw_polyline(PackedVector2Array([tip - way.rotated(0.6) * 24.0, tip, tip - way.rotated(-0.6) * 24.0]), tone, 6.0, true)


func _draw_arrows(on: Node2D) -> void:
	for i in STEPS - 1:
		var from := Vector2(_wide * (i + 1) + GAP * i + 6.0, _tall * 0.5)
		var to := from + Vector2(GAP - 12.0, 0.0)
		on.draw_polyline(PackedVector2Array([from, to]), Color(Water.PALE, 0.75), 2.0, true)
		on.draw_polyline(PackedVector2Array([to + Vector2(-5.0, -5.0), to, to + Vector2(-5.0, 5.0)]), Color(Water.PALE, 0.75), 2.0, true)
