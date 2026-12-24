extends SceneTree
## Tự đánh Kẻ Nuốt bằng chính các nút trên màn hình, và chụp ảnh nếu có out=.
##
## orders=read        đáp đúng từng đòn (read, guess, press, hold)
## team=bone_root,lance_fin,bone_root
## touch=yes          chạm vào nút thay vì gọi thẳng
## risen=2           đầu đàn thứ hai đã hóa hình từ trước
## rise=1            thắng thì cho hàng này hóa hình, đếm từ 0
## crew=5,4,5        nối từ lượt hai, mỗi hàng chừng này con
## door=yes          thắng thì bơi tiếp qua Cửa Vực tới màn hỏi cuối
## big=yes           bật chữ to
## out=<thư mục> every=0.5 until=60 seed=3

var _args := {"orders": "read", "team": "bone_root,lance_fin,bone_root", "touch": "", "big": "", "risen": "", "rise": "1", "crew": "", "door": "", "out": "", "every": "0.5", "until": "90", "seed": "3"}
var _screen: BattleScreen
var _time: float = 0.0
var _next: float = 0.0
var _dice := RandomNumberGenerator.new()


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	_dice.seed = int(_args.seed)
	Progress.file = "user://tien-do-tran.cfg"
	SaveGame.file = "user://luu-thu.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progress.file))
	if _args.risen != "":
		Progress.rise(int(_args.risen), "Dạt")
	BattleScreen.team.assign((_args.team as String).split(","))
	if _args.crew != "":
		Journey.start()
		for size in (_args.crew as String).split(","):
			Journey.crew.append({"name": ["Khách", "Dạt", "Trôi"][Journey.crew.size()], "kin": BattleScreen.team[Journey.crew.size()], "size": int(size)})
	_screen = (load("res://battle.tscn") as PackedScene).instantiate()
	_screen.seed_ = int(_args.seed)
	root.add_child(_screen)
	_play()


func _play() -> void:
	await create_timer(1.0).timeout
	if _args.big != "":
		_screen._menu.big_text = true
		_screen._apply_choices()
	await create_timer(2.0).timeout
	await _press(_screen.panel._start)
	while not _screen.state.over:
		await _screen.ready_for_input
		if _screen.state.over:
			break
		await create_timer(0.8).timeout
		_compare()
		var open := _screen.battle.orders(_screen.state)
		open.erase(Battle.RETREAT)
		var order: String = _args.orders
		if order == "read":
			order = BattleCoach.best(_screen.battle, _screen.state)
		elif order == "guess":
			order = open[_dice.randi_range(0, open.size() - 1)]
		print("%5.1f giây  nhịp %d  %s, đáp %s" % [_time, _screen.state.beat + 1, _screen.state.move, order])
		await _press(_screen.panel._buttons[order])
		if not _screen._busy:
			print("LỆCH: bấm %s mà không ra lệnh" % order)
			break
		_screen.give(Battle.HOLD)  # bấm thêm lúc đang diễn thì phải bị bỏ qua
	if _screen.state.won:
		while _screen.arena.offered.is_empty():
			await process_frame
		await create_timer(2.0).timeout
		_screen.choose(int(_args.rise))
		await create_timer(12.0).timeout
		if not Progress.risen().has(int(_args.rise) + 1):
			print("LỆCH: hóa hình xong mà không ghi lại")
	await create_timer(4.0).timeout
	if _args.door != "" and _screen.state.won:
		_screen._hud.chosen.emit("onward")
		for card in 3:
			await _screen.ready_for_input
			await create_timer(1.6).timeout
			_screen._read_on.emit()
		print("%5.1f giây  tới câu hỏi cuối" % _time)
		await create_timer(4.0).timeout
	print("trận xong: %s sau %d nhịp" % ["thắng" if _screen.state.won else "thua", _screen.state.beat])
	quit()


func _press(button: Button) -> void:
	if _args.touch == "":
		button.pressed.emit()
		return
	for down: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = root.get_final_transform() * button.get_global_rect().get_center()
		touch.pressed = down
		Input.parse_input_event(touch)
		await create_timer(0.08).timeout


## Số con ở từng hàng trên màn hình phải bằng trong luật.
func _compare() -> void:
	for i in 3:
		var real: int = _screen.state.sides[0][i].alive()
		if _screen.arena.rows[i].cells.size() != real:
			print("LỆCH nhịp %d: hàng %d hiện %d con, trong luật %d" % [_screen.state.beat, i, _screen.arena.rows[i].cells.size(), real])


func _process(delta: float) -> bool:
	_time += delta
	if _args.out != "" and _time >= _next:
		_next += float(_args.every)
		_shoot("%s/%06.1f.jpg" % [_args.out, _time])
	RenderingServer.render_loop_enabled = _args.out != "" and _time + 3.0 * delta >= _next
	return _time > float(_args.until)


func _shoot(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(file, 0.9)
