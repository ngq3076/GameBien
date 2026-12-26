class_name TripScreen
extends Node2D
## Màn nuôi đàn: bảng Đội đánh Kẻ Nuốt, màn Mang theo gì, và ba chuyến nuôi, trên cùng một vùng biển. Thế cờ cũng chơi ở đây.
##
## File này không quyết định luật. Luật ở game/systems, cách diễn ở stage.gd, từng màn ở docs/features/nuoi-dan/man-hinh.md.

signal ready_for_input
signal read_on

const FAST := 2.6
## Lùi lại mấy lần trong một thế cờ thì mới gợi ý.
const HINT_AFTER := 3
## Mở thẳng màn này để thử thì coi như chặng một về được chừng này con.
const LEAST := 4
## Lúc bảng đội mở thì biển phía sau tối đi chừng này.
const BEHIND := 0.42

## Rỗng là hành trình ba chuyến. Thế cờ thì là "puzzle_1", "puzzle_2", "puzzle_3", chơi bằng phái kin.
static var level: String = ""
static var kin: String = ""
## Máy tự chơi: chuột không có tiếng nói, câu phải bấm mới qua thì tự qua.
static var scripted: bool = false

var trips := Trips.new()
var roster: Roster
## Chuyến này nuôi thân nào, rỗng là thế cờ.
var body: String = ""
var turn: Turn
var state: RunState
var stage := Stage.new()
var helm := Helm.new()
var guide := TripGuide.new()
var tip := Tip.new()
var board: RosterScreen
var points: PointsScreen
var fork: ForkCards
var card: CheerCard
var naming: NameCard
var tour: MapTour
var follow_mouse: bool = not scripted
## Hết bận thì thôi tua nhanh, dù bận vì chuyện gì.
var busy: bool = true:
	set(value):
		busy = value
		if not value:
			Engine.time_scale = 1.0

var _hud := Hud.new()
var _panel := TripPanel.new()
## Bảng hai vùng sống của từng thân, chỉ hiện lúc xem toàn cảnh.
var _legend: PanelContainer
var _menu := PauseMenu.new()
var _past: Array[RunState] = []
## Bản đang hiện ở góc trái, đổi dần theo cảnh diễn chứ không báo trước.
var _shown: RunState
var _hover: String = ""
var _touched: String = ""
var _by_touch: bool = false
var _reading: bool = false
var _was_wide: bool = false
var _bitten: bool = false
var _undone: int = 0


func _ready() -> void:
	_hud.chosen.connect(_on_chosen)
	_menu.changed.connect(_apply_choices)
	_menu.replay.connect(_on_chosen.bind("anew"))
	_menu.left.connect(_on_chosen.bind("first"))
	_menu.gave_up.connect(_give_up)
	helm.clicked.connect(_on_clicked)
	stage.told.connect(_on_told)
	stage.cheer = _cheer
	var saved := SaveGame.take()
	if level != "":
		turn = Turn.new("zone_1", level)
		state = turn.start({"kin": kin, "recall": 99, "leader": Forms.raised().get(kin, "")})
		_build()
		_start_puzzle()
		return
	if saved.has("roster"):
		roster = Roster.unpack(saved.roster)
	elif Journey.roster != null:
		roster = Journey.roster
	else:
		roster = trips.begin(LEAST, randi())
	Journey.roster = roster
	var resumed: bool = saved.get("stage", "") == SaveGame.TRIP
	body = saved.body if resumed else trips.next(roster)
	# Đủ cả ba rồi thì biển phía sau bảng là của chuyến cuối
	turn = trips.turn_for(body if body != "" else Trips.ORDER[-1])
	turn.kins.only = roster.want
	_menu.can_quit_trip = roster.want != ""
	state = trips.set_out(roster, turn.board.data.body, turn)
	if resumed:
		state = SaveGame.unpack(saved.state, turn.board)
		_past.assign(saved.past.map(func(one: Dictionary) -> RunState: return SaveGame.unpack(one, turn.board)))
	_build()
	if resumed:
		_set_off()
		return
	if not roster.shown_map and trips.next(roster) != "":
		await _teach_map()
	_open_board(saved.get("moved", ""))
	if saved.get("open", "") == "points" and not roster.packed:
		_open_points()


