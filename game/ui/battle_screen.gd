class_name BattleScreen
extends Node2D
## Trận với Kẻ Nuốt: xếp đội hình, rồi mỗi nhịp đọc đòn và ra một lệnh.
##
## Luật nằm ở systems/boss_battle.gd, cách diễn ở arena_view.gd, lời dẫn ở battle_coach.gd.

signal ready_for_input
signal _picked(row: int)

## Đội vừa đánh được nhớ lại, để đánh lại khỏi phải xếp từ đầu.
static var team: Array[String] = ["bone_root", "lance_fin", "bone_root"]
## Tên ba đầu đàn. Con nào đã hóa hình thì giữ tên cũ, còn lại đặt mới mỗi lần mở game.
static var names: Array[String] = []
## Đánh lại ngay thì bỏ qua bước xếp đội.
static var straight_in: bool = false

var battle := BossBattle.new()
var state: BattleState
var arena := ArenaView.new()
var coach := BattleCoach.new()
var panel := BattlePanel.new()
## Máy tự chơi thì đặt sẵn, để lần nào quay phim cũng ra cùng một trận.
var seed_: int = -1

var _hud := Hud.new()
var _menu := PauseMenu.new()
var _busy: bool = true
var _kins: Dictionary = DataFiles.read("kins")


func _ready() -> void:
	add_child(arena)
	add_child(_hud)
	add_child(panel)
	add_child(_menu)
	_hud.make_room_below(104.0, 1190.0)
	panel.ordered.connect(give)
	panel.asked.connect(ask_tip)
	panel.started.connect(fight)
	_menu.changed.connect(_apply_choices)
	_menu.replay.connect(_again.bind(false))
	_menu.left.connect(_leave)
	_hud.chosen.connect(func(key: String) -> void:
		if key == "home":
			_leave()
		else:
			_again(key == "again"))
	_apply_choices()
	_name_leaders()
	arena.line_up(team, int(battle.boss.row))
	for form: int in Progress.risen():
		arena.rows[form - 1].risen = 1.0
	create_tween().tween_property(arena, "dark", 0.0, 0.9)
	arena.sound.wake()
	arena.sound.layer("deep", 0.6)
	if straight_in:
		straight_in = false
		fight()
	else:
		_choose_team()


func _apply_choices() -> void:
	arena.sound.muted = not _menu.sound
	arena.motion = _menu.motion
	panel.big_text = _menu.big_text
	_hud.big_text = _menu.big_text


func _name_leaders() -> void:
	var risen := Progress.risen()
	var pool: Array = DataFiles.read("names").wave.filter(func(one: String) -> bool: return not one in risen.values())
	if names.is_empty():
		pool.shuffle()
		names.assign(pool.slice(0, 3))
	for form: int in risen:
		names[form - 1] = risen[form]


func _full_name(row: int) -> String:
	return names[row] + (" " + Words.of("battle", "honor") if arena.rows[row].risen > 0.0 else "")


## Hạ được Kẻ Nuốt thì chọn một đầu đàn còn sống, chưa hóa hình, để nhận đèn của nó.
func _reward() -> String:
	var open: Array[int] = []
	for i in arena.rows.size():
		var flock := arena.rows[i]
		if flock.risen == 0.0 and not flock.cells.is_empty() and flock.cells[0].crown > 0.5:
			open.append(i)
	if open.is_empty():
		return ""
	arena.offered = open
	_hud.tell(Words.of("battle", "rise"), Words.of("battle", "rise_do"))
	ready_for_input.emit()
	var row: int = await _picked
	_hud.quiet()
	await arena.rise(row)
	Progress.rise(row + 1, names[row])
	_hud.say(_full_name(row), 2.6)
	await get_tree().create_timer(2.8, false).timeout
	arena.look_back()
	return Words.of("battle", "risen").replace("{name}", _full_name(row)).replace("{n}", str(row + 1))


## Chọn đầu đàn để hóa hình.
func choose(row: int) -> void:
	if row in arena.offered:
		_picked.emit(row)


## Bước xếp đội: bấm một hàng thì hàng đó đổi phái.
func _choose_team() -> void:
	panel.show_orders([], {}, true)
	_hud.objective = Words.of("battle", "line_up_goal")
	_tell_team()
	_busy = false
	ready_for_input.emit()


func _tell_team() -> void:
	var slow := not battle.fast_enough(battle.line_up(team, 0), 0)
	_hud.tell(Words.of("battle", "line_up_slow" if slow else "line_up"), Words.of("battle", "line_up_do"))


func swap(row: int) -> void:
	if _busy or state != null:
		return
	team[row] = "lance_fin" if team[row] == "bone_root" else "bone_root"
	arena.set_kin(row, team[row])
	arena.sound.play("hover", 0.8)
	_tell_team()


func fight() -> void:
	if state != null:
		return
	state = battle.line_up(team, seed_ if seed_ >= 0 else randi())
	arena.picked = -1
	panel.fighting = true
	arena.sound.play("giant", 0.9)
	_hud.objective = Words.of("battle", "goal")
	_next()


