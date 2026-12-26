class_name ArenaView
extends Node2D
## Sân đánh nhau: ba nhóm quân đứng theo đội hình bên trái, Kẻ Nuốt bên phải, dòng nước và chỗ sắp trúng đòn.
##
## Chỉ diễn lại những gì luật trận báo về, không tự tính gì.

## Đòn vừa chạm vào, lúc này mới nên đổi số và chữ trên màn hình.
signal landed

const NOISE := preload("res://art/water/noise.png")
const HALO := preload("res://art/water/halo.png")
const PUFF := preload("res://art/water/puff.png")
const MIDDLE := Vector2(2560.0, 1370.0)
const ZOOM := 0.55
const STREAKS := 46
## Lúc xếp quân cả sân nhấc lên chừng này, chừa đáy màn hình cho bảng chỉ số.
const LIFT := 108.0

var formations := Formations.new()
## Hình đội hình đang đứng, tên trong data/formations.json.
var shape: String = Formations.DEFAULT
var boss := BossView.new()
var rows: Array[CellGroupView] = []
var sound := SoundBoard.new()
## Hàng nào sắp trúng, và bằng đòn gì. Rỗng là không báo.
var threatened: Array[int] = []
var move: String = ""
## 1 nước đẩy về phía địch, -1 đẩy ngược lại, 0 đứng yên.
var water: int = 0
var motion: bool = true
var choosing: bool = false
var dark: float = 1.0
## Hàng đang rê chuột vào lúc xếp đội, -1 là không.
var picked: int = -1
## Những hàng được chọn một, viền vàng chờ bấm.
var offered: Array[int] = []
var _lights := Node2D.new()
var _motes: Array[Dictionary] = []
var _ring: float = 0.0
var _ring_at: Vector2
## Màn trắng lóe lên lúc hóa hình, phủ trên tấm kính.
var glare := ColorRect.new()
var _sea := SeaView.new()
var _marks := Node2D.new()
var grade: ShaderMaterial
var _clock: float = 0.0
var _warn: float = 0.0
var _push: float = 0.0
var _carried: float = 0.0
var _streaks: Array[Vector3] = []
## Khoảng cách giữa hai con trong từng hàng. Hàng đông thì đứng sát hơn, để khung vẫn vừa.
var _gaps: Array[float] = []
var _door: DoorView


