extends TestCase
## Hai thứ tiếng: cùng khóa, cùng chỗ điền, tên đủ ngắn, đổi tiếng thì ván cũ vẫn đọc được.


func _book(tongue: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/text_%s.json" % tongue))


## Những chỗ điền trong một câu, không kể chữ số ít số nhiều.
func _holes(text: String) -> Array[String]:
	var found: Array[String] = []
	for one in RegEx.create_from_string("\\{(\\w+)[:}]|%[ds]").search_all(text):
		var hole := one.get_string(1) if one.get_string(1) != "" else one.get_string()
		if not hole in found or hole.begins_with("%"):
			found.append(hole)
	found.sort()
	return found


func test_both_books_say_the_same_things() -> bool:
	var home := _book("vi")
	var other := _book("en")
	equal(other.keys(), home.keys(), "Hai sách chữ phải có cùng các nhóm")
	for group: String in home:
		if home[group] is String:
			continue
		equal(other[group].keys(), home[group].keys(), "Nhóm %s phải có cùng các câu" % group)
		for key: String in home[group]:
			equal(_holes(str(other[group].get(key, ""))), _holes(home[group][key]), "%s.%s phải có cùng chỗ điền" % [group, key])
	return true


func test_no_vietnamese_left_in_english() -> bool:
	var marks := RegEx.create_from_string("[À-ÖØ-öø-ỹ]")
	for file: String in ["text_en", "names_en"]:
		var left := marks.search(FileAccess.get_file_as_string("res://data/%s.json" % file))
		ok(left == null, "%s.json còn chữ tiếng Việt" % file)
	return true


func test_every_name_changes_and_fits() -> bool:
	Tongue.speak("en")
	var marks := RegEx.create_from_string("[À-ÖØ-öø-ỹ]")
	var names := DataFiles.read("names")
	var places := Board.new("zone_1", "trip_dome").areas
	var bodies: Dictionary = DataFiles.read("kins").bodies
	Tongue.speak(Tongue.HOME)
	var home := DataFiles.read("names")
	for why: String in ["wave", "alone", "blood", "grown"]:
		equal(names[why].size(), home[why].size(), "Bảng tên %s phải dài bằng nhau, để cùng seed ra cùng một ván" % why)
		for name_: String in names[why]:
			ok(name_.length() <= Leaders.LONGEST, "Tên %s dài quá" % name_)
	for id in places:
		ok(marks.search(places[id].name) == null, "Ô %s chưa có tên tiếng Anh" % id)
	equal(places.rock_cleft.name, "The Nest", "Ở chuyến nuôi, Khe Đá là tổ")
	equal(bodies.dome.name, "Dome", "Tên thân")
	equal(DataFiles.read("kins").bodies.dome.name, "Vòm", "Đổi lại tiếng Việt thì tên về như cũ")
	return true


func test_counting_words() -> bool:
	equal(Words.fill("{n} {n:season|seasons}", {"n": 1}), "1 season", "Một thì số ít")
	equal(Words.fill("{n} {n:season|seasons}", {"n": 3}), "3 seasons", "Hơn một thì số nhiều")
	Tongue.speak("en")
	equal(Words.fill("swim into {nest}, now.", {"nest": "The Nest"}), "swim into the Nest, now.", "Giữa câu thì the viết thường")
	equal(Words.fill("{nest} is near", {"nest": "The Nest"}), "The Nest is near", "Đầu câu thì để nguyên")
	Tongue.speak(Tongue.HOME)
	return true


## Lưu lúc chơi tiếng Việt, mở lại bằng tiếng Anh: con chưa có tên vẫn phải được nhận ra là chưa có tên.
func test_an_unnamed_leader_crosses_tongues() -> bool:
	var turn := Trips.new().turn_for("dome")
	var state := turn.start()
	state.groups[0].leader = Leaders.nobody()
	var kept := SaveGame.pack(state)
	Tongue.speak("en")
	var back := SaveGame.unpack(kept, turn.board)
	var leader: String = back.groups[0].leader
	Tongue.speak(Tongue.HOME)
	equal(leader, "Firstling", "Con chưa có tên đổi theo tiếng đang dùng")
	ok(Leaders.unnamed("Firstling") and Leaders.unnamed("Con đi đầu") and not Leaders.unnamed("Nanh Mẻ"), "Nhận ra ở cả hai tiếng")
	return true


## Trang nào của mục Hướng dẫn cũng phải nằm gọn trong màn hình, ở cả hai tiếng.
func test_every_guide_page_fits() -> bool:
	for tongue in Tongue.ALL:
		Tongue.speak(tongue)
		var lines := Label.new()
		lines.add_theme_font_override("font", Buttons.PLAIN)
		lines.add_theme_font_size_override("font_size", 20)
		lines.add_theme_constant_override("line_spacing", 5)
		lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.size = Vector2(540.0, 0.0)
		for page in range(1, HowTo.PAGES + 1):
			lines.text = Words.of("how_to", "page_%d" % page)
			var tall := lines.get_line_count() * (lines.get_line_height() + 5)
			ok(tall <= 565, "Trang %d tiếng %s cao %d, chỉ còn chỗ cho 565" % [page, tongue, tall])
		lines.free()
	Tongue.speak(Tongue.HOME)
	return true
