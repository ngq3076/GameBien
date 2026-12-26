extends TestCase
## Kẻ Nuốt: báo đòn trước, thắng nhờ đọc rồi đổi lệnh chứ không nhờ may.

const LANCE := "lance_fin"
const BONE := "bone_root"
const SHELL := "stone_shell"
## Đủ ba thân, đứng đúng chỗ ở Ba hàng: Trườn mũi, Vòm giữa, Lướt đuôi.
const RIGHT: Array[String] = [BONE, SHELL, LANCE]
## Cũng ba nhóm đó mà đứng sai chỗ.
const WRONG: Array[String] = [LANCE, BONE, SHELL]
## Không có Lướt, phải gượng đỡ cú lao.
const SLOW: Array[String] = [BONE, SHELL, "venom_bloom"]
const BATTLES := 150

var battle := BossBattle.new()
var _dice := RandomNumberGenerator.new()
## Rỗng là mỗi hàng bốn con.
var _sizes: Array[int] = []
var _shape: String = "ranks"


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
				ok(i in rows or report.lost[i] == 0, "Nhóm không được báo thì không mất con nào")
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
			for order: String in [battle.boss.moves[move].answer, Battle.NONE]:
				var trial := state.copy()
				var report := battle.play(trial, order)
				hurt[order] = hurt.get(order, 0.0) + _pool(state) - _pool(trial)
				equal(report.countered, order == battle.answer(state), "Biết mình đáp đúng hay sai")
				if order != Battle.NONE:
					ok(report.part >= 0.99 and report.swallowed <= 1, "Đúng nhóm, đúng chỗ thì chặn trọn, đang là %.2f, bị nuốt %d" % [report.part, report.swallowed])
		var answer: String = battle.boss.moves[move].answer
		ok(seen > 5 and hurt[answer] < hurt[""] * 0.4, "Đáp đúng đòn %s thì mất Máu chưa tới 40%%, đang là %s" % [move, hurt])
	return true


func test_reading_wins_and_luck_does_not() -> bool:
	for shape in battle.formations.names():
		_shape = shape
		var right := _best(RIGHT, shape)
		ok(_wins(right, _read) >= 95, "Đứng đúng chỗ, đọc đúng hết thì đội hình %s cũng phải thắng" % shape)
		var guess := _wins(right, _guess)
		ok(guess < 15, "Bấm bừa với đội hình %s phải thắng dưới 15%%, đang là %d" % [shape, guess])
		for order: String in [Battle.PRESS, Battle.HOLD, Battle.NONE]:
			var stubborn := _wins(right, func(_state: BattleState) -> String: return order)
			ok(stubborn < 15, "Cứ bấm mãi '%s' với đội hình %s phải thua, đang thắng %d" % [order, shape, stubborn])
	_shape = "ranks"
	# Đông nhất, gọi được hai nhóm Trườn thay nhau, mà bấm mãi một nút thì vẫn thua
	_sizes = [5, 5, 5] as Array[int]
	for team: Array[String] in [RIGHT, [BONE, "sand_maw", LANCE] as Array[String], ["sand_maw", SHELL, LANCE] as Array[String]]:
		for order: String in [Battle.PRESS, Battle.HOLD, Battle.FLANK]:
			var stubborn := _wins(team, func(state: BattleState) -> String: return order if order in battle.orders(state) else Battle.NONE)
			ok(stubborn < 10, "Năm con mỗi nhóm mà bấm mãi '%s' với đội %s phải thua, đang thắng %d" % [order, team, stubborn])
	_sizes = []
	ok(_wins(RIGHT, _slip) - _wins(SLOW, _slip) >= 15, "Mang đủ ba thân phải dễ hơn rõ")
	return true


