class_name LineUpSheet
extends Control
## Lúc xếp quân: ba đòn của Kẻ Nuốt đã có ai đỡ, chặn được bao nhiêu phần, sáu chỉ số của từng nhóm, kho đội hình,
## và một dòng luôn nói bấm tiếp vào đâu.

const INK := Color(0.90, 0.96, 0.97)
const DIM := Color(0.62, 0.75, 0.78)
const GOOD := Color(0.49, 0.88, 0.74)
const WIDE := 1196.0
## Kho đội hình: góc trên bên trái, và mỗi dạng một ô cao chừng này.
const BAND := Vector2(24.0, 62.0)
const BAND_WIDE := 238.0
const LINE := 56.0

var shape: String = "ranks"
## Thế đang xếp, màn trận đặt vào. Ở đây chỉ đọc.
var up: LineUp
var crew: Array[Dictionary]:
	get: return up.crew if up != null else [] as Array[Dictionary]
var stock: Array[Dictionary]:
	get: return up.stock if up != null else [] as Array[Dictionary]
## Dòng nói bấm tiếp vào đâu.
var step: String = ""
## Dạng mà lời gợi ý đang bảo bấm, ô của nó nháy viền vàng.
var wanted: String = ""
var kins: Dictionary = {}
## Đang học thì chỉ sáng một đòn, rỗng là sáng cả ba.
var only: String = ""
## Đang học thì nhường chỗ cho lời dẫn.
var stats: bool = true
var cover := Cover.new()
var _faces: Dictionary[String, Portrait] = {}
var _skin := Buttons.sheet(Color(Water.PALE, 0.16), 1)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if crew.is_empty():
		return
	_draw_blows(Rect2(size.x - 474.0, 62.0, 450.0, 128.0))
	if not stock.is_empty():
		_draw_band(Rect2(BAND, Vector2(BAND_WIDE, 112.0 + LINE * stock.size())))
	if stats:
		_draw_stats(_stats_box())
		_draw_step()


func _stats_box() -> Rect2:
	return Rect2((size.x - WIDE) * 0.5, size.y - 232.0, WIDE, 122.0)


func _draw_step() -> void:
	var wide := _long(step, 18)
	var at := Vector2((size.x - wide) * 0.5, size.y - 246.0)
	draw_rect(Rect2(at + Vector2(-18.0, -23.0), Vector2(wide + 36.0, 32.0)), Color(0.0, 0.03, 0.05, 0.62))
	_say(at, step, Water.GOLD.lightened(0.35), 18)


## Hàng có cột chỉ số nằm dưới con trỏ, -1 là không có.
func row_at(at: Vector2) -> int:
	var box := _stats_box()
	if not visible or not stats or not box.has_point(at):
		return -1
	var row := crew.size() - 1 - floori((at.x - box.position.x) * 4.0 / box.size.x)
	return row if row >= 0 else -1


## Ô của dạng thứ mấy trong kho đội hình.
func _line(at: int) -> Rect2:
	return Rect2(BAND.x + 6.0, BAND.y + 62.0 + LINE * at, BAND_WIDE - 12.0, LINE - 5.0)


## Dạng nằm dưới con trỏ ở kho đội hình, rỗng là không có.
func kin_at(at: Vector2) -> String:
	if visible:
		for i in stock.size():
			if _line(i).has_point(at):
				return stock[i].kin
	return ""


func _draw_blows(box: Rect2) -> void:
	draw_style_box(_skin, box)
	var blows := cover.moves()
	for i in blows.size():
		var move := blows[i]
		var got := cover.of(shape, move, crew)
		var y := box.position.y + 30.0 + i * 38.0
		var fade := 1.0 if only in ["", move] else 0.28
		var tone := tone_of(got.part)
		_say(Vector2(box.position.x + 16.0, y), Words.of("line_up", move), Color(Water.GOLD.lightened(0.35), fade), 17)
		_say(Vector2(box.position.x + 98.0, y), _who(move, got), Color(INK, fade), 15)
		var text := "%d%%" % roundi(float(got.part) * 100.0)
		_say(Vector2(box.end.x - 16.0 - _long(text, 21), y + 1.0), text, Color(tone, fade), 21)


