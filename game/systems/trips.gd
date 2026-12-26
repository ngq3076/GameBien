class_name Trips
extends RefCounted
## Ba chuyến nuôi, nối từ lúc thấy Kẻ Nuốt tới lúc ra Cửa Vực. Mỗi đòn của nó cần một thân đỡ, mỗi chuyến nuôi một thân.
##
## Chuyến nào cũng bắt đầu và kết thúc ở bảng đội (Roster). Đủ ba nhóm rồi thì nuôi thêm được dạng còn lại của mỗi thân.
## Thua trận mà ở tổ vẫn còn đủ ba nhóm thì đánh lại ngay, không đủ thì nhóm nào thiếu con đi nuôi lại, vẫn theo thứ tự này.

const ORDER: Array[String] = ["dome", "glider", "crawler"]
## Bốn kiểu chỗ trên bảng: chưa nuôi, tới lượt, đã đủ, và thiếu con sau khi thua.
const EMPTY := "empty"
const DUE := "due"
const READY := "ready"
const SHORT := "short"

var _boss: Dictionary = DataFiles.read("boss")
var _gifts: Dictionary = DataFiles.read("attributes")
var _kins: Dictionary = DataFiles.read("kins")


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


## Chỗ kế tiếp phải lo. Rỗng là có đủ nhóm để ra trận.
func next(roster: Roster) -> String:
	if roster.want != "":
		return body_of(roster.want)
	if fit(roster).size() >= int(_boss.rows):
		return ""
	for body in ORDER:
		if not fit(roster).any(func(one: Dictionary) -> bool: return one.body == body):
			return body
	return ""


func body_of(kin: String) -> String:
	for body in ORDER:
		if kin in _kins.bodies[body].kins:
			return body
	return ""


## Mọi nhóm đang có ở tổ, theo thứ tự chuyến, dạng nuôi thêm đứng ngay sau: {body, kin, name, size}.
func stock(roster: Roster) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for body in ORDER:
		for slot: Dictionary in [roster.slots[body], roster.spare.get(body, {"kin": ""})]:
			if slot.kin != "":
				found.append({"body": body, "kin": slot.kin, "name": slot.leader, "size": int(slot.size)})
	return found


## Đủ năm dạng cho kho đội hình, dạng chưa nuôi thì 0 con.
func all_kins(roster: Roster) -> Array[Dictionary]:
	var have := stock(roster)
	var found: Array[Dictionary] = []
	for body in ORDER:
		for kin: String in _kins.bodies[body].kins:
			var at := have.find_custom(func(one: Dictionary) -> bool: return one.kin == kin)
			found.append(have[at] if at >= 0 else {"body": body, "kin": kin, "name": "", "size": 0})
	return found


## Những nhóm đủ con để ra trận.
func fit(roster: Roster) -> Array[Dictionary]:
	return stock(roster).filter(func(one: Dictionary) -> bool: return one.size >= need(one.body))


## Những dạng còn nuôi thêm được: chưa có, hay có mà thiếu con. Chỉ mở khi đã đủ nhóm ra trận.
func open_kins(roster: Roster) -> Array[String]:
	var found: Array[String] = []
	if next(roster) != "":
		return found
	var full := fit(roster).map(func(one: Dictionary) -> String: return one.kin)
	for body in ORDER:
		for kin: String in _kins.bodies[body].kins:
			if not kin in full:
				found.append(kin)
	return found


## Đi nuôi thêm một dạng, hay nuôi lại một nhóm thiếu con. Nhóm đang đứng ở chỗ đó thì nhường chỗ, nằm chờ ở tổ.
func seek(roster: Roster, kin: String) -> bool:
	if not kin in open_kins(roster):
		return false
	roster.want = kin
	var body := body_of(kin)
	if roster.slots[body].kin != kin:
		_trade(roster, body)
	return true


## Bỏ chuyến nuôi thêm giữa chừng. Dạng chưa nuôi xong thì trả lại chỗ cho nhóm cũ.
func give_up(roster: Roster) -> void:
	var body := body_of(roster.want)
	roster.want = ""
	if body != "" and roster.slots[body].kin == "" and roster.spare.has(body):
		_trade(roster, body)


