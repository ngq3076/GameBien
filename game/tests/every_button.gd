extends SceneTree
## Mở từng chỗ trong game, bấm dồn hai lần vào từng nút đang có ở đó, cả hai trong cùng một hình,
## như lúc người chơi bấm mà máy đang khựng. Rồi để Watch soi ba giây sau đó. Cuối cùng là chơi lại mười lần liền để tìm thứ không được dọn.
##
## godot --headless --path game --fixed-fps 24 --script res://tests/every_button.gd -- part=1/4

const PLACES: Array[String] = ["start", "first:5", "door", "tour", "board", "points", "trip1:0", "naming", "fork", "trip2:10", "others3:12", "team:1", "lesson:1", "lesson:3", "team:3", "battle:0", "battle:4", "battle:99", "lost", "won", "fallen", "home", "drill", "puzzles", "none", "puzzle", "puzzle:23", "question"]
const AFTER := 72
const REPLAYS := 10
## Đợi quá chừng này hình mà chưa có gì để bấm thì thôi, khỏi treo máy.
const PATIENCE := 400

var _args := {"part": "1/1", "only": ""}
var _watch := Watch.new()
var _tried := 0
var _bad: Dictionary[String, bool] = {}


func _initialize() -> void:
	for one in OS.get_cmdline_user_args():
		_args[one.get_slice("=", 0)] = one.get_slice("=", 1)
	Progress.file = "user://tien-do-nut.cfg"
	SaveGame.file = "user://luu-nut.json"
	PauseMenu.file_path = "user://lua-chon-nut.cfg"
	Lens.pace.filming = true
	_go()


func _go() -> void:
	var mine := int(_args.part.get_slice("/", 0)) - 1
	var parts := int(_args.part.get_slice("/", 1))
	for i in PLACES.size():
		if i % parts != mine or (_args.only != "" and _args.only != PLACES[i]):
			continue
		await _place(PLACES[i])
		await _pairs(PLACES[i])
	if mine == 0:
		await _replays()
	print("bấm thử %d lần: %d lỗi" % [_tried, _bad.size()])
	quit(1 if not _bad.is_empty() else 0)


func _place(where: String) -> void:
	for with_menu: bool in [false, true]:
		if not await _open(where, with_menu):
			continue
		var names := Watch.pressable(self).map(Watch.name_of)
		if with_menu:
			names = names.filter(func(one: String) -> bool: return _menu().is_ancestor_of(_find(one)))
		for one: String in names:
			if not await _open(where, with_menu):
				continue
			var button := _find(one)
			if button == null:
				continue
			_tried += 1
			var turns := _recalls_left()
			Hand.click(self, button.get_global_rect().get_center(), 2)
			await _watch_for(AFTER, "%s, %sbấm dồn hai lần \"%s\"" % [where, "đang mở menu, " if with_menu else "", one])
			if turns - _recalls_left() > 1 and _recalls_left() >= 0:
				_bad["lùi " + where] = true
				print("LỖI [%s, bấm dồn hai lần \"%s\"] mất %d lượt lùi" % [where, one, turns - _recalls_left()])


## Bấm một nút rồi bấm luôn nút kế bên, cách nhau một hình: phải tới đúng nơi của nút đầu tiên.
func _pairs(where: String) -> void:
	if not where in ["start", "tour", "board", "team:1", "naming", "fork", "lost", "won", "fallen", "home", "puzzles"]:
		return
	await _open(where, false)
	var names := Watch.pressable(self).filter(func(one: Button) -> bool: return _menu() == null or not _menu().is_ancestor_of(one)).map(Watch.name_of)
	# Sách hướng dẫn mở đè lên rồi đóng lại, nên bấm tiếp nút khác là chuyện bình thường
	names.erase(Words.of("how_to", "title"))
	for i in names.size():
		var ends: Array[String] = []
		for second: String in ["", names[(i + 1) % names.size()]]:
			await _open(where, false)
			var spots: Array[Vector2] = [_find(names[i]).get_global_rect().get_center()]
			if second != "":
				spots.append(_find(second).get_global_rect().get_center())
			for spot in spots:
				Hand.click(self, spot)
				await process_frame
			_tried += 1
			await _watch_for(30, "%s, bấm \"%s\" rồi \"%s\"" % [where, names[i], second])
			ends.append(current_scene.scene_file_path.get_file() if current_scene != null else "")
		if ends[0] != ends[1]:
			_bad["cặp nút %s %s" % [where, names[i]]] = true
			print("LỖI [%s] bấm \"%s\" rồi bấm luôn nút khác thì tới %s, đáng ra là %s" % [where, names[i], ends[1], ends[0]])


## Số lượt lùi còn lại, -1 là chỗ này không có.
func _recalls_left() -> int:
	return current_scene.state.recall if current_scene is TripScreen and current_scene.state != null else -1


## Tới nơi và đợi tới lúc có nút để bấm. Sai nếu chỗ này không có menu mà cần menu.
func _open(where: String, with_menu: bool) -> bool:
	paused = false
	Engine.time_scale = 1.0
	SaveGame.clear()
	PauseMenu.forget()
	await Situations.arrive(self, where)
	if with_menu:
		if _menu() == null or not _menu().is_inside_tree():
			return false
		_menu().toggle()
		await process_frame
	# Lựa chọn vừa hiện thì có một nhịp chưa nhận bấm
	var waited := 0
	while Watch.pressable(self).is_empty() or get_node_count_in_group(Buttons.SHIELD) > 0:
		await process_frame
		waited += 1
		if waited > PATIENCE:
			_bad["không tới được " + where] = true
			print("LỖI [%s] không tới được, đợi mãi không có nút nào. %s" % [where, "; ".join(_watch.ears.heard.slice(0, 2))])
			return false
	_watch.arrived(current_scene)
	await _watch_for(2, "tới " + where)
	return true


func _menu() -> PauseMenu:
	return current_scene.get("_menu") if current_scene != null else null


func _find(name_: String) -> Button:
	for one in Watch.pressable(self):
		if Watch.name_of(one) == name_:
			return one
	return null


func _watch_for(frames: int, story: String) -> void:
	for i in frames:
		await process_frame
		for wrong in _watch.look(self, 1.0 / 24.0 * Engine.time_scale):
			var kind := "%s %s" % [story, wrong]
			if not _bad.has(kind):
				_bad[kind] = true
				print("LỖI [%s] %s" % [story, wrong])


## Chơi lại nhiều lần thì số thứ đang sống không được phình ra.
func _replays() -> void:
	for where: String in ["first:5", "trip2:5", "drill"]:
		await _open(where, false)
		var path := current_scene.scene_file_path
		var nodes: Array[int] = []
		var lost: Array[int] = []
		for i in REPLAYS:
			Passage.again(self)
			await _watch_for(24, "chơi lại %s lần %d" % [path.get_file(), i + 1])
			nodes.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
			lost.append(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)))
		_tried += REPLAYS
		if nodes[-1] > nodes[2] + 5 or lost[-1] > lost[2] + 5:
			_bad["dọn " + path] = true
			print("LỖI chơi lại %s: số node %s, số node lạc %s" % [path.get_file(), nodes, lost])
