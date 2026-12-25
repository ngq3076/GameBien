class_name Stage
extends Node2D
## Sân khấu: giữ mọi lớp hình, đèn, máy quay và tiếng, rồi diễn lại những gì luật báo về.
##
## Sân khấu chỉ đọc bản đồ và trạng thái, không bao giờ đổi chúng.

const NOISE := preload("res://art/water/noise.png")
const SWIM_SECONDS := 1.35
const NORMAL_ZOOM := 0.78
const CLOSE_ZOOM := 1.5
## Lề của phần nhìn rõ, không bị bảng, nút và khung lời dẫn che: trái, trên, phải, dưới, tính bằng điểm màn hình.
const CLEAR := Vector4(70.0, 130.0, 70.0, 190.0)

var turn: Turn
var state: RunState
var hud: Hud

var sea := SeaView.new()
var preview := PreviewView.new()
var drifters := DrifterView.new()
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
var giant: GiantView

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
var _said: Dictionary[String, bool] = {}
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


func _add_flock(index: int) -> void:
	var flock := CellGroupView.new()
	_layer(flock, 7)
	var group := state.groups[index]
	var alone := turn.board.is_first_run()
	flock.setup(turn.board.position(group.at), NOISE, group.size, 0 if alone else index + 1, alone or group.leader != "")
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


func open_eyes() -> void:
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
		_give_back()
	else:
		_show_all_flocks()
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


## Về nhóm đang chọn. Chặng một thì từ đó máy lại đi theo đàn.
func look_home() -> void:
	go_to(cells.center)
	steered = many()


## Có thấy nhóm đang chọn không.
func sees_lead() -> bool:
	return _nudge(sea.look, sea.zoom, Rect2(cells.center, Vector2.ZERO), CLEAR) == sea.look


func wide() -> bool:
	return sea.zoom < sea.least_zoom() + 0.02


func toggle_wide() -> void:
	if not steerable():
		return
	if wide():
		go_to(_near_frame.get("look", cells.center), _near_frame.get("zoom", Helm.NEAR))
		return
	_near_frame = _frame()
	go_to(Vector2(1920.0, 1080.0 + 30.0 / sea.least_zoom()), sea.least_zoom())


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


## Khung đầu tiên của chặng nuôi đàn: thấy đủ mọi nhóm, không có gì phải đi tìm.
func _show_all_flocks() -> void:
	var box := Rect2(cells.center, Vector2.ZERO)
	for flock in flocks:
		if not flock.cells.is_empty():
			box = box.expand(flock.center)
	box = box.grow(150.0)
	var room := get_viewport_rect().size - Vector2(CLEAR.x + CLEAR.z, CLEAR.y + CLEAR.w)
	var close := clampf(minf(room.x / box.size.x, room.y / box.size.y), 0.40, Helm.NEAR)
	_glide(_nudge(box.get_center(), close, box, CLEAR), close, SeaView.SLOW_GLIDE)
	_kept = {}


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
	var drifts: Array[Dictionary] = []
	var poison: Array[Dictionary] = []
	if many():
		await _show_moves(report.filter(func(one: Dictionary) -> bool: return one.type == "move"))
	for one in report:
		match one.type:
			"move":
				if not many():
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
			"founded":
				await _show_founded(one)
			"kin":
				await _show_kin(one)
			"drift":
				drifts.append(one)
			"venom_drift":
				poison.append(one)
	if not drifts.is_empty() or not poison.is_empty():
		await _show_drift(drifts, poison)


## Cả ba nhóm bơi cùng lúc, đúng như luật tính.
func _show_moves(moves: Array[Dictionary]) -> void:
	var swimming := moves.filter(func(one: Dictionary) -> bool: return one.from != one.to)
	if swimming.is_empty():
		sound.play("wait")
		await _wait(0.5)
		return
	sound.play("move", 0.9, randf_range(0.94, 1.06))
	for one: Dictionary in swimming:
		var way := Water.route(turn.board, [one.from, one.to] if one.via == "" else [one.from, one.via, one.to])
		if one.via != "":
			flocks[one.group].answer()
			sound.music.call_kin(Kins.LANCE)
		if one.to == turn.board.data.nest:
			# Tổ chứa được cả ba nhóm, mỗi nhóm nép một góc cho khỏi chồng lên nhau
			way[-1] += Vector2.from_angle(one.group * TAU / flocks.size() - 0.5) * 105.0
		flocks[one.group].travel(way, SWIM_SECONDS)
	await _wait(SWIM_SECONDS + 0.05)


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
	await flocks[one.group].split()
	if many():
		return
	hud.cells = one.size
	hud.food = state.food
	if once("split"):
		hud.say(Words.of("voice", "split"))
		hud.machine(Words.of("machine", "split") % int(one.size))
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
		pack.lunge(fish.body.head)
		await _wait(0.35)
		sound.play("bite", 0.55, 0.85)
		fish.vanish()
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


