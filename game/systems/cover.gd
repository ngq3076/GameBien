class_name Cover
extends RefCounted
## Sáu chỉ số của mỗi dạng, và từ chỗ đang đứng thì ai đỡ được đòn nào, đỡ được bao nhiêu phần.
##
## Mọi chỗ dùng một phép tính: phần được = số mình ÷ (số mình + số nó). Bảng số ở data/stats.json. Dạng mới hay trùm mới
## chỉ cần thêm một dòng số, không phải viết lại luật.

## Bơi qua một chỗ trong đội hình khó bằng chừng này phần Tốc độ của nó.
const STEP := 1.0 / 6.0

var stats: Dictionary = DataFiles.read("stats")
var boss: Dictionary = DataFiles.read("boss")
var formations := Formations.new()


static func share(mine: float, theirs: float) -> float:
	return mine / (mine + theirs) if mine + theirs > 0.0 else 1.0


## Sáu số của một dạng, theo thứ tự trong stats.order.
func points(kin: String) -> Array[int]:
	var found: Array[int] = []
	found.assign(stats.kins[kin])
	return found


func point(kin: String, key: String) -> int:
	return int(stats.kins[kin][stats.order.find(key)])


## Số của một kẻ địch. Đang nổi điên thì vài số lớn lên.
func foe(name_: String = "swallower", raging: bool = false) -> Dictionary:
	var found: Dictionary = stats.foes[name_].duplicate(true)
	var rage: Dictionary = found.rage
	found.erase("rage")
	if raging:
		for key: String in rage:
			if found.has(key):
				found[key] = rage[key]
	for key: String in found:
		found[key] = int(found[key])
	return found


## Ba đòn của nó, theo thứ tự trong dữ liệu.
func moves() -> Array[String]:
	var found: Array[String] = []
	found.assign(boss.moves.keys())
	return found


## Thân đỡ trọn đòn này.
func right_body(move: String) -> String:
	return boss.orders[boss.moves[move].answer]


## Nhóm đứng ở chỗ place đỡ đòn này được bao nhiêu: part là phần chặn được, whole là đúng thân, near là đứng đúng chỗ.
func at(shape: String, move: String, place: int, body: String, kin: String, speed: float) -> Dictionary:
	var whole := body == right_body(move)
	var far := distance(shape, move, place)
	if kin == "" or not (whole or body == boss.moves[move].stand_in):
		return {"part": 0.0, "whole": false, "near": far == 0.0}
	var reach := share(point(kin, "speed"), far * speed * STEP) if far > 0.0 else 1.0
	return {"part": reach * (1.0 if whole else float(boss.half)), "whole": whole, "near": far == 0.0}


## Nhóm đỡ đòn này tốt nhất trong đội: {row, part, whole, near}. row -1 là không ai đỡ được.
## Mỗi nhóm là {body, kin, size}, xếp theo chỗ đứng.
func of(shape: String, move: String, crew: Array[Dictionary], speed: float = -1.0) -> Dictionary:
	var best := {"row": -1, "part": 0.0, "whole": false, "near": false}
	for i in crew.size():
		if crew[i].size > 0:
			var one := at(shape, move, i, crew[i].body, crew[i].kin, speed if speed >= 0.0 else float(foe().speed))
			if one.part > best.part:
				best = one.merged({"row": i})
	return best


## Phải bơi bao xa mới tới chỗ đỡ đòn, tính bằng số chỗ. 0 là đang đứng đúng chỗ.
func distance(shape: String, move: String, place: int) -> float:
	var form: Dictionary = formations.shapes[shape]
	var swim := float(form.swim)
	var where: String = boss.moves[move].row
	if where == "all":
		# Hình không có chỗ giữa thì che cả đàn từ đâu cũng phải bơi một quãng
		if int(form.middle) < 0:
			return swim * 0.7
		return 0.0 if place == int(form.middle) else swim
	var ranks: Array = form.rank
	if ranks.min() == ranks.max():
		return swim
	var edge: int = ranks.min() if where == "front" else ranks.max()
	return swim * absi(int(ranks[place]) - edge)


## Chỗ này gánh những đòn nào.
func duty(shape: String, place: int) -> Array[String]:
	var found: Array[String] = []
	var all: Array[int] = [0, 1, 2]
	for move in moves():
		var where: String = boss.moves[move].row
		if place == int(formations.shapes[shape].middle) if where == "all" else place in formations.struck(shape, all, where):
			found.append(move)
	return found


## Cả thế đứng này chặn được bao nhiêu, đòn nào hay ra thì tính nặng hơn.
func worth(shape: String, crew: Array[Dictionary]) -> float:
	var got := 0.0
	for move in moves():
		got += float(boss.moves[move].often) * float(of(shape, move, crew).part)
	return got


## Ba nhóm này nên đứng thế nào trong hình đó để đỡ được nhiều nhất. Đòn nào hay ra thì tính nặng hơn.
func best_places(shape: String, crew: Array[Dictionary]) -> Array[Dictionary]:
	var best := crew
	var most := -1.0
	for order: Array in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]:
		var line: Array[Dictionary] = []
		for i: int in order:
			line.append(crew[i])
		var got := worth(shape, line)
		if got > most + 0.001:
			most = got
			best = line
	return best
