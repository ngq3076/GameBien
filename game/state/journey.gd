class_name Journey
## Chuyến đang chơi, từ lúc nở tới lúc hạ Kẻ Nuốt: đàn nào mang sang màn sau, và đã đi bao lâu.
##
## Tắt giữa chừng thì SaveGame giữ lại cả hai thứ này.

## Số con mang từ chặng một sang chặng nuôi đàn. 0 là chưa xong chặng một.
static var flock: int = 0
## Ba nhóm ra đánh Kẻ Nuốt: {name, kin, size, home}. Rỗng là buổi tập, không nối từ đâu tới.
static var crew: Array[Dictionary] = []
## Cả đàn lúc vừa tụ ở tổ, để thua thì còn về nuôi tiếp được.
static var base: Dictionary = {}
## Đồng hồ máy lúc bắt đầu, tính bằng phần nghìn giây. Có thể âm khi chơi tiếp một ván cũ.
static var began: int = 0
## Có đang đo không. Chỉ đo chuyến bắt đầu từ con vi khuẩn đầu tiên.
static var clocked: bool = false


static func start() -> void:
	_forget()
	carry_on(0)


static func stop() -> void:
	_forget()
	clocked = false


static func _forget() -> void:
	flock = 0
	crew = []
	base = {}


## Đã chơi bao nhiêu phần nghìn giây, -1 là không đo được. Lúc tắt game không tính.
static func elapsed() -> int:
	return Time.get_ticks_msec() - began if clocked else -1


static func carry_on(played: int) -> void:
	clocked = played >= 0
	began = Time.get_ticks_msec() - played


## Số phút đã chơi, làm tròn. 0 là không đo được.
static func minutes() -> int:
	return maxi(1, roundi(elapsed() / 60000.0)) if clocked else 0
