class_name SaveGame
## Ván đang chơi dở, ghi ra máy sau mỗi mùa và mỗi nhịp đánh. Tắt lúc nào cũng mở lại được đúng chỗ.
##
## Giữ hai file: bản mới nhất và bản ngay trước đó. File mới nhất hỏng thì dùng bản trước.
## Cất bản cũ sang một bên rồi mới ghi, nên mất điện giữa lúc ghi cũng chỉ lùi một bước.

## Đổi cách lưu mà bản cũ không tự hiểu được nữa thì tăng số này, rồi thêm một bước vào _upgrade().
const VERSION := 5
## Chặng một, bảng đội, giữa một chuyến nuôi, buổi tập ngắn sau chuyến đó, và trận Kẻ Nuốt.
const FIRST := "first"
const HOME := "home"
const TRIP := "trip"
const LESSON := "lesson"
const BATTLE := "battle"
## Những tên gọi tắt của RunState, có trong groups rồi nên không lưu.
const SHORTCUTS: Array[String] = ["group_at", "group_size", "food", "safe_at"]

enum {NONE, FINE, OLDER_COPY, OTHER_VERSION, BROKEN}

## Phần tự kiểm đổi sang file khác để không đụng vào ván thật.
static var file: String = "user://luu.json"
## Ván vừa được bấm Chơi tiếp, màn kế tiếp lấy ra dùng một lần.
static var waiting: Dictionary = {}


static func before() -> String:
	return file.get_basename() + "-truoc.json"


static func write(data: Dictionary) -> void:
	data.played = Journey.elapsed()
	var body := Marshalls.variant_to_base64(data)
	# Bản đang có mà hỏng thì đừng để nó đè lên bản trước còn lành
	if _open(file).how == FINE:
		DirAccess.rename_absolute(file, before())
	var out := FileAccess.open(file, FileAccess.WRITE)
	if out == null:
		return
	out.store_string(JSON.stringify({"version": VERSION, "check": body.md5_text(), "body": body}))
	out.close()


static func clear() -> void:
	for one: String in [file, before()]:
		if FileAccess.file_exists(one):
			DirAccess.remove_absolute(one)
	# Trên trình duyệt, chỉ khi có file vừa đóng thì việc xóa mới được ghi xuống máy
	var out := FileAccess.open(file.get_basename() + "-xoa.json", FileAccess.WRITE)
	if out != null:
		out.close()


## how cho biết đọc được tới đâu, data rỗng là không có ván nào chơi tiếp được.
static func read() -> Dictionary:
	var newest := _open(file)
	if newest.how == FINE:
		return newest
	var older := _open(before())
	if older.how == FINE:
		return {"how": OLDER_COPY, "data": older.data}
	return newest if newest.how != NONE else older


static func take() -> Dictionary:
	var data := waiting
	waiting = {}
	return data


static func _open(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"how": NONE, "data": {}}
	var reader := JSON.new()
	if reader.parse(FileAccess.get_file_as_string(path)) != OK or not reader.data is Dictionary:
		return {"how": BROKEN, "data": {}}
	var sheet: Dictionary = reader.data
	if int(sheet.get("version", 0)) > VERSION:
		return {"how": OTHER_VERSION, "data": {}}
	var body := str(sheet.get("body", ""))
	if body == "" or body.md5_text() != sheet.get("check", ""):
		return {"how": BROKEN, "data": {}}
	var data: Variant = Marshalls.base64_to_variant(body)
	if not data is Dictionary:
		return {"how": BROKEN, "data": {}}
	data = _upgrade(data, int(sheet.get("version", 0)))
	# Bản game mới có thể đã bỏ một ô hay một phái mà ván cũ đang dùng
	return {"how": FINE, "data": data} if _usable(data) else {"how": OTHER_VERSION, "data": {}}


## Đưa ván của bản cũ lên cách lưu bây giờ, từng bước một.
static func _upgrade(data: Dictionary, from: int) -> Dictionary:
	if data.get("stage", "") == FIRST or from >= VERSION:
		return data
	# Bản 4.2 trở về trước chưa có thân và chưa phải nuôi đủ đàn, nên từ chặng hai là không nối tiếp được
	if from < 2:
		return {}
	if from == 2:
		return _to_trips(data)
	# Bản 5.2.6 đổi đáy biển, nên chuyến đang dở đi lại từ tổ. Ở bảng đội hay buổi tập thì không đụng tới
	if from == 3 and data.get("stage", "") == TRIP:
		return {"stage": HOME, "moved": "map", "played": data.get("played", -1), "roster": data.get("roster")}
	# Bản 5.2.7 đổi cách tính trận, nên trận đang dở về ngay trước trận, đủ quân
	if data.get("stage", "") == BATTLE:
		return _to_new_battle(data)
	return data


