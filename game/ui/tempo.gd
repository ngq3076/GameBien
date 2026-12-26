class_name Tempo
extends RefCounted
## Tốc độ diễn một mùa (D-092). Chỉ khoảng giữa open() và close() mới chạy nhanh: lời dẫn, thẻ, cảnh truyện, buổi tập và
## trận trùm không bao giờ gọi open() nên giữ nhịp gốc. Đây là chỗ duy nhất được đụng vào Engine.time_scale khi đang chơi.

const STEPS: Array[float] = [1.0, 1.5, 2.0, 3.0]
## Những chuyện không được lướt qua. Từ lúc nó xảy ra tới hết mùa thì về nhịp gốc.
const BIG: Array[String] = ["attack", "heir", "reborn", "body", "kin"]

## Mức đang chọn. Nhớ trong file lựa chọn, PauseMenu lo phần đó.
static var level: int = 0
static var _playing: bool = false
static var _slowed: bool = false


static func label() -> String:
	return "x%s" % String.num(STEPS[level], 1).trim_suffix(".0")


static func next() -> void:
	level = (level + 1) % STEPS.size()
	_apply()


static func open() -> void:
	_playing = true
	_slowed = false
	_apply()


static func close() -> void:
	_playing = false
	_apply()


## Sắp diễn chuyện này.
static func heed(one: Dictionary) -> void:
	if one.type in BIG and not one.get("blocked", false):
		_slowed = true
		_apply()


static func _apply() -> void:
	Engine.time_scale = STEPS[level] if _playing and not _slowed else 1.0
