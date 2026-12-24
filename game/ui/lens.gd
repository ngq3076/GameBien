class_name Lens
extends CanvasLayer
## Tấm kính trước mặt biển. Cả biển được vẽ vào một khung hình riêng rồi mới chiếu lên màn hình,
## nên máy yếu thì chỉ hạ độ nét của biển, còn chữ và nút bấm vẫn sắc.
##
## Quầng sáng lấy từ ba khung hình thu nhỏ dần, thay cho việc chép lại cả màn hình ở mỗi hình.

const GRADE := preload("res://ui/shaders/grade.gdshader")
const SHRINK := preload("res://ui/shaders/shrink.gdshader")
## Bề cao của ba khung thu nhỏ, tính theo màn hình cao 720.
const GLOWS: Array[int] = [180, 60, 24]
## Màn hình nét hơn mức này thì mắt không thấy khác, mà máy phải vẽ gấp bội.
const TALLEST := 1080.0

static var pace := Pace.new()

var grade := ShaderMaterial.new()
var _sea := SubViewport.new()
var _glows: Array[SubViewport] = []
var _seen: Vector2i
## Chữ gắn vào chỗ trong biển: đi theo máy quay nhưng vẽ thẳng lên màn hình.
var _captions: Node2D
var _read_out: Label


func _init() -> void:
	layer = 50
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
	_fit()


func _fit() -> void:
	var screen := get_tree().root
	var shown := screen.get_visible_rect().size
	var real := Vector2(screen.size)
	var sharp := minf(1.0, TALLEST / maxf(real.y, 1.0)) * pace.sharpness()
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
		one.render_target_update_mode = mode


func _process(_delta: float) -> void:
	# Tạm dừng thì biển đứng yên, giữ hình cũ cho máy nghỉ
	var still := get_tree().paused
	if still and _sea.render_target_update_mode == SubViewport.UPDATE_ALWAYS:
		_run(SubViewport.UPDATE_DISABLED)
	elif not still and _sea.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
		_run(SubViewport.UPDATE_ALWAYS)
	pace.note(Time.get_ticks_usec() / 1000000.0, still)
	_fit()
	if _captions != null:
		var dark: Variant = grade.get_shader_parameter("dark")
		_captions.transform = _sea.canvas_transform
		_captions.modulate.a = 1.0 - clampf(dark if dark != null else 0.0, 0.0, 1.0)
	if _read_out != null:
		_read_out.text = "%d hình/giây   biển %d × %d" % [roundi(pace.rate()), _seen.x, _seen.y]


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
