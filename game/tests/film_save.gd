extends SceneTree
## Tắt rồi mở lại, đi bằng đúng nút Chơi tiếp ở màn đầu, và so màn hình với ván đã lưu.
##
## at=second:5        chặng nuôi đàn, sau 5 mùa của lời giải mẫu
## at=battle:3        trận với Kẻ Nuốt, sau 3 nhịp đáp đúng
## at=battle:99       trận đã thắng mà chưa kịp chọn đầu đàn hóa hình
## at=first:6         chặng một, sau 6 mùa
## out=<thư mục>      chụp màn đầu và màn sau khi mở lại

const First := preload("res://tests/film.gd")
const Second := preload("res://tests/film_second.gd")

var _args := {"at": "second:5", "out": ""}


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	Progress.file = "user://tien-do-thu.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	SaveGame.clear()
	var stage: String = _args.at.get_slice(":", 0)
	var many := int(_args.at.get_slice(":", 1))
	Journey.start()
	Journey.flock = 3
	call("_save_" + stage, many)
	Journey.stop()
	change_scene_to_file("res://main.tscn")
	_go.call_deferred(stage)


func _save_first(many: int) -> void:
	var turn := Turn.new()
	var state := turn.start()
	var guide := Guide.new()
	for area in First.STEPS.split(",").slice(0, many):
		guide.note(state, turn.play(state, area))
	SaveGame.write({"stage": SaveGame.FIRST, "state": SaveGame.pack(state), "eaten": guide.eaten, "stalled": guide.stalled, "been": guide.been})


func _save_second(many: int) -> void:
	var turn := Turn.new("zone_1", "second_run")
	var state := turn.start({"recall": 2}, 7)
	var past: Array = []
	for season in Second.SOLUTION.split("/").slice(0, many):
		past.append(SaveGame.pack(state))
		var orders := {}
		for order in season.split(","):
			orders[int(order.get_slice(":", 0))] = order.get_slice(":", 1)
		turn.play_all(state, orders)
	SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(state), "bites": 0, "past": past.slice(-2)})


func _save_battle(many: int) -> void:
	var battle := BossBattle.new()
	var team: Array[String] = ["stone_shell", "lance_fin", "bone_root"]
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


func _go(stage: String) -> void:
	await create_timer(2.0).timeout
	await _shoot("mo-dau")
	var saved: Dictionary = SaveGame.read().data
	(current_scene as FirstMinutes)._hud.chosen.emit("resume")
	await create_timer(6.0).timeout
	await _shoot(stage)
	if stage == SaveGame.BATTLE:
		var battle := current_scene as BattleScreen
		_same("số nhịp", battle.state.beat, saved.orders.filter(func(order: String) -> bool: return order != BattleScreen.FIRE).size())
		_same("tên đầu đàn", battle.crew[0].name, "Khách")
		for i in 3:
			if not battle.state.over:
				_same("số con hàng %d" % i, battle.arena.rows[i].cells.size(), battle.state.sides[0][i].alive())
	else:
		var state: RunState = current_scene.state
		var view: Stage = current_scene.stage
		_same("trạng thái", SaveGame.pack(state), saved.state)
		for i in state.groups.size():
			_same("số con nhóm %d" % i, view.flocks[i].cells.size(), state.groups[i].size)
			_same("chỗ nhóm %d" % i, view.flocks[i].center.distance_to(current_scene.turn.board.position(state.groups[i].at)) < 190.0, true)
	print("mở lại %s xong, đã chơi %d mili giây" % [_args.at, Journey.elapsed()])
	quit()


func _same(what: String, got: Variant, want: Variant) -> void:
	if got != want:
		print("LỆCH %s: %s, phải là %s" % [what, got, want])


func _shoot(name_: String) -> void:
	if _args.out == "":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [_args.out, name_], 0.9)
