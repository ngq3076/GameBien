class_name Kins
extends RefCounted
## Tiến hóa của từng nhóm. Sống ở đâu thì thành thân của nơi đó, sống kiểu nào thì lên phái của kiểu đó.
##
## Vi khuẩn sống đủ mùa ở nhà của một thân thì có thân. Mỗi chuyến nuôi đúng một thân. Có thân rồi thì người chơi
## chọn ngả (aim, xem choose), và phải làm đủ việc của ngả đó mới lên phái:
## Lướt bơi liền nhiều mùa thành Mũi Lao (lance_fin), chiêu Đột kích, đi hai ô trong một mùa.
## Trườn nhiều mùa đứng giữa máu thành Rễ Xương (bone_root), chiêu Rút xương, ô đang đứng sạch vết.
## Trườn nằm yên liền nhiều mùa ở cát hoặc hang thành Hàm Cát (sand_maw), chiêu Giăng bẫy, ghìm bầy săn bơi vào.
## Vòm nằm yên liền nhiều mùa ở rạn hoặc rừng tảo thành Mai Đá (stone_shell), chiêu Khép tổ, bịt ô đang đứng một mùa.
## Vòm nhiều mùa ở sát bầy săn, nó ngủ cũng được, thành Hoa Nọc (venom_bloom), chiêu Gieo nọc, thả vết mà bầy phải tránh.

const LANCE := "lance_fin"
const ROOT := "bone_root"
const MAW := "sand_maw"
const SHELL := "stone_shell"
const BLOOM := "venom_bloom"
## Việc phải làm để lên từng phái, trùng tên với mục đếm trong nhóm.
const DEEDS := {LANCE: "swims", ROOT: "in_blood", MAW: "lurk", SHELL: "still", BLOOM: "near"}
## Mọi thứ watch() ghi vào nhóm.
const TALLY: Array[String] = ["lived", "swims", "in_blood", "still", "lurk", "near", "done"]
## Điều watch() báo về, ngoài tên phái.
const BODY := "body"
const BROKEN := "broken"

## Chuyến nuôi thêm chỉ nuôi đúng dạng này. Rỗng là được chọn.
var only: String = ""
var rules: Dictionary = DataFiles.read("kins")


## Dùng được chiêu của phái này không: đúng phái, còn đầu đàn, và đã nghỉ đủ.
func ready(group: Dictionary, kin: String) -> bool:
	return group.kin == kin and group.leader != "" and group.tired == 0


func spend(group: Dictionary) -> void:
	# Mùa đang diễn ra không tính là nghỉ, nên cộng một
	group.tired = int(rules.rest) + 1
	group.used += 1


## Thân này còn được nhắm tới dạng nào trước.
func first_path(body: String) -> String:
	return only if only in rules.bodies[body].kins else str(rules.bodies[body].kins[0])


## Địa hình này là nhà của thân nào. Rỗng là không của ai.
func home_of(terrain: String) -> String:
	for body: String in rules.bodies:
		if terrain in rules.bodies[body].home:
			return body
	return ""


## Còn mấy mùa nữa thì có thân này.
func body_left(group: Dictionary, body: String) -> int:
	var left := 0
	for kind: String in rules.bodies[body].home:
		left += maxi(0, int(rules.bodies[body].seasons) - int(group.lived.get(kind, 0)))
	return left


## Những vùng sống mà nhóm này chưa ở đủ mùa để mọc thân, theo tên địa hình.
func homes_left(group: Dictionary, body: String) -> Array[String]:
	var found: Array[String] = []
	for kind: String in rules.bodies[body].home:
		if int(group.lived.get(kind, 0)) < int(rules.bodies[body].seasons):
			found.append(kind)
	return found


## Những phái mà thân này lên được. Chưa có thân thì rỗng. Chuyến nuôi thêm thì chỉ còn đúng dạng đang thiếu.
func paths(group: Dictionary) -> Array[String]:
	var found: Array[String] = []
	if group.body != "":
		found.assign(rules.bodies[group.body].kins)
	if only in found:
		found.assign([only])
	return found


