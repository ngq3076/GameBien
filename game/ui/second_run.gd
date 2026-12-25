class_name SecondRun
extends Node2D
## Chặng nuôi đàn: ba nhóm trên một bàn cờ. Nhận lệnh cho từng nhóm, xem trước cả ba, rồi mới qua mùa.
##
## Cũng như Năm phút đầu, file này không quyết định luật. Luật ở game/systems, cách diễn ở stage.gd.

signal ready_for_input
signal read_on

const FAST := 2.6
## Chặng nuôi đàn. Thế cờ thì level là "puzzle_1", "puzzle_2", "puzzle_3".
const HOME := "second_run"
## Lùi lại mấy lần trong một thế cờ thì mới gợi ý.
const HINT_AFTER := 3
## Mở thẳng màn này để thử thì coi như chặng một về được chừng này con.
const LEAST := 3

static var level: String = HOME
static var kin: String = ""

var turn := Turn.new("zone_1", level)
var state: RunState
var stage := Stage.new()
var helm := Helm.new()
var guide := RunGuide.new()
var tip := Tip.new()
var points := PointsScreen.new()
## Lệnh đã đặt: {số thứ tự nhóm: ô}.
var orders: Dictionary = {}
var lead: int = 0
var follow_mouse: bool = true
var scripted: bool = false
## Hết bận thì thôi tua nhanh, dù bận vì chuyện gì.
var busy: bool = true:
	set(value):
		busy = value
		if not value:
			Engine.time_scale = 1.0

var _hud := Hud.new()
var _panel := RunPanel.new()
var _menu := PauseMenu.new()
var _past: Array[RunState] = []
var _hover: String = ""
var _touched: String = ""
var _by_touch: bool = false
var _reading: bool = false
## Lần vẽ bảng gần nhất đang ở Toàn cảnh hay không.
var _was_wide: bool = false
## Đặt lệnh xong thì máy tự lia tới nhóm kế tiếp.
var _chase: bool = false
var _bites: int = 0
var _undone: int = 0
var _bites_before: int = 0
var _crew: Array[Dictionary] = []


func _ready() -> void:
	_hud.chosen.connect(_on_chosen)
	_menu.changed.connect(_apply_choices)
	_menu.replay.connect(_restart)
	helm.clicked.connect(_on_clicked)
	_menu.left.connect(_on_chosen.bind("first"))
	if turn.board.is_puzzle():
		begin.call_deferred({"kin": kin, "recall": 99})
		return
	var saved := SaveGame.take()
	if saved.get("stage", "") == SaveGame.SECOND:
		Journey.flock = saved.flock
		if saved.has("state"):
			begin.call_deferred({}, saved)
			return
	if Journey.flock == 0:
		Journey.flock = LEAST
	add_child(points)
	points.setup(Reward.points(Journey.flock))
	points.done.connect(begin)


func _restart() -> void:
	_remember()
	Passage.again(get_tree())


## Chỉ ghi khi vòng này đã xong hẳn, vì trước đó còn lùi lại được.
func _remember() -> void:
	if state != null and not turn.board.is_puzzle():
		Progress.remember(state.fallen)
		state.fallen.clear()


## Ai nằm lại, ở đâu, mùa nào.
func _graves() -> String:
	if state.fallen.is_empty():
		return Words.of("run", "no_graves")
	return Words.of("run", "graves") % ", ".join(state.fallen.map(func(one: Dictionary) -> String:
		return Words.of("run", "grave") % [one.name, turn.board.areas[one.at].name, one.season]))


## Đã nuôi ra những phái nào qua mọi ván, còn phái nào chưa gặp. Ghi luôn ba phái vừa về tổ.
func _met() -> String:
	Progress.meet(state.groups.map(func(group: Dictionary) -> String: return group.kin))
	var known := Progress.kins_met()
	var all: Array[String] = []
	for body: String in turn.kins.rules.bodies:
		all.append_array(turn.kins.rules.bodies[body].kins)
	var called := func(one: String) -> String: return turn.kins.rules[one].name
	var left := all.filter(func(one: String) -> bool: return not one in known)
	if left.is_empty():
		return Words.of("run", "met_all").replace("{all}", str(all.size()))
	return Words.of("run", "met").replace("{have}", str(all.size() - left.size())).replace("{all}", str(all.size())).replace("{kins}", ", ".join(left.map(called)))


