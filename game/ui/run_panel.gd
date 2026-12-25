class_name RunPanel
extends CanvasLayer
## Bảng của lượt nhiều nhóm: mỗi nhóm một dòng, và các nút Qua mùa, Nhớ lại, Toàn cảnh.

signal picked(index: int)
signal next
signal recalled
signal looked_wide
signal skilled
signal asked

var _rows: Array[Button] = []
var _list := VBoxContainer.new()
var _side := VBoxContainer.new()
var _note := Label.new()
var _next: Button
var _recall: Button
var _wide: Button
var _ask: Button
## Nút của chiêu tại chỗ, chỉ hiện khi nhóm đang chọn có chiêu đó.
var skill: Button


func setup(count: int) -> void:
	layer = 62
	visible = false
	_list.position = Vector2(24.0, 22.0)
	_list.add_theme_constant_override("separation", 6)
	add_child(_list)
	for i in count:
		var row := Buttons.make("", Vector2(330.0, 40.0), 17)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.focus_mode = Control.FOCUS_NONE
		row.pressed.connect(func() -> void: picked.emit(i))
		_list.add_child(row)
		_rows.append(row)
	_note.add_theme_font_override("font", Buttons.PLAIN)
	_note.add_theme_font_size_override("font_size", 16)
	_note.add_theme_color_override("font_color", Color(0.80, 0.90, 0.92))
	_note.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_note.add_theme_constant_override("shadow_outline_size", 8)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(_note)
	_side.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_side.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_side.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_side.offset_right = -24.0
	_side.offset_bottom = -26.0
	_side.offset_left = -24.0
	_side.offset_top = -26.0
	_side.add_theme_constant_override("separation", 8)
	add_child(_side)
	_wide = _add(Words.of("run", "wide"), Vector2(190.0, 40.0), func() -> void: looked_wide.emit())
	_recall = _add("", Vector2(190.0, 40.0), func() -> void: recalled.emit())
	skill = _add("", Vector2(190.0, 40.0), func() -> void: skilled.emit())
	_ask = _add(Words.of("tip", "button"), Vector2(190.0, 40.0), func() -> void: asked.emit())
	_next = _add(Words.of("run", "next"), Vector2(190.0, 58.0), func() -> void: next.emit())
	_next.add_theme_font_size_override("font_size", 22)


func _add(text: String, least: Vector2, act: Callable) -> Button:
	var button := Buttons.make(text, least, 17)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(act)
	_side.add_child(button)
	return button


