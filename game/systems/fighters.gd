class_name Fighters
extends RefCounted
## Chỉ số khi vào trận của một con: vi khuẩn, thân, phái, hoặc quái.

const NUMBERS: Array[String] = ["health", "attack", "armor", "speed", "reason", "guile", "luck"]
## Thứ chỉ vài con có. Để sẵn giá trị trống cho mọi con, luật trận khỏi phải hỏi có hay không.
## venom rút Máu, thorns phản đòn, dodge né nhịp đầu, corrode bào Giáp, revive dựng quân dậy,
## swallow nuốt sống, ambush phục kích, pounce nhảy vào hàng cuối.
const PLAIN := {"lineage": "", "body": "", "branch": "", "aspect": "", "sense": "",
	"venom": 0.0, "thorns": 0.0, "dodge": 0.0, "corrode": 0.0, "revive": 0.0,
	"swallow": 0, "ambush": false, "pounce": false}

var rules: Dictionary = DataFiles.read("lineages")
var beasts: Dictionary = DataFiles.read("beasts")


## Bậc 0.
func cell() -> Dictionary:
	return _filled(rules.cell)


## Bậc 1: mới có thân, chưa thành phái.
func body(name_: String) -> Dictionary:
	var made := _filled(rules.bodies[name_])
	made.body = name_
	return made


## Bậc 2 trở lên. fit là số lần hợp trừ số lần kỵ: nhà, mùa, kỷ mỗi thứ tính một lần.
func lineage(name_: String, tier: int = 2, fit: int = 0) -> Dictionary:
	var made := _filled(rules.lineages[name_])
	made.lineage = name_
	for step in range(3, tier + 1):
		for key: String in ["health", "attack", "armor"]:
			made[key] *= float(rules.tier_up[str(step)])
	for key: String in ["health", "attack"]:
		made[key] *= 1.0 + float(rules.fit) * fit
	return made


func beast(name_: String) -> Dictionary:
	return _filled(beasts[name_])


## Một nhóm quái loài này thường có mấy con.
func pack(name_: String) -> int:
	return int(beasts[name_].count)


func _filled(from: Dictionary) -> Dictionary:
	var made := PLAIN.duplicate()
	made.merge(from, true)
	for key in NUMBERS:
		made[key] = float(made[key])
	return made