## Kho đội hình: đủ năm dạng, dạng nào ra trận ở hàng nào, dạng nào nằm trong kho, dạng nào còn thiếu mấy con.
func _draw_band(box: Rect2) -> void:
	draw_style_box(_skin, box)
	var few := int(cover.boss.row_least)
	var most := int(cover.boss.row_most)
	var groups := 0
	var heads := 0
	for one in crew:
		if one.kin != "":
			groups += 1
			heads += int(one.size)
	var from := box.position + Vector2(14.0, 26.0)
	if up.row >= 0:
		draw_rect(box, Water.GOLD, false, 2.0)
	_say(from, Words.fill(Words.of("line_up", "band_pick"), {"place": short_of(up.row)}) if up.row >= 0 else Words.of("line_up", "band"), Water.GOLD.lightened(0.35), 18)
	_say(from + Vector2(0.0, 25.0), Words.fill(Words.of("line_up", "band_count"), {"n": groups, "rows": int(cover.boss.rows), "m": heads, "most": int(cover.boss.rows) * most}), INK, 17)
	for i in stock.size():
		var one := stock[i]
		var row := _line(i)
		var at := up.place(one.kin)
		var short: bool = int(one.size) < few
		var lit: bool = one.kin == up.kin or one.kin == wanted
		var edge := Water.GOLD if lit else (GOOD if at >= 0 else Color(Water.PALE, 0.22))
		var beat := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.005) if one.kin == wanted else 0.9
		draw_rect(row, Color(edge, 0.13 if at >= 0 or lit else 0.05))
		draw_rect(row, Color(edge, beat if at >= 0 or lit else 0.3), false, 2.5 if lit else 1.5)
		_face(one, row, short and at < 0)
		var text := Vector2(row.position.x + 58.0, row.position.y + 21.0)
		_say(text, kins[one.kin].name, INK if at >= 0 or not short else DIM, 16)
		var key := "band_out"
		if at >= 0:
			key = "band_in" if int(one.size) <= most else "band_more"
		elif short:
			key = "band_short" if int(one.size) > 0 else "band_none"
		_say(text + Vector2(0.0, 20.0), Words.fill(Words.of("line_up", key), {"n": mini(one.size, most) if at >= 0 else int(one.size),
			"home": int(one.size) - most, "less": few - int(one.size), "place": short_of(at) if at >= 0 else ""}), Water.RED.lightened(0.4) if short and int(one.size) > 0 else DIM, 14)
	_say(Vector2(from.x, box.end.y - 29.0), Words.fill(Words.of("line_up", "band_rule"), {"few": few, "many": most}), DIM, 13)
	_say(Vector2(from.x, box.end.y - 11.0), Words.of("line_up", "band_home"), DIM, 13)


func _face(one: Dictionary, row: Rect2, dull: bool) -> void:
	if not _faces.has(one.kin):
		_faces[one.kin] = Portrait.of_flock(Vector2(46.0, 43.0), 1, one.body, one.kin, 1, 0.34)
		add_child(_faces[one.kin])
	_faces[one.kin].position = row.position + Vector2(5.0, 4.0)
	_faces[one.kin].modulate = Color(0.55, 0.55, 0.6) if dull else Color.WHITE


static func tone_of(part: float) -> Color:
	return GOOD if part >= 0.95 else (Water.GOLD if part >= 0.55 else Water.RED.lightened(0.25))


