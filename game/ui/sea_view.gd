class_name SeaView
extends Node2D
## Đáy biển, đèn của mọi sinh vật, cột nắng, và máy quay.

const FLOOR := preload("res://ui/shaders/sea_floor.gdshader")
const FLOOR_RICH := preload("res://ui/shaders/sea_floor_rich.gdshader")
const FLOOR_LIGHT := preload("res://ui/shaders/sea_floor_light.gdshader")
const FLOOR_BAKE := preload("res://ui/shaders/sea_floor_bake.gdshader")
const PAINTINGS: Array[String] = ["floor_light", "floor_color", "floor_shape"]
## Lens gọi cả nhóm này khi đổi mức đồ họa.
const GROUP := "dressed_sea"
## Nền vẽ sẵn cho mức nhẹ nhỏ hơn bản đồ chừng này lần.
const BAKE_SHRINK := 2.0
const SHAFTS := preload("res://ui/shaders/shafts.gdshader")
const SNOW := preload("res://ui/shaders/snow.gdshader")
const MAX_LAMPS := 14
## Đáy biển vẽ dư ra ngoài bản đồ chừng này, tính theo biển.
const SKIRT := 520.0
const SLOW_GLIDE := 0.46
const QUICK_GLIDE := 0.25
## Đích cũng được dời từ từ trong chừng này giây, để lúc khởi hành không có cú giật.
const SOFT_START := 0.07

var board: Board
var noise: Texture2D = preload("res://art/water/noise.png")
var rush: float = 0.0
## Quãng nước đã chảy từ đầu, chạy nhanh lúc qua mùa. Bụi và sợi nước cùng dùng số này.
var flowed: float = 0.0
var ambient: float = 1.0
var shake: float = 0.0
var _knocked: float = 0.0
## Người chơi tắt được rung màn hình trong phần tạm dừng.
var motion: bool = true
var camera := Camera2D.new()
## Máy quay phải nhìn vào đâu, phóng bao nhiêu.
var look: Vector2
var zoom: float = 1.0
## Người chơi đang cầm máy: đứng đúng vào look, không bay từ từ tới.
var stiff: bool = false
## Tự bay tới nơi thì mất chừng này giây, vào chậm và ra chậm.
var glide: float = SLOW_GLIDE
## Được lia lố ra ngoài bản đồ chừng này điểm màn hình: trái, trên, phải, dưới. Để chỗ sát mép không nằm mãi dưới bảng và nút.
var lip: Vector4 = Vector4.ZERO
var _drifting: Vector2
var _aim: Vector2
var _aim_zoom: float = 1.0
var _zooming: float = 0.0
var _skin := ShaderMaterial.new()
var _clock: float = 0.0
var _lamps: Dictionary[String, Array] = {}
var _glow: Dictionary[String, Array] = {}
var _shafts: Array[ShaderMaterial] = []
var _shaft_rects: Array[ColorRect] = []
## Ảnh nền vẽ sẵn, chỉ có ở mức nhẹ.
var _baked: SubViewport
var _dressed: Dictionary = {}
var _snow: ColorRect


func setup(from: Board) -> void:
	board = from
	# Máy quay đứng vào chỗ trước, rồi chữ, phao và mọi thứ gắn theo màn hình mới tính
	process_priority = -10
	var size := Vector2(board.data.size[0], board.data.size[1])
	var floor_rect := ColorRect.new()
	floor_rect.position = Vector2(-SKIRT, -SKIRT)
	floor_rect.size = size - floor_rect.position * 2.0
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skin.set_shader_parameter("noise_tex", noise)
	_skin.set_shader_parameter("caustics_tex", preload("res://art/water/caustics.png"))
	_skin.set_shader_parameter("dust_tex", preload("res://art/water/dust.png"))
	_skin.set_shader_parameter("ground_tex", preload("res://art/water/ground.png"))
	_skin.set_shader_parameter("world", size)
	_skin.set_shader_parameter("skirt", SKIRT)
	_place_water()
	floor_rect.material = _skin
	add_child(floor_rect)
	add_to_group(GROUP)
	dress(Lens.pace.look())
	camera.limit_left = int(-SKIRT)
	camera.limit_top = int(-SKIRT)
	camera.limit_right = int(size.x + SKIRT)
	camera.limit_bottom = int(size.y + SKIRT)
	add_child(camera)
	camera.make_current()
	# Đổi cỡ cửa sổ thì dựng lại khung ngay, kể cả lúc đang tạm dừng
	get_viewport().size_changed.connect(_process.bind(0.0))


