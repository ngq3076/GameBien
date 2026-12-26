extends SceneTree
## Người mới: mở game lần đầu, đọc hết chữ vừa hiện rồi chỉ làm đúng điều màn hình đang mời. Đi từ màn đầu tới lúc hạ Kẻ Nuốt.
##
## godot --headless --path game --fixed-fps 24 --script res://tests/newcomer.gd -- sure=0.8 seed=1
##   sure    trong trận thật thì mấy phần mười số lần gọi đúng nhóm, còn lại là lúng túng không kịp bấm. Thua thì trận sau khá hơn
##   say=yes in từng bước kèm giây
## Lúc nào tới lượt mình mà màn hình không mời gì, hoặc mời hai thứ một lúc, thì đó là chỗ người chơi phải đoán. In ra "PHẢI ĐOÁN".

## Người Việt đọc thầm chừng bốn tiếng mỗi giây, tức mười bảy chữ cái.
const READING := 17.0
## Tới lượt mình mà quá chừng này giây không có lời mời nào thì tính là phải đoán.
const PATIENCE := 1.6
const TOO_LONG := 2400.0
## Phải đoán nhiều thế này thì khỏi chơi tiếp.
const ENOUGH := 8
## Không bấm được gì suốt chừng này giây là kẹt.
const STUCK := 40.0

var _args := {"sure": "0.8", "seed": "1", "say": ""}
var _watch := Watch.new()
var _dice := RandomNumberGenerator.new()
var _time: float = 0.0
var _idle: float = 0.0
var _seen: Dictionary[String, bool] = {}
var _letters: int = 0
var _presses: int = 0
var _pressed_at: float = 0.0
var _thought: int = 0
var _sure: float = 0.0
var _guessed: int = 0
var _faults: Dictionary[String, bool] = {}
## Mỗi chặng tốn bao nhiêu giây và bao nhiêu cú bấm.
var _parts: Dictionary[String, Vector2] = {}
var _part: String = ""
var _ended: bool = false


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	_dice.seed = int(_args.seed)
	_sure = float(_args.sure)
	Progress.file = "user://tien-do-moi.cfg"
	SaveGame.file = "user://luu-moi.json"
	PauseMenu.file_path = "user://lua-chon-moi.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Progress.file))
	SaveGame.clear()
	Lens.pace.filming = true
	_go()


func _go() -> void:
	await Hand.real_window(self)
	change_scene_to_file("res://main.tscn")
	await _wait(1.0)
	while not _ended and _time < TOO_LONG and _guessed < ENOUGH:
		await _wait(0.1)
		if current_scene != null:
			await _step(current_scene)
		if _time - _pressed_at > STUCK:
			_guess("kẹt, %d giây không có gì để bấm: %s" % [STUCK, _where()])
			break
	for part in _parts:
		print("%-22s %4d giây  %3d cú bấm" % [part, _parts[part].x, _parts[part].y])
	print("người mới: %s sau %.1f phút, %d cú bấm, đọc %d chữ cái, tự nghĩ %d lần, phải đoán %d lần, %d lỗi" % ["hạ được Kẻ Nuốt" if _ended else "KHÔNG tới đích", _time / 60.0, _presses, _letters, _thought, _guessed, _faults.size()])
	quit(0 if _ended and _guessed == 0 and _faults.is_empty() else 1)


func _wait(seconds: float) -> void:
	for i in maxi(1, roundi(seconds * 24.0)):
		await process_frame
		_time += 1.0 / 24.0
		if _part != "":
			_parts[_part] += Vector2(1.0 / 24.0, 0.0)
		for wrong in _watch.look(self, 1.0 / 24.0):
			if not _faults.has(wrong.left(60)):
				_faults[wrong.left(60)] = true
				print("LỖI %6.1f giây [%s] %s" % [_time, _part, wrong])


