extends TestCase
## Xếp quân theo một luật (D-091): bấm hàng rồi bấm quân thì vào hàng, bấm hai hàng thì đổi chỗ, không cú bấm nào bị khóa.

var _trips := Trips.new()
var _cover := Cover.new()


func _team(sizes: Dictionary) -> LineUp:
	var roster := _trips.begin(4, 5)
	for kin: String in sizes:
		var body := _trips.body_of(kin)
		var slot := {"kin": kin, "leader": kin, "size": int(sizes[kin])}
		if roster.slots[body].kin == "":
			roster.slots[body] = slot
		else:
			roster.spare[body] = slot
	return LineUp.new(_trips, roster)


func _full() -> LineUp:
	return _team({"stone_shell": 6, "lance_fin": 5, "bone_root": 5, "venom_bloom": 4, "sand_maw": 2})


func _line(up: LineUp) -> Array:
	return up.crew.map(func(one: Dictionary) -> String: return one.kin)


func test_row_then_kin_enters() -> bool:
	for kin_first: bool in [false, true]:
		var up := _full()
		var before := _line(up)
		if kin_first:
			equal(up.press_kin("venom_bloom"), LineUp.PICKED, "Bấm quân trước là chọn quân")
			equal(up.press_row(1), LineUp.ENTERED, "Bấm hàng sau là đưa vào")
		else:
			equal(up.press_row(1), LineUp.PICKED, "Bấm hàng là chọn hàng")
			equal(up.press_kin("venom_bloom"), LineUp.ENTERED, "Bấm quân là đưa vào")
		equal(_line(up), [before[0], "venom_bloom", before[2]], "Chỉ hàng giữa đổi quân")
		equal([up.row, up.kin], [-1, ""], "Xong thì không còn chọn gì")
	return true


func test_two_rows_trade() -> bool:
	var up := _full()
	var before := _line(up)
	up.press_row(0)
	equal(up.press_row(2), LineUp.TRADED, "Hai hàng đổi chỗ")
	equal(_line(up), [before[2], before[1], before[0]], "Mũi và đuôi đổi cho nhau")
	equal(up.moved, [0, 2], "Nói rõ hai hàng nào vừa đổi")
	return true


func test_standing_kin_trades_never_doubles() -> bool:
	for kin_first: bool in [false, true]:
		var up := _full()
		var before := _line(up)
		if kin_first:
			up.press_kin(before[2])
			equal(up.press_row(0), LineUp.TRADED, "Quân đang đứng hàng khác thì đổi chỗ")
		else:
			up.press_row(0)
			equal(up.press_kin(before[2]), LineUp.TRADED, "Quân đang đứng hàng khác thì đổi chỗ")
		equal(_line(up), [before[2], before[1], before[0]], "Không nhân đôi quân")
	return true


func test_same_place_again_drops() -> bool:
	var up := _full()
	var before := _line(up)
	up.press_row(1)
	equal(up.press_row(1), LineUp.DROPPED, "Bấm lại hàng là bỏ chọn")
	up.press_row(1)
	equal(up.press_kin(before[1]), LineUp.DROPPED, "Quân đã ở đúng hàng đó cũng là bỏ chọn")
	up.press_kin("venom_bloom")
	equal(up.press_kin("venom_bloom"), LineUp.DROPPED, "Bấm lại quân là bỏ chọn")
	equal([_line(up), up.row, up.kin], [before, -1, ""], "Không gì thay đổi")
	return true


## Dạng thiếu con vẫn hiện, bấm vào thì nói thiếu, và hàng đang chọn vẫn được giữ.
func test_short_kin_is_refused() -> bool:
	var up := _full()
	var before := _line(up)
	up.press_row(0)
	equal(up.press_kin("sand_maw"), LineUp.SHORT, "2 con thì chưa ra trận được")
	equal([_line(up), up.row], [before, 0], "Vẫn đang chọn hàng Mũi")
	return true


func test_store_shows_all_five() -> bool:
	var up := _team({"stone_shell": 6, "lance_fin": 5, "bone_root": 4})
	equal(up.stock.map(func(one: Dictionary) -> String: return one.kin), ["stone_shell", "venom_bloom", "lance_fin", "bone_root", "sand_maw"], "Kho đủ năm dạng, chưa nuôi cũng hiện")
	equal(up.stock.map(func(one: Dictionary) -> int: return int(one.size)), [6, 0, 5, 4, 0], "Số con của từng dạng")
	return true


## Mọi chuỗi bốn cú bấm: ba hàng luôn là ba dạng khác nhau, đủ con, không ai biến mất.
func test_any_presses_keep_three_kins() -> bool:
	var spots: Array = [0, 1, 2, "stone_shell", "venom_bloom", "lance_fin", "bone_root", "sand_maw"]
	for code in 4096:
		var up := _full()
		var left := code
		for i in 4:
			var spot: Variant = spots[left % 8]
			left = floori(left / 8.0)
			if spot is int:
				up.press_row(spot)
			else:
				up.press_kin(spot)
		var line := _line(up)
		var twice := line.any(func(kin: String) -> bool: return line.count(kin) > 1)
		if twice or line.size() != 3 or up.crew.any(func(one: Dictionary) -> bool: return one.size < 4 or one.size > 5) or (up.row >= 0 and up.kin != ""):
			ok(false, "Bấm kiểu %d ra %s" % [code, line])
	ok(true, "4096 chuỗi bấm")
	return true


## Xếp giúp tôi phải bằng cách xếp tốt nhất trong mọi cách.
func test_help_finds_the_best() -> bool:
	for shape: String in Formations.new().names():
		var up := _full()
		up.press_row(0)
		up.help(shape)
		var got := _cover.worth(shape, up.crew)
		var kins: Array = ["stone_shell", "venom_bloom", "lance_fin", "bone_root"]
		for a: String in kins:
			for b: String in kins:
				for c: String in kins:
					if a != b and b != c and a != c:
						var line: Array[Dictionary] = []
						for kin: String in [a, b, c]:
							line.append({"body": _trips.body_of(kin), "kin": kin, "size": 4})
						ok(_cover.worth(shape, line) <= got + 0.001, "%s: %s hơn cách giúp" % [shape, line])
		equal([up.row, up.kin], [-1, ""], "Giúp xong thì không còn chọn gì")
	return true


## Hai dạng cùng thân đỡ ngang nhau thì đưa nhóm đông hơn ra trận.
func test_help_prefers_the_bigger_group() -> bool:
	var up := _full()
	up.press_row(0)
	up.press_kin("venom_bloom")
	up.help("ranks")
	equal(_line(up), ["bone_root", "stone_shell", "lance_fin"], "Mai Đá 5 con, Hoa Nọc 4 con")
	return true


## Làm theo lời gợi ý thì trong ba bước là hết gợi ý, dù bắt đầu từ thế nào và hình nào.
func test_following_hints_ends() -> bool:
	for shape: String in Formations.new().names():
		for order: Array in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]:
			var up := _full()
			var was := up.crew.duplicate()
			for i in 3:
				up.crew[i] = was[order[i]]
			var steps := 0
			while not up.hint(shape).is_empty() and steps < 5:
				var todo := up.hint(shape)
				up.press_row(todo.row)
				up.press_kin(todo.kin)
				steps += 1
			ok(steps <= 3, "%s từ %s cần %d bước" % [shape, order, steps])
			if shape == "ranks":
				equal(up.crew.map(func(one: Dictionary) -> String: return one.body), ["crawler", "dome", "glider"], "Ba hàng thì Trườn mũi, Vòm giữa, Lướt đuôi")
	return true