func _ready() -> void:
	add_child(_sea)
	_sea.setup(Board.new())
	_sea.look = MIDDLE + Vector2(0.0, 95.0)
	_sea.zoom = ZOOM
	_sea.ambient = 0.62
	_sea.snap_camera()
	add_child(_marks)
	_marks.draw.connect(_draw_marks)
	boss.place(MIDDLE, NOISE)
	add_child(boss)
	add_child(_lights)
	_lights.z_index = 4
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lights.material = add
	_lights.draw.connect(_draw_lights)
	add_child(sound)
	var near := Node2D.new()
	near.z_index = 5
	add_child(near)
	_sea.add_snow(near)
	glare.color = Color(1.0, 0.90, 0.68, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in STREAKS:
		_streaks.append(Vector3(rng.randf_range(-1300.0, 1300.0), rng.randf_range(-560.0, 620.0), rng.randf_range(0.6, 1.4)))


## Dựng lại ba nhóm quân, mỗi nhóm một chỗ trong đội hình. lineages là phái, bodies là thân của từng nhóm.
func line_up(bodies: Array[String], lineages: Array[String], sizes: Array[int]) -> void:
	for flock in rows:
		flock.queue_free()
	rows.clear()
	_gaps.clear()
	for i in lineages.size():
		var flock := CellGroupView.new()
		add_child(flock)
		move_child(flock, boss.get_index())
		var size := sizes[i]
		flock.setup(spot(i), NOISE, size, i + 1)
		rows.append(flock)
		_gaps.append(0.0)
		_stand(i)
		for j in size:
			flock.cells[j].at = spot(i) + flock.rank_way * (j - (size - 1) * 0.5) * _gaps[i]
			flock.cells[j].body = 1.0
			flock.cells[j].kin = 1.0
		flock.body = bodies[i]
		flock.kin = lineages[i]


## Chỗ đứng của nhóm thứ mấy trong đội hình.
func spot(row: int) -> Vector2:
	var at: Array = formations.shapes[shape].spots[row]
	# Lúc xếp quân thì dời lên cho bảng chỉ số, và sang phải để hàng sau cùng khỏi chui dưới kho đội hình
	return MIDDLE + Vector2(at[0], at[1]) + (Vector2(95.0, -LIFT) if choosing else Vector2.ZERO)


## Đứng theo hướng nào và cách nhau bao xa ở chỗ đó.
func _stand(row: int) -> void:
	var lean: Array = formations.shapes[shape].lean[row]
	var size := rows[row].cells.size()
	_gaps[row] = float(formations.shapes[shape].gap) * minf(1.0, 3.0 / maxf(size - 1, 1.0))
	rows[row].rank_gap = _gaps[row]
	rows[row].rank_way = Vector2(lean[0], lean[1]).normalized()


## Cả đàn bơi vào đội hình mới.
func reshape(to: String) -> void:
	shape = to
	sound.play("move", 0.7, 1.15)
	for i in rows.size():
		_stand(i)
		_send(i, spot(i), 0.7)


## Hai nhóm đổi chỗ cho nhau.
func trade(a: int, b: int) -> void:
	var kept := rows[a]
	rows[a] = rows[b]
	rows[b] = kept
	reshape(shape)


## Kẻ Nuốt vào dáng của đòn sắp ra, những hàng sắp trúng đỏ lên.
func warn(state_move: String, targets: Array[int], flow: int) -> Signal:
	move = state_move
	threatened = targets
	water = flow
	# Mỗi đòn một tiếng: hút nước, quật, và im bặt trước cú lao
	match move:
		"gulp": sound.play("current", 0.7, 0.62)
		"sweep": sound.play("giant", 0.5, 1.35)
		"lunge": sound.play("scent", 0.8, 0.5)
	return boss.pose(move, 0.75, 1.0 if move == "gulp" else (0.18 if move == "lunge" else 0.0))


## Diễn một nhịp: nhóm được gọi (caller) xông lên trước, cả đàn theo sau, rồi đòn rơi xuống.
func act(order: String, report: Dictionary, caller: int = -1) -> void:
	var blocked: bool = report.countered
	threatened = []
	if order != Battle.NONE:
		for flock in rows:
			flock.answer()
			flock.flare = 1.0 if report.fired else 0.0
		_lead_call(order)
	match order:
		Battle.NONE:
			# Không kịp ra lệnh thì cả đàn khựng lại, co rúm
			_brace(1.0)
		Battle.PRESS:
			_shift(Vector2(70.0, 0.0), 0.35)
			_call_out(caller, Vector2(230.0, 0.0), 0.35)
			sound.play("move", 0.9, 1.0)
		Battle.HOLD:
			_brace(1.0)
			_call_out(caller, Vector2(130.0, 0.0), 0.3)
			sound.play("wait", 0.9)
		Battle.FLANK:
			for i in rows.size():
				var side := -1.0 if spot(i).y < MIDDLE.y or (spot(i).y == MIDDLE.y and i % 2 == 0) else 1.0
				_send(i, spot(i) + (Vector2(210.0, 285.0 * side) if i == caller or caller < 0 else Vector2(40.0, 190.0 * side)), 0.4)
				rows[i].rank_gap = _gaps[i] * 0.45
			sound.play("move", 1.0, 1.3)
	await _wait(0.40)
	if blocked and move == "gulp":
		await boss.pose("choked", 0.30, 0.35)
	else:
		await boss.pose(move + "_hit", 0.34, {"gulp": 1.0, "lunge": 0.55}.get(move, 0.0))
	_fall(report)
	landed.emit()
	if not blocked:
		_sea.shake = 0.9 if motion else 0.0
		sound.play("bite", 0.9, 0.7)
	if report.hurt > 0.0:
		boss.flash = clampf(report.hurt * 5.0, 0.35, 1.0) * (1.0 if motion else 0.25)
		_burst(boss.body.point_at(0.09), Water.PALE, 6)
		sound.play("eat_2", 0.5, 0.6)
	await _wait(0.45)
	_brace(0.0)
	for i in rows.size():
		rows[i].flare = 0.0
		_stand(i)
		_send(i, spot(i), 0.7)
	await boss.pose("rest", 0.6)


## Mỗi lệnh có một phái xướng lên trước: Dồn là phái của Trườn, Giữ là phái của Vòm, Vòng sườn là Mũi Lao.
func _lead_call(order: String) -> void:
	for kin: String in sound.music.rules.orders.get(order, []):
		if rows.any(func(flock: CellGroupView) -> bool: return flock.kin == kin and not flock.cells.is_empty()):
			sound.music.call_kin(kin)


## Những con ngã ở từng hàng. Bị nuốt thì bay vào miệng, trúng đòn thì tan ra thành máu.
func _fall(report: Dictionary) -> void:
	var eaten: int = report.swallowed
	for i in rows.size():
		var gone := mini(int(report.lost[i]), rows[i].cells.size())
		var inside := mini(eaten, gone)
		eaten -= inside
		if inside > 0:
			rows[i].lose(inside, false, boss.mouth())
		for at in rows[i].lose(gone - inside):
			_burst(at, Water.RED, 5)


## Số con trên màn hình phải khớp với luật. Hồi Máu có thể làm một con gượng dậy.
func match_counts(counts: Array[int]) -> void:
	for i in rows.size():
		while rows[i].cells.size() < counts[i]:
			rows[i].join(spot(i))
		if rows[i].cells.size() > counts[i]:
			rows[i].lose(rows[i].cells.size() - counts[i])


func die(freed: int) -> void:
	sound.play("giant", 1.0, 0.7)
	boss.flash = 1.0 if motion else 0.25
	await boss.pose("choked", 0.4, 1.0)
	for i in freed:
		var row := i % rows.size()
		rows[row].join(boss.mouth())
		sound.play("reborn", 0.5, 1.0 + 0.1 * i)
		await _wait(0.22)
	_shed_lights()
	boss.pose("dead", 3.2, 0.25)
	create_tween().tween_property(boss, "modulate:a", 0.0, 3.4)
	await _wait(1.6)
	sound.play("nest", 1.0)


## Đèn trên mình Kẻ Nuốt rời ra, trôi lơ lửng giữa sân.
func _shed_lights() -> void:
	for i in 42:
		var from := boss.body.point_at(0.06 + 0.5 * fposmod(i * 0.618, 1.0)) + Vector2.from_angle(i * 2.4) * 90.0
		_motes.append({"at": from, "to": MIDDLE + Vector2.from_angle(i * 2.399) * Vector2(420.0, 300.0) * sqrt(i / 42.0) + Vector2(260.0, 0.0), "pull": 0.9, "wait": 0.0})


## Khoảnh khắc lớn nhất của bản này: mọi thứ tối và lặng đi, đèn dồn vào một con, rồi nó xòe ra dáng mới.
func rise(row: int) -> void:
	offered = []
	picked = -1
	var flock := rows[row]
	var hero: Dictionary = flock.cells[0]
	sound.layer("deep", 0.15)
	sound.play("wait", 0.8, 0.6)
	create_tween().tween_property(_sea, "ambient", 0.16, 1.2)
	for i in rows.size():
		if i != row:
			create_tween().tween_property(rows[i], "modulate:a", 0.28, 1.2)
	_sea.look = hero.at + Vector2(0.0, 60.0)
	_sea.zoom = 1.05
	await _wait(1.0)
	for i in _motes.size():
		_motes[i].hero = hero
		_motes[i].wait = i * 0.045
		_motes[i].pull = 3.2
	for i in 9:
		sound.play("eat_%d" % (i % 3 + 1), 0.35 + 0.05 * i, 0.8 + 0.09 * i)
		hero.pulse = 1.0
		await _wait(0.27)
	_motes.clear()
	flock.fear = 1.0
	sound.layer("deep", 0.0)
	await _wait(0.45)
	flock.fear = 0.0
	sound.play("reborn", 1.0, 0.8)
	sound.play("giant", 1.0, 1.6)
	sound.play("nest", 1.0)
	sound.layer("deep", 0.6)
	sound.layer("sky", 0.7)
	_ring_at = hero.at
	flock.flare = 1.0
	hero.pulse = 1.0
	if motion:
		_sea.shake = 1.0
		glare.color.a = 0.80
	create_tween().tween_property(glare, "color:a", 0.0, 0.9)
	create_tween().tween_property(self, "_ring", 1.0, 1.8).from(0.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	create_tween().tween_property(flock, "risen", 1.0, 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	create_tween().tween_property(flock, "flare", 0.0, 3.0)
	create_tween().tween_property(_sea, "ambient", 0.62, 3.0)
	for flock_ in rows:
		create_tween().tween_property(flock_, "modulate:a", 1.0, 2.5)
	await _wait(3.6)


func look_back() -> void:
	_sea.look = MIDDLE + Vector2(0.0, 95.0)
	_sea.zoom = ZOOM


## Qua Cửa Vực. Cả đàn bơi dọc hàng vỏ trống, tới chỗ thứ bảy thì dừng lại. hero là hàng dẫn đầu.
func enter_door(hero: int) -> void:
	await create_tween().tween_property(self, "dark", 1.0, 1.1).finished
	boss.visible = false
	_push = 0.0
	water = 0
	_door = DoorView.new()
	_door.position = MIDDLE + Vector2(0.0, -170.0)
	add_child(_door)
	move_child(_door, rows[0].get_index())
	_door.setup(NOISE)
	_door.modulate = Color(1.9, 1.9, 1.9)
	_sea.ambient = 0.20
	_sea.look = MIDDLE + Vector2(0.0, 40.0)
	_sea.zoom = 0.60
	_sea.snap_camera()
	var from := _door.position + Vector2(-1500.0, 300.0)
	for i in rows.size():
		rows[i].rank_gap = 0.0
		rows[i].center = from - Vector2(260.0 * _after(i, hero), 0.0)
		for cell in rows[i].cells:
			cell.at = rows[i].center
	sound.layer("sky", 0.0)
	sound.layer("deep", 0.8)
	create_tween().tween_property(self, "dark", 0.0, 1.6)


## Bơi tới trước chiếc vỏ thứ index. Trả về lúc tới nơi.
func swim_to_husk(index: int, hero: int, seconds: float) -> void:
	var goal := _door.position + _door.slot(index) + Vector2(0.0, 300.0)
	for i in rows.size():
		_send(i, goal - Vector2(280.0 * _after(i, hero), -40.0 * _after(i, hero)), seconds)
	sound.play("move", 0.6, 0.8)
	await _wait(seconds)


## Hàng vỏ dạt lên mép trên, cả đàn dồn xuống dưới chỗ trống, nhường giữa màn cho câu hỏi.
func leave_room(hero: int) -> void:
	_sea.look += Vector2(0.0, 270.0)
	for i in rows.size():
		_send(i, _door.position + _door.slot(DoorView.COUNT - 1) + Vector2(-20.0, 330.0 + 270.0 * _after(i, hero)), 1.8)


## Hàng dẫn đầu đi trước, hai hàng kia nối theo sau.
func _after(row: int, hero: int) -> int:
	return posmod(row - hero, rows.size())


func _draw_lights() -> void:
	for mote in _motes:
		var size := 46.0 + 14.0 * sin(_clock * 4.0 + (mote.to as Vector2).x)
		_lights.draw_texture_rect(HALO, Rect2(mote.at - Vector2(size, size) * 0.5, Vector2(size, size)), false, Color(1.0, 0.86, 0.60, 0.95))
		_lights.draw_circle(mote.at, 6.0, Color(1.0, 0.95, 0.82), true, -1.0, true)
	if _ring > 0.0 and _ring < 1.0:
		for i in 4:
			_lights.draw_arc(_ring_at, 1100.0 * _ring - 34.0 * i, 0.0, TAU, 96, Color(Water.GOLD, (0.75 - 0.17 * i) * (1.0 - _ring)), 16.0 - 3.0 * i, true)


func _move_lights(delta: float) -> void:
	for mote in _motes:
		mote.wait -= delta
		if mote.wait > 0.0:
			continue
		var goal: Vector2 = mote.hero.at if mote.has("hero") else mote.to + Vector2(sin(_clock + mote.to.y), cos(_clock * 0.8 + mote.to.x)) * 22.0
		mote.at = (mote.at as Vector2).lerp(goal, 1.0 - exp(-float(mote.pull) * delta))
	_lights.queue_redraw()


func flee() -> void:
	for i in rows.size():
		_send(i, spot(i) + Vector2(-1300.0, 160.0 * (i - 1)), 1.8)
	await _wait(1.5)


## Nhóm được gọi thì đi xa hơn hẳn hai nhóm kia, để thấy đúng nhóm mình vừa bấm.
func _call_out(caller: int, by: Vector2, seconds: float) -> void:
	if caller >= 0:
		_send(caller, spot(caller) + by, seconds)
		rows[caller].flare = maxf(rows[caller].flare, 0.6)


func _shift(by: Vector2, seconds: float) -> void:
	for i in rows.size():
		_send(i, spot(i) + by, seconds)


func _send(row: int, to: Vector2, seconds: float) -> void:
	rows[row].travel(PackedVector2Array([rows[row].center, to]), seconds)


func _brace(much: float) -> void:
	for flock in rows:
		create_tween().tween_property(flock, "fear", much, 0.25)


func _burst(at: Vector2, tint: Color, count: int) -> void:
	for i in count:
		var puff := Sprite2D.new()
		puff.texture = PUFF
		puff.position = at + Vector2.from_angle(i * 2.4) * 22.0
		puff.modulate = Color(tint, 0.55)
		puff.scale = Vector2.ONE * 0.25
		puff.rotation = i * 1.3
		puff.z_index = 3
		add_child(puff)
		var tween := create_tween().set_parallel()
		tween.tween_property(puff, "position", puff.position + Vector2.from_angle(i * 2.4) * 95.0 + Vector2(70.0 * water, 0.0), 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(puff, "scale", Vector2.ONE * 0.9, 1.5)
		tween.tween_property(puff, "modulate:a", 0.0, 1.5)
		tween.chain().tween_callback(puff.queue_free)


## Hàng nằm dưới một điểm trên màn hình, -1 là không trúng hàng nào.
func row_at(screen: Vector2) -> int:
	var at := get_canvas_transform().affine_inverse() * screen
	for i in rows.size():
		var off := (at - spot(i)).abs()
		var half := _half(i)
		if off.x < half.x + 15.0 and off.y < half.y + 60.0:
			return i
	return -1


## Nửa bề rộng và bề cao của chỗ một nhóm đang đứng.
func _half(row: int) -> Vector2:
	return Vector2(112.0, 100.0) + rows[row].rank_way.abs() * float(formations.shapes[shape].gap) * 1.45


## Nhóm đang vòng sườn hay đang xông lên thì chưa ghi tên.
func in_place(row: int) -> bool:
	return rows[row].center.distance_to(spot(row)) < 170.0


## Lúc xếp quân thì lùi ra và đưa sân lên cao, chừa đáy màn hình cho bảng chỉ số.
func step_back(on: bool) -> void:
	choosing = on
	_sea.zoom = 0.46 if on else ZOOM
	boss.position.y = -LIFT if on else 0.0
	for i in rows.size():
		_send(i, spot(i), 0.7)


## Chỗ đặt tên một hàng, tính trên màn hình.
func label_at(row: int) -> Vector2:
	# Nhóm đứng thấp thì tên để phía trên, khỏi đè lên lời dẫn. Lúc chọn đội hình lời dẫn dài hơn nên nhóm xếp dọc cũng vậy
	var low := spot(row).y > MIDDLE.y + 100.0 or choosing
	var at := get_canvas_transform() * (spot(row) + Vector2(0.0, -_half(row).y - (104.0 if choosing else 60.0) if low else _half(row).y + 34.0))
	# Khỏi chui vào dòng tên đội hình ở trên cùng
	return Vector2(at.x, maxf(at.y, 84.0)) if choosing else at


func _process(delta: float) -> void:
	_clock += delta
	_sea.motion = motion
	_warn = lerpf(_warn, float(not threatened.is_empty()), 1.0 - exp(-6.0 * delta))
	_push = lerpf(_push, float(water), 1.0 - exp(-3.0 * delta))
	_carried += _push * delta * 520.0
	grade.set_shader_parameter("clock", _clock)
	grade.set_shader_parameter("dark", dark)
	grade.set_shader_parameter("hurt", Vector3.ZERO)
	for i in rows.size():
		_sea.lamp("row_%d" % i, rows[i].center, 560.0, 0.36 if not rows[i].cells.is_empty() else 0.0, Water.GOLD)
	if _door != null:
		_door.lights.assign(rows.filter(func(flock: CellGroupView) -> bool: return not flock.cells.is_empty()).map(func(flock: CellGroupView) -> Vector2: return flock.center))
	_sea.lamp("boss", boss.body.point_at(0.12), 900.0, 0.55 * float(boss.visible), Water.PALE)
	_sea.lamp("boss_tail", boss.body.point_at(0.85), 520.0, 0.35 * float(boss.visible), Water.PALE)
	sound.layer("danger", 0.6 * _warn)
	_move_lights(delta)
	_marks.queue_redraw()


func _draw_marks() -> void:
	# Dòng nước: những vệt nhạt trôi theo một chiều. Nước đứng thì chỉ còn đốm nhỏ
	for streak in _streaks:
		var x := fposmod(streak.x + 1300.0 + _carried * streak.z, 2600.0) - 1300.0
		var at := MIDDLE + Vector2(x, streak.y + 12.0 * sin(_clock * 0.8 + streak.x))
		var long := 10.0 + 150.0 * absf(_push) * streak.z
		var fade := smoothstep(1300.0, 1000.0, absf(x))
		_marks.draw_line(at, at - Vector2(long * signf(_push), 0.0), Color(0.62, 0.90, 0.96, (0.12 + 0.16 * absf(_push)) * fade), 4.0, true)
	for row in offered:
		_frame(row, Water.GOLD, (1.0 if row == picked else 0.45) * (0.75 + 0.25 * sin(_clock * 3.0)))
	if picked >= 0 and offered.is_empty():
		_frame(picked, Water.GOLD, 0.8)
	if _warn < 0.02 or threatened.is_empty():
		return
	var beat := 0.62 + 0.38 * sin(_clock * 5.0)
	for row in threatened:
		_frame(row, Water.RED, _warn * beat)
	match move:
		"gulp": _draw_suction(beat)
		"sweep": _draw_arc(beat)
		"lunge": _draw_aim(beat)


## Khung quanh một nhóm, có góc vuông để người mù màu cũng nhận ra.
func _frame(row: int, tint: Color, power: float) -> void:
	var half := _half(row)
	var at := spot(row)
	_marks.draw_rect(Rect2(at - half, half * 2.0), Color(tint, 0.10 * power))
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var point := at + half * corner
		_marks.draw_line(point, point - Vector2(56.0 * corner.x, 0.0), Color(tint, power), 9.0, true)
		_marks.draw_line(point, point - Vector2(0.0, 56.0 * corner.y), Color(tint, power), 9.0, true)


## Nước bị hút từ nhóm đứng đầu vào miệng.
func _draw_suction(beat: float) -> void:
	var to := boss.mouth()
	for i in 14:
		var row := threatened[i % threatened.size()]
		var from := spot(row) + rows[row].rank_way * (i - 6.5) * 46.0 + Vector2(50.0, 0.0)
		var t := fposmod(_clock * 0.9 + i * 0.37, 1.0)
		var a := from.lerp(to, t * t)
		var b := from.lerp(to, minf(1.0, (t + 0.14) * (t + 0.14)))
		_marks.draw_line(a, b, Color(Water.RED.lightened(0.3), 0.75 * _warn * beat * sin(t * PI)), 7.0, true)


## Vệt cong từ chót đuôi quét xuống qua cả đàn.
func _draw_arc(beat: float) -> void:
	for lane in 3:
		var points := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			points.append(MIDDLE + Vector2(lerpf(60.0, -840.0, t) + 190.0 * sin(t * PI) - 60.0 * lane, lerpf(-150.0, 250.0, t) + 70.0 * lane))
		_marks.draw_polyline(points, Color(Water.RED, (0.50 - 0.12 * lane) * _warn * beat), 12.0, true)
		_arrow(points[24], points[24] - points[21], 34.0, Color(Water.RED, (0.8 - 0.2 * lane) * _warn * beat))


## Đường thẳng từ mõm nó tới những nhóm đứng cuối.
func _draw_aim(beat: float) -> void:
	for row in threatened:
		_draw_line_to(spot(row) + Vector2(150.0, 0.0), beat)


func _draw_line_to(to: Vector2, beat: float) -> void:
	var from := boss.mouth()
	var way := to - from
	for i in 16:
		var t := fposmod(i / 16.0 + _clock * 0.35, 1.0)
		_marks.draw_line(from + way * t, from + way * minf(1.0, t + 0.035), Color(Water.RED, 0.9 * _warn * beat), 12.0, true)
	_arrow(to, way, 52.0, Color(Water.RED, 0.95 * _warn))


func _arrow(at: Vector2, way: Vector2, size: float, tint: Color) -> void:
	var on := way.normalized()
	_marks.draw_colored_polygon(PackedVector2Array([at + on * size * 0.4, at - on * size * 0.7 + on.orthogonal() * size * 0.6, at - on * size * 0.7 - on.orthogonal() * size * 0.6]), tint)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout
