class_name RosterScreen
extends CanvasLayer
## Bảng Đội đánh Kẻ Nuốt: ba đòn của nó, mỗi đòn một cột, dưới mỗi cột là chỗ của nhóm đỡ đòn đó.
##
## Chuyến nào cũng bắt đầu và kết thúc ở đây. Chỉ có một nút chính.

## "pack" là mở Mang theo gì, "go" là lên đường, "fight" là ra trận, tên một thân là tập đòn của thân đó.
signal chosen(key: String)

## Đứng trước tên một dạng: đi nuôi thêm dạng đó.
const RAISE := "raise:"

const WIDE := 366.0
const POSE := Vector2(338.0, 168.0)
const FACE := Vector2(118.0, 92.0)

## Nút chính duy nhất.
var main: Button
## Chỗ của từng thân: {thân: kiểu chỗ}.
var kinds: Dictionary[String, String] = {}
var _trips: Trips
var _roster: Roster
var _kins: Dictionary = DataFiles.read("kins")
var _due: String = ""
var _glow: Control
var _age: float = 0.0


## moved là vừa đổi từ ván của bản cũ sang ("trips" hay "map"), nên phải nói vì sao màn hình khác.
func setup(trips: Trips, roster: Roster, moved: String = "") -> void:
	layer = 64
	_trips = trips
	_roster = roster
	_due = trips.next(roster)
	for body in Trips.ORDER:
		kinds[body] = trips.kind_of(roster, body)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 13)
	add_child(box)
	box.add_child(Buttons.words(Words.of("board", "title"), 33, TripPanel.BRIGHT, true))
	var line := Buttons.words(_line(moved), 18, Color(0.80, 0.90, 0.92), true)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 980.0
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(line)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	box.add_child(row)
	for body in Trips.ORDER:
		row.add_child(_column(body))
	box.add_child(_foot())
	Buttons.shield(self)


func _name_of(body: String) -> String:
	return _kins.bodies[body].name


## Dòng dưới tên bảng: đang tới đâu, và vì sao phải làm việc kế tiếp.
func _line(moved: String) -> String:
	if moved != "":
		return Words.of("board", "sub_moved_" + moved)
	if _roster.want != "":
		return Words.fill(Words.of("board", "sub_want"), {"kin": _kins[_roster.want].name, "n": Trips.number(_due)})
	if _due == "":
		return Words.of("board", "sub_all" if kinds.values().count(Trips.READY) == kinds.size() else "sub_all_again")
	var short := Trips.ORDER.filter(func(body: String) -> bool: return kinds[body] == Trips.SHORT)
	if not short.is_empty():
		var each := short.map(func(body: String) -> String:
			return Words.fill(Words.of("board", "sub_short_one"), {"name": _roster.slots[body].leader, "n": int(_roster.slots[body].size)}))
		return Words.fill(Words.of("board", "sub_short"), {"short": ", ".join(each), "need": Trips.need(short[0])})
	var have := kinds.values().count(Trips.READY)
	return Words.fill(Words.of("board", "sub_%d" % have), {"body": _name_of(_due), "how": Words.of("board", _due + "_how")})


