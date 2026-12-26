extends "res://tests/film.gd"
## Tự chơi từ bảng đội lần đầu tới lúc đủ ba nhóm, cùng cách và cùng tham số với film.gd.
##
## aims=bone_root,stone_shell,lance_fin  ngả của từng chuyến, đi đúng đường mẫu trong sổ thiết kế
## steps=tip          chuyến nào cũng bấm Gợi ý và làm đúng theo nó, thay cho đường mẫu
## steps=random:60:7  bấm bừa 60 mùa: đi bừa, lùi bừa, đổi ngả bừa, rồi so màn hình với luật
## touch=yes          mọi thứ bằng ngón tay
## flock=4            về tới tổ mấy con, nên có mấy điểm
## trips=1            đi mấy chuyến thì dừng, 0 là đi cho đủ rồi ra Cửa Vực
## extra=venom_bloom,sand_maw  tổ đã đủ ba nhóm: bấm Nuôi thêm từng dạng này, chuyến đầu bỏ giữa chừng một lần rồi đi lại
## lesson=yes         về tổ thì bấm Thử luôn, không thì bấm Để sau
## level=puzzle_1 kin=lance_fin  chơi thế cờ bằng đáp án

const Puzzles := preload("res://tests/test_puzzles.gd")
const Roads := preload("res://tests/test_trip.gd")

var _run: TripScreen
var _rng := RandomNumberGenerator.new()
var _road: Array[String] = []
var _done: int = 0
var _played: int = 0
var _undone: int = 0
var _extra: Array[String] = []
var _quit_once: bool = false


func _initialize() -> void:
	_args.merge({"aims": "bone_root,stone_shell,lance_fin", "flock": "4", "trips": "3", "lesson": "", "level": "", "kin": "", "extra": ""}, true)
	_args.steps = "road"
	_read_args()
	Progress.file = "user://tien-do-thu.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	_rng.seed = int((_args.steps as String).get_slice(":", 2)) if _blind() else 7
	TripScreen.scripted = true
	TripScreen.level = _args.level
	TripScreen.kin = _args.kin
	if _args.level == "":
		Journey.roster = Trips.new().begin(int(_args.flock), _rng.randi() if _blind() else 7)
	if _args.extra != "":
		_extra.assign(Array((_args.extra as String).split(",")))
		_args.trips = "0"
		_full()
	_open()
	_play()


## Tổ đã đủ ba nhóm, như lúc vừa xong ba chuyến.
func _full() -> void:
	var roster := Journey.roster
	var trips := Trips.new()
	trips.pack_bags(roster, trips.split(trips.points(roster)))
	roster.shown_map = true
	for body in Trips.ORDER:
		roster.slots[body] = {"kin": Kins.new().rules.bodies[body].kins[0], "leader": "Dạt " + body, "size": 4}
		roster.learnt.append(body)


