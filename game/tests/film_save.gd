extends SceneTree
## Tắt rồi mở lại, đi bằng đúng nút Chơi tiếp ở màn đầu, và so màn hình với ván đã lưu.
##
## at=second:5        lượt hai, sau 5 mùa của lời giải mẫu
## at=battle:3        trận với Kẻ Nuốt, sau 3 nhịp đáp đúng
## at=battle:99       trận đã thắng mà chưa kịp chọn đầu đàn hóa hình
## at=first:6         lượt đầu, sau 6 mùa
## out=<thư mục>      chụp màn đầu và màn sau khi mở lại

const First := preload("res://tests/film.gd")
const Second := preload("res://tests/film_second.gd")

var _args := {"at": "second:5", "out": ""}


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	Progress.file = "user://tien-do-thu.cfg"
	SaveGame.file = "user://luu-thu.json"
	SaveGame.clear()
	var stage: String = _args.at.get_slice(":", 0)
	var many := int(_args.at.get_slice(":", 1))
	Journey.start()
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
	var team: Array[String] = ["bone_root", "lance_fin", "bone_root"]
	var sizes: Array[int] = [5, 4, 4]
	var state := battle.line_up(team, 3, sizes)
	var orders: Array[String] = []
	while orders.size() < many and not state.over:
		orders.append(BattleCoach.best(battle, state))
		battle.play(state, orders[-1])
	var crew: Array[Dictionary] = []
	for i in 3:
		crew.append({"name": ["Khách", "Dạt", "Trôi"][i], "kin": team[i], "size": sizes[i]})
	SaveGame.write({"stage": SaveGame.BATTLE, "crew": crew, "team": team, "seed": 3, "orders": orders})


func _go(stage: String) -> void:
	await create_timer(2.0).timeout
	await _shoot("mo-dau")
	var saved: Dictionary = SaveGame.read().data
	(current_scene as FirstMinutes)._hud.chosen.emit("resume")
	await create_timer(6.0).timeout
	await _shoot(stage)
	if stage == SaveGame.BATTLE:
		var battle := current_scene as BattleScreen
		_same("số nhịp", battle.state.beat, saved.orders.size())
		_same("tên đầu đàn", battle.names[0], "Khách")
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
