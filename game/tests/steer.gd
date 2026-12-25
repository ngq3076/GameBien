extends SceneTree
## Lia map như tay người: đẩy mép, kéo, lăn chuột, chụm ngón, phím, bản đồ nhỏ, phao. Đo xem máy có mượt và có tự đi không.
##
## godot --headless --path game --fixed-fps 60 --script res://tests/steer.gd
## Luật cần giữ nằm ở docs/features/goc-nhin/design.md.

const MIDDLE := Vector2(700.0, 330.0)
const RIGHT := Vector2(1279.0, 330.0)
const FRAME := 1.0 / 60.0

var _run: SecondRun
var _sea: SeaView
var _tried := 0
var _bad := 0


func _initialize() -> void:
	Progress.file = "user://tien-do-lia.cfg"
	SaveGame.file = "user://luu-lia.json"
	PauseMenu.file_path = "user://lua-chon-lia.cfg"
	Lens.pace.filming = true
	_go()


func _go() -> void:
	await _open("second:3")
	await _stays_put()
	await _edges()
	await _keys()
	await _drags()
	await _zooms()
	await _fingers()
	await _corners()
	await _short_cuts()
	await _seasons()
	await _alone()
	print("bấm thử lia map %d phép: %d lỗi" % [_tried, _bad])
	quit(1 if _bad > 0 else 0)


func _open(where: String) -> void:
	await Situations.arrive(self, where)
	_run = current_scene as SecondRun
	_sea = current_scene.stage.sea
	await _wait(4.0)


func _ok(good: bool, what: String) -> void:
	_tried += 1
	if not good:
		_bad += 1
		print("LỖI [lia map] " + what)


func _wait(seconds: float) -> void:
	for i in roundi(seconds / FRAME):
		await process_frame


## Về một khung quen, xa mọi mép bản đồ.
func _center() -> void:
	Hand.move(self, MIDDLE)
	while _run.helm.moving():
		await process_frame
	await process_frame
	_run.stage.go_to(Vector2(1900.0, 1100.0), 0.8)
	await _wait(2.0)


## Vận tốc của khung nhìn qua từng hình, tính bằng điểm màn hình mỗi giây.
func _speeds(seconds: float) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var last := _sea.camera.position
	for i in roundi(seconds / FRAME):
		await process_frame
		found.append((_sea.camera.position - last) * _sea.camera.zoom.x / FRAME)
		last = _sea.camera.position
	return found


## Vận tốc đổi nhiều nhất giữa hai hình liền nhau.
static func _roughest(speeds: Array[Vector2]) -> float:
	var worst := speeds[0].length()
	for i in range(1, speeds.size()):
		worst = maxf(worst, speeds[i].distance_to(speeds[i - 1]))
	return worst


## Chỗ trong biển nằm dưới một điểm của màn hình.
func _under(at: Vector2) -> Vector2:
	return _sea.camera.position + (at - root.get_visible_rect().size * 0.5) / _sea.camera.zoom.x


## Phao ở mép màn hình được đặt giữa hình, nên nó đi sau biển nếu máy quay dời muộn (L-009).
func _late() -> float:
	var worst := 0.0
	for one in _run._hud.beacons:
		worst = maxf(worst, (one.spot as Vector2).distance_to(_sea.camera.get_canvas_transform() * (one.at as Vector2)))
	return worst


# --- Không ai đụng thì đứng yên -------------------------------------------------------

func _stays_put() -> void:
	var before := _sea.camera.position
	await _wait(1.0)
	_ok(_sea.camera.position == before, "chưa ai đụng chuột mà máy tự đi")
	for i in 150:
		Hand.move(self, MIDDLE + Vector2(sin(i * 0.05) * 430.0, cos(i * 0.037) * 210.0))
		await process_frame
	_ok(_sea.camera.position == before, "rê chuột giữa màn hình mà máy đi mất %.0f điểm" % _sea.camera.position.distance_to(before))
	# Đặt lệnh cho cả ba nhóm, đổi nhóm bằng phím: nhóm đang thấy thì máy không nhúc nhích
	_run.stage.toggle_wide()
	await _wait(1.5)
	before = _sea.camera.position
	for i in 3:
		var goal: String = _run.turn.reach(_run.state, _run.lead)[0]
		_run.press(goal)
		await _wait(0.4)
	_ok(not _run.orders.is_empty(), "bấm vào ô mà không đặt được lệnh")
	_ok(_sea.camera.position == before, "đặt lệnh xong máy tự bay %.0f điểm" % _sea.camera.position.distance_to(before))


