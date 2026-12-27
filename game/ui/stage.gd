class_name Stage
extends Node2D
## Sân khấu: giữ mọi lớp hình, đèn, máy quay và tiếng, rồi diễn lại những gì luật báo về.
##
## Sân khấu chỉ đọc bản đồ và trạng thái, không bao giờ đổi chúng.

## Vừa diễn xong một chuyện trong báo cáo, để bảng góc trái đổi theo đúng lúc.
signal told(one: Dictionary)

const NOISE := preload("res://art/water/noise.png")
const SWIM_SECONDS := 1.35
const NORMAL_ZOOM := 0.78
const CLOSE_ZOOM := 1.5
## Tên Kẻ Nuốt nằm ngay trước mõm nó.
const BOSS_NAME := Vector2(-1040.0, -30.0)
## Lề của phần nhìn rõ, không bị bảng, nút và khung lời dẫn che: trái, trên, phải, dưới, tính bằng điểm màn hình.
const CLEAR := Vector4(70.0, 130.0, 70.0, 190.0)

var turn: Turn
var state: RunState
var hud: Hud

var sea := SeaView.new()
var preview := PreviewView.new()
var drifters := DrifterView.new()
var currents := CurrentView.new()
var blood := BloodView.new()
## Nọc của Hoa Nọc, vẽ như máu mà khác màu.
var venom := BloodView.new()
## Mỗi nhóm một hình. Lượt đầu chỉ có một.
var flocks: Array[CellGroupView] = []
## Nhóm đang được chọn, máy quay và lời dẫn đi theo nhóm này.
var lead: int = 0
var cells: CellGroupView:
	get: return flocks[lead] if lead < flocks.size() else null
var school := SchoolView.new()
var nest := NestView.new()
var sound := SoundBoard.new()
var packs: Dictionary[String, LeechPackView] = {}
var fish: FishView
## Kẻ Nuốt nằm chắn Cửa Vực. null là nó chưa trồi lên.
var boss: StuckBossView
## Gọi khi một nhóm vừa mọc thân hoặc lên phái, để màn hiện thẻ mừng. Cảnh đợi thẻ cất rồi mới diễn tiếp.
var cheer: Callable

## 1 là màn hình đen hẳn.
var dark: float = 1.0
## Người chơi tắt được rung và chớp.
var motion: bool = true
var eaten: int = 0
## Đang diễn dở một mùa thì không vẽ viền các ô đi được.
var playing: bool = true
var over: bool = false
var hover: String = ""
## Chỗ vừa bấm. Trong ô có hai con mồi thì ăn con được bấm, không phải con gần nhất.
var aim: Vector2 = Vector2.INF
## Đang chiếu cảnh truyện, người chơi khoan được lia.
var hold_camera: bool = false
## Trong mùa này người chơi đã tự dời máy, nên game thôi dời.
var steered: bool = false
## Độ phóng người chơi tự chọn, 0 là chưa chọn bao giờ.
var own_zoom: float = 0.0
## Người dẫn đường đang chỉ vào ô nào. Guide.EAT là con mồi gần nhất, "me" là đàn, rỗng là không chỉ.
var point_at: String = ""
## Ô mà lời dẫn đang nói tới, máy quay giữ cho nó nằm trong màn hình.
var show_at: String = ""
var guided: bool = true

## Khung của người chơi, giữ lại trong lúc game mượn máy. Rỗng là không mượn.
var _kept: Dictionary = {}
## Khung trước lúc bấm Toàn cảnh.
var _near_frame: Dictionary = {}
## Đã tới lượt người chơi lần nào chưa.
var _opened: bool = false
## Đang trôi chậm sau màn đầu.
var _wandering: bool = false
var _said: Dictionary[String, bool] = {}
## Cảnh truyện đang gọi tên những gì, rỗng là không.
var _names: String = ""
var _clock: float = 0.0
var _hurt: float = 0.0
## Lớp màu cuối nằm trên tấm kính, sân khấu chỉ vặn các núm của nó.
var grade: ShaderMaterial


func setup(rules: Turn, start: RunState, screen: Hud) -> void:
	turn = rules
	state = start
	hud = screen
	var board := turn.board
	_layer(sea, 0)
	sea.setup(board)
	sea.lip = Vector4(60.0, 110.0, 60.0, 170.0)
	_layer(currents, 1)
	currents.setup(board)
	_layer(nest, 1)
	nest.position = board.position(board.data.nest)
	var light := Node2D.new()
	_layer(light, 2)
	sea.add_shafts(light, board.position("open_sky"), 1250.0, 1.0)
	sea.add_shafts(light, board.position("sun_step"), 700.0, 0.7)
	sea.add_shafts(light, board.position("warm_pool") + Vector2(-60.0, -80.0), 900.0, 0.35)
	_layer(preview, 3)
	preview.setup(board)
	_layer(drifters, 4)
	drifters.setup(board, state.prey)
	_layer(blood, 5)
	blood.setup(board, NOISE)
	_layer(venom, 5)
	venom.setup(board, NOISE, true)
	for hunter in state.hunters:
		var pack := LeechPackView.new()
		_layer(pack, 6)
		pack.setup(hunter, board.position(hunter.at), NOISE)
		packs[hunter.id] = pack
	for i in state.groups.size():
		_add_flock(i)
	_layer(school, 8)
	school.setup(board.position("open_sky"))
	var near := Node2D.new()
	_layer(near, 12)
	sea.add_snow(near)
	add_child(sound)
	if board.is_trip():
		seat_boss(true)


## Kẻ Nuốt ở Cửa Vực. stuck là đã mắc kẹt sẵn, không thì còn ở dưới đáy hố.
func seat_boss(stuck: bool) -> void:
	boss = StuckBossView.new()
	_layer(boss.rim, 8)
	_layer(boss, 9)
	boss.place(turn.board.position("abyss_door"), NOISE)
	if stuck:
		boss.settle()


func _add_flock(index: int) -> void:
	var flock := CellGroupView.new()
	_layer(flock, 7)
	var group := state.groups[index]
	var alone := turn.board.is_first_run()
	var form := Trips.number(turn.board.data.body) if turn.board.is_trip() else index + 1
	flock.setup(turn.board.position(group.at), NOISE, group.size, 0 if alone else form, alone or group.leader != "")
	flock.title = group.leader
	flock.wear(group.body, group.kin)
	flocks.append(flock)


func many() -> bool:
	return not turn.board.is_first_run()


