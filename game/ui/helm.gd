class_name Helm
extends Node
## Tay lái góc nhìn: đẩy chuột ra mép, kéo bản đồ, lăn chuột, chụm hai ngón, phím mũi tên.
##
## Chỉ người chơi mới được dời máy, game mượn thì phải trả. Luật ở docs/features/goc-nhin/design.md.

## Bấm vào biển mà không kéo. at là chỗ trên màn hình.
signal clicked(at: Vector2, by_touch: bool)

## Điểm màn hình mỗi giây, xa hay gần cũng thấy nhanh như nhau.
const SPEED := 1250.0
## Bắt đầu lia khi chuột cách mép chừng này, và nhanh hết cỡ khi sát tới chừng kia.
const EDGE := 26.0
const EDGE_FULL := 6.0
## Thời gian để vận tốc đuổi kịp, tính bằng giây: lúc lấy đà, lúc dừng, và lúc trôi thêm sau khi thả tay.
const START := 0.075
const STOP := 0.055
const COAST := 0.16
const FASTEST_THROW := 2600.0
## Tay run lúc bấm thì chuột nhích chừng này là cùng.
const SLIP := 9.0
const CLOSEST := 1.25
const WIDEST := 0.34
## Độ phóng quen dùng ở chặng nuôi đàn.
const NEAR := 0.62
## Một nấc lăn chuột đổi độ phóng chừng này, tính theo logarit.
const NOTCH := 0.17
const ZOOM_EASE := 0.07
## Hình nào lâu hơn chừng này giây thì chỉ tính chừng này, để máy khựng không làm bản đồ nhảy.
const LONGEST := 0.05
const WAYS: Dictionary[Key, Vector2] = {
	KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN,
	KEY_A: Vector2.LEFT, KEY_D: Vector2.RIGHT, KEY_W: Vector2.UP, KEY_S: Vector2.DOWN}

## Người chơi tắt được phần đẩy mép.
var push_edges: bool = true
var _stage: Stage
## Vận tốc của khung nhìn, điểm màn hình mỗi giây.
var _speed: Vector2
var _coasting: bool = false
var _beat: float = 1.0 / 60.0
var _mouse: Vector2
## Chuột thật đã nhúc nhích và còn trong cửa sổ.
var _mouse_here: bool = false
var _button: int = 0
var _pressed_at: Vector2
var _by_touch: bool = false
var _dragging: bool = false
## Chỗ trong biển đang bị tay giữ.
var _held: Vector2
var _pulled: Vector2
var _throw: Vector2
var _fingers: Dictionary[int, Vector2] = {}
var _wanted_zoom: float = 0.0
var _zoom_at: Vector2
var _last_notch: float = -1.0


func setup(stage: Stage) -> void:
	_stage = stage
	# Lái xong rồi máy quay mới đứng vào chỗ, sau đó mọi thứ khác mới vẽ theo
	process_priority = -20


## Đang lia, đang kéo hoặc đang phóng.
func moving() -> bool:
	return _dragging or _speed != Vector2.ZERO or _wanted_zoom > 0.0


## Buông hết: đổi cửa sổ, mở menu, hay game cần máy cho cảnh truyện.
func let_go() -> void:
	_button = 0
	_dragging = false
	_fingers.clear()
	_speed = Vector2.ZERO
	_wanted_zoom = 0.0