# --- Đẩy mép -------------------------------------------------------------------------

func _edges() -> void:
	await _center()
	Hand.move(self, RIGHT)
	var speeds := await _speeds(0.7)
	_ok(absf(speeds[-1].x - Helm.SPEED) < 25.0, "đẩy sát mép phải chạy %.0f điểm mỗi giây, đang chạy %.0f" % [Helm.SPEED, speeds[-1].x])
	_ok(_roughest(speeds) < Helm.SPEED * 0.25, "lấy đà giật %.0f điểm mỗi giây trong một hình" % _roughest(speeds))
	_ok(speeds[12].x > Helm.SPEED * 0.85, "sau 0,2 giây mới được %.0f, chậm quá" % speeds[12].x)
	# Chữ trên biển phải đi cùng biển, trong cùng một hình
	var captions := _run.stage.preview.captions.transform
	_ok((captions * _sea.camera.position).distance_to(root.get_visible_rect().size * 0.5) < 0.05, "đang lia mà chữ lệch khỏi biển %.1f điểm" % (captions * _sea.camera.position).distance_to(root.get_visible_rect().size * 0.5))
	var late := _late()
	_ok(late < 0.05, "đang lia mà tên chỗ ở mép màn hình đi sau biển %.1f điểm" % late)
	Hand.move(self, MIDDLE)
	speeds = await _speeds(0.5)
	_ok(_roughest(speeds) < Helm.SPEED * 1.0 and speeds[1].x < Helm.SPEED and speeds[1].x > 200.0, "rời mép mà máy đứng khựng lại ngay")
	_ok(speeds[-1] == Vector2.ZERO, "rời mép nửa giây rồi mà máy vẫn trôi")
	# Càng xa mép càng chậm
	await _center()
	Hand.move(self, Vector2(1280.0 - Helm.EDGE * 0.6, 330.0))
	speeds = await _speeds(0.5)
	_ok(speeds[-1].x > 60.0 and speeds[-1].x < Helm.SPEED * 0.8, "vừa chạm mép mà đã chạy %.0f" % speeds[-1].x)
	# Rời cửa sổ thì dừng
	Hand.move(self, RIGHT)
	await _wait(0.2)
	root.propagate_notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	await _wait(0.5)
	_ok(not _run.helm.moving(), "chuột rời cửa sổ mà bản đồ vẫn trôi")
	# Tua nhanh thì tay lia vẫn như thường
	await _center()
	Engine.time_scale = SecondRun.FAST
	Hand.move(self, RIGHT)
	await _wait(0.4)
	speeds = await _speeds(0.2)
	_ok(absf(speeds[-1].x - Helm.SPEED) < Helm.SPEED * 0.05 or absf(speeds[-1].x * SecondRun.FAST - Helm.SPEED) < 40.0, "tua nhanh thì tay lia chạy %.0f" % speeds[-1].x)
	Engine.time_scale = 1.0
	# Máy khựng nửa giây
	var before := _sea.camera.position
	_run.helm._process(0.5)
	_ok(absf(_sea.look.x - before.x) * _sea.zoom <= Helm.SPEED * Helm.LONGEST + 1.0, "máy khựng một hình mà bản đồ nhảy %.0f điểm" % (absf(_sea.look.x - before.x) * _sea.zoom))
	# Trên nút sát mép thì không lia
	await _center()
	var button := _run._panel._next.get_global_rect()
	Hand.move(self, Vector2(button.end.x - 0.5, button.get_center().y))
	await _wait(0.4)
	_ok(not _run.helm.moving(), "chuột đang ở trên nút mà bản đồ vẫn lia")
	# Tắt phần đẩy mép
	_run.helm.push_edges = false
	Hand.move(self, RIGHT)
	await _wait(0.4)
	_ok(not _run.helm.moving(), "đã tắt đẩy mép mà vẫn lia")
	_run.helm.push_edges = true


