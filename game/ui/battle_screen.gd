class_name BattleScreen
extends Node2D
## Trận với Kẻ Nuốt: chọn đội hình, rồi thấy dấu hiệu thì ra lệnh.
##
## Trận thật nó không đợi ai. Buổi tập (drill) thì đội là đội mượn, nó đứng chờ, có người chỉ, và không để lại gì.
## Buổi tập ngắn (Journey.lesson) thì đội là những nhóm đã nuôi, ra đúng đòn của nhóm vừa về tổ, xong thì về bảng đội.
## Luật nằm ở systems/boss_battle.gd, cách diễn ở arena_view.gd, lời dẫn ở battle_coach.gd.

signal ready_for_input
signal _picked(row: int)
signal _read_on

## Đội mượn của buổi tập, mỗi thân một phái.
const SAMPLE := {"dome": "stone_shell", "glider": "lance_fin", "crawler": "bone_root"}
## Buổi tập thì đứng sẵn đúng chỗ: Trườn ở mũi, Vòm ở giữa, Lướt ở đuôi.
const PLACES: Array[String] = ["crawler", "dome", "glider"]

## Buổi tập: đội mượn, trùm đứng chờ, không để lại gì.
static var drill: bool = false
## Đội hình chọn lần trước, để lần sau khỏi chọn lại. Rỗng là chưa chọn lần nào, thì chọn sẵn cái hợp nhất.
static var shape: String = ""

var battle := BossBattle.new()
var state: BattleState
var arena := ArenaView.new()
var coach := BattleCoach.new()
var panel := BattlePanel.new()
var sheet := LineUpSheet.new()
var _sheet_layer := CanvasLayer.new()
## Máy tự chơi thì đặt sẵn, để lần nào quay phim cũng ra cùng một trận.
var seed_: int = -1
## Thế đang xếp: ba hàng, kho quân và chỗ đang chọn.
var up: LineUp
## Ba nhóm theo chỗ đứng: {body, name, kin, size, home}. Chỗ của nhóm chưa nuôi thì kin rỗng.
var crew: Array[Dictionary]:
	get: return up.crew
	set(value): up.crew = value

var _hud := Hud.new()
var _menu := PauseMenu.new()
## Buổi tập ngắn đang dạy đòn của thân nào, rỗng là không phải.
var lesson: String = ""
var _busy: bool = true
var _reading: bool = false
var _by_touch: bool = false
## Nhóm dẫn đầu lúc qua cửa: con vừa hóa hình, không có thì nhóm đứng đầu.
var _hero: int = 0
## Lệnh đã ra trong trận này. Lưu hạt giống và các lệnh là đủ để dựng lại đúng trận.
var _orders: Array[String] = []
var _rewarded: bool = false
## Còn bao nhiêu giây để đáp đòn, và lúc đầu có bao nhiêu. 0 là không đếm.
var _left: float = 0.0
var _whole: float = 0.0
## Buổi tập: mỗi đòn đã đáp đúng mấy lần.
var _learned: Dictionary[String, int] = {}
var _told_fire: bool = false
var _kins: Dictionary = DataFiles.read("kins")
var _trips := Trips.new()
## Trận đầu thì có lời gợi ý xếp quân. Nó không khóa cú bấm nào (D-091).
var _learning: bool = false
var _taught: bool = false
var _raged: bool = false