func _on_chosen(key: String) -> void:
	match key:
		"recall":
			_recall()
		"list", "puzzles":
			_remember()
			Passage.go(get_tree(), "res://puzzles.tscn")
		"swallower":
			_to_battle(false)
		"drill":
			_to_battle(true)
		"other":
			kin = _other_kin()
			Passage.again(get_tree())
		"first":
			_remember()
			Passage.go(get_tree(), "res://main.tscn")
		_:
			_restart()


func _to_battle(drill: bool) -> void:
	Journey.crew = _crew
	Journey.base = SaveGame.pack(state)
	BattleScreen.drill = drill
	Passage.go(get_tree(), "res://battle.tscn")


func _other_kin() -> String:
	return Kins.ROOT if kin == Kins.LANCE else Kins.LANCE


func _apply_choices() -> void:
	stage.sound.set_levels(_menu.music, _menu.sound)
	stage.motion = _menu.motion
	helm.push_edges = _menu.edges
	_chase = _menu.chase
	stage.preview.big_text = _menu.big_text
	_hud.big_text = _menu.big_text
	if stage.guided != _menu.guide:
		stage.guided = _menu.guide
		if _reading:
			read_on.emit()
		elif not busy:
			_refresh()


## saved là ván đang dở, rỗng là bắt đầu ván mới.
func begin(gifts: Dictionary, saved: Dictionary = {}) -> void:
	if state != null:
		return
	points.queue_free()
	if saved.is_empty():
		if turn.board.is_growing():
			gifts.flock = Journey.flock
		state = turn.start(gifts, 7 if scripted else randi())
	else:
		state = SaveGame.unpack(saved.state, turn.board)
		_bites = saved.bites
		_past.assign(saved.past.map(func(one: Dictionary) -> RunState: return SaveGame.unpack(one, turn.board)))
	var lens := Lens.new()
	stage.grade = lens.grade
	lens.hold(stage)
	lens.write(stage.preview.captions)
	add_child(lens)
	add_child(_hud)
	stage.eaten = 2
	stage.setup(turn, state, _hud)
	if not saved.is_empty():
		stage.resync(state)
	_hud.make_room_left(70.0)
	add_child(helm)
	helm.setup(stage)
	var small := MiniMap.new()
	small.setup(stage)
	_hud.add_child(small)
	_panel.setup(state.groups.size())
	_hud.crowded.assign([_panel._list, _panel._side, small])
	add_child(_panel)
	add_child(_menu)
	_panel.picked.connect(pick)
	_panel.next.connect(end_season)
	_panel.recalled.connect(_recall)
	_panel.looked_wide.connect(stage.toggle_wide)
	_panel.asked.connect(ask_tip)
	_panel.skilled.connect(func() -> void: press(_skill()))
	stage.warm_up()
	stage.sound.wake()
	stage.sound.play("page")
	stage.sound.layer("deep", 0.55)
	await _wait(0.6)
	create_tween().tween_property(stage, "dark", 0.0, 2.6).set_trans(Tween.TRANS_SINE)
	await _wait(1.6)
	var cards: Array = _cards() if saved.is_empty() else (["back_1", "back_2"] if saved.get("beaten", false) else [])
	_set_goal()
	for card: String in cards:
		if stage.guided:
			await _read(card)
	_panel.visible = true
	_settle()


func _cards() -> Array:
	return [level] if turn.board.is_puzzle() else ["intro_1", "intro_2", "intro_3", "intro_4"]


## Chỉ giữ đủ số mùa còn lùi lại được, nên file lưu luôn nhỏ.
func _save() -> void:
	SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(state), "bites": _bites,
		"past": _past.slice(maxi(0, _past.size() - state.recall)).map(SaveGame.pack)})


## Hai lời mở đầu hiện lúc máy quay còn lùi xa, để thấy ba nhóm nằm ở ba nơi.
func _read(card: String) -> void:
	_hud.tell(Words.by_hand("puzzle" if turn.board.is_puzzle() else "run_guide", card, _by_touch), Words.by_hand("guide", "next", _by_touch))
	_reading = true
	if scripted:
		get_tree().create_timer(2.6, false).timeout.connect(func() -> void: read_on.emit(), CONNECT_ONE_SHOT)
	await read_on
	_reading = false
	stage.sound.play("page", 0.6)
	_hud.tell("", "")


