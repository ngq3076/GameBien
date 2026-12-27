class_name Situations
## Mở thẳng tới một chỗ bất kỳ trong game, để kiểm chỗ đó khỏi phải chơi từ đầu.

const First := preload("res://tests/film.gd")
const Roads := preload("res://tests/test_trip.gd")
const TEAM: Array[String] = ["stone_shell", "lance_fin", "bone_root"]
const OTHER_TEAM: Array[String] = ["venom_bloom", "lance_fin", "sand_maw"]


## Mỗi ván thử một bộ file riêng. Nhiều ván chạy cùng lúc mà chung file thì ván này xóa mất bản lưu của ván kia, báo lỗi giả.
static func own_files(mark: String) -> void:
	var mine := mark + "-" + str(OS.get_process_id())
	Progress.file = "user://tien-do-%s.cfg" % mine
	SaveGame.file = "user://luu-%s.json" % mine
	PauseMenu.file_path = "user://lua-chon-%s.cfg" % mine
	Tongue.file_path = "user://ngon-ngu-%s.cfg" % mine


static func drop_files() -> void:
	SaveGame.clear()
	for one: String in [Progress.file, PauseMenu.file_path, Tongue.file_path]:
		if FileAccess.file_exists(one):
			DirAccess.remove_absolute(one)


## where: boot (màn vừa tải xong), start, tour (đang đọc bản đồ), board (bảng đội lần đầu), points, puzzles (đã nuôi đủ năm dạng), none (chưa nuôi được dạng nào), puzzle, drill.
## puzzle:23 là thế 2 với dạng thứ 3, đếm từ 0.
## first:4 là chặng một sau bốn mùa, door là vừa tới tổ, đang xem Kẻ Nuốt chắn cửa.
## trip1:3, trip2:5, trip3:4 là chuyến đó sau chừng ấy mùa. others1:8, others3:12 như vậy với Hoa Nọc và Hàm Cát.
## team:1, team:2, team:3 là bảng đội khi đã xong chừng ấy chuyến. lesson:1 tới 3 là buổi tập ngắn sau chuyến đó.
## battle:3 là trận thật sau ba nhịp, rivals:3 như vậy với hai phái kia.
static func open(tree: SceneTree, where: String) -> void:
	var many := int(where.get_slice(":", 1)) if ":" in where else 0
	Journey.start()
	match where.get_slice(":", 0):
		"first":
			_save_first(many)
		"door":
			_save_first(99)
		"trip1", "trip2", "trip3":
			_save_trip(TEAM, int(where.substr(4, 1)), many)
		"others1", "others3":
			_save_trip(OTHER_TEAM, int(where.substr(6, 1)), many)
		"team":
			_save_trip(TEAM, many, 99, SaveGame.HOME)
		"lesson":
			_save_trip(TEAM, many, 99, SaveGame.LESSON)
		"battle":
			_save_battle(TEAM, many)
		"rivals":
			_save_battle(OTHER_TEAM, many)
		"tour":
			SaveGame.write({"stage": SaveGame.HOME, "roster": Trips.new().begin(4, 7).pack()})
		"board":
			SaveGame.write({"stage": SaveGame.HOME, "roster": _fresh().pack()})
		"points":
			SaveGame.write({"stage": SaveGame.HOME, "roster": _fresh().pack(), "open": "points"})
		"boot":
			Journey.stop()
			tree.change_scene_to_file("res://boot.tscn")
			return
		"puzzles":
			Progress.meet(Forms.all())
			tree.change_scene_to_file("res://puzzles.tscn")
			return
		"none":
			tree.change_scene_to_file("res://puzzles.tscn")
			return
		"puzzle":
			TripScreen.level = PuzzleScreen.LEVELS[clampi(floori(many / 10.0), 1, 3) - 1]
			TripScreen.kin = Forms.all()[many % 10] if many > 0 else Kins.LANCE
			tree.change_scene_to_file("res://trip.tscn")
			return
		"drill":
			Journey.stop()
			BattleScreen.drill = true
			tree.change_scene_to_file("res://battle.tscn")
			return
	Journey.stop()
	tree.change_scene_to_file("res://main.tscn")


