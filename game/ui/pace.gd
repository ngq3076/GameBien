class_name Pace
extends RefCounted
## Canh cho game chạy đủ mượt: chậm thì hạ độ nét của biển từng nấc, mượt lâu thì thử nâng lại.
##
## Hạ hết cỡ mà không nhanh hơn thì chỗ chậm không nằm ở phần vẽ, nên trả lại độ nét cũ.

## Từ nét nhất tới nhẹ nhất, so với màn hình.
const STEPS: Array[float] = [1.0, 0.85, 0.7, 0.55, 0.45]
## Tự chỉnh, cao, vừa, nhẹ. Bằng thứ tự trong menu.
enum {AUTO, HIGH, MIDDLE, LIGHT}
const FIXED := {HIGH: 0, MIDDLE: 2, LIGHT: 4}

## Mỗi lần xét gồm chừng này hình, lấy hình đứng giữa để một cú khựng không tính.
const SAMPLE := 40
## Máy chậm lắm thì khỏi chờ đủ hình, quá chừng này giây là xét.
const LONGEST := 1.2
const FEWEST := 5
## Một hình lâu hơn mức này là vừa chuyển màn hay đổi cửa sổ, bỏ qua. Nhiều hình liền thì là chậm thật.
const HITCH := 0.25
const SLOW := 1.0 / 52.0
const SMOOTH := 1.0 / 57.0
const HELPED := 0.88
const RETRY := 20.0

## Đổi lựa chọn thì xét lại từ đầu.
var choice: int = AUTO:
	set(value):
		if value != choice:
			choice = value
			step = 0
			_floor = 0
			_rising = false
			_hopeless = false
			_forget()
## Đang quay phim để soi hình: luôn vẽ nét nhất.
var filming: bool = false
var step: int = 0
var _times: Array[float] = []
var _last: float = -1.0
var _hitches: int = 0
var _spent: float = 0.0
var _middle: float = 0.0
## Mốc lúc đang ở nấc nét nhất, để biết hạ xuống có ích không.
var _at_best: float = 0.0
var _calm_since: float = 0.0
var _rising: bool = false
var _floor: int = 0
var _hopeless: bool = false


func sharpness() -> float:
	if filming:
		return 1.0
	return STEPS[step if choice == AUTO else int(FIXED[choice])]


func rate() -> float:
	return 1.0 / _middle if _middle > 0.0 else 0.0


## Máy chậm mà hạ độ nét không đỡ.
func hopeless() -> bool:
	return _hopeless


## Báo giờ của mỗi hình, tính bằng giây. still là game đang dừng, không tính.
func note(now: float, still: bool = false) -> void:
	var took := now - _last
	_last = now
	_hitches = _hitches + 1 if took > HITCH else 0
	if still or took <= 0.0 or _hitches in [1, 2]:
		_forget()
		return
	_times.append(took)
	_spent += took
	if _times.size() < SAMPLE and (_spent < LONGEST or _times.size() < FEWEST):
		return
	_times.sort()
	_middle = _times[_times.size() >> 1]
	_forget()
	if choice == AUTO and not _hopeless:
		_judge(now)


func _forget() -> void:
	_times.clear()
	_spent = 0.0


func _judge(now: float) -> void:
	if _middle > SLOW:
		_calm_since = now
		if step == 0:
			_at_best = _middle
		if _rising:
			# Vừa nâng lên đã chậm lại: từ giờ nấc này là quá sức
			_floor = step + 1
		_rising = false
		if step + 1 < STEPS.size():
			step += 1
		elif _at_best > 0.0 and _middle > _at_best * HELPED:
			_hopeless = true
			step = 0
		return
	if _middle > SMOOTH:
		_calm_since = now
	_rising = _rising and now - _calm_since < 3.0
	if step > _floor and now - _calm_since > RETRY:
		step -= 1
		_rising = true
		_calm_since = now
