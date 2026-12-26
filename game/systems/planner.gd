class_name Planner
extends RefCounted
## Tìm nước đi để gợi ý cho một nhóm: thử trước nhiều mùa bằng đúng luật thật, rồi trả về đường về tổ mà không bị cắn.
##
## Thế nào trông gần xong nhất thì thử tiếp từ đó trước, nên thường chỉ phải thử vài trăm thế.
## Vừa có chiêu mới thì mời dùng chiêu đó trước, dù chậm hơn vài mùa.
## Tính từng chút mỗi khung hình bằng work(), để game không bị khựng.

const FARTHEST := 44
## Thử chừng này thế mà chưa ra thì thôi, lấy đường tới thế khá nhất đã thấy.
const MOST := 60000
## Mời dùng chiêu mới thì được chậm hơn đường nhanh nhất nhiều nhất chừng này mùa.
const SLOWER := 3
## Khi không còn đường nào yên thì một lần bị cắn nặng bằng chừng này mùa.
const BITE := 8.0
## Trong chuyến nuôi, đứng yên mà không ăn, không được việc gì, thì coi như mất thêm một mùa. Bơi đi rồi quay về tay
## không cũng vậy. Đường dài hơn chút mà mùa nào cũng có việc thì dễ hiểu hơn.
const IDLE := 1.0
## Mỗi mùa chia làm mấy nấc trên kệ, và kệ có mấy nấc.
const NOTCHES := 4.0
const SHELF := 400

var done: bool = true
## Ô hoặc chiêu của từng mùa kể từ thế đang hỏi. Rỗng là không tìm ra đường nào.
var steps: Array[String] = []
## Đã thử bao nhiêu thế, để biết máy yếu có theo nổi không.
var tried: int = 0
var _turn: Turn
var _from: RunState
## Những thế đang chờ thử, xếp theo số mùa ước chừng tới lúc xong. Mỗi thế là [trạng thái, đường đi, phần phạt cộng thêm,
## chỗ đứng mùa trước nếu mùa vừa rồi bơi đi mà chẳng được gì].
var _shelf: Array[Array] = []
var _at: int = 0
var _seen: Dictionary = {}
## Không còn đường nào tránh hết được bầy săn, nên chấp nhận bị cắn, chọn đường mất ít nhất.
var _brave: bool = false
var _nearest: float = INF
var _nearest_steps: Array[String] = []
## Đường ngắn nhất đã tìm ra, giữ lại trong lúc thử xem mời dùng chiêu mới trước thì có chậm quá không.
var _plain: Array[String] = []


func ask(turn: Turn, state: RunState) -> void:
	_turn = turn
	_from = state.copy()
	# Chưa chọn ngả thì tính tạm theo ngả đầu, việc trước khi mọc thân của ngả nào cũng như nhau
	if turn.board.is_trip() and _from.groups[0].aim == "":
		_from.groups[0].aim = turn.kins.first_path(turn.board.data.body)
	_brave = false
	_plain = []
	steps = []
	tried = 0
	done = false
	_begin()
	_open_up(_from, [], 0.0, "", _picks(_from))


func _begin() -> void:
	_shelf = []
	for i in SHELF:
		_shelf.append([])
	_at = 0
	_seen = {}
	_nearest = INF
	_nearest_steps = []


## Làm trong khoảng chừng ấy mili giây rồi nghỉ. Trả về true khi đã có câu trả lời.
func work(budget: int) -> bool:
	var until := Time.get_ticks_msec() + budget
	while not done and Time.get_ticks_msec() <= until:
		_try_next()
	return done


func _try_next() -> void:
	while _at < SHELF and _shelf[_at].is_empty():
		_at += 1
	var late := not _plain.is_empty() and _at > (_plain.size() + SLOWER) * NOTCHES
	if _at >= SHELF or late or _seen.size() > MOST:
		_run_out()
		return
	var item: Array = _shelf[_at].pop_back()
	if item[1].size() < FARTHEST:
		_open_up(item[0], item[1], item[2], item[3], _picks(item[0]))


## Tìm hết mà không ra.
func _run_out() -> void:
	if not _plain.is_empty():
		steps = _plain
		done = true
	elif not _brave and not _turn.board.is_puzzle():
		_brave = true
		_begin()
		_open_up(_from, [], 0.0, "", _picks(_from))
	else:
		# Thế cờ mà bị cắn là thua, nên hết đường thì nói thật. Còn lại thì vẫn chỉ đường tới thế khá nhất
		if not _turn.board.is_puzzle():
			steps = _nearest_steps
		done = true


func _found(path: Array[String]) -> void:
	if not _plain.is_empty():
		steps = path if path.size() <= _plain.size() + SLOWER else _plain
		done = true
		return
	var skill := _new_skill()
	if path[0] in skill or skill.is_empty():
		steps = path
		done = true
		return
	_plain = path
	_begin()
	_open_up(_from, [], 0.0, "", skill)


## Những nước dùng chiêu vừa có mà chưa dùng lần nào. Rỗng là không có gì để mời.
func _new_skill() -> Array[String]:
	var group := _from.groups[0]
	if group.kin == "" or group.used > 0 or not _turn.board.is_trip():
		return []
	return _picks(_from).filter(func(pick: String) -> bool: return Turn.SKILLS.has(pick) or _turn.dash_via(_from, 0, pick) != "")


