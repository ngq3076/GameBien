class_name Kins
extends RefCounted
## Tiến hóa của từng nhóm. Sống ở đâu thì thành thân của nơi đó, sống kiểu nào thì lên phái của kiểu đó.
##
## Vi khuẩn sống đủ mùa ở nhà của một thân thì có thân, mỗi thân chỉ một nhóm theo. Rồi:
## Lướt bơi liền nhiều mùa thành Mũi Lao (lance_fin), chiêu Đột kích, đi hai ô trong một mùa.
## Trườn nhiều mùa đứng giữa máu thành Rễ Xương (bone_root), chiêu Rút xương, ô đang đứng sạch vết.
## Trườn nằm rình liền nhiều mùa trong nước sạch thành Hàm Cát (sand_maw), chiêu Giăng bẫy, ghìm bầy săn bơi vào.
## Vòm nằm yên nhiều mùa thành Mai Đá (stone_shell), chiêu Khép tổ, bịt ô đang đứng một mùa.
## Vòm nhiều mùa ở sát bầy săn thành Hoa Nọc (venom_bloom), chiêu Gieo nọc, thả vết mà bầy săn phải tránh.

const LANCE := "lance_fin"
const ROOT := "bone_root"
const MAW := "sand_maw"
const SHELL := "stone_shell"
const BLOOM := "venom_bloom"
## Việc phải làm để lên từng phái, trùng tên với mục đếm trong nhóm.
const DEEDS := {LANCE: "swims", ROOT: "in_blood", MAW: "lurk", SHELL: "still", BLOOM: "near"}

var rules: Dictionary = DataFiles.read("kins")


## Dùng được chiêu của phái này không: đúng phái, còn đầu đàn, và đã nghỉ đủ.
func ready(group: Dictionary, kin: String) -> bool:
	return group.kin == kin and group.leader != "" and group.tired == 0


func spend(group: Dictionary) -> void:
	# Mùa đang diễn ra không tính là nghỉ, nên cộng một
	group.tired = int(rules.rest) + 1


## Địa hình này là nhà của thân nào. Rỗng là không của ai.
func home_of(terrain: String) -> String:
	for body: String in rules.bodies:
		if terrain in rules.bodies[body].home:
			return body
	return ""


## Đã có nhóm khác mang thân này chưa.
func taken(state: RunState, body: String) -> bool:
	return state.groups.any(func(group: Dictionary) -> bool: return group.size > 0 and group.body == body)


## Còn mấy mùa nữa thì có thân này.
func body_left(group: Dictionary, body: String) -> int:
	return maxi(0, int(rules.bodies[body].seasons) - int(group.lived.get(body, 0)))


## Những phái mà thân này lên được. Chưa có thân thì rỗng.
func paths(group: Dictionary) -> Array[String]:
	var found: Array[String] = []
	if group.body != "":
		found.assign(rules.bodies[group.body].kins)
	return found


## Phái nhóm này sắp lên: việc nào xong rồi thì phái đó, chưa xong việc nào thì phái còn ít việc nhất.
func next_kin(group: Dictionary) -> String:
	if group.calling != "":
		return group.calling
	var best := ""
	for kin in paths(group):
		if best == "" or deed_left(group, kin) < deed_left(group, best):
			best = kin
	return best


## Việc của phái này còn phải làm thêm mấy mùa. Bỏ trống tên phái thì tính cho phái sắp lên.
func deed_left(group: Dictionary, kin: String = "") -> int:
	kin = kin if kin != "" else next_kin(group)
	if kin == "" or group.calling == kin:
		return 0
	return maxi(0, int(rules[kin][DEEDS[kin]]) - int(group[DEEDS[kin]]))


## Một con mồi cho nhóm này thêm mấy phần thức ăn. Ở đúng nhà thì ăn khỏe hơn.
func extra_food(group: Dictionary, terrain: String) -> int:
	return int(rules.home_food) if group.body != "" and home_of(terrain) == group.body else 0


## Ghi việc nhóm vừa làm trong mùa. Gọi lúc đã ăn xong mà máu chưa trôi. hunted là có bầy săn còn đói ở ô kề.
func watch(state: RunState, group: Dictionary, moved: bool, terrain: String, hunted: bool) -> void:
	if group.body == "":
		var body := home_of(terrain)
		if body != "" and not taken(state, body):
			group.lived[body] = int(group.lived.get(body, 0)) + 1
		return
	var bloody: bool = state.blood.get(group.at, 0) > 0
	group.swims = group.swims + 1 if moved else 0
	group.still = 0 if moved else group.still + 1
	group.lurk = 0 if moved or bloody or home_of(terrain) != group.body else group.lurk + 1
	group.in_blood += int(bloody)
	group.near += int(hunted)
	if group.calling == "":
		# Hai việc xong cùng lúc thì theo việc khó hơn, tức là phái ghi sau
		for kin in paths(group):
			if deed_left(group, kin) == 0:
				group.calling = kin


## Cuối mùa: bớt một mùa nghỉ, ai sống đủ thì có thân, ai làm đủ việc thì lên phái.
func settle(state: RunState, report: Array[Dictionary]) -> void:
	for i in state.groups.size():
		var group := state.groups[i]
		group.tired = maxi(0, group.tired - 1)
		if group.size <= 0 or group.kin != "":
			continue
		if group.body == "":
			for body: String in group.lived:
				if group.body == "" and body_left(group, body) == 0 and not taken(state, body):
					group.body = body
					report.append({"type": "body", "group": i, "body": body, "name": group.leader})
		elif group.leader != "" and group.size >= int(rules.kin_size) and group.calling != "":
			group.kin = group.calling
			report.append({"type": "kin", "group": i, "kin": group.kin, "name": group.leader})
