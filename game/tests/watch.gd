class_name Watch
extends RefCounted
## Người gác: soi cả màn hình đang chạy và nói ra điều gì không bao giờ được phép xảy ra.
##
## Khác với test thường, nó không cần biết đang chơi tới đâu. Vì vậy máy bấm bừa kiểu gì cũng gác được.

## Chữ người chơi không bao giờ được thấy: ô chưa điền, giá trị rỗng, số hỏng.
const LEAKS: Array[String] = ["<null>", "{", "}", "%s", "%d", "res://", "nan", "<Object", "[]"]
## Màn hình bận lâu hơn chừng này giây (giờ của game) mà không có gì bấm được thì coi như kẹt.
const STUCK := 45.0

var ears := Ears.new()
var _busy_for: float = 0.0
## Nhóm lựa chọn đang hiện, để biết lúc nào có nhóm mới.
var _choices: Array = []
## Phao đã lệch khỏi biển bao nhiêu lần soi liền.
var _late: int = 0
## Vết mà bản đồ nhỏ được phép vẽ trong lúc diễn: đúng như lúc mùa chưa diễn.
var _stains: Array[String] = []
var _stained: Stage
var _buried: int = 0


## Nghe mọi lỗi engine và lỗi code, kể cả lỗi mà game vẫn chạy tiếp được.
class Ears extends Logger:
	var heard: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _notify: bool, kind: int, traces: Array[ScriptBacktrace]) -> void:
		if kind == ERROR_TYPE_WARNING:
			return
		var where := "%s:%d (%s)" % [file, line, function]
		for trace in traces:
			if trace.get_frame_count() > 0:
				where = "%s:%d (%s)" % [trace.get_frame_file(0), trace.get_frame_line(0), trace.get_frame_function(0)]
				break
		heard.append("%s | %s" % [rationale if rationale != "" else code, where])


func _init() -> void:
	OS.add_logger(ears)


func stop() -> void:
	OS.remove_logger(ears)


## Mọi điều sai đang thấy, mỗi điều một câu. delta là quãng giờ game từ lần soi trước.
func look(tree: SceneTree, delta: float) -> Array[String]:
	var wrong: Array[String] = []
	wrong.append_array(ears.heard)
	ears.heard.clear()
	var scene := tree.current_scene
	if scene == null:
		return wrong
	var controls := _visible_controls(tree.root)
	var buttons: Array[BaseButton] = []
	for one in controls:
		if one is BaseButton:
			buttons.append(one)
		if one is Label or one is Button:
			wrong.append_array(_read(one, words_on(one)))
		if one is Label and one.text != "" and (one.global_position.y < -2.0 or one.global_position.y + one.size.y > tree.root.get_visible_rect().size.y + 2.0):
			wrong.append("chữ \"%s\" lòi ra ngoài màn hình" % one.text.left(40))
	wrong.append_array(_space(tree, buttons))
	wrong.append_array(_one_of_each(tree, scene))
	if scene is TripScreen and scene.state != null:
		wrong.append_array(_trip(scene))
	if tree.get_node_count_in_group(Buttons.MAIN) > 0:
		wrong.append_array(_one_main(buttons))
	wrong.append_array(_camera(scene))
	var hud: Hud = scene.get("_hud")
	if hud != null:
		wrong.append_array(_buoys(hud))
		wrong.append_array(_voices(hud))
	for one: Node in hud.get_children() if hud != null else [] as Array[Node]:
		if one is MiniMap:
			wrong.append_array(_spoiler(scene.get("stage") as Stage, one as MiniMap))
	wrong.append_array(_fresh_choices(tree, scene))
	wrong.append_array(_clock(tree, scene, buttons, delta))
	return wrong


func _read(one: Control, text: String) -> Array[String]:
	for leak in LEAKS:
		if leak in text:
			return ["chữ lộ ruột \"%s\" ở %s" % [text, one.get_class()]] as Array[String]
	if one is Button and text.strip_edges() == "" and one.icon == null:
		return ["nút không có chữ"] as Array[String]
	return [] as Array[String]


