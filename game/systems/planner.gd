class_name Planner
extends RefCounted
## Tìm nước đi để gợi ý: thử trước nhiều mùa bằng đúng luật thật, rồi trả về đường về tổ không bị cắn.
##
## Một nhóm thì thử hết. Nhiều nhóm thì mỗi mùa chỉ giữ lại một số thế tốt nhất, không thì quá nhiều.
## Tính từng chút mỗi khung hình bằng work(), để game không bị khựng.

const KEEP := 14
const FARTHEST := 26
## Tìm lần đầu không ra thì tìm lại rộng hơn, và chuộng những thế đã dụ được bầy chắn đường đi chỗ khác.
const KEEP_BRAVE := 40
const GUARDED := 6.0
## Chặng nuôi đàn dài quá để tính tới cùng, nên chỉ nhìn trước chừng này mùa rồi chọn thế tốt nhất.
const AHEAD := 6
const KEEP_GROWING := 8
const ASSIGNMENTS := [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]

var done: bool = true
## Lệnh của từng mùa kể từ thế đang hỏi. Rỗng là không tìm ra đường nào.
var steps: Array[Dictionary] = []
var _turn: Turn
var _from: RunState
var _layer: Array = []
var _next: Array = []
var _seen: Dictionary = {}
var _at: int = 0
var _depth: int = 0
## Đang còn nhóm chưa đủ con hoặc chưa lên phái.
var _raw: bool = false
## Không còn đường nào tránh hết được bầy săn, nên chấp nhận bị cắn, chọn đường mất ít nhất.
var _brave: bool = false


func ask(turn: Turn, state: RunState) -> void:
	_turn = turn
	_from = state.copy()
	_raw = turn.board.is_growing() and state.groups.any(func(group: Dictionary) -> bool: return not turn.fit(group))
	_brave = false
	_begin()


func _begin() -> void:
	_layer = [[_from, [] as Array[Dictionary]]]
	_next = []
	_seen = {}
	_at = 0
	_depth = 0
	steps = []
	done = false


## Làm trong khoảng chừng ấy mili giây rồi nghỉ. Trả về true khi đã có câu trả lời.
func work(budget: int) -> bool:
	var until := Time.get_ticks_msec() + budget
	while not done and Time.get_ticks_msec() <= until:
		if _at >= _layer.size():
			_turn_page()
		else:
			_open_up(_layer[_at])
			_at += 1
	return done


func _turn_page() -> void:
	_depth += 1
	if _next.is_empty() or _depth >= FARTHEST:
		# Hết cách nhìn xa hơn thì vẫn chỉ đường tới thế khá nhất đã thấy
		if _brave and not _next.is_empty():
			_next.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
			steps = _next[0][1]
		done = true
		# Đang nuôi đàn thì mất một con chưa phải là hết, nên lúc nào cũng phải có một nước để chỉ
		if _turn.board.is_growing() and not _brave:
			_brave = true
			_begin()
		return
	if _next[0][0].groups.size() > 1:
		_next.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
		_next = _next.slice(0, KEEP_GROWING if _raw else (KEEP_BRAVE if _brave else KEEP))
		if _raw and _depth >= AHEAD:
			steps = _next[0][1]
			done = true
			return
	_layer = _next
	_next = []
	_at = 0


func _open_up(item: Array) -> void:
	var state: RunState = item[0]
	for orders in _choices(state):
		var later := state.copy()
		var report := _turn.play_all(later, orders)
		var bitten := report.any(func(one: Dictionary) -> bool: return one.type == "attack")
		if bitten and not _brave:
			continue
		var path: Array[Dictionary] = (item[1] as Array[Dictionary]).duplicate()
		path.append(orders)
		if later.reached_nest:
			steps = path
			done = true
			return
		var key := _key(later)
		if later.lost or _seen.has(key):
			continue
		_seen[key] = true
		_next.append([later, path, _far(later) + float(bitten) * 6.0])


## Mọi cách đặt lệnh cho cả đàn trong một mùa.
func _choices(state: RunState) -> Array[Dictionary]:
	var all: Array[Dictionary] = [{}]
	for i in state.groups.size():
		if not state.active(i):
			continue
		var more: Array[Dictionary] = []
		for pick: String in _turn.reach(state, i) + ([state.groups[i].at] + Turn.SKILLS.keys()):
			if _turn.refusal(state, pick, i) != "":
				continue
			for old in all:
				var new := old.duplicate()
				new[i] = pick
				more.append(new)
		all = more
	return all.filter(func(orders: Dictionary) -> bool: return _turn.clash(state, orders) == "")


## Càng nhỏ càng tốt: quãng đường còn lại của cả đàn, cộng thêm khi bầy săn còn nằm chắn đường.
func _far(state: RunState) -> float:
	if _raw:
		return _unripe(state)
	var nest: String = _turn.board.data.nest
	var far := 0.0
	for i in state.groups.size():
		if state.active(i):
			var path := _turn.board.path(state.groups[i].at, nest)
			far += path.size()
			for hunter in state.hunters:
				if hunter.at in path and Hunters.hungry(hunter):
					far += GUARDED if _brave else 1.5
	return far


## Chặng nuôi đàn: đàn còn thiếu bao nhiêu nữa mới gặp được Kẻ Nuốt.
func _unripe(state: RunState) -> float:
	var board := _turn.board
	var kins := _turn.kins
	var need := int(board.data.need)
	var split := int(_turn.hunters.kinds.first_cell.split_food)
	var short := 0.0
	var raw: Array[int] = []
	for i in state.groups.size():
		var group := state.groups[i]
		if group.home:
			continue
		var hungry: int = maxi(0, (need - group.size) * split - group.food)
		short += 4.0 + hungry * 2.0
		if group.size <= 0:
			short += 20.0
		elif group.kin != "":
			if hungry == 0:
				short += board.distance(group.at, board.data.nest) * 0.7 - 2.0
			else:
				short += _to_food(state, group.at) * 0.4
		else:
			short += _to_food(state, group.at) * 0.4
			if group.body == "":
				raw.append(i)
			else:
				short += 3.0 + kins.deed_left(group) * 2.0
	if not raw.is_empty():
		var best := INF
		var bodies: Array = kins.rules.bodies.keys().filter(func(body: String) -> bool: return not kins.taken(state, body))
		for order: Array in ASSIGNMENTS:
			var cost := 0.0
			for k in raw.size():
				if order[k] >= bodies.size():
					cost = INF
					break
				var group := state.groups[raw[k]]
				var body: String = bodies[order[k]]
				cost += 9.0 + kins.body_left(group, body) * 2.0
				if kins.home_of(board.areas[group.at].terrain) != body:
					cost += 1.0
			best = minf(best, cost)
		short += best
	return short


## Mấy bước nữa thì tới chỗ còn mồi.
func _to_food(state: RunState, from: String) -> int:
	var best := 6
	for area: String in state.prey:
		if state.prey[area] > 0:
			best = mini(best, _turn.board.distance(from, area))
	return best


func _key(state: RunState) -> String:
	var parts: Array = [state.blood, state.venom, state.prey, state.fish]
	for group in state.groups:
		parts.append([group.at, group.size, group.food, group.home, group.tired, group.kin,
			group.body, group.lived, group.swims, group.in_blood, group.still, group.lurk, group.near, group.calling])
	for hunter in state.hunters:
		parts.append([hunter.at, hunter.mood, hunter.patience, mini(hunter.rest, 9)])
	return str(parts)
