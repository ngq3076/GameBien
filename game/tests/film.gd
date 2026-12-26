extends SceneTree
## Tự chơi Năm phút đầu từ đầu tới cuối và chụp lại, để xem tận mắt thay vì đoán.
##
## godot --path game --fixed-fps 24 --script res://tests/film.gd -- out=/tmp/phim every=1.0
##   out     thư mục lưu ảnh        every   cách mấy giây chụp một tấm (0 là không chụp)
##   until   dừng sau mấy giây      steps   danh sách ô, cách nhau bằng dấu phẩy
##   skip    bỏ qua mấy giây đầu, không vẽ, cho nhanh
##   steps=random:60:7  bấm bừa 60 mùa với seed 7, để tìm lỗi trong phần diễn. Thêm --headless cho nhanh
##   touch=yes  đi bằng cách chạm như trên màn cảm ứng: chạm lần đầu chỉ xem trước, chạm lại mới đi
## Thêm --write-movie ten.avi thì có luôn phim kèm tiếng.

const STEPS := "warm_pool,warm_pool,gravel_flat,before_gap,narrow_gap,open_sky,slant,moss_shelf,slant,stone_door,second_gap,rock_cleft"

var _args: Dictionary = {"out": "", "every": "1.0", "until": "400", "steps": STEPS, "think": "1.3", "skip": "0", "title": "1.6", "touch": ""}
var _game: FirstMinutes
var _stage: Stage
var _time: float = 0.0
var _next: float = 0.0
var _count: int = 0
## Người gác ngồi xem trọn ván. Người quậy hay bỏ đi giữa chừng nên ít khi thấy một mùa diễn tới cuối.
var _watch := Watch.new()
var _told := {}


func _read_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if "=" in arg:
			_args[arg.get_slice("=", 0)] = arg.get_slice("=", 1)
	if _args.out != "":
		DirAccess.make_dir_recursive_absolute(_args.out)


func _initialize() -> void:
	_read_args()
	Progress.file = "user://tien-do-thu.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	_game = (load("res://main.tscn") as PackedScene).instantiate()
	_game.follow_mouse = false
	_game.scripted = true
	_stage = _game.stage
	root.add_child(_game)
	current_scene = _game
	_play()


## Chạm vào giữa ô, đi đúng đường mà ngón tay thật đi: qua Input, không gọi thẳng hàm của game.
func _tap(area: String) -> void:
	var at := _game.turn.board.position(area) if area != _game.state.group_at else _game.stage.cells.center
	for down: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = root.get_final_transform() * (_stage.get_canvas_transform() * at)
		touch.pressed = down
		Input.parse_input_event(touch)
	await process_frame
	await process_frame


func _play_by_touch(steps: PackedStringArray) -> void:
	for step in steps:
		await _game.ready_for_input
		var season := _game.state.season
		await _tap(step)
		_same("chạm lần đầu vào %s mà đã đi" % step, _game.state.season, season)
		_same("chạm lần đầu vào %s mà không xem trước" % step, int(_game._hover == step), 1)
		await _tap(step)
		_same("chạm lại %s mà chưa đi" % step, _game.state.season, season + 1)
	await create_timer(1.0).timeout
	print("chạm: tới Khe Đá" if _game.state.reached_nest else "chạm: dừng ở " + _game.state.group_at)
	quit()


func _play() -> void:
	await create_timer(float(_args.title)).timeout
	_game.begin()
	if (_args.steps as String).begins_with("random"):
		await _play_blindly((_args.steps as String).split(":"))
		return
	if _args.touch != "":
		await _play_by_touch((_args.steps as String).split(",", false))
		return
	for step: String in (_args.steps as String).split(",", false):
		await _game.ready_for_input
		await create_timer(float(_args.think) * 0.5).timeout
		_game.point_at(step)
		await create_timer(float(_args.think)).timeout
		print("%6.1f giây  mùa %d  %s -> %s" % [_time, _game.state.season + 1, _game.state.group_at, step])
		_game.press(step)