## Nút phải nằm trọn trong màn hình, và hai nút cùng bấm được thì không đè lên nhau.
func _space(tree: SceneTree, buttons: Array[BaseButton]) -> Array[String]:
	var wrong: Array[String] = []
	var screen := tree.root.get_visible_rect().grow(1.0)
	for i in buttons.size():
		var here := buttons[i].get_global_rect()
		if not screen.encloses(here):
			wrong.append("nút \"%s\" lòi ra ngoài màn hình %s, đang ở %s" % [name_of(buttons[i]), screen.size.round(), here])
		for j in i:
			var both := here.intersection(buttons[j].get_global_rect())
			if both.size.x > 2.0 and both.size.y > 2.0 and _layer(buttons[i]) == _layer(buttons[j]):
				wrong.append("nút \"%s\" đè lên nút \"%s\"" % [name_of(buttons[i]), name_of(buttons[j])])
	return wrong


## Phao chỉ đường không đè lên nhau, cũng không nằm lên bảng nào (L-014).
func _buoys(hud: Hud) -> Array[String]:
	for i in hud._afloat.size():
		var pin: Vector2 = hud._afloat[i].pin
		for j in i:
			if pin.distance_to(hud._afloat[j].pin) < 40.0:
				return ["phao \"%s\" đè lên phao \"%s\"" % [hud._afloat[i].name, hud._afloat[j].name]] as Array[String]
	# Bảng vừa hiện thì phao tránh sau một hình, nên phải thấy hai lần liền mới tính là lỗi
	var under := hud._afloat.filter(func(one: Dictionary) -> bool: return hud.crowded.any(func(box: Control) -> bool:
		return is_instance_valid(box) and box.is_visible_in_tree() and box.get_global_rect().has_point(one.pin)))
	_buried = _buried + 1 if not under.is_empty() else 0
	if _buried > 1:
		return ["phao \"%s\" nằm lên một bảng" % under[0].name] as Array[String]
	return [] as Array[String]


## Mỗi màn chỉ có một biển, một bảng, một menu. Có hai là màn đã bị dựng chồng.
func _one_of_each(tree: SceneTree, scene: Node) -> Array[String]:
	var wrong: Array[String] = []
	var many := {}
	for child in scene.get_children():
		if child.is_queued_for_deletion() or child.get_script() == null:
			continue
		var kind: String = child.get_script().get_global_name()
		many[kind] = many.get(kind, 0) + 1
	for kind: String in many:
		if many[kind] > 1:
			wrong.append("có %d %s trong một màn" % [many[kind], kind])
	var scenes := tree.root.get_children().filter(func(one: Node) -> bool: return one.scene_file_path != "" and not one.is_queued_for_deletion())
	if scenes.size() > 1:
		wrong.append("có %d màn cùng lúc" % scenes.size())
	return wrong


## Lựa chọn vừa hiện ra thì phải có lớp che, không thì cú bấm thừa rơi trúng nút (L-006).
func _fresh_choices(tree: SceneTree, scene: Node) -> Array[String]:
	var now := _shown_choices(scene)
	var fresh := now.any(func(id: int) -> bool: return not id in _choices)
	_choices = now
	return ["lựa chọn vừa hiện mà nhận bấm ngay"] as Array[String] if fresh and tree.get_node_count_in_group(Buttons.SHIELD) == 0 else [] as Array[String]


## Vừa nhảy thẳng tới một chỗ mà không soi dọc đường, thì lựa chọn đang có không tính là mới.
func arrived(scene: Node) -> void:
	_choices = _shown_choices(scene)