## Vi khuẩn sống đủ lâu ở một nơi thì mọc thân của nơi đó.
func _show_body(one: Dictionary) -> void:
	await _bring_into_view(flocks[one.group].center)
	sound.play("split")
	flocks[one.group].wear(one.body, "")
	flocks[one.group].answer()
	hud.say(Words.of("voice", one.body), 2.0)
	await _wait(1.6)


## Nhóm đã mất được gây lại từ một con, bơi từ nhóm đông nhất sang.
func _show_founded(one: Dictionary) -> void:
	var flock := flocks[one.group]
	var to := turn.board.position(one.at)
	await _bring_into_view(to)
	if int(one.from) >= 0:
		flocks[one.from].lose(1)
	sound.play("reborn")
	flock.wear("", "")
	flock.found(flocks[one.from].center if int(one.from) >= 0 else to + Vector2(0.0, 260.0), to)
	hud.say(Words.of("voice", "founded"), 2.0)
	await _wait(1.6)


## Làm đủ việc rồi thì cả nhóm mọc lao, mọc rễ, mọc hàm, mọc mai hoặc mọc tua.
func _show_kin(one: Dictionary) -> void:
	await _bring_into_view(flocks[one.group].center)
	sound.play("split")
	sound.music.call_kin(one.kin)
	flocks[one.group].wear(flocks[one.group].body, one.kin)
	flocks[one.group].answer()
	hud.say(Words.of("voice", one.kin), 2.0)
	await _wait(1.5)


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