func _picks(state: RunState) -> Array[String]:
	var picks := _turn.reach(state, 0)
	picks.append(state.group_at)
	picks.append_array(Turn.SKILLS.keys())
	return picks.filter(func(pick: String) -> bool: return _turn.refusal(state, pick) == "")


## Nước nào ăn được thì xếp lên trên kệ, vì hai đường dài bằng nhau thì nên ăn trước, nghỉ sau.
func _open_up(state: RunState, path: Array[String], fines: float, came: String, picks: Array[String]) -> void:
	var before := _guess(state)
	var chores := _chores(state)
	var eating := func(pick: String) -> bool: return state.prey.get(state.group_at if Turn.SKILLS.has(pick) else pick, 0) > 0
	picks.sort_custom(func(a: String, b: String) -> bool: return int(eating.call(a)) < int(eating.call(b)))
	for pick in picks:
		if done:
			return
		var later := state.copy()
		var report := _turn.play(later, pick)
		var bitten := report.any(func(one: Dictionary) -> bool: return one.type == "attack")
		if later.lost or bitten and not _brave:
			continue
		var steps_: Array[String] = path.duplicate()
		steps_.append(pick)
		if later.reached_nest:
			_found(steps_)
			return
		var key := _key(later)
		if _seen.has(key):
			continue
		_seen[key] = true
		tried += 1
		var left := _guess(later)
		if left < _nearest:
			_nearest = left
			_nearest_steps = steps_
		var gained: bool = eating.call(pick) or _chores(later) < chores
		var idle: bool = _turn.board.is_trip() and (later.group_at == state.group_at and not gained and left >= before or later.group_at == came)
		var fined := fines + int(bitten) * BITE + int(idle) * IDLE
		var slot := mini(int((steps_.size() + left + fined) * NOTCHES), SHELF - 1)
		_shelf[slot].append([later, steps_, fined, "" if gained else state.group_at])
		_at = mini(_at, slot)


## Ước chừng còn mấy mùa nữa thì xong: việc và bữa ăn làm chung một mùa được, rồi còn quãng đường về.
func _guess(state: RunState) -> float:
	var board := _turn.board
	var kins := _turn.kins
	var group := state.groups[0]
	var home := float(board.distance(group.at, board.data.nest))
	var short: int = maxi(0, (int(board.data.need) - group.size) * int(_turn.hunters.kinds.first_cell.split_food) - group.food)
	if not board.is_trip():
		return maxf(short, home * (0.5 if group.kin == Kins.LANCE else 1.0))
	# Lướt thì vừa làm việc vừa đi đường được, nên quãng đường về gần như không tốn thêm
	return maxf(_chores(state) * 0.6 + _tour(state), short / float(1 + int(kins.rules.home_food)) + home)


## Còn mấy mùa việc nữa mới mọc thân, lên phái và có đầu đàn.
func _chores(state: RunState) -> float:
	var group := state.groups[0]
	if not _turn.board.is_trip():
		return 0.0
	if group.body == "":
		return group.heir + _turn.kins.body_left(group, _turn.board.data.body) + _turn.kins.deed_all(group.aim)
	return float(group.heir + (_turn.kins.deed_left(group) if group.kin == "" else 0))


## Hai thế giống nhau ở mọi thứ còn ảnh hưởng về sau thì chỉ thử một.
func _key(state: RunState) -> int:
	var group := state.groups[0]
	var parts: Array = [state.blood, state.venom, state.prey, state.fish, group.at, group.size, group.food, group.tired, group.kin,
		group.body, group.lived, mini(group.swims, 3), mini(group.in_blood, 2), mini(group.still, 3), mini(group.lurk, 2),
		mini(group.near, 2), group.done, group.leader == "", group.heir, state.armor]
	for area: String in state.eaten_season:
		if not _turn.board.is_trip() and state.prey[area] < int(_turn.board.areas[area].prey):
			parts.append([area, mini(4, state.season - state.eaten_season[area])])
	for hunter in state.hunters:
		parts.append([hunter.at, hunter.mood, hunter.patience, mini(hunter.rest, 9), mini(hunter.get("up", 0), 4)])
	if _turn.board.is_puzzle():
		parts.append(state.season)
	return hash(parts)


func _tour(state: RunState) -> float:
	var board := _turn.board
	var group := state.groups[0]
	var nest: String = board.data.nest
	var kinds: Array[Array] = []
	if group.body == "":
		for kind: String in _turn.kins.rules.bodies[board.data.body].home:
			if int(group.lived.get(kind, 0)) < int(_turn.kins.rules.bodies[board.data.body].seasons):
				kinds.append(board.areas.keys().filter(func(id: String) -> bool: return board.areas[id].terrain == kind))
	if kinds.is_empty():
		return board.distance(group.at, nest)
	var best := 99
	for a: String in kinds[0]:
		if kinds.size() == 1:
			best = mini(best, board.distance(group.at, a) + board.distance(a, nest))
			continue
		for b: String in kinds[1]:
			best = mini(best, board.distance(a, b) + mini(board.distance(group.at, a) + board.distance(b, nest), board.distance(group.at, b) + board.distance(a, nest)))
	return best
