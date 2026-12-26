extends TestCase
## Mồi trong chuyến nuôi (D-090): biển đếm nhóm còn thiếu bao nhiêu rồi mới sinh, đủ 5 con thì thôi, và mọc ở ô ngẫu nhiên.

const BODIES := ["dome", "glider", "crawler"]


func _trip(body: String) -> Turn:
	return Turn.new("zone_1", "trip_" + body)


static func lying(state: RunState) -> int:
	return state.prey.values().reduce(func(sum: int, one: int) -> int: return sum + one, 0)


## Số con nhiều nhất của một nhóm phải bằng số con một hàng ra trận được, kẻo lại có con thứ sáu không biết đi đâu.
func test_a_group_is_as_big_as_a_row() -> bool:
	equal(int(DataFiles.read("creatures").first_cell.max), int(DataFiles.read("boss").row_most), "Số con nhiều nhất của một nhóm")
	return true


## Ở lại biển ăn mãi 60 mùa, chỗ nào có mồi thì tới, cũng không bao giờ quá 5 con.
func test_staying_out_forever_stops_at_five() -> bool:
	for body: String in BODIES:
		for luck in 6:
			var turn := _trip(body)
			var state := turn.start({}, luck * 7919 + 13)
			for season in 60:
				turn.play(state, _toward_food(turn, state))
			equal(state.total(), 5, "Chuyến %s, hạt %d, ăn 60 mùa thì có mấy con" % [body, luck])
	return true


## Đủ con, đã lên dạng: ngoài kia còn bao nhiêu thì còn bấy nhiêu, không mọc thêm con nào.
func test_the_sea_stops_when_the_group_is_full() -> bool:
	var turn := _trip("dome")
	var state := turn.start({"size": 5, "body": "dome", "kin": Kins.SHELL, "leader": "Trôi"}, 3)
	state.hunters.clear()
	state.group_at = "second_gap"
	for id in state.prey:
		state.prey[id] = 0
	for season in 12:
		turn.play(state, "second_gap")
	equal(lying(state), 0, "Đủ 5 con rồi mà mồi vẫn mọc, số con mồi")
	state.groups[0].size = 3
	for season in 12:
		turn.play(state, "second_gap")
	equal(lying(state), 4, "Thiếu 2 con, mỗi con hai phần ăn, thì mồi mọc tới")
	return true


## Đang đủ mà cứ ăn thì phần ăn không dồn lại, nên mất con rồi biển vẫn biết là thiếu.
func test_food_is_not_saved_up_when_full() -> bool:
	var turn := _trip("dome")
	var state := turn.start({"size": 5, "body": "dome", "kin": Kins.SHELL, "leader": "Trôi"}, 3)
	state.hunters.clear()
	state.prey["sun_step"] = 2
	state.group_at = "sun_step"
	for season in 2:
		turn.play(state, "sun_step")
	equal([state.total(), state.food], [5, 0], "Đủ 5 con mà ăn thêm: số con, phần ăn để dành")
	return true


## Cứ mười hai hạt khác nhau: mồi chỉ nằm ở vùng sống, không quá hai con một ô, đủ dùng, và mỗi loại đất nhà có ít nhất một.
func test_the_first_scatter() -> bool:
	for body: String in BODIES:
		var ways := {}
		for luck in 12:
			var turn := _trip(body)
			var state := turn.start({}, luck * 101 + 1)
			for id in state.prey:
				var home := turn.kins.home_of(turn.board.areas[id].terrain)
				ok(state.prey[id] == 0 or home != "", "Mồi nằm ở lối qua %s" % id)
				ok(state.prey[id] <= 2, "%s có %d con mồi" % [id, state.prey[id]])
			for kind: String in turn.kins.rules.bodies[body].home:
				ok(state.prey.keys().any(func(id: String) -> bool: return state.prey[id] > 0 and turn.board.areas[id].terrain == kind), "Chuyến %s, hạt %d: đất %s không có mồi" % [body, luck, kind])
			ok(lying(state) >= 8, "Chuyến %s, hạt %d chỉ có %d con mồi" % [body, luck, lying(state)])
			ways[str(state.prey)] = true
		ok(ways.size() >= 6, "Chuyến %s: 12 hạt mà chỉ có %d kiểu rải" % [body, ways.size()])
	return true


