extends SceneTree
## In ra tâm của nút Chơi lại trong menu tạm dừng, để tools/thu_trinh_duyet.js bấm trúng nó trên trình duyệt thật.
## Trước đây chỗ bấm viết cứng một con số, menu bớt một dòng là bấm ra ngoài mà không ai hay.


func _initialize() -> void:
	SaveGame.file = "user://luu-cho.json"
	_go()


func _go() -> void:
	await Hand.real_window(self)
	change_scene_to_file("res://main.tscn")
	await create_timer(1.0).timeout
	var game: FirstMinutes = current_scene
	game.begin()
	await create_timer(3.0).timeout
	game._menu.toggle()
	for i in 5:
		await process_frame
	for one in Watch._visible_controls(game._menu):
		if one is Button and one.text == Words.of("screen", "again"):
			var at := one.get_global_rect().get_center()
			print("NÚT CHƠI LẠI %d,%d" % [at.x, at.y])
	quit()
