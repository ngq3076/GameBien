class_name Planner
extends RefCounted
## Tìm nước đi để gợi ý: thử trước nhiều mùa bằng đúng luật thật, rồi trả về đường về tổ không bị cắn.
##
## Một nhóm thì thử hết. Nhiều nhóm thì mỗi mùa chỉ giữ lại một số thế tốt nhất, không thì quá nhiều.
## Tính từng chút mỗi khung hình bằng work(), để game không bị khựng.

const KEEP := 14
const FARTHEST := 26

var done: bool = true
## Lệnh của từng mùa kể từ thế đang hỏi. Rỗng là không tìm ra đường nào.
var steps: Array[Dictionary] = []
var _turn: Turn
var _layer: Array = []
var _next: Array = []
var _seen: Dictionary = {}
var _at: int = 0
var _depth: int = 0


func ask(turn: Turn, state: RunState) -> void:
	_turn = turn
	_layer = [[state.copy(), [] as Array[Dictionary]]]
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
		done = true
		return
	if _next[0][0].groups.size() > 1:
		_next.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
		_next = _next.slice(0, KEEP)
	_layer = _next
	_next = []
	_at = 0


func _open_up(item: Array) -> void:
	var state: RunState = item[0]
	for orders in _choices(state):
		var later := state.copy()
		var report := _turn.play_all(later, orders)
		if report.any(func(one: Dictionary) -> bool: return one.type == "attack"):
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
		_next.append([later, path, _far(later)])


## Mọi cách đặt lệnh cho cả đàn trong một mùa.
func _choices(state: RunState) -> Array[Dictionary]:
	var all: Array[Dictionary] = [{}]
	for i in state.groups.size():
		if not state.active(i):
			continue
		var more: Array[Dictionary] = []
		for pick: String in _turn.reach(state, i) + ([state.groups[i].at, Turn.CLEAN] as Array[String]):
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
	var nest: String = _turn.board.data.nest
	var far := 0.0
	for i in state.groups.size():
		if state.active(i):
			var path := _turn.board.path(state.groups[i].at, nest)
			far += path.size()
			for hunter in state.hunters:
				if hunter.at in path and hunter.mood != "fed":
					far += 1.5
	return far


func _key(state: RunState) -> String:
	var parts: Array = [state.blood, state.prey, state.fish]
	for group in state.groups:
		parts.append([group.at, group.size, group.food, group.home, group.tired, group.kin])
	for hunter in state.hunters:
		parts.append([hunter.at, hunter.mood, hunter.patience, mini(hunter.rest, 9)])
	return str(parts)
