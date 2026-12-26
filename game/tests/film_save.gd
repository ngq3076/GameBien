extends SceneTree
## Tắt rồi mở lại, đi bằng đúng nút Chơi tiếp ở màn đầu, và so màn hình với ván đã lưu.
##
## at=trip2:5         chuyến nuôi thứ hai, sau 5 mùa của đường mẫu
## at=team:1          bảng đội sau chuyến đầu. at=points là màn Mang theo gì, at=lesson:2 là buổi tập ngắn sau chuyến 2
## at=door            vừa tới tổ, đang xem cảnh Kẻ Nuốt chắn cửa
## at=battle:3        trận với Kẻ Nuốt, sau 3 nhịp đáp đúng
## at=battle:99       trận đã thắng mà chưa kịp chọn đầu đàn hóa hình
## at=first:6         chặng một, sau 6 mùa
## out=<thư mục>      chụp màn đầu và màn sau khi mở lại


var _args := {"at": "trip2:5", "out": ""}


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	Progress.file = "user://tien-do-thu.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	SaveGame.clear()
	Situations.open(self, _args.at)
	_go.call_deferred(_args.at.get_slice(":", 0))


func _go(stage: String) -> void:
	await create_timer(2.0).timeout
	await _shoot("mo-dau")
	var saved: Dictionary = SaveGame.read().data
	var title: String = FirstMinutes.where(saved)
	if not Watch.pressable(self).any(func(one: Button) -> bool: return one.text == title):
		print("LỆCH: màn đầu không có nút \"%s\"" % title)
	(current_scene as FirstMinutes)._hud.chosen.emit("resume")
	await create_timer(6.0).timeout
	await _shoot(stage)
	var here := "board" if current_scene.get("board") != null else ("points" if current_scene.get("points") != null else "")
	if stage == "team" or stage == "points":
		_same("màn đang mở", here, "board" if stage == "team" else "points")
	elif stage == "board":
		_same("màn đang mở", here, "board")
	elif stage == "door":
		_same("cảnh chắn cửa", (current_scene as FirstMinutes)._busy and current_scene.state.reached_nest, true)
	elif stage == "lesson":
		_same("đòn đang tập", (current_scene as BattleScreen).lesson, saved.body)
		_same("các nhóm ra sân", (current_scene as BattleScreen).panel.callers.size(), int((_args.at as String).get_slice(":", 1)))
	elif stage == SaveGame.BATTLE:
		var battle := current_scene as BattleScreen
		_same("số nhịp", battle.state.beat, saved.orders.filter(func(order: String) -> bool: return order != BossBattle.FIRE).size())
		_same("ba dạng ra trận", battle.crew.map(func(one: Dictionary) -> String: return one.kin), saved.places)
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
