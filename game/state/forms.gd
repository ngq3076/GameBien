class_name Forms
## Các dạng trong game, và những dạng người chơi đã thật sự nuôi ra được. Thế cờ chỉ chơi bằng dạng đã nuôi ra.


## Mọi dạng, theo thứ tự ba thân.
static func all() -> Array[String]:
	var found: Array[String] = []
	for body: String in Trips.ORDER:
		found.append_array(DataFiles.read("kins").bodies[body].kins)
	return found


static func body_of(kin: String) -> String:
	for body: String in Trips.ORDER:
		if kin in DataFiles.read("kins").bodies[body].kins:
			return body
	return ""


## Dạng đã nuôi ra và tên đầu đàn của nó trong ván đang lưu. Dạng từ ván trước thì không còn tên, để rỗng.
static func raised() -> Dictionary[String, String]:
	var led := {}
	var saved: Variant = SaveGame.read().data.get("roster")
	if saved is Dictionary:
		for slot: Dictionary in saved.get("slots", {}).values() + saved.get("spare", {}).values():
			led[slot.get("kin", "")] = slot.get("leader", "")
	var found: Dictionary[String, String] = {}
	for kin in all():
		if kin in Progress.kins_met() or led.has(kin):
			found[kin] = led.get(kin, "")
	return found


## Dạng kế tiếp đáng thử ở màn này: đã nuôi ra mà chưa qua màn. Rỗng là đã qua hết.
static func untried(level: String, kin: String) -> String:
	for one in raised():
		if one != kin and not "%s:%s" % [level, one] in Progress.solved():
			return one
	return ""