## Chỗ đứng phải có nghĩa: đọc đúng hết mà xếp sai chỗ thì vẫn thua, đổi hình cho hợp thì lại thắng.
func test_places_decide() -> bool:
	_shape = "ranks"
	ok(_wins(WRONG, _read) <= 10, "Ba hàng xếp ngược mà đọc đúng hết vẫn thắng")
	_shape = "crescent"
	ok(_wins(WRONG, _read) >= 95, "Vành trăng hợp với cách đứng đó thì phải thắng")
	_shape = "ranks"
	return true


## Đội nào người chơi mang ra được cũng phải thắng nhờ đọc đòn, không nhờ dạng mạnh sẵn.
func test_all_four_teams_are_fair() -> bool:
	var slips: Array[int] = []
	for crawler: String in fighters_of("crawler"):
		for dome: String in fighters_of("dome"):
			var team: Array[String] = [crawler, dome, LANCE]
			ok(_wins(team, _read) >= 95, "Đọc đúng hết thì đội %s phải thắng" % [team])
			ok(_wins(team, _guess) < 15, "Bấm bừa mà đội %s vẫn thắng nhiều" % [team])
			slips.append(_wins(team, _slip))
	equal(slips.size(), 4, "Số đội")
	ok(slips.max() - slips.min() <= 25, "Bốn đội lệch nhau quá: %s" % [slips])
	return true


## Hai nhóm cùng thân: vẫn đánh được, lệnh gọi nhóm đỡ đòn đó tốt hơn, và đòn thiếu thân thì có kẻ gượng đỡ.
func test_two_groups_of_one_body() -> bool:
	var team: Array[String] = [BONE, "sand_maw", SHELL]
	var state := battle.line_up(team, 3)
	state.move = "gulp"
	equal(battle.place_of(state, Battle.PRESS), 0, "Cú nuốt gọi nhóm Trườn đứng mũi, chỗ")
	state.move = "lunge"
	equal([battle.answer(state), battle.boss.moves.lunge.stand_in], [Battle.HOLD, "dome"], "Không có Lướt thì Vòm gượng đỡ cú lao")
	ok(is_equal_approx(battle.part_of(state, Battle.HOLD), battle.boss.half), "Gượng đỡ thì chỉ được một phần")
	state.sides[0][0].pool = 0.0
	state.move = "gulp"
	equal(battle.place_of(state, Battle.PRESS), 1, "Nhóm đứng mũi hết con thì gọi nhóm Trườn còn lại, chỗ")
	_sizes = [5, 5, 5] as Array[int]
	var door := _wins(team, _read)
	ok(door >= 20 and door <= 95, "Thiếu hẳn Lướt mà đông và đọc giỏi thì vẫn còn cửa thắng, nhưng không chắc, đang là %d" % door)
	_sizes = []
	return true


## Phép tính chung, và ba con số đã chốt của Kẻ Nuốt lúc nổi điên.
func test_the_small_numbers() -> bool:
	var cover := battle.cover
	equal([Cover.share(2, 2), Cover.share(3, 1), Cover.share(0, 8), Cover.share(200, 200)], [0.5, 0.75, 0.0, 0.5], "Số mình chia tổng hai số")
	for kin: String in cover.stats.kins:
		equal(cover.points(kin).reduce(func(sum: int, one: int) -> int: return sum + one, 0), 15, "Tổng điểm của %s" % kin)
		ok(cover.points(kin).min() >= 1, "%s có chỉ số bằng 0" % kin)
	var state := battle.line_up(RIGHT, 1)
	equal([battle.foe_of(state).attack, battle.foe_of(state).speed], [6, 8], "Kẻ Nuốt lúc đầu: Công, Tốc độ")
	state.sides[1][0].pool *= 0.49
	equal([battle.foe_of(state).attack, battle.foe_of(state).speed, battle.foe_of(state).armor], [7, 9, 3], "Kẻ Nuốt dưới nửa máu: Công, Tốc độ, Thủ")
	return true