## Mồi mọc thêm thì không mọc dưới bụng đàn, chỗ Bầy Mút nằm, chỗ có nọc. Và không mọc mãi một chỗ.
func test_where_food_may_grow() -> bool:
	var places := {}
	for luck in 30:
		var turn := _trip("dome")
		var state := turn.start({}, luck)
		state.group_at = "sun_step"
		state.hunters[0].at = "open_sky"
		state.venom["warm_pool"] = 3
		for id in state.prey:
			state.prey[id] = 0
		turn.play(state, "sun_step")
		for id in state.prey:
			if state.prey[id] > 0:
				places[id] = true
				ok(not id in ["sun_step", "open_sky"], "Mồi mọc ở %s" % id)
	equal(places.keys(), ["moss_shelf"], "Nhà hết mồi thì con đầu tiên mọc ở nhà")
	for luck in 30:
		var turn := _trip("dome")
		var state := turn.start({}, luck)
		for id in state.prey:
			state.prey[id] = 0
		state.prey["moss_shelf"] = 1
		turn.play(state, "rock_cleft")
		for id in state.prey:
			if state.prey[id] > int(id == "moss_shelf"):
				places[id] = true
	ok(places.size() >= 5, "30 hạt mà mồi chỉ mọc ở %s" % [places.keys()])
	return true


## Chưa lên dạng thì dù đã đủ con, biển vẫn chừa hai con mồi: Rễ Xương cần máu để lột xác.
func test_food_stays_until_the_group_has_a_kin() -> bool:
	var turn := _trip("crawler")
	var state := turn.start({"size": 5, "body": "crawler", "aim": Kins.ROOT, "leader": "Dạt"}, 5)
	state.hunters.clear()
	for id in state.prey:
		state.prey[id] = 0
	for season in 10:
		turn.play(state, "rock_cleft")
	equal(lying(state), 2, "Chưa lên dạng thì chừa")
	return true


## Cách rải nào Gợi ý cũng đưa được về tổ, không bị cắn.
func test_every_scatter_can_be_finished() -> bool:
	var turns := {"dome": [Kins.SHELL, Kins.BLOOM], "glider": [Kins.LANCE], "crawler": [Kins.ROOT, Kins.MAW]}
	for body: String in turns:
		for aim: String in turns[body]:
			for luck in 3:
				var turn := _trip(body)
				var state := turn.start({}, luck * 7919 + 77)
				state.groups[0].aim = aim
				var plan := Planner.new()
				plan.ask(turn, state)
				while not plan.work(50):
					pass
				for step in plan.steps:
					ok(not turn.play(state, step).any(func(one: Dictionary) -> bool: return one.type == "attack"), "%s, hạt %d: bị cắn ở mùa %d" % [aim, luck, state.season])
				ok(state.reached_nest and state.season <= 24, "%s, hạt %d: sau %d mùa vẫn chưa xong" % [aim, luck, state.season])
	return true


## Chặng một và thế cờ giữ nguyên chỗ mồi, vì lời dẫn và lời giải dựa vào đó.
func test_other_levels_keep_their_food() -> bool:
	for level: String in ["", "puzzle_1", "puzzle_2", "puzzle_3"]:
		var turn := Turn.new("zone_1", level)
		var state := turn.start({}, 9)
		for id in state.prey:
			equal(state.prey[id], int(turn.board.areas[id].prey), "Màn '%s', mồi ở %s" % [level, id])
	return true


func _toward_food(turn: Turn, state: RunState) -> String:
	var best := ""
	for id in state.prey:
		if state.prey[id] > 0 and (best == "" or turn.board.distance(state.group_at, id) < turn.board.distance(state.group_at, best)):
			best = id
	var go: String = state.group_at
	for next: String in turn.board.links(state.group_at):
		if best != "" and turn.refusal(state, next) == "" and next != turn.board.data.nest and turn.board.distance(next, best) < turn.board.distance(go, best):
			go = next
	return go