func _keys() -> void:
	await _center()
	for key: Key in [KEY_D, KEY_RIGHT]:
		var before := _sea.camera.position
		Hand.hold(key, true)
		await _wait(0.4)
		Hand.hold(key, false)
		await _wait(0.4)
		_ok(_sea.camera.position.x > before.x + 200.0 and not _run.helm.moving(), "phím %s không lia được, hoặc thả ra không dừng, đi được %.0f" % [OS.get_keycode_string(key), _sea.camera.position.x - before.x])


# --- Kéo ------------------------------------------------------------------------------

func _drags() -> void:
	for button: MouseButton in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		await _center()
		var orders := str(_run.orders)
		var from := _run.stage.get_canvas_transform() * _run.stage.flocks[2].center if button == MOUSE_BUTTON_LEFT else MIDDLE
		from = from.clamp(Vector2(420.0, 200.0), Vector2(900.0, 480.0))
		Hand.move(self, from)
		Hand.press(self, from, true, button)
		var worst := 0.0
		var held := Vector2.INF
		for i in 40:
			var at := from + Vector2(-i * 6.0, i * 3.0)
			Hand.move(self, at)
			await process_frame
			await process_frame
			if _run.helm._dragging:
				held = _under(at) if held == Vector2.INF else held
				worst = maxf(worst, _under(at).distance_to(held))
		_ok(held != Vector2.INF and worst < 1.0, "kéo mà chỗ đang giữ trượt khỏi con trỏ %.1f điểm" % worst)
		Hand.press(self, from + Vector2(-240.0, 120.0), false, button)
		await _wait(0.05)
		_ok(str(_run.orders) == orders, "kéo bản đồ mà bị tính là đặt lệnh")
		var speeds := await _speeds(1.0)
		_ok(speeds[-1] == Vector2.ZERO, "thả tay một giây rồi mà bản đồ vẫn trôi")
	# Tay run vẫn là bấm
	await _center()
	var clicks := [0]
	_run.helm.clicked.connect(func(_at: Vector2, _by_touch: bool) -> void: clicks[0] += 1)
	Hand.move(self, MIDDLE)
	Hand.press(self, MIDDLE, true)
	Hand.move(self, MIDDLE + Vector2(5.0, 3.0))
	Hand.press(self, MIDDLE + Vector2(5.0, 3.0), false)
	await process_frame
	_ok(clicks[0] == 1, "tay run vài điểm lúc bấm thì không nhận bấm")
	# Mở menu giữa lúc kéo
	Hand.press(self, MIDDLE, true)
	Hand.move(self, MIDDLE + Vector2(60.0, 0.0))
	await process_frame
	_run._menu.toggle()
	await process_frame
	_run._menu.toggle()
	var before := _sea.camera.position
	Hand.move(self, MIDDLE + Vector2(-90.0, 0.0))
	await _wait(0.1)
	_ok(_sea.camera.position == before and not _run.helm.moving(), "mở menu lúc đang kéo thì quay lại bản đồ vẫn dính vào chuột")
	Hand.press(self, MIDDLE, false)


# --- Phóng ----------------------------------------------------------------------------

func _zooms() -> void:
	await _center()
	var at := Vector2(820.0, 260.0)
	Hand.move(self, at)
	await process_frame
	var spot := _under(at)
	var worst := 0.0
	for way: int in [2, -3]:
		Hand.wheel(self, at, way)
		for i in 40:
			await process_frame
			worst = maxf(worst, _under(at).distance_to(spot))
	_ok(worst < 1.5, "lăn chuột mà chỗ dưới con trỏ trôi mất %.1f điểm" % worst)
	for i in 30:
		Hand.wheel(self, at, 1)
		await _wait(0.1)
		OS.delay_msec(4)
	_ok(_sea.camera.zoom.x <= Helm.CLOSEST + 0.001, "lại gần quá mức cho phép")
	_run.stage.toggle_wide()
	await _wait(1.6)
	_ok(_run.stage.wide(), "Toàn cảnh mà không lùi ra hết cỡ")
	var near := _run.stage._near_frame
	_run.stage.toggle_wide()
	await _wait(1.6)
	_ok(_sea.camera.position.distance_to(near.look) < 3.0 and absf(_sea.camera.zoom.x - near.zoom) < 0.01, "tắt Toàn cảnh mà không về khung cũ")