static func _shown_choices(scene: Node) -> Array:
	var hud: Hud = scene.get("_hud")
	var now: Array = []
	for one: Variant in [hud._opening if hud != null else null, hud._ending if hud != null else null, scene.get("points"), scene.get("board"), scene.get("fork"), scene.get("card"), scene.get("naming"), scene.get("tour")]:
		if is_instance_valid(one) and one.is_inside_tree() and not one.is_queued_for_deletion():
			now.append(one.get_instance_id())
	return now


## Góc nhìn không bao giờ được ra ngoài bản đồ, và chữ trên biển phải đi cùng biển (L-008, L-009).
func _camera(scene: Node) -> Array[String]:
	var wrong: Array[String] = []
	var stage: Stage = scene.get("stage")
	if stage == null or not stage.is_inside_tree() or not stage.sea.is_inside_tree():
		return wrong
	var camera := stage.sea.camera
	if not camera.position.is_finite() or stage.sea.fit(camera.position, camera.zoom.x).distance_to(camera.position) > 2.0:
		wrong.append("góc nhìn ra ngoài bản đồ, đang ở %s, phóng %.2f" % [camera.position, camera.zoom.x])
	var middle := stage.get_viewport_rect().size * 0.5
	# Rung hay thúc là cố ý dời khung, nên tính luôn quãng dời đó
	var off := (stage.get_canvas_transform() * (camera.position + camera.offset)).distance_to(middle)
	if not stage.get_tree().paused and off > 1.5:
		wrong.append("chữ và chuột lệch khỏi biển %.1f điểm" % off)
	var late := 0.0
	for one in stage.hud.beacons if stage.sea.shake <= 0.0 and not stage.get_tree().paused else [] as Array[Dictionary]:
		late = maxf(late, (one.spot as Vector2).distance_to(stage.get_canvas_transform() * (one.at as Vector2)))
	# Vừa đổi cửa sổ hay vừa bỏ tạm dừng thì lệch đúng một hình là phải, lệch hoài mới là lỗi
	_late = _late + 1 if late > 1.5 else 0
	if _late > 2:
		wrong.append("phao tên chỗ đi sau biển %.1f điểm" % late)
	return wrong


## Đang diễn một mùa thì bản đồ nhỏ giữ nguyên vết cũ, không để lộ kết quả trước (L-012).
func _spoiler(stage: Stage, map: MiniMap) -> Array[String]:
	var now := str(map._blood) + str(map._venom)
	if stage != _stained:
		# Vừa sang màn khác, vết đã nhớ là của biển cũ
		_stained = stage
		_stains.clear()
	if not map.visible or not stage.playing:
		# Bản đồ có thể chậm một hình, nên cả vết nó đang vẽ lẫn vết thật lúc này đều được
		_stains.assign([now, str(stage.state.blood) + str(stage.state.venom)] if map.visible else [])
	return ["bản đồ nhỏ báo trước kết quả của mùa"] as Array[String] if not _stains.is_empty() and not now in _stains else [] as Array[String]


## Mỗi lúc chỉ một giọng: lời dẫn, đàn, hay máy, không bao giờ hai câu cùng hiện (L-015).
func _voices(hud: Hud) -> Array[String]:
	var talking := hud.voices.shown.keys().filter(func(who: String) -> bool: return hud.voices.shown[who] > 0.05)
	return ["%s cùng nói một lúc" % " và ".join(talking)] as Array[String] if talking.size() > 1 else [] as Array[String]


## Chỗ nào có nút chính thì chỉ một nút, để biết ngay việc nên làm (L-015).
func _one_main(buttons: Array[BaseButton]) -> Array[String]:
	var main := buttons.filter(func(one: BaseButton) -> bool: return one.is_in_group(Buttons.MAIN))
	return ["%d nút chính cùng lúc: %s" % [main.size(), ", ".join(main.map(name_of))]] as Array[String] if main.size() > 1 else [] as Array[String]


