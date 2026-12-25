class_name Tip
extends RefCounted
## Nút Gợi ý. Nói định làm gì trước, rồi mới nói bước này. Không bao giờ mách một nước bị cắn khi còn nước khác.
##
## Đường đi do Planner tìm. Đi đúng gợi ý thì các mùa sau dùng tiếp đường cũ, khỏi tính lại.

## Người chơi đang muốn xem gợi ý cho mùa này.
var wanted: bool = false
var _planner := Planner.new()
var _steps: Array[String] = []
var _asked: bool = false
## Ngả lúc tính. Đổi ngả rồi thì đường cũ không còn đúng.
var _aim: String = ""
var _state: RunState
var _turn: Turn


## Tính sẵn trong lúc người chơi còn nghĩ, để bấm Gợi ý là có ngay. Chưa nói gì ra màn hình.
func prepare(turn: Turn, state: RunState) -> void:
	_turn = turn
	_state = state
	if state.groups[0].aim != _aim:
		_aim = state.groups[0].aim
		_steps = []
		_asked = false
	if _steps.is_empty() and not _asked:
		_asked = true
		_planner.ask(turn, state)
		if _planner.done:
			_steps = _planner.steps


func ask(turn: Turn, state: RunState) -> void:
	prepare(turn, state)
	wanted = true


## Gọi mỗi khung hình, budget là được dùng mấy phần nghìn giây. Trả về true đúng lúc vừa tính xong.
func think(budget: int = 10) -> bool:
	if _planner.done or not _planner.work(budget):
		return false
	_steps = _planner.steps
	return true


func thinking() -> bool:
	return wanted and busy()


## Còn đang tính, dù người chơi có hỏi hay không.
func busy() -> bool:
	return not _planner.done


## Đã tính xong mà không có đường nào về tổ mà không bị cắn.
func hopeless() -> bool:
	return wanted and _asked and _planner.done and _steps.is_empty()


## Ô hoặc chiêu nên chọn cho mùa này. Rỗng là chưa tính xong, hoặc không còn đường nào.
func best() -> String:
	return _steps[0] if not _steps.is_empty() else ""


## Như trên, nhưng chỉ khi người chơi đang hỏi.
func pick() -> String:
	return best() if wanted else ""


## Gọi khi một mùa vừa trôi qua với nước này.
func played(done: String) -> void:
	wanted = false
	_asked = false
	_planner.done = true
	if not _steps.is_empty() and _steps[0] == done:
		_steps.pop_front()
	else:
		_steps = []


func forget() -> void:
	played("")
	_steps = []


## Định làm gì.
func plan() -> String:
	var board := _turn.board
	var group := _state.groups[0]
	var need := int(board.data.need)
	var words := {"need": need, "nest": _name(board.data.nest), "name": group.leader, "n": int(board.data.get("limit", 0)) - _state.season}
	var eats := _has(_ahead(1).report, "eat")
	if board.is_puzzle():
		return _plan("puzzle", words)
	if board.is_first_run():
		if group.size < need:
			return _plan("grow", words)
		words.place = _guarded()
		return _plan("lure" if words.place != "" and (eats or _waits() > 0) else "flock_home", words)
	if group.body == "":
		var body: Dictionary = _turn.kins.rules.bodies[board.data.body]
		words.merge({"body": body.name, "all": int(body.seasons), "home": Words.of("tip", "home_" + str(board.data.body))})
		return _plan("body", words)
	if group.size < need and (eats or group.kin != "") and _new_skill() == "":
		var asleep := not _state.hunters.any(func(hunter: Dictionary) -> bool: return Hunters.hungry(hunter))
		return _plan("feed_asleep" if asleep and group.kin == "" else "feed", words)
	if group.leader == "":
		return _plan("heir", words)
	if group.kin == "":
		var aim := _turn.kins.next_kin(group)
		words.merge({"kin": _turn.kins.rules[aim].name, "deed": Words.of("tip", "deed_" + aim).format({"n": _turn.kins.deed_left(group)})})
		return _plan("kin", words)
	return _plan(_new_skill() if _new_skill() != "" else "home", words)


## Bước này làm gì.
func step() -> String:
	var now := reading()
	return Words.of("tip", "step") + " " + Words.of("tip", "step_" + str(now.key)).format(now.words) if not now.is_empty() else ""


## Trong hai việc còn dở, đường đang đi nhắm tới việc nào trước: "feed" là ăn cho đủ con, "kin" là lên phái.
func purpose() -> String:
	if _steps.is_empty():
		return ""
	var later := _state.copy()
	for one in _steps:
		var before := _turn.kins.deed_left(later.groups[0])
		var report := _turn.play(later, one)
		if _has(report, "kin") or _turn.kins.deed_left(later.groups[0]) < before:
			return "kin"
		if _has(report, "eat"):
			return "feed"
	return ""


