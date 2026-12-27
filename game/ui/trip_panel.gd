class_name TripPanel
extends CanvasLayer
## Bảng của một chuyến nuôi. Góc trái trên là đầu đàn, số con và bốn việc phải làm. Góc phải dưới là chiêu và các nút.

signal looked_wide
signal recalled
signal asked
signal skilled
## Vừa chạm lần đầu vào nút chiêu: mới xem, chưa dùng.
signal peeked
signal switched

const SMALL := 16
## Dấu đầu dòng của một việc.
const LATER := 0
const NOW := 1
const DONE := 2
const DIM := Color(0.62, 0.76, 0.80)
const BRIGHT := Color(0.95, 0.98, 1.0)

var by_touch: bool = false
## Lời dẫn đang mời dùng chiêu thì nút chiêu sáng nhịp.
var lit: bool = false
var list := PanelContainer.new()
var side := VBoxContainer.new()
## Nút chiêu, chỉ hiện khi nhóm đã có phái.
var skill: Button
var switch: Button
## Tờ mô tả chiêu đang mở, null là không mở.
var sheet: PanelContainer
var _kin: String = ""
## Ngón tay chạm thì tờ mô tả nằm lại sau khi nhấc tay, tới lần chạm sau.
var _pinned: bool = false
var _first_touch: bool = false
var _name := Buttons.words("", 20, Water.GOLD)
var _flock := Pips.new()
var _count := Buttons.words("", SMALL, BRIGHT)
var _foot := Buttons.words("", SMALL, DIM)
## Mỗi việc một dòng: mark (dấu đầu dòng), look (dấu nào), text, pips.
var _rows: Array[Dictionary] = []
var _wide: Button
var _recall: Button
var _ask: Button


## many là số việc: chuyến nuôi có bốn, thế cờ không có.
func setup(many: int) -> void:
	layer = 62
	visible = false
	list.position = Vector2(20.0, 18.0)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	list.add_theme_stylebox_override("panel", Buttons.sheet())
	add_child(list)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 7)
	list.add_child(box)
	box.add_child(_line([_name, _flock, _count], 12))
	for i in many:
		box.add_child(_add_row(i))
	if many > 0:
		var rule := HSeparator.new()
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.modulate.a = 0.35
		box.add_child(rule)
	box.add_child(_foot)
	side.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	side.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	side.grow_vertical = Control.GROW_DIRECTION_BEGIN
	side.offset_right = -24.0
	side.offset_left = -24.0
	side.offset_bottom = -26.0
	side.offset_top = -26.0
	side.add_theme_constant_override("separation", 8)
	add_child(side)
	_wide = _add_button(looked_wide.emit)
	_recall = _add_button(recalled.emit)
	_ask = _add_button(asked.emit)
	thinking(false)
	skill = _add_button(_on_skill)
	skill.custom_minimum_size.y = 62.0
	skill.gui_input.connect(_on_skill_input)
	skill.mouse_entered.connect(_explain)
	skill.mouse_exited.connect(func() -> void:
		if not _pinned:
			put_sheet_away())


## Trước cú bấm thì biết là chuột hay ngón tay. Chiêu đang nghỉ thì chạm vào vẫn đọc được tờ mô tả.
func _on_skill_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_first_touch = event.device == InputEvent.DEVICE_ID_EMULATION and not _pinned
		if _first_touch:
			_explain()
			_pinned = true


func _on_skill() -> void:
	if _first_touch:
		peeked.emit()
	else:
		skilled.emit()


func put_sheet_away() -> void:
	_pinned = false
	if sheet != null:
		sheet.queue_free()
		sheet = null