## Trận đã thắng rồi thì giữ nguyên trận thắng, chỉ còn chờ bơi qua cửa. Trước đây chỗ đứng ghi bằng tên thân, giờ là tên dạng.
static func _to_new_battle(old: Dictionary) -> Dictionary:
	if not old.get("rewarded", false):
		return {"stage": HOME, "moved": "battle", "played": old.get("played", -1), "roster": old.get("roster")}
	var slots: Dictionary = old.get("roster", {}).get("slots", {})
	old.places = old.get("places", []).map(func(body: String) -> String: return slots.get(body, {}).get("kin", ""))
	old.orders = []
	return old


## Bản 5.1 nuôi ba nhóm cùng lúc, giờ là ba chuyến. Nhóm nào đã có phái thì vào chỗ của nó trên bảng đội, thiếu con thì
## đi nuôi lại. Trận đang dở thì về ngay trước trận. moved là để nói cho người chơi biết vì sao màn hình khác lúc tắt.
static func _to_trips(old: Dictionary) -> Dictionary:
	var trips := Trips.new()
	var flock: Dictionary = old.get("base", old.get("state", {}))
	var roster := trips.begin(int(old.get("flock", 0)), int(flock.get("name_seed", old.get("played", 0))))
	var data := {"stage": HOME, "moved": "trips", "played": old.get("played", -1)}
	if not flock.is_empty():
		trips.pack_bags(roster, {"armor": flock.get("armor", 0), "recall": flock.get("recall", 0)})
		trips.adopt(roster, flock.get("groups", []), flock.get("named", []))
	if old.get("stage", "") == BATTLE and old.get("rewarded", false) and trips.next(roster) == "":
		# Đã hạ được Kẻ Nuốt rồi thì giữ nguyên trận thắng
		data.merge({"stage": BATTLE, "places": [], "shape": old.shape, "seed": old.seed, "orders": [], "rewarded": true, "hero": old.get("hero", 0)}, true)
		for place: int in old.places:
			data.places.append(flock.groups[place].kin)
	data.roster = roster.pack()
	return data


static func _usable(data: Dictionary) -> bool:
	if data.get("stage", "") == FIRST:
		return data.has("state") and unpack(data.state, Board.new("zone_1", "")) != null
	var roster: Roster = Roster.unpack(data.roster) if data.get("roster") is Dictionary else null
	if roster == null:
		return false
	var body: String = data.get("body", "")
	match data.stage:
		HOME:
			return true
		TRIP:
			return body in Trips.ORDER and data.has("state") and unpack(data.state, Board.new("zone_1", Trips.level(body))) != null
		LESSON:
			return body in Trips.ORDER and roster.slots[body].kin != ""
		BATTLE:
			var places: Array = data.get("places", [])
			var have := Trips.new().stock(roster).map(func(one: Dictionary) -> String: return one.kin)
			return Trips.new().next(roster) == "" and places.size() == Trips.ORDER.size() and data.has_all(["seed", "orders"]) \
				and places.all(func(kin: String) -> bool: return kin in have and places.count(kin) == 1)
	return false


static func pack(state: RunState) -> Dictionary:
	var found := {}
	for one in state.get_property_list():
		if one.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not one.name in SHORTCUTS:
			var value: Variant = state.get(one.name)
			found[one.name] = value.duplicate(true) if value is Array or value is Dictionary else value
	return found


## Dựng lại trạng thái. Thiếu mục nào thì mục đó như lúc mới chơi, thừa mục nào thì bỏ qua.
## Trả về null nếu ván nằm ở một ô không còn trên bàn.
static func unpack(from: Dictionary, board: Board) -> RunState:
	var state := RunState.new()
	for one in state.get_property_list():
		var key: String = one.name
		if not one.usage & PROPERTY_USAGE_SCRIPT_VARIABLE or key in SHORTCUTS or not from.has(key):
			continue
		if typeof(from[key]) != typeof(state.get(key)):
			return null
		if from[key] is Array:
			(state.get(key) as Array).assign(from[key])
		elif from[key] is Dictionary:
			(state.get(key) as Dictionary).assign(from[key])
		else:
			state.set(key, from[key])
	state.groups = state.groups.duplicate(true)
	state.hunters = state.hunters.duplicate(true)
	for group in state.groups:
		group.merge(RunState.new_group("", 0))
		if Leaders.unnamed(group.leader):
			group.leader = Leaders.nobody()
		if not board.areas.has(group.at):
			return null
	var known: Array = board.data.hunters.map(func(entry: Dictionary) -> String: return entry.id)
	for hunter in state.hunters:
		if not hunter.get("id", "") in known or not board.areas.has(hunter.get("at", "")):
			return null
	return state
