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
			return _say("order", "order_first", "gravel_flat" if lead == 0 else "", lead)
		return _say("more", "order_next", "", lead)
	if waiting.is_empty():
		return _say("ready", "next", "")
	if _news != "" and orders.is_empty():
		var told := _say(_news, "order_next", "", _who)
		told.task = _say(_news, "order_next", "", lead).task
		return told
	if state.season in [1, 2]:
		return _say("leader_hint" if state.season == 1 else "kin_hint", "order_next", "", lead)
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
	var pack := state.hunter_in(gap)
	return pack.is_empty() or pack.mood == "fed"


## Không chỉ vào chỗ đi không được, chỗ đã có nhóm khác, hay chỗ bước vào là có nhóm bị cắn.
func _harmless(turn: Turn, state: RunState, orders: Dictionary, lead: int, step: String) -> bool:
	var tried := orders.duplicate()
	tried[lead] = step
	if turn.clash(state, tried) != "":
		return false
	return not turn.forecast_all(state, tried).report.any(func(one: Dictionary) -> bool: return one.type == "attack")
