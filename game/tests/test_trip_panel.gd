extends TestCase
## Bảng bốn việc ở góc trái: chạy theo từng chuyện đang diễn, và diễn xong thì phải khớp sổ.

const Sample := preload("res://tests/test_trip.gd")


func _same(turn: Turn, shown: RunState, state: RunState, when: String) -> void:
	var faces: Array = [shown, state].map(func(one: RunState) -> Array:
		return [one.groups[0].size, one.groups[0].food, one.groups[0].leader, one.armor, TripGuide.tasks(turn, one).map(func(task: Dictionary) -> Array: return [task.text, task.done, task.have])])
	equal(faces[0], faces[1], when)


## Đi năm đường mẫu: diễn hết các chuyện của một mùa thì bảng đang hiện đúng bằng sổ.
func test_the_panel_follows_the_five_roads() -> bool:
	for body: String in Sample.TRIPS:
		var turn := Sample.trip(body)
		for aim: String in Sample.TRIPS[body]:
			var state := Sample.laid(turn.start())
			var shown := state.copy()
			for step: String in Sample.ROADS[aim].split(","):
				for one in turn.play(state, step):
					TripPanel.follow(shown, one, state)
				_same(turn, shown, state, "%s, mùa %d, bảng" % [aim, state.season])
				turn.kins.choose(state.groups[0], aim)
				shown = state.copy()
	return true


## Đi bừa, có lúc bị cắn, mất đầu đàn, có con kế thừa, Giáp đỡ hộ: bảng vẫn khớp.
func test_the_panel_follows_blind_walks() -> bool:
	var rng := RandomNumberGenerator.new()
	for body: String in Sample.TRIPS:
		var turn := Sample.trip(body)
		for number in 8:
			rng.seed = number
			var state := turn.start({"armor": number % 3})
			while state.season < 40 and not state.reached_nest and not state.lost:
				var shown := state.copy()
				var ways: Array = turn.reach(state, 0) + [state.group_at]
				if Turn.skill_of(state.groups[0].kin) != "":
					ways.append(Turn.skill_of(state.groups[0].kin))
				for one in turn.play(state, ways[rng.randi() % ways.size()]):
					TripPanel.follow(shown, one, state)
				_same(turn, shown, state, "đi bừa chuyến %s số %d, mùa %d, bảng" % [body, number, state.season])
				if state.groups[0].body != "" and state.groups[0].aim == "":
					turn.kins.choose(state.groups[0], turn.kins.paths(state.groups[0])[number % turn.kins.paths(state.groups[0]).size()])
	return true


## Mở lại game đúng lúc đang chọn ngả thì bảng hiện trước khi tới lượt: nút nào hiện cũng phải có chữ rồi.
func test_no_button_is_blank_before_the_first_turn() -> bool:
	var turn := Sample.trip("crawler")
	var state := turn.start()
	var panel := TripPanel.new()
	panel.setup(4)
	panel.show_state(turn, state, Tip.new(), false, false)
	for button: Button in panel.side.get_children():
		ok(not button.visible or button.text != "", "nút thứ %d có chữ" % button.get_index())
	panel.free()
	return true


## Rê chuột vào nút chiêu là thấy tờ mô tả. Chạm tay thì lần đầu mở tờ, lần sau mới dùng, và dùng rồi thì tờ cất đi.
func test_the_skill_sheet_opens_before_the_skill() -> bool:
	var turn := Sample.trip("crawler")
	var state := turn.start({"body": "crawler", "kin": Kins.ROOT, "aim": Kins.ROOT, "leader": "Bống"})
	var panel := TripPanel.new()
	panel.setup(4)
	panel.show_state(turn, state, Tip.new(), false, false)
	ok(Words.of("skill_card", Kins.ROOT + "_short") in panel.skill.text, "nút chiêu phải nói luôn chiêu làm gì: '%s'" % panel.skill.text)
	var heard: Array[String] = []
	panel.skilled.connect(func() -> void: heard.append("dùng"))
	panel.peeked.connect(func() -> void: heard.append("xem"))
	panel.skill.mouse_entered.emit()
	ok(panel.sheet != null, "rê vào mà không có tờ mô tả")
	panel.skill.mouse_exited.emit()
	ok(panel.sheet == null, "rê ra mà tờ mô tả còn nằm đó")
	_tap(panel, false)
	equal(heard, ["dùng"], "bấm chuột một lần")
	panel.busy(true)
	panel.busy(false)
	heard.clear()
	_tap(panel, true)
	panel.skill.mouse_exited.emit()
	equal(heard, ["xem"], "chạm lần đầu")
	ok(panel.sheet != null, "nhấc tay lên thì tờ mô tả vẫn phải còn để đọc")
	_tap(panel, true)
	equal(heard, ["xem", "dùng"], "chạm lần hai")
	panel.busy(true)
	ok(panel.sheet == null, "đang diễn thì tờ mô tả phải cất đi")
	panel.free()
	return true


func _tap(panel: TripPanel, by_finger: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.device = InputEvent.DEVICE_ID_EMULATION if by_finger else 0
	panel.skill.mouse_entered.emit()
	panel.skill.gui_input.emit(event)
	panel.skill.pressed.emit()
