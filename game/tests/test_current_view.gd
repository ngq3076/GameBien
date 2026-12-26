extends TestCase
## Sợi nước vẽ trên biển phải nói đúng điều luật dùng để đẩy vết: nhìn sợi là đoán được mùa sau máu trôi tới đâu.

const LEVELS: Array[String] = ["", "puzzle_1", "trip_crawler", "trip_dome", "trip_glider"]


func _threads_of(all: Array[Dictionary], id: String) -> Array[Dictionary]:
	return all.filter(func(one: Dictionary) -> bool: return one.from == id)


## Sợi nào cũng bắt đầu ở ô của nó, vào tới ô kế, và ghé chỗ mình trước rồi mới tới chỗ kia.
func test_threads_follow_the_rule() -> bool:
	for level in LEVELS:
		var board := Board.new("zone_1", level)
		var all := CurrentView.threads(board)
		for id: String in board.areas:
			var to := board.flows_to(id)
			var mine := _threads_of(all, id)
			ok(mine.size() >= 5, "%s có sợi nước" % id)
			for thread in mine:
				var points: PackedVector2Array = thread.points
				var home := board.position(id)
				ok(points[0].distance_to(home) < float(board.areas[id].radius) * 1.05, "sợi của %s bắt đầu trong ô" % id)
				if to == "":
					continue
				var nearest := 0
				var arrival := 0
				for i in points.size():
					if points[i].distance_to(home) < points[nearest].distance_to(home):
						nearest = i
					if points[i].distance_to(board.position(to)) < points[arrival].distance_to(board.position(to)):
						arrival = i
				ok(nearest < arrival, "sợi của %s chạy về phía %s" % [id, to])
				ok(points[arrival].distance_to(board.position(to)) < float(board.areas[to].radius) * 0.9, "sợi của %s vào tới %s" % [id, to])
	return true


## Nước đứng thì không được có sợi nào chạy ra, kẻo người chơi tưởng máu sẽ trôi đi.
func test_still_water_stays() -> bool:
	var board := Board.new()
	for thread in CurrentView.threads(board):
		if board.flows_to(thread.from) == "":
			for at: Vector2 in thread.points:
				ok(at.distance_to(board.position(thread.from)) < float(board.areas[thread.from].radius) * 1.1, "nước ở %s không ra khỏi ô" % thread.from)
	return true


## Nước không gãy khúc. Lệch sang một bên ở chỗ ngoặt gắt thì đường tự gập lại thành một cái móc.
func test_lines_never_kink() -> bool:
	for level in LEVELS:
		var board := Board.new("zone_1", level)
		for thread in CurrentView.threads(board):
			var points: PackedVector2Array = thread.points
			for i in range(1, points.size() - 1):
				var bend := absf((points[i] - points[i - 1]).angle_to(points[i + 1] - points[i]))
				ok(bend < 0.6, "đường của %s gãy %.2f ở điểm %d trên %d" % [thread.from, bend, i, points.size()])
	return true


## Một đường lẻ thì không giống nước. Phải là chùm, các sợi tách nhau thấy được, mà vẫn đi cùng một ngả và không gãy.
func test_lines_come_in_bundles() -> bool:
	for level in LEVELS:
		var board := Board.new("zone_1", level)
		var all := CurrentView.threads(board)
		var bundles: Dictionary[String, Array] = {}
		for one in CurrentView.strands(all):
			var points: PackedVector2Array = one.points
			var to := board.flows_to(one.from)
			bundles.get_or_add("%s %d" % [one.from, one.index], []).append(one.number)
			for i in range(1, points.size() - 1):
				ok(absf((points[i] - points[i - 1]).angle_to(points[i + 1] - points[i])) < 0.7, "sợi %d của %s gãy" % [one.number, one.from])
			if to != "":
				var way := board.position(to) - board.position(one.from)
				ok((points[-1] - points[0]).dot(way) > 0.0 or one.points.size() < 12, "sợi %d của %s chạy ngược" % [one.number, one.from])
			else:
				for at in points:
					ok(at.distance_to(board.position(one.from)) < float(board.areas[one.from].radius) * 1.15, "sợi %d ở %s chạy ra khỏi ô nước đứng" % [one.number, one.from])
		equal(bundles.size(), all.size(), "đường nào cũng thành chùm")
		for id: String in bundles:
			ok(bundles[id].size() >= 5, "chùm %s có %d sợi" % [id, bundles[id].size()])
	return true


## Người thiết kế chê bản đầu dày, đều và sáng như có con gì đang bơi. Mỗi ô chỉ một đường mờ, hiện rồi tan.
func test_lines_come_and_go() -> bool:
	var board := Board.new()
	var view := CurrentView.new()
	view.setup(board)
	var seen: Dictionary[String, int] = {}
	var gap: Dictionary[String, float] = {}
	var longest := 0.0
	var fewest := 99
	var most := 0
	const TICKS := 900
	for i in TICKS:
		view.frame(i * 0.042, i * 0.1, 1.0, 0.1)
		var now := 0
		for id: String in board.areas:
			var there := view.strength(id)
			ok(there < CurrentView.CALM + 0.01, "đường ở %s lúc thường phải mờ" % id)
			if there > 0.05:
				now += 1
				seen[id] = int(seen.get(id, 0)) + 1
				gap[id] = 0.0
			else:
				gap[id] = float(gap.get(id, 0.0)) + 0.1
				longest = maxf(longest, gap[id])
		if i > 100:
			fewest = mini(fewest, now)
			most = maxi(most, now)
	for id: String in board.areas:
		var share := float(seen.get(id, 0)) / TICKS
		ok(share > 0.4 and share < 0.9, "đường ở %s lúc có lúc không, đang là %.2f" % [id, share])
	ok(longest < 6.0, "không ô nào vắng đường quá lâu, đang là %.1f giây" % longest)
	ok(fewest > 0 and most < board.areas.size(), "các ô không hiện và tan cùng lúc, đang từ %d tới %d" % [fewest, most])
	view.free()
	return true


## Hỏi ô nào thì ô đó trả lời ngay, không bắt đợi tới lượt.
func test_asked_area_answers_at_once() -> bool:
	var board := Board.new()
	var view := CurrentView.new()
	view.setup(board)
	for round_no in 40:
		view.asked = board.areas.keys()[round_no % board.areas.size()]
		for i in 12:
			view.frame((round_no * 12 + i) * 0.042, 0.0, 1.0, 0.1)
		ok(view.strength(view.asked) > CurrentView.CALM * 0.5, "%s phải hiện đường ngay khi rê vào" % view.asked)
	view.free()
	return true


## Shader giữ màu của từng ô trong một mảng có sẵn cỡ. Thêm ô mà quên nới thì ô thừa mất màu.
func test_every_area_has_a_tone() -> bool:
	ok(Board.new().areas.size() <= CurrentView.MOST, "đủ chỗ cho mọi ô")
	return true