func _build() -> void:
	var lens := Lens.new()
	stage.grade = lens.grade
	lens.hold(stage)
	lens.write(stage.preview.captions)
	add_child(lens)
	add_child(_hud)
	stage.eaten = 2
	stage.setup(turn, state, _hud)
	stage.resync(state)
	_hud.make_room_left(70.0)
	add_child(helm)
	helm.setup(stage)
	var small := MiniMap.new()
	small.setup(stage)
	_hud.add_child(small)
	_panel.setup(0 if turn.board.is_puzzle() else 4)
	_hud.crowded.assign([_panel.list, _panel.side, small])
	add_child(_panel)
	if turn.board.is_trip():
		_legend = MapTour.legend(turn.board, read_map)
		_panel.add_child(_legend)
		_hud.crowded.append(_legend)
	add_child(_menu)
	_panel.recalled.connect(_recall)
	_panel.looked_wide.connect(stage.toggle_wide)
	_panel.asked.connect(ask_tip)
	_panel.skilled.connect(press_skill)
	_panel.peeked.connect(_peek)
	_panel.switched.connect(open_fork)
	stage.warm_up()
	stage.sound.wake()
	stage.sound.layer("deep", 0.55)
	stage.show_home()


func _start_puzzle() -> void:
	stage.sound.play("page")
	create_tween().tween_property(stage, "dark", 0.0, 1.6).set_trans(Tween.TRANS_SINE).set_delay(0.4)
	await _wait(1.6)
	_set_goal()
	if stage.guided:
		await _read(Words.by_hand("puzzle", level, _by_touch))
	_panel.visible = true
	_settle()


## Câu phải bấm mới qua. Lúc đó đàn và máy đều im.
func _read(line: String) -> void:
	_hud.tell(line, Words.by_hand("guide", "next", _by_touch))
	_hud.voices.hushed = true
	_reading = true
	if scripted:
		get_tree().create_timer(1.5, false).timeout.connect(func() -> void: read_on.emit(), CONNECT_ONE_SHOT)
	await read_on
	_reading = false
	_hud.voices.hushed = false
	stage.sound.play("page", 0.6)
	_hud.tell("", "")


# --- Đọc bản đồ -------------------------------------------------------------------

## Một lần cho mỗi ván, ngay sau cảnh Kẻ Nuốt chắn cửa. Đọc xong hay bỏ qua đều tính là đã dạy.
func _teach_map() -> void:
	create_tween().tween_property(stage, "dark", 0.0, 1.0).set_trans(Tween.TRANS_SINE)
	await _spread_map()
	roster.shown_map = true
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})


## Nút trong bảng Điều kiện tiến hóa.
func read_map() -> void:
	if busy or _reading or _asking() or stage.over:
		return
	_look_away()
	await _spread_map()
	_refresh()


func _spread_map() -> void:
	var panel_was := _panel.visible
	_panel.visible = false
	_hud.visible = false
	_hud.voices.hushed = true
	stage.sound.play("page")
	var before := stage.spread_map()
	tour = MapTour.new()
	tour.setup(stage)
	add_child(tour)
	await tour.closed
	tour.queue_free()
	tour = null
	stage.put_back(before)
	_hud.voices.hushed = false
	_hud.visible = true
	_panel.visible = panel_was


# --- Bảng đội và Mang theo gì ----------------------------------------------------

func _open_board(moved: String = "") -> void:
	_hud.voices.hushed = true
	stage.sound.play("page")
	create_tween().tween_property(stage, "dark", BEHIND, 1.2).set_trans(Tween.TRANS_SINE)
	board = RosterScreen.new()
	board.setup(trips, roster, moved)
	board.chosen.connect(_on_board)
	add_child(board)


func _on_board(key: String) -> void:
	match key:
		"pack":
			_open_points()
		"go":
			_set_off()
		"fight":
			_leave_for("")
		"stay":
			_give_up()
		_ when key.begins_with(RosterScreen.RAISE):
			_raise(key.trim_prefix(RosterScreen.RAISE))
		_:
			_leave_for(key)


