class_name ForkCards
extends CanvasLayer
## Hai thẻ ngả: nhóm vừa mọc thân sẽ lên phái nào. Mỗi thẻ nói chiêu, trong trận làm gì, và việc phải làm để lên.

signal picked(kin: String)

const WIDE := 478.0

var kins: Array[String] = []
var _cards: Array[PanelContainer] = []
var _done: bool = false


## blow là tên đòn mà nhóm này sẽ đỡ, viết sẵn thành chữ.
func setup(rules: Kins, group: Dictionary, blow: String) -> void:
	layer = 66
	kins = rules.paths(group)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.80)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var words := {"name": group.leader, "blow": blow, "body": rules.rules.bodies[group.body].name,
		"kin": rules.rules[group.aim if group.aim != "" else kins[0]].name}
	var ask := "_again" if group.aim != "" else ("_one" if kins.size() == 1 else "")
	box.add_child(Buttons.words(Words.fill(Words.of("fork", "title" + ask), words), 32, TripPanel.BRIGHT, true))
	box.add_child(Buttons.words(Words.fill(Words.of("fork", "line" + ask), words), 18, Color(0.80, 0.90, 0.92), true))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	box.add_child(row)
	for i in kins.size():
		row.add_child(_card(i, rules, group))
	if kins.size() > 1:
		box.add_child(Buttons.words(Words.of("fork", "foot"), 16, TripPanel.DIM, true))
	Buttons.shield(self)


func _card(index: int, rules: Kins, group: Dictionary) -> PanelContainer:
	var kin := kins[index]
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.gui_input.connect(_on_card_input.bind(kin))
	card.mouse_entered.connect(_light.bind(index, true))
	card.mouse_exited.connect(_light.bind(index, false))
	_cards.append(card)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var name_ := HBoxContainer.new()
	name_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_.add_theme_constant_override("separation", 12)
	name_.add_child(Buttons.words(rules.rules[kin].name, 26, Water.GOLD))
	var skill := Buttons.words(Words.fill(Words.of("fork", "has"), {"skill": Words.of("skill", kin)}), 17, Water.PALE)
	skill.size_flags_vertical = Control.SIZE_SHRINK_END
	name_.add_child(skill)
	box.add_child(name_)
	var numbers := {"n": rules.deed_all(kin), "hold": int(rules.rules[Kins.MAW].hold)}
	var sheet := SkillCard.new()
	sheet.setup(kin, WIDE - 36.0, 124.0, ["does", "when", "battle"] as Array[String])
	box.add_child(sheet)
	box.add_child(_row("deed", Words.fill(Words.of("fork", kin + "_deed"), numbers)))
	var why := Buttons.words(Words.of("fork", kin + "_why"), 15, Water.PALE)
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	why.custom_minimum_size.x = WIDE - 40.0
	var pips := Pips.new()
	pips.show_count(rules.deed_all(kin) - rules.deed_left(group, kin), rules.deed_all(kin))
	box.get_child(-1).add_child(pips)
	box.add_child(why)
	var push := Buttons.make(Words.fill(Words.of("fork", "keep" if group.aim == kin else "pick"), {"kin": rules.rules[kin].name}), Vector2(WIDE - 40.0, 46.0), 19)
	push.focus_mode = Control.FOCUS_NONE
	push.pressed.connect(_pick.bind(kin))
	push.mouse_entered.connect(_light.bind(index, true))
	# Thẻ nào ít chữ hơn thì nút vẫn nằm ngang hàng với thẻ bên cạnh
	push.size_flags_vertical = Control.SIZE_SHRINK_END | Control.SIZE_EXPAND
	box.add_child(push)
	_light(index, false)
	return card


func _row(what: String, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	var head := Buttons.words(Words.of("fork", what), 15, TripPanel.DIM)
	head.custom_minimum_size.x = 96.0
	head.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(head)
	var line := Buttons.words(text, 17, TripPanel.BRIGHT)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(line)
	return row


func _light(index: int, on: bool) -> void:
	var skin := Buttons.sheet(Color(Water.GOLD, 0.95 if on else 0.42), 2)
	skin.bg_color = Color(0.015, 0.065, 0.09, 0.97) if on else Color(0.01, 0.045, 0.065, 0.95)
	skin.set_content_margin_all(18)
	_cards[index].add_theme_stylebox_override("panel", skin)


func _on_card_input(event: InputEvent, kin: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_pick(kin)


## Bấm dồn thì chỉ cú đầu được tính.
func _pick(kin: String) -> void:
	if _done or shielded():
		return
	_done = true
	Buttons.lock(self)
	picked.emit(kin)


## Vừa hiện ra thì khoan nhận bấm, kể cả bằng phím.
func shielded() -> bool:
	return get_children().any(func(one: Node) -> bool: return one.is_in_group(Buttons.SHIELD))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2]:
		if event.keycode - KEY_1 < kins.size():
			get_viewport().set_input_as_handled()
			_pick(kins[event.keycode - KEY_1])


func _exit_tree() -> void:
	Tidy.sweep(self)
