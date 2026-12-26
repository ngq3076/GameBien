class_name MapTour
extends CanvasLayer
## Đọc bản đồ: một lần sau khi về Tổ lần đầu. Năm trang, mỗi trang chỉ sáng lên những chỗ đang nói tới.

signal closed

const SPOT := preload("res://ui/shaders/spotlight.gdshader")
const PAGES: Array[String] = ["all", "crawler", "dome", "glider", "flow"]
const WIDE := 420.0
## Trang nói về một thân thì thẻ hẹp lại, để không đè lên chỗ nào đang sáng.
const THIN := 338.0

var page: int = -1
var _stage: Stage
var _kins := Kins.new()
var _shade := ColorRect.new()
var _skin := ShaderMaterial.new()
var _marks := Control.new()
var _card: PanelContainer
var _lit: Array[String] = []
var _clock: float = 0.0


func setup(stage: Stage) -> void:
	layer = 66
	_stage = stage
	_skin.shader = SPOT
	_shade.material = _skin
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


func turn_to(index: int) -> void:
	page = index
	var what := PAGES[page]
	_lit.clear()
	for id in _stage.turn.board.areas:
		var kind: String = _stage.turn.board.areas[id].terrain
		if what in ["all", "flow"] or (_kins.home_of(kind) == what and id != _stage.turn.board.data.nest):
			_lit.append(id)
	if _card != null:
		_card.queue_free()
	_card = PanelContainer.new()
	var skin := Buttons.sheet(Color(Water.GOLD, 0.65), 2)
	skin.bg_color = Color(0.01, 0.045, 0.065, 0.96)
	skin.set_content_margin_all(18)
	_card.add_theme_stylebox_override("panel", skin)
	_card.position = Vector2(20.0, 20.0)
	_card.custom_minimum_size.x = THIN if what in _kins.rules.bodies else WIDE
	add_child(_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_card.add_child(box)
	match what:
		"all":
			box.add_child(Buttons.words(Words.of("map_tour", "title_all"), 23, Water.GOLD))
			for n in 3:
				box.add_child(_text("all_%d" % (n + 1)))
		"flow":
			box.add_child(Buttons.words(Words.of("map_tour", "title_flow"), 23, Water.GOLD))
			for n in 3:
				box.add_child(_text("flow_%d" % (n + 1)))
			box.add_child(Buttons.words(Words.of("map_tour", "again"), 15, Water.PALE))
		_:
			_fill_body(box, what)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var last := page == PAGES.size() - 1
	var on := Buttons.make_main(Words.of("map_tour", "done" if last else "next"), Vector2(190.0 if last or what == "all" else 140.0, 48.0))
	on.pressed.connect(func() -> void:
		if last:
			closed.emit()
		else:
			turn_to(page + 1))
	row.add_child(on)
	if not last:
		var out := Buttons.make(Words.of("map_tour", "skip"), Vector2(84.0, 48.0), 16)
		out.pressed.connect(closed.emit)
		row.add_child(out)
	var count := Buttons.words("%d/%d" % [page + 1, PAGES.size()], 16, TripPanel.DIM)
	count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(count)
	box.add_child(row)


func _fill_body(box: VBoxContainer, body: String) -> void:
	var name_: String = _kins.rules.bodies[body].name
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(Portrait.of_flock(Vector2(96.0, 72.0), Trips.number(body), body, "", 1, 0.42))
	var title := Buttons.words(Words.of("map_tour", "title_body").format({"body": name_}), 21, Water.GOLD)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	box.add_child(head)
	box.add_child(_say(Words.of("map_tour", "body_do").format({"n": int(_kins.rules.bodies[body].seasons)})))
	for kind: String in _kins.rules.bodies[body].home:
		box.add_child(_kind_row(kind))
	box.add_child(_say(Words.of("map_tour", "body_for").format({"body": name_, "blow": Words.of("blow", Trips.blow(body))}), Water.PALE))


## Một kiểu đáy biển: mẫu nhìn thấy trên bản đồ, tên, nhận ra bằng gì.
func _kind_row(kind: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(swatch(kind, 58.0))
	if kind == "open_water":
		row.add_child(swatch("whirl", 58.0))
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_child(Buttons.words(_big(Words.of("terrain", kind)), 17, Water.GOLD.lightened(0.2)))
	var look := Buttons.words(Words.of("map_tour", kind + "_look"), 15, TripPanel.BRIGHT)
	look.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(look)
	row.add_child(side)
	return row


static func _big(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


static func swatch(kind: String, wide: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load("res://art/terrain/%s.webp" % kind)
	picture.custom_minimum_size = Vector2(wide, wide)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture


func _text(key: String) -> Label:
	return _say(Words.of("map_tour", key))


func _say(text: String, tone: Color = TripPanel.BRIGHT) -> Label:
	var label := Buttons.words(text, 17, tone)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = (THIN if PAGES[page] in _kins.rules.bodies else WIDE) - 40.0
	return label


func _on_screen(at: Vector2) -> Vector2:
	return (at - _stage.sea.camera.get_screen_center_position()) * _stage.sea.camera.zoom.x + get_viewport().get_visible_rect().size * 0.5


func _process(delta: float) -> void:
	_clock += delta
	var holes: Array[Vector4] = []
	for id in _lit:
		var at := _on_screen(_stage.turn.board.position(id))
		holes.append(Vector4(at.x, at.y, float(_stage.turn.board.areas[id].radius) * _stage.sea.camera.zoom.x * 1.16, 1.0))
	while holes.size() < 16:
		holes.append(Vector4.ZERO)
	_skin.set_shader_parameter("holes", holes)
	_skin.set_shader_parameter("dim", 0.45 if PAGES[page] in ["all", "flow"] else 0.74)
	_marks.queue_redraw()


func _draw_marks() -> void:
	if page < 0:
		return
	var board := _stage.turn.board
	var what := PAGES[page]
	for id in _lit:
		_name(id, what)
	if what in ["all", "flow"]:
		for pack: LeechPackView in _stage.packs.values():
			_put(_on_screen(pack.middle()) + Vector2(0.0, 44.0), Words.of("pack", "name"), 17, Water.RED.lightened(0.45))
	if what == "all":
		_put(_on_screen(board.position("abyss_door")) + Vector2(0.0, -76.0), Words.of("door", "boss"), 18, Water.RED.lightened(0.35))
	if what == "flow":
		for id in _lit:
			var to := board.flows_to(id)
			if to != "":
				_flow(id, to)
	elif what != "all":
		for id in _lit:
			var at := _on_screen(board.position(id))
			var wide := float(board.areas[id].radius) * _stage.sea.camera.zoom.x * (1.06 + 0.02 * sin(_clock * 2.0))
			_marks.draw_arc(at, wide, 0.0, TAU, 72, Color(PreviewView.HOME, 0.85), 2.2, true)
	else:
		var home := _on_screen(board.position(board.data.nest))
		_marks.draw_arc(home, 78.0, 0.0, TAU, 72, Color(Water.GOLD, 0.9), 2.4, true)


## Mũi tên từ chỗ này sang chỗ nước chảy tới, có chấm sáng chạy theo chiều nước.
func _flow(from: String, to: String) -> void:
	var road := Water.path(_stage.turn.board, from, to)
	var line := PackedVector2Array()
	for i in 21:
		line.append(_on_screen(Water.along(road, lerpf(0.28, 0.70, i / 20.0))))
	_marks.draw_polyline(line, Color(Water.PALE, 0.80), 2.6, true)
	var tip := line[-1]
	var way := (tip - line[-3]).normalized()
	_marks.draw_colored_polygon(PackedVector2Array([tip + way * 9.0, tip - way.rotated(0.55) * 9.0, tip - way.rotated(-0.55) * 9.0]), Color(Water.PALE, 0.95))
	var t := fposmod(_clock * 0.45 + from.length() * 0.13, 1.0)
	_marks.draw_circle(Water.along(line, t), 4.0, Color(1.0, 0.42, 0.40, sin(t * PI)), true, -1.0, true)


## Tên chỗ nằm trong vòng sáng của nó, dưới tên là kiểu đáy biển.
func _name(id: String, what: String) -> void:
	var board := _stage.turn.board
	if id == "abyss_door":
		return
	var at := _on_screen(board.position(id))
	var nest: bool = id == board.data.nest
	_put(at + Vector2(0.0, -4.0 if what == "all" else 6.0), board.areas[id].name, 18, Water.GOLD if nest else Color(0.93, 0.98, 1.0))
	if what == "all" and not nest:
		_put(at + Vector2(0.0, 16.0), Words.of("terrain", board.areas[id].terrain), 15, Water.PALE)


func _put(at: Vector2, text: String, size: int, tone: Color) -> void:
	var font := Buttons.PLAIN
	var left := at - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 0.0)
	_marks.draw_string_outline(font, left, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.0, 0.02, 0.03, 0.85))
	_marks.draw_string(font, left, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tone)


## Chú thích lúc xem toàn cảnh: kiểu đáy nào thì mọc ra thân nào. Luôn ở đó, không ai phải nhớ.
static func legend(board: Board) -> CanvasLayer:
	var kins := Kins.new()
	var sheet := CanvasLayer.new()
	sheet.layer = 61
	var card := PanelContainer.new()
	var skin := Buttons.sheet(Color(Water.PALE, 0.30), 1)
	skin.bg_color = Color(0.01, 0.045, 0.065, 0.90)
	skin.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", skin)
	card.position = Vector2(20.0, 246.0)
	sheet.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	for body: String in kins.rules.bodies:
		var mine: bool = board.data.get("body", "") == body
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		for kind: String in kins.rules.bodies[body].home:
			row.add_child(swatch(kind, 38.0))
			var name_ := Buttons.words(_big(Words.of("terrain", kind)), 15, TripPanel.BRIGHT)
			name_.custom_minimum_size.x = 82.0
			row.add_child(name_)
		row.add_child(Buttons.words(Words.of("map_tour", "grows").format({"body": kins.rules.bodies[body].name}), 16, PreviewView.HOME if mine else Water.GOLD.lightened(0.2)))
		box.add_child(row)
	return sheet
