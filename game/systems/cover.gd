class_name Cover
extends RefCounted
## Bản vẽ thử, chờ duyệt: sáu chỉ số của mỗi dạng, và ai đỡ được đòn nào từ chỗ đang đứng.

const STATS: Array[String] = ["attack", "armor", "dodge", "speed", "reason", "brood"]
const OF := {
	"bone_root": [4, 4, 5, 4, 5, 8], "sand_maw": [8, 3, 4, 4, 6, 5], "stone_shell": [3, 10, 1, 2, 9, 5],
	"venom_bloom": [5, 5, 3, 3, 8, 6], "lance_fin": [6, 2, 8, 9, 3, 2]}
const MOVES: Array[String] = ["gulp", "sweep", "lunge"]
## Mỗi đòn: thân đỡ trọn, thân gượng đỡ.
const BEST := {"gulp": ["crawler", "glider"], "sweep": ["dome", "crawler"], "lunge": ["glider", "dome"]}
## Mỗi hình: chỗ hứng cú nuốt, chỗ hứng cú lao, chỗ che cả đàn (-1 là không có), quãng bơi giữa hai chỗ.
const SHAPES := {
	"ranks": {"front": [0], "back": [2], "middle": 1, "gap": 1.0},
	"wedge": {"front": [0], "back": [1, 2], "middle": -1, "gap": 1.0},
	"crescent": {"front": [0, 1], "back": [2], "middle": 2, "gap": 0.8},
	"ball": {"front": [0, 1, 2], "back": [0, 1, 2], "middle": -1, "gap": 0.45},
	"scatter": {"front": [0], "back": [2], "middle": 1, "gap": 1.6}}
const HALF := 0.5
const LATE := 0.055
const LEAST := 0.35


## Nhóm đỡ đòn này tốt nhất: {row, part, whole (đúng thân), run (phải bơi tới)}. row -1 là không ai đỡ được.
func of(shape: String, move: String, crew: Array[Dictionary]) -> Dictionary:
	var best := {"row": -1, "part": 0.0, "whole": false, "run": false}
	for i in crew.size():
		var able: int = (BEST[move] as Array).find(crew[i].body)
		if crew[i].kin == "" or able < 0:
			continue
		var far := _far(shape, move, i)
		var reach := maxf(LEAST, 1.0 - far * (11.0 - float(OF[crew[i].kin][3])) * LATE)
		var part := (1.0 if able == 0 else HALF) * reach
		if part > float(best.part):
			best = {"row": i, "part": part, "whole": able == 0, "run": far > 0.0}
	return best


func _far(shape: String, move: String, at: int) -> float:
	var form: Dictionary = SHAPES[shape]
	if move == "sweep":
		return 0.0 if at == form.middle else float(form.gap) * (1.0 if form.middle >= 0 else 0.7)
	if shape == "ball":
		return form.gap
	var spots: Array = form.front if move == "gulp" else form.back
	if at in spots:
		return 0.0
	var steps := 1
	if shape in ["ranks", "scatter"]:
		steps = spots.map(func(one: int) -> int: return absi(one - at)).min()
	return float(form.gap) * steps


## Chỗ này gánh những đòn nào.
func duty(shape: String, at: int) -> Array[String]:
	var found: Array[String] = []
	var form: Dictionary = SHAPES[shape]
	if at in form.front:
		found.append("gulp")
	if at == form.middle:
		found.append("sweep")
	if at in form.back:
		found.append("lunge")
	return found
