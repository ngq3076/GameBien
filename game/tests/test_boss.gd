extends TestCase
## Kẻ Nuốt: báo đòn trước, thắng nhờ đọc rồi đổi lệnh chứ không nhờ may.

const LANCE := "lance_fin"
const BONE := "bone_root"
const SHELL := "stone_shell"
## Đủ ba phái, xếp như lúc mới vào sân.
const RIGHT: Array[String] = [SHELL, LANCE, BONE]
## Không có con nào đủ nhanh để né cú lao. Trong game không xảy ra, vì đủ ba phái mới được vào tổ.
const SLOW: Array[String] = [BONE, SHELL, BONE]
const BATTLES := 150

var battle := BossBattle.new()
var _dice := RandomNumberGenerator.new()
## Rỗng là mỗi hàng bốn con.
var _sizes: Array[int] = []
var _shape: String = "crescent"


func test_every_move_is_told_first() -> bool:
	for seed_ in 40:
		var state := battle.line_up(RIGHT, seed_)
		var last := ""
		while not state.over:
			var told := state.move
			ok(battle.boss.moves.has(told), "Trước nhịp nào cũng phải biết đòn sắp ra")
			ok(told != last, "Không đòn nào ra hai nhịp liền")
			var rows := battle.threatened(state)
			ok(not Battle.LEADER_SKILL in battle.orders(state), "Dốc sức không phải là lệnh đáp đòn")
			var report := battle.play(state, Battle.PRESS if Battle.PRESS in battle.orders(state) else Battle.NONE)
			equal(report.move, told, "Đòn ra đúng như đã báo")
			for i in 3:
				var beside := [i - 1, i + 1].any(func(near_: int) -> bool: return near_ in rows and state.sides[0][near_].alive() == 0)
				ok(i in rows or report.lost[i] == 0 or beside, "Hàng không được báo thì không mất con nào, trừ khi hàng sát nó vừa vỡ")
			last = told
	return true


func test_the_right_answer_blunts_the_move() -> bool:
	for move: String in battle.boss.moves:
		var hurt := {}
		var seen := 0
		for seed_ in 60:
			var state := battle.line_up(RIGHT, seed_)
			if state.move != move:
				continue
			seen += 1
			for order: String in [battle.answer(state), Battle.NONE]:
				var trial := state.copy()
				var report := battle.play(trial, order)
				hurt[order] = hurt.get(order, 0.0) + _pool(state) - _pool(trial)
				equal(report.countered, order == battle.answer(state), "Biết mình đáp đúng hay sai")
				if order != Battle.NONE:
					equal(report.swallowed, 0, "Đáp đúng thì không ai bị nuốt")
		var answer: String = battle.boss.moves[move].answer
		ok(seen > 5 and hurt[answer] < hurt[""] * 0.4, "Đáp đúng đòn %s thì mất Máu chưa tới 40%%, đang là %s" % [move, hurt])
	return true


func test_reading_wins_and_luck_does_not() -> bool:
	for shape in battle.formations.names():
		_shape = shape
		ok(_wins(RIGHT, _read) >= 95, "Đọc đúng hết thì đội hình %s cũng phải thắng" % shape)
		var guess := _wins(RIGHT, _guess)
		ok(guess < 25, "Bấm bừa với đội hình %s phải thắng dưới 25%%, đang là %d" % [shape, guess])
		for order: String in [Battle.PRESS, Battle.HOLD, Battle.NONE]:
			var stubborn := _wins(RIGHT, func(_state: BattleState) -> String: return order)
			ok(stubborn < 35, "Cứ bấm mãi '%s' với đội hình %s phải thua là chính, đang thắng %d" % [order, shape, stubborn])
	_shape = "crescent"
	ok(_wins(RIGHT, _slip) - _wins(SLOW, _slip) >= 15, "Mang đủ ba phái phải dễ hơn rõ")
	return true


## Đội nào người chơi nuôi ra được cũng phải thắng nhờ đọc đòn, không nhờ phái mạnh sẵn.
func test_all_four_teams_are_fair() -> bool:
	_shape = "crescent"
	var slips: Array[int] = []
	for crawler: String in fighters_of("crawler"):
		for dome: String in fighters_of("dome"):
			var team: Array[String] = [dome, LANCE, crawler]
			ok(_wins(team, _read) >= 95, "Đọc đúng hết thì đội %s phải thắng" % [team])
			ok(_wins(team, _guess) < 25, "Bấm bừa mà đội %s vẫn thắng nhiều" % [team])
			for order: String in [Battle.PRESS, Battle.HOLD, Battle.NONE]:
				ok(_wins(team, func(_state: BattleState) -> String: return order) < 35, "Cứ bấm mãi '%s' mà đội %s vẫn thắng nhiều" % [order, team])
			slips.append(_wins(team, _slip))
	equal(slips.size(), 4, "Số đội")
	ok(slips.max() - slips.min() <= 25, "Bốn đội lệch nhau quá: %s" % [slips])
	return true


