class_name FirstMinutes
extends Node2D
## Chặng một, năm phút đầu: nhận cú bấm, gọi luật chơi, rồi giao cho sân khấu diễn lại.
##
## File này không quyết định chuyện gì xảy ra trong một mùa. Muốn đổi luật thì sửa game/systems.
## Muốn đổi cách diễn thì sửa stage.gd.

signal ready_for_input
signal read_on

const IDLE_SECONDS := 8.0
const FAST := 2.6

var turn := Turn.new()
var state: RunState
var stage := Stage.new()
var helm := Helm.new()
var guide := Guide.new()
var tip := Tip.new()
var follow_mouse: bool = true
## Đang được máy điều khiển (quay phim, chạy thử) thì chuột thật không xen vào.
var scripted: bool = false

var _hud := Hud.new()
var _menu := PauseMenu.new()
var _waiting: bool = true
## Hết bận thì thôi tua nhanh, dù bận vì chuyện gì.
var _busy: bool = true:
	set(value):
		_busy = value
		if not value:
			Engine.time_scale = 1.0
var _hover: String = ""
var _touched: String = ""
var _idle: float = 0.0
## Đang hiện lời mở đầu, cú bấm kế tiếp chỉ để đọc tiếp.
var _reading: bool = false
var _by_touch: bool = false
var _ask := Buttons.make(Words.of("tip", "button"), Vector2(190.0, 48.0), 18)


func _ready() -> void:
	state = turn.start()
	var lens := Lens.new()
	stage.grade = lens.grade
	lens.hold(stage)
	lens.write(stage.preview.captions)
	add_child(lens)
	add_child(_hud)
	stage.setup(turn, state, _hud)
	stage.warm_up()
	add_child(helm)
	helm.setup(stage)
	helm.clicked.connect(_on_clicked)
	var small := MiniMap.new()
	small.setup(stage)
	_hud.add_child(small)
	_hud.crowded.assign([small, _ask])
	_hud.chosen.connect(func(key: String) -> void:
		if key == "onward":
			SaveGame.waiting = {}
			SecondRun.level = SecondRun.HOME
			Passage.go(get_tree(), "res://second_run.tscn")
		elif key == "start":
			begin()
		elif key == "resume":
			_carry_on()
		elif key == "book":
			_menu.open_book()
		elif key == "battle":
			Journey.stop()
			BattleScreen.drill = true
			Passage.go(get_tree(), "res://battle.tscn")
		elif key == "puzzles":
			Passage.go(get_tree(), "res://puzzles.tscn")
		else:
			_restart())
	_menu.changed.connect(_apply_choices)
	_menu.replay.connect(_restart)
	_menu.left.connect(_restart)
	add_child(_menu)
	_add_ask()
	var saved := SaveGame.read()
	var doors := {"start": Words.of("screen", "start")}
	if not saved.data.is_empty():
		doors = {"resume": _saved_at(saved.data), "start": Words.of("save", "over")}
	doors["battle"] = Words.of("battle", "door")
	if Progress.points() > 0:
		doors["puzzles"] = Words.of("puzzle", "title")
	doors["book"] = Words.of("how_to", "title")
	_hud.opening(Words.of("screen", "start_title"), _greeting(int(saved.how)), "%s   %s" % [Words.of("screen", "keys"), Words.of("screen", "version") % ProjectSettings.get_setting("application/config/version", "?")], doors)


## Nút Gợi ý ở góc dưới bên phải, có từ lúc đàn qua khỏi Khe Hẹp. Trước đó đã có mũi tên chỉ từng bước.
func _add_ask() -> void:
	_ask.focus_mode = Control.FOCUS_NONE
	_ask.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_hud.add_child(_ask)
	_ask.offset_left = -214.0
	_ask.offset_top = -74.0
	_ask.offset_right = -24.0
	_ask.offset_bottom = -26.0
	_ask.visible = false
	_ask.pressed.connect(ask_tip)


func ask_tip() -> void:
	if _busy or _reading or stage.over or not _ask.visible:
		return
	tip.ask(turn, state)
	_advise()


## Bấm vào nền hay phím cách ở màn đầu. Còn ván dở thì chơi tiếp, để lỡ tay không mất ván.
func _enter() -> void:
	if SaveGame.read().data.is_empty():
		begin()
	else:
		_carry_on()


## Bản lưu có chuyện gì thì nói ngay ở màn đầu, đừng để người chơi tự đoán.
func _greeting(how: int) -> String:
	var told := {SaveGame.OLDER_COPY: "older", SaveGame.OTHER_VERSION: "other", SaveGame.BROKEN: "broken"}
	return Words.of("save", told[how]) if told.has(how) else Words.of("screen", "about")


