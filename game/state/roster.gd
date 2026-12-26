class_name Roster
extends RefCounted
## Đội đánh Kẻ Nuốt: ba chỗ, mỗi chỗ một thân, những dạng nuôi thêm nằm chờ ở tổ, và những thứ mang theo qua các chuyến nuôi.
##
## Đây là thứ được lưu, nên chỉ chứa số, chữ, mảng và từ điển. Luật nằm ở systems/trips.gd.

## Về tới tổ còn mấy con.
var flock: int = 0
## Mỗi thân một chỗ: kin (phái, rỗng là chưa nuôi), leader (tên đầu đàn), size (còn mấy con).
var slots: Dictionary = {}
## Dạng thứ hai của mỗi thân, nuôi thêm sau khi đã đủ ba nhóm: {thân: {kin, leader, size}}. Chưa có thì vắng mặt.
var spare: Dictionary = {}
## Dạng đang đi nuôi thêm hay nuôi lại theo ý người chơi. Rỗng là chuyến theo thứ tự.
var want: String = ""
## Ba dạng ra trận lần trước, theo chỗ đứng, để lần sau khỏi xếp lại.
var picked: Array[String] = []
## Đã qua bài học xếp quân chưa.
var drilled: bool = false
## Đã chọn mang theo gì chưa. Chỉ hỏi một lần.
var packed: bool = false
## Điểm Giáp, Sinh sản và Lý trí. Giáp và Lý trí dùng chung cho cả ba chuyến nên vơi dần.
var armor: int = 0
var brood: int = 0
var recall: int = 0
## Những thân đã qua buổi tập ngắn, để bảng đội có nút tập lại.
var learnt: Array[String] = []
## Tên đã đặt trong ván này, để không lặp, và hạt giống quyết định tên nào ra trước.
var named: Array[String] = []
var name_seed: int = 0
## Tên người chơi đã đặt cho đầu đàn của từng thân. Có ở đây rồi thì không hỏi lại.
var given: Dictionary = {}
## Đã được dạy đọc bản đồ của vùng này chưa. Chỉ dạy một lần, xem lại thì có nút.
var shown_map: bool = false


func _init() -> void:
	for body: String in Trips.ORDER:
		slots[body] = {"kin": "", "leader": "", "size": 0}


func pack() -> Dictionary:
	return {"flock": flock, "slots": slots.duplicate(true), "spare": spare.duplicate(true), "want": want,
		"picked": picked.duplicate(), "drilled": drilled, "packed": packed, "armor": armor, "brood": brood,
		"recall": recall, "learnt": learnt.duplicate(), "named": named.duplicate(), "name_seed": name_seed,
		"given": given.duplicate(), "shown_map": shown_map}


## Dựng lại từ thứ đã gói. Thiếu mục nào thì mục đó như lúc đầu. Trả về null nếu sai kiểu, hay có phái không còn trong game.
static func unpack(from: Dictionary) -> Roster:
	var roster := Roster.new()
	var kins: Dictionary = DataFiles.read("kins")
	for key: String in roster.pack():
		if not from.has(key):
			continue
		if typeof(from[key]) != typeof(roster.get(key)):
			return null
		if key == "slots":
			for body: String in from.slots:
				if not roster.slots.has(body) or not from.slots[body].get("kin", "") in [""] + kins.bodies[body].kins:
					return null
				roster.slots[body].merge(from.slots[body], true)
		elif key == "spare":
			for body: String in from.spare:
				if not roster.slots.has(body) or not from.spare[body].get("kin", "") in kins.bodies[body].kins:
					return null
				roster.spare[body] = from.spare[body].duplicate()
		elif from[key] is Array:
			(roster.get(key) as Array).assign(from[key])
		else:
			roster.set(key, from[key])
	return roster
