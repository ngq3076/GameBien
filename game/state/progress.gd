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
