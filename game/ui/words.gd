class_name Words
## Mọi chữ hiện trên màn hình lấy từ data/text_<ngôn ngữ>.json. Thêm tiếng Anh thì thêm một file.

static var language: String = "vi"
static var _book: Dictionary = {}


## Như of(), nhưng ai chơi bằng cảm ứng thì ưu tiên câu có đuôi _touch, nếu có.
static func by_hand(group: String, key: String, touch: bool) -> String:
	of(group, key)
	return of(group, key + "_touch") if touch and _book.get(group, {}).has(key + "_touch") else of(group, key)


static func of(group: String, key: String) -> String:
	if _book.is_empty():
		_book = DataFiles.read("text_" + language)
	return _book.get(group, {}).get(key, "[%s.%s]" % [group, key])
