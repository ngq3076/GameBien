class_name LineUpSheet
extends Control
## Bản vẽ thử, chờ duyệt: lúc xếp quân thấy ngay ba đòn của Kẻ Nuốt đã có ai đỡ, và sáu chỉ số của từng nhóm.

const INK := Color(0.90, 0.96, 0.97)
const DIM := Color(0.62, 0.75, 0.78)
const GOOD := Color(0.49, 0.88, 0.74)
const WIDE := 1196.0

var shape: String = "ranks"
var crew: Array[Dictionary] = []
var kins: Dictionary = {}
## Đang học thì chỉ sáng một đòn, rỗng là sáng cả ba.
var only: String = ""
## Đang học thì nhường chỗ cho lời dẫn.
var stats: bool = true
var cover := Cover.new()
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
	if stats:
		_draw_stats(Rect2((size.x - WIDE) * 0.5, size.y - 232.0, WIDE, 122.0))


func _draw_blows(box: Rect2) -> void:
	draw_style_box(_skin, box)
	for i in Cover.MOVES.size():
		var move := Cover.MOVES[i]
		var got := cover.of(shape, move, crew)
		var y := box.position.y + 30.0 + i * 38.0
		var fade := 1.0 if only in ["", move] else 0.28
		var tone := tone_of(got.part)
		_say(Vector2(box.position.x + 16.0, y), Words.of("line_up", move), Color(Water.GOLD.lightened(0.35), fade), 17)
		_say(Vector2(box.position.x + 98.0, y), _who(move, got), Color(INK, fade), 15)
		var text := "%d%%" % roundi(float(got.part) * 100.0)
		_say(Vector2(box.end.x - 16.0 - _long(text, 21), y + 1.0), text, Color(tone, fade), 21)


static func tone_of(part: float) -> Color:
	return GOOD if part >= 0.95 else (Water.GOLD if part >= 0.55 else Water.RED.lightened(0.25))


func _who(move: String, got: Dictionary) -> String:
	if got.row < 0:
		return Words.of("line_up", "none")
	var key := "whole" if got.whole and not got.run else ("late" if got.whole else move + "_half")
	if got.whole and got.run and float(got.part) >= 0.8:
		key = "near"
	if not got.whole and crew.any(func(one: Dictionary) -> bool: return one.kin != "" and one.body == Cover.BEST[move][0]):
		key = move + "_weak"
	return Words.of("line_up", key).format({"kin": kins[crew[got.row].kin].name})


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
	for j in Cover.STATS.size():
		var has: bool = Cover.FOE.has(Cover.STATS[j])
		_number(foe, j, str(roundi(Cover.FOE[Cover.STATS[j]] * cover.foe_grown)) if has else "0", INK if has else DIM)
	for i in range(1, 4):
		var x := box.position.x + wide * i
		draw_line(Vector2(x, box.position.y + 14.0), Vector2(x, box.end.y - 12.0), Color(Water.PALE, 0.14), 1.0)


## Một chỉ số: tên bên trái, số canh phải, bốn chữ số vẫn vừa.
func _number(from: Vector2, at: int, text: String, tint: Color) -> void:
	var spot := from + Vector2(140.0 * (at % 2), 29.0 + 25.0 * floorf(at / 2.0))
	_say(spot, Words.of("line_up", Cover.STATS[at]), DIM, 15)
	_say(spot + Vector2(122.0 - _long(text, 19), 1.0), text, tint, 19)


## Tên chỗ đứng, kèm việc của chỗ đó.
func place_of(form: String, at: int) -> String:
	return Words.of("line_up", "at_%s_%d" % [form, at])


func _long(text: String, size_: int) -> float:
	return Buttons.PLAIN.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x


func _say(at: Vector2, text: String, tint: Color, size_: int) -> void:
	draw_string_outline(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 6, Color(0.0, 0.03, 0.05, 0.8 * tint.a))
	draw_string(Buttons.PLAIN, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, tint)