## Đứng đúng chỗ, đúng thân thì chặn trọn. Xa một chỗ thì tùy Tốc độ, càng xa càng kém. Mỗi hình chia việc một khác.
func test_cover_by_place() -> bool:
	var cover := battle.cover
	for at: Array in [["ranks", "gulp", 0, "crawler", BONE, 1.0], ["ranks", "sweep", 1, "dome", SHELL, 1.0], ["ranks", "lunge", 2, "glider", LANCE, 1.0],
			["ranks", "lunge", 0, "dome", SHELL, 0.0958], ["ranks", "gulp", 0, "dome", SHELL, 0.0], ["ranks", "lunge", 1, "glider", LANCE, 0.7895]]:
		var got: float = cover.at(at[0], at[1], at[2], at[3], at[4], 8.0).part
		ok(absf(got - float(at[5])) < 0.001, "%s, %s, chỗ %d, %s: chặn %.4f, phải là %.4f" % [at[0], at[1], at[2], at[4], got, at[5]])
	ok(cover.at("ranks", "gulp", 2, "crawler", BONE, 8.0).part < cover.at("ranks", "gulp", 1, "crawler", BONE, 8.0).part, "Càng xa càng khó tới kịp")
	equal([cover.duty("ranks", 0), cover.duty("crescent", 2), cover.duty("ball", 1)], [["gulp"], ["sweep", "lunge"], ["gulp", "lunge"]], "Việc của ba chỗ")
	return true


## Ba nhóm này xếp vào chỗ hợp nhất của đội hình đó.
func _best(team: Array[String], shape: String) -> Array[String]:
	var crew: Array[Dictionary] = []
	for kin in team:
		crew.append({"body": battle.fighters.lineage(kin).body, "kin": kin, "size": 4})
	var found: Array[String] = []
	for one in battle.cover.best_places(shape, crew):
		found.append(one.kin)
	return found


func fighters_of(body: String) -> Array:
	return DataFiles.read("kins").bodies[body].kins


## Nọc cũng phải theo luật chung: không kịp ra lệnh thì không chạm được vào nó.
func test_venom_needs_a_hit() -> bool:
	var team: Array[String] = [BONE, "venom_bloom", LANCE]
	var state := battle.line_up(team, 4)
	var foe: BattleState.Row = state.sides[1][0]
	var before := foe.pool
	battle.play(state, Battle.NONE)
	equal(foe.pool, before, "Khựng lại mà nọc vẫn ngấm, Máu của nó")
	return true


## Chọn hình phải thấy khác, và đòn vào đâu cũng phải trúng ai đó.
func test_formations_matter() -> bool:
	var shapes := battle.formations
	var wins := {}
	for shape in shapes.names():
		_shape = shape
		wins[shape] = _wins(_best(RIGHT, shape), _slip)
	ok(wins.ranks - wins.ball >= 15 and wins.scatter - wins.wedge >= 10, "Chọn hình nào cũng như nhau: %s" % wins)
	_shape = "ranks"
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
			var team: Array[String] = [crawler, dome, LANCE]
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
	var teams := {"dome": ["", SHELL, ""], "glider": ["", SHELL, LANCE], "crawler": [BONE, SHELL, LANCE]}
	var scripts := {"dome": ["sweep", "sweep"], "glider": ["lunge", "sweep", "lunge"], "crawler": ["gulp", "sweep", "gulp", "lunge"]}
	for body: String in teams:
		var lineages: Array[String] = []
		var sizes: Array[int] = []
		for kin: String in teams[body]:
			lineages.append(kin)
			sizes.append(4 if kin != "" else 0)
		var state := battle.line_up(lineages, 7, sizes, "ranks", body)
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
		var state := battle.line_up(RIGHT, 3, [4, 4, 4], "ranks", body)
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
		var right: String = battle.boss.moves[body].answer
		var caller: String = coach.names[right]
		ok(not battle.can_call(state, right) and battle.answer(state) != right, "Nhóm hết con thì không gọi được")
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
	ok(guess < 30, "Đông hết cỡ mà bấm bừa vẫn phải thua là chính, đang thắng %d" % guess)
	_sizes = []
	return true