func _notification(what: int) -> void:
	if what in [NOTIFICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		let_go()
	if what in [NOTIFICATION_WM_MOUSE_EXIT, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_mouse_here = false


func _process(delta: float) -> void:
	if _stage == null:
		return
	if not _stage.steerable():
		_speed = Vector2.ZERO
		_wanted_zoom = 0.0
		if _dragging:
			let_go()
		return
	# Tua nhanh là chuyện của cảnh diễn. Đo lệch vài phần nghìn giây giữa hai hình thì san cho đều
	_beat = lerpf(_beat, clampf(delta / Engine.time_scale, 0.001, LONGEST), 0.25)
	if _dragging:
		_drag()
		return
	var want := (_edges() + _keys()).limit_length(1.0) * SPEED
	if want != Vector2.ZERO:
		_coasting = false
	var ease_ := START if want != Vector2.ZERO else (COAST if _coasting else STOP)
	_speed = want + (_speed - want) * exp(-_beat / ease_)
	if want == Vector2.ZERO and _speed.length() < 6.0:
		_speed = Vector2.ZERO
	if _speed != Vector2.ZERO:
		var sea := _stage.take_helm()
		var before := sea.look
		sea.look = sea.fit(before + _speed * _beat / sea.zoom)
		# Đụng mép bản đồ thì hết đà về phía đó
		if is_equal_approx(sea.look.x, before.x):
			_speed.x = 0.0
		if is_equal_approx(sea.look.y, before.y):
			_speed.y = 0.0
	if _wanted_zoom > 0.0:
		_ease_zoom()


func _ease_zoom() -> void:
	var sea := _stage.take_helm()
	var next := exp(lerpf(log(sea.zoom), log(_wanted_zoom), 1.0 - exp(-_beat / ZOOM_EASE)))
	if absf(next / _wanted_zoom - 1.0) < 0.002:
		next = _wanted_zoom
		_wanted_zoom = 0.0
	_zoom_to(sea, next)


## Phóng mà chỗ nằm dưới con trỏ vẫn nằm yên dưới con trỏ.
func _zoom_to(sea: SeaView, next: float) -> void:
	var off := _zoom_at - sea.get_viewport_rect().size * 0.5
	var spot := sea.look + off / sea.zoom
	sea.zoom = clampf(next, sea.least_zoom(), CLOSEST)
	sea.look = sea.fit(spot - off / sea.zoom)
	_stage.own_zoom = sea.zoom


func _drag() -> void:
	var sea := _stage.take_helm()
	var half := sea.get_viewport_rect().size * 0.5
	sea.look = sea.fit(_held - (_mouse - half) / sea.zoom)
	# Kéo quá mép bản đồ rồi kéo ngược lại thì phải ăn ngay
	_held = sea.look + (_mouse - half) / sea.zoom
	_throw = _throw.lerp(-_pulled / _beat, 0.35)
	_pulled = Vector2.ZERO


## Chuột đang đẩy vào mép nào, và mạnh tới đâu.
func _edges() -> Vector2:
	if not push_edges or not _mouse_here or _button != 0 or get_viewport().gui_get_hovered_control() is BaseButton:
		return Vector2.ZERO
	var far := get_viewport().get_visible_rect().size - _mouse
	return Vector2(_push(far.x) - _push(_mouse.x), _push(far.y) - _push(_mouse.y))


static func _push(gap: float) -> float:
	return clampf((EDGE - gap) / (EDGE - EDGE_FULL), 0.0, 1.0)


func _keys() -> Vector2:
	var way := Vector2.ZERO
	# Ctrl W, Ctrl S là phím của trình duyệt
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_ALT):
		return way
	# Đang gõ tên thì chữ a, s, d, w là chữ
	if get_viewport().gui_get_focus_owner() is LineEdit:
		return way
	for key in WAYS:
		if Input.is_physical_key_pressed(key):
			way += WAYS[key]
	return way.limit_length(1.0)


# --- Chuột và ngón tay -----------------------------------------------------------

## Đi trước giao diện, để đang kéo mà lướt qua một cái nút thì bản đồ không bị khựng.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_here = event.device != InputEvent.DEVICE_ID_EMULATION
		if _fingers.size() < 2:
			_moved((event as InputEventMouseMotion).position)
	elif event is InputEventMouseButton and not event.pressed and event.button_index == _button:
		_released((event as InputEventMouseButton).position)
	elif event is InputEventScreenTouch and not event.pressed:
		_fingers.erase(event.index)
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		_pinch(event.index, (event as InputEventScreenDrag).position)


## Chỉ nhận cú nhấn nào không rơi vào nút.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				if _button == 0:
					_button = event.button_index
					_pressed_at = event.position
					_mouse = event.position
					_by_touch = event.device == InputEvent.DEVICE_ID_EMULATION
					# Nhấn xuống là bản đồ đang trôi dừng lại
					_speed = Vector2.ZERO
			MOUSE_BUTTON_WHEEL_UP:
				_notch(1.0, event.position)
			MOUSE_BUTTON_WHEEL_DOWN:
				_notch(-1.0, event.position)
	elif event is InputEventMagnifyGesture:
		_scale((event as InputEventMagnifyGesture).factor, event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_fingers[event.index] = event.position
		if _fingers.size() == 2:
			# Ngón thứ hai chạm xuống: không phải bấm, cũng không phải kéo nữa
			_button = 0
			_dragging = false


func _moved(to: Vector2) -> void:
	var by := to - _mouse
	_mouse = to
	if _button == 0:
		return
	if _dragging:
		_pulled += by
	elif to.distance_to(_pressed_at) > SLIP and _stage != null and _stage.steerable():
		var sea := _stage.take_helm()
		_dragging = true
		_wanted_zoom = 0.0
		_held = sea.look + (to - sea.get_viewport_rect().size * 0.5) / sea.zoom
		_pulled = Vector2.ZERO
		_throw = Vector2.ZERO


func _released(at: Vector2) -> void:
	var button := _button
	_button = 0
	if _dragging:
		_dragging = false
		_coasting = true
		_speed = _throw.limit_length(FASTEST_THROW) if _throw.length() > 90.0 else Vector2.ZERO
	elif button == MOUSE_BUTTON_LEFT:
		clicked.emit(at, _by_touch)


## Bàn rê gửi hàng chục nấc mỗi giây, chuột thật chỉ vài nấc. Nấc càng dày thì mỗi nấc càng nhỏ.
func _notch(way: float, at: Vector2) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var part := clampf((now - _last_notch) / 0.05, 0.12, 1.0)
	_last_notch = now
	_scale(exp(NOTCH * way * part), at)


func _scale(by: float, at: Vector2) -> void:
	if _stage == null or not _stage.steerable():
		return
	var sea := _stage.take_helm()
	_wanted_zoom = clampf((_wanted_zoom if _wanted_zoom > 0.0 else sea.zoom) * by, sea.least_zoom(), CLOSEST)
	_zoom_at = at


## Hai ngón: khoảng cách giữa hai ngón là độ phóng, điểm giữa hai ngón là chỗ đang giữ.
func _pinch(index: int, to: Vector2) -> void:
	if _fingers.size() < 2 or not _stage.steerable():
		_fingers[index] = to
		return
	var before: Array = _fingers.values()
	_fingers[index] = to
	var after: Array = _fingers.values()
	var sea := _stage.take_helm()
	_wanted_zoom = 0.0
	_zoom_at = (before[0] + before[1]) * 0.5
	_zoom_to(sea, sea.zoom * after[0].distance_to(after[1]) / maxf(before[0].distance_to(before[1]), 1.0))
	sea.look = sea.fit(sea.look - ((after[0] + after[1]) * 0.5 - _zoom_at) / sea.zoom)