func fighters_of(body: String) -> Array:
	return DataFiles.read("kins").bodies[body].kins


## Nọc cũng phải theo luật chung: không kịp ra lệnh thì không chạm được vào nó.
func test_venom_needs_a_hit() -> bool:
	var team: Array[String] = ["venom_bloom", LANCE, BONE]
	var state := battle.line_up(team, 4)
	var foe: BattleState.Row = state.sides[1][0]
	var before := foe.pool
	battle.play(state, Battle.NONE)
	equal(foe.pool, before, "Khựng lại mà nọc vẫn ngấm, Máu của nó")
	return true


## Mỗi đội hình phải có một kiểu đòn mà nó đỡ giỏi nhất hoặc dở nhất, không thì chọn cũng như không.
func test_formations_matter() -> bool:
	var shapes := battle.formations
	equal(shapes.best_for(battle.boss.moves), "crescent", "Đội hình hợp với Kẻ Nuốt")
	var wins := {}
	for shape in shapes.names():
		_shape = shape
		wins[shape] = _wins(RIGHT, _slip)
	for shape: String in wins:
		ok(shape == "crescent" or wins["crescent"] > wins[shape], "Đọc sai ba phần mười thì Vành khuyên phải khá nhất: %s" % wins)
	ok(wins["crescent"] - wins["ball"] >= 10, "Chọn dở phải thấy khác: %s" % wins)
	_shape = "crescent"
	for shape in shapes.names():
		var all: Array[int] = [0, 1, 2]
		for row: String in ["front", "back", "all"]:
			ok(not shapes.struck(shape, all, row).is_empty(), "Đội hình %s, đòn vào %s phải trúng ai đó" % [shape, row])
	return true


## Mỗi lệnh là việc của một nhóm. Nhóm đó hết con thì lệnh mất theo, các lệnh kia vẫn còn, và trận vẫn chạy tiếp được.
func test_a_lost_group_takes_its_order_along() -> bool:
	var owners := {Battle.PRESS: "crawler", Battle.HOLD: "dome", Battle.FLANK: "glider"}
	for crawler: String in fighters_of("crawler"):
		for dome: String in fighters_of("dome"):
			var team: Array[String] = [dome, LANCE, crawler]
			for order: String in owners:
				var state := battle.line_up(team, 3)
				var place := team.find_custom(func(kin: String) -> bool: return kin in fighters_of(owners[order]))
				equal(battle.place_of(state, order), place, "Lệnh %s của đội %s là việc của chỗ" % [order, team])
				ok(order in battle.orders(state), "Đủ ba nhóm thì phải gọi được lệnh %s" % order)
				state.sides[0][place].pool = 0.0
				ok(not order in battle.orders(state), "Nhóm đó hết con mà vẫn gọi được lệnh %s" % order)
				for other: String in owners:
					ok(other == order or other in battle.orders(state), "Mất lệnh %s thì vẫn phải còn lệnh %s" % [order, other])
				var pool := _pool(state)
				ok(battle.play(state, order).is_empty() and _pool(state) == pool and state.beat == 0, "Bấm lệnh của nhóm đã mất thì không tính là một nhịp")
				ok(not battle.play(state, Battle.NONE).is_empty(), "Không bấm gì thì trận vẫn đi tiếp")
	return true