func _fingers() -> void:
	await _center()
	var clicks := [0]
	_run.helm.clicked.connect(func(_at: Vector2, _by_touch: bool) -> void: clicks[0] += 1)
	var a := Vector2(560.0, 300.0)
	var b := Vector2(760.0, 360.0)
	Hand.finger(self, 0, a, "down")
	Hand.finger(self, 1, b, "down")
	await process_frame
	var spot := _under((a + b) * 0.5)
	var close := _sea.camera.zoom.x
	for i in 20:
		a += Vector2(-4.0, -1.0)
		b += Vector2(4.0, 1.0)
		Hand.finger(self, 0, a, "move")
		Hand.finger(self, 1, b, "move")
		await process_frame
	await process_frame
	_ok(_sea.camera.zoom.x > close * 1.3, "chụm hai ngón mà không phóng được, đang %.2f lần" % (_sea.camera.zoom.x / close))
	_ok(_under((a + b) * 0.5).distance_to(spot) < 4.0, "chụm hai ngón mà chỗ giữa hai ngón trôi mất")
	Hand.finger(self, 1, b, "up")
	Hand.finger(self, 0, a, "up")
	await _wait(0.2)
	_ok(clicks[0] == 0, "nhấc hai ngón ra mà bị tính là bấm")
	# Một ngón
	var before := _sea.camera.position
	Hand.finger(self, 0, MIDDLE, "down")
	for i in 12:
		Hand.finger(self, 0, MIDDLE + Vector2(-i * 12.0, 0.0), "move")
		await process_frame
	Hand.finger(self, 0, MIDDLE + Vector2(-132.0, 0.0), "up")
	await _wait(0.6)
	_ok(_sea.camera.position.x > before.x + 60.0 and clicks[0] == 0, "kéo một ngón mà bản đồ không đi, hoặc bị tính là bấm")
	Hand.touch(self, MIDDLE)
	await process_frame
	_ok(clicks[0] == 1, "chạm một cái mà không nhận")


# --- Mép bản đồ, cỡ cửa sổ ---------------------------------------------------------------

func _corners() -> void:
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1720, 720), Vector2i(1000, 800)]:
		root.size = size
		await _wait(0.2)
		for close: float in [0.2, 0.7]:
			_run.stage.go_to(Vector2(1900.0, 1100.0), maxf(close, _sea.least_zoom()))
			await _wait(0.8)
			var screen := root.get_visible_rect().size
			for corner: Vector2 in [Vector2(1.0, 1.0), Vector2(screen.x - 1.0, 1.0), screen - Vector2.ONE, Vector2(1.0, screen.y - 1.0)]:
				Hand.move(self, corner)
				await _wait(2.6)
				var out := _sea.camera.position.distance_to(_sea.fit(_sea.camera.position))
				_ok(out < 0.5, "góc nhìn ra ngoài bản đồ %.0f điểm ở cửa sổ %s" % [out, size])
				var before := _sea.camera.position
				await _wait(0.2)
				_ok(_sea.camera.position.distance_to(before) < 0.5, "tới mép bản đồ rồi mà máy còn rung")
			Hand.move(self, MIDDLE)
	root.size = Vector2i(1280, 720)
	await _wait(0.3)


# --- Bản đồ nhỏ, phao, phím 1 2 3, F ------------------------------------------------------

