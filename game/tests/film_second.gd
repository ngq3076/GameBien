extends "res://tests/film.gd"
## Tự chơi chặng nuôi đàn, cùng cách và cùng tham số với film.gd.
##
## steps là các mùa cách nhau bằng dấu gạch chéo, mỗi mùa là "nhóm:ô,nhóm:ô"
## steps=random:60:7  đặt lệnh bừa 60 mùa, thỉnh thoảng lùi lại, rồi so màn hình với luật
## steps=others      nuôi ra Hàm Cát và Hoa Nọc, dùng cả hai chiêu, rồi về tổ
## touch=yes          đặt mọi lệnh và bấm Qua mùa bằng ngón tay
## gifts=2,1,2        số điểm cho Giáp, Sinh sản, Lý trí
## onward=yes         về tổ rồi thì ra đánh Kẻ Nuốt luôn, và so đội hình với ba nhóm
## level=puzzle_1 kin=lance_fin  chơi thế cờ bằng đáp án, thay cho chặng nuôi đàn

const Puzzles := preload("res://tests/test_puzzles.gd")

## Nuôi từ ba con rời nhau tới đủ ba phái rồi về tổ, do nút Gợi ý tìm ra.
const SOLUTION := "0:warm_pool,1:slant,2:deep_run" \
	+ "/0:gravel_flat,1:stone_door,2:deep_run" \
	+ "/0:gravel_flat,1:slant,2:deep_run" \
	+ "/0:warm_pool,1:slant,2:moss_shelf" \
	+ "/0:warm_pool,1:moss_shelf,2:slant" \
	+ "/0:warm_pool,1:slant,2:stone_door" \
	+ "/0:gravel_flat,1:slant,2:second_gap" \
	+ "/0:before_gap,1:slant,2:stone_door" \
	+ "/0:lower_run,1:slant,2:second_gap" \
	+ "/0:before_gap,1:slant,2:stone_door" \
	+ "/0:before_gap,1:moss_shelf,2:slant" \
	+ "/0:lower_run,1:moss_shelf,2:stone_door" \
	+ "/0:before_gap,1:slant,2:second_gap" \
	+ "/0:before_gap,1:slant,2:stone_door" \
	+ "/0:narrow_gap,1:slant,2:sun_step" \
	+ "/0:before_gap,1:slant,2:open_sky" \
	+ "/0:clean,1:seal,2:sun_step" \
	+ "/0:narrow_gap,1:moss_shelf,2:open_sky" \
	+ "/0:open_sky,1:slant,2:stone_door" \
	+ "/0:slant,1:stone_door,2:second_gap" \
	+ "/0:stone_door,1:second_gap,2:rock_cleft" \
	+ "/0:second_gap,1:rock_cleft" \
	+ "/0:rock_cleft"

## Ngả còn lại: Hàm Cát giăng bẫy bắt được bầy săn, Hoa Nọc gieo nọc, không nhóm nào bị cắn.
const OTHERS := "0:warm_pool,1:slant,2:moss_shelf" \
	+ "/0:warm_pool,1:stone_door,2:slant" \
	+ "/0:warm_pool,1:stone_door,2:slant" \
	+ "/0:warm_pool,1:second_gap,2:slant" \
	+ "/0:warm_pool,1:second_gap,2:slant" \
	+ "/0:warm_pool,1:stone_door,2:slant" \
	+ "/0:gravel_flat,1:slant,2:moss_shelf" \
	+ "/0:trap,1:moss_shelf,2:slant" \
	+ "/0:before_gap,1:slant,2:stone_door" \
	+ "/0:lower_run,1:stone_door,2:second_gap" \
	+ "/0:trap,1:second_gap,2:stone_door" \
	+ "/0:before_gap,1:stone_door,2:slant" \
	+ "/0:lower_run,1:slant,2:stone_door" \
	+ "/0:lower_run,1:moss_shelf,2:slant" \
	+ "/0:trap,1:venom,2:slant" \
	+ "/0:narrow_gap,1:slant,2:open_sky" \
	+ "/0:narrow_gap,1:stone_door,2:sun_step" \
	+ "/0:trap,1:second_gap,2:open_sky" \
	+ "/0:narrow_gap,1:rock_cleft,2:open_sky" \
	+ "/0:open_sky,2:slant" \
	+ "/0:slant,2:open_sky" \
	+ "/0:moss_shelf,2:slant" \
	+ "/0:slant,2:stone_door" \
	+ "/0:stone_door,2:rock_cleft" \
	+ "/0:second_gap" \
	+ "/0:rock_cleft"

var _run: SecondRun


func _initialize() -> void:
	_args.merge({"steps": SOLUTION, "gifts": "0,0,0", "level": "second_run", "kin": "", "onward": ""}, true)
	_read_args()
	if _args.steps == "others":
		_args.steps = OTHERS
	Progress.file = "user://tien-do-thu.cfg"
	Lens.pace.filming = true
	SaveGame.file = "user://luu-thu.json"
	SecondRun.level = _args.level
	SecondRun.kin = _args.kin
	_run = (load("res://second_run.tscn") as PackedScene).instantiate()
	_run.follow_mouse = false
	_run.scripted = true
	_stage = _run.stage
	root.add_child(_run)
	current_scene = _run
	_play()


func _play() -> void:
	await create_timer(float(_args.title)).timeout
	if _args.level != SecondRun.HOME:
		if _args.steps == SOLUTION:
			_args.steps = "/".join(Array(Puzzles.ANSWERS[_args.level][_args.kin].split(",")).map(func(area: String) -> String: return "0:" + area))
		await _play_steps()
		return
	var keys: Array = DataFiles.read("attributes").order
	for i in keys.size():
		for one in int((_args.gifts as String).get_slice(",", i)):
			_run.points.change(keys[i], 1)
	await create_timer(float(_args.title)).timeout
	_run.points._go.pressed.emit()
	var how := (_args.steps as String).split(":")
	if how[0] == "random":
		await _play_blindly(how)
		return
	await _play_steps()