## Nó vào dáng, rồi đợi lệnh.
func _next() -> void:
	_busy = true
	_show_numbers()
	_show_orders(false)
	_advise(false)
	await arena.warn(state.move, battle.threatened(state), state.water)
	_busy = false
	_show_orders(true)
	ready_for_input.emit()


func _advise(asked: bool) -> void:
	var words := coach.before(battle, state, asked)
	_hud.tell(words[0], words[1])
	panel.wanted = words[2]


func ask_tip() -> void:
	if _busy or state == null or state.over:
		return
	arena.sound.play("page", 0.7)
	_advise(true)


func give(order: String) -> void:
	if _busy or state == null or not order in battle.orders(state):
		return
	_busy = true
	panel.wanted = ""
	_show_orders(false)
	if order == Battle.RETREAT:
		battle.play(state, order)
		_finish()
		return
	var report := battle.play(state, order)
	arena.landed.connect(func() -> void:
		_show_numbers()
		_hud.tell(coach.after(battle, state, report), ""), CONNECT_ONE_SHOT)
	await arena.act(order, report)
	arena.match_counts(_counts())
	await get_tree().create_timer(1.0, false).timeout
	if state.over:
		_finish()
	else:
		_next()


func _finish() -> void:
	panel.hide_all()
	_hud.quiet()
	var lines: Array[String] = []
	if state.won:
		await arena.die(state.swallowed)
		var told := await _reward()
		var left := mini(state.brought(0), state.alive(0) + state.swallowed)
		lines = [Words.of("battle", "won"), Words.of("battle", "won_line").replace("{beats}", str(state.beat)).replace("{left}", str(left)).replace("{all}", str(state.brought(0)))]
		if state.swallowed > 0:
			lines.append(Words.of("battle", "won_freed").replace("{n}", str(state.swallowed)))
		lines.append(told if told != "" else Words.of("battle", "won_next"))
	else:
		await arena.flee()
		var title := "lost_retreat" if state.retreated else ("lost" if state.morale[0] <= 0.0 or state.alive(0) == 0 else "lost_time")
		var foe: BattleState.Row = state.sides[1][0]
		lines = [Words.of("battle", title), Words.of("battle", "lost_line").replace("{beats}", str(state.beat)).replace("{health}", str(ceili(100.0 * foe.pool / foe.full())))]
		if state.beat > 0:
			lines.append(coach.why(battle, state))
	create_tween().tween_property(arena, "dark", 0.62, 1.0)
	_hud.title(lines, {"again": Words.of("battle", "again"), "change": Words.of("battle", "change"), "home": Words.of("screen", "home")})
	ready_for_input.emit()


func _again(same_team: bool) -> void:
	straight_in = same_team
	get_tree().reload_current_scene()


func _leave() -> void:
	get_tree().change_scene_to_file("res://main.tscn")


func _counts() -> Array[int]:
	var found: Array[int] = []
	for row: BattleState.Row in state.sides[0]:
		found.append(row.alive())
	return found


func _show_numbers() -> void:
	var foe: BattleState.Row = state.sides[1][0]
	panel.morale = state.morale[0] / 100.0
	panel.health = foe.pool / foe.full()
	panel.beat = Words.of("battle", "beat") % [mini(state.beat + 1, battle.last_beat()), battle.last_beat()]
	panel.flow = Words.of("battle", Battle.WATERS[state.water])


func _show_orders(on: bool) -> void:
	var notes := {}
	if not battle.can_flank(state, 0):
		notes[Battle.FLANK] = "flank_rest" if battle.fast_enough(state, 0) else "flank_slow"
	if state.skill_used:
		notes[Battle.LEADER_SKILL] = "leader_skill_used"
	panel.show_orders(battle.orders(state), notes, on)


func _process(_delta: float) -> void:
	panel.names.clear()
	for i in arena.rows.size():
		var many := arena.rows[i].cells.size()
		# Trận xong thì chỉ còn tên những đầu đàn đang chờ được chọn
		if many > 0 and (state == null or not state.over or i in arena.offered):
			panel.names.append({"lines": [Words.of("battle", BattlePanel.PLACES[i]), _full_name(i) if i in arena.offered else "%s, %s" % [_kins[team[i]].name, Words.of("run", "size") % many]],
				"at": arena.label_at(i), "hot": i in arena.threatened})


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var row := arena.row_at((event as InputEventMouseButton).position)
		if row >= 0:
			choose(row)
			swap(row)
	elif event is InputEventMouseMotion and (state == null or not arena.offered.is_empty()):
		arena.picked = arena.row_at((event as InputEventMouseMotion).position)
	elif event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if event.keycode == KEY_H:
			ask_tip()
		elif event.keycode in [KEY_SPACE, KEY_ENTER] and state == null and not _busy:
			fight()
		elif index >= 0 and not arena.offered.is_empty():
			choose(index)
		elif index >= 0 and index < BattlePanel.ORDERS.size():
			give(BattlePanel.ORDERS[index])