## Khoác mức đồ họa lên biển. Mức nào cũng phải còn đủ loại đất, viền ô và chiều xoáy, vì đó là thứ để tính đường.
func dress(level: Dictionary) -> void:
	_dressed = level
	var was := _skin.shader
	_skin.shader = [FLOOR_LIGHT, FLOOR, FLOOR_RICH][level.floor]
	if _skin.shader != was:
		if level.floor == 0:
			_bake()
		else:
			_hang(_skin)
			_skin.set_shader_parameter("baked", null)
			if _baked != null:
				_baked.queue_free()
				_baked = null
	_skin.set_shader_parameter("dusty", 1.0 if level.water > 0 else 0.0)
	for i in _shafts.size():
		_shaft_rects[i].visible = level.water > 0
		_shafts[i].set_shader_parameter("rich", level.water > 1)
	if _snow != null:
		_snow.visible = level.water > 0
		(_snow.material as ShaderMaterial).set_shader_parameter("rich", level.water > 1)


func _hang(skin: ShaderMaterial, on: bool = true) -> void:
	for name_ in PAINTINGS:
		skin.set_shader_parameter(name_, load("res://art/zone_1/%s.webp" % name_) if on else null)


## Vẽ cả đáy biển đúng một lần vào một ảnh, rồi trả ba bức tranh lớn lại cho bộ nhớ của card.
func _bake() -> void:
	var size := Vector2(board.data.size[0], board.data.size[1])
	_baked = SubViewport.new()
	_baked.disable_3d = true
	_baked.size = Vector2i(size / BAKE_SHRINK)
	_baked.size_2d_override = Vector2i(size)
	_baked.size_2d_override_stretch = true
	_baked.render_target_update_mode = SubViewport.UPDATE_ONCE
	var rect := ColorRect.new()
	rect.size = size
	var skin := _skin.duplicate() as ShaderMaterial
	skin.shader = FLOOR_BAKE
	skin.set_shader_parameter("skirt", 0.0)
	skin.set_shader_parameter("baked", null)
	_hang(skin)
	rect.material = skin
	_baked.add_child(rect)
	add_child(_baked)
	_skin.set_shader_parameter("baked", _baked.get_texture())
	_hang(_skin, false)
	RenderingServer.frame_post_draw.connect(rect.queue_free, CONNECT_ONE_SHOT)


## Chỗ nước xoáy và các máng nước: ở đâu, chảy về đâu. Lấy từ bản đồ nên luôn đúng chiều với luật.
func _place_water() -> void:
	var streams: Array[Vector4] = []
	for id in board.areas:
		var at := board.position(id)
		var to := board.flows_to(id)
		if board.areas[id].terrain == "stream" and to != "":
			var way := (board.position(to) - at).normalized()
			streams.append(Vector4(at.x, at.y, way.x, way.y))
		elif board.areas[id].terrain == "whirl":
			_skin.set_shader_parameter("whirl", Vector4(at.x, at.y, float(board.areas[id].radius), 0.0))
	while streams.size() < 4:
		streams.append(Vector4(-9999.0, -9999.0, 1.0, 0.0))
	_skin.set_shader_parameter("streams", streams)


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
	_shaft_rects.append(rect)
	rect.visible = _dressed.water > 0
	skin.set_shader_parameter("rich", _dressed.water > 1)


## Lớp bụi gần mắt nhất, phủ kín khung hình.
func add_snow(parent: Node) -> void:
	_snow = ColorRect.new()
	_snow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := ShaderMaterial.new()
	skin.shader = SNOW
	skin.set_shader_parameter("dust_tex", preload("res://art/water/dust.png"))
	skin.set_shader_parameter("noise_tex", noise)
	skin.set_shader_parameter("rich", _dressed.water > 1)
	_snow.material = skin
	_snow.visible = _dressed.water > 0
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
	zoom = maxf(zoom, least_zoom())
	camera.zoom = Vector2(zoom, zoom)
	camera.position = fit(look)
	camera.force_update_scroll()
	_settle_camera()


## Đứng hẳn tại chỗ, không còn đà.
func _settle_camera() -> void:
	_aim = camera.position
	_aim_zoom = log(camera.zoom.x)
	_drifting = Vector2.ZERO
	_zooming = 0.0


