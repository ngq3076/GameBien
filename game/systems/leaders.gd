class_name Leaders
extends RefCounted
## Đầu đàn của từng nhóm: tên, cái chết, và con kế thừa.
##
## Tên đến từ chuyện đã xảy ra với con đó, bảng tên ở names.json.

var rules: Dictionary = DataFiles.read("leaders")
var names: Dictionary = DataFiles.read("names")


## Đặt cho nhóm một đầu đàn. why là chuyện khiến nó có tên: wave, alone, blood, grown.
func crown(state: RunState, index: int, why: String) -> String:
	var left: Array = names[why].filter(func(name_: String) -> bool: return not name_ in state.named)
	if left.is_empty():
		for key: String in ["grown", "alone", "blood", "wave"]:
			left += names[key].filter(func(name_: String) -> bool: return not name_ in state.named)
	var chosen: String = left[absi(hash([state.name_seed, state.named.size()])) % left.size()]
	state.named.append(chosen)
	state.groups[index].leader = chosen
	state.groups[index].heir = 0
	return chosen


## Đầu đàn cũ quay lại dẫn nhóm. Nhóm khác lỡ mang trùng tên thì hai nhóm đổi tên cho nhau.
func bring_back(state: RunState, index: int, name_: String) -> void:
	for group in state.groups:
		if group.leader == name_:
			group.leader = state.groups[index].leader
	state.groups[index].leader = name_
	if not name_ in state.named:
		state.named.append(name_)


## Nhóm đông thì những con khác che được đầu đàn. Ít con quá thì nó bị bắt trước.
func shielded(size: int) -> bool:
	return size >= int(rules.shield)


## Đầu đàn chết. Còn con nào thì vài mùa nữa sẽ có con lên thay.
func fall(state: RunState, index: int, at: String) -> String:
	var group := state.groups[index]
	var gone: String = group.leader
	if gone == "":
		return ""
	state.fallen.append({"name": gone, "group": index, "at": at, "season": state.season})
	group.leader = ""
	# Mùa đang diễn ra không tính, nên cộng một
	group.heir = int(rules.heir_seasons) + 1 if group.size > 0 else 0
	return gone


## Cuối mùa: nhóm nào đợi đủ thì có đầu đàn mới.
func grow(state: RunState, report: Array[Dictionary]) -> void:
	for i in state.groups.size():
		var group := state.groups[i]
		if group.heir <= 0 or group.size <= 0:
			continue
		group.heir -= 1
		if group.heir == 0:
			var why := "grown"
			if int(state.blood.get(group.at, 0)) > 0:
				why = "blood"
			elif group.size == 1:
				why = "alone"
			report.append({"type": "heir", "group": i, "name": crown(state, i, why), "why": why})
