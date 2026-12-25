extends TestCase
## Nút Gợi ý: cứ làm theo là xong mà không bị cắn, từ đầu lượt hay từ một thế bất kỳ, và lúc nào cũng nói rõ định làm gì.

const Trip := preload("res://tests/test_trip.gd")
## Đường ngắn nhất đi từ một con, theo bảng "Ba chuyến" trong docs/features/nuoi-dan/design.md.
const SHORTEST := {Kins.ROOT: 7, Kins.MAW: 7, Kins.SHELL: 10, Kins.BLOOM: 9, Kins.LANCE: 9}


func test_tip_finishes_the_old_runs() -> bool:
	_follow(Turn.new(), Turn.new().start(), "", "chặng một")
	for level: String in ["puzzle_1", "puzzle_2", "puzzle_3"]:
		for kin: String in [Kins.LANCE, Kins.ROOT]:
			var turn := Turn.new("zone_1", level)
			_follow(turn, turn.start({"kin": kin}), "", "%s %s" % [level, kin])
	return true


## Cả năm ngả, đi với một, hai hay ba con. Mời dùng chiêu mới trước thì chỉ được chậm thêm một mùa.
func test_tip_finishes_every_trip() -> bool:
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			for size: int in [1, 2, 3]:
				var turn := Trip.trip(body)
				var spent := _follow(turn, turn.start({"size": size}, size), aim, "%s đi %d con" % [aim, size])
				ok(spent <= SHORTEST[aim] + 1, "%s đi %d con theo gợi ý mất %d mùa, đường ngắn nhất từ một con là %d" % [aim, size, spent, SHORTEST[aim]])
	return true


## Bầy Mút còn ngủ thì không việc gì phải bơi sang chỗ khác rồi quay về tay không. Dắt như vậy là người chơi không hiểu.
func test_tip_never_wanders() -> bool:
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			for size: int in [1, 2, 3]:
				var turn := Trip.trip(body)
				var state := turn.start({"size": size}, size)
				var tip := Tip.new()
				var came := ""
				var gained := true
				while state.groups[0].kin == "" and state.season < 20:
					var pick := _ask(tip, turn, state)
					var left := turn.kins.deed_left(state.groups[0], aim)
					var here := state.group_at
					ok(gained or pick != came, "%s đi %d con: mùa %d quay về %s mà chẳng được gì" % [aim, size, state.season, pick])
					var report := turn.play(state, pick)
					turn.kins.choose(state.groups[0], aim)
					gained = Tip._has(report, "eat") or Tip._has(report, "body") or turn.kins.deed_left(state.groups[0], aim) < left
					came = here if pick != here else ""
	return true


func test_tip_raises_a_lost_group_again() -> bool:
	for body: String in Trip.TRIPS:
		for kin: String in Trip.TRIPS[body]:
			for size: int in [1, 2, 3]:
				var turn := Trip.trip(body)
				var state := turn.start({"size": size, "body": body, "kin": kin, "aim": kin, "leader": "Dạt"})
				var spent := _follow(turn, state, kin, "nuôi lại %s từ %d con" % [kin, size])
				ok(spent <= 9, "Nuôi lại %s từ %d con mất %d mùa" % [kin, size, spent])
	return true


## Đi bừa vài mùa trước rồi mới hỏi, có khi đã mất đầu đàn.
func test_tip_works_midway() -> bool:
	for luck in 30:
		var body: String = Trips.ORDER[luck % 3]
		var aim: String = Trip.TRIPS[body][floori(luck / 3.0) % Trip.TRIPS[body].size()]
		var turn := Trip.trip(body)
		var dice := RandomNumberGenerator.new()
		dice.seed = luck
		var state := turn.start({}, luck)
		for season in 2 + luck % 9:
			var ways := turn.reach(state, 0).filter(func(id: String) -> bool: return turn.refusal(state, id) == "")
			ways.append(state.group_at)
			turn.play(state, ways[dice.randi() % ways.size()])
			turn.kins.choose(state.groups[0], aim)
		if not state.lost and not state.reached_nest:
			_follow(turn, state, aim, "thế bừa số %d, %s" % [luck, aim])
	return true


