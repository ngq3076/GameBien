class_name Voices
extends RefCounted
## Mỗi lúc một giọng: ai quan trọng hơn thì nói trước, giọng sau đợi giọng trước nói xong.
##
## Chỉ tính ai đang nói và hiện rõ tới đâu. Chữ trông thế nào là việc của Hud.

const GUIDE := "guide"
const FLOCK := "flock"
const MACHINE := "machine"
const ORDER: Array[String] = [GUIDE, FLOCK, MACHINE]
## Hiện lên và tắt đi mất chừng này giây.
const RISE := 0.35
const FALL := 0.45
## Đã mở lời thì được nói ít nhất chừng này giây, dù giọng quan trọng hơn đang đợi. Dòng máy phải gõ ra nên lâu hơn.
const LEAST: Dictionary[String, float] = {GUIDE: 0.0, FLOCK: 1.3, MACHINE: 2.6}
## Đợi quá chừng này giây mà chưa tới lượt thì bỏ, vì câu đã nguội.
const PATIENCE: Dictionary[String, float] = {FLOCK: 2.5, MACHINE: 8.0}

## Đang có thẻ, hay có câu phải bấm mới qua: đàn và máy im hẳn.
var hushed: bool = false
## Người dẫn đường có câu nào không. Có thì ở lại tới khi cất.
var guiding: bool = false
## Câu của từng giọng, và nó đang hiện rõ tới đâu: 0 là tắt hẳn.
var said: Dictionary[String, String] = {GUIDE: "", FLOCK: "", MACHINE: ""}
var shown: Dictionary[String, float] = {GUIDE: 0.0, FLOCK: 0.0, MACHINE: 0.0}
## Giọng đang nói đã nói được mấy giây.
var age: float = 0.0
var _now: String = ""
var _hold: float = 0.0
## Câu đang đợi tới lượt, mỗi giọng nhiều nhất một câu: {text, hold, waited}.
var _waiting: Dictionary[String, Dictionary] = {}


func speak(who: String, text: String, hold: float) -> void:
	if not hushed:
		_waiting[who] = {"text": text, "hold": hold, "waited": 0.0}


func step(delta: float) -> void:
	age += delta
	for who: String in _waiting.keys():
		_waiting[who].waited += delta
		if hushed or _waiting[who].waited > PATIENCE[who]:
			_waiting.erase(who)
	if _now != "" and _finished():
		_now = ""
	for who in ORDER:
		shown[who] = move_toward(shown[who], float(who == _now), delta / (RISE if who == _now else FALL))
	if _now == "" and shown.values().max() <= 0.0:
		_give_turn()


func _finished() -> bool:
	if _now == GUIDE:
		return not guiding
	return hushed or age > _hold or (age > LEAST[_now] and (guiding or not _waiting.is_empty()))


func _give_turn() -> void:
	for who in ORDER:
		if who == GUIDE and guiding:
			_now = who
			return
		if _waiting.has(who):
			_now = who
			said[who] = _waiting[who].text
			_hold = _waiting[who].hold
			age = 0.0
			_waiting.erase(who)
			return