## Nước nên đi thuộc loại nào (key) và những chữ để điền vào câu (words). Rỗng là chưa biết đi đâu.
func reading() -> Dictionary:
	if best() == "":
		return {}
	var board := _turn.board
	var group := _state.groups[0]
	var here: String = group.at
	var to := best()
	var skill := _skill()
	var place: String = here if Turn.SKILLS.has(to) else to
	var next := _next_stop()
	var words := {"place": _name(place), "nest": _name(board.data.nest), "n": int(_state.prey.get(place, 0)), "next": _name(next)}
	if skill == "dash" and Hunters.hungry(_state.hunter_in(_turn.dash_via(_state, 0, to))):
		return _read("dash_over", words)
	if skill != "":
		return _read(skill, words)
	var after := _ahead(1)
	if place == board.data.nest and to != here:
		return _read("in" if not board.is_trip() else ("home" if after.state.reached_nest else "hide"), words)
	# Đủ con đủ phái rồi thì đi đâu cũng là đường về, có ăn dọc đường cũng đừng nói như đang đi kiếm mồi
	var heading_home: bool = board.is_trip() and _turn.fit(group) and to != here
	if _has(after.report, "eat") and not heading_home:
		if board.is_first_run() and group.size >= int(board.data.need) and _guarded() != "":
			return _read("lure", words)
		return _read("eat_here" if to == here else "eat_there", words)
	if board.is_trip() and group.body == "" and _turn.kins.home_of(board.areas[to].terrain) == board.data.body:
		words.body = _turn.kins.rules.bodies[board.data.body].name
		return _read("live_here" if to == here else "live_there", words)
	var aim := _turn.kins.next_kin(group)
	var working: bool = board.is_trip() and group.kin == "" and aim != "" and _turn.kins.deed_left(after.state.groups[0], aim) < _turn.kins.deed_left(group, aim)
	if to == here:
		return _read("still_" + aim, words) if working else _wait(words)
	var pack := _state.hunter_in(to)
	if not pack.is_empty() and not Hunters.hungry(pack):
		return _read("past_asleep", words)
	if working and aim in [Kins.LANCE, Kins.BLOOM]:
		return _read("go_" + aim, words)
	if _has(_turn.forecast(_state, here).report, "attack"):
		return _read("dodge", words)
	return _read("toward" if next != to and next != here else "go", words)


## Đứng yên mà không ăn, không làm được việc gì, thì phải nói rõ đợi cái gì và mấy mùa.
func _wait(words: Dictionary) -> Dictionary:
	var here := _state.group_at
	var many := _waits()
	words.n = many
	if _state.groups[0].heir > 0:
		words.n = int(_state.groups[0].heir)
		return _read("wait_heir", words)
	var later: RunState = _ahead(many).state
	if later.prey.get(here, 0) > _state.prey.get(here, 0):
		return _read("wait_food", words)
	for i in _state.hunters.size():
		if Hunters.hungry(_state.hunters[i]):
			return _read("wait_pack" if Hunters.hungry(later.hunters[i]) else "wait_nap", words)
	return _read("wait_skill" if _state.groups[0].kin != "" else "wait", words)


## Còn đứng yên mấy mùa nữa thì mới đi, tính theo đường đã tìm ra.
func _waits() -> int:
	var many := 0
	while many < _steps.size() and _steps[many] == _state.group_at:
		many += 1
	return many


## Chỗ kế tiếp trên đường mà khác chỗ sắp tới. Không có thì là tổ.
func _next_stop() -> String:
	for one in _steps:
		if one != best() and not Turn.SKILLS.has(one):
			return one
	return _turn.board.data.nest


## Nước này dùng chiêu gì: tên lệnh chiêu tại chỗ, "dash" là lao, rỗng là không dùng.
func _skill() -> String:
	if Turn.SKILLS.has(best()):
		return best()
	return "dash" if _turn.dash_via(_state, 0, best()) != "" else ""


## Như trên, nhưng chỉ khi đây là lần đầu dùng chiêu đó.
func _new_skill() -> String:
	return _skill() if _state.groups[0].used == 0 else ""


## Tên chỗ trên đường về đang có bầy đói nằm chắn. Rỗng là không có.
func _guarded() -> String:
	for area in _turn.board.path(_state.group_at, _turn.board.data.nest):
		if Hunters.hungry(_state.hunter_in(area)):
			return _name(area)
	return ""


## Đi trước chừng ấy mùa theo đường đã tìm ra: trạng thái lúc đó, và chuyện của mùa cuối.
func _ahead(many: int) -> Dictionary:
	var later := _state.copy()
	var report: Array[Dictionary] = []
	for i in mini(many, _steps.size()):
		report = _turn.play(later, _steps[i])
	return {"state": later, "report": report}


static func _has(report: Array[Dictionary], type: String) -> bool:
	return report.any(func(one: Dictionary) -> bool: return one.type == type)


func _name(area: String) -> String:
	return _turn.board.areas[area].name


func _plan(key: String, words: Dictionary) -> String:
	return Words.of("tip", "plan") + " " + Words.of("tip", "plan_" + key).format(words)


func _read(key: String, words: Dictionary) -> Dictionary:
	return {"key": key, "words": words}