## Đặt lại mọi thứ trên màn hình cho đúng bằng một trạng thái khác, dùng khi lùi lại một mùa.
func resync(to: RunState) -> void:
	state = to
	for flock in flocks:
		flock.queue_free()
	flocks.clear()
	for i in state.groups.size():
		_add_flock(i)
	for hunter in state.hunters:
		packs[hunter.id].set_mood(hunter.mood)
		packs[hunter.id].travel(PackedVector2Array([packs[hunter.id].center, den(hunter)]), 0.5)
	if is_instance_valid(fish):
		fish.queue_free()
	if not state.fish.is_empty():
		for entry: Dictionary in turn.board.data.wounded_fish:
			if entry.id == state.fish.id:
				fish = FishView.new()
				fish.setup(turn.board.position(entry.path[state.fish.step]), 0.0, NOISE)
				_layer(fish, 6)
	drifters.sync(state.prey)
	blood.reset(state.blood)
	venom.reset(state.venom)


## Bầy săn nằm ở đâu trong ô của nó. Mắc bẫy thì bị ghìm ở rìa, vì giữa ô là nhóm Hàm Cát.
func den(hunter: Dictionary) -> Vector2:
	var at := turn.board.position(hunter.at)
	return at + Vector2(0.72, 0.42) * float(turn.board.areas[hunter.at].radius) * 0.62 if hunter.mood == "held" else at


func _layer(node: Node2D, height: int) -> void:
	node.z_index = height
	add_child(node)


## Dưới lớp đen của màn chờ, lùi máy ra hết cỡ một lần để mọi thứ được vẽ sẵn, vào chơi khỏi khựng.
func warm_up() -> void:
	_film(Vector2(1920.0, 1080.0), Helm.WIDEST)
	sea.snap_camera()


## Đứng sẵn ở khung của chuyến nuôi, trước khi biển sáng lên.
func show_home() -> void:
	var home := home_frame()
	_film(home.look, home.zoom)
	sea.snap_camera()


## Sau màn đầu: biển vẫn sống, máy trôi thật chậm qua khoảng giữa bản đồ.
func wander() -> void:
	dark = 0.5
	_wandering = true
	_film(_wander_spot(), 0.62)
	sea.snap_camera()


func _wander_spot() -> Vector2:
	return Vector2(turn.board.data.size[0], turn.board.data.size[1]) * Vector2(0.42 + 0.16 * sin(_clock * 0.035), 0.42 + 0.10 * sin(_clock * 0.05 + 0.8))


func open_eyes() -> void:
	_wandering = false
	_film(cells.center, CLOSE_ZOOM)
	sea.snap_camera()
	hold_camera = false
	create_tween().tween_property(self, "dark", 0.0, 4.0).set_trans(Tween.TRANS_SINE)


## Diễn xong, trả màn hình lại cho người chơi.
func rest(choices: Array[String]) -> void:
	drifters.sync(state.prey)
	preview.offer(state.groups[lead].at, choices)
	hold_camera = false
	playing = false
	if not many():
		_kept = {}
	elif _opened:
		if boss == null or not boss.scaring:
			_give_back()
	else:
		var home := home_frame()
		_glide(home.look, home.zoom, SeaView.SLOW_GLIDE)
		_kept = {}
	_opened = true


## Bắt đầu diễn một mùa. Người chơi lia giữa chừng thì máy là của người chơi tới hết mùa.
func open_season() -> void:
	playing = true
	steered = false
	point_at = ""
	show_at = ""
	preview.clear()


# --- Máy quay ------------------------------------------------------------------

## Lúc này người chơi có được dời máy không.
func steerable() -> bool:
	return _opened and not hold_camera and not over and dark < 0.5


## Người chơi cầm lấy máy, ngay tại chỗ nó đang đứng.
func take_helm() -> SeaView:
	steered = true
	_kept = {}
	if not sea.stiff:
		sea.look = sea.camera.position
		sea.zoom = sea.camera.zoom.x
		sea.stiff = true
	return sea


## Người chơi bảo máy tới một chỗ. close là độ phóng, bỏ trống thì giữ nguyên.
func go_to(at: Vector2, close: float = 0.0) -> void:
	if not steerable():
		return
	take_helm()
	_glide(at, close if close > 0.0 else sea.zoom, SeaView.QUICK_GLIDE)


## Về khung của chuyến nuôi. Nhóm đang ở ngoài khung đó thì lùi ra thấy cả vùng. Chặng một thì về đàn, và từ đó máy lại đi theo đàn.
func look_home() -> void:
	if many():
		var home := home_frame()
		if not _within(home.look, home.zoom):
			home = whole_frame()
		go_to(home.look, home.zoom)
		return
	go_to(cells.center)
	steered = false


## Khung đứng yên suốt một chuyến, thấy đủ tổ, mồi và chỗ Bầy Mút ngủ. Thế cờ thì tự tính khung thấy mọi chỗ có chuyện.
func home_frame() -> Dictionary:
	var board := turn.board
	if board.data.has("frame"):
		return {"look": sea.fit(Vector2(board.data.frame[0], board.data.frame[1]), board.data.frame[2]), "zoom": float(board.data.frame[2])}
	# Chừa thêm phía trên tổ, đủ chỗ cho tên của nó khi cả nhóm đang ở trong
	var box := Rect2(cells.center, Vector2.ZERO).expand(nest.position + Vector2(0.0, -170.0))
	for id: String in board.areas:
		if int(state.prey.get(id, 0)) > 0:
			box = box.expand(board.position(id))
	for hunter in state.hunters:
		box = box.expand(board.position(hunter.home))
	box = box.grow(150.0)
	var room := get_viewport_rect().size - Vector2(CLEAR.x + CLEAR.z, CLEAR.y + CLEAR.w)
	var close := clampf(minf(room.x / box.size.x, room.y / box.size.y), 0.40, Helm.NEAR)
	return {"look": sea.fit(_nudge(box.get_center(), close, box, CLEAR), close), "zoom": close}


## Có thấy đàn không.
func sees_lead() -> bool:
	return _within(sea.look, sea.zoom)


func _within(look: Vector2, close: float) -> bool:
	return _nudge(look, close, Rect2(cells.center, Vector2.ZERO), CLEAR) == look


func whole_frame() -> Dictionary:
	return {"look": Vector2(1920.0, 1080.0 + 30.0 / sea.least_zoom()), "zoom": sea.least_zoom()}


func wide() -> bool:
	return sea.zoom < sea.least_zoom() + 0.02


func toggle_wide() -> void:
	if not steerable():
		return
	if wide():
		go_to(_near_frame.get("look", cells.center), _near_frame.get("zoom", Helm.NEAR))
		return
	_near_frame = _frame()
	var whole := whole_frame()
	go_to(whole.look, whole.zoom)