func _ready() -> void:
	var lens := Lens.new()
	arena.grade = lens.grade
	lens.hold(arena)
	lens.cover(arena.glare)
	add_child(lens)
	add_child(_hud)
	add_child(panel)
	add_child(_menu)
	_hud.make_room_below(112.0, 1190.0)
	panel.ordered.connect(give)
	panel.asked.connect(ask_tip)
	panel.shaped.connect(reshape)
	panel.started.connect(fight)
	panel.helped.connect(help)
	_menu.changed.connect(_apply_choices)
	_menu.replay.connect(_leave)
	_menu.left.connect(_leave)
	_hud.chosen.connect(_on_chosen)
	_apply_choices()
	var saved := SaveGame.take()
	if saved.has("roster"):
		drill = false
		Journey.roster = Roster.unpack(saved.roster)
		Journey.lesson = saved.body if saved.stage == SaveGame.LESSON else ""
		shape = saved.get("shape", shape)
	if Journey.roster == null:
		drill = true
	if drill:
		Journey.lesson = ""
	lesson = Journey.lesson
	battle.practice = drill or lesson != ""
	panel.can_ask = drill
	panel.lesson = lesson != ""
	if shape == "" or battle.practice or saved.get("orders", []).is_empty() and not Journey.roster.drilled:
		shape = Formations.DEFAULT
	_gather(saved.get("places", []))
	_name_callers()
	arena.shape = shape
	panel.shape = shape
	arena.line_up(_bodies(), _lineages(), _sizes())
	sheet.kins = _kins
	sheet.visible = false
	add_child(_sheet_layer)
	_sheet_layer.layer = 61
	_sheet_layer.add_child(sheet)
	create_tween().tween_property(arena, "dark", 0.0, 0.9)
	arena.sound.wake()
	arena.sound.layer("deep", 0.6)
	if lesson != "":
		SaveGame.write({"stage": SaveGame.LESSON, "roster": Journey.roster.pack(), "body": lesson})
		await _wait(0.9)
		_busy = false
		fight()
	elif saved.get("orders", []).is_empty() and not saved.get("rewarded", false):
		_choose_shape()
	else:
		_resume(saved)


func _on_chosen(key: String) -> void:
	match key:
		"onward":
			_through_door()
		"back":
			_to_board()
		"lesson", "again":
			Passage.again(get_tree())
		"real", "drill":
			drill = key == "drill"
			Passage.again(get_tree())
		_:
			_leave()


func _to_board() -> void:
	Journey.lesson = ""
	TripScreen.level = ""
	Passage.go(get_tree(), "res://trip.tscn")


func _apply_choices() -> void:
	arena.sound.set_levels(_menu.music, _menu.sound)
	arena.motion = _menu.motion
	panel.big_text = _menu.big_text
	_hud.big_text = _menu.big_text


## Ai ra trận, theo chỗ đứng. Trận thật chọn trong mọi nhóm ở tổ, buổi tập ngắn là những nhóm đã nuôi, buổi tập là đội mượn.
## places là ba dạng theo chỗ đứng của trận đang dở.
func _gather(places: Array) -> void:
	up = LineUp.new(_trips, null if battle.practice else Journey.roster)
	if drill:
		for body in PLACES:
			crew.append({"body": body, "name": _kins.bodies[body].name, "kin": SAMPLE[body], "size": int(battle.boss.row), "home": 0})
	elif lesson != "":
		crew = _trips.class_of(Journey.roster)
		crew.sort_custom(func(one: Dictionary, two: Dictionary) -> bool: return PLACES.find(one.body) < PLACES.find(two.body))
	elif not places.is_empty() or not Journey.roster.picked.is_empty():
		crew = _trips.crew(Journey.roster, places if not places.is_empty() else Journey.roster.picked)
	else:
		crew = battle.cover.best_places(shape, _trips.crew(Journey.roster))


## Mỗi lệnh gọi nhóm nào, ghi thẳng lên nút. Thân nào không có mặt thì lệnh của nó không có nút.
func _name_callers() -> void:
	panel.callers.clear()
	for order: String in battle.boss.orders:
		var at := battle.place_of(state, order) if state != null else -1
		if at < 0:
			at = crew.find_custom(func(one: Dictionary) -> bool: return one.kin != "" and one.body == battle.boss.orders[order])
		if at >= 0 and crew[at].kin != "":
			panel.callers[order] = crew[at].name
	coach.names = panel.callers


func _lineages() -> Array[String]:
	var found: Array[String] = []
	found.assign(crew.map(func(one: Dictionary) -> String: return one.kin))
	return found


