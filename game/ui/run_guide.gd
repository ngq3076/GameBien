class_name RunGuide
extends RefCounted
## Người dẫn đường của lượt hai: dạy cách ra lệnh cho ba nhóm, rồi nói tới cái khó của nhóm đang chọn.
##
## Chỉ đọc trạng thái. Chữ nằm ở nhóm "run_guide" trong text_vi.json, {n} là số của nhóm.

const LOW_GAP := "narrow_gap"
const HIGH_GAP := "second_gap"
const PATIENCE := 4

## Đã mấy mùa mà cả đàn không gần tổ thêm được chút nào.
var stalled: int = 0
var by_touch: bool = false
var _best: int = 9999
var _news: String = ""
var _who: int = 0
var _name: String = ""


func note(turn: Turn, state: RunState, report: Array[Dictionary]) -> void:
	var far := 0
	for i in state.groups.size():
		if state.active(i):
			far += turn.board.distance(state.groups[i].at, turn.board.data.nest)
	stalled = 0 if far < _best else stalled + 1
	_best = mini(_best, far)
	_news = ""
	for one in report:
		if one.type == "attack":
			_who = one.group
			_name = one.leader
			_news = "shielded" if one.blocked else ("bitten" if _name == "" else "leader_gone")
			if int(one.left) <= 0:
				_news = "group_gone"
		elif one.type == "heir" and _news != "leader_gone":
			_who = one.group
			_name = one.name
			_news = "heir_" + one.why
		elif one.type == "kin" and _news != "leader_gone":
			_who = one.group
			_name = one.name
			_news = one.kin
		elif one.type == "body" and _news == "":
			_who = one.group
			_news = "body_" + one.body
		elif one.type == "founded":
			_who = one.group
			_news = "founded"


## orders là lệnh đã đặt. bitten là các nhóm đã có lệnh mà sẽ bị cắn, jam là nhóm đang đứng chắn chỗ nhóm khác định tới.
func advise(turn: Turn, state: RunState, orders: Dictionary, lead: int, bitten: Dictionary, jam: int) -> Dictionary:
	if jam >= 0:
		return _say("jam", "make_way", "", jam)
	var waiting := range(state.groups.size()).filter(func(i: int) -> bool: return state.active(i) and not orders.has(i))
	if not bitten.is_empty():
		for i: int in bitten:
			if bitten[i] != "":
				_name = bitten[i]
				return _say("danger_leader", "change", "", i)
		return _say("danger", "change", "", bitten.keys()[0])
	if state.season == 0:
		if waiting.is_empty():
			return _say("together", "next", "")
		if orders.is_empty():
			return _say("order", "order_first", "", lead)
		return _say("more", "order_next", "", lead)
	if waiting.is_empty():
		return _say("ready", "next", "")
	if _news != "" and orders.is_empty():
		var told := _say(_news, "order_next", "", _who)
		told.task = _say(_news, "order_next", "", lead).task
		return told
	if state.season in [1, 2]:
		return _say("body_hint" if state.season == 1 else "leader_hint", "order_next", "", lead)
	if turn.board.is_growing() and not turn.fit(state.groups[lead]):
		return _grow(turn, state, lead)
	var here: String = state.groups[lead].at
	if here == HIGH_GAP:
		return _say("last", "order_next", turn.board.data.nest, lead)
	# Phía sau Khe Hẹp thì mọi đường tới tổ đều phải qua đó
	var gap := LOW_GAP if LOW_GAP in turn.board.path(here, turn.board.data.nest) else HIGH_GAP
	var side := "low" if gap == LOW_GAP else "high"
	if here == LOW_GAP or turn.refusal(state, gap, lead) in ["", "far"] and _open(state, gap):
		var step := turn.board.path(here, turn.board.data.nest)[0]
		var safe := _harmless(turn, state, orders, lead, step)
		return _say("open_" + side if here != LOW_GAP else "through", "order_next", step if safe else "", lead)
	return _say(side + ("_help" if stalled >= PATIENCE else "_goal"), "order_next", "", lead)


## Nhóm này còn thiếu gì mới gặp được Kẻ Nuốt: thân, phái, hay chỉ thiếu con.
func _grow(turn: Turn, state: RunState, lead: int) -> Dictionary:
	var kins := turn.kins
	var group := state.groups[lead]
	var now := {}
	if group.body == "":
		var body := kins.home_of(turn.board.areas[group.at].terrain)
		if body == "" or kins.taken(state, body):
			var open: Array = kins.rules.bodies.keys().filter(func(one: String) -> bool: return not kins.taken(state, one))
			now = _say("raw_lost", "order_next", "", lead)
			now.line = now.line.replace("{body}", kins.rules.bodies[open[0]].name).replace("{home}", Words.of("run_guide", "home_" + open[0]))
		else:
			now = _say("raw", "order_next", "", lead)
			now.line = now.line.replace("{body}", kins.rules.bodies[body].name).replace("{left}", str(kins.body_left(group, body)))
	elif group.kin == "" and group.size < int(kins.rules.kin_size):
		now = _say("small", "order_next", "", lead)
		now.line = now.line.replace("{body}", kins.rules.bodies[group.body].name).replace("{left}", str(int(kins.rules.kin_size)))
	elif group.kin == "" and group.calling != "":
		now = _say("called", "order_next", "", lead)
		now.line = now.line.replace("{kin}", kins.rules[group.calling].name)
	elif group.kin == "":
		now = _say("deed_" + str(group.body), "order_next", "", lead)
		for kin in kins.paths(group):
			now.line = now.line.replace("{%s}" % kin, str(kins.deed_left(group, kin)))
	else:
		now = _say("hungry", "order_next", "", lead)
		now.line = now.line.replace("{left}", str(int(turn.board.data.need) - int(group.size)))
	if group.body != "":
		now.line = now.line.replace("{home}", Words.of("run_guide", "home_" + str(group.body)))
	return now


## Thế cờ: nói cái đích, báo trước lúc sắp bị cắn, và chỉ gợi ý khi đã lùi lại nhiều lần.
func advise_puzzle(level: String, kin: String, state: RunState, orders: Dictionary, bitten: Dictionary, stuck: bool, need: int, nest: String) -> Dictionary:
	var line := "goal"
	if not bitten.is_empty():
		line = "danger"
	elif stuck:
		line = "%s_%s" % [level, kin]
	elif state.season == 0 and orders.is_empty():
		line = kin
	elif state.total() >= need:
		line = "home"
	return {"line": Words.of("puzzle", line), "task": Words.by_hand("puzzle", "pick" if orders.is_empty() else "next", by_touch), "at": nest if line == "home" and orders.is_empty() else ""}


func _say(line: String, task: String, at: String, index: int = 0) -> Dictionary:
	var number := str(index + 1)
	return {"line": Words.by_hand("run_guide", line, by_touch).replace("{n}", number).replace("{name}", _name), "task": Words.by_hand("run_guide", task, by_touch).replace("{n}", number), "at": at}


func _open(state: RunState, gap: String) -> bool:
	return not Hunters.hungry(state.hunter_in(gap))


## Không chỉ vào chỗ đi không được, chỗ đã có nhóm khác, hay chỗ bước vào là có nhóm bị cắn.
func _harmless(turn: Turn, state: RunState, orders: Dictionary, lead: int, step: String) -> bool:
	var tried := orders.duplicate()
	tried[lead] = step
	if turn.clash(state, tried) != "":
		return false
	return not turn.forecast_all(state, tried).report.any(func(one: Dictionary) -> bool: return one.type == "attack")
