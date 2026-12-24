class_name Reward
## Hết lượt một, mỗi con còn lại cho một điểm thuộc tính, tới mức trần thì thôi.


static func points(size: int) -> int:
	var rules := DataFiles.read("attributes")
	return mini(size * int(rules.per_cell), int(rules.cap))
