extends TestCase
## Phao và khung chữ: chỗ người chơi cần bấm không bao giờ được khuất mà không có gì chỉ tới.

const VIEW := Vector2(1280.0, 720.0)
const CAPTION := Rect2(244.0, 607.0, 792.0, 87.0)


func test_a_buoy_when_out_of_sight() -> bool:
	var walls: Array[Rect2] = [CAPTION]
	ok(Hud.needs_buoy(Vector2(1300.0, 300.0), false, VIEW, walls), "ở ngoài màn hình thì có phao")
	ok(not Hud.needs_buoy(Vector2(600.0, 300.0), true, VIEW, walls), "nhìn thấy rồi thì khỏi phao")
	return true


## Người máy mới chơi gặp ở chuyến Vòm: mũi tên chỉ đúng Thềm Rêu mà chỗ đó nằm dưới khung chữ.
func test_a_buoy_when_the_caption_covers_it() -> bool:
	var walls: Array[Rect2] = [CAPTION]
	ok(Hud.needs_buoy(Vector2(371.0, 646.0), true, VIEW, walls), "chỗ đang mời bấm bị khung chữ che thì có phao")
	ok(not Hud.needs_buoy(Vector2(371.0, 646.0), false, VIEW, walls), "thứ không cần bấm thì để yên")
	return true
