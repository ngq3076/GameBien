class_name DoorView
extends Node2D
## Bên kia Cửa Vực: sáu chiếc vỏ trống nằm thẳng hàng, và một chỗ còn chừa lại. Đèn của đàn soi tới đâu thì hiện tới đó.

const HUSK := preload("res://ui/shaders/husk.gdshader")
const COUNT := 7
const STEP := 280.0
const SIZE := 330.0

var _skins: Array[ShaderMaterial] = []
var _seen: Array[float] = []
var _clock: float = 0.0
## Những đốm sáng đang đi qua, thường là ba nhóm của người chơi.
var lights: Array[Vector2] = []


func setup(noise: Texture2D) -> void:
	for i in COUNT:
		var skin := ShaderMaterial.new()
		skin.shader = HUSK
		skin.set_shader_parameter("noise_tex", noise)
		skin.set_shader_parameter("kind", float(i))
		skin.set_shader_parameter("empty", float(i == COUNT - 1))
		var sheet := ColorRect.new()
		sheet.size = Vector2(SIZE, SIZE)
		sheet.position = slot(i) - sheet.size * 0.5
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheet.material = skin
		add_child(sheet)
		_skins.append(skin)
		_seen.append(0.0)


## Chỗ của chiếc vỏ thứ i, tính từ giữa hàng.
func slot(i: int) -> Vector2:
	return Vector2((i - (COUNT - 1) * 0.5) * STEP, 0.0)


func _process(delta: float) -> void:
	_clock += delta
	for i in COUNT:
		for light in lights:
			_seen[i] = maxf(_seen[i], smoothstep(430.0, 170.0, (light - position).distance_to(slot(i))))
		_skins[i].set_shader_parameter("clock", _clock)
		_skins[i].set_shader_parameter("shown", lerpf(float(_skins[i].get_shader_parameter("shown") if _clock > delta else 0.0), _seen[i], 1.0 - exp(-2.2 * delta)))
	queue_redraw()


## Một rãnh thẳng tắp dưới hàng vỏ, khắc vạch đều nhau. Sóng không vẽ được đường như vậy.
func _draw() -> void:
	for i in COUNT:
		if _seen[i] < 0.01:
			continue
		var at := slot(i) + Vector2(0.0, SIZE * 0.5)
		var tint := Color(0.55, 0.76, 0.82, 0.34 * _seen[i])
		draw_line(at - Vector2(STEP * 0.5, 0.0), at + Vector2(STEP * 0.5, 0.0), tint, 4.0, true)
		for k in 5:
			var x := (k - 2) * STEP * 0.2
			draw_line(at + Vector2(x, 0.0), at + Vector2(x, 26.0 if k == 2 else 13.0), tint, 4.0, true)
