class_name Journey
## Chuyến đang chơi, từ lúc nở tới lúc hạ Kẻ Nuốt: đội đánh Kẻ Nuốt mang từ màn này sang màn kia, và đã đi bao lâu.
##
## Tắt giữa chừng thì SaveGame giữ lại cả hai thứ này.

## Đội đánh Kẻ Nuốt. null là chưa về tới tổ, hoặc đang chơi thứ không nối từ đâu tới như thế cờ và buổi tập.
static var roster: Roster = null
## Màn trận sắp mở để tập đòn của thân nào. Rỗng là trận thật.
static var lesson: String = ""
## Vừa bấm Chơi lại từ đầu: màn đầu vào thẳng ván mới, khỏi hỏi lại.
static var anew: bool = false
## Đồng hồ máy lúc bắt đầu, tính bằng phần nghìn giây. Có thể âm khi chơi tiếp một ván cũ.
static var began: int = 0
## Có đang đo không. Chỉ đo chuyến bắt đầu từ con vi khuẩn đầu tiên.
static var clocked: bool = false


static func start() -> void:
	roster = null
	carry_on(0)


static func stop() -> void:
	roster = null
	clocked = false


## Đã chơi bao nhiêu phần nghìn giây, -1 là không đo được. Lúc tắt game không tính.
static func elapsed() -> int:
	return Time.get_ticks_msec() - began if clocked else -1


static func carry_on(played: int) -> void:
	clocked = played >= 0
	began = Time.get_ticks_msec() - played


## Số phút đã chơi, làm tròn. 0 là không đo được.
static func minutes() -> int:
	return maxi(1, roundi(elapsed() / 60000.0)) if clocked else 0
