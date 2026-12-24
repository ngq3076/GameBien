class_name Formations
extends RefCounted
## Các hình đội hình. Ba nhóm, mỗi nhóm một chỗ; hình quyết định ai đứng đầu, ai đứng cuối,
## chỗ nào đánh được mạnh, và cả đàn đỡ kiểu đòn nào tốt hay dở.
##
## Kiểu đòn là của chung mọi trùm: bite là ngoạm từ phía trước, sweep là quét ngang, charge là lao thẳng tới cuối đàn.
## Trùm mới chỉ cần ghi kiểu đòn của nó, không phải sửa đội hình.

const DEFAULT := "ranks"

var shapes: Dictionary = DataFiles.read("formations").shapes


func names() -> Array[String]:
	var found: Array[String] = []
	found.assign(shapes.keys())
	return found


## Chỗ thứ mấy đánh được bao nhiêu phần sức.
func deal(shape: String, place: int) -> float:
	return float(shapes[shape].deal[place])


## Cả đàn nhận bao nhiêu phần của một kiểu đòn.
func taken(shape: String, kind: String) -> float:
	return float(shapes[shape].taken[kind])


## Những chỗ hứng một đòn, trong các chỗ còn quân. where là front, back hoặc all.
func struck(shape: String, places: Array[int], where: String) -> Array[int]:
	if where == "all" or places.is_empty():
		return places
	var ranks := places.map(func(place: int) -> int: return int(shapes[shape].rank[place]))
	var edge: int = ranks.min() if where == "front" else ranks.max()
	return places.filter(func(place: int) -> bool: return int(shapes[shape].rank[place]) == edge)


## Đội hình đỡ kiểu đòn này tốt nhất và dở nhất, để nói cho người chơi biết trước khi chọn.
func strong_against(shape: String) -> Array[String]:
	return _where(shape, func(part: float) -> bool: return part < 0.95)


func weak_against(shape: String) -> Array[String]:
	return _where(shape, func(part: float) -> bool: return part > 1.05)


func _where(shape: String, fits: Callable) -> Array[String]:
	var found: Array[String] = []
	for kind: String in shapes[shape].taken:
		if fits.call(taken(shape, kind)):
			found.append(kind)
	return found


## Hình nên dùng với một kẻ địch: kiểu đòn nào nó hay ra thì càng phải đỡ tốt, mà vẫn phải đánh được.
func best_for(moves: Dictionary) -> String:
	var best := DEFAULT
	var lowest := INF
	for shape: String in shapes:
		var pain := 0.0
		var many := 0.0
		for move: Dictionary in moves.values():
			var often := float(move.get("often", 1))
			many += often
			pain += often * float(move.power) * taken(shape, move.kind) * (1.0 + 0.25 * maxf(0.0, float(move.swallow) + float(shapes[shape].swallow)) * float(int(move.swallow) > 0))
		var force: float = shapes[shape].deal.reduce(func(sum: float, one: float) -> float: return sum + one, 0.0) / 3.0
		if pain / many / force < lowest:
			lowest = pain / many / force
			best = shape
	return best
