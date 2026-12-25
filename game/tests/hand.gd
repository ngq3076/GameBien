class_name Hand
## Bàn tay của máy: bấm, chạm và gõ phím qua đúng đường mà tay thật đi, không gọi thẳng hàm của game.


## Bấm `many` lần trong cùng một hình, như lúc người chơi bấm dồn khi máy đang khựng.
static func click(tree: SceneTree, at: Vector2, many: int = 1) -> void:
	# Toạ độ của sự kiện chuột là điểm trên cửa sổ, chưa co giãn
	var real := tree.root.get_final_transform() * at
	var move := InputEventMouseMotion.new()
	move.position = real
	move.global_position = real
	Input.parse_input_event(move)
	for i in many:
		for down: bool in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = down
			event.double_click = down and i % 2 == 1
			event.position = real
			event.global_position = real
			Input.parse_input_event(event)


static func touch(tree: SceneTree, at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = tree.root.get_final_transform() * at
		event.pressed = down
		Input.parse_input_event(event)


static func key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