## Đưa cả bản đồ vào khung để đọc. Trả về khung đang xem, xem xong thì dùng put_back.
func spread_map() -> Dictionary:
	var before := _frame()
	over = true
	_look(Vector2(float(turn.board.data.size[0]), float(turn.board.data.size[1])) * 0.5, sea.least_zoom())
	return before


func put_back(before: Dictionary) -> void:
	over = false
	_look(before.look, before.zoom)


func _look(at: Vector2, close: float) -> void:
	_glide(at, close, SeaView.QUICK_GLIDE)


func _frame() -> Dictionary:
	return {"look": sea.look, "zoom": sea.zoom}


func _glide(at: Vector2, close: float, seconds: float) -> void:
	sea.stiff = false
	sea.glide = seconds
	sea.zoom = close
	sea.look = sea.fit(at)


## Cảnh truyện: máy là của đạo diễn.
func _film(at: Vector2, close: float) -> void:
	if _kept.is_empty():
		_kept = _frame()
	hold_camera = true
	_glide(at, close, 0.95)


func _give_back() -> void:
	if not _kept.is_empty():
		_glide(_kept.look, _kept.zoom, SeaView.SLOW_GLIDE)
		_kept = {}


## Chuyện lớn xảy ra ở ngoài khung thì đưa máy tới cho thấy. Đã thấy, hay người chơi đang tự lia, thì đứng yên.
func _bring_into_view(at: Vector2) -> void:
	if not many() or steered or _sees(at, -110.0 / sea.zoom):
		return
	if _kept.is_empty():
		_kept = _frame()
	_glide(at, sea.zoom, 0.42)
	await _wait(0.75)


## Mỗi chuyện mới một câu, chỉ nói một lần, nói ngay lúc vừa tới nơi.
func _words_on_arrival(here: String) -> void:
	if many():
		return
	if here in ["gravel_flat", "open_sky"] and once("at_" + here):
		hud.say(Words.of("voice", here), 2.6)
	elif packs.values().any(func(pack: LeechPackView) -> bool: return not pack.mood in ["fed", "held"] and pack.middle().distance_to(cells.center) < 620.0) and once("near_hunter"):
		hud.say(Words.of("voice", "near_hunter"), 1.6)


func once(key: String) -> bool:
	if _said.has(key):
		return false
	_said[key] = true
	return true



## 1 là có bầy còn đói ngay ô kề bên nhóm này, nửa là cách hai ô.
func threat(index: int) -> float:
	var worst := 0.0
	for hunter in state.hunters:
		if Hunters.hungry(hunter):
			worst = maxf(worst, {0: 1.0, 1: 1.0, 2: 0.45}.get(turn.board.distance(state.groups[index].at, hunter.at), 0.0))
	return worst if state.active(index) else 0.0


# --- Diễn lại một mùa ---------------------------------------------------------

func perform(report: Array[Dictionary]) -> void:
	# Máu và nọc trôi cùng một lúc, nhưng đúng chỗ của chúng trong mùa: lột xác xong thì máu mới còn nằm lại
	var drifts: Array[Dictionary] = []
	for one in report:
		if one.type in ["drift", "venom_drift"]:
			drifts.append(one)
			continue
		if not drifts.is_empty():
			await _show_drift(drifts)
			drifts = []
		Tempo.heed(one)
		await _show(one)
		told.emit(one)
	if not drifts.is_empty():
		await _show_drift(drifts)


func _show(one: Dictionary) -> void:
	match one.type:
		"move":
			if many():
				await _show_swim(one)
			else:
				await _show_move(one)
		"eat":
			await _show_eat(one)
		"split":
			await _show_split(one)
		"fish":
			await _show_fish(one)
		"hunter":
			await _show_hunter(one)
		"feast":
			await _show_feast(one)
		"attack":
			await _show_attack(one)
		"reborn":
			await _show_reborn(one)
		"heir":
			await _show_heir(one)
		"clean":
			await _show_clean(one)
		"seal":
			await _show_seal(one)
		"trap":
			await _show_trap(one)
		"caught":
			await _show_caught(one)
		"venom":
			await _show_venom(one)
		"body":
			await _show_body(one)
		"kin":
			await _show_kin(one)
		"deed":
			await _show_deed(one)
		"rouse":
			await _show_rouse(one)
		"scared":
			await _show_scared(one)
		"dazed":
			await _show_dazed(one)


## Bơi trong chuyến nuôi. Mũi Lao lao thì vọt qua cả ô ở giữa.
func _show_swim(one: Dictionary) -> void:
	if one.from == one.to:
		sound.play("wait")
		await _wait(0.45)
		return
	sound.play("move", 0.9, randf_range(0.94, 1.06))
	var way := Water.route(turn.board, [one.from, one.to] if one.via == "" else [one.from, one.via, one.to])
	if one.via != "":
		flocks[one.group].answer()
		sound.music.call_kin(Kins.LANCE)
	flocks[one.group].travel(way, SWIM_SECONDS)
	await _wait(SWIM_SECONDS + 0.05)
	# Tới sát Cửa Vực thì Kẻ Nuốt hù dọa. Không đợi nó diễn xong, người chơi đi tiếp lúc nào cũng được
	if near_boss(one.to):
		_show_menace()


## Ô này có sát chỗ Kẻ Nuốt đang mắc kẹt không.
func near_boss(area: String) -> bool:
	return boss != null and turn.board.links("abyss_door").has(area)


## Kẻ Nuốt hù dọa: máy nhích xuống vừa đủ thấy cả nhóm lẫn cái miệng, nó diễn xong mới trả máy về.
func _show_menace() -> void:
	if not steered:
		if _kept.is_empty():
			_kept = _frame()
		var box := Rect2(turn.board.position("blind_hollow"), Vector2.ZERO).expand(boss.mouth()).grow(120.0)
		_glide(_nudge(sea.look, sea.zoom, box, Vector4(60.0, 90.0, 60.0, 120.0)), sea.zoom, 0.6)
	await boss.menace(func(hard: float) -> void:
		if motion:
			sea.knock(hard))
	if not playing:
		_give_back()


func _show_move(one: Dictionary) -> void:
	if one.from == one.to:
		sound.play("wait")
		await _wait(0.35)
		return
	sound.play("move", 0.9, randf_range(0.94, 1.06))
	var sky: bool = one.to == "open_sky" and once("sky")
	if sky:
		sound.layer("sky", 0.62)
		_film(turn.board.position("open_sky") + Vector2(0.0, 60.0), 0.66)
	await cells.travel(Water.path(turn.board, one.from, one.to), SWIM_SECONDS)
	_words_on_arrival(one.to)
	if sky:
		# Chỗ duy nhất trong năm phút không có gì phải lo. Để người chơi ngắm.
		await _wait(2.6)