func _short_cuts() -> void:
	var small: MiniMap = _run._hud.get_children().filter(func(one: Node) -> bool: return one is MiniMap)[0]
	await _center()
	var goal := Vector2(2700.0, 700.0)
	Hand.click(self, small.get_global_rect().position + goal * small._scale())
	var speeds := await _speeds(1.4)
	_ok(_sea.camera.position.distance_to(goal) < 25.0, "bấm bản đồ nhỏ mà tới %s, đáng ra %s" % [_sea.camera.position.round(), goal])
	_ok(_roughest(speeds) < 300.0, "máy tự bay mà giật %.0f điểm mỗi giây trong một hình" % _roughest(speeds))
	for i in 3:
		_run.stage.go_to(Vector2(3400.0, 1900.0), 1.2)
		await _wait(1.4)
		Hand.key([KEY_1, KEY_2, KEY_3][i])
		await _wait(1.4)
		_ok(_run.lead == i and _run.stage.sees_lead(), "bấm phím %d mà không thấy nhóm đó" % (i + 1))
	_run.stage.go_to(Vector2(3400.0, 1900.0), 1.2)
	await _wait(1.4)
	var afloat := _run._hud._afloat.duplicate()
	_ok(afloat.size() >= 4, "ba nhóm và tổ đều ở ngoài khung mà chỉ có %d phao" % afloat.size())
	for i in afloat.size():
		for j in i:
			_ok(afloat[i].pin.distance_to(afloat[j].pin) > 40.0, "hai phao đè lên nhau")
	for one: Dictionary in _run._hud.beacons:
		_ok(one.spot.distance_to(_run.stage.get_canvas_transform() * (one.at as Vector2)) < 0.01, "phao đi sau biển một hình")
	if not afloat.is_empty():
		Hand.click(self, afloat[0].pin)
		await _wait(1.4)
		_ok(_sees(afloat[0].at), "bấm phao mà không tới nơi")
	_run.stage.go_to(Vector2(3400.0, 1900.0), 1.2)
	await _wait(1.0)
	Hand.key(KEY_F)
	await _wait(1.4)
	_ok(_run.stage.sees_lead(), "bấm F mà không về nhóm đang chọn")


func _sees(at: Vector2) -> bool:
	return root.get_visible_rect().has_point(_run.stage.get_canvas_transform() * at)


# --- Qua mùa ---------------------------------------------------------------------------

func _seasons() -> void:
	# Không đụng gì: diễn xong máy phải đứng đúng khung cũ
	for i in 2:
		await _center()
		var before := _sea.camera.position
		_run.ask_tip()
		_run.end_season()
		while _run.busy:
			await process_frame
		await _wait(2.5)
		_ok(_sea.camera.position.distance_to(before) < 2.0, "qua mùa xong góc nhìn lệch khỏi khung cũ %.0f điểm" % _sea.camera.position.distance_to(before))
	# Lia trong lúc mùa đang diễn: máy là của người chơi, không bị giật về
	await _center()
	_run.end_season()
	await _wait(0.3)
	Hand.move(self, RIGHT)
	await _wait(0.4)
	Hand.move(self, MIDDLE)
	await _wait(0.4)
	var mine := _sea.camera.position
	while _run.busy:
		await process_frame
	await _wait(1.5)
	_ok(_sea.camera.position == mine, "đang lia lúc diễn mùa mà bị kéo đi %.0f điểm" % _sea.camera.position.distance_to(mine))


## Chặng một: máy đi theo đàn, người chơi lia thì thôi theo, qua mùa thì theo lại.
func _alone() -> void:
	SaveGame.clear()
	await _open("first:5")
	var game: FirstMinutes = current_scene
	var before := _sea.camera.position
	for i in 90:
		Hand.move(self, MIDDLE + Vector2(sin(i * 0.05) * 430.0, cos(i * 0.037) * 200.0))
		await process_frame
	_ok(_sea.camera.position.distance_to(before) < 0.5, "chặng một: rê chuột mà máy đi mất %.0f điểm" % _sea.camera.position.distance_to(before))
	Hand.move(self, RIGHT)
	await _wait(0.5)
	Hand.move(self, MIDDLE)
	await _wait(1.0)
	_ok(_sea.camera.position.x > before.x + 200.0, "chặng một: lia xong bị kéo về")
	game.press(game.state.group_at)
	while game._busy:
		await process_frame
	await _wait(1.5)
	_ok(game.stage._sees(game.stage.cells.center), "chặng một: qua mùa mà máy không theo đàn")