func _column(body: String) -> PanelContainer:
	var move := Trips.blow(body)
	var due := body == _due
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDE
	var skin := Buttons.sheet(Color(Water.GOLD, 0.9) if due else Color(0.45, 0.65, 0.68, 0.30), 2 if due else 1)
	skin.bg_color = Color(0.015, 0.06, 0.085, 0.94)
	card.add_theme_stylebox_override("panel", skin)
	card.modulate = Color(1, 1, 1, 1) if kinds[body] != Trips.EMPTY else Color(0.80, 0.84, 0.86, 1)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	card.add_child(box)
	var pose := Portrait.of_boss(POSE, move)
	pose.alive = due
	box.add_child(pose)
	var caption := VBoxContainer.new()
	caption.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caption.offset_left = 10.0
	caption.offset_bottom = -4.0
	caption.offset_top = -4.0
	caption.add_theme_constant_override("separation", -2)
	caption.add_child(_shade(Buttons.words(Words.of("board", move), 25, TripPanel.BRIGHT)))
	caption.add_child(_shade(Buttons.words(Words.of("board", move + "_look"), 15, Color(0.86, 0.93, 0.94))))
	pose.add_child(caption)
	var need := HBoxContainer.new()
	need.add_theme_constant_override("separation", 6)
	need.add_child(Buttons.words(Words.of("board", "need").replace("{body}", "").strip_edges(), 19, TripPanel.BRIGHT))
	need.add_child(Buttons.words(_name_of(body), 19, Water.GOLD))
	box.add_child(need)
	var why := Buttons.words(Words.of("board", body + "_why"), 16, Color(0.76, 0.87, 0.89))
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	why.custom_minimum_size = Vector2(WIDE - 30.0, 68.0)
	box.add_child(why)
	box.add_child(_slot(body))
	if _due == "" or not _roster.spare.is_empty():
		box.add_child(_other(body))
	return card


## Dạng còn lại của thân này: chưa có thì nuôi thêm, có rồi thì nằm chờ ở tổ để thay quân. Chỉ hiện khi đã đủ quân ra trận.
func _other(body: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 46.0
	row.add_theme_constant_override("separation", 10)
	var rest: Array = _kins.bodies[body].kins.filter(func(each: String) -> bool: return each != _roster.slots[body].kin)
	# Nhóm chính của thân này đang thiếu con thì nuôi lại nó trước
	var kin: String = _roster.slots[body].kin if kinds[body] == Trips.SHORT or rest.is_empty() else rest[0]
	var open := _trips.open_kins(_roster)
	if rest.is_empty() and not kin in open:
		row.add_child(Buttons.words(Words.of("board", "other_none"), 16, TripPanel.DIM))
		return row
	var have := 0
	for one in _trips.stock(_roster):
		if one.kin == kin:
			have = one.size
	row.add_child(Portrait.of_flock(Vector2(56.0, 44.0), Trips.number(body), body, kin, 1, 0.36))
	var key := "other_yet" if have == 0 else ("other_have" if have >= Trips.need(body) else "other_short")
	var words := Buttons.words(Words.fill(Words.of("board", key), {"kin": _kins[kin].name, "n": have, "need": Trips.need(body)}), 16,
		TripPanel.BRIGHT if have > 0 else TripPanel.DIM)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	if kin in open:
		var raise := Buttons.make(Words.of("board", "other_raise" if have == 0 else "other_again"), Vector2(112.0, 38.0), 16)
		raise.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		raise.pressed.connect(choose.bind(RAISE + kin))
		row.add_child(raise)
	return row


func _shade(label: Label) -> Label:
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_outline_size", 8)
	return label


## Chỗ của nhóm. Bốn kiểu, nhìn viền là biết: đứt là chưa tới, vàng là phải lo ngay, xanh là xong.
func _slot(body: String) -> PanelContainer:
	var kind := kinds[body]
	var slot: Dictionary = _roster.slots[body]
	var due := body == _due
	var tone: Color = Water.MINT if kind == Trips.READY else (Water.GOLD if due else Color(TripPanel.DIM, 0.55))
	var card := PanelContainer.new()
	card.custom_minimum_size.y = 118.0
	var skin := Buttons.sheet(Color(tone, 0.85), 0 if kind == Trips.EMPTY else 2)
	skin.bg_color = Color(0.0, 0.03, 0.045, 0.75)
	skin.set_content_margin_all(11)
	card.add_theme_stylebox_override("panel", skin)
	if kind == Trips.EMPTY:
		card.draw.connect(_draw_dashes.bind(card, tone))
	elif due:
		_glow = card
		card.draw.connect(_draw_glow.bind(card))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 13)
	card.add_child(row)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 4)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if slot.kin == "":
		words.add_child(Buttons.words(Words.of("board", kind), 20, tone.lightened(0.15) if due else TripPanel.DIM))
		words.add_child(Buttons.words(Words.fill(Words.of("board", "trip"), {"n": Trips.number(body)}), 16, TripPanel.BRIGHT if due else TripPanel.DIM))
		if due:
			words.add_child(_dots(0, Trips.need(body)))
			words.add_child(Buttons.words(Words.of("board", "nobody"), 15, TripPanel.DIM))
		row.add_child(words)
		return card
	row.add_child(Portrait.of_flock(FACE, Trips.number(body), body, slot.kin, 1, 0.62))
	words.add_child(Buttons.words(slot.leader, 20, Water.GOLD))
	words.add_child(Buttons.words(Words.fill(Words.of("board", "crew"), {"kin": _kins[slot.kin].name, "n": int(slot.size)}), 16, TripPanel.BRIGHT))
	words.add_child(_dots(int(slot.size), maxi(Trips.need(body), int(slot.size))))
	var end := HBoxContainer.new()
	end.add_theme_constant_override("separation", 7)
	if kind == Trips.READY:
		end.add_child(Buttons.tick(Water.MINT))
	end.add_child(Buttons.words(Words.fill(Words.of("board", kind), {"n": int(slot.size), "need": Trips.need(body)}), 17, tone.lightened(0.15)))
	words.add_child(end)
	row.add_child(words)
	return card