## bitten là {nhóm sẽ bị cắn nếu qua mùa bây giờ: tên đầu đàn sẽ chết, rỗng là không}.
func show_state(turn: Turn, state: RunState, orders: Dictionary, lead: int, bitten: Dictionary, can_recall: bool, wide: bool) -> void:
	for i in _rows.size():
		var group := state.groups[i]
		var doing := Words.of("run", "unset")
		if group.home:
			doing = Words.of("run", "home")
		elif group.size <= 0:
			doing = Words.of("run", "gone")
		elif orders.has(i):
			if Turn.SKILLS.has(orders[i]):
				doing = Words.of("run", orders[i])
			elif orders[i] == group.at:
				doing = Words.of("run", "stay")
			else:
				doing = Words.of("run", "going" if turn.dash_via(state, i, orders[i]) == "" else "dash") % turn.board.areas[orders[i]].name
		if group.size > 0 and group.leader == "" and not group.home:
			doing += "   " + Words.of("run", "no_leader") % int(group.heir)
		if i in bitten:
			doing += "   " + (Words.of("run", "dies") % bitten[i] if bitten[i] != "" else Words.of("run", "danger"))
		_rows[i].text = "%d  %s    %s    %s" % [i + 1, group.leader, Words.of("run", "size") % int(group.size), doing]
		_rows[i].disabled = not state.active(i)
		var tone := Water.RED.lightened(0.35) if i in bitten else (Water.GOLD if i == lead else Color(0.86, 0.95, 0.96))
		_rows[i].add_theme_color_override("font_color", tone)
		_rows[i].modulate.a = 1.0 if i == lead or not orders.has(i) else 0.72
	_note.text = Words.of("screen", "season") % (state.season + 1)
	if state.armor > 0:
		_note.text += "     " + Words.of("run", "armor") % state.armor
	for i in state.groups.size():
		var group := state.groups[i]
		if state.active(i) and group.kin == "" and turn.board.is_growing():
			_note.text += "\n" + _next_form(turn, state, i)
		elif state.active(i) and group.kin != "":
			var how := "kin_ready" if turn.kins.ready(group, group.kin) else ("kin_lost" if group.leader == "" else "kin_tired")
			var line := Words.of("run", how).replace("{n}", str(i + 1)).replace("{kin}", turn.kins.rules[group.kin].name)
			_note.text += "\n" + line.replace("{rest}", str(int(group.tired))).replace("{skill}", Words.of("run", "skill_" + str(group.kin)))
	var own := Turn.skill_of(state.groups[lead].kin)
	skill.visible = own != ""
	if own != "":
		skill.disabled = not turn.kins.ready(state.groups[lead], state.groups[lead].kin)
		skill.text = Words.of("run", own + "_button")
	_recall.visible = state.recall > 0
	_recall.disabled = not can_recall
	_recall.text = Words.of("puzzle", "back") if turn.board.is_puzzle() else Words.of("run", "recall") % state.recall
	_wide.text = Words.of("run", "near" if wide else "wide")
	var all_set := range(state.groups.size()).all(func(i: int) -> bool: return orders.has(i) or not state.active(i))
	_next.add_theme_color_override("font_color", Water.GOLD if all_set else Color(0.86, 0.95, 0.96))


## Nhóm này còn thiếu gì thì lên dạng kế tiếp.
func _next_form(turn: Turn, state: RunState, index: int) -> String:
	var kins := turn.kins
	var group := state.groups[index]
	var line := ""
	if group.body == "":
		var best := ""
		for body: String in group.lived:
			# Thân đã có nhóm khác mang thì sống bao lâu ở đó cũng không thành được nữa
			if kins.taken(state, body):
				continue
			if best == "" or group.lived[body] > group.lived[best]:
				best = body
		if best == "":
			return Words.of("run", "form_none").replace("{n}", str(index + 1))
		line = Words.of("run", "form_body").replace("{form}", kins.rules.bodies[best].name).replace("{have}", str(mini(group.lived[best], int(kins.rules.bodies[best].seasons)))).replace("{all}", str(int(kins.rules.bodies[best].seasons)))
	else:
		if group.calling != "":
			line = Words.of("run", "form_called").replace("{kin}", kins.rules[group.calling].name)
		else:
			var ways: Array = kins.paths(group).map(_way.bind(kins, group))
			line = Words.of("run", "form_two" if ways.size() > 1 else "form_one").replace("{first}", ways[0]).replace("{second}", ways[-1])
		line = line.replace("{body}", kins.rules.bodies[group.body].name)
		if group.size < int(kins.rules.kin_size):
			line += Words.of("run", "form_few") % int(kins.rules.kin_size)
		elif group.leader == "":
			line += Words.of("run", "form_leader")
	return line.replace("{n}", str(index + 1))


## Một ngả lên phái: tên phái và đã làm được mấy phần việc.
func _way(kin: String, kins: Kins, group: Dictionary) -> String:
	var all := int(kins.rules[kin][Kins.DEEDS[kin]])
	return Words.of("run", "form_" + kin).replace("{have}", str(all - kins.deed_left(group, kin))).replace("{all}", str(all))


func thinking(on: bool) -> void:
	_ask.text = Words.of("tip", "thinking" if on else "button")


func busy(on: bool) -> void:
	_side.modulate.a = 0.35 if on else 1.0
