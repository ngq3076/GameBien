class_name BossView
extends GiantView
## Kẻ Nuốt lúc đánh nhau. Mỗi đòn có một dáng riêng, giữ nguyên dáng đó cho tới khi người chơi ra lệnh.
##
## Hai dáng door là lúc nó nằm chắn Cửa Vực trên bản đồ. Dáng là bảy điểm từ đầu tới chót đuôi, tính từ giữa sân. Đổi dáng là kéo bảy điểm đó sang chỗ mới.

const MAW := preload("res://ui/shaders/maw.gdshader")
const MAW_SIZE := Vector2(980.0, 980.0)
const POSES := {
	"rest": [Vector2(330, 10), Vector2(640, 20), Vector2(960, 90), Vector2(1260, -60), Vector2(1240, -420), Vector2(860, -640), Vector2(420, -700)],
	"gulp": [Vector2(170, 0), Vector2(500, 0), Vector2(860, 60), Vector2(1220, -40), Vector2(1250, -420), Vector2(900, -660), Vector2(460, -740)],
	"sweep": [Vector2(520, 230), Vector2(800, 200), Vector2(1090, 120), Vector2(1150, -140), Vector2(840, -330), Vector2(360, -370), Vector2(20, -230)],
	"lunge": [Vector2(640, -40), Vector2(860, 170), Vector2(1080, 20), Vector2(1220, -210), Vector2(1330, -470), Vector2(1000, -690), Vector2(560, -760)],
	"gulp_hit": [Vector2(-170, 0), Vector2(180, 10), Vector2(600, 40), Vector2(1040, 0), Vector2(1240, -340), Vector2(960, -660), Vector2(520, -760)],
	"sweep_hit": [Vector2(560, -60), Vector2(840, 20), Vector2(1060, 260), Vector2(900, 560), Vector2(420, 640), Vector2(-160, 560), Vector2(-820, 380)],
	"lunge_hit": [Vector2(-760, 20), Vector2(-420, 0), Vector2(-20, 20), Vector2(420, 40), Vector2(860, 0), Vector2(1240, -160), Vector2(1300, -520)],
	"choked": [Vector2(480, -90), Vector2(760, 60), Vector2(1040, 120), Vector2(1280, -80), Vector2(1250, -440), Vector2(900, -660), Vector2(470, -720)],
	"door": [Vector2(-150, -150), Vector2(-40, 120), Vector2(60, 420), Vector2(120, 800), Vector2(40, 1200), Vector2(-60, 1600), Vector2(-100, 2000)],
	"door_deep": [Vector2(60, 900), Vector2(110, 1180), Vector2(140, 1500), Vector2(120, 1900), Vector2(40, 2300), Vector2(-60, 2700), Vector2(-100, 3100)],
	"dead": [Vector2(620, 520), Vector2(900, 700), Vector2(1200, 820), Vector2(1500, 700), Vector2(1600, 400), Vector2(1500, 100), Vector2(1300, -100)],
}

## Miệng há bao nhiêu, 0 ngậm kín, 1 há hết cỡ.
var gape: float = 0.0
## Vừa trúng đòn thì cả thân lóe lên rồi tắt.
var flash: float = 0.0
var _points: Array[Vector2] = []
var _middle: Vector2
var _moving: Tween
var _maw := Node2D.new()
var _jaws := ShaderMaterial.new()


func place(middle: Vector2, noise: Texture2D) -> void:
	_middle = middle
	setup(middle, PI, noise)
	body.hidden_until = -INF
	body.sway = 0.045
	body.beat = 0.9
	_points.assign(POSES.rest)
	shape = _stout
	_skin.set_shader_parameter("rim_light", 1.0)
	# Thêm một mái chèo ở chót đuôi, để cú quét nhìn ra được là cú quét
	fins.append(Vector3(0.955, 300.0, 210.0))
	_jaws.shader = MAW
	_jaws.set_shader_parameter("noise_tex", noise)
	_jaws.set_shader_parameter("size", MAW_SIZE)
	var sheet := ColorRect.new()
	sheet.size = MAW_SIZE
	sheet.position = -MAW_SIZE * 0.5
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.material = _jaws
	_maw.add_child(sheet)
	add_child(_maw)


## Đuôi to hơn lúc lướt qua ở Bản 1, vì ở đây cái đuôi cũng là một món vũ khí.
static func _stout(u: float) -> float:
	return maxf(_profile(u), (1.0 - 0.62 * smoothstep(0.24, 0.95, u)) * smoothstep(0.24, 0.40, u) * smoothstep(1.0, 0.93, u) * 0.80)


## Vào dáng ngay, không cần chuyển từ từ.
func stand(name_: String, open: float = 0.0) -> void:
	_points.assign(POSES[name_])
	gape = open


## Chuyển sang dáng khác. open là miệng há tới đâu ở dáng đó.
func pose(name_: String, seconds: float, open: float = 0.0) -> Signal:
	if _moving != null:
		_moving.kill()
	var from := _points.duplicate()
	var shut := gape
	_moving = create_tween()
	_moving.tween_method(func(t: float) -> void:
		for i in _points.size():
			_points[i] = (from[i] as Vector2).lerp(POSES[name_][i], t)
		gape = lerpf(shut, open, t), 0.0, 1.0, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	return _moving.finished


## Chót mõm, nơi những con bị nuốt bay vào.
func mouth() -> Vector2:
	return body.point_at(0.02)


func _process(delta: float) -> void:
	flash = move_toward(flash, 0.0, delta * 2.2)
	modulate = Color(1.35, 1.35, 1.4).lerp(Color(2.8, 2.2, 2.0), flash)
	var curve := Curve2D.new()
	curve.bake_interval = 20.0
	for i in _points.size():
		var way := (_points[mini(i + 1, _points.size() - 1)] - _points[maxi(i - 1, 0)]) / 6.0
		var breath := Vector2(sin(_clock * 0.7 + i), cos(_clock * 0.9 + i * 1.3)) * (9.0 + 3.0 * i)
		curve.add_point(_middle + _points[i] + breath, -way, way)
	body.lie(curve, delta)
	super(delta)
	_place_maw()


## Miệng là một tấm vẽ riêng, đè lên đầu. Ngậm hay há đều do gape.
func _place_maw() -> void:
	var along := (body.point_at(0.0) - body.point_at(0.05)).normalized()
	_maw.position = body.point_at(lerpf(0.017, 0.030, gape))
	_maw.rotation = along.angle()
	_jaws.set_shader_parameter("clock", _clock)
	_jaws.set_shader_parameter("gape", gape)
