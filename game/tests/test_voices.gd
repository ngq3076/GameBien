extends TestCase
## Mỗi lúc một giọng: người dẫn đường, rồi đàn, rồi máy. Có thẻ thì hai giọng sau im hẳn.

const STEP := 0.05

var voices := Voices.new()
## Mỗi hình soi một lần: có lúc nào hai giọng cùng hiện không, và ai đã nói câu gì theo thứ tự.
var _most: int = 0
var _heard: Array[String] = []


func _run(seconds: float) -> void:
	for i in roundi(seconds / STEP):
		voices.step(STEP)
		_most = maxi(_most, Voices.ORDER.filter(func(who: String) -> bool: return voices.shown[who] > 0.0).size())
		for who: String in Voices.ORDER:
			if voices.shown[who] > 0.9 and (_heard.is_empty() or _heard[-1] != who):
				_heard.append(who)


func test_flock_speaks_then_goes() -> bool:
	voices.speak(Voices.FLOCK, "Đói.", 2.0)
	_run(1.0)
	equal(voices.shown[Voices.FLOCK], 1.0, "một mình thì nói được ngay")
	equal(voices.said[Voices.FLOCK], "Đói.", "đúng câu")
	_run(3.0)
	equal(voices.shown[Voices.FLOCK], 0.0, "nói xong thì tắt")
	return true


func test_guide_waits_for_a_line_just_begun() -> bool:
	voices.speak(Voices.FLOCK, "Bám đất.", 4.0)
	_run(0.5)
	voices.guiding = true
	_run(0.5)
	equal(voices.shown[Voices.GUIDE], 0.0, "đàn vừa mở lời thì người dẫn đường đợi")
	_run(3.0)
	equal(voices.shown[Voices.GUIDE], 1.0, "đợi một chút là tới lượt")
	equal(_most, 1, "không lúc nào hai giọng cùng hiện")
	return true


func test_flock_waits_under_the_guide() -> bool:
	voices.guiding = true
	_run(1.0)
	voices.speak(Voices.FLOCK, "Nhanh.", 2.0)
	_run(1.0)
	equal(voices.shown[Voices.FLOCK], 0.0, "người dẫn đường đang nói thì đàn đợi")
	voices.guiding = false
	_run(1.5)
	equal(voices.shown[Voices.FLOCK], 1.0, "cất khung đi thì đàn nói")
	equal(_most, 1, "không lúc nào hai giọng cùng hiện")
	return true


func test_a_cold_line_is_dropped() -> bool:
	voices.guiding = true
	_run(1.0)
	voices.speak(Voices.FLOCK, "Nhanh.", 2.0)
	_run(4.0)
	voices.guiding = false
	_run(2.0)
	equal(_heard, [Voices.GUIDE] as Array[String], "đợi lâu quá thì bỏ, không đọc bù")
	return true


func test_machine_speaks_last() -> bool:
	voices.speak(Voices.MACHINE, "M7. Một dòng.", 3.0)
	voices.speak(Voices.FLOCK, "Nhiều. Nhỏ.", 2.0)
	_run(8.0)
	equal(_heard, [Voices.FLOCK, Voices.MACHINE] as Array[String], "đàn nói trước, máy nói sau")
	equal(_most, 1, "không lúc nào hai giọng cùng hiện")
	return true


func test_newer_line_of_the_same_voice_takes_over() -> bool:
	voices.speak(Voices.FLOCK, "Bám đất.", 6.0)
	_run(0.5)
	voices.speak(Voices.FLOCK, "Sạch.", 2.0)
	_run(0.5)
	equal(voices.said[Voices.FLOCK], "Bám đất.", "câu trước chưa đọc kịp thì khoan thay")
	_run(2.0)
	equal(voices.said[Voices.FLOCK], "Sạch.", "rồi tới câu sau, không đợi câu trước hết giờ")
	return true


func test_hush_silences_flock_and_machine() -> bool:
	voices.speak(Voices.FLOCK, "Bám đất.", 6.0)
	_run(0.5)
	voices.speak(Voices.MACHINE, "M7. Một dòng.", 3.0)
	voices.hushed = true
	_run(1.0)
	equal(voices.shown[Voices.FLOCK], 0.0, "có thẻ thì đàn im ngay")
	voices.speak(Voices.FLOCK, "Đá.", 2.0)
	_run(1.0)
	voices.hushed = false
	_run(3.0)
	equal(_heard, [Voices.FLOCK] as Array[String], "câu nói lúc có thẻ thì mất luôn")
	voices.guiding = true
	voices.hushed = true
	_run(1.0)
	equal(voices.shown[Voices.GUIDE], 1.0, "người dẫn đường thì vẫn nói được, vì câu phải bấm là của nó")
	return true
