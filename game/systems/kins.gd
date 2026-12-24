class_name Kins
extends RefCounted
## Hai phái đầu và chiêu của chúng. Nhóm vào phái nào là do việc nó đã làm, không ai chọn giúp.
##
## Mũi Lao (lance_fin): bơi liền nhiều mùa. Chiêu Đột kích, đi hai ô trong một mùa.
## Rễ Xương (bone_root): nhiều mùa đứng giữa máu. Chiêu Rút xương, ô đang đứng sạch vết.

const LANCE := "lance_fin"
const ROOT := "bone_root"

var rules: Dictionary = DataFiles.read("kins")


## Dùng được chiêu của phái này không: đúng phái, còn đầu đàn, và đã nghỉ đủ.
func ready(group: Dictionary, kin: String) -> bool:
	return group.kin == kin and group.leader != "" and group.tired == 0


func spend(group: Dictionary) -> void:
	# Mùa đang diễn ra không tính là nghỉ, nên cộng một
	group.tired = int(rules.rest) + 1


## Ghi việc nhóm vừa làm trong mùa. Gọi lúc đã ăn xong mà máu chưa trôi.
func watch(state: RunState, group: Dictionary, moved: bool) -> void:
	group.swims = group.swims + 1 if moved else 0
	group.in_blood += int(state.blood.get(group.at, 0) > 0)


## Cuối mùa: bớt một mùa nghỉ, và ai làm đủ việc thì vào phái.
func settle(state: RunState, report: Array[Dictionary]) -> void:
	for i in state.groups.size():
		var group := state.groups[i]
		group.tired = maxi(0, group.tired - 1)
		if group.size <= 0 or group.kin != "" or group.leader == "":
			continue
		if group.in_blood >= int(rules[ROOT].in_blood):
			group.kin = ROOT
		elif group.swims >= int(rules[LANCE].swims):
			group.kin = LANCE
		if group.kin != "":
			report.append({"type": "kin", "group": i, "kin": group.kin, "name": group.leader})
