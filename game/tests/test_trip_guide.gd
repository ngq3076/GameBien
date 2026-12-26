extends TestCase
## Người dẫn đường của chuyến nuôi: mùa nào cũng nói vì sao rồi làm gì, chỉ đúng một chỗ, chuyện gấp nhất nói trước.

const Trip := preload("res://tests/test_trip.gd")


## Mở chuyến thì nói chuyến này khác gì, và chỉ ngay chỗ đầu tiên phải tới.
func test_opens_every_trip() -> bool:
	for body: String in Trips.ORDER:
		var turn := Trip.trip(body)
		var state := turn.start({}, 3)
		var now := _advise(TripGuide.new(), turn, state)
		equal(now.line, Words.of("trip_guide", "out_" + body).replace("{name}", state.groups[0].leader), "câu mở chuyến " + body)
		equal(now.at, "second_gap", "chỗ được chỉ đầu chuyến " + body)
		ok("Khe Thứ Hai" in now.task, "việc đầu chuyến phải gọi tên chỗ: " + now.task)
	return true


## Đi theo mũi tên thì mùa nào cũng có lời, có việc, và đúng một chỗ được chỉ.
func test_explains_every_season() -> bool:
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			for size: int in [1, 2]:
				var turn := Trip.trip(body)
				_follow(turn, turn.start({"size": size}, size), aim, "%s đi %d con" % [aim, size])
				var again := turn.start({"size": size, "body": body, "kin": aim, "aim": aim, "leader": "Dạt"})
				_follow(turn, again, aim, "nuôi lại %s từ %d con" % [aim, size])
	return true


## Đi bừa kiểu gì, mất đầu đàn hay chui vào tổ giữa chừng, thì vẫn phải có lời.
func test_explains_random_walks() -> bool:
	for luck in 24:
		var body: String = Trips.ORDER[luck % 3]
		var aim: String = Trip.TRIPS[body][floori(luck / 3.0) % Trip.TRIPS[body].size()]
		var turn := Trip.trip(body)
		var guide := TripGuide.new()
		var dice := RandomNumberGenerator.new()
		dice.seed = luck + 100
		var state := turn.start({}, luck)
		for season in 9:
			var ways := turn.reach(state, 0).filter(func(id: String) -> bool: return turn.refusal(state, id) == "")
			ways.append(state.group_at)
			if Turn.skill_of(state.groups[0].kin) != "" and turn.kins.ready(state.groups[0], state.groups[0].kin):
				ways.append(Turn.skill_of(state.groups[0].kin))
			guide.note(turn, state, turn.play(state, ways[dice.randi() % ways.size()]))
			turn.kins.choose(state.groups[0], aim)
			if state.lost or state.reached_nest:
				break
			_whole(turn, state, _advise(guide, turn, state), "thế bừa %d mùa %d" % [luck, state.season])
	return true


## Vừa lên phái: nói lột xác trước mọi chuyện khác, và mời dùng đúng chiêu mới. Chiêu tại chỗ thì chỉ vào nút.
func test_the_new_skill_comes_first() -> bool:
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			var turn := Trip.trip(body)
			var state := turn.start({}, 5)
			var guide := TripGuide.new()
			while state.groups[0].kin == "" and state.season < 20:
				guide.note(turn, state, turn.play(state, _best(turn, state)))
				turn.kins.choose(state.groups[0], aim)
			var now := _advise(guide, turn, state)
			ok("lột xác" in now.line, "%s: vừa lên phái mà nói: %s" % [aim, now.line])
			var button := Words.of("skill", aim)
			ok(button in now.task, "%s: phải mời dùng %s, đang là: %s" % [aim, button, now.task])
			equal(now.skill, aim != Kins.LANCE, "%s: sáng nút chiêu" % aim)
			equal(now.at == "", aim != Kins.LANCE, "%s: chiêu tại chỗ thì mũi tên nhường cho nút" % aim)
			guide.note(turn, state, turn.play(state, _best(turn, state)))
			if not state.reached_nest:
				var after := _advise(guide, turn, state)
				ok(after.line != now.line and not "lột xác" in after.line, "%s: dùng chiêu xong phải nói chiêu vừa làm gì" % aim)
	return true


