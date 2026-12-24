extends TestCase
## Kẻ Nuốt: báo đòn trước, thắng nhờ đọc rồi đổi lệnh chứ không nhờ may.

const LANCE := "lance_fin"
const BONE := "bone_root"
## Mũi Lao đứng giữa, Rễ Xương che trước và hồi Máu ở sau.
const RIGHT: Array[String] = [BONE, LANCE, BONE]
## Không có con nào đủ nhanh để né cú lao.
const SLOW: Array[String] = [BONE, BONE, BONE]
const BATTLES := 300

var battle := BossBattle.new()
var _dice := RandomNumberGenerator.new()
## Rỗng là mỗi hàng bốn con.
var _sizes: Array[int] = []


func test_every_move_is_told_first() -> bool:
	for seed_ in 40:
		var state := battle.line_up(RIGHT, seed_)
		var last := ""
		while not state.over:
			var told := state.move
			ok(battle.boss.moves.has(told), "Trước nhịp nào cũng phải biết đòn sắp ra")
			ok(told != last, "Không đòn nào ra hai nhịp liền")
			var rows := battle.threatened(state)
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
	var read := _wins(RIGHT, _read)
	var slow := _wins(SLOW, _read)
	ok(read > 80, "Đọc đòn phải thắng trên 80%%, đang là %d" % read)
	ok(slow > 60, "Mang sai phái mà đọc giỏi vẫn thắng quá nửa, đang là %d" % slow)
	ok(read - slow >= 15, "Mang đúng phái phải dễ hơn rõ, đang là %d và %d" % [read, slow])
	for team: Array[String] in [RIGHT, SLOW]:
		var guess := _wins(team, _guess)
		ok(guess < 20, "Bấm bừa phải thắng dưới 20%%, đang là %d" % guess)
		for order: String in [Battle.PRESS, Battle.HOLD]:
			var stubborn := _wins(team, func(_state: BattleState) -> String: return order)
			ok(stubborn < 35, "Cứ bấm mãi %s phải thua là chính, đang thắng %d" % [order, stubborn])
	return true


func _read(state: BattleState) -> String:
	var wanted := battle.answer(state)
	return wanted if wanted in battle.orders(state) else Battle.HOLD


func _guess(state: BattleState) -> String:
	var open := battle.orders(state)
	open.erase(Battle.RETREAT)
	return open[_dice.randi_range(0, open.size() - 1)]


func _wins(team: Array[String], order: Callable) -> int:
	_dice.seed = 1
	var won := 0
	for seed_ in BATTLES:
		var state := battle.line_up(team, seed_, _sizes)
		while not state.over:
			battle.play(state, order.call(state))
		won += int(state.won)
	return roundi(100.0 * won / BATTLES)


func _pool(state: BattleState) -> float:
	return state.sides[0].reduce(func(sum: float, row: BattleState.Row) -> float: return sum + row.pool, 0.0)


## Làm theo nút Gợi ý thì phải thắng, và lời dẫn luôn chỉ vào nút bấm được.
func test_the_coach_wins() -> bool:
	for team: Array[String] in [RIGHT, SLOW]:
		var won := _wins(team, func(state: BattleState) -> String: return BattleCoach.best(battle, state))
		ok(won > (80 if team == RIGHT else 60), "Theo gợi ý phải thắng là chính, đang là %d" % won)
	for seed_ in 30:
		var state := battle.line_up(SLOW if seed_ % 2 else RIGHT, seed_)
		var coach := BattleCoach.new()
		while not state.over:
			var words := coach.before(battle, state, true)
			ok(words[2] in battle.orders(state), "Nút được chỉ phải bấm được")
			ok(not "[" in words[0] + words[1], "Lời dẫn không được thiếu chữ: " + words[0])
			var told := coach.after(battle, state, battle.play(state, Battle.PRESS))
			ok(not "[" in told and not "{" in told, "Lời sau nhịp không được thiếu chữ: " + told)
		var reason := coach.why(battle, state)
		ok(not "[" in reason and not "{" in reason, "Lý do thua không được thiếu chữ: " + reason)
	return true


## Ba nhóm về tổ thành ba hàng: giữ tên và phái, thiếu quân thì được bù, đông hơn thì có lợi mà không thắng sẵn.
func test_the_flock_musters() -> bool:
	var groups: Array[Dictionary] = [RunState.new_group("nest", 7), RunState.new_group("nest", 2), RunState.new_group("nest", 0)]
	groups[0].leader = "Trôi"
	groups[0].kin = LANCE
	groups[2].leader = "Khách"
	groups[2].kin = LANCE
	var crew := battle.muster(groups)
	equal(crew.map(func(row: Dictionary) -> int: return row.size), [5, 4, 4], "Số con mỗi hàng")
	equal([crew[0].name, crew[0].kin], ["Trôi", LANCE], "Đầu đàn và phái đi theo nhóm")
	equal(crew[1].kin, LANCE, "Chưa có phái thì nhận phái hợp với chỗ đứng")
	equal([crew[2].name, crew[2].kin], ["", BONE], "Nhóm đã mất thì thay bằng nhóm mới, không giữ tên người đã chết")
	var full: Array[int] = [5, 5, 5]
	for team: Array[String] in [RIGHT, SLOW]:
		_sizes = full
		var guess := _wins(team, _guess)
		ok(guess < 45, "Đông hết cỡ mà bấm bừa vẫn phải thua là chính, đang thắng %d" % guess)
		ok(_wins(team, _read) > 80, "Đông quân mà đọc đúng thì phải thắng")
		_sizes = []
	return true