## Bấm bừa, kể cả bấm vào chỗ không đi được và bấm lúc đang diễn.
func _play_blindly(how: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(how[2])
	var bites := 0
	while _game.state.season < int(how[1]) and not _game.state.reached_nest:
		await _game.ready_for_input
		_compare()
		var choices: Array = _game.turn.board.links(_game.state.group_at).duplicate()
		choices.append(_game.state.group_at)
		for i in 6:
			var pick: String = choices[rng.randi() % choices.size()]
			_game.point_at(pick)
			await create_timer(0.05).timeout
			_game.press(pick)
			if _game._busy:
				if rng.randf() < 0.3:
					_game.press(pick)
				break
		if not _game._busy:
			_game.press(_game.state.group_at)
		bites += int(_game.state.group_size == 1 and _game.state.season > 3)
	await create_timer(26.0 if _game.state.reached_nest else 1.0).timeout
	print("bấm bừa seed %s: %d mùa, còn %d con, %s, %d mùa chỉ còn một con" % [how[2], _game.state.season, _game.state.group_size,
		"tới Khe Đá" if _game.state.reached_nest else "ở " + _game.state.group_at, bites])
	quit()


## Trên màn hình có đúng bằng trong luật không: mấy con, đứng ở đâu, bầy săn ở đâu, còn bao nhiêu mồi, máu và nọc ở ô nào.
func _compare() -> void:
	compare(_stage, _game.state)


func compare(stage: Stage, state: RunState) -> void:
	var board := stage.turn.board
	for i in state.groups.size():
		_same("số con nhóm %d" % (i + 1), stage.flocks[i].cells.size(), state.groups[i].size)
		_same("tên đầu đàn nhóm %d" % (i + 1), int(state.groups[i].size > 0 and stage.flocks[i].title != state.groups[i].leader), 0)
		if state.active(i):
			_same("nhóm %d lệch chỗ %.0f điểm" % [i + 1, stage.flocks[i].center.distance_to(board.position(state.groups[i].at))], int(stage.flocks[i].center.distance_to(board.position(state.groups[i].at)) > 230.0), 0)
	for hunter in state.hunters:
		var pack := stage.packs[hunter.id]
		_same("bầy %s lệch chỗ" % hunter.id, int(pack._progress >= 1.0 and pack.center.distance_to(stage.den(hunter)) > 5.0), 0)
	for id in state.prey:
		_same("mồi ở " + id, stage.drifters.count(id), state.prey[id])
	for id in board.areas:
		_same("máu ở " + id, _cloud(stage.blood, id), int(state.blood.get(id, 0)))
		_same("nọc ở " + id, _cloud(stage.venom, id), int(state.venom.get(id, 0)))


## Đám khói ở ô này đang vẽ mấy vết.
func _cloud(view: BloodView, area: String) -> int:
	var puffs := view._puffs.filter(func(puff: BloodView.Puff) -> bool: return puff.area == area and puff.target > 0.0)
	return roundi(puffs.size() / float(BloodView.PER_LEVEL))


func _same(what: String, shown: int, real: int) -> void:
	if shown != real:
		print("LỆCH mùa %d: %s, trên màn hình %d, trong luật %d" % [_stage.state.season, what, shown, real])


func _process(delta: float) -> bool:
	_time += delta
	for wrong in _watch.look(self, delta):
		if not _told.has(wrong):
			_told[wrong] = true
			print("LỆCH giây %.1f: %s" % [_time, wrong])
	# Không quay phim thì chỉ vẽ vài hình ngay trước mỗi tấm ảnh: nhanh hơn nhiều mà ảnh vẫn y như cũ.
	var idle := float(_args.every) > 0.0 and not OS.has_feature("movie") and _time + 3.0 * delta < _next
	RenderingServer.render_loop_enabled = _time >= float(_args.skip) and not idle
	if float(_args.every) > 0.0 and _time >= float(_args.skip) and _args.out != "" and _time >= _next:
		_next = maxf(_next, float(_args.skip)) + float(_args.every)
		_shoot()
	return _time > float(_args.until)


## Lưu ảnh, kèm một file ghi mỗi con đang ở đâu trên màn hình để tools/soi_hinh.py đo độ rõ.
func _shoot() -> void:
	var at := _time
	await RenderingServer.frame_post_draw
	var name_ := "%s/%06.1f" % [_args.out, at]
	root.get_texture().get_image().save_jpg(name_ + ".jpg", 0.92)
	FileAccess.open(name_ + ".json", FileAccess.WRITE).store_string(JSON.stringify(_who_is_where()))
	_count += 1


func _who_is_where() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	# Màn chữ ở cuối cố ý làm biển tối đi, không đo độ rõ ở đó
	if not is_instance_valid(_stage) or _stage.flocks.is_empty() or (_stage.over and _stage.dark > 0.7):
		return found
	for flock in _stage.flocks:
		for cell: Dictionary in flock.cells:
			_note(found, "me", cell.at, 46.0 * cell.grown)
	for spot in _stage.drifters.spots(_stage.cells.center, 20):
		_note(found, "prey", spot, 34.0)
	for pack: LeechPackView in _stage.packs.values():
		_note(found, "hunter", pack.middle(), 95.0)
	var clouds: Dictionary[String, Vector3] = {}
	for puff in _stage.blood._puffs:
		if puff.target > 0.0 and puff.area != "trail":
			var sum: Vector3 = clouds.get(puff.area, Vector3.ZERO)
			clouds[puff.area] = sum + Vector3(puff.at.x, puff.at.y, 1.0)
	for area in clouds:
		# Kẻ Nuốt nằm đè lên Cửa Vực thì máu ở đó khuất dưới đầu nó, đúng như ý đồ của cảnh
		if clouds[area].z >= 17.0 and not (area == "abyss_door" and _stage.boss != null):
			_note(found, "blood", Vector2(clouds[area].x, clouds[area].y) / clouds[area].z, 85.0)
	return found


func _note(found: Array[Dictionary], kind: String, at: Vector2, radius: float) -> void:
	var camera := _stage.sea.camera
	var view := Vector2(root.get_visible_rect().size)
	var screen := (at - camera.get_screen_center_position()) * camera.zoom.x + view * 0.5
	var size := radius * camera.zoom.x
	if Rect2(Vector2.ZERO, view).grow(-size).has_point(screen):
		found.append({"kind": kind, "x": screen.x, "y": screen.y, "r": size})
