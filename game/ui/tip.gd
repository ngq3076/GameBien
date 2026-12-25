class_name Tip
extends RefCounted
## Nút Gợi ý: hỏi Planner nước nên đi, giữ câu trả lời, và nói vì sao nên đi như vậy.
##
## Đi đúng gợi ý thì các mùa sau dùng tiếp đường cũ, khỏi tính lại.

## Người chơi đang muốn xem gợi ý cho mùa này.
var wanted: bool = false
var _planner := Planner.new()
var _plan: Array[Dictionary] = []
var _asked: bool = false
var _state: RunState
var _turn: Turn


func ask(turn: Turn, state: RunState) -> void:
	wanted = true
	_turn = turn
	_state = state
	if _plan.is_empty() and not _asked:
		_asked = true
		_planner.ask(turn, state)


## Gọi mỗi khung hình. Trả về true đúng lúc vừa tính xong.
func think() -> bool:
	if _planner.done or not _planner.work(10):
		return false
	_plan = _planner.steps
	return true


func thinking() -> bool:
	return wanted and not _planner.done


## Đã tính xong mà không có đường nào về tổ mà không bị cắn.
func hopeless() -> bool:
	return wanted and _asked and _planner.done and _plan.is_empty()


## Lệnh nên đặt cho mùa này. Rỗng là chưa có.
func orders() -> Dictionary:
	return _plan[0] if wanted and not _plan.is_empty() else {}


## Gọi khi một mùa vừa trôi qua với các lệnh này.
func played(done: Dictionary) -> void:
	wanted = false
	_asked = false
	_planner.done = true
	if not _plan.is_empty() and _plan[0] == done:
		_plan.pop_front()
	else:
		_plan.clear()


func forget() -> void:
	played({})
	_plan.clear()


## Khóa của câu giải thích trong nhóm "tip" của text_vi.json.
func reason(index: int) -> String:
	var pick: String = orders()[index]
	var here: String = _state.groups[index].at
	var nest: String = _turn.board.data.nest
	if pick == nest:
		return "in"
	if Turn.SKILLS.has(pick):
		return pick
	if _turn.dash_via(_state, index, pick) != "":
		return "dash"
	if int(_state.prey.get(pick, 0)) > 0:
		return "lure" if _state.fish.is_empty() and _pulls() else "eat"
	if pick == here:
		return "form_wait" if _changing(index) else "wait"
	if _turn.board.is_growing() and not _turn.fit(_state.groups[index]):
		return "form_swim" if _state.groups[index].body == "glider" and _state.groups[index].kin == "" else "roam"
	return "go" if _turn.board.distance(pick, nest) < _turn.board.distance(here, nest) else "back"


## Đứng yên ở đây là để tiến hóa: vi khuẩn đang ở nhà của một thân, Vòm đang nằm yên, Trườn đang đứng giữa máu hay đang rình ở nhà.
func _changing(index: int) -> bool:
	var group := _state.groups[index]
	if not _turn.board.is_growing() or group.kin != "":
		return false
	if group.body == "":
		var home := _turn.kins.home_of(_turn.board.areas[group.at].terrain)
		return home != "" and not _turn.kins.taken(_state, home)
	if group.calling != "":
		return false
	return group.body == "dome" or (group.body == "crawler" and (int(_state.blood.get(group.at, 0)) > 0
			or _turn.kins.home_of(_turn.board.areas[group.at].terrain) == "crawler"))


## Trong ba mùa tới có bầy nào đang chắn khe mà bỏ đi không.
func _pulls() -> bool:
	var later := _state.copy()
	for i in mini(3, _plan.size()):
		_turn.play_all(later, _plan[i])
		for k in later.hunters.size():
			if _state.hunters[k].mood == "guard" and later.hunters[k].mood == "follow":
				return true
	return false