func _bodies() -> Array[String]:
	var found: Array[String] = []
	found.assign(crew.map(func(one: Dictionary) -> String: return one.body))
	return found


func _sizes() -> Array[int]:
	var found: Array[int] = []
	found.assign(crew.map(func(one: Dictionary) -> int: return one.size))
	return found


# --- Chọn đội hình -------------------------------------------------------------

func _choose_shape() -> void:
	panel.show_orders([], {}, true)
	arena.step_back(true)
	sheet.visible = true
	if not drill and not Journey.roster.drilled:
		_learn()
	_tell_shape()
	_busy = false
	ready_for_input.emit()


## Vẽ lại thế đang xếp: hàng nào đang chọn, bước kế là gì, và lời gợi ý của bài học. short là dạng vừa bấm mà chưa đủ con.
func _tell_shape(short: String = "") -> void:
	sheet.shape = shape
	sheet.up = up
	arena.picked = up.row
	arena.offered.assign(range(crew.size()) if up.row >= 0 or up.kin != "" else [])
	_hud.objective = Words.of("line_up", "about_" + shape)
	sheet.step = _next_step(short)
	if _learning:
		_advise_line_up(short)


## Một dòng luôn nói bấm tiếp vào đâu.
func _next_step(short: String) -> String:
	if short != "":
		var many := int(up.stock.filter(func(one: Dictionary) -> bool: return one.kin == short)[0].size)
		return Words.fill(Words.of("line_up", "step_short" if many > 0 else "step_none"), {"kin": _kins[short].name, "n": many, "need": Trips.need(_trips.body_of(short))})
	if up.row >= 0:
		return Words.fill(Words.by_hand("line_up", "step_row_drill" if drill else "step_row", _by_touch), {"place": sheet.short_of(up.row)})
	if up.kin != "":
		return Words.fill(Words.by_hand("line_up", "step_kin", _by_touch), {"kin": _kins[up.kin].name})
	return Words.by_hand("line_up", "step_drill" if drill else "step", _by_touch)


## Trận đầu: ba nhóm đứng theo thứ tự nuôi, rồi mỗi lần nhắc một đòn chưa ai chặn. Muốn xếp khác hay vào trận luôn cũng được.
func _learn() -> void:
	crew = _trips.crew(Journey.roster)
	for body in PLACES:
		if not crew.any(func(one: Dictionary) -> bool: return one.body == body):
			# Đủ ba nhóm mà thiếu hẳn một thân thì bài học không có gì để chỉ
			crew = battle.cover.best_places(shape, crew)
			_restand()
			return
	_restand()
	_learning = true


func _advise_line_up(short: String) -> void:
	var todo := up.hint(shape)
	if todo.is_empty() and (_taught or not battle.cover.moves().all(func(move: String) -> bool: return battle.cover.of(shape, move, crew).part > 0.95)):
		# Làm theo xong rồi mà còn bấm tiếp, hay đã chọn hình khác: thôi nhắc, trả chỗ cho bảng chỉ số
		_stop_learning()
		_hud.quiet()
		_hud.objective = Words.of("line_up", "about_" + shape)
		return
	_taught = todo.is_empty()
	sheet.stats = false
	sheet.only = todo.get("move", "")
	sheet.wanted = ""
	_hud.objective = Words.of("line_up", "learn_goal")
	if _taught:
		_hud.tell(Words.of("line_up", "learn_done"), Words.by_hand("line_up", "learn_done_do", _by_touch))
		return
	var key := "learn_do"
	if up.row == todo.row:
		key = "learn_kin"
		sheet.wanted = todo.kin
	elif up.kin == todo.kin:
		key = "learn_row"
		arena.offered.assign([todo.row])
	elif up.row < 0 and up.kin == "" and short == "":
		arena.offered.assign([todo.row])
	else:
		key = ""
	var words := {"place": sheet.short_of(todo.row), "kin": _kins[todo.kin].name}
	_hud.tell(Words.of("line_up", "learn_" + todo.move), Words.fill(Words.by_hand("line_up", key, _by_touch), words) if key != "" else sheet.step)


