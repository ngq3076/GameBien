class_name CheerCard
extends CanvasLayer
## Thẻ mừng: vừa mọc thân, vừa lên phái, hay cả nhóm vừa về tới tổ. Có thẻ thì mọi giọng khác im.

## key là lựa chọn được bấm, rỗng là bấm để đi tiếp hoặc thẻ tự cất.
signal closed(key: String)

## Bao lâu thì thẻ tự cất, 0 là đợi bấm.
var stay: float = 0.0
var picture: Portrait
var _choices: Dictionary = {}
var _done: bool = false
var _age: float = 0.0
var _box := VBoxContainer.new()


## choices là {tên lựa chọn: chữ trên nút}. Nút đầu là nút chính. Không có lựa chọn nào thì bấm đâu cũng đi tiếp.
func setup(of: Portrait, title: String, line: String, choices: Dictionary = {}, invite: String = "", more: Control = null) -> void:
	layer = 66
	picture = of
	picture.alive = true
	_choices = choices
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.02, 0.035, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(_on_input)
	add_child(dim)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Buttons.sheet(Color(Water.GOLD, 0.70), 2))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(card)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_theme_constant_override("separation", 12)
	card.add_child(_box)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(picture)
	_box.add_child(Buttons.words(title, 31, Water.GOLD.lightened(0.2), true))
	if line != "":
		_box.add_child(Buttons.words(line, 19, TripPanel.BRIGHT, true))
	if more != null:
		_box.add_child(more)
	if invite != "":
		_box.add_child(Buttons.words(invite, 16, Water.PALE, true))
	if not choices.is_empty():
		_box.add_child(_buttons())
	card.pivot_offset = card.size * 0.5
	Buttons.shield(self)


func _buttons() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	for key: String in _choices:
		var button := Buttons.make_main(_choices[key], Vector2(220.0, 52.0)) if row.get_child_count() == 0 else Buttons.make(_choices[key], Vector2(160.0, 52.0))
		button.pressed.connect(close.bind(key))
		row.add_child(button)
	return row


func _process(delta: float) -> void:
	_age += delta
	if stay > 0.0 and _age >= stay:
		close("")


func close(key: String) -> void:
	if _done:
		return
	_done = true
	Buttons.lock(self)
	closed.emit(key)


## Bấm ra ngoài thì đi tiếp, trừ khi thẻ đang chờ chọn. Vừa hiện ra thì có tấm che nên cú bấm thừa không tới đây.
func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and _choices.is_empty():
		close("")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] and _choices.is_empty() and _age > Buttons.SHIELD_TIME:
		get_viewport().set_input_as_handled()
		close("")


func _exit_tree() -> void:
	Tidy.sweep(self)
