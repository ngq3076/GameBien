class_name NestView
extends Node2D
## Khe Đá, đích của Năm phút đầu. Từ xa chỉ là vài đốm ấm, tới nơi thì cả khe sáng lên.

const HALO := preload("res://art/water/halo.png")

var bloom: float = 0.0
## Tổ sáng thêm một nấc cho mỗi đầu đàn đã hóa hình, từ 0 tới 3.
var level: int = 0
var _clock: float = 0.0


func _init() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = add


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	var count := 6 + 12 * level + int(70.0 * bloom)
	for i in count:
		var seed := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var far := (0.18 + 0.82 * sqrt(seed)) * lerpf(110.0 + 26.0 * level, 330.0, bloom)
		var spin := i * 2.399 + _clock * (0.10 + 0.22 * (1.0 - seed)) * (1.0 + bloom)
		var at := Vector2.from_angle(spin) * far * Vector2(1.0, 0.86) + Vector2(0.0, sin(_clock * 0.8 + i) * 9.0)
		var twinkle := 0.55 + 0.45 * sin(_clock * (1.1 + seed) + i * 1.9)
		var size := lerpf(20.0, 62.0, seed * seed) * (0.7 + 0.3 * twinkle)
		var tint := Water.GOLD.lerp(Color(1.0, 0.93, 0.80), 0.35 * seed)
		draw_texture_rect(HALO, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), false, Color(tint, (0.30 + 0.45 * bloom) * twinkle))
	if level > 0:
		draw_texture_rect(HALO, Rect2(-300.0, -300.0, 600.0, 600.0), false, Color(Water.GOLD, 0.10 * level * (1.0 - bloom)))
	if bloom > 0.0:
		draw_texture_rect(HALO, Rect2(-520.0, -520.0, 1040.0, 1040.0), false, Color(Water.GOLD, 0.26 * bloom))