## Nhóm ở chỗ chính và nhóm nằm chờ đổi chỗ cho nhau, tên người chơi đã đặt đi theo nhóm.
func _trade(roster: Roster, body: String) -> void:
	var out: Dictionary = roster.slots[body].duplicate()
	if roster.given.has(body):
		out.given = roster.given[body]
	var back: Dictionary = roster.spare.get(body, {"kin": "", "leader": "", "size": 0})
	roster.given.erase(body)
	if back.has("given"):
		roster.given[body] = back.given
	roster.slots[body] = {"kin": back.kin, "leader": back.leader, "size": back.size}
	roster.spare.erase(body)
	if out.kin != "":
		roster.spare[body] = out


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
	for one in stock(roster):
		if (one.body != body or one.kin != roster.slots[body].kin) and one.name != "":
			found.append(one.name)
	return found


## Nhóm về tới tổ: vào chỗ của nó trên bảng, và trả lại những gì còn dùng được.
func bring_home(roster: Roster, body: String, state: RunState) -> void:
	var group := state.groups[0]
	roster.slots[body] = {"kin": group.kin, "leader": group.leader, "size": group.size}
	roster.want = ""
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


## Nhóm này ra trận: Cửa Vực hẹp nên chỉ chừng ấy con vào được, phần còn lại giữ tổ.
func fighter(one: Dictionary) -> Dictionary:
	var many := mini(one.size, int(_boss.row_most))
	return {"body": one.body, "kin": one.kin, "name": one.name, "size": many, "home": one.size - many}


## Chỗ chưa có nhóm nào, chỉ gặp ở buổi tập ngắn.
static func nobody(body: String) -> Dictionary:
	return {"body": body, "kin": "", "name": "", "size": 0, "home": 0}


## Ba nhóm ra trận. wanted là ba dạng theo chỗ đứng, nhóm nào không còn đủ con thì nhóm khác thay vào: cùng thân trước,
## rồi thân chưa có mặt, rồi nhóm đông hơn.
func crew(roster: Roster, wanted: Array = []) -> Array[Dictionary]:
	var left := fit(roster)
	var found: Array[Dictionary] = []
	for i in int(_boss.rows):
		var kin: String = wanted[i] if i < wanted.size() else ""
		var at := left.find_custom(func(one: Dictionary) -> bool: return one.kin == kin)
		found.append(fighter(left.pop_at(at)) if at >= 0 else {})
	for i in found.size():
		if not found[i].is_empty() or left.is_empty():
			continue
		var body := body_of(wanted[i]) if i < wanted.size() else ORDER[i]
		var here := found.map(func(one: Dictionary) -> String: return one.get("body", ""))
		left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _fits(a, body, here) > _fits(b, body, here))
		found[i] = fighter(left.pop_front())
	return found.filter(func(one: Dictionary) -> bool: return not one.is_empty())


func _fits(one: Dictionary, body: String, here: Array) -> int:
	return (1000 if one.body == body else 0) + (100 if not one.body in here else 0) + int(one.size)


## Đội của buổi tập ngắn: mỗi thân một chỗ, thân chưa nuôi thì để trống. Vừa nuôi xong nên chưa cần đủ con.
func class_of(roster: Roster) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for body in ORDER:
		var slot: Dictionary = roster.slots[body]
		found.append(nobody(body) if slot.kin == "" else fighter({"body": body, "kin": slot.kin, "name": slot.leader, "size": slot.size}))
	return found


## Thua trận: left là số con chạy thoát của từng dạng đã ra trận. Nhóm nào cũng còn ít nhất một con, giữ tên và dạng.
## Kẻ giữ tổ không bị cắn, và con dư của chính nhóm đó bù vào chỗ đã mất.
func after_battle(roster: Roster, left: Dictionary) -> void:
	for body in ORDER:
		for slot: Dictionary in [roster.slots[body], roster.spare.get(body, {"kin": ""})]:
			if left.has(slot.kin):
				slot.size = maxi(1, int(left[slot.kin])) + maxi(0, int(slot.size) - int(_boss.row_most))