# --- Ra lệnh -------------------------------------------------------------------

func pick(index: int) -> void:
	if busy or not state.active(index):
		return
	var again := index == lead
	lead = index
	stage.lead = index
	stage.sound.play("hover", 0.7)
	stage.sound.music.call_kin(state.groups[index].kin, 0.4)
	stage.flocks[index].answer()
	# Bấm lại đúng nhóm đang chọn là muốn đưa nó vào giữa
	if again or not stage.sees_lead():
		stage.look_home()
	_look_away()
	_refresh()


## Bấm vào một ô kề bên: đặt nước đi cho nhóm đang chọn. Bấm vào nhóm ở xa thì chuyển sang nhóm đó.
func press(area: String) -> void:
	if stage.over:
		return
	if busy:
		Engine.time_scale = FAST
		return
	if area == "":
		return
	if not _in_reach(area):
		if state.group_in(area) >= 0:
			pick(state.group_in(area))
		return
	var why := _refusal(area)
	if why != "":
		stage.sound.play("refuse")
		_hud.say(Words.of("voice", "refused"), 1.0)
		_hud.hint(Words.of("hint", why))
		return
	orders[lead] = area
	stage.sound.play("move", 0.45, 1.25)
	stage.flocks[lead].answer()
	var goal := turn.targets(state, orders)[lead]
	stage.preview.tap(turn.board.position(goal) if goal != state.groups[lead].at else stage.cells.center)
	_make_way(goal)
	lead = _next_to_order()
	stage.lead = lead
	if _chase and not stage.sees_lead():
		stage.look_home()
	_look_away()
	_refresh()


func _in_reach(area: String) -> bool:
	return area == state.groups[lead].at or Turn.SKILLS.has(area) or area in turn.reach(state, lead)


## Chiêu tại chỗ của nhóm đang chọn, rỗng là không có.
func _skill() -> String:
	return Turn.skill_of(state.groups[lead].kin)


## Hai nhóm không cùng tới một ô. Nhóm kia mới chỉ đang đứng ở đó thì được, vì nó còn đi chỗ khác được.
func _refusal(area: String) -> String:
	var why := turn.refusal(state, area, lead)
	if why != "" or Turn.SKILLS.has(area) or area in [turn.board.data.nest, state.groups[lead].at]:
		return why
	for i: int in orders:
		if i != lead and orders[i] == area and state.groups[i].at != area:
			return "crowded"
	return ""


## Nhóm kia đang định ở lại ô này, hay đang định vào chỗ nhóm này ở lại, thì phải đặt lại nước đi.
func _make_way(area: String) -> void:
	var goals := turn.targets(state, orders)
	for i: int in orders.keys():
		if i != lead and goals[i] == area and area != turn.board.data.nest:
			orders.erase(i)


## Nhóm phải nhường chỗ đứng trước, rồi tới nhóm chưa có lệnh, rồi thì giữ nguyên.
func _next_to_order() -> int:
	if _in_the_way(orders) >= 0:
		return _in_the_way(orders)
	for step in range(1, state.groups.size()):
		var next := (lead + step) % state.groups.size()
		if state.active(next) and not orders.has(next):
			return next
	return lead


## Nhóm chưa có lệnh mà đang đứng ở ô một nhóm khác định tới. -1 là không có.
func _in_the_way(tried: Dictionary) -> int:
	var goals := turn.targets(state, tried)
	for i in goals.size():
		if goals[i] != "" and not tried.has(i) and goals.count(goals[i]) > 1:
			return i
	return -1


func end_season() -> void:
	if busy or stage.over:
		return
	if _in_the_way(orders) >= 0:
		stage.sound.play("refuse")
		pick(_in_the_way(orders))
		return
	busy = true
	_past.append(state.copy())
	_look_away()
	stage.open_season()
	stage.preview.routes = []
	_hud.tell("", "")
	_panel.busy(true)
	for i in state.groups.size():
		if state.active(i):
			stage.flocks[i].answer()
	tip.played(orders)
	var before := state.total()
	var report := turn.play_all(state, orders)
	orders = {}
	_bites_before = _bites
	_bites += report.filter(func(one: Dictionary) -> bool: return one.type == "attack" and not one.blocked).size()
	guide.note(turn, state, report)
	await stage.perform(report)
	Engine.time_scale = 1.0
	if turn.board.is_growing() and not state.reached_nest:
		await _omen(before)
	if state.reached_nest:
		await _finish()
	elif state.lost:
		_lose()
	else:
		_settle()