func _saved_at(data: Dictionary) -> String:
	if data.stage == SaveGame.BATTLE:
		return Words.of("save", "at_battle")
	if not data.has("state"):
		return Words.of("save", "at_points")
	# Chặng một đếm mùa đã xong, chặng nuôi đàn đếm mùa đang chơi, đúng như số hiện trong từng chặng
	return Words.of("save", "at_" + str(data.stage)) % (int(data.state.get("season", 0)) + int(data.stage == SaveGame.SECOND))


## Mở lại ván đang dở, ở đúng màn của nó.
func _carry_on() -> void:
	var data: Dictionary = SaveGame.read().data
	Journey.carry_on(int(data.get("played", -1)))
	if data.stage == SaveGame.FIRST:
		_resume(data)
		return
	SaveGame.waiting = data
	SecondRun.level = SecondRun.HOME
	Passage.go(get_tree(), "res://battle.tscn" if data.stage == SaveGame.BATTLE else "res://second_run.tscn")


func _resume(data: Dictionary) -> void:
	_waiting = false
	state = SaveGame.unpack(data.state, turn.board)
	guide.eaten = data.eaten
	guide.stalled = data.stalled
	guide.been.assign(data.been)
	stage.eaten = data.eaten
	stage.resync(state)
	_hud.season = state.season
	_hud.cells = state.group_size
	_hud.food = state.food
	_hud.shown = 1.0
	_hud.close_opening()
	stage.sound.wake()
	stage.sound.play("page")
	stage.sound.layer("deep", 0.55)
	await _wait(0.7)
	stage.open_eyes()
	await _wait(1.8)
	_settle()


func _save() -> void:
	SaveGame.write({"stage": SaveGame.FIRST, "state": SaveGame.pack(state), "eaten": guide.eaten, "stalled": guide.stalled, "been": guide.been})


func _restart() -> void:
	Passage.again(get_tree())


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
		elif not _busy:
			_advise()


func begin() -> void:
	if not _waiting:
		return
	_waiting = false
	Journey.start()
	_hud.close_opening()
	stage.sound.wake()
	stage.sound.play("page")
	stage.sound.layer("deep", 0.55)
	await _wait(0.7)
	stage.open_eyes()
	await _wait(1.8)
	_hud.say(Words.of("voice", "open"))
	await _wait(1.6)
	for card: String in ["intro_1", "intro_2", "intro_3"]:
		if stage.guided:
			await _read(card)
	stage.point_at = ""
	_set_goal()
	_settle()


## Một lời mở đầu, ở lại tới khi người chơi bấm. Máy tự chơi thì tự lật sau một lúc.
func _read(card: String) -> void:
	stage.point_at = "me" if card == "intro_1" else ""
	if card == "intro_3":
		_set_goal()
	stage.show_at = stage.point_at
	_hud.tell(Words.of("guide", card), Words.by_hand("guide", "next", _by_touch))
	_reading = true
	if scripted:
		get_tree().create_timer(2.6, false).timeout.connect(func() -> void: read_on.emit(), CONNECT_ONE_SHOT)
	await read_on
	_reading = false
	stage.sound.play("page", 0.6)
	_hud.tell("", "")


## Câu dẫn, việc cần làm và mũi tên cho lúc này. Tắt người dẫn đường thì không hiện gì.
func _advise() -> void:
	_ask.visible = guide.been.has("open_sky") and not stage.over
	_ask.text = Words.of("tip", "thinking" if tip.thinking() else "button")
	if tip.hopeless() or not tip.orders().is_empty():
		_show_tip()
		return
	var now := guide.advise(turn, state) if stage.guided else {}
	stage.point_at = now.get("at", "")
	stage.show_at = now.get("see", "")
	if now.is_empty():
		_hud.tell("", "")
	else:
		_hud.tell(Words.by_hand("guide", now.line, _by_touch), _task(now.task, now.at))


## Việc cần làm phải gọi đúng tên chỗ mũi tên đang chỉ. Không chỉ chỗ nào thì dùng câu có đuôi _free.
func _task(key: String, at: String) -> String:
	var text := Words.by_hand("task", key, _by_touch)
	if not "{place}" in text:
		return text
	if not turn.board.areas.has(at):
		return Words.by_hand("task", key + "_free", _by_touch)
	return text.replace("{place}", turn.board.areas[at].name)


func _show_tip() -> void:
	if tip.hopeless():
		_hud.tell(Words.of("tip", "none"), Words.of("tip", "none_do"))
		return
	var pick: String = tip.orders()[0]
	stage.point_at = pick
	stage.show_at = pick
	var place: String = turn.board.areas[pick].name
	_hud.tell(Words.of("tip", tip.reason(0)).replace("{place}", place),
		Words.by_hand("tip", "stay_do" if pick == state.group_at else "go_do", _by_touch).replace("{place}", place))


func _set_goal() -> void:
	var nest: String = turn.board.data.nest
	_hud.objective = Words.of("goal", "first") % [state.group_size, turn.board.distance(state.group_at, nest)]