func _play_steps() -> void:
	for season: String in (_args.steps as String).split("/", false):
		await _run.ready_for_input
		compare(_stage, _run.state)
		for order in season.split(",", false):
			var index := int(order.get_slice(":", 0))
			var area := order.get_slice(":", 1)
			await create_timer(float(_args.think) * 0.4).timeout
			if _args.touch != "":
				await _order_by_touch(index, area)
				continue
			if _run.lead != index:
				_run.pick(index)
			_run.point_at(area)
			await create_timer(float(_args.think)).timeout
			_run.press(area)
			_same("nhóm %d không nhận lệnh %s" % [index + 1, area], int(_run.orders.get(index, "") == area), 1)
		await create_timer(float(_args.think)).timeout
		print("%6.1f giây  mùa %d  %s" % [_time, _run.state.season + 1, season])
		if _args.touch != "":
			await _touch(_run._panel._next.get_global_rect().get_center())
		else:
			_run.end_season()
	await create_timer(9.0).timeout
	print("nuôi đàn: cả đàn về tổ, còn %d con" % _run.state.total() if _run.state.reached_nest else "nuôi đàn: chưa về tổ")
	if _args.onward != "":
		await create_timer(5.0).timeout
		await _go_to_battle()
	if _args.out == "":
		quit()


func _go_to_battle() -> void:
	var groups := _run.state.groups
	_run._hud.chosen.emit("swallower")
	await create_timer(3.0).timeout
	var battle := current_scene as BattleScreen
	_same("bấm ra trận mà không sang màn trận", int(battle != null), 1)
	for place in battle.crew.size():
		var one := battle.crew[place]
		var group := groups[one.group]
		_same("nhóm %d sai số con" % (one.group + 1), battle.arena.rows[place].cells.size(), mini(group.size, 5))
		_same("nhóm %d sai tên %s" % [one.group + 1, one.name], int(one.name == group.leader or group.leader == ""), 1)
		_same("nhóm %d sai phái" % (one.group + 1), int(one.kin == group.kin), 1)
	print("ra trận: ", battle.crew)


func _order_by_touch(index: int, area: String) -> void:
	if _run.lead != index:
		await _touch(_run._panel._rows[index].get_global_rect().get_center())
		_same("chạm vào dòng nhóm %d mà không chọn" % (index + 1), _run.lead, index)
	# Đợi máy quay dừng hẳn, ngón tay thật cũng phải thấy ô rồi mới chạm
	await create_timer(1.8).timeout
	if Turn.SKILLS.has(area):
		await _touch(_run._panel.skill.get_global_rect().get_center())
		return
	var at := _run.turn.board.position(area) if area != _run.state.groups[index].at else _stage.cells.center
	# Màn hình không tự chạy theo nhóm nữa, nên ô nằm ngoài khung hay dưới bảng thì phải tự lia tới, như người thật
	_stage.go_to(at)
	await create_timer(0.9).timeout
	await _touch(_stage.get_canvas_transform() * at)
	_same("chạm lần đầu mà đã đặt lệnh", int(_run.orders.has(index)), 0)
	await _touch(_stage.get_canvas_transform() * at)
	_same("chạm lại mà chưa đặt lệnh %s" % area, int(_run.orders.get(index, "") == area), 1)


func _touch(at: Vector2) -> void:
	for down: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = root.get_final_transform() * at
		touch.pressed = down
		Input.parse_input_event(touch)
	await process_frame
	await process_frame


func _play_blindly(how: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(how[2])
	var recalled := 0
	var played := 0
	while played < int(how[1]):
		if not _run.stage.over and _run.busy:
			await _run.ready_for_input
		if _run.state.lost and _run.state.recall == 0:
			break
		if _run.state.lost or (rng.randf() < 0.1 and _run.state.recall > 0 and not _run._past.is_empty()):
			_run._recall()
			recalled += 1
			await create_timer(1.2).timeout
		compare(_stage, _run.state)
		for i in 5:
			_run.pick(rng.randi() % 3)
			var choices: Array = _run.turn.reach(_run.state, _run.lead)
			if _run._skill() != "":
				choices.append(_run._skill())
			choices.append(_run.state.groups[_run.lead].at)
			var area: String = choices[rng.randi() % choices.size()]
			_run.point_at(area)
			await create_timer(0.05).timeout
			_run.press(area)
			_same("bộ lệnh đặt được mà không đi được", int(_run._in_the_way(_run.orders) < 0 and _run.turn.clash(_run.state, _run.orders) != ""), 0)
		# Nhóm đứng chắn đường thì cho ở lại, nhóm kia tự mất lệnh
		while _run._in_the_way(_run.orders) >= 0:
			_run.pick(_run._in_the_way(_run.orders))
			_run.press(_run.state.groups[_run.lead].at)
		_run.end_season()
		played += 1
		if rng.randf() < 0.3:
			_run.press("")
		while _run.busy and not _run.stage.over:
			await process_frame
		if _run.state.reached_nest:
			break
	await create_timer(8.0).timeout
	print("nuôi đàn, bấm bừa seed %s: %d mùa, còn %d con, lùi lại %d lần, %s" % [how[2], played, _run.state.total(), recalled,
		"về tổ" if _run.state.reached_nest else ("mất cả đàn" if _run.state.lost else "chưa về")])
	quit()
