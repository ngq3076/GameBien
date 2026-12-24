class_name Progress
## Thứ còn lại giữa hai lượt chơi: số điểm thuộc tính đã kiếm được. Giữ lần tốt nhất.

## Phần tự kiểm đổi sang file khác để không đụng vào điểm thật của người chơi.
static var file: String = "user://tien-do.cfg"


static func points() -> int:
	var saved := ConfigFile.new()
	return int(saved.get_value("luot_mot", "points", 0)) if saved.load(file) == OK else 0


static func earn(amount: int) -> void:
	if amount <= points():
		return
	var saved := ConfigFile.new()
	saved.load(file)
	saved.set_value("luot_mot", "points", amount)
	saved.save(file)


## Tên và cái chết của các đầu đàn, qua mọi vòng. Biển sẽ nhớ chúng ở Bản 4.
static func fallen() -> Array:
	var saved := ConfigFile.new()
	return saved.get_value("bien_nho", "fallen", []) if saved.load(file) == OK else []


static func remember(names: Array[Dictionary]) -> void:
	if names.is_empty():
		return
	var all := fallen() + names
	var saved := ConfigFile.new()
	saved.load(file)
	saved.set_value("bien_nho", "fallen", all.slice(maxi(0, all.size() - 100)))
	saved.save(file)


## Đầu đàn đã hóa hình nhờ hạ Kẻ Nuốt: {dáng: tên}, dáng là 1, 2 hoặc 3 như trong cell.gdshader.
static func risen() -> Dictionary:
	var saved := ConfigFile.new()
	return saved.get_value("hoa_hinh", "risen", {}) if saved.load(file) == OK else {}


static func rise(form: int, name_: String) -> void:
	var all := risen()
	all[form] = name_
	var saved := ConfigFile.new()
	saved.load(file)
	saved.set_value("hoa_hinh", "risen", all)
	saved.save(file)


## Thế cờ đã giải, mỗi thế ghi riêng từng phái, ví dụ "puzzle_1:lance_fin".
static func solved() -> Array:
	var saved := ConfigFile.new()
	return saved.get_value("the_co", "solved", []) if saved.load(file) == OK else []


static func solve(key: String) -> void:
	var all := solved()
	if key in all:
		return
	var saved := ConfigFile.new()
	saved.load(file)
	saved.set_value("the_co", "solved", all + [key])
	saved.save(file)
