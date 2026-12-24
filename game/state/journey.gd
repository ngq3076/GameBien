class_name Journey
## Chuyến đang chơi, từ lúc nở tới lúc hạ Kẻ Nuốt: đàn nào mang sang màn sau, và đã đi bao lâu.
##
## Chỉ sống trong lúc mở game. Tắt giữa chừng mà vẫn còn là việc của mốc 4.2.

## Ba hàng ra đánh Kẻ Nuốt, từ trước ra sau: {name, kin, size}. Rỗng là trận đánh thử, không nối từ đâu tới.
static var crew: Array[Dictionary] = []
## Đồng hồ máy lúc bắt đầu, tính bằng phần nghìn giây. Âm là không bắt đầu từ con vi khuẩn đầu tiên.
static var began: int = -1


static func start() -> void:
	crew = []
	began = Time.get_ticks_msec()


static func stop() -> void:
	crew = []
	began = -1


## Số phút đã chơi, làm tròn. 0 là không đo được.
static func minutes() -> int:
	return maxi(1, roundi((Time.get_ticks_msec() - began) / 60000.0)) if began >= 0 else 0