func _stop_learning() -> void:
	_learning = false
	sheet.stats = true
	sheet.only = ""
	sheet.wanted = ""


## Đội vừa đổi người thì ba nhóm trên sân dựng lại theo đội mới.
func _restand() -> void:
	arena.line_up(_bodies(), _lineages(), _sizes())
	arena.step_back(true)
	_name_callers()


func reshape(to: String) -> void:
	if _busy or state != null:
		return
	shape = to
	panel.shape = to
	arena.reshape(to)
	_tell_shape()


## Bấm một hàng: con vật trên sân, khung quanh nó, hay cột chỉ số của nó đều được.
func press_row(row: int) -> void:
	if not _busy and state == null:
		arena.sound.music.call_kin(crew[row].kin, 0.5)
		_show_change(up.press_row(row))


## Bấm một dạng ở kho đội hình.
func press_kin(kin: String) -> void:
	if not _busy and state == null:
		_show_change(up.press_kin(kin), kin)


func _show_change(what: String, kin: String = "") -> void:
	arena.sound.play("refuse" if what == LineUp.SHORT else "hover", 0.6 if what == LineUp.SHORT else 0.8)
	if what == LineUp.TRADED:
		arena.trade(up.moved[0], up.moved[1])
		_name_callers()
	elif what == LineUp.ENTERED:
		_restand()
	_tell_shape(kin if what == LineUp.SHORT else "")


## Xếp giúp tôi: cách chặn được nhiều nhất trong hình đang chọn.
func help() -> void:
	if _busy or state != null:
		return
	up.help(shape)
	arena.sound.play("move", 0.8)
	_restand()
	_tell_shape()


func fight() -> void:
	if state != null or _busy:
		return
	_stop_learning()
	arena.offered.clear()
	if seed_ < 0:
		seed_ = randi()
	state = battle.line_up(_lineages(), seed_, _sizes(), shape, lesson)
	sheet.visible = false
	if not battle.practice:
		Journey.roster.drilled = true
		Journey.roster.picked = _lineages()
		_save()
	arena.picked = -1
	panel.fighting = true
	arena.step_back(false)
	arena.sound.play("giant", 0.9)
	_set_goal()
	if not battle.practice:
		_busy = true
		_hud.tell(Words.of("battle", "no_waiting"), "")
		panel.show_orders([], {}, false)
		_show_numbers()
		await _wait(2.6)
	_next()


# --- Từng nhịp -----------------------------------------------------------------

func _set_goal() -> void:
	if lesson != "":
		_hud.objective = Words.fill(Words.of("battle", "lesson_goal"), {"blow": Words.of("blow", Trips.blow(lesson)), "n": state.step, "all": battle.boss.lessons[lesson].size()})
		return
	if not drill:
		_hud.objective = Words.of("battle", "goal")
		return
	var parts: Array[String] = []
	for move: String in battle.boss.moves:
		parts.append(Words.of("battle", move + "_lesson") % [mini(_learned.get(move, 0), _lessons()), _lessons()])
	_hud.objective = Words.of("battle", "drill_goal") % ", ".join(parts)


func _lessons() -> int:
	return int(battle.boss.clock.lessons)


## Đánh lại các lệnh cũ, không diễn, để về đúng nhịp đang dở.
func _resume(saved: Dictionary) -> void:
	seed_ = saved.seed
	_rewarded = saved.get("rewarded", false)
	_hero = saved.get("hero", 0)
	state = battle.line_up(_lineages(), seed_, _sizes(), shape)
	sheet.visible = false
	if _rewarded and saved.orders.is_empty():
		# Trận thắng từ bản cũ: luật đã đổi nên không đánh lại, chỉ giữ là đã thắng
		state.over = true
		state.won = true
		state.sides[1][0].pool = 0.0
	for order: String in saved.orders:
		if state.over:
			break
		_orders.append(order)
		var report := battle.redo(state, order)
		if not report.is_empty():
			coach.after(battle, state, report)
	panel.fighting = true
	_set_goal()
	arena.match_counts(_counts())
	if state.over:
		_finish()
	else:
		_next()
		# Vừa mở lại máy mà bị đánh ngay thì oan, nên đợi người chơi bấm mới chạy tiếp
		_menu.hold.call_deferred()