## Vừa lên phái xong thì mời dùng ngay chiêu mới, dù có đường khác bằng hoặc ngắn hơn một mùa.
func test_tip_invites_the_new_skill() -> bool:
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			for size: int in [1, 2]:
				var turn := Trip.trip(body)
				var state := turn.start({"size": size}, 5)
				var tip := Tip.new()
				while state.groups[0].kin == "" and state.season < 20:
					turn.play(state, _ask(tip, turn, state))
					turn.kins.choose(state.groups[0], aim)
				var pick := _ask(tip, turn, state)
				ok(Turn.SKILLS.has(pick) or turn.dash_via(state, 0, pick) != "", "%s đi %d con: vừa lên phái mà gợi ý bảo %s" % [aim, size, pick])
	return true


## Không còn đường nào thì phải nói thật, không chỉ bừa.
func test_tip_admits_defeat() -> bool:
	var turn := Turn.new("zone_1", "puzzle_1")
	var state := turn.start({"kin": Kins.LANCE})
	for season in 3:
		turn.play(state, "narrow_gap")
	var tip := Tip.new()
	ok(state.lost or _ask(tip, turn, state) == "" and tip.hopeless(), "hết đường mà vẫn gợi ý")
	return true


## Đứng giữa máy với nhau thì phải đợi. Đợi cái gì, mấy mùa thì nói rõ.
func test_tip_tells_what_to_wait_for() -> bool:
	var turn := Trip.trip("dome")
	var state := turn.start({"size": 4, "body": "dome", "kin": Kins.SHELL, "aim": Kins.SHELL, "leader": ""})
	state.groups[0].leader = ""
	state.groups[0].heir = 3
	var tip := Tip.new()
	_ask(tip, turn, state)
	ok("3 mùa" in tip.step(), "Đợi con kế thừa thì nói còn mấy mùa: " + tip.step())
	return true


func _ask(tip: Tip, turn: Turn, state: RunState) -> String:
	tip.forget()
	tip.ask(turn, state)
	while tip.thinking():
		tip.think()
	return tip.pick()


## Làm theo gợi ý tới khi xong. Trả về số mùa đã đi.
func _follow(turn: Turn, state: RunState, aim: String, where: String) -> int:
	var tip := Tip.new()
	var began := state.season
	for season in 40:
		tip.ask(turn, state)
		while tip.thinking():
			tip.think()
		var pick := tip.pick()
		if pick == "":
			ok(false, "%s: mùa %d không có gợi ý" % [where, state.season])
			return 99
		for line: String in [tip.plan(), tip.step()]:
			ok(line.length() > 20 and line.length() < 170 and not "[" in line and not "{" in line, "%s: lời gợi ý thiếu chữ hay dài quá: %s" % [where, line])
		# Đủ việc rồi mà còn rủ đi ăn thì người chơi không hiểu mình đang về nhà hay đi kiếm mồi
		if turn.board.is_trip() and turn.fit(state.groups[0]):
			ok(tip.reading().key != "eat_there", "%s: đủ con đủ phái rồi mà bước này lại nói tới mồi" % where)
		var report := turn.play(state, pick)
		ok(not report.is_empty(), "%s: gợi ý một nước không đi được, %s" % [where, pick])
		ok(not report.any(func(one: Dictionary) -> bool: return one.type == "attack"), "%s: theo gợi ý mà bị cắn" % where)
		turn.kins.choose(state.groups[0], aim)
		tip.played(pick)
		if state.reached_nest:
			return state.season - began
	ok(false, "%s: theo gợi ý 40 mùa mà chưa xong" % where)
	return 99


## Vừa mở lại ván đang dở, chưa kịp tính gì, thì góc trái vẫn hỏi được mà không gãy.
func test_asking_before_anything_is_ready() -> bool:
	equal(Tip.new().purpose(), "", "Chưa tính gì thì chưa biết nhắm tới việc nào")
	equal(Tip.new().step(), "", "Chưa tính gì thì chưa có bước nào")
	return true