## Đi nuôi thêm một dạng. Biển phía sau bảng là của chuyến khác nên dựng lại màn, bảng hiện lại với chuyến đó.
func _raise(kin_: String) -> void:
	if not trips.seek(roster, kin_):
		return
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	Passage.again(get_tree())


## Thôi không nuôi thêm nữa, ở bảng đội hay giữa chuyến. Nhóm cũ về lại chỗ của nó.
func _give_up() -> void:
	trips.give_up(roster)
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	Passage.again(get_tree())


## Tập lại đòn của thân nào, rỗng là ra trận thật.
func _leave_for(lesson: String) -> void:
	Journey.lesson = lesson
	BattleScreen.drill = false
	Passage.go(get_tree(), "res://battle.tscn")


func _open_points() -> void:
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack(), "open": "points"})
	_close_board()
	points = PointsScreen.new()
	points.setup(trips, roster)
	points.done.connect(_on_packed)
	add_child(points)


func _on_packed(gifts: Dictionary) -> void:
	points.queue_free()
	points = null
	trips.pack_bags(roster, gifts)
	state = trips.set_out(roster, body, turn)
	stage.resync(state)
	_set_off()


func _close_board() -> void:
	if board != null:
		board.queue_free()
		board = null


## Rời tổ: bảng cất đi, biển sáng lên ngay sau nó.
func _set_off() -> void:
	_close_board()
	_hud.voices.hushed = false
	stage.sound.play("page")
	create_tween().tween_property(stage, "dark", 0.0, 1.2).set_trans(Tween.TRANS_SINE)
	await _wait(0.9)
	_panel.visible = true
	_settle()


# --- Một mùa -----------------------------------------------------------------------

## Bấm vào một ô kề bên là bơi tới đó luôn, và qua một mùa. Bấm lúc đang diễn thì diễn nhanh lên.
func press(area: String) -> void:
	if stage.over or _asking() or _reading:
		return
	if busy:
		Engine.time_scale = FAST
		return
	if not _in_reach(area):
		return
	var why := turn.refusal(state, area)
	if why != "":
		stage.sound.play("refuse")
		_hud.say(Words.of("voice", "refused"), 1.0)
		_hud.hint(Words.of("hint", why))
		return
	_live(area)


func _live(area: String) -> void:
	busy = true
	_past.append(state.copy())
	_shown = state.copy()
	_look_away()
	if not Turn.SKILLS.has(area):
		stage.preview.tap(turn.board.position(area) if area != state.group_at else stage.cells.center)
	stage.open_season()
	_hud.tell("", "")
	_panel.busy(true)
	stage.cells.answer()
	tip.played(area)
	var report := turn.play(state, area)
	_bitten = report.any(func(one: Dictionary) -> bool: return one.type == "attack" and not one.blocked)
	guide.note(turn, state, report)
	await stage.perform(report)
	Engine.time_scale = 1.0
	if state.reached_nest:
		_finish()
	elif state.lost:
		_lose()
	else:
		_settle()


## Vừa diễn xong chuyện nào thì góc trái đổi theo chuyện đó.
func _on_told(one: Dictionary) -> void:
	if _shown == null:
		return
	TripPanel.follow(_shown, one, state)
	_panel.fill(turn, _shown, tip)


## Tới lượt người chơi.
func _settle() -> void:
	_shown = state.copy()
	stage.over = false
	_set_goal()
	_panel.show_state(turn, state, tip, not _past.is_empty(), stage.wide())
	_save()
	if turn.board.is_trip() and trips.asks_name(roster, body, state):
		await _christen()
	if _must_choose():
		await _ask_aim()
	_panel.busy(false)
	stage.rest([] as Array[String])
	busy = false
	tip.prepare(turn, state)
	_refresh()
	ready_for_input.emit()


## Chỉ giữ đủ số mùa còn lùi lại được, nên file lưu luôn nhỏ.
func _save() -> void:
	if turn.board.is_puzzle():
		return
	SaveGame.write({"stage": SaveGame.TRIP, "roster": roster.pack(), "body": body, "state": SaveGame.pack(state),
		"past": _past.slice(maxi(0, _past.size() - state.recall)).map(SaveGame.pack)})