## Đàn vừa đông tới một mốc thì Kẻ Nuốt lại lướt qua, để biết mình đang nuôi quân cho ai.
func _omen(before: int) -> void:
	for many: int in turn.board.data.omens:
		if before < many and state.total() >= many and stage.once("omen_%d" % many):
			if stage.guided:
				_hud.tell(Words.of("run_guide", "omen_%d" % many), "")
			await stage.omen()
			_hud.tell("", "")


func _recall() -> void:
	if state.recall <= 0 or _past.is_empty() or (busy and not state.lost):
		return
	var left := state.recall - 1
	_undone += 1
	state = _past.pop_back()
	state.recall = left
	orders = {}
	tip.forget()
	stage.over = false
	stage.sound.play("reborn")
	stage.dark = 0.9
	stage.resync(state)
	_hud.clear_title()
	_panel.visible = true
	create_tween().tween_property(stage, "dark", 0.0, 1.0)
	# Số lần lùi có hạn, nên bấm đúp chỉ được tính là một
	busy = true
	await _wait(0.4)
	_settle()


func _settle() -> void:
	if not state.active(lead):
		for i in state.groups.size():
			if state.active(i):
				lead = i
				break
	stage.lead = lead
	_panel.busy(false)
	stage.rest([] as Array[String])
	busy = false
	_set_goal()
	# Hai mùa đầu và lúc kẹt lâu thì tự gợi ý, khỏi phải tìm nút
	if stage.guided and not turn.board.is_puzzle() and (state.season < 2 or guide.stalled >= RunGuide.PATIENCE):
		ask_tip()
	_refresh()
	if not turn.board.is_puzzle():
		_save()
	ready_for_input.emit()


## Gợi ý là một bộ lệnh cho cả đàn, nên lệnh nào đã đặt khác đi thì bỏ để đặt lại.
func ask_tip() -> void:
	if busy or _reading or stage.over:
		return
	tip.ask(turn, state)
	_follow_tip()


func _follow_tip() -> void:
	var better := tip.orders()
	for i: int in orders.keys():
		if not better.is_empty() and orders[i] != better[i]:
			orders.erase(i)
	if orders.has(lead):
		lead = _next_to_order()
		stage.lead = lead
	_refresh()


func _set_goal() -> void:
	if turn.board.is_puzzle():
		_hud.objective = Words.of("goal", "puzzle") % [int(turn.board.data.need), int(turn.board.data.limit) - state.season]
	else:
		_hud.objective = Words.of("goal", "second") % [state.total(), int(turn.board.data.need) * state.groups.size(),
			state.groups.filter(func(group: Dictionary) -> bool: return group.kin != "").size(), state.groups.filter(func(group: Dictionary) -> bool: return group.home).size()]


func _finish() -> void:
	_panel.visible = false
	_hud.objective = ""
	await stage.homecoming()
	if turn.board.is_puzzle():
		Progress.solve("%s:%s" % [level, kin])
		var choices := {"list": Words.of("puzzle", "list")}
		if not "%s:%s" % [level, _other_kin()] in Progress.solved():
			choices = {"other": Words.of("puzzle", "other") % turn.kins.rules[_other_kin()].name, "list": Words.of("puzzle", "list")}
		_hud.title([Words.of("puzzle", "won"), Words.of("puzzle", "won_line") % [turn.kins.rules[kin].name, state.season, state.total()]] as Array[String], choices)
		return
	# Tắt ngay ở màn này thì mở lại là tới trận với Kẻ Nuốt
	_crew = BossBattle.new().muster(state.groups)
	Journey.crew = _crew
	SaveGame.write({"stage": SaveGame.BATTLE, "crew": _crew, "base": SaveGame.pack(state), "orders": []})
	_hud.title([Words.of("run", "won"), Words.of("run", "won_line") % [state.season, state.total()], Words.of("run", "bites") % _bites if _bites > 0 else Words.of("run", "no_bites"), _graves(), _met(), Words.of("run", "rising_blood" if _bites > 0 else "rising_light")] as Array[String],
		{"swallower": Words.of("run", "swallower"), "drill": Words.of("run", "drill")})