## Buổi tập thì không lưu gì hết.
func _save() -> void:
	if not battle.practice:
		SaveGame.write({"stage": SaveGame.BATTLE, "roster": Journey.roster.pack(), "places": _lineages(),
			"shape": shape, "seed": seed_, "orders": _orders, "rewarded": _rewarded, "hero": _hero})


## Nó vào dáng. Trận thật thì đồng hồ chạy ngay từ lúc thấy dáng.
func _next() -> void:
	_busy = true
	_name_callers()
	_show_numbers()
	_show_orders(false)
	if not battle.practice and not _raged and battle.raging(state):
		_raged = true
		arena.sound.play("giant", 0.8, 0.8)
		_hud.tell(Words.fill(Words.of("battle", "rage"), battle.foe_of(state)), "")
		await _wait(2.2)
	if battle.practice:
		_advise(false)
	else:
		_hud.tell(coach.sign_of(battle, state), "")
	await arena.warn(state.move, battle.threatened(state), state.water)
	_busy = false
	_show_orders(true)
	if not drill and not battle.waits(state):
		_whole = battle.seconds_to_answer(state, _menu.calm)
		_left = _whole
	ready_for_input.emit()


func _advise(asked: bool) -> void:
	var words := coach.before(battle, state, asked)
	_hud.tell(words[0], words[1])
	panel.wanted = words[2]


func ask_tip() -> void:
	if not drill or _busy or state == null or state.over:
		return
	arena.sound.play("page", 0.7)
	_advise(true)


## Bấm được cả lúc nó đang lấy lại thế: đòn đáp đúng kế tiếp sẽ mạnh gấp rưỡi.
func fire_up() -> void:
	if state == null or not battle.fire_up(state):
		return
	_orders.append(BossBattle.FIRE)
	arena.sound.play("reborn", 0.9, 1.3)
	for flock in arena.rows:
		flock.answer()
	_show_orders(not _busy)


func give(order: String) -> void:
	if order == Battle.LEADER_SKILL:
		fire_up()
		return
	if _busy or state == null or (order != Battle.NONE and not order in battle.orders(state)):
		return
	_busy = true
	_left = 0.0
	panel.left = -1.0
	panel.wanted = ""
	_show_orders(false)
	if order == Battle.RETREAT:
		if lesson != "":
			_end_lesson(false)
			return
		if drill:
			_leave()
			return
		battle.play(state, order)
		_finish()
		return
	var caller := battle.place_of(state, order)
	var report := battle.play(state, order)
	_orders.append(order)
	_save()
	arena.landed.connect(func() -> void:
		_show_numbers()
		_show_orders(false)
		_hud.tell(coach.after(battle, state, report), ""), CONNECT_ONE_SHOT)
	await arena.act(order, report, caller)
	arena.match_counts(_counts())
	if lesson != "":
		_set_goal()
		if battle.lesson_done(state):
			await _wait(1.2)
			_end_lesson(true)
			return
	if drill and report.countered:
		_learned[report.move] = _learned.get(report.move, 0) + 1
		_set_goal()
		if battle.boss.moves.keys().all(func(move: String) -> bool: return _learned.get(move, 0) >= _lessons()):
			await _wait(1.2)
			_end_drill()
			return
		if not _told_fire and battle.can_fire_up(state):
			_told_fire = true
			_hud.tell(Words.of("battle", "fire_lesson"), "")
			await _wait(2.4)
	await _wait(float(battle.boss.clock.rest))
	if state.over:
		_finish()
	else:
		_next()


