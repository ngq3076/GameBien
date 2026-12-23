class_name DataFiles
## Đọc các file trong res://data. Số của luật chơi chỉ được lấy từ đây.
##
## File nào cũng phải có khóa "_source" ghi design.md mà số được chép từ đó.

const FOLDER := "res://data"


## Đọc một file, ví dụ read("seasons"). Lỗi thì trả về từ điển rỗng và in ra lý do.
static func read(file_name: String) -> Dictionary:
	var problem := _problem(file_name)
	if not problem.is_empty():
		push_error(problem)
		return {}
	return _parse(file_name).data


static func names() -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(FOLDER):
		if file.get_extension() == "json":
			found.append(file.get_basename())
	return found


## Trả về danh sách lỗi của mọi file dữ liệu. Rỗng nghĩa là đọc được hết.
static func check_all() -> PackedStringArray:
	var problems := PackedStringArray()
	for file_name in names():
		var problem := _problem(file_name)
		if not problem.is_empty():
			problems.append(problem)
	return problems


static func _parse(file_name: String) -> JSON:
	var json := JSON.new()
	json.parse(FileAccess.get_file_as_string("%s/%s.json" % [FOLDER, file_name]))
	return json


static func _problem(file_name: String) -> String:
	if not FileAccess.file_exists("%s/%s.json" % [FOLDER, file_name]):
		return "Không có file data/%s.json" % file_name
	var json := _parse(file_name)
	if json.get_error_line() > 0 or not json.data is Dictionary:
		return "data/%s.json hỏng ở dòng %d: %s" % [file_name, json.get_error_line(), json.get_error_message()]
	if not (json.data as Dictionary).has("_source"):
		return "data/%s.json chưa ghi _source" % file_name
	return ""
