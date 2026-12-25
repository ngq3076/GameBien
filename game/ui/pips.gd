class_name Pips
extends Control
## Một hàng chấm đếm: đầy, nửa, rỗng. Chấm nào vừa đầy thêm thì nảy lên một cái cho mắt bắt được.

const POP := 0.5

## Màu của chấm đầy.
var tone: Color = Water.GOLD
var radius: float = 6.0
var have: float = 0.0
var all: int = 0
## Chấm vừa đầy thêm và nó nảy được bao lâu rồi. -1 là không có chấm nào.
var fresh: int = -1
var _age: float = 0.0


## Chấm thứ i đầy bao nhiêu phần, từ 0 tới 1.
static func fill(count: float, i: int) -> float:
	return clampf(count - i, 0.0, 1.0)


func show_count(count: float, most: int) -> void:
	if most == all and count > have:
		fresh = ceili(count) - 1
		_age = 0.0
	elif count < have or most != all:
		fresh = -1
	have = count
	all = most
	custom_minimum_size = Vector2(all * radius * 3.0, radius * 3.4)
	visible = all > 0
	queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _process(delta: float) -> void:
	if fresh < 0:
		return
	_age += delta
	if _age >= POP:
		fresh = -1
	queue_redraw()


func _draw() -> void:
	for i in all:
		var at := Vector2(radius * (1.5 + 3.0 * i), size.y * 0.5)
		var part := fill(have, i)
		var pop := 1.0 + 0.7 * sin(PI * clampf(_age / POP, 0.0, 1.0)) if i == fresh else 1.0
		if part >= 1.0:
			draw_circle(at, radius * 1.7 * pop, Color(tone, 0.14), true, -1.0, true)
			draw_circle(at, radius * pop, tone, true, -1.0, true)
			continue
		draw_arc(at, radius - 0.7, 0.0, TAU, 24, Color(tone, 0.55), 1.4, true)
		if part > 0.0:
			# Nửa dưới đầy, như nước dâng tới giữa chấm
			var bowl := PackedVector2Array()
			for k in 13:
				bowl.append(at + Vector2.from_angle(PI * k / 12.0) * radius * pop)
			draw_colored_polygon(bowl, tone)