## Vào tổ khi còn thiếu: nói thiếu gì. Đầu đàn vừa mất: nói còn mấy mùa.
func test_resting_in_the_nest() -> bool:
	var turn := Trip.trip("crawler")
	var state := turn.start({"size": 3, "body": "crawler", "kin": Kins.ROOT, "aim": Kins.ROOT, "leader": "Dạt"})
	state.season = 6
	var now := _advise(TripGuide.new(), turn, state)
	ok("thiếu 1 con" in now.line, "vào tổ khi thiếu một con: " + now.line)
	state.groups[0].size = 4
	state.groups[0].leader = ""
	state.groups[0].heir = 2
	state.fallen.append({"name": "Dạt", "group": 0, "at": "second_gap", "season": 5})
	now = _advise(TripGuide.new(), turn, state)
	ok("Dạt" in now.line and "2 mùa" in now.line, "vào tổ khi vừa mất đầu đàn: " + now.line)
	return true


## Sắp bấm vào chỗ bị cắn thì báo trước, và nói rõ đầu đàn nào sẽ chết.
func test_warns_before_a_bite() -> bool:
	var turn := Trip.trip("dome")
	var state := turn.start({}, 3)
	var now := _advise(TripGuide.new(), turn, state, {0: "Trôi"})
	ok("Trôi" in now.line and "cắn" in now.line, "báo trước đầu đàn sắp chết: " + now.line)
	now = _advise(TripGuide.new(), turn, state, {0: ""})
	ok("cắn" in now.line, "báo trước bị cắn: " + now.line)
	return true


## Chỗ đang tới chỉ là chỗ đi ngang thì phải nói đi ngang để tới đâu.
func test_passing_through_says_where_to() -> bool:
	var turn := Trip.trip("glider")
	var state := turn.start()
	turn.play(state, "second_gap")
	var now := _advise(TripGuide.new(), turn, state)
	equal(now.at, "stone_door", "ra Khoảng Trời thì đi qua Cửa Đá")
	ok("Cửa Đá" in now.task and "Bậc Nắng" in now.task, "đi qua Cửa Đá để tới đâu: " + now.task)
	return true


## Bốn việc ở góc trái: việc xong có dấu, đúng một việc đang sáng, việc phải đếm mùa thì có chấm.
func test_four_tasks() -> bool:
	var turn := Trip.trip("crawler")
	var state := turn.start({}, 3)
	var tasks := TripGuide.tasks(turn, state)
	equal(tasks.size(), 4, "số việc")
	equal(tasks.map(func(one: Dictionary) -> bool: return one.done), [false, false, false, false], "lúc mới đi chưa xong việc nào")
	equal([tasks[0].have, tasks[0].all], [0, 2], "mọc thân cần hai vùng sống")
	ok(tasks[0].now, "việc đầu tiên đang sáng")
	turn.play(state, "second_gap")
	equal(TripGuide.tasks(turn, state)[0].have, 0, "đi ngang một lối qua thì chưa được chấm nào")
	for season in 2:
		turn.play(state, "blind_hollow")
		equal(TripGuide.tasks(turn, state)[0].have, 1, "ở một vùng sống mấy mùa thì cũng chỉ đầy một chấm")
	state.group_at = "warm_pool"
	turn.play(state, "warm_pool")
	turn.kins.choose(state.groups[0], Kins.ROOT)
	tasks = TripGuide.tasks(turn, state)
	ok(tasks[0].done and not tasks[1].done, "mọc thân xong thì có dấu")
	ok("Rễ Xương" in tasks[1].text, "chọn ngả rồi thì việc hai ghi tên phái: " + tasks[1].text)
	equal([tasks[1].have, tasks[1].all], [0, 2], "vừa mọc thân thì việc lên phái đếm từ đầu")
	turn.play(state, state.group_at)
	equal(TripGuide.tasks(turn, state)[1].have, 1, "ăn giữa máu một mùa thì việc hai đầy một chấm")
	turn.kins.choose(state.groups[0], Kins.MAW)
	ok("Hàm Cát" in TripGuide.tasks(turn, state)[1].text, "đổi ngả thì việc hai đổi theo")
	turn.kins.choose(state.groups[0], Kins.ROOT)
	state.blood["warm_pool"] = 3
	turn.play(state, state.group_at)
	state.groups[0].size = 4
	turn.play(state, Turn.CLEAN)
	tasks = TripGuide.tasks(turn, state)
	equal(tasks.map(func(one: Dictionary) -> bool: return one.done), [true, true, true, false], "xong ba việc đầu")
	ok(tasks[3].now, "việc cuối sáng lên")
	equal(tasks.filter(func(one: Dictionary) -> bool: return one.now).size(), 1, "mỗi lúc sáng một việc")
	return true