func _in_reach(area: String) -> bool:
	return area != "" and (area == state.group_at or Turn.SKILLS.has(area) or area in turn.reach(state, 0))


## Chiêu tại chỗ của nhóm, rỗng là không có.
func skill() -> String:
	return Turn.skill_of(state.groups[0].kin)


## Mũi Lao không có chiêu tại chỗ, nên nút của nó chỉ nói phải bấm vào đâu.
func press_skill() -> void:
	if busy or _asking():
		return
	if skill() != "":
		press(skill())
		return
	stage.sound.play("hover")
	_hud.hint(Words.by_hand("hint", "dash", _by_touch))


## Chạm lần đầu vào nút chiêu: đọc tờ mô tả và thấy luôn mùa đó sẽ ra sao.
func _peek() -> void:
	_by_touch = true
	_touched = ""
	follow_mouse = false
	if not busy and not _asking():
		point_at(skill())


func _recall() -> void:
	if state.recall <= 0 or _past.is_empty() or _asking() or (busy and not state.lost):
		return
	var left := state.recall - 1
	_undone += 1
	state = _past.pop_back()
	state.recall = left
	if turn.board.is_trip():
		trips.recognise(roster, body, state)
	_go_back()


## Đi lại chuyến này từ lúc rời tổ, với đúng những gì mang theo lúc đó.
func _set_out_again() -> void:
	_past.clear()
	state = trips.set_out(roster, body, turn)
	_go_back()


func _go_back() -> void:
	tip.forget()
	guide.forget()
	stage.sound.play("reborn")
	stage.dark = 0.9
	stage.resync(state)
	_hud.clear_title()
	_panel.visible = true
	create_tween().tween_property(stage, "dark", 0.0, 1.0)
	# Số lần lùi có hạn, nên bấm đúp chỉ được tính là một
	busy = true
	await _wait(0.4)
	_settle()


# --- Thẻ ---------------------------------------------------------------------------

## Đang có thẻ hay bảng chờ trả lời thì biển không nhận lệnh.
func _asking() -> bool:
	return tour != null or board != null or points != null or fork != null or card != null or naming != null


func _show_card(one: CheerCard) -> String:
	card = one
	Engine.time_scale = 1.0
	_hud.voices.hushed = true
	if scripted and one.stay == 0.0:
		one.stay = 6.0
	add_child(one)
	stage.sound.play("nest", 0.7)
	var key: String = await one.closed
	one.queue_free()
	card = null
	_hud.voices.hushed = false
	return key


## Vừa mọc thân thì đặt tên, vừa lên phái thì xem chiêu mới. Dáng cũ hóa dáng mới ngay trên thẻ, rồi biển mới diễn tiếp.
func _cheer(one: Dictionary) -> void:
	if one.type == "body":
		if trips.asks_name(roster, body, state):
			await _christen()
		return
	var words := {"name": one.name if one.name != "" else Words.of("cheer", "somebody"), "kin": turn.kins.rules[one.kin].name}
	var picture := Portrait.of_flock(Vector2(280.0, 116.0), Trips.number(body), body, "", 1, 0.70)
	var shown := CheerCard.new()
	shown.setup(picture, Words.of("cheer", "kin").format(words), "", {"ok": Words.of("skill_card", "ok")},
		Words.of("skill_card", "rest_line"), _new_skill(one.kin))
	_put_on(shown, picture, one.kin)
	await _show_card(shown)


## Trên thẻ, con vật đổi sang dáng mới sau một nhịp để người chơi kịp thấy dáng cũ.
func _put_on(shown: Node, picture: Portrait, grown: String) -> void:
	var tween := shown.create_tween()
	tween.tween_interval(0.7)
	tween.tween_callback(func() -> void:
		picture.flock.wear(body, grown)
		picture.flock.answer()
		stage.sound.play("split", 0.8))