## Máu và nọc trôi cùng một lúc, trên cùng một dòng.
func _show_drift(moves: Array[Dictionary], poison: Array[Dictionary]) -> void:
	var close := (moves + poison).any(func(one: Dictionary) -> bool: return _sees(turn.board.position(one.from)))
	if close:
		sound.play("current", 0.8)
	blood.drift(moves, 1.5, state.blood)
	venom.drift(poison, 1.5, state.venom)
	var tween := create_tween()
	tween.tween_property(sea, "rush", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sea, "rush", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	await _wait(1.05 if close else 0.15)


## Cả đàn về tổ: tổ sáng lên, rồi mới hiện kết quả.
func homecoming() -> void:
	over = true
	preview.clear()
	sound.layer("danger", 0.0)
	sound.play("nest")
	_film(nest.position, 1.0)
	hud.say(Words.of("voice", "nest"), 2.6)
	await create_tween().tween_property(nest, "bloom", 1.0, 3.2).set_trans(Tween.TRANS_SINE).finished
	await _wait(1.2)
	await create_tween().tween_property(self, "dark", 0.80, 1.8).finished


# --- Đoạn kết ----------------------------------------------------------------

## Kẻ Nuốt lướt qua phía dưới rồi mất hút. Không đụng tới ai, chỉ để đàn biết nó vẫn ở đó.
func omen() -> void:
	playing = true
	preview.clear()
	_film(Vector2(2350.0, 1250.0), 0.42)
	await _wait(1.2)
	sound.play("giant", 0.8, 0.8)
	var mouth := turn.board.position("abyss_door")
	giant = GiantView.new()
	_layer(giant, 1)
	giant.setup(mouth, -2.4, NOISE)
	giant.modulate = Color(0.55, 0.70, 0.78, 0.85)
	if motion:
		sea.shake = 0.5
	giant.swim(_curve([mouth, Vector2(3000.0, 1620.0), Vector2(2350.0, 1700.0), Vector2(1500.0, 1950.0), Vector2(300.0, 2700.0), Vector2(-1500.0, 3900.0), Vector2(-3000.0, 4700.0)]), 11.0)
	await _wait(6.4)
	var tween := create_tween()
	tween.tween_property(giant, "modulate:a", 0.0, 1.4)
	tween.tween_callback(giant.queue_free)
	await _wait(1.0)
	hold_camera = false
	_give_back()


func ending() -> void:
	over = true
	preview.clear()
	sound.layer("danger", 0.0)
	sound.play("nest")
	_film(nest.position, 1.12)
	create_tween().tween_property(nest, "bloom", 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	hud.say(Words.of("voice", "nest"), 2.6)
	await _wait(3.4)
	hud.machine(Words.of("machine", "nest") % state.season, 3.0)
	await _wait(3.0)
	sound.layer("sky", 0.10)
	# Vừa đủ rộng để thấy cả tổ lẫn Cửa Vực mà đàn không bị dồn vào góc tối
	_film(Vector2(2450.0, 1215.0), 0.46)
	blood.stream(Water.route(turn.board, ["second_gap", "blind_hollow", "abyss_door"]), 130, 6.5)
	await _wait(4.4)
	hud.machine(Words.of("machine", "abyss"), 4.0)
	await _wait(1.8)
	sound.play("giant")
	var mouth := turn.board.position("abyss_door")
	giant = GiantView.new()
	_layer(giant, 11)
	giant.setup(mouth, -1.9, NOISE)
	create_tween().tween_property(sea, "ambient", 0.62, 7.0)
	sea.shake = 1.0
	giant.swim(_curve([mouth, Vector2(3330.0, 1500.0), Vector2(2960.0, 1200.0), Vector2(2420.0, 1050.0), Vector2(1800.0, 1080.0),
		Vector2(1150.0, 1380.0), Vector2(300.0, 2100.0), Vector2(-900.0, 3300.0), Vector2(-2200.0, 4300.0)]), 24.0)
	await _wait(3.0)
	hud.say(Words.of("voice", "giant"), 2.4)
	await _wait(10.0)
	hud.quiet()
	sound.layer("deep", 0.35)
	await create_tween().tween_property(self, "dark", 0.88, 3.4).finished
	hud.title([Words.of("screen", "end_title"), Words.of("screen", "end_line") % [state.season, state.group_size], Words.of("screen", "end_points") % Reward.points(state.group_size)],
		{"onward": Words.of("screen", "onward"), "replay": Words.of("screen", "again")})


func _curve(points: Array[Vector2]) -> PackedVector2Array:
	var curve := Curve2D.new()
	for i in points.size():
		var pull := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) * 0.17
		curve.add_point(points[i], -pull, pull)
	return curve.get_baked_points()


# --- Mỗi khung hình ------------------------------------------------------------

func _process(delta: float) -> void:
	_clock += delta
	_hurt = move_toward(_hurt, 0.0, delta * 1.1)
	grade.set_shader_parameter("clock", _clock)
	grade.set_shader_parameter("dark", dark)
	grade.set_shader_parameter("hurt", Vector3(0.42, 0.01, 0.02) * _hurt * _hurt * (1.0 if motion else 0.25))
	sea.motion = motion
	_aim_camera()
	blood.frame(sea.camera.get_screen_center_position(), sea.view_size())
	venom.frame(sea.camera.get_screen_center_position(), sea.view_size())
	preview.zoom = sea.camera.zoom.x
	_point()
	_write_names()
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


## Nhóm này nghe bằng nhạc cụ nào. Mới mọc thân thì đã mượn nhạc cụ của phái mình sẽ thành.
func voice_of(index: int) -> String:
	var group := state.groups[index]
	return group.kin if group.kin != "" else turn.kins.next_kin(group)


## Tên các chỗ bơi tới được, tên tổ và tên bầy săn. Đang diễn một mùa thì cất bớt đi cho dễ nhìn.
func _write_names() -> void:
	var nest_id: String = turn.board.data.nest
	_write_beacons()
	preview.places.clear()
	preview.beasts.clear()
	if over or dark > 0.5:
		return
	for id in packs:
		preview.beasts.append({"at": packs[id].middle(), "name": Words.of("screen", "leech_pack") + _calm(packs[id])})
	if not playing and _opened and eaten >= 2 and (sea.zoom < 0.5 or not sees_lead()):
		# Đang ngó ra xa thì chỗ nào cũng có tên, khỏi lạc
		preview.places.assign(turn.board.areas.keys())
	else:
		preview.places.append(nest_id)
		if not playing and eaten >= 2:
			for id: String in turn.reach(state, lead):
				if not id in preview.places:
					preview.places.append(id)


## Bầy đã no hay đang mắc bẫy thì ghi luôn, kèm còn mấy mùa. Đang diễn thì chưa ghi số, để khỏi báo trước.
func _calm(pack: LeechPackView) -> String:
	if not pack.mood in ["fed", "held"]:
		return ""
	for hunter in state.hunters:
		if hunter.id == pack.id and hunter.mood == pack.mood and not playing and int(hunter.rest) < 50:
			return Words.of("screen", "pack_%s_for" % pack.mood) % int(hunter.rest)
	return Words.of("screen", "pack_" + pack.mood)


## Những thứ quan trọng mà nằm ngoài khung thì có phao ở mép màn hình, bấm vào là tới.
func _write_beacons() -> void:
	hud.beacons.clear()
	if not steerable():
		return
	var where := get_canvas_transform()
	hud.beacons.append({"at": nest.position, "name": turn.board.areas[turn.board.data.nest].name, "tone": Water.GOLD, "loud": false})
	for i in flocks.size():
		if state.active(i) and not flocks[i].cells.is_empty():
			hud.beacons.append({"at": flocks[i].center, "name": "%d  %s" % [i + 1, flocks[i].title] if many() else Words.of("screen", "flock"),
				"tone": Water.GOLD.lightened(0.3) if i == lead else Water.PALE, "loud": many() and i == lead and not playing})
	if preview.pointer != Vector2.INF:
		var same := hud.beacons.filter(func(one: Dictionary) -> bool: return one.at.distance_to(preview.pointer) < 200.0)
		if same.is_empty():
			hud.beacons.append({"at": preview.pointer, "name": turn.board.areas[point_at].name if turn.board.areas.has(point_at) else Words.of("screen", "food"), "tone": Water.PALE, "loud": true})
		else:
			same[0].loud = true
	for one in hud.beacons:
		one.spot = where * (one.at as Vector2)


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