func _show_eat(one: Dictionary) -> void:
	var flock := flocks[one.group]
	var prey := drifters.take(one.at, aim if aim != Vector2.INF else flock.center)
	if prey.is_empty():
		return
	var spot := drifters.place(one.at, prey)
	var back := flock.center
	drifters.swallow(prey, spot)
	await flock.travel(PackedVector2Array([back, back.lerp(spot, 0.86)]), 0.55)
	eaten += 1
	flock.gulp()
	sound.play("eat_%d" % (1 + (eaten - 1) % 3))
	sound.play("blood", 0.5)
	blood.raise(one.at, spot, one.blood)
	if many():
		await _wait(0.25)
		return
	hud.food = mini(state.food if eaten % 2 == 1 else 2, 2)
	create_tween().tween_property(hud, "shown", 1.0, 1.2)
	if eaten == 1:
		hud.machine(Words.of("machine", "first_eat"))
	await _wait(0.45)


func _show_split(one: Dictionary) -> void:
	sound.play("split")
	preview.rise(flocks[one.group].center, "+1")
	await flocks[one.group].split()
	if many():
		return
	hud.cells = one.size
	hud.food = state.food
	if once("split"):
		hud.say(Words.of("voice", "split"))
		hud.machine(Words.of("machine", "split") % int(one.size))
		await _wait(0.9)
	elif int(one.size) == int(turn.hunters.kinds.first_cell.max) and once("full"):
		hud.machine(Words.of("machine", "full") % [one.size, one.size])
		await _wait(0.9)


func _show_fish(one: Dictionary) -> void:
	var to := turn.board.position(one.at)
	var path: PackedVector2Array
	if one.from == "":
		if guided:
			hud.tell(Words.of("guide", "fish" if one.at == "lower_run" else "mercy"), "")
		var from := to + Vector2(620.0, -120.0) if one.at == "lower_run" else to + Vector2(-420.0, 300.0)
		fish = FishView.new()
		fish.setup(from, (to - from).angle(), NOISE)
		_layer(fish, 6)
		path = PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(0.0, 40.0), to])
		# Trôi quá tâm ô một đoạn, để bầy săn tới nơi thì cá vẫn còn ở phía trước
		var after := Water.path(turn.board, one.at, turn.board.flows_to(one.at))
		path.append_array(after.slice(1, 11))
		_look_at([cells.center, to, turn.board.position("narrow_gap") if one.at == "lower_run" else to])
	else:
		path = PackedVector2Array([fish.body.head]) + Water.path(turn.board, one.from, one.at).slice(12)
		_look_at([cells.center, to])
	var trail := create_tween().set_loops(14)
	trail.tween_callback(func() -> void:
		if is_instance_valid(fish):
			blood.bleed(fish.body.head)).set_delay(0.12)
	await fish.travel(path, 1.7)
	sound.play("blood", 0.8)
	blood.raise(one.at, to, one.blood)
	await _wait(0.5)


func _show_hunter(one: Dictionary) -> void:
	var pack := packs[one.id]
	var seen: bool = _sees(pack.middle())
	pack.set_mood(one.mood)
	if one.mood == "follow":
		pack.sniff()
		sound.play("scent", 1.0 if seen else 0.35)
		await _wait(0.55 if seen else 0.15)
	if (one.path as Array).is_empty():
		if one.mood != "held" and pack.center.distance_to(turn.board.position(one.from)) > 5.0:
			# Vừa vùng ra khỏi bẫy thì từ rìa bơi vào giữa ô
			pack.travel(PackedVector2Array([pack.center, turn.board.position(one.from)]), 0.6)
		return
	var stops: Array = [one.from]
	stops.append_array(one.path)
	if _near(stops) and not many():
		_look_at([cells.center, turn.board.position(stops[stops.size() - 1])])
	var seconds := 0.95 + 0.55 * (one.path as Array).size()
	var way := Water.route(turn.board, stops)
	way[0] = pack.center
	if _near(stops):
		await pack.travel(way, seconds)
	else:
		pack.travel(way, seconds)
		await _wait(0.25)
	if not many() and one.from == "narrow_gap" and once("gap_open"):
		hud.say(Words.of("voice", "gap_open"), 1.8)


func _show_feast(one: Dictionary) -> void:
	var pack := packs[one.id]
	if is_instance_valid(fish):
		pack.feed(fish.body.spot(0.5, 0.0))
		await _wait(0.7)
		for bite: float in [0.34, 0.68, 1.0]:
			sound.play("bite", 0.55, 0.85)
			fish.bite(bite)
			for i in 5:
				blood.bleed(fish.body.spot(randf_range(0.3, 0.8), randf_range(-26.0, 26.0)))
			await _wait(0.42)
		fish.sink()
	pack.set_mood("fed")
	await _wait(0.4)


func _show_clean(one: Dictionary) -> void:
	var flock := flocks[one.group]
	sound.play("reborn", 0.4)
	sound.music.call_kin(Kins.ROOT)
	flock.answer()
	blood.drain(one.at, flock.center)
	preview.tap(flock.center)
	hud.say(Words.of("voice", "clean"), 1.2)
	await _wait(1.0)


## Mai Đá khép lại: một vòng đá dựng lên quanh ô, máu và bầy săn dừng ở ngoài.
func _show_seal(one: Dictionary) -> void:
	sound.play("wait", 1.0, 0.7)
	sound.music.call_kin(Kins.SHELL)
	flocks[one.group].answer()
	preview.wall(turn.board.position(one.at), float(turn.board.areas[one.at].radius))
	hud.say(Words.of("voice", "seal"), 1.2)
	await _wait(1.1)


## Hàm Cát chìm xuống nằm chờ: một vòng răng cát mở ra quanh ô.
func _show_trap(one: Dictionary) -> void:
	sound.play("wait", 1.0, 0.85)
	sound.music.call_kin(Kins.MAW)
	flocks[one.group].answer()
	preview.snare(turn.board.position(one.at), float(turn.board.areas[one.at].radius))
	hud.say(Words.of("voice", "trap"), 1.2)
	await _wait(1.0)


## Vòng răng sập lại, cả bầy săn bị ghìm ở rìa ô, không cắn được ai.
func _show_caught(one: Dictionary) -> void:
	var pack := packs[one.id]
	var at := turn.board.position(one.at)
	await _bring_into_view(at)
	preview.snare(at, float(turn.board.areas[one.at].radius), true)
	sound.play("bite", 0.7, 0.6)
	sound.music.call_kin(Kins.MAW)
	if motion:
		sea.shake = 0.4
	pack.set_mood("held")
	pack.travel(PackedVector2Array([pack.center, den({"at": one.at, "mood": "held"})]), 0.45)
	hud.say(Words.of("voice", "caught"), 1.6)
	await _wait(1.2)


