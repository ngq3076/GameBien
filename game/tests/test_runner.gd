extends SceneTree
## Chạy mọi hàm test_* trong các file res://tests/test_*.gd rồi thoát.
##
## godot --headless --path game --script res://tests/test_runner.gd
## Thêm -- part=2/4 thì chỉ chạy phần thứ hai trong bốn phần, only=test_boss thì chỉ chạy một file.
## Thoát 0 là đạt hết, thoát 1 là có chỗ hỏng.


func _initialize() -> void:
	# Phép thử so với chữ tiếng Việt, trừ khi gọi thêm lang=en
	if not OS.get_cmdline_user_args().has("lang=en"):
		Tongue.speak(Tongue.HOME)
	var passed := 0
	var failed := 0
	var part := [1, 1]
	var only := ""
	var count := 0
	for one in OS.get_cmdline_user_args():
		if one.begins_with("part="):
			part = [int(one.get_slice("=", 1).get_slice("/", 0)), int(one.get_slice("/", 1))]
		elif one.begins_with("only="):
			only = one.get_slice("=", 1)
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or file.get_extension() != "gd" or file == "test_runner.gd":
			continue
		if only != "" and file.get_basename() != only:
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			failed += 1
			print("HỎNG %s: không đọc được file" % file)
			continue
		for method in script.get_script_method_list():
			var test_name: String = method.name
			if not test_name.begins_with("test_"):
				continue
			count += 1
			if count % int(part[1]) != int(part[0]) % int(part[1]):
				continue
			var suite: TestCase = script.new()
			# Test chết giữa chừng thì không trả về true, nên vẫn bị đếm là hỏng.
			if suite.call(test_name) != true:
				suite.problems.append("dừng giữa chừng, xem lỗi SCRIPT ERROR ở trên")
			passed += suite.passed
			failed += suite.problems.size()
			for problem in suite.problems:
				print("HỎNG %s %s: %s" % [file, test_name, problem])
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