func _lose() -> void:
	stage.over = true
	_hud.objective = ""
	_panel.visible = false
	create_tween().tween_property(stage, "dark", 0.80, 1.4)
	if turn.board.is_puzzle():
		var late: bool = state.season >= int(turn.board.data.limit) and _bites == _bites_before
		_hud.title([Words.of("puzzle", "lost"), Words.of("puzzle", "late" if late else "bitten")] as Array[String],
			{"recall": Words.of("puzzle", "back"), "again": Words.of("puzzle", "again"), "list": Words.of("puzzle", "list")})
		return
	if state.recall <= 0:
		SaveGame.clear()
	var choices := {"again": Words.of("run", "again")}
	if state.recall > 0:
		choices = {"recall": Words.of("run", "recall") % state.recall, "again": Words.of("run", "again")}
	_hud.title([Words.of("run", "lost"), Words.of("run", "lost_line"), _graves()] as Array[String], choices)


# --- Xem trước -----------------------------------------------------------------

## Rê chuột vào một ô: thấy kết quả của cả ba nước, với nhóm đang chọn đi tới ô đó.
func point_at(area: String) -> void:
	if area == _hover:
		return
	_hover = area
	stage.hover = area if not Turn.SKILLS.has(area) else ""
	if area != "":
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		stage.sound.play("hover", 0.5)
	else:
		_look_away()
	_refresh()


func _look_away() -> void:
	_hover = ""
	stage.hover = ""
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


## Lệnh đang đặt, cộng với nước đang rê chuột vào nếu đi được.
func plan() -> Dictionary:
	var tried := orders.duplicate()
	if _hover != "" and _in_reach(_hover) and _refusal(_hover) == "":
		tried[lead] = _hover
		var goals := turn.targets(state, tried)
		for i: int in orders:
			if i != lead and goals[i] == goals[lead] and goals[i] != turn.board.data.nest:
				tried.erase(i)
	return tried


func _refresh() -> void:
	var tried := plan()
	var why := _refusal(_hover) if _hover != "" and _in_reach(_hover) else ""
	var jam := _in_the_way(tried)
	var seen := turn.forecast_all(state, tried)
	var bitten := {}
	for one: Dictionary in seen.report:
		if one.type == "attack" and not one.blocked:
			bitten[one.group] = one.leader
	stage.preview.show_forecast(stage.hover, seen, why)
	var goals := turn.targets(state, tried)
	stage.preview.routes.assign(tried.keys().map(func(i: int) -> Dictionary:
		return {"from": state.groups[i].at, "to": goals[i], "via": turn.dash_via(state, i, goals[i])}))
	_hud.hint(Words.of("hint", why) if why in ["hunter", "locked", "crowded", "few", "young", "tired"] else "")
	# Nhóm chưa có lệnh thì khoan dọa: người chơi còn đang đặt dở
	var all_set := range(state.groups.size()).all(func(i: int) -> bool: return tried.has(i) or not state.active(i))
	for i: int in bitten.keys():
		if not tried.has(i) and not all_set:
			bitten.erase(i)
	_panel.show_state(turn, state, tried, lead, bitten, not _past.is_empty(), stage.wide())
	guide.by_touch = _by_touch
	var now := {}
	if stage.guided and turn.board.is_puzzle():
		now = guide.advise_puzzle(level, kin, state, orders, bitten, _undone >= HINT_AFTER,
			int(turn.board.data.need), turn.board.data.nest)
	elif stage.guided:
		now = guide.advise(turn, state, orders, lead, bitten, jam)
	now = _with_tip(now, bitten)
	stage.point_at = now.get("at", "")
	stage.show_at = stage.point_at if stage.point_at != "" else state.groups[lead].at
	if now.is_empty():
		_hud.tell("", "")
	elif why == "":
		_hud.tell(now.line, now.task)


