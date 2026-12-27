class_name MapTour
extends CanvasLayer
## Đọc bản đồ: hiện một lần sau cảnh Kẻ Nuốt chắn cửa, trước bảng đội. Năm trang, mỗi trang chỉ sáng lên những chỗ đang nói tới.
## Xem lại bằng nút trong bảng Điều kiện tiến hóa ở góc nhìn Toàn cảnh.

signal closed

const SPOT := preload("res://ui/shaders/spotlight.gdshader")
const PAGES: Array[String] = ["all", "dome", "glider", "crawler", "flow"]
const WIDE := 440.0
const NARROW := 412.0
## Chỗ đặt thẻ của từng trang, để thẻ không đè lên chỗ nào đang nói tới.
const SPOTS := {"all": Vector2(20.0, 20.0), "crawler": Vector2(352.0, 40.0), "dome": Vector2(60.0, 40.0),
	"glider": Vector2(824.0, 40.0), "flow": Vector2(20.0, 20.0)}
## Lối qua thì chỉ có tên, viết mờ. Chỗ ở có thêm một dòng nhỏ nói kiểu đáy, mờ hơn tên.
const PASSAGES: Array[String] = ["stream", "gap", "pass"]

var page: int = -1
## Nút lật trang, cũng là nút chính.
var go: Button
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
	turn_to(0)
	Buttons.shield(self)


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
	_card.position = SPOTS[what]
	_card.custom_minimum_size.x = WIDE if what in _kins.rules.bodies else NARROW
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
			for n in 2:
				box.add_child(_text("flow_%d" % (n + 1)))
			box.add_child(Buttons.words(Words.of("map_tour", "again"), 15, Water.PALE))
		_:
			_fill_body(box, what)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var last := page == PAGES.size() - 1
	go = Buttons.make_main(Words.of("map_tour", "done" if last else "next"), Vector2(190.0 if last or what == "all" else 140.0, 48.0))
	go.pressed.connect(_go_on)
	row.add_child(go)
	if not last:
		var out := Buttons.make(Words.of("map_tour", "skip"), Vector2(84.0, 48.0), 16)
		out.pressed.connect(_leave)
		row.add_child(out)
	var count := Buttons.words("%d/%d" % [page + 1, PAGES.size()], 16, TripPanel.DIM)
	count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(count)
	box.add_child(row)


func _go_on() -> void:
	if page == PAGES.size() - 1:
		_leave()
	else:
		turn_to(page + 1)


## Bấm dồn thì chỉ cú đầu được tính.
func _leave() -> void:
	Buttons.lock(self)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and _clock > Buttons.SHIELD_TIME and not go.disabled:
		get_viewport().set_input_as_handled()
		_go_on()


func _fill_body(box: VBoxContainer, body: String) -> void:
	var name_: String = _kins.rules.bodies[body].name
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(Portrait.of_flock(Vector2(96.0, 72.0), Trips.number(body), body, "", 1, 0.42))
	var title := VBoxContainer.new()
	title.add_theme_constant_override("separation", 0)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.add_child(Buttons.words(Words.of("map_tour", "kicker"), 16, Water.PALE))
	title.add_child(Buttons.words(Words.fill(Words.of("map_tour", "title_body"), {"body": name_}), 25, Water.GOLD))
	head.add_child(title)
	box.add_child(head)
	box.add_child(_say(Words.fill(Words.of("map_tour", "body_do"), {"a": place_of(_stage.turn.board, _kins.rules.bodies[body].home[0]),
		"b": place_of(_stage.turn.board, _kins.rules.bodies[body].home[1])})))
	for kind: String in _kins.rules.bodies[body].home:
		box.add_child(_place_row(kind))
	box.add_child(_say(Words.of("map_tour", body + "_for"), Water.PALE))


## Một chỗ phải sống: mẫu đáy nhìn thấy trên bản đồ, tên chỗ, và vì sao sống ở đó thì ra dạng đó.
func _place_row(kind: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var picture := swatch(kind, 74.0)
	picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(picture)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 2)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	line.add_child(Buttons.words(place_of(_stage.turn.board, kind), 18, Water.GOLD.lightened(0.2)))
	var sort := Buttons.words(Words.of("terrain", kind), 14, TripPanel.DIM)
	sort.size_flags_vertical = Control.SIZE_SHRINK_END
	line.add_child(sort)
	side.add_child(line)
	var why := Buttons.words(Words.of("map_tour", kind + "_why"), 16, TripPanel.BRIGHT)
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(why)
	row.add_child(side)
	return row


## Những chỗ còn phải sống một mùa nữa mới mọc được thân, viết thành chữ để ghép vào câu.
static func places_left(turn: Turn, group: Dictionary, body: String) -> String:
	var found: Array[String] = []
	for kind in turn.kins.homes_left(group, body):
		found.append(place_of(turn.board, kind))
	return Words.of("map_tour", "both").join(found)


static func place_of(board: Board, kind: String) -> String:
	for id in board.areas:
		if board.areas[id].terrain == kind:
			return board.areas[id].name
	return ""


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
	label.custom_minimum_size.x = (WIDE if PAGES[page] in _kins.rules.bodies else NARROW) - 40.0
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
		for id in _lit:
			if _kins.home_of(board.areas[id].terrain) != "" and id != board.data.nest:
				_marks.draw_arc(_on_screen(board.position(id)), float(board.areas[id].radius) * _stage.sea.camera.zoom.x * 1.02, 0.0, TAU, 72, Color(PreviewView.HOME, 0.75), 2.0, true)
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
	var passage: bool = board.areas[id].terrain in PASSAGES
	_put(at + Vector2(0.0, 6.0 if passage or nest or what == "flow" else -4.0), board.areas[id].name, 16 if passage else 18,
		Water.GOLD if nest else Color(0.93, 0.98, 1.0, 0.62 if passage else 1.0))
	if what != "flow" and not nest and not passage:
		_put(at + Vector2(0.0, 15.0), Words.of("terrain", board.areas[id].terrain), 14, Color(Water.PALE, 0.62))


func _put(at: Vector2, text: String, size: int, tone: Color) -> void:
	var font := Buttons.PLAIN
	var left := at - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 0.0)
	_marks.draw_string_outline(font, left, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.0, 0.02, 0.03, 0.85 * tone.a))
	_marks.draw_string(font, left, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tone)


## Chú thích lúc xem toàn cảnh: sống ở hai chỗ nào thì mọc ra thân nào. Luôn ở đó, không ai phải nhớ.
static func legend(board: Board, read_again: Callable) -> PanelContainer:
	var kins := Kins.new()
	var card := PanelContainer.new()
	var skin := Buttons.sheet(Color(Water.PALE, 0.30), 1)
	skin.bg_color = Color(0.01, 0.045, 0.065, 0.90)
	skin.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", skin)
	card.position = Vector2(20.0, 246.0)
	card.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	box.add_child(Buttons.words(Words.of("map_tour", "legend"), 16, Water.GOLD))
	for body in Trips.ORDER:
		var mine: bool = board.data.get("body", "") == body
		var home: Array = kins.rules.bodies[body].home
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		for kind: String in home:
			row.add_child(swatch(kind, 32.0))
		row.add_child(Buttons.words(" " + Words.fill(Words.of("map_tour", "legend_row"), {"body": kins.rules.bodies[body].name,
			"a": place_of(board, home[0]), "b": place_of(board, home[1])}), 15, PreviewView.HOME if mine else TripPanel.BRIGHT))
		box.add_child(row)
	# Bảng chỉ để đọc, bấm lên nó vẫn là bấm xuống biển
	for one: Control in [card, box] + box.find_children("*", "Control", true, false):
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var again := Buttons.make(Words.of("map_tour", "open"), Vector2(170.0, 38.0), 15)
	again.focus_mode = Control.FOCUS_NONE
	again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	again.pressed.connect(read_again)
	box.add_child(again)
	return card
