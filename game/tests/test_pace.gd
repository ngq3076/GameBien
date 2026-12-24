extends TestCase
## Tự chỉnh độ nét: máy yếu thì hạ cho mượt, máy khỏe thì để yên, chậm vì chuyện khác thì đừng làm mờ oan.


## Chạy `long` giây trên một chiếc máy, cost cho biết mỗi hình mất bao lâu ở độ nét đang dùng.
func _run(pace: Pace, long: float, cost: Callable, from: float = 0.0) -> float:
	var now := from
	while now < from + long:
		now += cost.call(pace.sharpness())
		pace.note(now)
	return now


func test_fast_machine_stays_sharp() -> bool:
	var pace := Pace.new()
	_run(pace, 60.0, func(_sharp: float) -> float: return 1.0 / 60.0)
	equal(pace.step, 0, "nấc của máy khỏe")
	near(pace.rate(), 60.0, 0.5, "số hình mỗi giây")
	return true


## Máy vẽ chậm: chi phí theo số điểm ảnh, màn hình 60 hình mỗi giây.
func test_weak_machine_gets_smooth_and_stays() -> bool:
	var pace := Pace.new()
	var weak := func(sharp: float) -> float: return maxf(1.0 / 60.0, 0.004 + 0.026 * sharp * sharp)
	var now := _run(pace, 10.0, weak)
	ok(1.0 / weak.call(pace.sharpness()) > 52.0, "sau 10 giây máy yếu phải mượt")
	# Thử nâng lại một lần, thấy chậm thì thôi hẳn
	var slow := 0.0
	var counted := now
	while counted < now + 180.0:
		var took: float = weak.call(pace.sharpness())
		counted += took
		slow += took if took > 1.0 / 52.0 else 0.0
		pace.note(counted)
	ok(slow < 5.0, "ba phút sau chỉ được chậm vài giây lúc thử nâng, đang chậm %.1f giây" % slow)
	return true


## Máy không có card đồ họa: mỗi hình lâu hơn cả một cú khựng, vẫn phải nhận ra và hạ.
func test_very_slow_machine_is_noticed() -> bool:
	var pace := Pace.new()
	_run(pace, 15.0, func(sharp: float) -> float: return 0.03 + 0.4 * sharp * sharp)
	equal(pace.sharpness(), Pace.STEPS[4], "độ nét của máy rất chậm sau 15 giây")
	ok(pace.rate() > 0.0, "phải đọc được số hình mỗi giây")
	return true


func test_blur_that_does_not_help_is_undone() -> bool:
	var pace := Pace.new()
	_run(pace, 40.0, func(_sharp: float) -> float: return 1.0 / 30.0)
	ok(pace.hopeless(), "màn hình 30 hình mỗi giây thì hạ độ nét vô ích")
	equal(pace.sharpness(), 1.0, "độ nét phải trả về như cũ")
	return true


func test_one_hiccup_and_pauses_do_not_count() -> bool:
	var pace := Pace.new()
	var now := 0.0
	for i in 2000:
		now += 0.2 if i % 60 == 0 else 1.0 / 60.0
		pace.note(now)
	equal(pace.step, 0, "nấc sau những cú khựng lẻ")
	for i in 400:
		now += 0.05
		pace.note(now, true)
	equal(pace.step, 0, "nấc sau khi tạm dừng")
	return true


func test_player_choice_wins() -> bool:
	var pace := Pace.new()
	pace.choice = Pace.LIGHT
	_run(pace, 30.0, func(_sharp: float) -> float: return 1.0 / 60.0)
	equal(pace.sharpness(), Pace.STEPS[4], "chọn nhẹ thì giữ nhẹ")
	pace.choice = Pace.HIGH
	_run(pace, 30.0, func(_sharp: float) -> float: return 1.0 / 20.0)
	equal(pace.sharpness(), 1.0, "chọn cao thì giữ cao dù chậm")
	for key: String in PauseMenu.CLARITY:
		ok(Words.of("screen", key) != "", "thiếu chữ cho độ nét " + key)
	equal(PauseMenu.CLARITY.size(), Pace.FIXED.size() + 1, "số lựa chọn độ nét")
	return true