## Thế cờ thì lời dẫn chỉ nói cái đích, và chỉ mách nước khi đã lùi lại nhiều lần.
func test_puzzles_keep_their_words() -> bool:
	var turn := Turn.new("zone_1", "puzzle_1")
	var state := turn.start({"kin": Kins.LANCE})
	equal(TripGuide.new().advise_puzzle(turn, state, "puzzle_1", Kins.LANCE, {}, false).line, Words.of("puzzle", Kins.LANCE), "mở thế cờ thì nhắc chiêu")
	equal(TripGuide.new().advise_puzzle(turn, state, "puzzle_1", Kins.LANCE, {}, true).line, Words.of("puzzle", "puzzle_1_lance_fin"), "lùi nhiều lần thì mách")
	equal(TripGuide.new().advise_puzzle(turn, state, "puzzle_1", Kins.LANCE, {0: "Dạt"}, true).line, Words.of("puzzle", "danger"), "sắp bị cắn thì báo trước hết")
	return true


## Con thứ năm vừa ra đời thì nói luôn là biển ngừng sinh mồi, kẻo người chơi đứng đợi mồi mọc lại (D-090).
func test_says_the_sea_stops_at_five() -> bool:
	var turn := Turn.new("zone_1", "trip_dome")
	var state := turn.start({"size": 4, "body": "dome", "kin": Kins.SHELL, "leader": "Trôi"}, 3)
	state.hunters.clear()
	state.group_at = "sun_step"
	state.prey["sun_step"] = 2
	var guide := TripGuide.new()
	while state.total() < 5 and state.season < 6:
		guide.note(turn, state, turn.play(state, "sun_step"))
	ok("không sinh mồi" in _advise(guide, turn, state).line, "Vừa đủ 5 con mà lời dẫn chỉ nói: " + str(_advise(guide, turn, state).line))
	return true


func _advise(guide: TripGuide, turn: Turn, state: RunState, bitten: Dictionary = {}) -> Dictionary:
	var tip := Tip.new()
	tip.prepare(turn, state)
	while tip.busy():
		tip.think()
	return guide.advise(turn, state, tip, bitten)


func _best(turn: Turn, state: RunState) -> String:
	var tip := Tip.new()
	tip.prepare(turn, state)
	while tip.busy():
		tip.think()
	return tip.best()


func _whole(turn: Turn, state: RunState, now: Dictionary, where: String) -> void:
	for part: String in ["line", "task"]:
		var words: String = now[part]
		ok(words.length() > 8 and words.length() < 150 and not "[" in words and not "{" in words, "%s: lời dẫn thiếu chữ hay dài quá: %s" % [where, words])
	if now.at != "":
		ok(now.at == state.group_at or now.at in turn.reach(state, 0), "%s: chỉ vào %s mà không tới được" % [where, now.at])


func _follow(turn: Turn, state: RunState, aim: String, where: String) -> void:
	var guide := TripGuide.new()
	for season in 30:
		var now := _advise(guide, turn, state)
		_whole(turn, state, now, where + " mùa %d" % state.season)
		ok(now.at != "" or now.skill, where + ": mùa %d không chỉ vào đâu cả" % state.season)
		var pick: String = now.at if not now.skill else Turn.skill_of(aim)
		var report := turn.play(state, pick)
		ok(not report.any(func(one: Dictionary) -> bool: return one.type == "attack"), where + ": đi theo mũi tên mà bị cắn")
		guide.note(turn, state, report)
		turn.kins.choose(state.groups[0], aim)
		if state.reached_nest or state.lost:
			break
	ok(state.reached_nest, where + ": đi theo mũi tên mà không về được tổ")
