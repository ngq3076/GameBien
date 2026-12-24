class_name Kins
extends RefCounted
## Tiến hóa của từng nhóm. Sống ở đâu thì thành thân của nơi đó, sống kiểu nào thì lên phái của kiểu đó.
##
## Vi khuẩn sống đủ mùa ở nhà của một thân thì có thân, mỗi thân chỉ một nhóm theo. Rồi:
## Lướt bơi liền nhiều mùa thành Mũi Lao (lance_fin), chiêu Đột kích, đi hai ô trong một mùa.
## Trườn nhiều mùa đứng giữa máu thành Rễ Xương (bone_root), chiêu Rút xương, ô đang đứng sạch vết.
## Vòm nằm yên nhiều mùa thành Mai Đá (stone_shell), chiêu Khép tổ, bịt ô đang đứng một mùa.

const LANCE := "lance_fin"
const ROOT := "bone_root"
const SHELL := "stone_shell"
## Việc phải làm để lên từng phái, trùng tên với mục đếm trong nhóm.
const DEEDS := {LANCE: "swims", ROOT: "in_blood", SHELL: "still"}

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


## Phái mà thân này sẽ lên. Chưa có thân thì rỗng.
func next_kin(group: Dictionary) -> String:
	return rules.bodies[group.body].kin if group.body != "" else ""


## Còn phải làm việc của phái mình thêm mấy mùa.
func deed_left(group: Dictionary) -> int:
	var kin := next_kin(group)
	return maxi(0, int(rules[kin][DEEDS[kin]]) - int(group[DEEDS[kin]])) if kin != "" else 0


## Một con mồi cho nhóm này thêm mấy phần thức ăn. Ở đúng nhà thì ăn khỏe hơn.
func extra_food(group: Dictionary, terrain: String) -> int:
	return int(rules.home_food) if group.body != "" and home_of(terrain) == group.body else 0


## Ghi việc nhóm vừa làm trong mùa. Gọi lúc đã ăn xong mà máu chưa trôi.
func watch(state: RunState, group: Dictionary, moved: bool, terrain: String) -> void:
	if group.body == "":
		var body := home_of(terrain)
		if body != "" and not taken(state, body):
			group.lived[body] = int(group.lived.get(body, 0)) + 1
		return
	group.swims = group.swims + 1 if moved else 0
	group.still = 0 if moved else group.still + 1
	group.in_blood += int(state.blood.get(group.at, 0) > 0)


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
		elif group.leader != "" and group.size >= int(rules.kin_size) and deed_left(group) == 0:
			group.kin = next_kin(group)
			report.append({"type": "kin", "group": i, "kin": group.kin, "name": group.leader})
