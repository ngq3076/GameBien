class_name PointsScreen
extends CanvasLayer
## Màn Mang theo gì: chia điểm một lần cho cả ba chuyến nuôi. Đã chia sẵn, bấm một cái là đi được.

signal done(gifts: Dictionary)

var total: int = 0
var gifts: Dictionary = {}
## Nút lên đường.
var go: Button
var _trips: Trips
var _counts: Dictionary[String, Label] = {}
var _more: Dictionary[String, Button] = {}
var _less: Dictionary[String, Button] = {}
## Ba chuyến lên đường với mấy con.
var _starts: Array[Pips] = []
var _left: Label
var _age: float = 0.0


func setup(trips: Trips, roster: Roster) -> void:
	layer = 66
	_trips = trips
	total = trips.points(roster)
	gifts = trips.split(total)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	box.add_child(Buttons.words(Words.of("points", "title"), 34, TripPanel.BRIGHT, true))
	box.add_child(Buttons.words(Words.fill(Words.of("points", "why"), {"n": roster.flock, "points": total}), 18, Color(0.80, 0.90, 0.92), true))
	for key: String in gifts:
		box.add_child(_row(key))
	_left = Buttons.words("", 18, Water.GOLD, true)
	box.add_child(_left)
	go = Buttons.make_main("")
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(_finish)
	box.add_child(go)
	Buttons.shield(self)
	_refresh()


## Bấm hai lần lúc máy khựng thì cả hai cú tới cùng một lúc, nên khóa nút trước rồi mới báo.
func _finish() -> void:
	if go.disabled:
		return
	go.disabled = true
	done.emit(gifts)


func _row(key: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Buttons.sheet(Color(0.45, 0.65, 0.68, 0.30), 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	card.add_child(row)
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = 640.0
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_theme_constant_override("separation", 6)
	words.add_child(Buttons.words(Words.of("points", key), 22, TripPanel.BRIGHT))
	words.add_child(Buttons.words(Words.of("points", key + "_does"), 17, Color(0.72, 0.86, 0.88)))
	if key == "brood":
		words.add_child(_three_starts())
	row.add_child(words)
	_less[key] = Buttons.make("−", Vector2(52.0, 52.0), 24)
	_less[key].pressed.connect(change.bind(key, -1))
	row.add_child(_less[key])
	_counts[key] = Buttons.words("0", 26, Water.GOLD, true)
	_counts[key].custom_minimum_size.x = 40.0
	_counts[key].size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_counts[key])
	_more[key] = Buttons.make("+", Vector2(52.0, 52.0), 24)
	_more[key].pressed.connect(change.bind(key, 1))
	row.add_child(_more[key])
	for button: Button in [_less[key], _more[key]]:
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return card


## Ba hình con nhỏ cho ba chuyến, để thấy điểm Sinh sản rơi vào chuyến nào.
func _three_starts() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 26)
	for body in Trips.ORDER:
		var one := HBoxContainer.new()
		one.add_theme_constant_override("separation", 8)
		one.add_child(Buttons.words(Words.fill(Words.of("points", "brood_trip"), {"n": Trips.number(body)}), 15, TripPanel.DIM))
		var pips := Pips.new()
		_starts.append(pips)
		one.add_child(pips)
		row.add_child(one)
	return row


func left() -> int:
	return total - gifts.values().reduce(func(sum: int, one: int) -> int: return sum + one, 0)


func change(key: String, by: int) -> void:
	if gifts[key] + by < 0 or by > left():
		return
	gifts[key] += by
	_refresh()


func _refresh() -> void:
	_left.text = Words.fill(Words.of("points", "left"), {"n": left()}) if left() > 0 else Words.of("points", "left_none")
	go.text = Words.of("points", "go" if left() == 0 else "go_early")
	for key in _counts:
		_counts[key].text = str(gifts[key])
		_less[key].disabled = gifts[key] == 0
		_more[key].disabled = left() == 0
	var bag := Roster.new()
	bag.brood = gifts.brood
	for i in _starts.size():
		var many := _trips.size_for(bag, Trips.ORDER[i])
		_starts[i].show_count(many, many)


func _process(delta: float) -> void:
	_age += delta


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and _age > Buttons.SHIELD_TIME:
		get_viewport().set_input_as_handled()
		_finish()


func _exit_tree() -> void:
	Tidy.sweep(self)
