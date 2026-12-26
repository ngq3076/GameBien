class_name Trips
extends RefCounted
## Ba chuyến nuôi, nối từ lúc thấy Kẻ Nuốt tới lúc ra Cửa Vực. Mỗi đòn của nó cần một thân đỡ, mỗi chuyến nuôi một thân.
##
## Chuyến nào cũng bắt đầu và kết thúc ở bảng đội (Roster). Thua trận thì nhóm nào thiếu con đi nuôi lại, vẫn theo thứ tự này.

const ORDER: Array[String] = ["dome", "glider", "crawler"]
## Bốn kiểu chỗ trên bảng: chưa nuôi, tới lượt, đã đủ, và thiếu con sau khi thua.
const EMPTY := "empty"
const DUE := "due"
const READY := "ready"
const SHORT := "short"

var _boss: Dictionary = DataFiles.read("boss")
var _gifts: Dictionary = DataFiles.read("attributes")


## Đội lúc vừa thấy Kẻ Nuốt: chưa có nhóm nào.
func begin(flock: int, name_seed: int) -> Roster:
	var roster := Roster.new()
	roster.flock = flock
	roster.name_seed = name_seed
	return roster


## Chuyến thứ mấy, đếm từ 1.
static func number(body: String) -> int:
	return ORDER.find(body) + 1


## Nhóm này cần mấy con mới ra trận được.
static func need(body: String) -> int:
	return int(DataFiles.read(level(body)).need)


## Đòn của Kẻ Nuốt mà thân này đỡ được.
static func blow(body: String) -> String:
	var boss := DataFiles.read("boss")
	return boss.moves.keys().filter(func(move: String) -> bool: return boss.orders[boss.moves[move].answer] == body)[0]


## File ghi mồi và bầy săn của chuyến này.
static func level(body: String) -> String:
	return "trip_" + body


func turn_for(body: String) -> Turn:
	return Turn.new("zone_1", level(body))


func kind_of(roster: Roster, body: String) -> String:
	var slot: Dictionary = roster.slots[body]
	if slot.kin == "":
		return DUE if next(roster) == body else EMPTY
	return READY if slot.size >= need(body) else SHORT


## Chỗ kế tiếp phải lo. Rỗng là đủ cả ba, ra trận được.
func next(roster: Roster) -> String:
	for body in ORDER:
		if roster.slots[body].kin == "" or roster.slots[body].size < need(body):
			return body
	return ""


func points(roster: Roster) -> int:
	return Reward.points(roster.flock)


## Cách chia sẵn: đi vòng Giáp, Sinh sản, Lý trí rồi quay lại, nên thứ nào cũng có trước khi có thứ gì được hai.
func split(many: int) -> Dictionary:
	var found := {}
	for key: String in _gifts.order:
		found[key] = 0
	for i in many:
		found[_gifts.order[i % _gifts.order.size()]] += 1
	return found


## Xếp đồ một lần cho cả ba chuyến.
func pack_bags(roster: Roster, gifts: Dictionary) -> void:
	for key: String in _gifts.order:
		roster.set(key, int(gifts.get(key, 0)))
	roster.packed = true


## Chuyến này đi với mấy con. Điểm Sinh sản rơi vào chuyến 1, rồi 2, rồi 3, rồi quay lại từ đầu.
func size_for(roster: Roster, body: String) -> int:
	if roster.slots[body].kin != "":
		return roster.slots[body].size
	return 1 + floori((roster.brood + ORDER.size() - number(body)) / float(ORDER.size()))


## Nhóm rời tổ. Con dẫn đầu chưa có tên cho tới lúc mọc thân. Nhóm đã có phái là đi nuôi lại: vẫn tên đó, phái đó.
func set_out(roster: Roster, body: String, turn: Turn) -> RunState:
	var gifts := {"size": size_for(roster, body), "armor": roster.armor, "recall": roster.recall, "named": roster.named,
		"leader": roster.given.get(body, Leaders.nobody())}
	var slot: Dictionary = roster.slots[body]
	if slot.kin != "":
		gifts.merge({"body": body, "kin": slot.kin, "aim": slot.kin, "leader": slot.leader}, true)
	return turn.start(gifts, roster.name_seed)


## Vừa mọc thân thì con dẫn đầu thành đầu đàn, và người chơi đặt tên cho nó. Mỗi nhóm chỉ hỏi một lần.
## Đang đợi con lên thay thì khoan, có đầu đàn rồi mới hỏi.
func asks_name(roster: Roster, body: String, state: RunState) -> bool:
	var group := state.groups[0]
	return not roster.given.has(body) and roster.slots[body].kin == "" and group.body != "" and group.kin == "" and group.leader != ""


func christen(roster: Roster, body: String, state: RunState, chosen: String) -> void:
	roster.given[body] = chosen
	state.groups[0].leader = chosen
	for named: Array[String] in [roster.named, state.named]:
		if not chosen in named:
			named.append(chosen)


## Lùi về trước lúc đặt tên thì nó vẫn là con đó, vẫn mang tên đó.
func recognise(roster: Roster, body: String, state: RunState) -> void:
	if roster.given.has(body) and state.groups[0].leader == Leaders.nobody():
		christen(roster, body, state, roster.given[body])


## Tên mà đầu đàn của các nhóm khác đang mang.
func taken(roster: Roster, body: String) -> Array[String]:
	var found: Array[String] = []
	for other in ORDER:
		if other != body and roster.slots[other].leader != "":
			found.append(roster.slots[other].leader)
	return found


## Nhóm về tới tổ: vào chỗ của nó trên bảng, và trả lại những gì còn dùng được.
func bring_home(roster: Roster, body: String, state: RunState) -> void:
	var group := state.groups[0]
	roster.slots[body] = {"kin": group.kin, "leader": group.leader, "size": group.size}
	roster.armor = state.armor
	roster.recall = state.recall
	roster.named = state.named.duplicate()


## Nhận những nhóm nuôi từ bản 5.1. Chỉ nhóm đã có phái mới có chỗ, và hai nhóm cùng thân thì giữ nhóm đông hơn.
func adopt(roster: Roster, groups: Array, named: Array) -> void:
	roster.named.assign(named)
	for group: Dictionary in groups:
		if group.kin == "" or group.size <= roster.slots[group.body].size:
			continue
		var leader: String = group.leader
		if leader == "":
			leader = Leaders.new().choose_name(roster.named, roster.name_seed, "grown")
			roster.named.append(leader)
		roster.slots[group.body] = {"kin": group.kin, "leader": leader, "size": int(group.size)}


## Ai ra trận, theo thứ tự chuyến. Cửa Vực hẹp nên mỗi nhóm chỉ chừng ấy con vào được, phần còn lại ở nhà.
## Chỗ chưa nuôi thì phái rỗng, không có con nào.
func crew(roster: Roster) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for body in ORDER:
		var slot: Dictionary = roster.slots[body]
		var many := mini(slot.size, int(_boss.row_most))
		found.append({"body": body, "name": slot.leader, "kin": slot.kin, "size": many, "home": slot.size - many})
	return found


## Thua trận: left là số con chạy thoát của từng nhóm. Nhóm nào cũng còn ít nhất một con, giữ tên và phái.
func after_battle(roster: Roster, left: Dictionary) -> void:
	for one in crew(roster):
		roster.slots[one.body].size = maxi(1, int(left[one.body])) + int(one.home)