## Ba buổi tập ngắn: đòn ra đúng thứ tự, đáp sai hay chậm thì làm lại đòn đó, chỉ nhóm đã nuôi mới ra sân, không để lại gì.
func test_the_three_lessons() -> bool:
	battle.practice = true
	var teams := {"dome": [SHELL, "", ""], "glider": [SHELL, LANCE, ""], "crawler": [SHELL, LANCE, BONE]}
	var scripts := {"dome": ["sweep", "sweep"], "glider": ["lunge", "sweep", "lunge"], "crawler": ["gulp", "sweep", "gulp", "lunge"]}
	for body: String in teams:
		var lineages: Array[String] = []
		var sizes: Array[int] = []
		for kin: String in teams[body]:
			lineages.append(kin)
			sizes.append(4 if kin != "" else 0)
		var state := battle.line_up(lineages, 7, sizes, "crescent", body)
		var seen: Array[String] = []
		var beats := 0
		while not battle.lesson_done(state) and beats < 40:
			beats += 1
			equal(battle.waits(state), seen.is_empty(), "Buổi tập %s: chỉ lần đầu của đòn mới là nó đứng chờ" % body)
			var move := state.move
			var wanted := battle.answer(state)
			ok(wanted in battle.orders(state), "Buổi tập %s ra đòn %s mà không có nhóm nào đỡ" % [body, move])
			for order: String in battle.orders(state):
				ok(order == Battle.RETREAT or teams[body][battle.place_of(state, order)] != "", "Nhóm chưa nuôi mà gọi được lệnh %s" % order)
			# Nhịp nào cũng thử chậm một lần rồi mới đáp đúng
			battle.play(state, Battle.NONE)
			equal([state.move, battle.lesson_done(state)], [move, false], "Đáp chậm thì nó làm lại đúng đòn đó")
			var report := battle.play(state, wanted)
			ok(report.countered, "Đáp đúng thì phải biết là đúng")
			seen.append(move)
			equal(state.alive(0), sizes.reduce(func(sum: int, one: int) -> int: return sum + one, 0), "Tập xong một nhịp thì đầy lại, số con")
		equal(seen, scripts[body] as Array, "Thứ tự đòn của buổi tập %s" % body)
	battle.practice = false
	return true


## Không ra lệnh kịp thì chịu trọn đòn và không đánh được gì.
func test_being_late_costs() -> bool:
	var state := battle.line_up(RIGHT, 4)
	var foe: BattleState.Row = state.sides[1][0]
	var before := foe.pool
	var report := battle.play(state, Battle.NONE)
	ok(report.late and not report.countered, "Phải biết là chậm")
	equal(foe.pool, before, "Khựng lại thì Kẻ Nuốt không mất Máu, Máu")
	ok(battle.seconds_to_answer(state) > battle.boss.clock.pose, "Lúc đầu phải đủ thì giờ đọc")
	ok(battle.seconds_to_answer(state, true) > battle.seconds_to_answer(state), "Chọn thong thả thì có nhiều thì giờ hơn")
	foe.pool = foe.full() * 0.4
	ok(battle.seconds_to_answer(state) < battle.boss.clock.react, "Bị thương nặng thì nó dồn hơn")
	return true


## Dốc sức: chỉ sau khi đáp đúng, mỗi trận một lần, trúng thì mạnh hơn, đáp sai thì phí.
func test_fire_up() -> bool:
	var state := battle.line_up(RIGHT, 6)
	ok(not battle.fire_up(state), "Chưa đáp đúng đòn nào thì chưa Dốc sức được")
	battle.play(state, battle.answer(state))
	var plain := state.copy()
	ok(battle.fire_up(state) and not battle.fire_up(state), "Mỗi trận một lần")
	var strong := battle.play(state, _read(state))
	var usual := battle.play(plain, _read(plain))
	ok(strong.fired and strong.hurt > usual.hurt * 1.3, "Dốc sức phải mạnh hơn rõ: %.3f và %.3f" % [strong.hurt, usual.hurt])
	return true


## Buổi tập đánh bao lâu cũng không ai thắng ai thua.
func test_practice_leaves_nothing() -> bool:
	battle.practice = true
	var state := battle.line_up(RIGHT, 9)
	for beat in 60:
		battle.play(state, _guess(state))
		ok(not state.over, "Buổi tập không tự hết")
		equal(state.alive(0), 12, "Sau mỗi nhịp đội mượn đầy lại, số con")
	battle.practice = false
	return true


## Lệnh đúng. Nhóm đỡ đòn đó hết con rồi thì gọi nhóm nào còn.
func _read(state: BattleState) -> String:
	var open := battle.orders(state)
	for order: String in [battle.answer(state), Battle.HOLD, Battle.PRESS, Battle.FLANK]:
		if order in open:
			return order
	return Battle.NONE


## Mười đòn thì đọc đúng bảy.
func _slip(state: BattleState) -> String:
	return _read(state) if _dice.randf() < 0.7 else _guess(state)


func _guess(state: BattleState) -> String:
	var open := battle.orders(state)
	open.erase(Battle.RETREAT)
	battle.fire_up(state)
	return open[_dice.randi_range(0, open.size() - 1)] if not open.is_empty() else Battle.NONE


func _wins(team: Array[String], order: Callable) -> int:
	_dice.seed = 1
	var won := 0
	for seed_ in BATTLES:
		var state := battle.line_up(team, seed_, _sizes, _shape)
		while not state.over:
			var wanted: String = order.call(state)
			battle.play(state, wanted if wanted in battle.orders(state) else Battle.NONE)
		won += int(state.won)
	return roundi(100.0 * won / BATTLES)