func _dots(have: int, all: int) -> Pips:
	var pips := Pips.new()
	pips.radius = 5.0
	pips.show_count(have, all)
	return pips


## Một nút chính ở giữa. Đòn nào đã có nhóm đỡ thì tập lại được, bằng nút nhỏ bên cạnh.
func _foot() -> HBoxContainer:
	var key := "fight" if _due == "" else ("pack" if not _roster.packed else "go")
	var text := "go_fight" if key == "fight" else ("go_pack" if key == "pack" else ("go_again" if kinds[_due] == Trips.SHORT else "go_out"))
	if key == "go" and _roster.want != "":
		text = "go_want"
	main = Buttons.make_main(Words.fill(Words.of("board", text), {"body": _name_of(_due) if _due != "" else "", "kin": _kins[_roster.want].name if _roster.want != "" else ""}))
	main.set_meta("key", key)
	main.pressed.connect(choose.bind(key))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.add_child(main)
	if _roster.want != "":
		var stay := Buttons.make(Words.of("board", "stay"), Vector2(170.0, 42.0), 16)
		stay.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		stay.pressed.connect(choose.bind("stay"))
		row.add_child(stay)
		return row
	for body in Trips.ORDER:
		if _roster.slots[body].kin != "":
			var word := "practise" if body in _roster.learnt else "try"
			var small := Buttons.make(Words.fill(Words.of("board", word), {"blow": Words.of("blow", Trips.blow(body))}), Vector2(150.0, 42.0), 16)
			small.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			small.pressed.connect(choose.bind(body))
			row.add_child(small)
	return row


## Bấm dồn thì chỉ cú đầu được tính.
func choose(key: String) -> void:
	Buttons.lock(self)
	chosen.emit(key)


func _process(delta: float) -> void:
	_age += delta
	if _glow != null:
		_glow.queue_redraw()


func _draw_glow(card: Control) -> void:
	var beat := 0.5 + 0.5 * sin(_age * 3.2)
	card.draw_rect(Rect2(Vector2.ZERO, card.size).grow(3.0 + 2.0 * beat), Color(Water.GOLD, 0.10 + 0.20 * beat), false, 4.0, true)


func _draw_dashes(card: Control, tone: Color) -> void:
	var box := Rect2(Vector2.ZERO, card.size).grow(-1.0)
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		card.draw_dashed_line(corners[i], corners[(i + 1) % 4], tone, 1.6, 9.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and _age > Buttons.SHIELD_TIME and not main.disabled:
		# Bấm xong là bảng có thể đã rời màn hình, nên nhận phím trước rồi mới làm
		get_viewport().set_input_as_handled()
		choose(main.get_meta("key"))


func _exit_tree() -> void:
	Tidy.sweep(self)
