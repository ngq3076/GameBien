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
			var report := battle.play(state, Battle.PRESS)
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


func _read(state: BattleState) -> String:
	var wanted := battle.answer(state)
	return wanted if wanted in battle.orders(state) else Battle.HOLD


## Mười đòn thì đọc đúng bảy.
func _slip(state: BattleState) -> String:
	return _read(state) if _dice.randf() < 0.7 else _guess(state)


func _guess(state: BattleState) -> String:
	var open := battle.orders(state)
	open.erase(Battle.RETREAT)
	battle.fire_up(state)
	return open[_dice.randi_range(0, open.size() - 1)]


func _wins(team: Array[String], order: Callable) -> int:
	_dice.seed = 1
	var won := 0
	for seed_ in BATTLES:
		var state := battle.line_up(team, seed_, _sizes, _shape)
		while not state.over:
			battle.play(state, order.call(state))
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
		var coach := BattleCoach.new()
		while not state.over:
			var words := coach.before(battle, state, true)
			ok(words[2] in battle.orders(state), "Nút được chỉ phải bấm được")
			ok(not "[" in words[0] + words[1], "Lời dẫn không được thiếu chữ: " + words[0])
			ok(not "[" in coach.sign_of(state), "Dấu hiệu phải có chữ")
			var told := coach.after(battle, state, battle.play(state, Battle.PRESS if seed_ % 3 else Battle.NONE))
			ok(not "[" in told and not "{" in told, "Lời sau nhịp không được thiếu chữ: " + told)
		var reason := coach.why(battle, state)
		ok(not "[" in reason and not "{" in reason, "Lý do thua không được thiếu chữ: " + reason)
	return true


## Ra trận đúng những con đã nuôi: không bù, đông quá thì để lại nhà, thua thì nhóm nào cũng còn một con.
func test_the_flock_musters() -> bool:
	var groups: Array[Dictionary] = [RunState.new_group("nest", 7), RunState.new_group("nest", 4), RunState.new_group("nest", 5)]
	for i in 3:
		groups[i].leader = ["Trôi", "Dạt", "Khách"][i]
		groups[i].kin = RIGHT[i]
	var crew := battle.muster(groups)
	equal(crew.map(func(row: Dictionary) -> int: return row.size), [5, 4, 5], "Số con vào sân")
	equal(crew.map(func(row: Dictionary) -> int: return row.home), [2, 0, 0], "Số con ở nhà")
	equal([crew[0].name, crew[0].kin], ["Trôi", SHELL], "Đầu đàn và phái đi theo nhóm")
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