## Hoa Nọc bung tua, nọc loang ra quanh nó rồi cuối mùa trôi đi.
func _show_venom(one: Dictionary) -> void:
	var flock := flocks[one.group]
	sound.play("blood", 0.7, 1.35)
	sound.music.call_kin(Kins.BLOOM)
	flock.answer()
	venom.raise(one.at, flock.center, one.level)
	hud.say(Words.of("voice", "venom"), 1.2)
	await _wait(1.2)


## Một mùa làm đúng việc: ở đúng nhà thì quầng sáng của ô chạy vào đàn, đúng việc của ngả thì đàn gợn lên một cái.
func _show_deed(one: Dictionary) -> void:
	var flock := flocks[one.group]
	if one.gain == Kins.BROKEN:
		return
	sound.play("hover", 0.9, 1.35)
	if one.gain == Kins.BODY:
		preview.gather(turn.board.position(one.at), float(turn.board.areas[one.at].radius), flock.center)
		await _wait(0.75)
	flock.answer()
	preview.tap(flock.center)
	await _wait(0.45)


## Vi khuẩn sống đủ lâu ở một nơi thì mọc thân của nơi đó.
func _show_body(one: Dictionary) -> void:
	await _bring_into_view(flocks[one.group].center)
	sound.play("split")
	flocks[one.group].wear(one.body, "")
	flocks[one.group].answer()
	await _wait(1.0)
	if cheer.is_valid():
		await cheer.call(one)


## Làm đủ việc rồi thì cả nhóm mọc lao, mọc rễ, mọc hàm, mọc mai hoặc mọc tua.
func _show_kin(one: Dictionary) -> void:
	await _bring_into_view(flocks[one.group].center)
	sound.play("split")
	sound.music.call_kin(one.kin)
	var flock := flocks[one.group]
	flock.wear(flock.body, one.kin)
	flock.answer()
	await _wait(1.0)
	if cheer.is_valid():
		await cheer.call(one)
	# Vỏ cũ rơi ra, máu loang ngay chỗ đang đứng
	for i in 14:
		blood.bleed(flock.center + Vector2.from_angle(i * TAU / 14.0) * randf_range(20.0, 70.0))
	sound.play("blood", 0.8)
	blood.raise(one.at, flock.center, one.blood)
	await _wait(0.9)


## Có đứa lột xác thì Bầy Mút đang ngủ choàng dậy.
func _show_rouse(one: Dictionary) -> void:
	var pack := packs[one.id]
	await _bring_into_view(pack.center)
	pack.set_mood("guard")
	pack.sniff()
	sound.play("scent")
	if motion:
		sea.shake = 0.35
	await _wait(1.3)


## Nọc chạm vào: cả bầy co rúm run lên rồi bỏ chạy.
func _show_scared(one: Dictionary) -> void:
	var pack := packs[one.id]
	await _bring_into_view(pack.center)
	pack.set_mood("search")
	pack.fear = 1.0
	await _wait(0.6)
	pack.fear = 0.0
	if (one.path as Array).is_empty():
		return
	var way := Water.route(turn.board, [one.from] + (one.path as Array))
	way[0] = pack.center
	await pack.travel(way, 0.55 + 0.35 * (one.path as Array).size())


## Đâm đầu vào mai đá: lấy đà, đâm sầm, đá nứt, cả bầy văng ra rồi mới nằm choáng.
func _show_dazed(one: Dictionary) -> void:
	var pack := packs[one.id]
	await _bring_into_view(pack.center)
	if not state.sealed.is_empty():
		var shut := state.sealed[0]
		preview.wall(turn.board.position(shut), float(turn.board.areas[shut].radius))
		var middle := turn.board.position(shut)
		var off := (pack.center - middle).normalized()
		var edge := middle + off * (float(turn.board.areas[shut].radius) * 0.86 + 30.0)
		await pack.ram(edge, off)
		var impact := ImpactView.new()
		_layer(impact, 8)
		impact.strike(edge, off)
		preview.crack(edge)
		pack.reel()
	sound.play("bite", 0.6, 0.55)
	if motion:
		sea.shake = 0.5
	await _wait(0.75)
	pack.set_mood("held")
	pack.travel(PackedVector2Array([pack.center, den({"at": one.at, "mood": "held"})]), 0.5)
	await _wait(1.1)


## Con lên thay lớn lên và đổi dáng, rồi cả đàn gọi tên nó.
func _show_heir(one: Dictionary) -> void:
	sound.play("split")
	flocks[one.group].crown()
	flocks[one.group].title = one.name
	hud.say(Words.of("voice", "named") % one.name, 2.0)
	await _wait(1.5)


func _show_attack(one: Dictionary) -> void:
	var pack := packs[one.id]
	var flock := flocks[one.group]
	await _bring_into_view(flock.center)
	pack.set_mood("follow")
	pack.lunge(flock.center)
	await _wait(0.28)
	sound.play("bite")
	sea.shake = 0.72
	_hurt = 1.0
	if one.blocked:
		flock.answer()
	if one.leader != "":
		flock.title = ""
	for spot in flock.lose(one.lost, one.leader != ""):
		for i in 9:
			blood.bleed(spot + Vector2(randf_range(-34.0, 34.0), randf_range(-34.0, 34.0)))
	hud.cells = one.left
	await _wait(0.55)
	pack.set_mood("fed")
	if int(one.left) > 0:
		hud.say(Words.of("voice", "missing") % one.leader if one.leader != "" else Words.of("voice", "shielded" if one.blocked else "bitten"), 2.6 if one.leader != "" else 1.4)
		sound.play("move", 0.8, 1.2)
		var way := Water.route(turn.board, [one.at] + turn.board.path(one.at, one.refuge))
		way[0] = flock.center
		await flock.travel(way, 1.1)
	else:
		await _wait(0.7)


func _show_reborn(one: Dictionary) -> void:
	await create_tween().tween_property(self, "dark", 0.93, 0.8).finished
	hud.machine(Words.of("machine", "reborn"), 5.0)
	await _wait(0.6)
	cells.reborn(turn.board.position(one.at))
	_glide(cells.center, sea.zoom, SeaView.SLOW_GLIDE)
	sea.snap_camera()
	sound.play("reborn")
	hud.cells = 1
	await create_tween().tween_property(self, "dark", 0.0, 1.6).finished


## Trôi xong thì mỗi ô còn mấy vết. Hai đám gặp nhau thì đám đậm hơn ở lại, đúng như Traces.
static func after_drift(moves: Array[Dictionary]) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	for one in moves:
		if one.to != "" and int(one.left) > 0:
			found[one.to] = maxi(found.get(one.to, 0), int(one.left))
	return found