func _trip(run: TripScreen) -> Array[String]:
	var wrong: Array[String] = []
	if run.stage.flocks.size() != run.state.groups.size():
		wrong.append("biển vẽ %d nhóm mà đàn có %d nhóm" % [run.stage.flocks.size(), run.state.groups.size()])
	if not run.busy and not run.stage.over:
		for i in run.state.groups.size():
			if run.stage.flocks[i].cells.size() != int(run.state.groups[i].size):
				wrong.append("nhóm %d vẽ %d con mà sổ ghi %d con" % [i + 1, run.stage.flocks[i].cells.size(), run.state.groups[i].size])
	return wrong


## Tua nhanh mà quên trả lại, dừng mà không có gì để bấm chơi tiếp, hoặc đứng hình quá lâu.
func _clock(tree: SceneTree, scene: Node, buttons: Array[BaseButton], delta: float) -> Array[String]:
	var wrong: Array[String] = []
	var menu: PauseMenu = scene.get("_menu")
	var open := menu != null and menu.is_inside_tree() and (menu._box.visible or menu._book.visible or menu._art.visible)
	if tree.paused != open:
		wrong.append("game %s mà menu %s" % ["đang dừng" if tree.paused else "vẫn chạy", "đang mở" if open else "không mở"])
	var busy: Variant = scene.get("busy") if scene is TripScreen else scene.get("_busy")
	var resting: bool = busy != null and not busy
	# Nút của Hud chỉ có ở màn mở đầu và màn tổng kết, lúc đó cũng là đang chờ người chơi
	var hud: Hud = scene.get("_hud")
	var asked := hud != null and buttons.any(func(one: BaseButton) -> bool: return not one.disabled and one.get_parent() in [hud._opening, hud._ending])
	if Engine.time_scale > 1.01 and (resting or busy == null or asked):
		wrong.append("giờ vẫn tua nhanh %.1f lần lúc đang chờ lệnh" % Engine.time_scale)
	if tree.paused or resting or not _ways(buttons, menu).is_empty() or scene.get("_reading"):
		_busy_for = 0.0
	else:
		_busy_for += delta
	if _busy_for > STUCK:
		_busy_for = 0.0
		wrong.append("đứng quá %d giây không có gì để bấm" % int(STUCK))
	return wrong


## Những nút đi tiếp được. Hướng dẫn và II lúc nào cũng có nên không tính.
static func _ways(buttons: Array[BaseButton], menu: PauseMenu) -> Array[BaseButton]:
	return buttons.filter(func(one: BaseButton) -> bool: return not one.disabled and (menu == null or not menu.is_ancestor_of(one)))


static func name_of(button: BaseButton) -> String:
	return words_on(button).get_slice("\n", 0) if button is Button else str(button.name)


## Chữ trên một nút hay nhãn. Nút xếp chữ thành nhiều cỡ thì chữ nằm ở những nhãn bên trong.
static func words_on(one: Control) -> String:
	if one is Button and one.text == "":
		var inside := one.find_children("*", "Label", true, false)
		return "" if inside.is_empty() else (inside[0] as Label).text
	return one.get("text")


static func _layer(one: Node) -> CanvasLayer:
	while one != null and not one is CanvasLayer:
		one = one.get_parent()
	return one


static func _visible_controls(from: Node) -> Array[Control]:
	var found: Array[Control] = []
	var open: Array[Node] = [from]
	while not open.is_empty():
		var one: Node = open.pop_back()
		if one.is_queued_for_deletion() or (one is CanvasItem and (not one.visible or one.modulate.a < 0.02)) or (one is CanvasLayer and not one.visible):
			continue
		if one is Control:
			found.append(one)
		open.append_array(one.get_children())
	return found


## Những nút người chơi bấm trúng được: bật, trong màn hình, và không bị thứ khác che.
static func pressable(tree: SceneTree) -> Array[Button]:
	var found: Array[Button] = []
	var shut := tree.get_nodes_in_group(Buttons.SHIELD).map(_layer)
	for one in _visible_controls(tree.root):
		if one is Button and not one.disabled and one.is_visible_in_tree() and not _layer(one) in shut:
			found.append(one)
	return found