func _step(scene: Node) -> void:
	_name_part(scene)
	if scene is BattleScreen and (scene as BattleScreen)._learning and not (scene as BattleScreen)._busy and not (scene as BattleScreen)._taught:
		await _line_up(scene as BattleScreen)
		return
	var main := _main_buttons()
	if main.size() > 1:
		_guess("hai nút chính cùng lúc")
	if scene is BattleScreen and (scene as BattleScreen).state != null and not (scene as BattleScreen).state.over:
		if main.is_empty():
			await _fight(scene as BattleScreen)
			return
	var asking: NameCard = scene.get("naming")
	if asking != null and asking.chosen() == "":
		await _read_all()
		await _wait(Buttons.SHIELD_TIME)
		if is_instance_valid(asking) and scene.get("naming") == asking:
			_note("đặt tên cho đầu đàn")
			await _press(asking.field.get_global_rect().get_center())
			Hand.type("Bống %d" % _presses)
			await _wait(1.0)
		return
	if scene.get("fork") != null:
		var cards: ForkCards = scene.get("fork")
		await _read_all()
		await _wait(Buttons.SHIELD_TIME)
		if is_instance_valid(cards) and scene.get("fork") == cards:
			var pick: String = cards.kins[_dice.randi() % cards.kins.size()]
			_note("chọn ngả " + pick)
			cards._pick(pick)
		return
	if not main.is_empty():
		await _read_all()
		await _wait(Buttons.SHIELD_TIME)
		if is_instance_valid(main[0]) and main[0].is_visible_in_tree():
			_note("bấm nút \"%s\"" % main[0].text)
			if scene is BattleScreen and (scene as BattleScreen).state != null and (scene as BattleScreen).state.over and not (scene as BattleScreen).state.won:
				# Thua một trận thì trận sau quen tay hơn
				_sure += 0.45
			await _press(main[0].get_global_rect().get_center())
		return
	var cheer: CheerCard = scene.get("card")
	if cheer != null:
		await _read_all()
		await _wait(Buttons.SHIELD_TIME)
		if is_instance_valid(cheer) and scene.get("card") == cheer:
			_note("đọc thẻ mừng xong, bấm để đi tiếp")
			await _press(Vector2(640.0, 660.0))
		return
	if scene.get("_reading") == true:
		await _read_all()
		if is_instance_valid(scene) and scene.get("_reading") == true:
			_note("đọc xong, bấm để đi tiếp")
			await _press(Vector2(640.0, 300.0))
		return
	if scene is BattleScreen:
		var won := scene as BattleScreen
		if won.arena.offered.size() > 0:
			await _read_all()
			_note("chọn nhóm hóa hình")
			won.choose(won.arena.offered[0])
			_ended = true
			await _wait(8.0)
		return
	if _my_turn(scene):
		await _swim(scene)


## Tới lượt mình ở trên biển: có mũi tên hay nút sáng nào mời không.
func _swim(scene: Node) -> void:
	var stage: Stage = scene.get("stage")
	var trip := scene as TripScreen
	if trip != null and trip._panel.lit and trip.skill() != "":
		await _read_all()
		_note("dùng chiêu")
		await _press(trip._panel.skill.get_global_rect().get_center())
		_idle = 0.0
		return
	if stage.point_at == "":
		_idle += 0.1
		if _idle > PATIENCE and not (trip != null and trip.tip.thinking()):
			# Câu dặn tự nói tới nút Gợi ý thì đó là chỗ game cố ý để người chơi nghĩ
			if (scene._hud._task as String).contains("Gợi ý"):
				_thought += 1
				await _read_all()
				_note("nghĩ chưa ra, bấm Gợi ý: " + _task(scene))
			else:
				_guess("không có mũi tên, chữ đang hiện: " + _task(scene))
			_idle = 0.0
			Hand.key(KEY_H)
			await _wait(1.0)
		return
	_idle = 0.0
	await _read_all()
	if not is_instance_valid(scene) or not _my_turn(scene) or stage.point_at == "":
		return
	var at := _goal(stage)
	var on_screen := stage.get_canvas_transform() * at
	if not Rect2(20.0, 20.0, 1240.0, 680.0).has_point(on_screen) or _cover(on_screen) != "":
		_note("mũi tên ở ngoài khung hay sau một bảng, bấm phao")
		var buoys: Array = scene._hud._afloat.filter(func(one: Dictionary) -> bool: return one.at.distance_to(at) < 260.0)
		if buoys.is_empty():
			_guess("chỗ cần bấm bị che mà không có phao nào chỉ tới: %s ở %s, dưới %s" % [stage.point_at, on_screen.round(), _cover(on_screen)])
			stage.go_to(at)
		else:
			await _press(buoys[0].pin)
		await _wait(1.2)
		return
	_note("bấm vào %s: %s" % [stage.point_at, _task(scene)])
	await _press(on_screen)


func _goal(stage: Stage) -> Vector2:
	if stage.point_at == "me":
		return stage.cells.center
	if stage.point_at == Guide.EAT:
		return stage.cells.center
	return stage.turn.board.position(stage.point_at) if stage.point_at != stage.state.groups[stage.lead].at else stage.cells.center


## Trận đầu có lời gợi ý xếp quân: đọc, rồi bấm hàng đang sáng, rồi bấm ô đang nháy trong kho.
func _line_up(screen: BattleScreen) -> void:
	await _read_all()
	if not is_instance_valid(screen) or screen._busy:
		return
	var todo := screen.up.hint(screen.shape)
	if todo.is_empty():
		return
	var before := [screen.up.row, screen._lineages()]
	_note("xếp quân: " + screen._hud._task)
	if screen.sheet.wanted == "":
		await _press(screen.arena.get_canvas_transform() * screen.arena.spot(todo.row))
	else:
		await _press(screen.sheet._line(screen.sheet.stock.find_custom(func(one: Dictionary) -> bool: return one.kin == screen.sheet.wanted)).get_center())
	if [screen.up.row, screen._lineages()] == before:
		_guess("bấm theo lời gợi ý xếp quân mà không có gì xảy ra")


