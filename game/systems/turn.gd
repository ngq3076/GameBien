class_name Turn
extends RefCounted
## Một mùa: người chơi đi một nước, rồi biển đi một nước.
##
## Muốn xem trước thì gọi play() trên bản chép của trạng thái. Xem trước và chơi thật
## dùng chung một đường code, nên game nói trước điều gì thì điều đó phải xảy ra.

var board: Board
var traces: Traces
var hunters: Hunters


func _init(zone: String = "zone_1") -> void:
	board = Board.new(zone)
	traces = Traces.new()
	hunters = Hunters.new()


func start() -> RunState:
	var state := RunState.new()
	state.group_at = board.data.start
	state.safe_at = board.data.start
	for id in board.areas:
		state.prey[id] = int(board.areas[id].prey)
	for entry: Dictionary in board.data.hunters:
		state.hunters.append(hunters.create(entry))
	return state


## Vì sao không bơi tới ô đó được. Rỗng là đi được. Đứng yên thì luôn được.
func refusal(state: RunState, target: String) -> String:
	if target == state.group_at:
		return ""
	if not target in board.links(state.group_at):
		return "far"
	if board.is_locked(target):
		return "locked"
	var hunter := state.hunter_in(target)
	return "" if hunter.is_empty() or hunter.mood == "fed" else "hunter"


## Chơi một mùa ngay trên state. Trả về các chuyện đã xảy ra, đúng thứ tự, để màn hình diễn lại.
func play(state: RunState, target: String) -> Array[Dictionary]:
	var report: Array[Dictionary] = []
	if state.reached_nest or refusal(state, target) != "":
		return report
	state.season += 1
	var from := state.group_at
	state.group_at = target
	report.append({"type": "move", "from": from, "to": target})
	_eat(state, report)
	_drift_fish(state, report)
	for hunter in state.hunters:
		_hunt(state, hunter, from, report)
	for move in traces.drift(state, board):
		move.type = "drift"
		report.append(move)
	_regrow(state)
	if state.group_at == board.data.nest:
		state.reached_nest = true
		report.append({"type": "nest"})
	elif state.hunter_in(state.group_at).is_empty():
		state.safe_at = state.group_at
	return report


func forecast(state: RunState, target: String) -> Dictionary:
	var later := state.copy()
	return {"report": play(later, target), "state": later}


func _eat(state: RunState, report: Array[Dictionary]) -> void:
	var here := state.group_at
	if state.prey.get(here, 0) <= 0:
		return
	var drifter: Dictionary = hunters.kinds.drifter
	var cell: Dictionary = hunters.kinds.first_cell
	state.prey[here] -= 1
	state.eaten_season[here] = state.season
	state.food += int(drifter.food)
	traces.leave(state, here, int(drifter.blood))
	report.append({"type": "eat", "at": here, "blood": state.blood[here], "left": state.prey[here]})
	if state.food >= int(cell.split_food) and state.group_size < int(cell.max):
		state.food -= int(cell.split_food)
		state.group_size += 1
		report.append({"type": "split", "size": state.group_size})


func _drift_fish(state: RunState, report: Array[Dictionary]) -> void:
	if not state.fish.is_empty():
		_step_fish(state, report)
		return
	for entry: Dictionary in board.data.get("wounded_fish", []):
		if _fish_due(state, entry):
			state.seen[entry.id] = state.season
			state.fish = {"id": entry.id, "step": -1}
			_step_fish(state, report)
			return


func _fish_due(state: RunState, entry: Dictionary) -> bool:
	if entry.has("enter"):
		return state.group_at == entry.enter and not state.seen.has(entry.id)
	if state.group_at == entry.after and not state.seen.has(entry.after):
		state.seen[entry.after] = state.season
	if not state.seen.has(entry.after):
		return false
	var since: int = state.season - state.seen[entry.after]
	return since >= int(entry.seasons) and (since - int(entry.seasons)) % int(entry.every) == 0


func _step_fish(state: RunState, report: Array[Dictionary]) -> void:
	var entry: Dictionary = {}
	for one: Dictionary in board.data.wounded_fish:
		if one.id == state.fish.id:
			entry = one
	var from_step: int = state.fish.step
	state.fish.step += 1
	var step: int = state.fish.step
	var last: bool = step == entry.path.size() - 1
	var at: String = entry.path[step]
	traces.leave(state, at, int(entry.last_blood if last else entry.blood))
	report.append({"type": "fish", "at": at, "from": entry.path[from_step] if from_step >= 0 else "",
		"last": last, "blood": state.blood[at]})
	if last:
		state.fish = {}
		state.seen["fish_at_" + at] = state.season


func _hunt(state: RunState, hunter: Dictionary, came_from: String, report: Array[Dictionary]) -> void:
	var from: String = hunter.at
	var mood: String = hunter.mood
	var walked := hunters.act(state, board, hunter)
	if not walked.is_empty() or hunter.mood != mood:
		report.append({"type": "hunter", "id": hunter.id, "from": from, "path": walked, "mood": hunter.mood})
	# Ăn hết con cá bị thương thì no tới hết đoạn này.
	if state.seen.get("fish_at_" + str(hunter.at), -1) == state.season:
		hunter.mood = "fed"
		hunter.rest = 99
		report.append({"type": "feast", "id": hunter.id, "at": hunter.at})
	elif hunter.at == state.group_at and hunter.mood != "fed":
		_attack(state, hunter, came_from, report)


func _attack(state: RunState, hunter: Dictionary, came_from: String, report: Array[Dictionary]) -> void:
	var lost := ceili(state.group_size / 2.0)
	state.group_size -= lost
	hunter.mood = "fed"
	hunter.rest = int(hunters.kinds[hunter.kind].fed_rest)
	var refuge := came_from
	if refuge == hunter.at or not state.hunter_in(refuge).is_empty():
		refuge = state.safe_at
	if refuge == hunter.at or not state.hunter_in(refuge).is_empty():
		refuge = board.data.start
	report.append({"type": "attack", "id": hunter.id, "at": hunter.at, "lost": lost,
		"left": state.group_size, "refuge": refuge})
	state.group_at = refuge
	if state.group_size <= 0:
		# Hồi 1 chưa tính là thua: nước trả lại đúng một con ở chỗ yên gần nhất.
		state.group_size = 1
		state.food = 0
		report.append({"type": "reborn", "at": refuge})


func _regrow(state: RunState) -> void:
	for id: String in state.eaten_season:
		var full := int(board.areas[id].prey)
		if state.prey[id] < full and state.season - state.eaten_season[id] >= int(hunters.kinds.drifter.regrow):
			state.prey[id] += 1
			state.eaten_season[id] = state.season