## Mở rồi đi tiếp như người chơi, tới lúc có việc để làm thì thôi. Thêm được ba chỗ khó tới:
## naming (đang đặt tên đầu đàn), fork (đang chọn ngả), home (nhóm vừa về tổ), fallen (mất cả nhóm giữa chuyến), lost và won (vừa thua, vừa thắng Kẻ Nuốt), question (câu hỏi cuối).
static func arrive(tree: SceneTree, where: String) -> void:
	var stage := where.get_slice(":", 0)
	match stage:
		"home":
			open(tree, "trip1:%d" % (Roads.ROADS[TEAM[0]] as String).count(","))
		"fallen":
			open(tree, "trip1:4")
		"fork":
			open(tree, "trip1:%d" % (_before_body() + 1))
		"naming":
			open(tree, "trip1:%d" % _before_body())
		"lost", "won", "question":
			open(tree, "battle:%d" % (2 if stage == "lost" else 99))
		_:
			open(tree, where)
	for i in 400:
		if tree.current_scene != null and tree.current_scene.is_node_ready():
			break
		await tree.process_frame
	await tree.process_frame
	if not stage in ["boot", "start", "puzzles", "none", "puzzle", "drill"]:
		(tree.current_scene as FirstMinutes)._hud.chosen.emit("resume")
		await _calm(tree)
	elif stage in ["puzzle", "drill"]:
		await _calm(tree)
	if stage == "lost":
		var battle: BattleScreen = tree.current_scene
		if battle._menu._box.visible:
			battle._menu.toggle()
		# Cứ đứng yên cho nó đánh tới lúc thua, đúng như người chơi bỏ mặc
		await _titled(tree)
	elif stage == "fallen":
		var run: TripScreen = tree.current_scene
		run.busy = true
		run.state.lost = true
		run._lose()
		await _titled(tree)
	elif stage == "fork":
		(tree.current_scene as TripScreen).open_fork()
	elif stage == "naming":
		var run: TripScreen = tree.current_scene
		run.press((Roads.ROADS[TEAM[0]] as String).get_slice(",", _before_body()))
		for i in 2400:
			await tree.process_frame
			if run.naming != null:
				return
	elif stage == "home":
		var run: TripScreen = tree.current_scene
		run.press(run.turn.board.data.nest)
		for i in 2400:
			await tree.process_frame
			if run.card != null:
				return
	elif stage in ["won", "question"]:
		var battle: BattleScreen = tree.current_scene
		battle.choose(battle.arena.offered[0])
		await _titled(tree)
		if stage == "won":
			return
		battle._hud.chosen.emit("onward")
		for i in 3000:
			await tree.process_frame
			if battle._reading:
				battle._read_on.emit()
			if battle.arena.dark > 0.3 and not Watch.pressable(tree).filter(func(one: Button) -> bool: return battle._hud.is_ancestor_of(one)).is_empty():
				return


## Đợi tới lúc màn chờ lệnh, hoặc có chữ mời đọc tiếp thì lật trang.
static func _calm(tree: SceneTree) -> void:
	for i in 2400:
		await tree.process_frame
		var scene := tree.current_scene
		if scene == null or scene is FirstMinutes and scene._waiting:
			continue
		if scene.get("_reading"):
			if scene is FirstMinutes and scene.state.reached_nest:
				return
			scene.emit_signal("_read_on" if scene is BattleScreen else "read_on")
		elif scene is BattleScreen and (not scene._busy or tree.paused or not scene.arena.offered.is_empty()):
			return
		elif scene is TripScreen and (scene.tour != null or scene.board != null or scene.points != null or scene.fork != null or scene.card != null or scene.naming != null):
			return
		elif scene is TripScreen and scene.state != null and not scene.busy:
			return
		elif scene is FirstMinutes and not scene._busy:
			return


## Theo đường mẫu của chuyến 1 thì còn đúng một mùa nữa là mọc thân.
static func _before_body() -> int:
	var turn := Trips.new().turn_for(Trips.ORDER[0])
	var state := Roads.laid(turn.start())
	var road := (Roads.ROADS[TEAM[0]] as String).split(",")
	for i in road.size():
		turn.play(state, road[i])
		if state.groups[0].body != "":
			return i
	return 0