## Trước trận thì ba nhạc cụ luân phiên. Vào trận thì nhường chỗ cho trống, nó yếu đi thì cả đàn dâng lên.
func _set_music() -> void:
	var war: Dictionary = arena.sound.music.rules.war
	var fighting := state != null and not state.over
	arena.sound.music.voices.clear()
	if state == null:
		for one in crew:
			arena.sound.music.voices.append(one.kin)
	var strength := float(war.drill) if battle.practice else 1.0
	arena.sound.layer("music/war_low", float(war.low) * strength if fighting else 0.0)
	var weak := fighting and panel.health < float(war.high_below)
	arena.sound.layer("music/war_high", float(war.high) * strength if weak or (fighting and state.fired_up) else 0.0)


func _process(delta: float) -> void:
	_set_music()
	if _left > 0.0:
		_left -= delta
		panel.left = maxf(0.0, _left / _whole)
		if _left <= 0.0:
			arena.sound.play("refuse")
			give(Battle.NONE)
	panel.names.clear()
	for i in arena.rows.size():
		var many := arena.rows[i].cells.size()
		# Trận xong thì chỉ còn tên những đầu đàn đang chờ được chọn
		if many > 0 and crew[i].kin != "" and arena.dark < 0.4 and arena.in_place(i) and (state == null or not state.over or i in arena.offered):
			var lines := [crew[i].name, "%s, %s" % [_kins[crew[i].kin].name, Words.fill(Words.of("trip", "size"), {"n": many})]]
			if state == null:
				# Đang xếp đội thì nói hàng nào, hứng đòn gì, ai đang đứng
				var place := sheet.place_of(shape, i)
				lines = [place.get_slice(", ", 0), place.get_slice(", ", 1), _kins[crew[i].kin].name]
			panel.names.append({"lines": lines, "at": arena.label_at(i), "hot": i in arena.threatened})


## Rời cửa sổ giữa trận thật thì dừng lại, khỏi bị đánh lúc không nhìn.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and (not battle.practice or _left > 0.0) and state != null and not state.over and is_inside_tree():
		_menu.hold()


# --- Hết trận ------------------------------------------------------------------

## Buổi tập ngắn xong, hoặc bấm Bỏ qua. Không cho gì, không lấy gì, chỉ nhớ là đã học đòn này.
func _end_lesson(learnt: bool) -> void:
	var roster := Journey.roster
	if learnt and not lesson in roster.learnt:
		roster.learnt.append(lesson)
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	if not learnt:
		_to_board()
		return
	panel.hide_all()
	_hud.quiet()
	create_tween().tween_property(arena, "dark", 0.62, 1.0)
	_hud.title([Words.fill(Words.of("battle", "lesson_done"), {"body": _kins.bodies[lesson].name, "blow": Words.of("blow", Trips.blow(lesson))}),
		Words.of("battle", "lesson_line")] as Array[String], {"back": Words.of("battle", "to_board"), "lesson": Words.of("battle", "drill_again")})
	ready_for_input.emit()


func _end_drill() -> void:
	panel.hide_all()
	_hud.quiet()
	create_tween().tween_property(arena, "dark", 0.62, 1.0)
	var ready_ := Journey.roster != null and Trips.new().next(Journey.roster) == ""
	var lines: Array[String] = [Words.of("battle", "drill_done"), Words.of("battle", "drill_line_real" if ready_ else "drill_line")]
	if ready_:
		lines.append(Words.of("battle", "drill_real"))
	var choices := {"real": Words.of("battle", "real")} if ready_ else {}
	choices.merge({"drill": Words.of("battle", "drill_again"), "home": Words.of("screen", "home")})
	_hud.title(lines, choices)
	ready_for_input.emit()


