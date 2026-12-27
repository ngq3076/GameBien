class_name Leaders
extends RefCounted
## Đầu đàn của từng nhóm: tên, cái chết, và con kế thừa.
##
## Tên đến từ chuyện đã xảy ra với con đó, bảng tên ở names.json.

## Tên dài nhất, để không tràn khỏi bảng và nhãn trên biển.
const LONGEST := 12
const IDEAS := 3

var rules: Dictionary = DataFiles.read("leaders")
var names: Dictionary = DataFiles.read("names")


## Đặt cho nhóm một đầu đàn. why là chuyện khiến nó có tên: wave, alone, blood, grown.
func crown(state: RunState, index: int, why: String) -> String:
	var chosen := choose_name(state.named, state.name_seed, why)
	state.named.append(chosen)
	state.groups[index].leader = chosen
	state.groups[index].heir = 0
	return chosen


## Gọi con dẫn nhóm lúc chưa ai đặt tên cho nó.
static func nobody() -> String:
	return DataFiles.read("names").nobody


## Ván lưu lúc chơi bằng tiếng khác thì con dẫn nhóm mang chữ của tiếng đó, vẫn phải nhận ra là chưa có tên.
static func unnamed(leader: String) -> bool:
	return leader in DataFiles.in_every_tongue("names", "nobody")


## Tên người chơi gõ, sửa cho gọn: bỏ dấu cách thừa và những dấu mà câu chữ trong game dùng để ghép tên. Rỗng là chưa đặt được.
static func tidy(typed: String) -> String:
	var kept := ""
	for letter in typed:
		if letter.unicode_at(0) < 32 or letter == "\u00a0":
			letter = " "
		if letter in "{}[]%\\" or letter.unicode_at(0) in [127, 0x200b, 0x200c, 0x200d, 0x2060, 0xfeff] or letter == " " and (kept == "" or kept.ends_with(" ")):
			continue
		kept += letter
	return kept.left(LONGEST).strip_edges()


## Ba tên có sẵn để ai ngại nghĩ thì bấm luôn. Hỏi lại thì vẫn ba tên đó.
func ideas(named: Array[String], name_seed: int) -> Array[String]:
	var found: Array[String] = []
	for i in IDEAS:
		found.append(choose_name(named + found, name_seed + i, "grown"))
	return found


## Một tên chưa con nào mang. Hết tên hợp chuyện thì lấy tên ở các bảng khác.
func choose_name(named: Array[String], name_seed: int, why: String) -> String:
	var left: Array = names[why].filter(func(name_: String) -> bool: return not name_ in named)
	if left.is_empty():
		for key: String in ["grown", "alone", "blood", "wave"]:
			left += names[key].filter(func(name_: String) -> bool: return not name_ in named)
	return left[absi(hash([name_seed, named.size()])) % left.size()]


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
