extends Control
## Màn hình đầu tiên. Lúc này chỉ để biết khung chạy được, sẽ thay bằng map ở Chặng 1.

@onready var _status: Label = %Status


func _ready() -> void:
	var problems := DataFiles.check_all()
	if problems.is_empty():
		_status.text = "Dữ liệu đọc được hết."
	else:
		_status.text = "Dữ liệu có lỗi:\n" + "\n".join(problems)
