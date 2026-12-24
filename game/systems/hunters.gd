class_name Hunters
extends RefCounted
## Kẻ săn đói đi theo vết. Nó không thấy người chơi, nó chỉ ngửi thấy máu.

var kinds: Dictionary


func _init() -> void:
	kinds = DataFiles.read("creatures")


func create(entry: Dictionary) -> Dictionary:
	return {"id": entry.id, "kind": entry.kind, "home": entry.home, "at": entry.home,
		"size": int(entry.size), "mood": "guard", "patience": 0, "rest": 0}


## Chỗ có máu đậm nhất trong tầm. Bằng nhau thì chọn chỗ gần hơn.
func scent(state: RunState, board: Board, hunter: Dictionary) -> String:
	var best := ""
	for area: String in state.blood:
		if board.is_locked(area):
			continue
		var far := board.distance(hunter.at, area)
		if far > int(kinds[hunter.kind].range):
			continue
		if best == "" or state.blood[area] > state.blood[best] \
				or (state.blood[area] == state.blood[best] and far < board.distance(hunter.at, best)):
			best = area
	return best


## Một mùa của một bầy. Trả về đường nó đã đi, rỗng là nằm yên.
func act(state: RunState, board: Board, hunter: Dictionary) -> Array[String]:
	if hunter.mood == "fed":
		hunter.rest -= 1
		if hunter.rest <= 0:
			hunter.mood = "return"
		return []
	var target := scent(state, board, hunter)
	if target != "":
		hunter.mood = "follow"
		hunter.patience = int(kinds[hunter.kind].search)
		return _walk(state, board, hunter, target)
	if hunter.at == hunter.home:
		hunter.mood = "guard"
		return []
	if hunter.patience > 0:
		hunter.patience -= 1
		hunter.mood = "search"
		return []
	hunter.mood = "return"
	return _walk(state, board, hunter, hunter.home)


func _walk(state: RunState, board: Board, hunter: Dictionary, target: String) -> Array[String]:
	var walked: Array[String] = []
	for step in board.path(hunter.at, target):
		if walked.size() >= int(kinds[hunter.kind].speed) or _taken(state, hunter, step) or step in state.sealed:
			break
		walked.append(step)
		hunter.at = step
		if state.group_in(step) >= 0:
			break
	return walked


func _taken(state: RunState, hunter: Dictionary, area: String) -> bool:
	var other := state.hunter_in(area)
	return not other.is_empty() and other.id != hunter.id
