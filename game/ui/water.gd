class_name Water
## Đường nối và màu dùng chung cho mọi lớp hình. Công thức đường cong giống hệt bên Blender.

const GOLD := Color(1.0, 0.76, 0.42)
const PALE := Color(0.72, 0.95, 1.0)
const MINT := Color(0.45, 1.0, 0.72)
const RED := Color(1.0, 0.20, 0.22)
## Màu của máy. Không sinh vật nào có màu này.
const COLD := Color(0.80, 0.78, 1.0)


static func path(board: Board, from: String, to: String) -> PackedVector2Array:
	var first := from if from < to else to
	var second := to if from < to else from
	var total := 0
	for letter in first + second:
		total += letter.unicode_at(0)
	var bend := ((total % 7) - 3) / 3.0 * 0.13
	var a := board.position(first)
	var b := board.position(second)
	var middle := (a + b) * 0.5 + Vector2(-(b - a).y, (b - a).x) * bend
	var points := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		points.append(a.lerp(middle, t).lerp(middle.lerp(b, t), t))
	if first != from:
		points.reverse()
	return points


static func route(board: Board, stops: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in stops.size() - 1:
		points.append_array(path(board, stops[i], stops[i + 1]))
	return points if points.size() > 0 else PackedVector2Array([board.position(stops[0])])


## Điểm ở phần t của đường, t từ 0 tới 1, chia theo chiều dài thật.
static func along(points: PackedVector2Array, t: float) -> Vector2:
	if points.size() == 1:
		return points[0]
	var total := 0.0
	for i in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	var want := clampf(t, 0.0, 1.0) * total
	for i in points.size() - 1:
		var part := points[i].distance_to(points[i + 1])
		if want <= part:
			return points[i].lerp(points[i + 1], want / maxf(part, 0.001))
		want -= part
	return points[points.size() - 1]
