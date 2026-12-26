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


## Shader giữ màu của từng ô trong một mảng có sẵn cỡ. Thêm ô mà quên nới thì ô thừa mất màu.
func test_every_area_has_a_tone() -> bool:
	ok(Board.new().areas.size() <= CurrentView.MOST, "đủ chỗ cho mọi ô")
	return true
