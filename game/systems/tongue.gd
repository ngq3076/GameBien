class_name Tongue
## Thứ tiếng đang dùng. Chữ trên màn hình (Words) và tên riêng trong dữ liệu (DataFiles) đều hỏi ở đây.
##
## Chỉ đổi ở màn vừa tải xong, trước khi có ván nào, nên không màn nào phải đổi chữ giữa chừng.

const HOME := "vi"
const ALL: Array[String] = ["vi", "en"]
## Có một trong hai file này là người đã chơi từ hồi game chỉ có tiếng Việt.
const OLD_TRACES: Array[String] = ["user://lua-chon.cfg", "user://luu.json"]

static var file_path: String = "user://ngon-ngu.cfg"
static var _now: String = ""


static func now() -> String:
	if _now == "":
		_now = _recall()
	return _now


## Dùng tiếng này từ giờ và nhớ cho lần sau.
static func choose(which: String) -> void:
	speak(which)
	var file := ConfigFile.new()
	file.set_value("ngon_ngu", "dang_dung", _now)
	file.save(file_path)


## Dùng tiếng này mà không ghi lại. Phần tự kiểm gọi thẳng chỗ này.
static func speak(which: String) -> void:
	_now = which if which in ALL else HOME


## Đã chọn thì theo lựa chọn đó. Chưa chọn thì người chơi cũ giữ tiếng Việt, người mới theo tiếng của máy.
## Thêm lang=en sau dấu -- thì mở bằng tiếng Anh, để chụp ảnh và chạy thử.
static func _recall() -> String:
	for one in OS.get_cmdline_user_args():
		if one.begins_with("lang="):
			return one.get_slice("=", 1) if one.get_slice("=", 1) in ALL else HOME
	if not OS.has_feature("template"):
		return HOME
	var file := ConfigFile.new()
	if file.load(file_path) == OK:
		var kept := str(file.get_value("ngon_ngu", "dang_dung", HOME))
		return kept if kept in ALL else HOME
	if OLD_TRACES.any(func(path: String) -> bool: return FileAccess.file_exists(path)):
		return HOME
	return HOME if OS.get_locale_language() == HOME else "en"