func _new_skill(of: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.add_child(Buttons.words(Words.of("skill_card", "new").format({"skill": Words.of("skill", of)}), 21, Water.PALE, true))
	var sheet := SkillCard.new()
	sheet.setup(of, 520.0, 142.0)
	box.add_child(sheet)
	return box


func _christen() -> void:
	var group := state.groups[0]
	var picture := Portrait.of_flock(NameCard.PICTURE, Trips.number(body), "", "", 1, 1.15)
	var others := trips.taken(roster, body)
	naming = NameCard.new()
	naming.setup(picture, Words.of("naming", "title").format({"name": group.leader, "body": turn.kins.rules.bodies[body].name}),
		turn.leaders.ideas(state.named + others, state.name_seed), others)
	naming.stay = 6.0 if scripted else 0.0
	_put_on(naming, picture, "")
	Engine.time_scale = 1.0
	_hud.voices.hushed = true
	add_child(naming)
	stage.sound.play("nest", 0.7)
	var picked: String = await naming.named
	naming.queue_free()
	naming = null
	_hud.voices.hushed = false
	trips.christen(roster, body, state, picked)
	stage.flocks[0].title = picked
	stage.flocks[0].answer()
	_shown.groups[0].leader = picked
	_panel.fill(turn, _shown, tip)
	_hud.say(Words.of("voice", "named") % picked, 2.0)
	# Mùa này đã tính xong rồi, nên ghi luôn để tắt ngay lúc này cũng không bị hỏi lại
	if not state.lost and not state.reached_nest:
		_save()


func _must_choose() -> bool:
	var group := state.groups[0]
	return turn.board.is_trip() and group.body != "" and group.aim == "" and group.kin == ""


func _ask_aim() -> void:
	_hud.voices.hushed = true
	fork = ForkCards.new()
	fork.setup(turn.kins, state.groups[0], _blow(body))
	stage.sound.play("page")
	add_child(fork)
	var picked: String = await fork.picked
	fork.queue_free()
	fork = null
	_hud.voices.hushed = false
	turn.kins.choose(state.groups[0], picked)
	stage.sound.music.call_kin(picked)
	_shown = state.copy()
	_panel.show_state(turn, state, tip, not _past.is_empty(), stage.wide())
	_save()


## Nút "đổi ngả" ở góc trái.
func open_fork() -> void:
	if busy or _asking():
		return
	_look_away()
	_hud.tell("", "")
	await _ask_aim()
	tip.prepare(turn, state)
	_refresh()


## Tên đòn mà thân này đỡ được, viết giữa câu.
static func _blow(of: String) -> String:
	return Words.of("blow", Trips.blow(of))


# --- Xong hoặc thua ------------------------------------------------------------------

func _set_goal() -> void:
	if turn.board.is_puzzle():
		_hud.objective = Words.of("goal", "puzzle") % [int(turn.board.data.need), int(turn.board.data.limit) - state.season]
		return
	var again: bool = roster.slots[body].kin != ""
	_hud.objective = Words.of("trip", "goal_again" if again else "goal").format({"n": Trips.number(body), "need": Trips.need(body),
		"body": turn.kins.rules.bodies[body].name, "blow": _blow(body)})


func _put_away() -> void:
	stage.over = true
	_panel.visible = false
	_hud.objective = ""
	_hud.tell("", "")


func _finish() -> void:
	_put_away()
	await stage.homecoming()
	if turn.board.is_puzzle():
		_solved()
		return
	var again: bool = roster.slots[body].kin != ""
	Progress.meet([state.groups[0].kin])
	Progress.remember(state.fallen)
	trips.bring_home(roster, body, state)
	var fresh := not body in roster.learnt
	# Tắt ngay ở thẻ này thì mở lại là vào buổi tập
	SaveGame.write({"stage": SaveGame.LESSON if fresh else SaveGame.HOME, "roster": roster.pack(), "body": body})
	var group := state.groups[0]
	var words := {"body": turn.kins.rules.bodies[body].name, "n": state.total(), "blow": _blow(body)}
	var home := "home_again" if again else "home"
	var shown := CheerCard.new()
	shown.setup(Portrait.of_flock(Vector2(520.0, 170.0), Trips.number(body), body, group.kin, mini(state.total(), 5), 0.95),
		Words.of("cheer", home).format(words), Words.of("cheer", home + "_line").format(words),
		{"try": Words.of("cheer", "try"), "later": Words.of("cheer", "later")} if fresh else {"later": Words.of("cheer", "board")})
	if await _show_card(shown) == "try":
		_leave_for(body)
		return
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	Passage.again(get_tree())


func _solved() -> void:
	Progress.solve("%s:%s" % [level, kin])
	var choices := {"list": Words.of("puzzle", "list")}
	var other := Forms.untried(level, kin)
	if other != "":
		choices = {"other": Words.of("puzzle", "other") % turn.kins.rules[other].name, "list": Words.of("puzzle", "list")}
	create_tween().tween_property(stage, "dark", 0.80, 1.4)
	_hud.title([Words.of("puzzle", "won"), Words.of("puzzle", "won_line") % [turn.kins.rules[kin].name, state.season, state.total()]] as Array[String], choices)


func _lose() -> void:
	_put_away()
	create_tween().tween_property(stage, "dark", 0.80, 1.4)
	if turn.board.is_puzzle():
		var late: bool = state.season >= int(turn.board.data.limit) and not _bitten
		_hud.title([Words.of("puzzle", "lost"), Words.of("puzzle", "late" if late else "bitten")] as Array[String],
			{"recall": Words.of("puzzle", "back"), "again": Words.of("puzzle", "again"), "list": Words.of("puzzle", "list")})
		return
	Progress.remember(state.fallen)
	if state.recall > 0:
		_hud.title([Words.of("trip", "lost"), Words.of("trip", "lost_line")] as Array[String],
			{"recall": Words.of("trip", "lost_back").format({"n": state.recall}), "again": Words.of("trip", "lost_again")})
		return
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	_hud.title([Words.of("trip", "lost"), Words.of("trip", "lost_only")] as Array[String], {"again": Words.of("trip", "lost_again")})


func _on_chosen(key: String) -> void:
	match key:
		"recall":
			_recall()
		"again":
			if turn.board.is_puzzle():
				Passage.again(get_tree())
			else:
				_set_out_again()
		"list":
			Passage.go(get_tree(), "res://puzzles.tscn")
		"other":
			kin = Forms.untried(level, kin)
			Passage.again(get_tree())
		"anew":
			if turn.board.is_puzzle():
				Passage.again(get_tree())
			else:
				Journey.anew = true
				Passage.go(get_tree(), "res://main.tscn")
		"first":
			Passage.go(get_tree(), "res://main.tscn")


func _apply_choices() -> void:
	stage.sound.set_levels(_menu.music, _menu.sound)
	stage.motion = _menu.motion
	helm.push_edges = _menu.edges
	stage.preview.big_text = _menu.big_text
	_hud.big_text = _menu.big_text
	if stage.guided != _menu.guide:
		stage.guided = _menu.guide
		if _reading:
			read_on.emit()
		elif not busy:
			_refresh()


# --- Xem trước và lời dẫn -------------------------------------------------------------

## Rê chuột vào một ô hay nút chiêu: thấy mùa đó sẽ ra sao.
func point_at(area: String) -> void:
	if area == _hover:
		return
	_hover = area
	stage.hover = area if not Turn.SKILLS.has(area) else ""
	if area != "":
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		stage.sound.play("hover", 0.5)
	else:
		_look_away()
	_refresh()


func _look_away() -> void:
	_hover = ""
	stage.hover = ""
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func ask_tip() -> void:
	if busy or _reading or _asking() or stage.over:
		return
	tip.ask(turn, state)
	_refresh()


func _refresh() -> void:
	if busy or _asking() or stage.over:
		return
	var why := turn.refusal(state, _hover) if _hover != "" else ""
	var seen := turn.forecast(state, _hover) if _hover != "" and why == "" else {}
	var via := turn.dash_via(state, 0, _hover) if _hover != "" and not Turn.SKILLS.has(_hover) else ""
	stage.preview.show_forecast(stage.hover, seen, why, via)
	_hud.hint(Words.of("hint", why) if why != "" and why != "far" else "")
	var bitten := {}
	for one: Dictionary in seen.get("report", []):
		if one.type == "attack" and not one.blocked:
			bitten[one.group] = one.leader
	_panel.by_touch = _by_touch
	_panel.show_state(turn, state, tip, not _past.is_empty(), stage.wide())
	_panel.thinking(tip.thinking())
	var now := _advice(bitten)
	_panel.lit = now.get("skill", false)
	stage.point_at = now.get("at", "")
	stage.show_at = stage.point_at if stage.point_at != "" else state.group_at
	if now.is_empty():
		_hud.tell("", "")
	elif why == "":
		_hud.tell(now.line, now.task)


## Đang hỏi Gợi ý thì nói định làm gì rồi bước này. Sắp bị cắn thì báo nguy trước đã.
func _advice(bitten: Dictionary) -> Dictionary:
	guide.by_touch = _by_touch
	if tip.wanted and bitten.is_empty() and not tip.thinking():
		if tip.hopeless():
			var can_undo := state.recall > 0 and not _past.is_empty()
			return {"line": Words.of("tip", "none"), "task": Words.of("tip", "none_back" if can_undo else "none_do"), "at": "", "skill": false}
		var here := Turn.SKILLS.has(tip.best())
		return {"line": tip.plan(), "task": tip.step(), "at": "" if here else tip.best(), "skill": here}
	if not stage.guided:
		return {}
	if turn.board.is_puzzle():
		return guide.advise_puzzle(turn, state, level, kin, bitten, _undone >= HINT_AFTER)
	return guide.advise(turn, state, tip, bitten)


func _process(_delta: float) -> void:
	if state == null or busy or stage.over or _asking():
		return
	# Người chơi đang đợi thì tính dốc sức, không thì tính nhẩm trong lúc họ còn nhìn
	if tip.think(10 if tip.wanted or tip.best() == "" else 3):
		_refresh()
	if _legend != null and _legend.visible != stage.wide():
		_legend.visible = stage.wide()
	if stage.wide() != _was_wide:
		_was_wide = stage.wide()
		_refresh()
	if helm.moving():
		# Bản đồ đang trôi dưới chuột thì chưa phải lúc xem trước ô nào
		point_at("")
	elif follow_mouse:
		# Chuột đang ở trên nút thì ô nằm dưới nút không tính
		var over := get_viewport().gui_get_hovered_control()
		if over is Button:
			point_at(skill() if over == _panel.skill and not _panel.skill.disabled else "")
		else:
			point_at(_area_under(stage.under(get_viewport().get_mouse_position())))


func _area_under(at: Vector2) -> String:
	var places: Array = [state.group_at] + turn.reach(state, 0)
	var best := ""
	var nearest := 34.0
	for id: String in places:
		var off := at.distance_to(turn.board.position(id)) - float(turn.board.areas[id].radius)
		if off < nearest:
			nearest = off
			best = id
	return best


# --- Tay người chơi ---------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and _touched == "":
		follow_mouse = not scripted
	elif event is InputEventKey and event.pressed and not event.echo:
		if _reading:
			read_on.emit()
		elif _asking():
			return
		elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			press(state.group_at)
		elif event.keycode == KEY_Q and state.groups[0].kin != "":
			press_skill()
		elif event.keycode == KEY_H:
			ask_tip()
		elif event.keycode == KEY_TAB:
			stage.toggle_wide()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F:
			stage.look_home()


func _on_clicked(at: Vector2, by_touch: bool) -> void:
	_by_touch = by_touch
	_panel.put_sheet_away()
	if _reading:
		read_on.emit()
	elif _asking():
		return
	elif _hud.beacon_under(at) != Vector2.INF:
		stage.go_to(_hud.beacon_under(at))
	else:
		_clicked(stage.under(at))


## Màn cảm ứng: chạm lần đầu là xem trước, chạm lại mới đi.
func _clicked(at: Vector2) -> void:
	var area := _area_under(at)
	if _by_touch and not busy and area != "" and area != _touched:
		_touched = area
		follow_mouse = false
		point_at(area)
		return
	_touched = ""
	press(area)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Tidy.sweep(self)