## Đội vừa thấy Kẻ Nuốt, đã được dạy đọc bản đồ.
static func _fresh() -> Roster:
	var roster := Trips.new().begin(4, 7)
	roster.shown_map = true
	return roster


static func _titled(tree: SceneTree) -> void:
	for i in 6000:
		await tree.process_frame
		var hud: Hud = tree.current_scene.get("_hud")
		if not Watch.pressable(tree).filter(func(one: Button) -> bool: return hud.is_ancestor_of(one)).is_empty():
			return


static func _save_first(many: int) -> void:
	var turn := Turn.new()
	var state := turn.start()
	var guide := Guide.new()
	for area in First.STEPS.split(",").slice(0, many):
		guide.note(state, turn.play(state, area))
	SaveGame.write({"stage": SaveGame.FIRST, "state": SaveGame.pack(state), "eaten": guide.eaten, "stalled": guide.stalled, "been": guide.been})


## Ba chuyến theo thứ tự, mỗi chuyến một ngả trong aims. Đi đường mẫu, rồi dừng ở chuyến trip sau many mùa.
static func _save_trip(aims: Array[String], trip: int, many: int, stage: String = SaveGame.TRIP) -> void:
	var trips := Trips.new()
	var roster := _fresh()
	trips.pack_bags(roster, trips.split(trips.points(roster)))
	for i in trip:
		var body := Trips.ORDER[i]
		var turn := trips.turn_for(body)
		var state := Roads.laid(trips.set_out(roster, body, turn))
		var past: Array = []
		var road := (Roads.ROADS[aims[i]] as String).split(",")
		for step in road.slice(0, many if i == trip - 1 else road.size()):
			past.append(SaveGame.pack(state))
			_choose(trips, roster, turn, state, aims[i])
			turn.play(state, step)
		_choose(trips, roster, turn, state, aims[i])
		if i < trip - 1 or stage != SaveGame.TRIP:
			trips.bring_home(roster, body, state)
			roster.learnt.append(body)
			continue
		SaveGame.write({"stage": SaveGame.TRIP, "roster": roster.pack(), "body": body, "state": SaveGame.pack(state), "past": past.slice(-2)})
	if stage != SaveGame.TRIP:
		var data := {"stage": stage, "roster": roster.pack()}
		if stage == SaveGame.LESSON:
			data.body = Trips.ORDER[trip - 1]
		SaveGame.write(data)


static func _choose(trips: Trips, roster: Roster, turn: Turn, state: RunState, aim: String) -> void:
	var group := state.groups[0]
	if trips.asks_name(roster, turn.board.data.body, state):
		trips.christen(roster, turn.board.data.body, state, turn.leaders.ideas(state.named, state.name_seed)[0])
	if group.body != "" and group.aim == "":
		turn.kins.choose(group, aim)


static func _save_battle(aims: Array[String], many: int) -> void:
	_save_trip(aims, 3, 99, SaveGame.HOME)
	var roster := Roster.unpack(SaveGame.read().data.roster)
	roster.drilled = true
	var places := BattleScreen.PLACES
	var crew := Trips.new().crew(roster)
	crew.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return places.find(a.body) < places.find(b.body))
	var kins: Array[String] = []
	kins.assign(crew.map(func(one: Dictionary) -> String: return one.kin))
	var sizes: Array[int] = []
	sizes.assign(crew.map(func(one: Dictionary) -> int: return one.size))
	var battle := BossBattle.new()
	var state := battle.line_up(kins, 3, sizes, "ranks")
	var orders: Array[String] = []
	var given := 0
	while given < many and not state.over:
		if given > 2 and battle.fire_up(state):
			orders.append(BossBattle.FIRE)
		orders.append(BattleCoach.best(battle, state))
		battle.play(state, orders[-1])
		given += 1
	SaveGame.write({"stage": SaveGame.BATTLE, "roster": roster.pack(), "places": kins, "shape": "ranks", "seed": 3, "orders": orders})
