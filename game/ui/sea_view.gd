class_name SeaView
extends Node2D
## Đáy biển, đèn của mọi sinh vật, cột nắng, và máy quay.

const FLOOR := preload("res://ui/shaders/sea_floor.gdshader")
const SHAFTS := preload("res://ui/shaders/shafts.gdshader")
const SNOW := preload("res://ui/shaders/snow.gdshader")
const MAX_LAMPS := 14

var board: Board
var noise: Texture2D = preload("res://art/water/noise.png")
var rush: float = 0.0
var ambient: float = 1.0
var shake: float = 0.0
## Người chơi tắt được rung màn hình trong phần tạm dừng.
var motion: bool = true
var camera := Camera2D.new()
var look: Vector2
var zoom: float = 1.0
var _skin := ShaderMaterial.new()
var _clock: float = 0.0
var _drift: float = 0.0
var _lamps: Dictionary[String, Array] = {}
var _glow: Dictionary[String, Array] = {}
var _shafts: Array[ShaderMaterial] = []
var _snow: ColorRect


func setup(from: Board) -> void:
	board = from
	var size := Vector2(board.data.size[0], board.data.size[1])
	var floor_rect := ColorRect.new()
	floor_rect.size = size
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skin.shader = FLOOR
	for name_: String in ["floor_light", "floor_color", "floor_shape"]:
		_skin.set_shader_parameter(name_, load("res://art/zone_1/%s.webp" % name_))
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("caustics_tex", preload("res://art/water/caustics.png"))
	_skin.set_shader_parameter("dust_tex", preload("res://art/water/dust.png"))
	_skin.set_shader_parameter("flow_tex", preload("res://art/water/flow.png"))
	_skin.set_shader_parameter("world", size)
	floor_rect.material = _skin
	add_child(floor_rect)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(size.x)
	camera.limit_bottom = int(size.y)
	add_child(camera)
	camera.make_current()


## Thêm cột nắng lên trên mọi sinh vật.
func add_shafts(parent: Node, at: Vector2, size: float, power: float) -> void:
	var rect := ColorRect.new()
	rect.size = Vector2(size, size)
	rect.position = at - rect.size * 0.5
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := ShaderMaterial.new()
	skin.shader = SHAFTS
	skin.set_shader_parameter("noise_tex", noise)
	skin.set_shader_parameter("power", power)
	rect.material = skin
	parent.add_child(rect)
	_shafts.append(skin)


## Lớp bụi gần mắt nhất, phủ kín khung hình.
func add_snow(parent: Node) -> void:
	_snow = ColorRect.new()
	_snow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := ShaderMaterial.new()
	skin.shader = SNOW
	skin.set_shader_parameter("dust_tex", preload("res://art/water/dust.png"))
	_snow.material = skin
	parent.add_child(_snow)


func lamp(key: String, at: Vector2, reach: float, power: float, tint: Color) -> void:
	_lamps[key] = [Vector4(at.x, at.y, reach, power), Vector3(tint.r, tint.g, tint.b)]


func drop_lamp(key: String) -> void:
	_lamps.erase(key)


## Viền một ô sáng lên. Độ sáng tự tắt dần nếu không được nhắc lại.
func outline(area: String, tint: Color, power: float) -> void:
	_glow[area] = [Vector3(tint.r, tint.g, tint.b), power, (_glow[area] as Array)[2] if _glow.has(area) else 0.0]


func view_size() -> Vector2:
	return get_viewport_rect().size / camera.zoom


func snap_camera() -> void:
	camera.zoom = Vector2(zoom, zoom)
	camera.position = _clamp(look)
	camera.force_update_scroll()


func _clamp(at: Vector2) -> Vector2:
	var half := get_viewport_rect().size / camera.zoom * 0.5
	var size := Vector2(board.data.size[0], board.data.size[1])
	return Vector2(clampf(at.x, half.x, size.x - half.x), clampf(at.y, half.y, size.y - half.y))


func _process(delta: float) -> void:
	_clock += delta
	_drift += delta * (0.42 + 3.2 * rush)
	var z := lerpf(camera.zoom.x, zoom, 1.0 - exp(-1.4 * delta))
	camera.zoom = Vector2(z, z)
	camera.position = _clamp(camera.position.lerp(_clamp(look), 1.0 - exp(-2.4 * delta)))
	shake = move_toward(shake, 0.0, delta * 1.2)
	camera.offset = Vector2(sin(_clock * 51.0), cos(_clock * 43.0)) * 15.0 * shake * shake * float(motion) \
		+ Vector2(sin(_clock * 0.31), cos(_clock * 0.23)) * 5.0
	var spots: Array[Vector4] = []
	var tints: Array[Vector3] = []
	for key in _lamps:
		if spots.size() < MAX_LAMPS:
			spots.append(_lamps[key][0])
			tints.append(_lamps[key][1])
	var count := spots.size()
	while spots.size() < MAX_LAMPS:
		spots.append(Vector4(0, 0, 1, 0))
		tints.append(Vector3.ZERO)
	_skin.set_shader_parameter("lamps", spots)
	_skin.set_shader_parameter("lamp_tint", tints)
	_skin.set_shader_parameter("lamp_count", count)
	_light_rims(delta)
	_skin.set_shader_parameter("clock", _clock)
	_skin.set_shader_parameter("drift", _drift)
	_skin.set_shader_parameter("rush", rush)
	_skin.set_shader_parameter("ambient", ambient)
	if _snow != null:
		var view := view_size()
		var at := camera.get_screen_center_position()
		var skin: ShaderMaterial = _snow.material
		_snow.position = at - view * 0.5
		_snow.size = view
		skin.set_shader_parameter("camera_at", at)
		skin.set_shader_parameter("view_size", view)
		skin.set_shader_parameter("clock", _clock)
		skin.set_shader_parameter("push", _drift - _clock * 0.42)
	for skin in _shafts:
		skin.set_shader_parameter("clock", _clock)


## Viền của mọi ô. Không ô nào sáng thì cả phần này nghỉ, cả ở đây lẫn trong shader.
func _light_rims(delta: float) -> void:
	_skin.set_shader_parameter("lit", not _glow.is_empty())
	if _glow.is_empty():
		return
	var rims: Array[Vector4] = []
	var tints: Array[Vector3] = []
	for id in board.areas:
		var at := board.position(id)
		var power := 0.0
		var tint := Vector3.ONE
		if _glow.has(id):
			var one := _glow[id]
			one[2] = lerpf(one[2], one[1], 1.0 - exp(-9.0 * delta))
			one[1] = 0.0
			power = one[2]
			tint = one[0]
			if power < 0.004:
				_glow.erase(id)
		rims.append(Vector4(at.x, at.y, float(board.areas[id].radius) * 0.98, power))
		tints.append(tint)
	_skin.set_shader_parameter("areas", rims)
	_skin.set_shader_parameter("area_tint", tints)
