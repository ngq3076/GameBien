extends SceneTree
## Người chơi quậy: bấm bừa qua đúng đường mà tay thật đi (chuột, phím, chạm, đổi cửa sổ), còn Watch đứng gác.
##
## godot --headless --path game --fixed-fps 24 --script res://tests/monkey.gd -- from=start seed=1 steps=300
##   from    start (màn đầu), mọi chỗ trong situations.gd: first:4, trip2:5, board, points, lesson:1, battle:3, puzzles, drill
##   seed    cùng seed thì bấm y hệt. Lỗi nào cũng in seed và mười việc vừa làm để lặp lại
##   steps   bấm bao nhiêu lần
##   say=yes in ra mọi việc
##
## Tính nết: hay bấm đúp, bấm dồn lúc máy khựng, đang diễn cũng bấm, hay bấm Chơi lại, lia map lung tung. Người thật là như vậy.

const KEYS: Array[Key] = [KEY_ESCAPE, KEY_ESCAPE, KEY_H, KEY_ENTER, KEY_SPACE, KEY_1, KEY_2, KEY_3, KEY_TAB, KEY_F3, KEY_DOWN, KEY_F, KEY_D, KEY_LEFT, KEY_Q]
## Thứ người ta gõ vào ô tên.
const WORDS: Array[String] = ["Bống", "a", " ", "{name}", "%s", "ỄẰỜ", "Con Gì Đó Rất Dài Dòng", "[b]", "🐟", "Dạt"]
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1000, 700), Vector2i(1600, 700), Vector2i(1366, 768)]

var _args := {"from": "start", "seed": "1", "steps": "300", "say": ""}
var _dice := RandomNumberGenerator.new()
var _watch := Watch.new()
var _did: Array[String] = []
var _found: Dictionary[String, bool] = {}
var _pressed: Dictionary[String, bool] = {}
var _seen_places: Dictionary[String, int] = {}


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	_dice.seed = hash(_args.seed + _args.from)
	Progress.file = "user://tien-do-khi.cfg"
	SaveGame.file = "user://luu-khi.json"
	PauseMenu.file_path = "user://lua-chon-khi.cfg"
	Lens.pace.filming = true
	SaveGame.clear()
	_go()


func _go() -> void:
	Situations.open(self, _args.from)
	await _rest(12)
	if not _args.from.get_slice(":", 0) in ["start", "puzzles", "none", "puzzle", "drill"] and current_scene is FirstMinutes:
		(current_scene as FirstMinutes)._hud.chosen.emit("resume")
	for i in int(_args.steps):
		_act()
		var wait := _dice.randi_range(1, 4) if _dice.randf() < 0.55 else _dice.randi_range(8, 60)
		for j in wait:
			await process_frame
			_check(1.0 / 24.0 * Engine.time_scale)
	print("quậy xong %s seed %s: %d lỗi, đã qua %s" % [_args.from, _args.seed, _found.size(), _seen_places])
	print("NÚT %s" % "|".join(_pressed.keys()))
	quit(1 if not _found.is_empty() else 0)


func _rest(frames: int) -> void:
	for i in frames:
		await process_frame
		_check(1.0 / 24.0)


func _check(delta: float) -> void:
	if current_scene != null:
		var here := current_scene.scene_file_path.get_file().get_basename()
		_seen_places[here] = _seen_places.get(here, 0) + 1
	for wrong in _watch.look(self, delta):
		# Cùng một lỗi lặp lại mỗi hình thì chỉ nói một lần
		var kind := _without_digits(wrong)
		if not _found.has(kind):
			_found[kind] = true
			print("LỖI [%s seed %s] %s\n      vừa làm: %s" % [_args.from, _args.seed, wrong, " > ".join(_did.slice(-10))])


static func _without_digits(text: String) -> String:
	var out := ""
	for letter in text:
		out += "" if letter.is_valid_int() else letter
	return out


