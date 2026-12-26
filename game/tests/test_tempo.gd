extends TestCase
## Nút tốc độ (D-092): chỉ đoạn diễn một mùa chạy nhanh, chuyện lớn tự về x1, mức chọn được nhớ.


func _after(what: Callable) -> bool:
	what.call()
	Tempo.close()
	Tempo.level = 0
	return true


func test_round_of_four() -> bool:
	return _after(func() -> void:
		Tempo.level = 0
		var seen: Array[String] = [Tempo.label()]
		for i in 4:
			Tempo.next()
			seen.append(Tempo.label())
		equal(seen, ["x1", "x1.5", "x2", "x3", "x1"], "Bấm bốn lần thì về chỗ cũ"))


func test_only_a_season_runs_fast() -> bool:
	return _after(func() -> void:
		Tempo.level = 3
		equal(Engine.time_scale, 1.0, "Chưa diễn mùa nào thì giữ nhịp gốc")
		Tempo.open()
		equal(Engine.time_scale, 3.0, "Đang diễn thì nhanh")
		Tempo.close()
		equal(Engine.time_scale, 1.0, "Diễn xong thì về nhịp gốc"))


func test_changes_at_once_while_playing() -> bool:
	return _after(func() -> void:
		Tempo.level = 0
		Tempo.open()
		Tempo.next()
		equal(Engine.time_scale, 1.5, "Đang diễn mà đổi mức thì đổi ngay"))


func test_big_news_slows_this_season_only() -> bool:
	return _after(func() -> void:
		Tempo.level = 2
		Tempo.open()
		Tempo.heed({"type": "eat"})
		equal(Engine.time_scale, 2.0, "Ăn thì vẫn nhanh")
		Tempo.heed({"type": "attack", "blocked": true})
		equal(Engine.time_scale, 2.0, "Đỡ được cú cắn thì vẫn nhanh")
		Tempo.heed({"type": "attack", "blocked": false})
		equal(Engine.time_scale, 1.0, "Bị cắn thì về nhịp gốc")
		Tempo.next()
		equal(Engine.time_scale, 1.0, "Đổi mức lúc đó thì để dành cho mùa sau")
		Tempo.close()
		Tempo.open()
		equal(Engine.time_scale, 3.0, "Mùa sau nhanh lại"))


func test_every_big_news() -> bool:
	return _after(func() -> void:
		Tempo.level = 1
		for type: String in ["heir", "reborn", "body", "kin"]:
			Tempo.open()
			Tempo.heed({"type": type})
			equal(Engine.time_scale, 1.0, "Chuyện %s" % type)
			Tempo.close())
