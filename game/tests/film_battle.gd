extends SceneTree
## Tự đánh Kẻ Nuốt bằng chính các nút trên màn hình, và chụp ảnh nếu có out=.
##
## orders=read        đáp đúng từng đòn (read, slip là đúng bảy phần mười, guess, press, hold, late là không bấm gì)
## shape=crescent     bấm nút đội hình này trước khi vào trận
## swap=0,2           đổi chỗ hai nhóm trước khi vào trận
## drill=yes          buổi tập thay vì trận thật
## touch=yes          chạm vào nút thay vì gọi thẳng
## rise=1             thắng thì cho nhóm ở chỗ này hóa hình, đếm từ 0
## crew=5,4,5         số con của ba nhóm vừa về tổ: Trườn, Vòm, Lướt
## others=yes         Trườn đã thành Hàm Cát và Vòm đã thành Hoa Nọc, thay cho Rễ Xương và Mai Đá
## door=yes          thắng thì bơi tiếp qua Cửa Vực tới màn hỏi cuối
## big=yes           bật chữ to
## out=<thư mục> every=0.5 until=60 seed=3

var _args := {"orders": "read", "shape": "crescent", "swap": "", "drill": "", "touch": "", "big": "", "rise": "1", "crew": "5,4,5", "others": "", "door": "", "out": "", "every": "0.5", "until": "120", "seed": "3"}
var _screen: BattleScreen
var _time: float = 0.0
var _next: float = 0.0
var _dice := RandomNumberGenerator.new()


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	_dice.seed = int(_args.seed)
	Progress.file = "user://tien-do-tran.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progress.file))
	BattleScreen.drill = _args.drill != ""
	Journey.start()
	Journey.flock = 3
	Journey.base = SaveGame.pack(_base())
	Journey.crew.assign(BossBattle.new().muster(_base().groups))
	_screen = (load("res://battle.tscn") as PackedScene).instantiate()
	_screen.seed_ = int(_args.seed)
	root.add_child(_screen)
	_play()


## Buổi tập xong là khi đòn nào cũng đã đáp đúng đủ lần.
func _drilled() -> bool:
	return _screen.drill and _screen.battle.boss.moves.keys().all(func(move: String) -> bool:
		return _screen._learned.get(move, 0) >= _screen._lessons())


## Đàn vừa về tổ, để thua thì có chỗ mà về nuôi tiếp.
func _base() -> RunState:
	var state := Turn.new("zone_1", "second_run").start({}, 5)
	state.season = 23
	var kins: Dictionary = DataFiles.read("kins").bodies
	for i in 3:
		var group := state.groups[i]
		group.body = kins.keys()[i]
		group.kin = kins[group.body].kins[-1 if _args.others != "" else 0]
		group.size = int((_args.crew as String).get_slice(",", i))
		group.leader = ["Khách", "Dạt", "Trôi"][i]
		group.home = true
		group.at = "rock_cleft"
	return state


func _play() -> void:
	await create_timer(1.0).timeout
	if _args.big != "":
		_screen._menu.big_text = true
		_screen._apply_choices()
	await create_timer(1.5).timeout
	await _press(_screen.panel._shapes[_args.shape])
	if _args.swap != "":
		for place in (_args.swap as String).split(","):
			_screen.swap(int(place))
			await create_timer(0.6).timeout
	await create_timer(1.5).timeout
	if _screen.shape != _args.shape:
		print("LỆCH: bấm đội hình %s mà đang là %s" % [_args.shape, _screen.shape])
	await _press(_screen.panel._start)
	while not _screen.state.over:
		await _screen.ready_for_input
		if _screen.state.over or _drilled():
			break
		if _args.orders == "late" and not _screen.drill:
			continue
		await create_timer(0.8).timeout
		_compare()
		var open := _screen.battle.orders(_screen.state)
		open.erase(Battle.RETREAT)
		var order: String = _args.orders
		if order == "slip":
			order = "read" if _dice.randf() < 0.7 else "guess"
		if order == "read":
			order = BattleCoach.best(_screen.battle, _screen.state)
		elif order == "guess":
			order = open[_dice.randi_range(0, open.size() - 1)]
		print("%5.1f giây  nhịp %d  %s, đáp %s" % [_time, _screen.state.beat + 1, _screen.state.move, order])
		if order != Battle.HOLD and _screen.battle.can_fire_up(_screen.state):
			await _press(_screen.panel._buttons[Battle.LEADER_SKILL])
			if not _screen.state.fired_up:
				print("LỆCH: bấm Dốc sức mà không được")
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
	await create_timer(4.0).timeout
	if _args.door != "" and _screen.state.won:
		_screen._hud.chosen.emit("onward")
		for card in 3:
			await _screen.ready_for_input
			await create_timer(1.6).timeout
			_screen._read_on.emit()
		print("%5.1f giây  tới câu hỏi cuối" % _time)
		await create_timer(4.0).timeout
	if BattleScreen.drill:
		print("buổi tập xong")
		quit()
		return
	if not _screen.state.won:
		await _go_back()
	print("trận xong: %s sau %d nhịp" % ["thắng" if _screen.state.won else "thua", _screen.state.beat])
	quit()


## Thua thì về nuôi tiếp: số con ở nhà phải đúng bằng số con chạy thoát.
func _go_back() -> void:
	var left := _screen.battle.survivors(_screen.state)
	for i in _screen.crew.size():
		left[i] += _screen.crew[i].home
	var by_group := {}
	for i in _screen.crew.size():
		by_group[_screen.crew[i].group] = left[i]
	var over := [_screen.state.won, _screen.state.beat]
	current_scene = _screen
	_screen._hud.chosen.emit("back")
	await create_timer(3.0).timeout
	var home := current_scene as SecondRun
	if home == null:
		print("LỆCH: thua xong bấm về nuôi tiếp mà không về")
	else:
		for i in 3:
			if home.state.groups[i].size != by_group[i]:
				print("LỆCH: nhóm %d về còn %d con, phải là %d" % [i + 1, home.state.groups[i].size, by_group[i]])
		await create_timer(3.0).timeout
	print("trận xong: thua sau %d nhịp" % over[1])
	quit()
	await create_timer(1.0).timeout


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