func _act() -> void:
	var roll := _dice.randf()
	if current_scene is TripScreen and (current_scene as TripScreen).naming != null and roll < 0.35:
		var typed := WORDS[_dice.randi_range(0, WORDS.size() - 1)]
		_note("gõ \"%s\"" % typed)
		Hand.type(typed)
		return
	var buttons := Watch.pressable(self)
	if roll < 0.40 and not buttons.is_empty():
		var one := buttons[_dice.randi_range(0, buttons.size() - 1)]
		var many: int = [1, 1, 1, 2, 2, 5][_dice.randi_range(0, 5)]
		_note("%s \"%s\"" % ["bấm" if many == 1 else "bấm dồn %d lần" % many, Watch.name_of(one)])
		_pressed[Watch.name_of(one).get_slice(":", 0)] = true
		Hand.click(self, one.get_global_rect().get_center(), many)
	elif roll < 0.80:
		var at := _somewhere()
		var touch := _dice.randf() < 0.3
		_note("%s %s" % ["chạm" if touch else "bấm", at.round()])
		if touch:
			Hand.touch(self, at)
		else:
			Hand.click(self, at, 2 if _dice.randf() < 0.25 else 1)
	elif roll < 0.88:
		_steer()
	elif roll < 0.95:
		var key := KEYS[_dice.randi_range(0, KEYS.size() - 1)]
		_note("phím " + OS.get_keycode_string(key))
		Hand.key(key)
	elif roll < 0.98:
		var size := SIZES[_dice.randi_range(0, SIZES.size() - 1)]
		_note("đổi cửa sổ %s" % size)
		root.size = size
	else:
		_note("rời cửa sổ")
		root.propagate_notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)


## Lia map: đẩy mép, kéo, lăn chuột, có khi kéo dở rồi bỏ đi.
func _steer() -> void:
	var screen := root.get_visible_rect().size
	var at := Vector2(_dice.randf(), _dice.randf()) * screen
	match _dice.randi_range(0, 3):
		0:
			at.x = 1.0 if _dice.randf() < 0.5 else screen.x - 1.0
			_note("đẩy mép %s" % at.round())
			Hand.move(self, at)
		1:
			_note("lăn chuột %s" % at.round())
			Hand.wheel(self, at, _dice.randi_range(-6, 6))
		2:
			var to := Vector2(_dice.randf(), _dice.randf()) * screen
			_note("kéo %s tới %s" % [at.round(), to.round()])
			var button: MouseButton = [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE][_dice.randi_range(0, 2)]
			Hand.press(self, at, true, button)
			for i in 4:
				Hand.move(self, at.lerp(to, (i + 1) / 4.0))
			if _dice.randf() < 0.8:
				Hand.press(self, to, false, button)
		3:
			var way: Key = [KEY_W, KEY_A, KEY_S, KEY_D][_dice.randi_range(0, 3)]
			var down := _dice.randf() < 0.5
			_note("%s phím %s" % ["giữ" if down else "thả", OS.get_keycode_string(way)])
			Hand.hold(way, down)


## Thường là một ô có thật trên bản đồ, thỉnh thoảng là chỗ bất kỳ.
func _somewhere() -> Vector2:
	var screen := root.get_visible_rect().size
	if _dice.randf() < 0.75 and current_scene != null and current_scene.get("turn") != null:
		var stage: Stage = current_scene.stage
		var board: Board = current_scene.turn.board
		var id: String = board.areas.keys()[_dice.randi_range(0, board.areas.size() - 1)]
		if stage.point_at != "" and _dice.randf() < 0.6:
			id = stage.point_at
		if stage.is_inside_tree() and board.areas.has(id):
			var at := stage.get_canvas_transform() * board.position(id)
			if Rect2(Vector2.ZERO, screen).has_point(at):
				return at
	return Vector2(_dice.randf(), _dice.randf()) * screen


func _note(what: String) -> void:
	_did.append(what)
	if _args.say != "":
		print("  ", what)
