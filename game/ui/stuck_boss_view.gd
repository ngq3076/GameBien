class_name StuckBossView
extends BossView
## Kẻ Nuốt ở Cửa Vực (D-093): chui từ đáy hố lên, thân trước vắt qua miệng hố, bụng phình mắc lại, giãy ba lần rồi nằm chắn.
##
## Cả thân nằm trên một đường qua miệng hố. Cảnh diễn chỉ đẩy đường đó ra vào bằng mấy con số dưới đây, nên không có dáng nào
## bị nhảy. Miệng hố, đá và bụi nằm ở RimView, một lớp riêng dưới thân.

## Thân dài bao nhiêu trên bản đồ, và đầu ngóc về phía nào.
const WHOLE := 2300.0
const WAY := Vector2(-0.999, 0.045)
## Lúc đã mắc kẹt hẳn. Cảnh diễn kết ở đây, mở lại ván cũng vào thẳng đây.
const STUCK := {"out": 780.0, "twist": 0.03}
## Chót mõm đã ra khỏi tâm hố bao xa.
var out: float = 0.0
## 0 là còn dưới đáy tối, 1 là đã lên ngang mặt đáy biển.
var lift: float = 0.0
## Hai vây trước xòe ra tới đâu.
var spread: float = 0.0
## Đầu ngoẹo sang bên nào, và cả thân đang giãy mạnh cỡ nào.
var twist: float = 0.0
var wriggle: float = 0.0
var rim := RimView.new()
var suck := SuckView.new()
## Đang diễn cảnh hù dọa.
var scaring: bool = false


func place(middle: Vector2, noise: Texture2D) -> void:
	super(middle, noise)
	body.hidden_until = 0.0
	shape = plug
	fins.resize(1)
	rim.setup(middle)
	suck.z_index = 1
	suck.way = WAY
	add_child(suck)
	# Chưa vào dáng thì chưa vẽ
	_pose()
	visible = false


static func plug(u: float) -> float:
	# Bụng phình bằng đúng miệng hố, đó là chỗ mắc
	return _profile(minf(u, 0.225)) + 0.36 * smoothstep(0.225, 0.315, u)


## Vào thẳng dáng đã kẹt.
func settle() -> void:
	out = STUCK.out
	lift = 1.0
	spread = 1.0
	twist = STUCK.twist
	rim.crack = 1.0
	_pose()


## Điểm trên thân cách miệng hố một quãng s, âm là còn dưới hố.
func _spot(s: float) -> Vector2:
	var way := WAY.rotated(twist * clampf(s / 500.0, 0.0, 1.0))
	var side := way.orthogonal()
	var sag := -46.0 * sin(clampf(s / 820.0, -1.0, 1.0) * PI * 0.9)
	sag += wriggle * 34.0 * sin(s / 150.0 - _clock * 9.0) * clampf(s / 300.0, 0.0, 1.0)
	return way * s + side * sag


func _pose() -> void:
	for i in _points.size():
		_points[i] = _spot(out - WHOLE * i / (_points.size() - 1.0))


func _process(delta: float) -> void:
	_pose()
	fins[0] = Vector3(0.232, 500.0 * spread + 30.0, 230.0 * (0.4 + 0.6 * spread))
	body.travelled = (out + 350.0) / WHOLE * LENGTH
	rim.body = body
	rim.wide = plug
	rim.pushed = out
	super(delta)
	suck.position = body.point_at(0.012)
	var big := lerpf(0.52, 1.0, lift)
	# Còn dưới đáy thì nhỏ, tối và mờ, lên tới nơi mới rõ
	scale = Vector2(big, big)
	position = _middle * (1.0 - big)
	var lit := smoothstep(0.0, 1.0, lift)
	modulate = Color(modulate.r * lerpf(0.16, 1.0, lit), modulate.g * lerpf(0.22, 1.0, lit), modulate.b * lerpf(0.30, 1.0, lit), smoothstep(0.0, 0.18, lift))


func _to(what: Dictionary, seconds: float, how := Tween.TRANS_SINE, ease_ := Tween.EASE_IN_OUT) -> Signal:
	var tween := create_tween().set_parallel()
	for key: String in what:
		tween.tween_property(self, key, what[key], seconds).set_trans(how).set_ease(ease_)
	return tween.finished


## Diễn cả cảnh. knock được gọi đúng lúc có cú va, kèm sức của cú đó.
func rise(knock: Callable) -> void:
	rim.dust(Vector2.ZERO, 5, 0.6)
	await _to({"lift": 0.42, "out": 190.0}, 1.5)
	await _to({"lift": 1.0, "out": 560.0}, 0.85, Tween.TRANS_QUAD, Tween.EASE_IN)
	# Hai vây đập lên miệng hố
	knock.call(20.0)
	rim.hit(0.35)
	_to({"spread": 1.0}, 0.4, Tween.TRANS_BACK, Tween.EASE_OUT)
	await _to({"out": 505.0}, 0.45, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await _to({"out": 490.0}, 0.3)
	await _to({"out": 800.0, "twist": 0.10}, 0.75, Tween.TRANS_QUAD, Tween.EASE_IN)
	# Bụng mắc vào miệng hố
	knock.call(26.0)
	rim.hit(0.7)
	await _to({"out": 735.0}, 0.35, Tween.TRANS_QUAD, Tween.EASE_OUT)
	create_tween().tween_property(self, "wriggle", 1.0, 0.3)
	await _to({"out": 810.0, "twist": -0.13}, 0.50)
	knock.call(12.0)
	rim.hit(0.85)
	await _to({"out": 750.0, "twist": 0.11}, 0.50)
	await _to({"out": 820.0, "twist": -0.08}, 0.45)
	knock.call(14.0)
	rim.hit(1.0)
	create_tween().tween_property(self, "wriggle", 0.0, 0.5)
	await _to({"gape": 1.0, "out": 800.0, "twist": 0.0}, 0.45, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await get_tree().create_timer(0.75, false).timeout
	await _to({"gape": 0.0, "out": STUCK.out, "twist": STUCK.twist}, 0.9)
	rim.dust(_spot(out - 200.0), 5, 0.5)


## Hù dọa (D-099): có nhóm tới ô sát cửa thì há miệng hút nước, giãy một chặp rồi nằm im chờ. Chỉ là cảnh, không đổi luật.
func menace(knock: Callable) -> void:
	if scaring:
		return
	scaring = true
	create_tween().tween_property(suck, "pull", 1.0, 0.5)
	await _to({"gape": 1.0, "out": STUCK.out + 40.0, "twist": 0.0}, 0.55, Tween.TRANS_BACK, Tween.EASE_OUT)
	await _to({"twist": -0.06}, 0.6)
	await _to({"twist": 0.05}, 0.6)
	create_tween().tween_property(suck, "pull", 0.0, 0.5)
	create_tween().tween_property(self, "wriggle", 1.0, 0.2)
	await _to({"gape": 0.35, "out": STUCK.out - 45.0, "twist": 0.12}, 0.4)
	await _to({"gape": 0.8, "out": STUCK.out + 50.0, "twist": -0.12}, 0.42)
	knock.call(10.0)
	rim.hit(1.0)
	await _to({"gape": 0.2, "out": STUCK.out - 25.0, "twist": 0.08}, 0.42)
	create_tween().tween_property(self, "wriggle", 0.0, 0.6)
	await _to({"gape": 0.0, "out": STUCK.out, "twist": STUCK.twist}, 1.0)
	scaring = false