func _finish() -> void:
	panel.hide_all()
	_hud.quiet()
	var lines: Array[String] = []
	var choices := {}
	if state.won:
		await arena.die(state.swallowed if not _rewarded else 0)
		var told := await _reward() if not _rewarded else ""
		_rewarded = true
		_save()
		var left := mini(state.brought(0), state.alive(0) + state.swallowed)
		lines = [Words.of("battle", "won"), Words.fill(Words.of("battle", "won_line"), {"beats": state.beat, "left": left, "all": state.brought(0)})]
		if state.swallowed > 0:
			lines.append(Words.fill(Words.of("battle", "won_freed"), {"n": state.swallowed}))
		lines.append(told if told != "" else Words.of("battle", "won_next"))
		choices = {"onward": Words.of("battle", "through")}
	else:
		var left := _go_home()
		await arena.flee()
		var title := "lost_retreat" if state.retreated else ("lost" if state.morale[0] <= 0.0 or state.alive(0) == 0 else "lost_time")
		var foe: BattleState.Row = state.sides[1][0]
		lines = [Words.of("battle", title), Words.fill(Words.of("battle", "lost_line"), {"beats": state.beat, "health": ceili(100.0 * foe.pool / foe.full())})]
		if state.beat > 0:
			lines.append(coach.why(battle, state))
		var able := _trips.next(Journey.roster) == ""
		lines.append(Words.fill(Words.of("battle", "lost_again" if able else "lost_home"), {"left": left}))
		choices = {"again": Words.of("battle", "again")} if able else {}
		choices.merge({"back": Words.of("battle", "back"), "home": Words.of("screen", "home")})
	create_tween().tween_property(arena, "dark", 0.62, 1.0)
	_hud.title(lines, choices)
	ready_for_input.emit()


## Thua thì những con chạy thoát dạt về nhà, nuôi tiếp từ đó. Trả về số con còn lại.
func _go_home() -> int:
	var alive := battle.survivors(state)
	var left := {}
	for i in crew.size():
		left[crew[i].kin] = alive[i]
	_trips.after_battle(Journey.roster, left)
	SaveGame.write({"stage": SaveGame.HOME, "roster": Journey.roster.pack()})
	return alive.reduce(func(sum: int, one: int) -> int: return sum + one, 0)


## Hạ được Kẻ Nuốt thì chọn một đầu đàn còn sống để nhận đèn của nó.
func _reward() -> String:
	var open: Array[int] = []
	for i in arena.rows.size():
		if not arena.rows[i].cells.is_empty() and arena.rows[i].cells[0].crown > 0.5:
			open.append(i)
	if open.is_empty():
		return ""
	arena.offered = open
	_hud.tell(Words.of("battle", "rise"), Words.of("battle", "rise_do"))
	ready_for_input.emit()
	var row: int = await _picked
	_hud.quiet()
	await arena.rise(row)
	crew[row].name += " " + Words.of("battle", "honor")
	_hero = row
	_hud.say(crew[row].name, 2.6)
	await _wait(2.8)
	arena.look_back()
	return Words.fill(Words.of("battle", "risen"), {"name": crew[row].name})


## Chọn đầu đàn để hóa hình.
func choose(row: int) -> void:
	if row in arena.offered:
		_picked.emit(row)


## Đoạn kết: qua cửa, thấy hàng vỏ trống, rồi để lại một câu hỏi.
func _through_door() -> void:
	_hud.clear_title()
	_hud.objective = ""
	await arena.enter_door(_hero)
	_read("door_1")
	await arena.swim_to_husk(0, _hero, 3.0)
	await _turn_page("door_1")
	_read("door_2")
	await arena.swim_to_husk(DoorView.COUNT - 2, _hero, 6.5)
	await _turn_page("door_2")
	arena.sound.play("scent", 0.8, 0.6)
	_read("door_3")
	await arena.swim_to_husk(DoorView.COUNT - 1, _hero, 2.4)
	await _turn_page("door_3")
	_hud.quiet()
	arena.leave_room(_hero)
	create_tween().tween_property(arena, "dark", 0.35, 1.6)
	arena.sound.play("giant", 0.5, 0.45)
	var lines: Array[String] = [Words.of("battle", "question"), Words.of("battle", "to_come")]
	if Journey.minutes() > 0:
		lines.append(Words.of("battle", "took") % Journey.minutes())
	SaveGame.clear()
	_hud.title(lines, {"home": Words.of("screen", "home")})
	ready_for_input.emit()


func _read(card: String) -> void:
	_hud.tell(Words.of("battle", card), "")


## Đàn bơi tới nơi rồi mới mời lật trang, để không ai lỡ hình.
func _turn_page(card: String) -> void:
	_hud.tell(Words.of("battle", card), Words.by_hand("guide", "next", _by_touch))
	_reading = true
	ready_for_input.emit()
	await _read_on
	_reading = false
	arena.sound.play("page", 0.6)


func _leave() -> void:
	Journey.stop()
	Passage.go(get_tree(), "res://main.tscn")


func _counts() -> Array[int]:
	var found: Array[int] = []
	for row: BattleState.Row in state.sides[0]:
		found.append(row.alive())
	return found


func _show_numbers() -> void:
	var foe: BattleState.Row = state.sides[1][0]
	panel.morale = state.morale[0] / 100.0
	panel.health = foe.pool / foe.full()
	panel.raging = battle.raging(state)
	panel.beat = "" if battle.practice else Words.of("battle", "beat") % [mini(state.beat + 1, battle.last_beat()), battle.last_beat()]
	# Buổi tập ngắn chỉ dạy một điều, dòng nước để dành cho trận thật
	panel.flow = Words.of("battle", Battle.WATERS[state.water]) if lesson == "" else ""


## Dốc sức sáng lên ngay khi vừa đáp đúng, kể cả lúc các lệnh khác còn khóa.
func _show_orders(on: bool) -> void:
	var notes := {}
	for order in panel.callers:
		if not battle.can_call(state, order):
			notes[order] = Words.fill(Words.of("battle", "caller_gone"), {"name": panel.callers[order]})
		elif battle.guessed(state, battle.boss.orders[order]):
			notes[order] = Words.of("battle", "caller_guessed")
	if state.fired_up:
		notes[Battle.LEADER_SKILL] = Words.of("battle", "leader_skill_on")
	elif state.skill_used:
		notes[Battle.LEADER_SKILL] = Words.of("battle", "leader_skill_used")
	elif not battle.can_fire_up(state):
		notes[Battle.LEADER_SKILL] = Words.of("battle", "leader_skill_wait")
	var open: Array[String] = []
	if on:
		open = battle.orders(state)
	if battle.can_fire_up(state):
		open.append(Battle.LEADER_SKILL)
	panel.show_orders(open, notes, true)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_by_touch = event.device == InputEvent.DEVICE_ID_EMULATION
	if _reading:
		if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
			_read_on.emit()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_click((event as InputEventMouseButton).position)
	elif event is InputEventMouseMotion and up.row < 0 and (state == null or not arena.offered.is_empty()):
		arena.picked = _row_at((event as InputEventMouseMotion).position)
	elif event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if event.keycode == KEY_H:
			ask_tip()
		elif event.keycode in [KEY_SPACE, KEY_ENTER] and state == null and not _busy:
			fight()
		elif state == null:
			if index >= 0 and index < panel.shape_names().size():
				reshape(panel.shape_names()[index])
		elif index >= 0 and not arena.offered.is_empty():
			choose(index)
		elif index >= 0 and index < BattlePanel.ORDERS.size():
			give(BattlePanel.ORDERS[index])


func _click(at: Vector2) -> void:
	var kin := sheet.kin_at(at) if state == null else ""
	var row := _row_at(at)
	if kin != "":
		press_kin(kin)
	elif row >= 0 and state == null:
		press_row(row)
	elif row >= 0:
		choose(row)


func _row_at(at: Vector2) -> int:
	var row := sheet.row_at(at) if state == null else -1
	return row if row >= 0 else arena.row_at(at)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout


func _exit_tree() -> void:
	Tidy.sweep(self)
