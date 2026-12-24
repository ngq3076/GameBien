class_name SaveGame
## Ván đang chơi dở, ghi ra máy sau mỗi mùa và mỗi nhịp đánh. Tắt lúc nào cũng mở lại được đúng chỗ.
##
## Giữ hai file: bản mới nhất và bản ngay trước đó. File mới nhất hỏng thì dùng bản trước.
## Cất bản cũ sang một bên rồi mới ghi, nên mất điện giữa lúc ghi cũng chỉ lùi một bước.

## Đổi cách lưu mà bản cũ không tự hiểu được nữa thì tăng số này, rồi thêm một bước vào _upgrade().
const VERSION := 2
const FIRST := "first"
const SECOND := "second"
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
	data.flock = Journey.flock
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
	# Bản 4.2 trở về trước chưa có thân và chưa phải nuôi đủ đàn, nên từ chặng hai là không nối tiếp được
	return data if from >= 2 or data.get("stage", "") == FIRST else {}


static func _usable(data: Dictionary) -> bool:
	match data.get("stage", ""):
		FIRST:
			return data.has("state") and unpack(data.state, Board.new("zone_1", "")) != null
		SECOND:
			# Chưa có state là vừa xong chặng một, chưa chia điểm
			return int(data.get("flock", 0)) > 0 and (not data.has("state") or unpack(data.state, Board.new("zone_1", "second_run")) != null)
		BATTLE:
			var kins: Dictionary = DataFiles.read("kins")
			return data.has("base") and data.get("crew", []).size() == 3 and data.crew.all(func(row: Dictionary) -> bool: return kins.has(row.get("kin", "")))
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
		if not board.areas.has(group.at):
			return null
	var known: Array = board.data.hunters.map(func(entry: Dictionary) -> String: return entry.id)
	for hunter in state.hunters:
		if not hunter.get("id", "") in known or not board.areas.has(hunter.get("at", "")):
			return null
	return state
