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

