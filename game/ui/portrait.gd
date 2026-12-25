class_name Portrait
extends TextureRect
## Khung hình nhỏ chiếu đúng sinh vật đang có trong game: một nhóm của mình, hoặc Kẻ Nuốt ở một dáng.
##
## Dựng bằng chính hình trong biển và trong sân đấu, nên không tốn thêm ảnh nào. Khung không cần cử động thì vẽ
## vài hình rồi đứng lại, để máy yếu khỏi phải vẽ mãi.

const NOISE := preload("res://art/water/noise.png")
const DARK := Color(0.0, 0.035, 0.052)
## Vẽ chừng này giây cho hình đứng vào chỗ rồi mới dừng.
const STILL_AFTER := 0.4
## Vẽ nét gấp đôi chỗ hiện, để phóng cửa sổ to vẫn sắc.
const SHARP := 2
## Mỗi dáng của Kẻ Nuốt: nhìn vào đâu quanh giữa sân, phóng bao nhiêu (khung rộng 1280), miệng há tới đâu.
const LOOKS := {
	"gulp": {"at": Vector2(300.0, 0.0), "zoom": 0.80, "gape": 1.0},
	"sweep": {"at": Vector2(560.0, -20.0), "zoom": 0.70, "gape": 0.0},
	"lunge": {"at": Vector2(860.0, -70.0), "zoom": 0.78, "gape": 0.18}}
const APART := 104.0

## Có cử động không.
var alive: bool = false:
	set(value):
		alive = value
		_age = 0.0
		_since = Engine.get_frames_drawn()
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_frame.process_mode = Node.PROCESS_MODE_INHERIT
var flock: CellGroupView
var boss: BossView
var _frame := SubViewport.new()
var _age: float = 0.0
var _view: Transform2D
## Lúc bắt đầu cử động thì máy đã vẽ được bao nhiêu hình.
var _since: int = 0


func _init(wide: Vector2) -> void:
	custom_minimum_size = wide
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.disable_3d = true
	_frame.size = Vector2i(wide) * SHARP
	_frame.size_2d_override = Vector2i(wide)
	_frame.size_2d_override_stretch = true
	var back := ColorRect.new()
	back.color = DARK
	back.size = wide
	var under := CanvasLayer.new()
	under.layer = -1
	under.add_child(back)
	_frame.add_child(under)
	add_child(_frame)
	texture = _frame.get_texture()


## Một nhóm bơi thành hàng, đầu đàn đi trước. trip là chuyến thứ mấy, để đúng dáng đầu đàn của chuyến đó.
static func of_flock(wide: Vector2, trip: int, body: String, kin: String, many: int = 1, close: float = 1.0) -> Portrait:
	var picture := Portrait.new(wide)
	picture.flock = CellGroupView.new()
	picture.flock.rank_gap = APART
	picture.flock.rank_way = Vector2.LEFT
	picture.flock.setup(Vector2.ZERO, NOISE, many, trip, true)
	picture.flock.wear(body, kin)
	for i in many:
		var cell := picture.flock.cells[i]
		cell.at = Vector2.LEFT * (i - (many - 1) * 0.5) * APART
		cell.merge({"body": float(body != ""), "kin": float(kin != "")}, true)
	picture._frame.add_child(picture.flock)
	picture._look(Vector2.ZERO, close)
	return picture


static func of_boss(wide: Vector2, move: String) -> Portrait:
	var picture := Portrait.new(wide)
	picture.boss = BossView.new()
	picture.boss.place(Vector2.ZERO, NOISE)
	picture.boss.stand(move, LOOKS[move].gape)
	picture._frame.add_child(picture.boss)
	picture._look(LOOKS[move].at, LOOKS[move].zoom * wide.x / 1280.0)
	return picture


func _look(at: Vector2, close: float) -> void:
	_view = Transform2D(0.0, Vector2(close, close), 0.0, custom_minimum_size * 0.5 - at * close)


## Khung vẽ chỉ nhận góc nhìn khi đã nằm trong màn hình.
func _ready() -> void:
	_frame.canvas_transform = _view
	_since = Engine.get_frames_drawn()


func _process(delta: float) -> void:
	_age += delta
	# Máy khựng hay trang web bị che thì đồng hồ vẫn chạy mà hình chưa vẽ, nên phải đếm cả số hình đã vẽ
	if not alive and _age > STILL_AFTER and Engine.get_frames_drawn() > _since + 3 and _frame.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		_frame.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_frame.process_mode = Node.PROCESS_MODE_DISABLED
