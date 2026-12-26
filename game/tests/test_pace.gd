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
	pace.choice = Looks.LIGHT
	_run(pace, 30.0, func(_sharp: float) -> float: return 1.0 / 60.0)
	equal(pace.sharpness(), 0.6, "chọn nhẹ thì giữ nhẹ")
	pace.choice = Looks.HIGH
	_run(pace, 30.0, func(_sharp: float) -> float: return 1.0 / 20.0)
	equal(pace.sharpness(), 1.0, "chọn cao thì giữ cao dù chậm")
	return true


func test_every_level_has_look_and_words() -> bool:
	equal(Looks.ORDER.size(), Looks.NAMES.size(), "số mức hiện ra")
	for one in Looks.ORDER:
		ok(Words.of("graphics", Looks.NAMES[one]) != "", "thiếu tên mức %d" % one)
		ok(Words.of("graphics", Looks.NAMES[one] + "_about") != "", "thiếu lời tả mức %d" % one)
		if one != Looks.AUTO and one != Looks.CUSTOM:
			ok(Looks.TABLE.has(one), "mức %d chưa có trong bảng" % one)
	for part in Looks.PARTS:
		for i in Looks.PARTS[part]:
			ok(Words.of("graphics", "%s_%d" % [part, i]) != "", "thiếu chữ %s %d" % [part, i])
	# Mức cao hơn không được thua mức thấp hơn ở bất cứ thứ gì
	var climb: Array[int] = [Looks.TINY, Looks.LIGHT, Looks.MIDDLE, Looks.HIGH, Looks.ULTRA]
	for i in range(1, climb.size()):
		for part: String in ["sharp", "floor", "water", "glow"]:
			ok(float(Looks.TABLE[climb[i]][part]) >= float(Looks.TABLE[climb[i - 1]][part]), "mức %d thua mức dưới ở %s" % [climb[i], part])
	# Chỉnh tay bắt đầu từ đúng hình đang thấy
	for one in climb:
		equal(Looks.custom(Looks.parts_of(Looks.TABLE[one])).sharp, Looks.TABLE[one].sharp, "độ nét khi chuyển sang tự chọn")
	return true


func test_starting_step_from_card_name() -> bool:
	var cards := {
		"ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero)), SwiftShader driver)": 4,
		"llvmpipe (LLVM 17.0.6, 256 bits)": 4,
		"ANGLE (Microsoft, Microsoft Basic Render Driver Direct3D11 vs_5_0 ps_5_0, D3D11)": 4,
		"ANGLE (Intel, Intel(R) HD Graphics 4000 Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (Intel, Intel(R) HD Graphics Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (Intel, Intel(R) HD Graphics Family Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (Intel, Intel(R) HD Graphics 520 Direct3D11 vs_5_0 ps_5_0, D3D11)": 1,
		"ANGLE (Intel, Intel(R) UHD Graphics 620 Direct3D11 vs_5_0 ps_5_0, D3D11)": 1,
		"ANGLE (Intel, Intel(R) Iris(R) Xe Graphics Direct3D11 vs_5_0 ps_5_0, D3D11)": 1,
		"ANGLE (NVIDIA, NVIDIA GeForce GT 730 Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (NVIDIA, NVIDIA GeForce 940MX Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (NVIDIA, NVIDIA GeForce GTX 1650 Direct3D11 vs_5_0 ps_5_0, D3D11)": 0,
		"ANGLE (NVIDIA, NVIDIA GeForce RTX 3060 Laptop GPU Direct3D11 vs_5_0 ps_5_0, D3D11)": 0,
		"ANGLE (AMD, AMD Radeon HD 7500M Direct3D11 vs_5_0 ps_5_0, D3D11)": 3,
		"ANGLE (AMD, AMD Radeon(TM) Graphics Direct3D11 vs_5_0 ps_5_0, D3D11)": 0,
		"Mali-T720": 3, "Mali-G57 MC2": 1, "Adreno (TM) 308": 3, "Adreno (TM) 640": 1,
		"WebKit WebGL": 0, "Apple M1": 0, "": 0,
	}
	for card: String in cards:
		equal(Looks.guess(card), cards[card], "nấc bắt đầu của " + card)
	return true


func test_guess_is_corrected_by_measuring() -> bool:
	# Tên nghe yếu mà máy chạy khỏe thì phải leo lên lại tới đẹp nhất
	var strong := Pace.new()
	strong.meet("Mali-T720")
	equal(strong.step, 3, "bắt đầu nhẹ")
	_run(strong, 90.0, func(_sharp: float) -> float: return 1.0 / 60.0)
	equal(strong.step, 0, "leo lại sau một phút rưỡi")
	# Lần trước đã biết nấc nào chạy ổn thì tin số đo hơn tin tên
	var known := Pace.new()
	known.meet("Mali-T720", 1)
	equal(known.step, 1, "nhớ nấc lần trước")
	return true


func test_rows_never_waste_work() -> bool:
	equal(Looks.rows(Looks.TABLE[Looks.HIGH], 1.0, 2160.0), 1080.0, "mức cao trên màn 4K")
	equal(Looks.rows(Looks.TABLE[Looks.ULTRA], 1.25, 2160.0), 1440.0, "mức rất cao trên màn 4K")
	equal(Looks.rows(Looks.TABLE[Looks.ULTRA], 1.25, 1080.0), 1350.0, "mức rất cao trên màn 1080")
	equal(Looks.rows(Looks.TABLE[Looks.TINY], 0.45, 720.0), 324.0, "mức rất nhẹ trên màn 720")
	return true


func test_thirty_frames_on_purpose_is_not_slow() -> bool:
	var pace := Pace.new()
	pace.choice = Looks.CUSTOM
	pace.parts = {"sharp": 3, "floor": 1, "water": 1, "glow": 1, "rate": 1}
	_run(pace, 30.0, func(_sharp: float) -> float: return 1.0 / 30.0)
	equal(pace.most(), 30, "giữ ở 30 hình")
	equal(pace.step, 0, "giữ 30 hình là ý người chơi, không phải máy chậm")
	return true