## Rê vào nút chiêu thì tờ mô tả hiện ngay bên cạnh.
func _explain() -> void:
	if _pinned:
		return
	put_sheet_away()
	if _kin == "":
		return
	sheet = PanelContainer.new()
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := Buttons.sheet(Color(Water.GOLD, 0.6), 2)
	skin.bg_color.a = 0.95
	sheet.add_theme_stylebox_override("panel", skin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	sheet.add_child(box)
	box.add_child(Buttons.words(Words.of("skill", _kin), 22, Water.GOLD))
	var card := SkillCard.new()
	card.setup(_kin, 420.0, 126.0)
	box.add_child(card)
	box.add_child(Buttons.words(Words.of("skill_card", "rest_line"), 15, DIM))
	sheet.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	sheet.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	sheet.offset_right = -254.0
	sheet.offset_left = -254.0
	sheet.offset_bottom = -26.0
	sheet.offset_top = -26.0
	add_child(sheet)


func _line(parts: Array[Control], gap: int) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", gap)
	for part in parts:
		line.add_child(part)
	return line


func _add_row(index: int) -> HBoxContainer:
	var mark := Control.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.custom_minimum_size = Vector2(18.0, 18.0)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.draw.connect(_draw_tick.bind(index))
	var pips := Pips.new()
	pips.radius = 4.5
	var row := {"mark": mark, "look": LATER, "text": Buttons.words("", 17, BRIGHT), "pips": pips}
	_rows.append(row)
	var parts: Array[Control] = [mark, row.text, pips]
	if index == 1:
		switch = Buttons.make(Words.of("trip", "switch"), Vector2(0.0, 28.0), 14)
		switch.focus_mode = Control.FOCUS_NONE
		switch.pressed.connect(switched.emit)
		parts.append(switch)
	return _line(parts, 9)


func _add_button(act: Callable) -> Button:
	var button := Buttons.make("", Vector2(214.0, 42.0), 17)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(act)
	side.add_child(button)
	return button


## Cả bảng, gọi lúc tới lượt người chơi.
func show_state(turn: Turn, state: RunState, tip: Tip, can_recall: bool, wide: bool) -> void:
	fill(turn, state, tip)
	var group := state.groups[0]
	skill.visible = group.kin != ""
	_kin = group.kin
	if group.kin != "":
		var how := "skill" if turn.kins.ready(group, group.kin) else ("skill_lost" if group.leader == "" else "skill_tired")
		skill.disabled = how != "skill"
		skill.text = Words.fill(Words.by_hand("trip", how, by_touch), {"skill": Words.of("skill", group.kin), "n": int(group.tired)}) + "\n" + Words.of("skill_card", str(group.kin) + "_short")
	if switch != null:
		switch.visible = group.aim != "" and group.kin == "" and turn.kins.paths(group).size() > 1
	_recall.visible = state.recall > 0
	_recall.disabled = not can_recall
	_recall.text = Words.of("trip", "recall_free") if turn.board.is_puzzle() else Words.fill(Words.of("trip", "recall"), {"n": state.recall})
	_wide.text = Words.by_hand("trip", "near" if wide else "wide", by_touch)


## Riêng góc trái, gọi cả trong lúc diễn để chấm đầy dần theo cảnh.
func fill(turn: Turn, state: RunState, tip: Tip) -> void:
	var group := state.groups[0]
	var half := minf(0.5, group.food / float(turn.hunters.kinds.first_cell.split_food))
	_name.text = group.leader if turn.board.is_trip() else turn.kins.rules[group.kin].name
	if _name.text == "":
		_name.text = Words.of("trip", "no_leader")
	_name.add_theme_color_override("font_color", Water.GOLD if group.leader != "" else DIM)
	_flock.show_count(group.size + half, maxi(int(turn.board.data.need), group.size))
	_count.text = Words.fill(Words.of("trip", "size"), {"n": int(group.size)})
	if not _rows.is_empty():
		var tasks := TripGuide.tasks(turn, state, tip)
		for i in _rows.size():
			_rows[i].look = DONE if tasks[i].done else (NOW if tasks[i].now else LATER)
			_rows[i].text.text = tasks[i].text
			_rows[i].text.add_theme_color_override("font_color", BRIGHT if tasks[i].now else DIM)
			_rows[i].pips.show_count(tasks[i].have, 0 if tasks[i].done else tasks[i].all)
			_rows[i].mark.queue_redraw()
	_foot.text = Words.fill(Words.of("trip", "season"), {"n": state.season + 1})
	if turn.board.is_puzzle():
		_foot.text = Words.fill(Words.of("trip", "left"), {"n": int(turn.board.data.limit) - state.season})
	if state.armor > 0:
		_foot.text += "  ·  " + Words.fill(Words.of("trip", "armor"), {"n": state.armor})
	list.reset_size()


## Chép một chuyện vừa diễn vào bản đang hiện. after là sổ lúc hết mùa.
static func follow(shown: RunState, one: Dictionary, after: RunState) -> void:
	if not one.has("group"):
		return
	var group := shown.groups[int(one.group)]
	match one.type:
		"eat":
			group.food = one.food
		"split":
			group.size = one.size
			group.food = one.food
		"deed":
			for key in Kins.TALLY:
				group[key] = after.groups[int(one.group)].duplicate(true)[key]
		"body":
			group.body = one.body
		"kin":
			group.kin = one.kin
		"attack":
			group.size = one.left
			shown.armor -= int(one.blocked)
			if one.leader != "":
				group.leader = ""
		"heir":
			group.leader = one.name
		"nest":
			shown.reached_nest = after.reached_nest


func _process(_delta: float) -> void:
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
	skill.modulate = Color(1.0 + 0.7 * beat, 1.0 + 0.5 * beat, 1.0 + 0.1 * beat) if lit and not skill.disabled else Color.WHITE


func thinking(on: bool) -> void:
	_ask.text = Words.of("tip", "thinking") if on else Words.by_hand("trip", "ask", by_touch)


func busy(on: bool) -> void:
	if on:
		put_sheet_away()
	side.modulate.a = 0.35 if on else 1.0


func _draw_tick(index: int) -> void:
	var mark: Control = _rows[index].mark
	var middle := mark.size * 0.5
	match int(_rows[index].look):
		DONE:
			mark.draw_polyline(PackedVector2Array([middle + Vector2(-6.0, 0.0), middle + Vector2(-1.5, 5.0), middle + Vector2(7.0, -6.0)]), Water.MINT, 2.6, true)
		NOW:
			mark.draw_circle(middle, 9.0, Color(Water.GOLD, 0.18), true, -1.0, true)
			mark.draw_arc(middle, 6.0, 0.0, TAU, 28, Water.GOLD, 1.8, true)
			mark.draw_circle(middle, 2.6, Water.GOLD, true, -1.0, true)
		_:
			mark.draw_arc(middle, 5.5, 0.0, TAU, 28, Color(DIM, 0.6), 1.4, true)