## Máu và nọc trôi cùng một lúc, trên cùng một dòng.
func _show_drift(moves: Array[Dictionary]) -> void:
	var red := moves.filter(func(one: Dictionary) -> bool: return one.type == "drift")
	var poison := moves.filter(func(one: Dictionary) -> bool: return one.type == "venom_drift")
	var close := moves.any(func(one: Dictionary) -> bool: return _sees(turn.board.position(one.from)))
	if close:
		sound.play("current", 0.8)
	blood.drift(red, 1.5, after_drift(red))
	venom.drift(poison, 1.5, after_drift(poison))
	var tween := create_tween()
	tween.tween_property(sea, "rush", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sea, "rush", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	await _wait(1.05 if close else 0.15)


## Cả nhóm về tổ: tổ sáng lên, rồi mới hiện kết quả.
func homecoming() -> void:
	over = true
	preview.clear()
	sound.layer("danger", 0.0)
	sound.play("nest")
	_film(nest.position, 1.0)
	hud.say(Words.of("voice", "nest"), 2.6)
	await create_tween().tween_property(nest, "bloom", 1.0, 2.4).set_trans(Tween.TRANS_SINE).finished


# --- Thấy Kẻ Nuốt --------------------------------------------------------------

## Đàn vừa về tới tổ. Máy đi theo vệt máu của chính nó xuống Cửa Vực, Kẻ Nuốt trồi lên nằm chắn cửa rồi ở lại đó.
func door_shut() -> void:
	over = true
	preview.clear()
	sound.layer("danger", 0.0)
	sound.play("nest")
	_film(nest.position, 1.0)
	create_tween().tween_property(nest, "bloom", 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	hud.say(Words.of("voice", "nest"), 1.8)
	await _wait(2.8)
	hud.film(true)
	var door := turn.board.position("abyss_door")
	blood.stream(Water.route(turn.board, [turn.board.data.nest, "second_gap", "blind_hollow", "abyss_door"]), 130, 5.0)
	sound.play("current", 0.8)
	_film(turn.board.position("second_gap"), 0.74)
	await _wait(1.3)
	_film(turn.board.position("blind_hollow"), 0.66)
	hud.machine(Words.of("machine", "abyss"), 2.0)
	await _wait(1.6)
	_film(door + Vector2(-260.0, -60.0), 0.60)
	await _wait(1.3)
	seat_boss(false)
	sound.play("giant")
	create_tween().tween_property(sea, "ambient", 0.72, 3.0)
	blood.fade_stream()
	await boss.rise(func(hard: float) -> void:
		if motion:
			sea.knock(hard))
	create_tween().tween_property(nest, "bloom", 0.45, 1.2)
	# Vừa đủ thấy cả tổ lẫn Kẻ Nuốt, trên khung lời dẫn
	_film((nest.position + door) * 0.5 + Vector2(-420.0, 150.0), 0.40)
	hud.say(Words.of("voice", "giant"), 1.6)
	await _wait(1.6)
	_names = "door"


## Đã xem cảnh này rồi: vào thẳng khung cuối của nó.
func skip_to_door() -> void:
	over = true
	seat_boss(true)
	nest.bloom = 0.45
	sea.ambient = 0.72
	_names = "door"


# --- Mỗi khung hình ------------------------------------------------------------

func _process(delta: float) -> void:
	_clock += delta
	_hurt = move_toward(_hurt, 0.0, delta * 1.1)
	grade.set_shader_parameter("clock", _clock)
	grade.set_shader_parameter("dark", dark)
	grade.set_shader_parameter("hurt", Vector3(0.42, 0.01, 0.02) * _hurt * _hurt * (1.0 if motion else 0.25))
	sea.motion = motion
	if _wandering and motion:
		_glide(_wander_spot(), 0.62, 0.95)
	_aim_camera()
	blood.frame(sea.camera.get_screen_center_position(), sea.view_size())
	_run_water(delta)
	venom.frame(sea.camera.get_screen_center_position(), sea.view_size())
	preview.zoom = sea.camera.zoom.x
	preview.walls = hud.walls()
	preview.me = cells.center if many() and not playing and not over and dark < 0.5 and state.active(lead) else Vector2.INF
	_point()
	_write_beacons()
	_write_names()
	if boss != null:
		boss.visible = _sees(turn.board.position("abyss_door"), 900.0)
		boss.process_mode = Node.PROCESS_MODE_INHERIT if boss.visible else Node.PROCESS_MODE_DISABLED
	_light_up()
	school.visible = _sees(school.center, 460.0)
	for id in packs:
		packs[id].visible = _sees(packs[id].middle(), 420.0)
	school.scare.assign(flocks.map(func(flock: CellGroupView) -> Vector2: return flock.center))
	# Nhóm đang chọn nghe rõ nhất. Nhóm khác bị kề bên thì chỉ nghe thoáng qua, không thì cả ván lúc nào cũng căng
	var alert := 0.0
	for i in flocks.size():
		var near := 0.0 if over else threat(i)
		alert = maxf(alert, smoothstep(0.2, 1.0, near) * (1.0 if i == lead else 0.2))
		flocks[i].fear = lerpf(flocks[i].fear, near, 1.0 - exp(-2.0 * delta))
	if eaten < 2:
		alert = 0.0
	sound.layer("danger", 0.75 * smoothstep(0.2, 1.0, alert))
	# Nghe thấy trước khi nhìn thấy: luật tính xong mùa là nhạc đổi, lúc đó cả đàn còn chưa bơi
	sound.layer("music/hunt", alert)
	sound.music.tense = alert
	sound.music.voices = [voice_of(lead)] as Array[String]


## Nước nhuốm màu vết đang nằm trong ô, để thấy ngay mùa sau vết trôi đi đâu.
func _run_water(delta: float) -> void:
	currents.asked = hover
	currents.stained.clear()
	for id in venom.lying():
		currents.stained[id] = CurrentView.VENOM
	for id in blood.lying():
		currents.stained[id] = CurrentView.BLOOD
	currents.frame(sea.flowed, _clock, sea.camera.zoom.x, delta)


## Nhóm này nghe bằng nhạc cụ nào. Mới mọc thân thì đã mượn nhạc cụ của phái mình sẽ thành.
func voice_of(index: int) -> String:
	var group := state.groups[index]
	return group.kin if group.kin != "" else turn.kins.next_kin(group)


## Tên các chỗ, kiểu nước ở đó, và Bầy Mút đang làm gì. Chỗ bơi tới được thì rõ, chỗ khác thì mờ hơn.
func _write_names() -> void:
	var board := turn.board
	var nest_id: String = board.data.nest
	preview.places.clear()
	preview.notes.clear()
	preview.labels.clear()
	preview.homes.clear()
	if _names == "door":
		_name_the_door()
	if over or dark > 0.5 or not _opened:
		return
	preview.places[nest_id] = 1.0
	if board.is_trip():
		preview.notes[nest_id] = Words.of("terrain", "nest")
		for id: String in board.areas:
			if turn.kins.home_of(board.areas[id].terrain) == board.data.body and id != nest_id:
				preview.homes.append(id)
	for id in packs:
		preview.labels.append({"at": packs[id].middle() + Vector2(0.0, 96.0 + 18.0 / sea.zoom), "name": Words.of("pack", "name"), "note": pack_state(packs[id]), "tone": Water.RED.lightened(0.45)})
	if boss != null:
		preview.labels.append({"at": turn.board.position("abyss_door") + BOSS_NAME, "name": Words.of("door", "boss"), "note": Words.of("door", "boss_note"), "tone": Water.RED.lightened(0.35)})
	if playing or eaten < 2:
		return
	var reach := turn.reach(state, lead)
	var far := sea.zoom < 0.42 or not sees_lead()
	for id: String in board.areas:
		if boss != null and id == "abyss_door":
			continue
		var near: bool = id in reach or id == state.groups[lead].at
		if near or id == nest_id or far or (many() and int(state.prey.get(id, 0)) > 0):
			preview.places[id] = 1.0 if near or id == nest_id else (0.62 if board.areas[id].terrain in MapTour.PASSAGES else 0.88)
			if many() and id != nest_id:
				var dash := id in reach and turn.dash_via(state, lead, id) != ""
				var kind := str(board.areas[id].terrain)
				if dash or kind not in MapTour.PASSAGES:
					preview.notes[id] = Words.of("terrain", "dash" if dash else kind)
	if many() and state.groups[lead].kin == Kins.LANCE:
		_name_the_leaps(board)


## Mũi Lao: chỗ cách hai chặng mà lúc này không lao tới được thì nói luôn vì sao.
func _name_the_leaps(board: Board) -> void:
	var group := state.groups[lead]
	for id: String in board.areas:
		if board.distance(group.at, id) != 2 or board.is_locked(id) or turn.dash_via(state, lead, id) != "":
			continue
		var sharp := board.links(group.at).all(func(middle: String) -> bool:
			return id not in board.links(middle) or board.bend(group.at, middle, id) >= Turn.SHARP)
		preview.places[id] = 1.0
		preview.notes[id] = Words.of("terrain", "sharp") if sharp else Words.fill(Words.of("terrain", "breath"), {"n": int(group.tired)})


## Khung cuối của cảnh Kẻ Nuốt chắn cửa: gọi tên ba thứ người chơi đang nhìn.
func _name_the_door() -> void:
	var board := turn.board
	preview.labels.assign([
		{"at": nest.position + Vector2(-330.0, 20.0), "name": Words.of("door", "nest_name"), "note": Words.of("door", "nest"), "tone": Water.GOLD},
		{"at": board.position("abyss_door") + BOSS_NAME, "name": Words.of("door", "boss"), "note": Words.of("door", "boss_note"), "tone": Water.RED.lightened(0.35)},
		{"at": board.position("blind_hollow") + Vector2(-330.0, -60.0), "name": Words.of("door", "trail"), "note": "", "tone": Color(1.0, 0.62, 0.60)}])


## Bầy Mút đang làm gì, còn mấy mùa nữa thì thôi. Đang diễn thì chưa ghi số, để khỏi báo trước.
func pack_state(pack: LeechPackView) -> String:
	var hunter: Dictionary = state.hunters.filter(func(one: Dictionary) -> bool: return one.id == pack.id)[0]
	var known: bool = hunter.mood == pack.mood and not playing
	if pack.fear > 0.0:
		return Words.of("pack", "scared")
	var trip := turn.board.is_trip()
	match pack.mood:
		"fed":
			if trip and int(hunter.rest) > 50 and hunter.mood == "fed":
				return Words.of("pack", "asleep")
			return Words.fill(Words.of("pack", ("nap" if trip else "fed_for") if known else ("asleep" if trip else "fed")), {"n": int(hunter.rest)})
		"held":
			var how := "held"
			for group in state.groups:
				how = {Kins.SHELL: "dazed", Kins.BLOOM: "cowed"}.get(group.kin, how)
			return Words.fill(Words.of("pack", how + "_for" if known else how), {"n": int(hunter.rest)})
		"guard":
			var left := int(hunter.get("awake", 0)) - int(hunter.get("up", 0))
			if not trip:
				return ""
			return Words.fill(Words.of("pack", "awake_for" if known and left > 0 and int(hunter.get("nap", 0)) > 0 else "awake"), {"n": left})
	return Words.of("pack", pack.mood)


## Những thứ quan trọng mà nằm ngoài khung thì có phao ở mép màn hình, bấm vào là tới.
func _write_beacons() -> void:
	hud.beacons.clear()
	hud.kept.clear()
	if not steerable():
		return
	var where := get_canvas_transform()
	hud.beacons.append({"at": nest.position, "name": turn.board.areas[turn.board.data.nest].name, "tone": Water.GOLD, "loud": many() and not playing and turn.fit(state.groups[lead])})
	if state.active(lead) and not cells.cells.is_empty():
		hud.beacons.append({"at": cells.center, "name": cells.title if many() and cells.title != "" else Words.of("screen", "flock"),
			"tone": Water.GOLD.lightened(0.3), "loud": many() and not playing})
	if boss != null:
		# Lúc nào cũng nhớ mình nuôi để làm gì
		hud.beacons.append({"at": turn.board.position("abyss_door") + BOSS_NAME, "name": Words.of("door", "boss"), "tone": Water.RED.lightened(0.25), "loud": false})
	if preview.pointer != Vector2.INF:
		var same := hud.beacons.filter(func(one: Dictionary) -> bool: return one.at.distance_to(preview.pointer) < 200.0)
		if same.is_empty():
			hud.beacons.append({"at": preview.pointer, "name": turn.board.areas[point_at].name if turn.board.areas.has(point_at) else Words.of("screen", "food"), "tone": Water.PALE, "loud": true})
		else:
			same[0].loud = true
	for one in hud.beacons:
		one.spot = where * (one.at as Vector2)
	if state.active(lead) and not playing and not cells.cells.is_empty():
		hud.kept.append(where * cells.center)
		for id in turn.reach(state, lead):
			hud.kept.append(where * turn.board.position(id))


func _point() -> void:
	preview.pointer = Vector2.INF
	if point_at == "" or point_at == hover or over:
		return
	if point_at == "me":
		preview.pointer = cells.center
		preview.pointer_reach = 92.0
	elif point_at == Guide.EAT:
		var near := drifters.spots(cells.center, 1)
		if not near.is_empty():
			preview.pointer = near[0]
			preview.pointer_reach = 58.0
	else:
		preview.pointer = turn.board.position(point_at) if point_at != state.groups[lead].at else cells.center
		preview.pointer_reach = 58.0


## Chỗ trong biển nằm dưới một điểm trên màn hình.
func under(screen: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen


## Chặng một chỉ có một đàn nên máy đi theo đàn. Người chơi tự lia, hay game đang mượn máy, thì thôi.
func _aim_camera() -> void:
	if many() or hold_camera or steered or not _kept.is_empty() or not _opened:
		return
	_glide(cells.center, sea.zoom if playing else (own_zoom if own_zoom > 0.0 else _fitting_zoom()), 0.5)
	if guided and not playing:
		sea.look = sea.fit(_keep_pointer_in_view(cells.center))


## Chỗ đang được chỉ ở xa quá thì lùi máy ra, để thấy cả nó lẫn đàn mà không cái nào bị khung chữ che.
func _fitting_zoom() -> float:
	var usual := NORMAL_ZOOM if eaten >= 2 else CLOSE_ZOOM
	if not guided or not turn.board.areas.has(show_at) or eaten < 2:
		return usual
	var tall := absf(turn.board.position(show_at).y - cells.center.y)
	return clampf(255.0 / maxf(tall, 1.0), 0.55, usual)


## Đẩy máy vừa đủ để chỗ đang được chỉ không nằm ngoài màn hình hay khuất sau khung lời dẫn.
func _keep_pointer_in_view(at: Vector2) -> Vector2:
	at.y += 40.0 / sea.zoom
	if show_at == "":
		return at
	var goal := cells.center
	if show_at == Guide.EAT:
		var near := drifters.spots(cells.center, 1)
		goal = near[0] if not near.is_empty() else goal
	elif show_at != "me":
		goal = turn.board.position(show_at)
	return _nudge(at, sea.zoom, Rect2(goal, Vector2.ZERO), Vector4(120.0, 215.0, 120.0, 205.0))


## Dời khung hình vừa đủ để thấy trọn một vùng. room là lề trái, trên, phải, dưới, tính bằng điểm màn hình.
func _nudge(at: Vector2, close: float, want: Rect2, room: Vector4) -> Vector2:
	var half := get_viewport_rect().size * 0.5 / close
	var safe := Rect2(at - half, half * 2.0).grow_individual(-room.x / close, -room.y / close, -room.z / close, -room.w / close)
	var by := Vector2.ZERO
	for axis in 2:
		if want.size[axis] > safe.size[axis]:
			by[axis] = want.get_center()[axis] - safe.get_center()[axis]
		else:
			by[axis] = maxf(0.0, want.end[axis] - safe.end[axis]) + minf(0.0, want.position[axis] - safe.position[axis])
	return at + by


## Chặng một: cho thấy đủ mọi chỗ sắp có chuyện. Đang thấy đủ rồi thì máy đứng yên.
func _look_at(points: Array, widest: float = 0.60) -> void:
	if many() or steered or points.is_empty():
		return
	var box := Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		box = box.expand(point)
	box = box.grow(150.0)
	var view := get_viewport_rect().size
	var close := clampf(minf(view.x / box.size.x, view.y / box.size.y), widest, maxf(widest, minf(sea.zoom, NORMAL_ZOOM)))
	if _kept.is_empty():
		_kept = _frame()
	_glide(_nudge(sea.look, close, box, Vector4(40.0, 60.0, 40.0, 110.0)), close, SeaView.SLOW_GLIDE)


## Chỗ này có nằm trong khung hình không, nới ra mỗi phía một quãng.
func _sees(at: Vector2, slack: float = 90.0) -> bool:
	var view := sea.view_size()
	return Rect2(sea.camera.get_screen_center_position() - view * 0.5, view).grow(slack).has_point(at)


func _near(stops: Array) -> bool:
	return stops.any(func(id: String) -> bool: return many() or turn.board.distance(state.group_at, id) <= 2)


func _light_up() -> void:
	# Tổ sáng lên thì đèn riêng của đàn nhường chỗ, không thì vàng nằm trên vàng, không thấy đàn đâu
	for i in flocks.size():
		var count := flocks[i].cells.size()
		var power := lerpf(0.50, 0.10, nest.bloom) * (1.0 if i == lead or playing else 0.62)
		sea.lamp("me_%d" % i, flocks[i].center, 470.0 + 18.0 * count, power if count > 0 else 0.0, Water.GOLD)
	for id in packs:
		var pack := packs[id]
		sea.lamp(id, pack.middle(), 350.0, 0.26 + 0.42 * pack.alert, Water.RED)
	sea.lamp("nest", nest.position, lerpf(270.0 + 70.0 * nest.level, 760.0, nest.bloom), lerpf(0.34 + 0.05 * nest.level, 0.40, nest.bloom), Water.GOLD)
	# Đèn của vòng đá quanh vực: thứ duy nhất ở đây sáng đều như máy, nên mang màu lạnh riêng
	var blink := pow(maxf(0.0, sin(_clock * 1.3)), 12.0)
	sea.lamp("ring_a", Vector2(3545.0, 1493.0), 210.0, 0.30 + 0.9 * blink, Water.COLD)
	sea.lamp("ring_b", Vector2(3254.0, 2100.0), 210.0, 0.30 + 0.9 * blink, Water.COLD)
	if is_instance_valid(fish):
		sea.lamp("fish", fish.body.head, 240.0, 0.55, Water.PALE)
	else:
		sea.drop_lamp("fish")
	if boss != null and boss.visible:
		sea.lamp("boss", boss.mouth(), 420.0, 0.30, Water.RED.lerp(Water.COLD, 0.5))
	else:
		sea.drop_lamp("boss")
	# Nền chỉ nhận mười bốn đèn, nhiều nhóm thì bớt đèn của mồi
	var most := 7 - flocks.size()
	var spots := drifters.spots(sea.camera.get_screen_center_position(), most)
	for i in most:
		if i < spots.size():
			sea.lamp("prey_%d" % i, spots[i], 210.0, 0.30, Water.MINT)
		else:
			sea.drop_lamp("prey_%d" % i)
	if playing or eaten < 2:
		return
	var here: String = state.groups[lead].at
	if not state.active(lead):
		return
	for id: String in turn.reach(state, lead):
		var why := turn.refusal(state, id, lead)
		var tint := Water.PALE if why == "" else Water.RED
		sea.outline(id, tint, 1.0 if id == hover else 0.45)
	if hover == here:
		sea.outline(hover, Water.GOLD, 0.9)

func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout
