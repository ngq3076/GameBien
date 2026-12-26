class_name Pace
extends RefCounted
## Canh cho game chạy đủ mượt: chậm thì hạ đồ họa từng nấc, mượt lâu thì thử nâng lại.
##
## Hạ hết cỡ mà không nhanh hơn thì chỗ chậm không nằm ở phần vẽ, nên trả lại hình đẹp như cũ.

## Các nấc của Tự chỉnh, từ đẹp tới nhẹ. Bớt độ nét trước, chưa đủ mới bớt hiệu ứng.
const LADDER: Array[int] = [Looks.HIGH, Looks.HIGH, Looks.MIDDLE, Looks.LIGHT, Looks.TINY]
const STEPS: Array[float] = [1.0, 0.85, 0.75, 0.6, 0.45]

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
var choice: int = Looks.AUTO:
	set(value):
		if value != choice:
			choice = value
			step = start
			_floor = 0
			_rising = false
			_hopeless = false
			_forget()
## Tùy chỉnh thì từng thứ lấy ở đây.
var parts: Dictionary = {"sharp": 3, "floor": 1, "water": 1, "glow": 1, "rate": 0}
## Đang quay phim để soi hình: luôn vẽ đủ ở mức cao.
var filming: bool = false
## Nấc đoán từ tên card.
var start: int = 0
var step: int = 0
var _times: Array[float] = []
var _last: float = -1.0
var _hitches: int = 0
var _spent: float = 0.0
var _middle: float = 0.0
## Mốc lúc đang ở nấc đẹp nhất từng đứng, để biết hạ xuống có ích không.
var _at_best: float = 0.0
var _calm_since: float = 0.0
var _rising: bool = false
var _floor: int = 0
var _hopeless: bool = false


## Máy tên gì thì bắt đầu ở nấc nào. known là nấc lần trước chạy ổn trên đúng card này.
func meet(card: String, known: int = -1) -> void:
	start = clampi(known, 0, LADDER.size() - 1) if known >= 0 else Looks.guess(card)
	step = start


## Đang vẽ theo mức nào.
func look() -> Dictionary:
	if filming:
		return Looks.TABLE[Looks.HIGH]
	if choice == Looks.CUSTOM:
		return Looks.custom(parts)
	return Looks.TABLE[LADDER[step] if choice == Looks.AUTO else choice]


func sharpness() -> float:
	return STEPS[step] if choice == Looks.AUTO and not filming else float(look().sharp)


func rate() -> float:
	return 1.0 / _middle if _middle > 0.0 else 0.0


## Nhiều nhất bao nhiêu hình mỗi giây, 0 là theo màn hình.
func most() -> int:
	return 30 if choice == Looks.CUSTOM and int(parts.rate) == 1 and not filming else 0


## Máy chậm mà hạ đồ họa không đỡ.
func hopeless() -> bool:
	return _hopeless


## Đã đứng yên ở nấc này đủ lâu để tin là hợp máy.
func settled() -> bool:
	return _last - _calm_since > 8.0 and _middle > 0.0 and _middle <= SLOW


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
	if choice == Looks.AUTO and not _hopeless:
		_judge(now)


func _forget() -> void:
	_times.clear()
	_spent = 0.0


func _judge(now: float) -> void:
	if _middle > SLOW:
		_calm_since = now
		if step <= start or _at_best == 0.0:
			_at_best = _middle
		if _rising:
			# Vừa nâng lên đã chậm lại: từ giờ nấc này là quá sức
			_floor = step + 1
		_rising = false
		if step + 1 < STEPS.size():
			step += 1
		elif start < STEPS.size() - 1 and _middle > _at_best * HELPED:
			_hopeless = true
			step = start
		return
	if _middle > SMOOTH:
		_calm_since = now
	_rising = _rising and now - _calm_since < 3.0
	if step > _floor and now - _calm_since > RETRY:
		step -= 1
		_rising = true
		_calm_since = now