func _who(move: String, got: Dictionary) -> String:
	if got.row < 0:
		return Words.of("line_up", "none")
	var key := "whole" if got.whole and got.near else ("late" if got.whole else move + "_half")
	if got.whole and not got.near and float(got.part) >= 0.8:
		key = "near"
	if not got.whole and crew.any(func(one: Dictionary) -> bool: return one.kin != "" and one.body == cover.right_body(move)):
		key = move + "_weak"
	return Words.fill(Words.of("line_up", key), {"kin": kins[crew[got.row].kin].name})


func _draw_stats(box: Rect2) -> void:
	draw_style_box(_skin, box)
	var wide := box.size.x / 4.0
	var most: Array[int] = [0, 0, 0, 0, 0, 0]
	for one in crew:
		if one.kin != "":
			var own := cover.points(one.kin)
			for j in most.size():
				most[j] = maxi(most[j], own[j])
	for i in crew.size():
		# Cột xếp theo mắt nhìn trên sân: đuôi bên trái, mũi bên phải, rồi tới Kẻ Nuốt
		var from := box.position + Vector2(wide * (crew.size() - 1 - i) + 20.0, 28.0)
		if i == up.row:
			draw_rect(Rect2(from.x - 18.0, box.position.y + 2.0, wide - 4.0, box.size.y - 4.0), Color(Water.GOLD, 0.8), false, 2.0)
		if crew[i].kin == "":
			_say(from, Words.of("line_up", "empty"), DIM, 16)
			continue
		var title: String = kins[crew[i].kin].name
		_say(from, title, Water.GOLD.lightened(0.35), 18)
		_say(from + Vector2(_long(title, 18) + 12.0, 0.0), place_of(shape, i), DIM, 15)
		var own := cover.points(crew[i].kin)
		for j in own.size():
			_number(from, j, str(own[j]), Water.GOLD.lightened(0.35) if own[j] == most[j] else INK)
	var foe := box.position + Vector2(wide * 3.0 + 20.0, 28.0)
	draw_rect(Rect2(foe.x - 20.0, box.position.y + 1.0, wide - 1.0, box.size.y - 2.0), Color(Water.RED, 0.10))
	_say(foe, Words.of("line_up", "foe"), Water.RED.lightened(0.45), 18)
	_say(foe + Vector2(_long(Words.of("line_up", "foe"), 18) + 12.0, 0.0), Words.fill(Words.of("line_up", "foe_rage"), cover.foe("swallower", true)), DIM, 13)
	var order: Array = cover.stats.order
	for j in order.size():
		var one := int(cover.foe()[order[j]])
		_number(foe, j, str(one), INK if one > 0 else DIM)
	for i in range(1, 4):
		var x := box.position.x + wide * i
		draw_line(Vector2(x, box.position.y + 14.0), Vector2(x, box.end.y - 12.0), Color(Water.PALE, 0.14), 1.0)


## Một chỉ số: tên bên trái, số canh phải, bốn chữ số vẫn vừa.
func _number(from: Vector2, at: int, text: String, tint: Color) -> void:
	var spot := from + Vector2(140.0 * (at % 2), 29.0 + 25.0 * floorf(at / 2.0))
	_say(spot, Words.of("line_up", cover.stats.order[at]), DIM, 15)
	_say(spot + Vector2(122.0 - _long(text, 19), 1.0), text, tint, 19)


## Tên chỗ đứng, kèm việc của chỗ đó.
func place_of(form: String, at: int) -> String:
	return Words.of("line_up", "at_%s_%d" % [form, at])


## Tên ngắn của một hàng trong hình đang chọn: Mũi, Giữa, Đuôi.
func short_of(at: int) -> String:
	return Words.of("line_up", "short_%s_%d" % [shape, at])


func _long(text: String, size_: int) -> float:
	return Buttons.PLAIN.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x


func _say(at: Vector2, text: String, tint: Color, size_: int) -> void:
	draw_string_outline(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 6, Color(0.0, 0.03, 0.05, 0.8 * tint.a))
	draw_string(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, tint)
