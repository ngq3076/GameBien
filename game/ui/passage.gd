class_name Passage
## Lối đi duy nhất giữa các màn. Không chỗ nào khác được tự đổi màn.
##
## Đang đi thì mọi lần bấm thêm bị bỏ qua, và những thứ dùng chung cả game (tốc độ, tạm dừng, con trỏ)
## được trả về như cũ, nên màn mới không bao giờ thừa hưởng tình trạng dở dang của màn cũ.

## Màn đang rời đi, để nhận ra lần bấm thứ hai. 0 là chưa rời màn nào.
static var _leaving: int = 0


static func go(tree: SceneTree, path: String) -> void:
	if _busy(tree):
		return
	_clean(tree)
	tree.change_scene_to_file(path)


## Mở lại chính màn này từ đầu.
static func again(tree: SceneTree) -> void:
	go(tree, tree.current_scene.scene_file_path if tree.current_scene != null else "")


static func _busy(tree: SceneTree) -> bool:
	if tree.current_scene == null or tree.current_scene.get_instance_id() == _leaving:
		return true
	_leaving = tree.current_scene.get_instance_id()
	return false


static func _clean(tree: SceneTree) -> void:
	tree.paused = false
	Engine.time_scale = 1.0
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
