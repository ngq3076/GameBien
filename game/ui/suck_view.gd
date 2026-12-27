class_name SuckView
extends Node2D
## Nước bị hút vào miệng: vệt mảnh cuốn từ xa về, càng gần miệng càng nhanh, kèm cặn trôi theo.

const FAR := 1250.0
## Bao nhiêu vệt nước. Mức Rất nhẹ thì thưa hơn, nhưng vẫn phải nhìn ra là nước đang bị hút (D-079).
const LINES := 90
const FEW := 36
var pull: float = 0.0
var way: Vector2 = Vector2.LEFT
var _clock: float = 0.0


func _process(delta: float) -> void:
	_clock += delta
	visible = pull > 0.01
	if visible:
		queue_redraw()


## k chạy 0 tới 1: từ xa vào tới mép miệng, càng gần càng xoắn lại.
func _spot(own: float, k: float) -> Vector2:
	var side := (fposmod(own * 7.13, 1.0) - 0.5) * 2.3
	var reach := FAR * (0.40 + 0.60 * fposmod(own * 3.7, 1.0)) * pow(1.0 - k, 1.25) + 150.0
	var twirl := 1.25 * pow(1.0 - k, 0.8) * (0.6 + 0.4 * sin(own * 9.0))
	return way.rotated(side * (0.35 + 0.65 * (1.0 - k)) + twirl - 0.45) * reach


func _draw() -> void:
	for i in LINES if Lens.pace.look().water > 0 else FEW:
		var own := i * 0.61803
		var t := fposmod(_clock * (0.45 + 0.25 * fposmod(own * 5.1, 1.0)) + own, 1.0)
		var bold := fposmod(own * 2.3, 1.0)
		var line := PackedVector2Array()
		var tones := PackedColorArray()
		for k in 17:
			var at := clampf(t - 0.34 + 0.02125 * k, 0.0, 1.0)
			line.append(_spot(own, at))
			tones.append(Color(0.62, 0.88, 0.95, pull * (0.26 + 0.42 * bold) * sin(PI * t) * sin(PI * minf(k / 13.0, 1.0) * 0.5) * (1.0 if k < 14 else (16 - k) / 3.0)))
		draw_polyline_colors(line, tones, 1.6 + 3.4 * bold * bold, true)
		if i % 4 == 0:
			draw_circle(_spot(own + 0.07, t), 2.0 + 2.4 * bold, Color(0.78, 0.88, 0.84, pull * 0.6 * sin(PI * t)))
	# Sóng nước dồn từng đợt về miệng, mỗi đợt là ba nét gợn mảnh, đứt quãng
	for k in 9:
		var t := fposmod(_clock * 0.5 + (k - k % 3) / 9.0 + 0.022 * (k % 3), 1.0)
		var wave := PackedVector2Array()
		var tones := PackedColorArray()
		var reach := lerpf(1000.0, 290.0, 1.0 - pow(1.0 - t, 1.4))
		for j in 41:
			var a := lerpf(-1.0, 1.0, j / 40.0)
			wave.append(way.rotated(a) * (reach + 13.0 * sin(a * 9.0 + _clock * 3.0 + k * 1.3)))
			tones.append(Color(0.58, 0.86, 0.95, pull * 0.34 * sin(PI * t) * cos(a * 1.5) * smoothstep(-0.35, 0.7, sin(a * 5.0 + k * 2.4))))
		draw_polyline_colors(wave, tones, 2.6, true)