## Trong trận: nhìn dáng rồi gọi nhóm. Buổi tập thì lúc nào cũng gọi đúng, vì nó đứng đợi.
func _fight(screen: BattleScreen) -> void:
	if screen._busy:
		return
	var patient := screen.drill or screen.lesson != "" or screen.battle.waits(screen.state)
	if patient:
		await _read_all()
	else:
		await _wait(1.5)
	if not is_instance_valid(screen) or screen._busy or screen.state.over:
		return
	if not patient and _dice.randf() > _sure:
		_note("lúng túng, không kịp bấm")
		_pressed_at = _time
		while is_instance_valid(screen) and not screen._busy and not screen.state.over:
			await _wait(0.1)
		return
	var order := BattleCoach.best(screen.battle, screen.state)
	var button: Button = screen.panel._buttons[order]
	if not button.is_visible_in_tree() or button.disabled:
		_guess("phải gọi %s mà nút không bấm được" % order)
		await _wait(1.0)
		return
	_note("nó %s, gọi %s" % [screen.state.move, button.text.replace("\n", " ")])
	await _press(button.get_global_rect().get_center())


func _my_turn(scene: Node) -> bool:
	var stage: Stage = scene.get("stage")
	if stage == null or stage.over or scene.get("state") == null or scene.get("_reading") == true:
		return false
	if scene is TripScreen:
		return not (scene as TripScreen).busy and not (scene as TripScreen)._asking()
	return scene is FirstMinutes and not (scene as FirstMinutes)._busy and not (scene as FirstMinutes)._waiting


func _main_buttons() -> Array[Button]:
	var found: Array[Button] = []
	for one: Button in get_nodes_in_group(Buttons.MAIN):
		if one.is_visible_in_tree() and not one.disabled and not one.is_queued_for_deletion():
			found.append(one)
	return found


## Thứ đang nằm đè lên một điểm của màn hình, rỗng là không có gì.
func _cover(at: Vector2) -> String:
	for one in Watch._visible_controls(root):
		if (one is Button or one is MiniMap or one is PanelContainer) and one.get_global_rect().has_point(at):
			return "%s %s" % [one.get_class(), one.get_global_rect()]
	return ""


func _press(at: Vector2) -> void:
	_presses += 1
	_pressed_at = _time
	if _part != "":
		_parts[_part] += Vector2(0.0, 1.0)
	Hand.move(self, at)
	await _wait(0.1)
	Hand.click(self, at)
	await _wait(0.25)


## Đọc hết chữ vừa hiện. Chữ đã đọc rồi thì lướt qua.
func _read_all() -> void:
	var fresh := 0
	for one in Watch._visible_controls(root):
		var words: String = one.text if one is Label or one is Button else ""
		if words != "" and one.modulate.a > 0.3 and not _seen.has(words):
			_seen[words] = true
			fresh += words.length()
	_letters += fresh
	await _wait(0.5 + fresh / READING)
	# Đang có chữ để đọc thì không phải là kẹt
	_pressed_at = _time


func _task(scene: Node) -> String:
	return "%s | %s" % [scene._hud._line.text, scene._hud._task]


## Tả màn hình lúc kẹt, để biết phải tìm ở đâu.
func _where() -> String:
	var scene := current_scene
	var what: Array[String] = []
	for name_: String in ["busy", "_busy", "_reading", "_waiting", "naming", "fork", "card", "board", "points"]:
		if scene.get(name_) != null:
			what.append("%s=%s" % [name_, scene.get(name_)])
	return "%s, chỉ vào \"%s\", %s" % [scene.name, scene.stage.point_at if scene.get("stage") != null else "", " ".join(what)]


func _guess(why: String) -> void:
	_guessed += 1
	print("PHẢI ĐOÁN %6.1f giây [%s] %s" % [_time, _part, why])


func _note(what: String) -> void:
	if _args.say != "":
		print("%6.1f  [%s] %s" % [_time, _part, what])


func _name_part(scene: Node) -> void:
	var now := _part
	if scene is FirstMinutes:
		now = "màn đầu và chặng một"
	elif scene is TripScreen:
		var trip := scene as TripScreen
		now = "bảng đội, mang theo" if trip.board != null or trip.points != null else "chuyến " + trip.body
	elif scene is BattleScreen:
		var fight := scene as BattleScreen
		now = "tập " + fight.lesson if fight.lesson != "" else "trận Kẻ Nuốt"
	if now != _part:
		_part = now
		if not _parts.has(now):
			_parts[now] = Vector2.ZERO
