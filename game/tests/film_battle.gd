extends SceneTree
## Tự đánh Kẻ Nuốt bằng chính các nút trên màn hình, và chụp ảnh nếu có out=.
##
## orders=read        đáp đúng từng đòn (read, slip là đúng bảy phần mười, guess, press, hold, late là không bấm gì)
## shape=ranks        bấm nút đội hình này trước khi vào trận
## swap=0,2           đổi chỗ hai nhóm trước khi vào trận
## learn=yes          trận đầu tiên: phải qua bài học xếp quân bằng cách bấm hai nhóm đang sáng
## nest=yes           tổ có đủ năm dạng, và thay một nhóm ở góc chọn quân trước khi vào trận
## drill=yes          buổi tập thay vì trận thật
## touch=yes          chạm vào nút thay vì gọi thẳng
## rise=1             thắng thì cho nhóm ở chỗ này hóa hình, đếm từ 0
## lesson=dome        buổi tập ngắn sau chuyến nuôi thân này, chỉ có những nhóm đã nuôi tới lúc đó
## crew=5,4,5         số con của ba nhóm đã nuôi: Vòm, Lướt, Trườn
## others=yes         Trườn đã thành Hàm Cát và Vòm đã thành Hoa Nọc, thay cho Rễ Xương và Mai Đá
## door=yes          thắng thì bơi tiếp qua Cửa Vực tới màn hỏi cuối
## big=yes           bật chữ to
## out=<thư mục> every=0.5 until=60 seed=3

var _args := {"orders": "read", "shape": "ranks", "swap": "", "learn": "", "nest": "", "drill": "", "lesson": "", "touch": "", "big": "", "rise": "1", "crew": "5,4,5", "others": "", "door": "", "out": "", "every": "0.5", "until": "120", "seed": "3"}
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
	Journey.roster = _team()
	Journey.lesson = _args.lesson
	_screen = (load("res://battle.tscn") as PackedScene).instantiate()
	_screen.seed_ = int(_args.seed)
	root.add_child(_screen)
	_play()


## Buổi tập xong là khi đòn nào cũng đã đáp đúng đủ lần.
func _drilled() -> bool:
	return _screen.drill and _screen.battle.boss.moves.keys().all(func(move: String) -> bool:
		return _screen._learned.get(move, 0) >= _screen._lessons())


## Đội vừa nuôi xong. Buổi tập ngắn thì mới nuôi tới thân đang tập.
func _team() -> Roster:
	var roster := Trips.new().begin(4, 5)
	roster.shown_map = true
	var kins: Dictionary = DataFiles.read("kins").bodies
	for i in Trips.ORDER.size():
		var body := Trips.ORDER[i]
		roster.slots[body] = {"kin": kins[body].kins[-1 if _args.others != "" else 0], "leader": ["Tro Nguội", "Vảy Lạnh", "Đáy Vắng"][i], "size": int((_args.crew as String).get_slice(",", i))}
		if body == _args.lesson:
			break
	roster.drilled = _args.learn == ""
	if _args.nest != "":
		roster.spare = {"dome": {"kin": kins.dome.kins[1], "leader": "Muối Đen", "size": 5}, "crawler": {"kin": kins.crawler.kins[1], "leader": "Hàm Lặng", "size": 3}}
	return roster


func _play() -> void:
	await create_timer(1.0).timeout
	if _args.big != "":
		_screen._menu.big_text = true
		_screen._apply_choices()
	await create_timer(1.5).timeout
	if _args.lesson == "":
		await _line_up()
	while not _screen.state.over:
		# Buổi tập ngắn vào thẳng trận, nên có khi nó đã đợi sẵn
		if _screen._busy or _args.lesson == "":
			await _screen.ready_for_input
		if _screen.state.over or _drilled() or _screen.battle.lesson_done(_screen.state):
			break
		if _args.orders == "late" and not _screen.battle.waits(_screen.state) and not _screen.drill:
			while not _screen._busy:
				await process_frame
			continue
		await create_timer(0.8).timeout
		_compare()
		var open := _screen.battle.orders(_screen.state)
		open.erase(Battle.RETREAT)
		for one in open:
			if not _screen.panel._buttons[one].visible or _screen.panel._buttons[one].disabled:
				print("LỆCH: luật cho gọi %s mà nút không bấm được" % one)
		var order: String = _args.orders
		if order == "slip":
			order = "read" if _dice.randf() < 0.7 else "guess"
		if order == "read" or order == "late":
			order = BattleCoach.best(_screen.battle, _screen.state)
		elif order == "guess":
			order = open[_dice.randi_range(0, open.size() - 1)]
		print("%5.1f giây  nhịp %d  %s, đáp %s" % [_time, _screen.state.beat + 1, _screen.state.move, order])
		if _args.lesson == "" and order != Battle.HOLD and _screen.battle.can_fire_up(_screen.state):
			await _press(_screen.panel._buttons[Battle.LEADER_SKILL])
			if not _screen.state.fired_up:
				print("LỆCH: bấm Dốc sức mà không được")
		await _press(_screen.panel._buttons[order])
		if not _screen._busy:
			print("LỆCH: bấm %s mà không ra lệnh" % order)
			break
		_screen.give(Battle.HOLD)  # bấm thêm lúc đang diễn thì phải bị bỏ qua
	await _wrap_up()


