class_name Situations
## Mở thẳng tới một chỗ bất kỳ trong game, để kiểm chỗ đó khỏi phải chơi từ đầu.

const First := preload("res://tests/film.gd")
const Second := preload("res://tests/film_second.gd")


## where: start, points, puzzles, drill, puzzle, hoặc first:4, second:12, battle:3 là ván lưu ở mùa hay nhịp đó.
## others:14 như second:14, rivals:3 như battle:3, nhưng là đàn có Hàm Cát và Hoa Nọc.
static func open(tree: SceneTree, where: String) -> void:
	var many := int(where.get_slice(":", 1)) if ":" in where else 0
	Journey.start()
	Journey.flock = 3
	match where.get_slice(":", 0):
		"first":
			_save_first(many)
		"second":
			_save_second(Second.SOLUTION, many)
		"others":
			_save_second(Second.OTHERS, many)
		"battle":
			_save_battle(["stone_shell", "lance_fin", "bone_root"], many)
		"rivals":
			_save_battle(["venom_bloom", "lance_fin", "sand_maw"], many)
		"points":
			tree.change_scene_to_file("res://second_run.tscn")
			return
		"puzzles":
			tree.change_scene_to_file("res://puzzles.tscn")
			return
		"puzzle":
			SecondRun.level = "puzzle_1"
			SecondRun.kin = Kins.LANCE
			tree.change_scene_to_file("res://second_run.tscn")
			return
		"drill":
			Journey.stop()
			BattleScreen.drill = true
			tree.change_scene_to_file("res://battle.tscn")
			return
	Journey.stop()
	tree.change_scene_to_file("res://main.tscn")


## Mở rồi đi tiếp như người chơi, tới lúc có việc để làm thì thôi. Thêm được ba chỗ khó tới:
## home (đàn vừa về đủ tổ), fallen (mất đàn lúc đang nuôi), lost và won (vừa thua, vừa thắng Kẻ Nuốt), question (câu hỏi cuối).
static func arrive(tree: SceneTree, where: String) -> void:
	var stage := where.get_slice(":", 0)
	match stage:
		"home":
			open(tree, "second:%d" % (Second.SOLUTION.count("/") + 1))
		"fallen":
			open(tree, "second:12")
		"lost", "won", "question":
			open(tree, "battle:%d" % (2 if stage == "lost" else 99))
		_:
			open(tree, where)
	for i in 400:
		if tree.current_scene != null and tree.current_scene.is_node_ready():
			break
		await tree.process_frame
	await tree.process_frame
	if stage in ["first", "second", "others", "battle", "rivals", "home", "fallen", "lost", "won", "question"]:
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
		var run: SecondRun = tree.current_scene
		run.busy = true
		run.state.lost = true
		run._lose()
		await _titled(tree)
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
			scene.emit_signal("_read_on" if scene is BattleScreen else "read_on")
		elif scene is BattleScreen and (not scene._busy or not scene.arena.offered.is_empty()):
			return
		elif scene is SecondRun and scene.state != null and (not scene.busy or scene.state.reached_nest):
			return
		elif scene is FirstMinutes and not scene._busy:
			return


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


static func _save_second(way: String, many: int) -> void:
	var turn := Turn.new("zone_1", "second_run")
	var state := turn.start({"recall": 2}, 7)
	var past: Array = []
	for season in way.split("/").slice(0, many):
		past.append(SaveGame.pack(state))
		var orders := {}
		for order in season.split(","):
			orders[int(order.get_slice(":", 0))] = order.get_slice(":", 1)
		turn.play_all(state, orders)
	SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(state), "bites": 0, "past": past.slice(-2)})


static func _save_battle(team: Array[String], many: int) -> void:
	var battle := BossBattle.new()
	var sizes: Array[int] = [5, 4, 4]
	var base := Turn.new("zone_1", "second_run").start({}, 5)
	base.season = 23
	for i in 3:
		base.groups[i].leader = ["Khách", "Dạt", "Trôi"][i]
		base.groups[i].kin = team[i]
		base.groups[i].body = ["dome", "glider", "crawler"][i]
		base.groups[i].size = sizes[i]
	Journey.base = SaveGame.pack(base)
	var state := battle.line_up(team, 3, sizes, "crescent")
	var orders: Array[String] = []
	var given := 0
	while given < many and not state.over:
		if given > 2 and battle.fire_up(state):
			orders.append(BattleScreen.FIRE)
		orders.append(BattleCoach.best(battle, state))
		battle.play(state, orders[-1])
		given += 1
	SaveGame.write({"stage": SaveGame.BATTLE, "crew": battle.muster(base.groups), "base": Journey.base, "places": [0, 1, 2],
		"shape": "crescent", "seed": 3, "orders": orders})


