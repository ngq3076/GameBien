class_name Food
extends RefCounted
## Mồi trong chuyến nuôi (D-090). Biển đếm nhóm còn thiếu bao nhiêu, ngoài kia còn bao nhiêu, thiếu thì mới sinh thêm.
##
## Mồi mọc ở ô ngẫu nhiên trong các ô đủ điều kiện, nhưng cùng một ván, cùng một mùa thì luôn ra cùng một ô.
## Nhờ vậy xem trước nói sao thì xảy ra vậy, và lùi một mùa cũng không đổi.
## Chặng một và thế cờ không dùng luật này: mồi ở đó đặt sẵn, vì lời dẫn và lời giải dựa vào đó.

var board: Board
var kins: Kins
var _cell: Dictionary
var _rules: Dictionary


func _init(board_: Board, kins_: Kins, cell: Dictionary) -> void:
	board = board_
	kins = kins_
	_cell = cell
	_rules = board.data.get("food", {})


## Còn phải ăn bao nhiêu phần nữa mới đủ con. Chưa lên dạng thì luôn chừa lại một ít, vì Rễ Xương cần máu.
func wanted(state: RunState) -> int:
	var group := state.groups[0]
	var short := maxi(0, (int(_cell.max) - int(group.size)) * int(_cell.split_food) - int(group.food))
	return maxi(short, int(_rules.keep) if group.kin == "" else 0)


## Đầu chuyến: mỗi loại đất nhà chắc chắn có một con, còn lại rơi đâu thì rơi, dư vài con để có đường mà chọn.
func scatter(state: RunState) -> void:
	for id in state.prey:
		state.prey[id] = 0
	var many := wanted(state) + int(_rules.spare)
	var kinds: Array = kins.rules.bodies[board.data.body].home
	for i in many:
		var spots := _fertile(state, true) if i < kinds.size() else _fertile(state, false)
		if i < kinds.size():
			spots.assign(spots.filter(func(id: String) -> bool: return board.areas[id].terrain == kinds[i]))
		_drop(state, spots, i)


## Cuối mỗi mùa: ngoài kia không đủ cho nhóm lớn thì mọc thêm một con. Nhà hết mồi thì mọc ở nhà trước.
func grow(state: RunState) -> void:
	if state.prey.values().reduce(func(sum: int, one: int) -> int: return sum + one, 0) >= wanted(state):
		return
	var bare := not state.prey.keys().any(func(id: String) -> bool: return state.prey[id] > 0 and _home(id) == board.data.body)
	var spots := _fertile(state, bare)
	_drop(state, spots if not spots.is_empty() else _fertile(state, false), 0)


func _drop(state: RunState, spots: Array[String], extra: int) -> void:
	if not spots.is_empty():
		var id := spots[_dice(state, extra) % spots.size()]
		state.prey[id] = state.prey.get(id, 0) + 1


## Ô mồi mọc được: vùng sống của một thân, chưa đầy, đàn không đứng đó, không có Bầy Mút, không có nọc.
func _fertile(state: RunState, own: bool) -> Array[String]:
	var found: Array[String] = []
	for id: String in board.areas:
		var home := _home(id)
		if home == "" or own and home != board.data.body or state.prey.get(id, 0) >= int(_rules.pile) or state.group_in(id) >= 0:
			continue
		if state.hunter_in(id).is_empty() and state.venom.get(id, 0) == 0:
			found.append(id)
	return found


func _home(id: String) -> String:
	return kins.home_of(board.areas[id].terrain)


## Xúc xắc chỉ hỏi ván nào, mùa mấy, con thứ mấy. Mô hình map tối giản (tools/mo_hinh_map/luat.js) tung y như vậy.
static func _dice(state: RunState, extra: int) -> int:
	var n := posmod(state.name_seed, 99991) * 131 + state.season * 31 + extra * 7 + 1
	for i in 3:
		n = (n * 48271 + 11) % 2147483647
	return n >> 8
