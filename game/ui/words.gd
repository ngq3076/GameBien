class_name Words
## Mọi chữ hiện trên màn hình lấy từ data/text_<ngôn ngữ>.json. Thêm tiếng Anh thì thêm một file.

static var language: String = "vi"
static var _book: Dictionary = {}


static func of(group: String, key: String) -> String:
	if _book.is_empty():
		_book = DataFiles.read("text_" + language)
	return _book.get(group, {}).get(key, "[%s.%s]" % [group, key])
