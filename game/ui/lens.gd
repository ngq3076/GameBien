class_name Lens
extends CanvasLayer
## Tấm kính trước mặt biển. Cả biển được vẽ vào một khung hình riêng rồi mới chiếu lên màn hình,
## nên máy yếu thì chỉ hạ độ nét của biển, còn chữ và nút bấm vẫn sắc.
##
## Quầng sáng lấy từ ba khung hình thu nhỏ dần, thay cho việc chép lại cả màn hình ở mỗi hình.

const GRADE := preload("res://ui/shaders/grade.gdshader")
## Lớp kính nhẹ cho mức thấp, không có quầng sáng.
const PLAIN := preload("res://ui/shaders/glass_light.gdshader")
const RICH := preload("res://ui/shaders/grade_rich.gdshader")
const SHRINK := preload("res://ui/shaders/shrink.gdshader")
## Bề cao của ba khung thu nhỏ, tính theo màn hình cao 720.
const GLOWS: Array[int] = [180, 60, 24]
## Nấc đồ họa chạy ổn lần trước, để mở game lần sau khỏi giật lại từ đầu.
const KEPT := "user://nac-do-hoa.cfg"

static var pace := Pace.new()

var grade := ShaderMaterial.new()
var _sea := SubViewport.new()
var _glows: Array[SubViewport] = []
var _seen: Vector2i
## Chữ gắn vào chỗ trong biển: đi theo máy quay nhưng vẽ thẳng lên màn hình.
var _captions: Node2D
var _read_out: Label
var _look: Dictionary = {}
static var _met: bool = false
static var _kept: int = -1


func _init() -> void:
	layer = 50
	_meet()
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Xếp sau mọi thứ, để lấy đúng chỗ máy quay vừa đứng
	process_priority = 1000
	# Khung nằm trong được vẽ trước khung chứa nó, nên lồng vào nhau là đúng thứ tự: biển, vừa, nhỏ, nhỏ nhất
	var inner := _sea
	for i in GLOWS.size():
		var small := _frame()
		small.add_child(inner)
		small.add_child(_sheet(SHRINK, inner))
		_glows.append(small)
		inner = small
	add_child(inner)
	_sea.disable_3d = true
	_sea.size_2d_override_stretch = true
	_sea.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_sea.process_mode = Node.PROCESS_MODE_PAUSABLE
	grade.shader = GRADE
	grade.set_shader_parameter("sea", _sea.get_texture())
	for i in GLOWS.size():
		grade.set_shader_parameter("glow_%d" % (i + 1), _glows[i].get_texture())
	var rect := ColorRect.new()
	rect.material = grade
	cover(rect)


## Lần đầu gặp máy này trong phiên chơi: nhìn tên card mà chọn nấc bắt đầu.
static func _meet() -> void:
	if _met or DisplayServer.get_name() == "headless":
		return
	_met = true
	var card := RenderingServer.get_video_adapter_name()
	var file := ConfigFile.new()
	if file.load(KEPT) == OK and file.get_value("may", "card", "") == card:
		_kept = int(file.get_value("may", "nac", -1))
	pace.meet(card, _kept)


## Trang chứa game ép một mức qua địa chỉ, thí dụ #dohoa=4: dùng khi card vừa sập và khi thử từng mức. Không ép thì -1.
static func forced() -> int:
	if not OS.has_feature("web"):
		return -1
	var tail := str(JavaScriptBridge.eval("location.hash", true))
	return clampi(tail.get_slice("dohoa=", 1).to_int(), 0, Looks.CUSTOM) if "dohoa=" in tail else -1


static func _keep() -> void:
	if not _met or pace.filming or pace.choice != Looks.AUTO or pace.hopeless() or pace.step == _kept or not pace.settled():
		return
	_kept = pace.step
	var file := ConfigFile.new()
	file.set_value("may", "card", RenderingServer.get_video_adapter_name())
	file.set_value("may", "nac", _kept)
	file.save(KEPT)


## Đổi mức đồ họa: lớp kính ở đây, còn đáy biển, nắng và bụi thì SeaView tự lo.
func _dress() -> void:
	var look := pace.look()
	if look == _look:
		return
	_look = look.duplicate()
	grade.shader = [PLAIN, GRADE, RICH][look.glow]
	get_tree().call_group(SeaView.GROUP, "dress", _look)
	Engine.max_fps = pace.most()
	_run(SubViewport.UPDATE_ONCE if get_tree().paused else SubViewport.UPDATE_ALWAYS)


func _frame() -> SubViewport:
	var frame := SubViewport.new()
	frame.disable_3d = true
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	return frame


func _sheet(shader: Shader, from: SubViewport) -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var skin := ShaderMaterial.new()
	skin.shader = shader
	skin.set_shader_parameter("from", from.get_texture())
	rect.material = skin
	return rect


## Đặt thế giới vào sau tấm kính.
func hold(world: Node) -> void:
	_sea.add_child(world)


## Phủ thêm một lớp lên trên biển, vẫn nằm dưới chữ.
func cover(rect: Control) -> void:
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)


func write(captions: Node2D) -> void:
	_captions = captions
	add_child(captions)


func _enter_tree() -> void:
	_dress()
	_fit()


func _fit() -> void:
	var screen := get_tree().root
	var shown := screen.get_visible_rect().size
	var real := Vector2(screen.size)
	var sharp := Looks.rows(pace.look(), pace.sharpness(), real.y) / maxf(real.y, 1.0)
	var wanted := Vector2i((real * sharp).round()).max(Vector2i(16, 16))
	if wanted == _seen and _sea.size_2d_override == Vector2i(shown):
		return
	_seen = wanted
	_sea.size = wanted
	_sea.size_2d_override = Vector2i(shown)
	for i in GLOWS.size():
		_glows[i].size = Vector2i(roundi(GLOWS[i] * shown.x / shown.y), GLOWS[i])
	_run(SubViewport.UPDATE_ONCE if get_tree().paused else SubViewport.UPDATE_ALWAYS)


func _run(mode: SubViewport.UpdateMode) -> void:
	_sea.render_target_update_mode = mode
	for one in _glows:
		# Mức không có quầng sáng thì khỏi thu nhỏ hình
		one.render_target_update_mode = mode if grade.shader != PLAIN else SubViewport.UPDATE_DISABLED


func _process(_delta: float) -> void:
	# Tạm dừng thì biển đứng yên, giữ hình cũ cho máy nghỉ
	var still := get_tree().paused
	if still and _sea.render_target_update_mode == SubViewport.UPDATE_ALWAYS:
		_run(SubViewport.UPDATE_DISABLED)
	elif not still and _sea.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
		_run(SubViewport.UPDATE_ALWAYS)
	pace.note(Time.get_ticks_usec() / 1000000.0, still)
	_keep()
	_dress()
	_fit()
	if _captions != null:
		var dark: Variant = grade.get_shader_parameter("dark")
		_captions.transform = _sea.canvas_transform
		_captions.modulate.a = 1.0 - clampf(dark if dark != null else 0.0, 0.0, 1.0)
	if _read_out != null:
		_read_out.text = "%d hình/giây   biển %d × %d   nền %d nước %d quầng %d" % [roundi(pace.rate()), _seen.x, _seen.y, _look.floor, _look.water, _look.glow]


## F3 hiện số hình mỗi giây, để biết máy có theo kịp không.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		if _read_out != null:
			_read_out.queue_free()
			_read_out = null
			return
		_read_out = Label.new()
		_read_out.position = Vector2(12.0, 700.0)
		_read_out.add_theme_font_size_override("font_size", 12)
		add_child(_read_out)
