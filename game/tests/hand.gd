class_name Hand
## Bàn tay của máy: bấm, chạm và gõ phím qua đúng đường mà tay thật đi, không gọi thẳng hàm của game.


## Chạy không màn hình thì engine mở một cửa sổ vuông 64 điểm, nút nằm khác chỗ so với máy thật. Đặt sớm hơn hai hình là bị engine đặt lại.
static func real_window(tree: SceneTree) -> void:
	if DisplayServer.get_name() != "headless":
		return
	for i in 2:
		await tree.process_frame
	tree.root.size = Vector2i(1280, 720)


## Bấm `many` lần trong cùng một hình, như lúc người chơi bấm dồn khi máy đang khựng.
static func click(tree: SceneTree, at: Vector2, many: int = 1) -> void:
	move(tree, at)
	for i in many:
		press(tree, at, true, MOUSE_BUTTON_LEFT, i % 2 == 1)
		press(tree, at, false)


static func move(tree: SceneTree, at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	# Toạ độ của sự kiện chuột là điểm trên cửa sổ, chưa co giãn
	event.position = tree.root.get_final_transform() * at
	event.global_position = event.position
	Input.parse_input_event(event)


static func press(tree: SceneTree, at: Vector2, down: bool, button: MouseButton = MOUSE_BUTTON_LEFT, twice: bool = false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	event.double_click = down and twice
	event.position = tree.root.get_final_transform() * at
	event.global_position = event.position
	Input.parse_input_event(event)


## Lăn chuột, số dương là lại gần.
static func wheel(tree: SceneTree, at: Vector2, notches: int) -> void:
	for i in absi(notches):
		for down: bool in [true, false]:
			press(tree, at, down, MOUSE_BUTTON_WHEEL_UP if notches > 0 else MOUSE_BUTTON_WHEEL_DOWN)


## Đặt, dời hoặc nhấc một ngón tay. how: "down", "move", "up".
static func finger(tree: SceneTree, index: int, at: Vector2, how: String) -> void:
	var event: InputEvent = InputEventScreenTouch.new()
	if how == "move":
		event = InputEventScreenDrag.new()
	event.set("index", index)
	event.set("position", tree.root.get_final_transform() * at)
	if how != "move":
		event.set("pressed", how == "down")
	Input.parse_input_event(event)


static func touch(tree: SceneTree, at: Vector2) -> void:
	finger(tree, 0, at, "down")
	finger(tree, 0, at, "up")


static func key(code: Key) -> void:
	hold(code, true)
	hold(code, false)


## Gõ chữ như bộ gõ tiếng Việt gửi tới: mỗi chữ một phím, không có mã phím.
static func type(text: String) -> void:
	for letter in text:
		for down: bool in [true, false]:
			var event := InputEventKey.new()
			event.unicode = letter.unicode_at(0)
			event.pressed = down
			Input.parse_input_event(event)


static func hold(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