func _pool(state: BattleState) -> float:
	return state.sides[0].reduce(func(sum: float, row: BattleState.Row) -> float: return sum + row.pool, 0.0)


## Làm theo nút Gợi ý thì phải thắng, và lời dẫn luôn chỉ vào nút bấm được.
func test_the_coach_wins() -> bool:
	var won := _wins(RIGHT, func(state: BattleState) -> String: return BattleCoach.best(battle, state))
	ok(won > 90, "Theo gợi ý phải thắng là chính, đang là %d" % won)
	for seed_ in 30:
		var state := battle.line_up(SLOW if seed_ % 2 else RIGHT, seed_)
		var coach := _coach()
		while not state.over:
			var words := coach.before(battle, state, true)
			ok(words[2] in battle.orders(state) or battle.orders(state) == [Battle.RETREAT], "Nút được chỉ phải bấm được")
			ok(not "[" in words[0] + words[1], "Lời dẫn không được thiếu chữ: " + words[0])
			ok(not "[" in coach.sign_of(battle, state), "Dấu hiệu phải có chữ")
			var pressed := Battle.PRESS if seed_ % 3 and Battle.PRESS in battle.orders(state) else Battle.NONE
			var told := coach.after(battle, state, battle.play(state, pressed))
			ok(not "[" in told and not "{" in told, "Lời sau nhịp không được thiếu chữ: " + told)
		var reason := coach.why(battle, state)
		ok(not "[" in reason and not "{" in reason, "Lý do thua không được thiếu chữ: " + reason)
	return true


func _coach() -> BattleCoach:
	var coach := BattleCoach.new()
	coach.names = {Battle.PRESS: "Dạt", Battle.HOLD: "Trôi", Battle.FLANK: "Khách"}
	return coach


## Buổi tập ngắn: đòn mới thì gọi đúng tên nhóm và chỉ đúng nút, đáp sai thì nói phải gọi ai và chỉ nút đó.
func test_the_coach_calls_by_name() -> bool:
	battle.practice = true
	for body: String in ["crawler", "dome", "glider"]:
		var state := battle.line_up(RIGHT, 3, [4, 4, 4], "crescent", body)
		var coach := _coach()
		var right := battle.answer(state)
		var words := coach.before(battle, state, false)
		ok(coach.names[right] in words[0], "Lời gọi phải có tên đầu đàn: " + words[0])
		equal(words[2], right, "Lần đầu thì chỉ đúng nút")
		var told := coach.after(battle, state, battle.play(state, Battle.HOLD if right == Battle.PRESS else Battle.PRESS))
		ok(Words.of("battle", right) in told, "Đáp sai thì nói phải bấm gì: " + told)
		equal(coach.before(battle, state, false)[2], right, "Làm lại thì lại chỉ nút")
		coach.after(battle, state, battle.play(state, right))
		equal(coach.before(battle, state, false)[2], "", "Đáp đúng rồi thì đòn sau tự nhận ra")
	battle.practice = false
	return true


## Nhóm đỡ đòn đó hết con thì nói thẳng là chịu, không xúi bấm nút đã tắt.
func test_the_coach_admits_a_lost_group() -> bool:
	for i in RIGHT.size():
		var body: String = {SHELL: "sweep", LANCE: "lunge", BONE: "gulp"}[RIGHT[i]]
		var state := battle.line_up(RIGHT, 5)
		state.sides[0][i].pool = 0.0
		state.move = body
		var coach := _coach()
		var caller: String = coach.names[battle.answer(state)]
		ok(not battle.can_call(state, battle.answer(state)), "Nhóm hết con thì không gọi được")
		ok(caller in coach.sign_of(battle, state), "Phải nói nhóm nào không còn: " + coach.sign_of(battle, state))
		var told := coach.after(battle, state, battle.play(state, Battle.NONE))
		ok(not "{" in told and not "[" in told, "Lời sau nhịp thiếu chữ: " + told)
	return true


## Đứng im thì thua, mà thua thì nhóm nào cũng còn một con. Đông hết cỡ vẫn phải biết đọc đòn mới thắng.
func test_losing_leaves_someone() -> bool:
	var state := battle.line_up(RIGHT, 2)
	while not state.over:
		battle.play(state, Battle.NONE)
	ok(not state.won, "Đứng im thì phải thua")
	ok(battle.survivors(state).all(func(many: int) -> bool: return many >= 1), "Nhóm nào cũng còn ít nhất một con")
	_sizes = [5, 5, 5] as Array[int]
	var guess := _wins(RIGHT, _guess)
	ok(guess < 45, "Đông hết cỡ mà bấm bừa vẫn phải thua là chính, đang thắng %d" % guess)
	_sizes = []
	return true