func _open() -> void:
	var scene: Node = (load("res://trip.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene


func _blind() -> bool:
	return (_args.steps as String).begins_with("random")


func _play() -> void:
	while await _turn_page():
		pass
	await create_timer(1.0).timeout
	print("chuyến nuôi, %s: %d chuyến, %d mùa, lùi lại %d lần" % [_args.steps if _args.level == "" else _args.level, _done, _played, _undone])
	if _args.out == "":
		quit()


## Nhìn màn hình đang mời gì thì làm đúng cái đó. Trả về false là xong phim.
func _turn_page() -> bool:
	await create_timer(0.1).timeout
	if current_scene is BattleScreen:
		print("ra Cửa Vực" if Journey.lesson == "" else "vào buổi tập " + Journey.lesson)
		return false
	if current_scene == null or not current_scene is TripScreen or current_scene.is_queued_for_deletion():
		return true
	if current_scene != _run:
		_run = current_scene as TripScreen
		_stage = _run.stage
		_road = []
	if _run.tour != null:
		await _push(_run.tour.go)
	elif _run.points != null:
		await _push(_run.points.go)
	elif _run.board != null:
		if _run.trips.next(_run.roster) != "" and int(_args.trips) > 0 and _done >= int(_args.trips):
			return false
		print("%6.1f giây  bảng đội: %s" % [_time, _run.board.main.text])
		if not _extra.is_empty() and _run.roster.want == "":
			await create_timer(Buttons.SHIELD_TIME + 0.3).timeout
			_run.board.choose(RosterScreen.RAISE + _extra[0])
			await create_timer(1.5).timeout
			return true
		if _extra.is_empty() and _args.extra != "":
			_same("số dạng ở tổ", _run.trips.stock(_run.roster).size(), 3 + (_args.extra as String).get_slice_count(","))
		await _push(_run.board.main)
	elif _run.fork != null:
		await create_timer(Buttons.SHIELD_TIME + 0.2).timeout
		if _run.fork != null:
			_run.fork._pick(_run.fork.kins[_rng.randi() % _run.fork.kins.size()] if _blind() else _aim())
	elif _run.card != null:
		await create_timer(Buttons.SHIELD_TIME + 0.4).timeout
		if _run.card != null:
			_run.card.close("" if not _run.state.reached_nest else ("try" if _args.lesson != "" and not _run.body in _run.roster.learnt else "later"))
	elif _run.state == null or (_run.busy and not _run.stage.over):
		return true
	elif _run.stage.over:
		return await _after_all()
	elif not _extra.is_empty() and not _quit_once and _run.state.season == 2:
		_quit_once = true
		var before := _run.trips.stock(_run.roster).size()
		_run._menu.gave_up.emit()
		await create_timer(2.0).timeout
		_same("bỏ chuyến thì số nhóm ở tổ", (current_scene as TripScreen).trips.stock((current_scene as TripScreen).roster).size(), before)
		_same("bỏ chuyến mà vẫn còn đang nuôi thêm", int((current_scene as TripScreen).roster.want != ""), 0)
	else:
		await _season()
	return not (_blind() and _played >= int((_args.steps as String).get_slice(":", 1)))


func _aim() -> String:
	for one: String in (_args.aims as String).split(","):
		if one in _run.fork.kins:
			return one
	return _run.fork.kins[0]


## Thua, hoặc xong một thế cờ.
func _after_all() -> bool:
	if _args.level != "":
		await create_timer(5.0).timeout
		print("thế cờ: cả đàn về tổ" if _run.state.reached_nest else "thế cờ: chưa về tổ")
		return false
	if not _run.state.lost or _run._hud._ending == null:
		return true
	await create_timer(1.0).timeout
	var back := _run.state.recall > 0 and _rng.randf() < 0.7
	_undone += int(back)
	print("%6.1f giây  mất cả nhóm, %s" % [_time, "lùi lại" if back else "đi lại"])
	_run._on_chosen("recall" if back else "again")
	return true


func _season() -> void:
	compare(_stage, _run.state)
	var step := ""
	if _blind():
		if _rng.randf() < 0.08 and _run.state.recall > 0 and not _run._past.is_empty():
			_undone += 1
			_run._recall()
			return
		if _rng.randf() < 0.06 and _run._panel.switch.visible:
			_run.open_fork()
			return
		var choices: Array = _run.turn.reach(_run.state, 0) + [_run.state.group_at]
		if _run.skill() != "":
			choices.append(_run.skill())
		step = choices[_rng.randi() % choices.size()]
	elif _args.steps == "tip":
		_run.ask_tip()
		while _run.tip.busy():
			await process_frame
		step = _run.tip.best()
	else:
		step = _next_on_road()
	if step == "":
		print("LỆCH: hết đường mà chưa về tổ")
		quit()
		return
	await _order(step)


func _next_on_road() -> String:
	if _road.is_empty() and _run.state.season == 0:
		if _args.level != "":
			_road.assign(Array(Puzzles.ANSWERS[_args.level][_args.kin].split(",")))
		else:
			for one: String in (_args.aims as String).split(",") if _run.roster.want == "" else PackedStringArray([_run.roster.want]):
				if one in _run.turn.kins.rules.bodies[_run.body].kins:
					_run.stage.drifters.sync(Roads.laid(_run.state).prey)
					_road.assign(Array(Roads.ROADS[one].split(",")))
	return _road.pop_front() if not _road.is_empty() else ""


func _order(area: String) -> void:
	var season := _run.state.season
	if _args.touch != "":
		await _by_finger(area)
	else:
		_run.point_at(area)
		await create_timer(0.05 if _blind() else float(_args.think)).timeout
		var refused := _run.turn.refusal(_run.state, area) != ""
		_run.press(area)
		_same("bấm vào %s" % area, _run.state.season, season if refused else season + 1)
		if refused:
			return
	print("%6.1f giây  mùa %d  %s" % [_time, season + 1, area])
	_played += 1
	if _blind() and _rng.randf() < 0.4:
		_run.press("")
	while _run != null and _run.busy and _run.card == null and _run.fork == null and not _run.stage.over:
		await process_frame
	if _run.state.reached_nest:
		_done += 1
		_extra.erase(_run.turn.kins.only)
		print("%6.1f giây  chuyến %s: cả nhóm về tổ, còn %d con" % [_time, _run.body, _run.state.total()])


func _by_finger(area: String) -> void:
	await create_timer(1.6).timeout
	var season := _run.state.season
	var refused := _run.turn.refusal(_run.state, area) != ""
	if Turn.SKILLS.has(area):
		if _run._panel.skill.disabled:
			return
		await _push(_run._panel.skill)
		_same("chạm lần đầu vào nút chiêu mà đã dùng", _run.state.season, season)
		_same("chạm lần đầu vào nút chiêu mà không thấy tờ mô tả", int(_run._panel.sheet != null), 1)
		_same("chạm lần đầu vào nút chiêu mà không xem trước", int(_run._hover == area), 1)
		await _push(_run._panel.skill)
		return
	var at := _run.turn.board.position(area) if area != _run.state.group_at else _stage.cells.center
	await _touch(_stage.get_canvas_transform() * at)
	_same("chạm lần đầu mà đã đi", _run.state.season, season)
	_same("chạm lần đầu vào %s mà không xem trước" % area, int(_run._hover == area), 1)
	await _touch(_stage.get_canvas_transform() * at)
	_same("chạm lại %s" % area, _run.state.season, season if refused else season + 1)


## Bấm một nút như người thật: đợi nó nhận bấm được rồi mới bấm.
func _push(button: Button) -> void:
	await create_timer(Buttons.SHIELD_TIME + 0.3).timeout
	if not is_instance_valid(button) or button.disabled:
		return
	if _args.touch != "":
		await _touch(button.get_global_rect().get_center())
	else:
		button.pressed.emit()


func _touch(at: Vector2) -> void:
	for down: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = root.get_final_transform() * at
		touch.pressed = down
		Input.parse_input_event(touch)
	await process_frame
	await process_frame
