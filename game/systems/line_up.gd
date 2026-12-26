class_name LineUp
extends RefCounted
## Thế đang xếp trước trận: ba hàng, kho quân, và chỗ đang chọn. Màn hình chỉ việc bấm vào đây rồi vẽ lại.
##
## Một luật duy nhất (D-091): chọn một hàng và một quân thì quân vào hàng, chọn hai hàng thì đổi chỗ. Quân đang đứng ở
## hàng khác thì cũng là đổi chỗ, nên không bao giờ nhân đôi. Bài học chỉ gợi ý qua hint(), không khóa cú bấm nào.

const PICKED := "picked"
const DROPPED := "dropped"
const TRADED := "traded"
const ENTERED := "entered"
const SHORT := "short"

## Ba nhóm theo chỗ đứng: {body, name, kin, size, home}.
var crew: Array[Dictionary] = []
## Đủ năm dạng: {body, kin, name, size}, chưa nuôi thì size là 0. Rỗng là đội mượn của buổi tập, chỉ đổi chỗ được.
var stock: Array[Dictionary] = []
## Hàng đang chọn, -1 là chưa.
var row: int = -1
## Dạng đang chọn ở kho, rỗng là chưa.
var kin: String = ""
## Hai hàng vừa đổi chỗ.
var moved: Array[int] = []
var cover := Cover.new()
var _trips: Trips


func _init(trips: Trips, roster: Roster = null) -> void:
	_trips = trips
	if roster != null:
		stock = trips.all_kins(roster)
		crew = trips.crew(roster)


func press_row(at: int) -> String:
	if kin != "":
		return _put(at, kin)
	if row < 0:
		row = at
		return PICKED
	return _trade(row, at)


func press_kin(one: String) -> String:
	if not can_fight(one):
		return SHORT
	if row >= 0:
		return _put(row, one)
	if kin == one:
		return _clear(DROPPED)
	kin = one
	return PICKED


func can_fight(one: String) -> bool:
	return stock.any(func(other: Dictionary) -> bool: return other.kin == one and other.size >= Trips.need(other.body))


## Dạng này đang đứng hàng nào, -1 là không ra trận.
func place(one: String) -> int:
	return crew.find_custom(func(other: Dictionary) -> bool: return other.kin == one)


func _put(at: int, one: String) -> String:
	var here := place(one)
	if here >= 0:
		return _trade(here, at)
	crew[at] = _trips.fighter(stock[stock.find_custom(func(other: Dictionary) -> bool: return other.kin == one)])
	return _clear(ENTERED)


func _trade(a: int, b: int) -> String:
	if a == b:
		return _clear(DROPPED)
	var kept := crew[a]
	crew[a] = crew[b]
	crew[b] = kept
	moved = [a, b]
	return _clear(TRADED)


func _clear(what: String) -> String:
	row = -1
	kin = ""
	return what


## Xếp giúp: chọn ba nhóm và chỗ đứng chặn được nhiều nhất trong hình này. Ngang nhau thì lấy đội đông hơn.
func help(shape: String) -> void:
	_clear(DROPPED)
	var able: Array[Dictionary] = crew.duplicate()
	for one in stock:
		if can_fight(one.kin) and place(one.kin) < 0:
			able.append(_trips.fighter(one))
	var best := cover.best_places(shape, crew)
	var most := cover.worth(shape, best)
	for a in able.size():
		for b in range(a + 1, able.size()):
			for c in range(b + 1, able.size()):
				var line := cover.best_places(shape, [able[a], able[b], able[c]] as Array[Dictionary])
				var got := cover.worth(shape, line)
				if got > most + 0.001 or (got > most - 0.001 and heads(line) > heads(best)):
					most = got
					best = line
	crew = best


static func heads(line: Array[Dictionary]) -> int:
	return line.reduce(func(sum: int, one: Dictionary) -> int: return sum + int(one.size), 0)


## Lời khuyên kế tiếp của bài học: {move, row, kin}, dạng này nên vào hàng này để đỡ đòn này. Rỗng là không còn gì để nhắc.
func hint(shape: String) -> Dictionary:
	var kept: Array[int] = []
	for move in cover.moves():
		var body := cover.right_body(move)
		var spots: Array = range(crew.size()).filter(func(at: int) -> bool: return is_zero_approx(cover.distance(shape, move, at)))
		var here := spots.filter(func(at: int) -> bool: return crew[at].body == body)
		if not here.is_empty():
			kept.append(here[0])
			continue
		var from := crew.find_custom(func(one: Dictionary) -> bool: return one.body == body)
		spots = spots.filter(func(at: int) -> bool: return not at in kept)
		if from >= 0 and not from in kept and not spots.is_empty():
			return {"move": move, "row": spots[0], "kin": crew[from].kin}
	return {}