## Chọn ngả cho một nhóm vừa mọc thân. Đổi được tới lúc lên phái. Trả về có chọn được không.
func choose(group: Dictionary, kin: String) -> bool:
	if group.kin != "" or not kin in paths(group):
		return false
	group.aim = kin
	return true


## Phái nhóm này đang nhắm tới. Chưa chọn ngả thì là phái còn ít việc nhất.
func next_kin(group: Dictionary) -> String:
	if group.aim != "":
		return group.aim
	var best := ""
	for kin in paths(group):
		if best == "" or deed_left(group, kin) < deed_left(group, best):
			best = kin
	return best


## Việc của phái này còn phải làm thêm mấy mùa. Bỏ trống tên phái thì tính cho phái đang nhắm tới.
func deed_left(group: Dictionary, kin: String = "") -> int:
	kin = kin if kin != "" else next_kin(group)
	if kin == "" or kin in group.done:
		return 0
	return maxi(0, deed_all(kin) - int(group[DEEDS[kin]]))


## Việc của phái này gồm mấy mùa.
func deed_all(kin: String) -> int:
	return int(rules[kin][DEEDS[kin]])


## Một con mồi cho nhóm này thêm mấy phần thức ăn. Ở đúng nhà thì ăn khỏe hơn.
func extra_food(group: Dictionary, terrain: String) -> int:
	return int(rules.home_food) if group.body != "" and home_of(terrain) == group.body else 0


## Ghi việc nhóm vừa làm trong mùa. Gọi lúc đã ăn xong mà máu chưa trôi. beside là có bầy săn ở sát bên,
## goal là thân mà chuyến này nuôi. Trả về điều người chơi cần thấy: BODY là sống đúng nhà, tên phái là đúng việc của ngả
## đang theo, BROKEN là việc phải làm liền mà vừa đứt quãng, rỗng là không có gì.
func watch(state: RunState, group: Dictionary, moved: bool, terrain: String, beside: bool, goal: String) -> String:
	if group.body == "":
		if home_of(terrain) != goal:
			return ""
		var had := int(group.lived.get(terrain, 0))
		group.lived[terrain] = had + 1
		return BODY if had < int(rules.bodies[goal].seasons) else ""
	var before := deed_left(group, group.aim) if group.aim != "" else 0
	var bloody: bool = state.blood.get(group.at, 0) > 0
	group.swims = group.swims + 1 if moved else 0
	group.still = 0 if moved or home_of(terrain) != group.body else group.still + 1
	group.lurk = 0 if moved or home_of(terrain) != group.body else group.lurk + 1
	group.in_blood += int(bloody)
	group.near += int(beside)
	for kin in paths(group):
		# Việc đã xong thì không mất nữa, dù sau đó đứt quãng
		if deed_left(group, kin) == 0 and not kin in group.done:
			group.done.append(kin)
	var after := deed_left(group, group.aim) if group.aim != "" else 0
	return "" if after == before else (str(group.aim) if after < before else BROKEN)


## Cuối mùa: bớt một mùa nghỉ, ai sống đủ thì có thân, ai làm đủ việc của ngả đã chọn thì lên phái.
func settle(state: RunState, report: Array[Dictionary]) -> void:
	for i in state.groups.size():
		var group := state.groups[i]
		group.tired = maxi(0, group.tired - 1)
		if group.size <= 0 or group.kin != "":
			continue
		if group.body == "":
			for kind: String in group.lived:
				var body := home_of(kind)
				if group.body == "" and body_left(group, body) == 0:
					group.body = body
					report.append({"type": "body", "group": i, "body": body, "name": group.leader})
		elif group.leader != "" and group.aim != "" and deed_left(group) == 0:
			group.kin = group.aim
			report.append({"type": "kin", "group": i, "kin": group.kin, "name": group.leader})
