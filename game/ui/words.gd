class_name Words
## Mọi chữ hiện trên màn hình lấy từ data/text_<tiếng>.json, tiếng nào thì hỏi Tongue.

## Những chữ điền vào câu mà là tên chỗ. Tiếng Anh có tên bắt đầu bằng The, nằm giữa câu thì viết thường.
const PLACES: Array[String] = ["place", "nest", "next", "home", "den", "a", "b"]

static var _book: Dictionary = {}
static var _tongue: String = ""
static var _counted: RegEx = RegEx.create_from_string("\\{(\\w+):([^|}]*)\\|([^}]*)\\}")
static var _mid: RegEx = RegEx.create_from_string("(?<=[a-z,] )\\{(\\w+)\\}")


## Như of(), nhưng ai chơi bằng cảm ứng thì ưu tiên câu có đuôi _touch, nếu có.
static func by_hand(group: String, key: String, touch: bool) -> String:
	of(group, key)
	return of(group, key + "_touch") if touch and _book.get(group, {}).has(key + "_touch") else of(group, key)


static func of(group: String, key: String) -> String:
	if _tongue != Tongue.now():
		_tongue = Tongue.now()
		_book = DataFiles.read("text_" + _tongue)
	return _book.get(group, {}).get(key, "[%s.%s]" % [group, key])


## Điền chữ và số vào câu. {n} là chỗ điền, {n:season|seasons} là chọn chữ theo số: 1 thì chữ trước, còn lại chữ sau.
static func fill(text: String, words: Dictionary) -> String:
	for found in _counted.search_all(text):
		if words.has(found.get_string(1)):
			text = text.replace(found.get_string(), found.get_string(2) if int(words[found.get_string(1)]) == 1 else found.get_string(3))
	if Tongue.now() != Tongue.HOME:
		for found in _mid.search_all(text):
			var key := found.get_string(1)
			if key in PLACES and str(words.get(key, "")).begins_with("The "):
				text = text.replace(" " + found.get_string(), " the " + str(words[key]).substr(4))
	return text.format(words)
