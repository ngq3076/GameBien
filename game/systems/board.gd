class_name Board
extends RefCounted
## Bản đồ một vùng: ô nào nối ô nào, nước chảy đi đâu. Không đổi trong suốt ván.

var data: Dictionary
var areas: Dictionary[String, Dictionary] = {}
var _distance: Dictionary[String, Dictionary] = {}


## level là file ghi đè lên vùng: bầy săn, mồi, chỗ bắt đầu của một lượt chơi khác trên cùng bản đồ.
func _init(zone: String = "zone_1", level: String = "") -> void:
	data = DataFiles.read(zone)
	if level != "":
		data.merge(DataFiles.read(level), true)
	for area: Dictionary in data.get("areas", []):
		areas[area.id] = area
	for id: String in data.get("prey", {}):
		areas[id].prey = data.prey[id]
	for id: String in data.get("names", {}):
		areas[id].name = data.names[id]
	for id in areas:
		_distance[id] = _measure(id)


## Thế cờ: phải về đủ số con, trong số mùa cho trước, và không bị cắn lần nào.
func is_puzzle() -> bool:
	return data.has("limit")


## Một chuyến nuôi: nhóm rời tổ, mọc thân, lên phái, đủ con rồi về. Mỗi chuyến nuôi đúng một thân.
func is_trip() -> bool:
	return data.has("body")


## Chặng một: không đầu đàn, không phái, và không thua.
func is_first_run() -> bool:
	return not is_trip() and not is_puzzle()


func links(id: String) -> Array:
	return areas[id].links


func flows_to(id: String) -> String:
	return areas[id].flows_to


func is_locked(id: String) -> bool:
	return id in data.get("locked", [])


func position(id: String) -> Vector2:
	var at: Array = areas[id].at
	return Vector2(at[0], at[1])


## Số ô phải đi qua giữa hai ô. Ô khóa thì không đi xuyên qua được.
func distance(from: String, to: String) -> int:
	return _distance[from].get(to, 99)


## Đường ngắn nhất, không kể ô đang đứng. Hai đường dài bằng nhau thì theo thứ tự trong file.
func path(from: String, to: String) -> Array[String]:
	var steps: Array[String] = []
	var here := from
	while here != to:
		var next := ""
		for link: String in links(here):
			if distance(link, to) < distance(here, to):
				next = link
				break
		if next == "":
			return []
		steps.append(next)
		here = next
	return steps


func _measure(from: String) -> Dictionary:
	var found := {from: 0}
	var queue: Array[String] = [from]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		if is_locked(here):
			continue
		for link: String in links(here):
			if not found.has(link):
				found[link] = found[here] + 1
				queue.append(link)
	return found


## Đi from, qua middle, tới to thì phải bẻ lái bao nhiêu độ. 0 là thẳng một mạch.
func bend(from: String, middle: String, to: String) -> float:
	return absf(rad_to_deg((position(middle) - position(from)).angle_to(position(to) - position(middle))))
