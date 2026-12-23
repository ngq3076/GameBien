extends SceneTree
## Mở một cảnh, đợi vài khung hình rồi lưu ảnh, để xem tận mắt thay vì đoán.
##
## godot --path game --script res://tests/screenshot.gd -- res://main.tscn map-vung-1
## Ảnh nằm ở game/.screenshots/map-vung-1.png. Không dùng --headless: chế độ đó không vẽ gì.

const FOLDER := "res://.screenshots"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("Cần hai thứ: đường dẫn cảnh và tên ảnh")
		quit(1)
		return
	var packed: PackedScene = load(args[0])
	if packed == null:
		print("Không mở được cảnh %s" % args[0])
		quit(1)
		return
	root.add_child(packed.instantiate())
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := ProjectSettings.globalize_path("%s/%s.png" % [FOLDER, args[1].get_basename()])
	var error := root.get_texture().get_image().save_png(path)
	print("Đã lưu %s" % path if error == OK else "Không lưu được %s" % path)
	quit(0 if error == OK else 1)
