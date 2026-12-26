extends TestCase
## Phần nhìn của biển mà tính được bằng số: tên né khung, máu trôi, và khung nhìn của từng chuyến.

const SCREEN := Vector2(1280.0, 720.0)


func test_names_step_aside() -> bool:
	var walls: Array[Rect2] = [Rect2(200.0, 600.0, 880.0, 100.0), Rect2(20.0, 20.0, 330.0, 190.0)]
	var free := Rect2(600.0, 300.0, 100.0, 40.0)
	equal(PreviewView.dodge(free, walls, SCREEN), Vector2.ZERO, "Không vướng gì mà cũng né")
	for box: Rect2 in [Rect2(600.0, 610.0, 100.0, 40.0), Rect2(300.0, 60.0, 120.0, 40.0), Rect2(30.0, 180.0, 90.0, 40.0)]:
		var by := PreviewView.dodge(box, walls, SCREEN)
		var there := Rect2(box.position + by, box.size)
		ok(by != Vector2.ZERO and not walls.any(func(wall: Rect2) -> bool: return wall.intersects(there)), "%s né rồi vẫn nằm dưới khung" % box)
		ok(Rect2(Vector2.ZERO, SCREEN).encloses(there), "%s né ra ngoài màn hình" % box)
	near(PreviewView.dodge(Rect2(600.0, 610.0, 100.0, 40.0), walls, SCREEN).y, -50.0, 0.1, "Phải né về phía gần nhất")
	return true


## Hai khung sát nhau: né khung này thì vướng khung kia.
func test_names_between_two_boxes() -> bool:
	var walls: Array[Rect2] = [Rect2(200.0, 600.0, 880.0, 100.0), Rect2(500.0, 520.0, 300.0, 90.0)]
	var box := Rect2(600.0, 610.0, 100.0, 40.0)
	var there := Rect2(box.position + PreviewView.dodge(box, walls, SCREEN), box.size)
	ok(not walls.any(func(wall: Rect2) -> bool: return wall.intersects(there)), "Né khung dưới thì chui vào khung trên")
	return true


## Máu trên biển sau lúc trôi phải đúng bằng luật, chưa tính máu của lần lột xác sau đó.
func test_blood_after_the_drift() -> bool:
	var traces := Traces.new()
	var board := Board.new("zone_1", "trip_crawler")
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for i in 200:
		var state := RunState.new()
		for area: String in board.areas:
			if dice.randf() < 0.4:
				state.blood[area] = dice.randi_range(1, 3)
		var moves := traces.drift(state, board)
		equal(Stage.after_drift(moves), state.blood, "Máu sau khi trôi")
	return true


## Khung của mỗi chuyến phải thấy đủ tổ, mọi chỗ có mồi và chỗ Bầy Mút ngủ, không cái nào nằm dưới bảng hay khung lời dẫn.
func test_every_trip_fits_its_frame() -> bool:
	var boxes: Array[Rect2] = [Rect2(20.0, 18.0, 330.0, 205.0), Rect2(240.0, 590.0, 800.0, 104.0), Rect2(1042.0, 500.0, 214.0, 194.0), Rect2(24.0, 579.0, 208.0, 117.0)]
	var kins := Kins.new()
	for body in Trips.ORDER:
		var board := Board.new("zone_1", Trips.level(body))
		var frame: Array = board.data.frame
		var places: Array[String] = [board.data.nest]
		for area: String in board.areas:
			if board.areas[area].terrain in kins.rules.bodies[body].home:
				places.append(area)
		equal(places.size(), 3, "Chuyến %s: tổ và số vùng sống phải tới" % body)
		for pack: Dictionary in board.data.hunters:
			places.append(pack.home)
		for area in places:
			var at := (board.position(area) - Vector2(frame[0], frame[1])) * float(frame[2]) + SCREEN * 0.5
			ok(Rect2(Vector2.ZERO, SCREEN).grow(-30.0).has_point(at), "Chuyến %s: %s nằm ngoài khung" % [body, area])
			ok(not boxes.any(func(box: Rect2) -> bool: return box.has_point(at)), "Chuyến %s: %s bị bảng che ở %s" % [body, area, at])
	return true


## Đường mẫu đi qua ô nào thì ô đó phải nằm trong khung đứng yên của chuyến, kẻo đàn bơi ra khỏi màn hình.
func test_the_sample_roads_stay_in_the_frame() -> bool:
	const Roads := preload("res://tests/test_trip.gd")
	var bodies: Dictionary = Kins.new().rules.bodies
	for kin: String in Roads.ROADS:
		var body: String = bodies.keys().filter(func(one: String) -> bool: return kin in bodies[one].kins)[0]
		var board := Board.new("zone_1", Trips.level(body))
		var frame: Array = board.data.frame
		for area: String in (Roads.ROADS[kin] as String).split(","):
			if board.areas.has(area):
				var at := (board.position(area) - Vector2(frame[0], frame[1])) * float(frame[2]) + SCREEN * 0.5
				ok(Rect2(Vector2.ZERO, SCREEN).grow(-30.0).has_point(at), "Chuyến %s: đường mẫu %s đi qua %s ngoài khung, ở %s" % [body, kin, area, at])
	return true
