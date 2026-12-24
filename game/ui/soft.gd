class_name Soft
## Chấm tròn và nét thẳng mép mịn, vẽ bằng ảnh. Máy gộp mọi chấm và nét liền nhau thành một lượt vẽ,
## còn draw_circle và draw_line thì mỗi cái một lượt.

const SIDE := 64
const RIM := 3.0

static var _dot_picture: ImageTexture
static var _bar_picture: ImageTexture


static func dot(on: CanvasItem, at: Vector2, radius: float, color: Color) -> void:
	if _dot_picture == null:
		_dot_picture = _paint(func(x: float, y: float) -> float: return SIDE * 0.5 - 1.0 - Vector2(x, y).length())
	var wide := radius * SIDE / (SIDE - 2.0 - RIM)
	on.draw_texture_rect(_dot_picture, Rect2(at - Vector2(wide, wide), Vector2(wide, wide) * 2.0), false, color)


## Nét rộng `width`. Đặt lại phép xoay của `on` về không khi vẽ xong.
static func line(on: CanvasItem, from: Vector2, to: Vector2, color: Color, width: float) -> void:
	if _bar_picture == null:
		_bar_picture = _paint(func(_x: float, y: float) -> float: return SIDE * 0.5 - 1.0 - absf(y))
	var tall := width * SIDE / (SIDE - 2.0 - RIM)
	on.draw_set_transform(from, (to - from).angle())
	on.draw_texture_rect(_bar_picture, Rect2(0.0, -tall * 0.5, from.distance_to(to), tall), false, color)
	on.draw_set_transform(Vector2.ZERO)


## `depth` là số điểm ảnh còn cách mép, âm là ngoài hình.
static func _paint(depth: Callable) -> ImageTexture:
	var image := Image.create_empty(SIDE, SIDE, true, Image.FORMAT_RGBA8)
	for y in SIDE:
		for x in SIDE:
			var in_ := float(depth.call(x + 0.5 - SIDE * 0.5, y + 0.5 - SIDE * 0.5))
			image.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(in_ / RIM, 0.0, 1.0)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