## Lùi xa hơn mức này thì lộ ra ngoài mép bản đồ.
func least_zoom() -> float:
	var view := get_viewport_rect().size
	return maxf(Helm.WIDEST, maxf(view.x / float(board.data.size[0]), view.y / float(board.data.size[1])))


## Dời một chỗ nhìn vào vừa đủ để khung hình không ra ngoài bản đồ. close là độ phóng, bỏ trống là độ phóng đang nhắm tới.
func fit(at: Vector2, close: float = 0.0) -> Vector2:
	var k := close if close > 0.0 else zoom
	var half := get_viewport_rect().size * 0.5 / k
	var least := half - Vector2(lip.x, lip.y) / k
	var most := Vector2(board.data.size[0], board.data.size[1]) - half + Vector2(lip.z, lip.w) / k
	for axis in 2:
		at[axis] = clampf(at[axis], least[axis], most[axis]) if least[axis] < most[axis] else (least[axis] + most[axis]) * 0.5
	return at


func _move_camera(delta: float) -> void:
	zoom = maxf(zoom, least_zoom())
	if stiff:
		look = fit(look)
		camera.zoom = Vector2(zoom, zoom)
		camera.position = look
		_settle_camera()
		return
	# Phóng theo logarit: gần lại gấp đôi hay lùi ra gấp đôi thì mắt thấy nhanh như nhau
	var part := 1.0 - exp(-delta / SOFT_START)
	var goal := fit(look)
	_aim = _aim.lerp(goal, part)
	_aim_zoom = lerpf(_aim_zoom, log(zoom), part)
	var step := _spring(log(camera.zoom.x) - _aim_zoom, _zooming, delta)
	var across := _spring(camera.position.x - _aim.x, _drifting.x, delta)
	var down := _spring(camera.position.y - _aim.y, _drifting.y, delta)
	_zooming = step.y
	_drifting = Vector2(across.y, down.y)
	var close := exp(_aim_zoom + step.x)
	camera.zoom = Vector2(close, close)
	camera.position = fit(_aim + Vector2(across.x, down.x), close)
	if camera.position.distance_to(goal) < 0.4 and _drifting.length() < 4.0 and absf(close / zoom - 1.0) < 0.001:
		# Tới nơi rồi thì đứng hẳn, đừng nhích từng chút mãi
		camera.zoom = Vector2(zoom, zoom)
		camera.position = goal
		_settle_camera()


## Lò xo vừa đủ cứng để không nảy lại: x là còn cách đích bao nhiêu, y là vận tốc.
func _spring(gap: float, speed: float, delta: float) -> Vector2:
	var stiffness := 2.0 / glide
	var fade := exp(-stiffness * delta)
	var pull := (speed + stiffness * gap) * delta
	return Vector2((gap + pull) * fade, (speed - stiffness * pull) * fade)


func _process(delta: float) -> void:
	_clock += delta
	flowed += delta * (0.42 + 3.2 * rush)
	_move_camera(minf(delta, 0.1))
	shake = move_toward(shake, 0.0, delta * 1.2)
	camera.offset = Vector2(sin(_clock * 51.0), cos(_clock * 43.0)) * 15.0 * shake * shake * float(motion) + Vector2(0.0, _knocked)
	# Chữ, phao và chuột đều tính theo máy quay, nên phải thấy chỗ mới ngay trong hình này
	camera.force_update_scroll()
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
	_skin.set_shader_parameter("drift", flowed)
	_skin.set_shader_parameter("rush", rush)
	_skin.set_shader_parameter("ambient", ambient)
	_skin.set_shader_parameter("eye", camera.get_screen_center_position())
	if _snow != null:
		var view := view_size()
		var at := camera.get_screen_center_position()
		var skin: ShaderMaterial = _snow.material
		_snow.position = at - view * 0.5
		_snow.size = view
		skin.set_shader_parameter("camera_at", at)
		skin.set_shader_parameter("view_size", view)
		skin.set_shader_parameter("clock", _clock)
		skin.set_shader_parameter("push", flowed - _clock * 0.42)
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


## Một cú thúc: cả khung nảy một nhịp rồi lắng, không rung lật bật. Người gọi lo chuyện đã tắt Rung hay chưa.
func knock(hard: float) -> void:
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void: _knocked = hard * exp(-5.0 * t) * sin(t * 16.0), 0.0, 1.0, 1.0)
	tween.tween_callback(func() -> void: _knocked = 0.0)