func _line_up() -> void:
	if _args.learn != "":
		await _learn()
	if _args.nest != "":
		await _choose()
	if _args.learn == "":
		await _press(_screen.panel._shapes[_args.shape])
	if _args.swap != "":
		for place in (_args.swap as String).split(","):
			_screen.press_row(int(place))
			await create_timer(0.6).timeout
	await create_timer(1.5).timeout
	if _args.learn == "" and _screen.shape != _args.shape:
		print("LỆCH: bấm đội hình %s mà đang là %s" % [_args.shape, _screen.shape])
	await _press(_screen.panel._start)


## Bài học xếp quân: bấm bừa trước đã, cú nào cũng phải có tác dụng (L-031). Rồi làm theo lời gợi ý tới khi hết.
func _learn() -> void:
	await create_timer(1.0).timeout
	for place: int in [2, 0]:
		var before := [_screen.up.row, _line()]
		await _tap(_at(place))
		if [_screen.up.row, _line()] == before:
			print("LỆCH: đang có lời gợi ý mà bấm hàng %d không có gì xảy ra" % place)
	if not _screen.panel._start.is_visible_in_tree() or _screen.panel._start.disabled:
		print("LỆCH: đang có lời gợi ý mà không vào trận được")
	for i in 5:
		var todo := _screen.up.hint(_screen.shape)
		if todo.is_empty():
			break
		await create_timer(1.0).timeout
		await _tap(_at(todo.row))
		await create_timer(1.0).timeout
		await _tap(_store(todo.kin))
	var here := _screen.crew.map(func(one: Dictionary) -> String: return one.body)
	if here != Array(BattleScreen.PLACES):
		print("LỆCH: học xếp quân xong mà ba nhóm đứng ", here)


## Bấm một hàng rồi bấm từng dạng trong kho: đủ con thì vào hàng, thiếu con thì thôi.
func _choose() -> void:
	for one: Dictionary in _screen.sheet.stock.duplicate():
		if _screen.up.place(one.kin) >= 0:
			continue
		var row := _screen.crew.find_custom(func(other: Dictionary) -> bool: return other.body == one.body)
		await _tap(_at(row))
		await create_timer(0.8).timeout
		await _tap(_store(one.kin))
		await create_timer(0.8).timeout
		if (_screen.crew[row].kin == one.kin) != (int(one.size) >= 4):
			print("LỆCH: %s có %d con, bấm vào hàng %d thì ở đó là %s" % [one.kin, one.size, row, _screen.crew[row].kin])
		if _screen.up.row >= 0:
			await _tap(_at(row))


func _line() -> Array[String]:
	return _screen._lineages()


func _at(row: int) -> Vector2:
	return _screen.arena.get_canvas_transform() * _screen.arena.spot(row)


## Ô của một dạng trong kho đội hình.
func _store(kin: String) -> Vector2:
	return _screen.sheet._line(_screen.sheet.stock.find_custom(func(one: Dictionary) -> bool: return one.kin == kin)).get_center()


func _tap(at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = root.get_final_transform() * at
		event.global_position = event.position
		Input.parse_input_event(event)
		await create_timer(0.15).timeout


func _wrap_up() -> void:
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
	if _args.lesson != "":
		var kept: Dictionary = SaveGame.read().data
		if kept.stage != SaveGame.HOME or not _args.lesson in kept.roster.learnt:
			print("LỆCH: tập xong mà sổ chưa ghi là đã học")
		print("buổi tập ngắn xong sau %d nhịp" % _screen.state.beat)
		quit()
		return
	if BattleScreen.drill:
		print("buổi tập xong")
		quit()
		return
	if not _screen.state.won:
		await _go_back()
	print("trận xong: %s sau %d nhịp" % ["thắng" if _screen.state.won else "thua", _screen.state.beat])
	quit()


## Thua thì về bảng đội: số con của từng nhóm phải đúng bằng số con chạy thoát cộng số con đã để ở nhà.
func _go_back() -> void:
	var left := _screen.battle.survivors(_screen.state)
	var by_kin := {}
	for i in _screen.crew.size():
		by_kin[_screen.crew[i].kin] = maxi(1, left[i]) + int(_screen.crew[i].home)
	var over := [_screen.state.won, _screen.state.beat]
	current_scene = _screen
	_screen._hud.chosen.emit("back")
	await create_timer(3.0).timeout
	var home := current_scene as TripScreen
	if home == null or home.board == null:
		print("LỆCH: thua xong bấm về nuôi tiếp mà không về")
	else:
		for one in Trips.new().stock(home.roster):
			if by_kin.has(one.kin) and one.size != by_kin[one.kin]:
				print("LỆCH: nhóm %s về còn %d con, phải là %d" % [one.kin, one.size, by_kin[one.kin]])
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