## Bấm vào một ô. Đang diễn dở một mùa thì cú bấm chỉ làm nó nhanh lên.
func press(area: String) -> void:
	if stage.over:
		return
	if _busy:
		Engine.time_scale = FAST
		return
	if area == "":
		return
	var why := turn.refusal(state, area)
	if why != "":
		_refuse(area, why)
		return
	_busy = true
	_idle = 0.0
	_look_away()
	stage.open_season()
	stage.preview.tap(turn.board.position(area) if area != state.group_at else stage.cells.center)
	stage.cells.answer()
	_hud.tell("", "")
	_ask.visible = false
	tip.played({0: area})
	var report := turn.play(state, area)
	_hud.season = state.season
	guide.note(state, report)
	await stage.perform(report)
	stage.aim = Vector2.INF
	Engine.time_scale = 1.0
	_hud.cells = state.group_size
	_hud.food = state.food
	if state.reached_nest:
		Progress.earn(Reward.points(state.group_size))
		Journey.flock = state.group_size
		SaveGame.write({"stage": SaveGame.SECOND})
		stage.ending()
	else:
		_settle()


func _refuse(area: String, why: String) -> void:
	stage.sound.play("refuse")
	if why != "far":
		_hud.say(Words.of("voice", "refused"), 1.0)
		_hud.hint(Words.of("hint", why))
		stage.preview.show_forecast(area, {}, why)
		guide.stalled += 1


func _settle() -> void:
	var choices: Array[String] = []
	for id: String in turn.board.links(state.group_at):
		if turn.refusal(state, id) == "" and stage.eaten >= 2:
			choices.append(id)
	stage.rest(choices)
	_busy = false
	_set_goal()
	_advise()
	if state.season > 0:
		_save()
	ready_for_input.emit()


## Rê chuột vào một ô. Rỗng là không vào ô nào.
func point_at(area: String) -> void:
	if area == _hover:
		return
	if area == "":
		_look_away()
		stage.preview.show_forecast("", {}, "")
		_hud.hint("")
		return
	_hover = area
	stage.hover = area
	_idle = 0.0
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	stage.sound.play("hover", 0.5, 1.0 if area != state.group_at else 0.84)
	var why := turn.refusal(state, area)
	stage.preview.show_forecast(area, turn.forecast(state, area) if why == "" else {}, why)
	_hud.hint(Words.of("hint", why) if why in ["hunter", "locked", "few"] else "")


func _look_away() -> void:
	_hover = ""
	stage.hover = ""
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _process(delta: float) -> void:
	if tip.think() and not _busy:
		_advise()
	if _busy:
		return
	if helm.moving():
		point_at("")
	elif follow_mouse:
		point_at("" if get_viewport().gui_get_hovered_control() is Button else _area_under(stage.under(get_viewport().get_mouse_position())))
	_idle += delta
	if _idle > IDLE_SECONDS and _hover == "" and not stage.guided:
		_hud.hint(Words.of("hint", _next_hint()))


func _next_hint() -> String:
	if stage.eaten < 2:
		return "eat"
	if state.group_at == turn.board.data.start:
		return "move"
	if guide.been.has("open_sky") and guide.stalled >= 5:
		return "upstream"
	if guide.been.has("open_sky") and guide.stalled >= 2:
		return "lure"
	return "look"


func _area_under(at: Vector2) -> String:
	var best := ""
	var nearest := 34.0
	for id: String in [state.group_at] + turn.board.links(state.group_at):
		var off := at.distance_to(turn.board.position(id)) - float(turn.board.areas[id].radius)
		if off < nearest and (stage.eaten >= 2 or id == state.group_at):
			nearest = off
			best = id
	return best


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and _touched == "":
		follow_mouse = not scripted
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		ask_tip()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_F, KEY_TAB] and not _waiting:
		if event.keycode == KEY_F:
			stage.look_home()
		else:
			stage.toggle_wide()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if _waiting:
			_enter()
		elif _reading:
			read_on.emit()
		else:
			press(state.group_at)


func _on_clicked(at: Vector2, by_touch: bool) -> void:
	_by_touch = by_touch
	if _waiting:
		_enter()
	elif _reading:
		read_on.emit()
	elif _hud.beacon_under(at) != Vector2.INF:
		stage.go_to(_hud.beacon_under(at))
	else:
		_clicked(stage.under(at), by_touch)


## Màn cảm ứng không rê được: chạm lần đầu là xem trước, chạm lại mới đi.
func _clicked(at: Vector2, by_touch: bool) -> void:
	var area := _area_under(at)
	if by_touch and not _busy and area != "" and area != _touched:
		_touched = area
		follow_mouse = false
		point_at(area)
		return
	_touched = ""
	stage.aim = at
	press(area)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Tidy.sweep(self)