## Có gợi ý thì mũi tên và việc cần làm theo gợi ý. Hai mùa đầu vẫn giữ lời dạy cách chơi.
func _with_tip(now: Dictionary, bitten: Dictionary) -> Dictionary:
	_panel.thinking(tip.thinking())
	if tip.hopeless():
		return {"line": Words.of("tip", "none"), "task": Words.of("tip", "none_back" if state.recall > 0 and not _past.is_empty() else "none_do"), "at": ""}
	var better := tip.orders()
	if not better.has(lead) or orders.has(lead) or not bitten.is_empty():
		return now
	if orders.keys().any(func(i: int) -> bool: return orders[i] != better.get(i, "")):
		return now
	var best: String = better[lead]
	var skill := Turn.SKILLS.has(best)
	var place: String = turn.board.areas[best].name if not skill else ""
	var how := best + "_do" if skill else ("stay_do" if best == state.groups[lead].at else "go_do")
	var line: String = Words.of("tip", tip.reason(lead)).replace("{place}", place)
	if now.has("line") and (state.season < 2 and not turn.board.is_puzzle()):
		line = now.line
	return {"line": line, "at": best if not skill else state.groups[lead].at,
		"task": Words.by_hand("tip", how, _by_touch).replace("{place}", place)}


func _process(_delta: float) -> void:
	if state == null:
		return
	if tip.think() and not busy:
		_follow_tip()
	_number_groups()
	if busy or stage.over:
		return
	if stage.wide() != _was_wide:
		_was_wide = stage.wide()
		_refresh()
	if helm.moving():
		# Bản đồ đang trôi dưới chuột thì chưa phải lúc xem trước ô nào
		point_at("")
	elif follow_mouse:
		# Chuột đang ở trên nút thì ô nằm dưới nút không tính
		var over := get_viewport().gui_get_hovered_control()
		if over is Button:
			point_at(_skill() if over == _panel.skill and not _panel.skill.disabled else "")
		else:
			point_at(_area_under(stage.under(get_viewport().get_mouse_position())))


func _number_groups() -> void:
	var goals := turn.targets(state, orders)
	var tags: Array[Dictionary] = []
	for i in state.groups.size():
		if state.active(i) and not stage.over:
			tags.append({"at": stage.flocks[i].center, "text": str(i + 1), "name": _full_name(i), "lit": i == lead and not busy, "ghost": false})
			if not busy and goals[i] != state.groups[i].at:
				tags.append({"at": turn.board.position(goals[i]), "text": str(i + 1), "name": "", "lit": false, "ghost": true})
	stage.preview.tags = tags


## Tên đầu đàn, kèm phái, chưa lên phái thì kèm thân.
func _full_name(index: int) -> String:
	var flock := stage.flocks[index]
	var group := state.groups[index]
	var kind: String = turn.kins.rules[group.kin].name if group.kin != "" else (turn.kins.rules.bodies[group.body].name if group.body != "" else "")
	return flock.title + (", " + kind if kind != "" else "")


func _area_under(at: Vector2) -> String:
	var places: Array = [state.groups[lead].at] + turn.reach(state, lead)
	for i in state.groups.size():
		if state.active(i) and not state.groups[i].at in places:
			places.append(state.groups[i].at)
	var best := ""
	var nearest := 34.0
	for id: String in places:
		var off := at.distance_to(turn.board.position(id)) - float(turn.board.areas[id].radius)
		if off < nearest:
			nearest = off
			best = id
	return best


func _unhandled_input(event: InputEvent) -> void:
	if state == null:
		return
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and _touched == "":
		follow_mouse = not scripted
	elif event is InputEventKey and event.pressed and not event.echo:
		if _reading:
			read_on.emit()
		elif event.keycode in [KEY_1, KEY_2, KEY_3] and event.keycode - KEY_1 < state.groups.size():
			pick(event.keycode - KEY_1)
		elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			end_season()
		elif event.keycode == KEY_Q and _skill() != "":
			press(_skill())
		elif event.keycode == KEY_H:
			ask_tip()
		elif event.keycode == KEY_TAB:
			stage.toggle_wide()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F:
			stage.look_home()


func _on_clicked(at: Vector2, by_touch: bool) -> void:
	if state == null:
		return
	_by_touch = by_touch
	if _reading:
		read_on.emit()
	elif _hud.beacon_under(at) != Vector2.INF:
		stage.go_to(_hud.beacon_under(at))
	else:
		_clicked(stage.under(at))


## Màn cảm ứng: chạm lần đầu là xem trước, chạm lại mới đặt nước đi. Chạm vào nhóm khác thì chọn luôn.
func _clicked(at: Vector2) -> void:
	var area := _area_under(at)
	if _by_touch and not busy and area != "" and area != _touched and _in_reach(area):
		_touched = area
		follow_mouse = false
		point_at(area)
		return
	_touched = ""
	press(area)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Tidy.sweep(self)
