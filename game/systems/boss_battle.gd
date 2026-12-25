class_name BossBattle
extends Battle
## Trận với Kẻ Nuốt: vẫn luật trận chung, nhưng nó báo đòn trước, và đàn đứng theo một đội hình đã chọn.
##
## state.move là đòn sắp ra. Mỗi đòn có đúng một lệnh đáp. Đáp đúng thì đòn gần như trượt và nó hở sườn.
## Đáp sai thì đánh cũng hụt bớt. Không kịp ra lệnh thì cả đàn khựng lại: không đánh được, và chịu trọn đòn.
## Mỗi lệnh là việc của một nhóm (boss.json, orders). Mất nhóm nào thì mất lệnh của nhóm đó.

const GULP := "gulp"
const SWEEP := "sweep"
const LUNGE := "lunge"

var boss: Dictionary = DataFiles.read("boss")
var formations := Formations.new()
## Buổi tập: sau mỗi nhịp hai bên đầy lại như cũ, nên không ai thắng, không ai thua.
var practice: bool = false
## Nhịp đang tính có được đáp đúng không.
var _answered: bool = false


func _init() -> void:
	# Đàn đã quen nhau từ lúc còn ba con, nên mất đồng đội thì hoảng chậm hơn trận thường
	rules.morale_loss = boss.morale_loss


func last_beat() -> int:
	return int(boss.beats)


## Ba nhóm ra trận đúng như lúc ở tổ, không bù con nào. Đông quá thì chỉ chừng ấy con vào được sân,
## phần còn lại ở nhà.
func muster(groups: Array[Dictionary]) -> Array[Dictionary]:
	var crew: Array[Dictionary] = []
	for group in groups:
		crew.append({"name": group.leader, "kin": group.kin, "size": mini(group.size, int(boss.row_most)), "home": maxi(0, group.size - int(boss.row_most))})
	return crew


## Xếp trận từ tên phái của ba chỗ đứng. sizes rỗng thì nhóm nào cũng bằng nhau. Chỗ nào chưa có nhóm thì tên phái
## rỗng, và để trống. lesson là buổi tập ngắn sau chuyến nuôi thân đó, đòn ra theo kịch bản.
func line_up(lineages: Array[String], seed_: int, sizes: Array[int] = [], shape: String = Formations.DEFAULT, lesson: String = "") -> BattleState:
	var state := BattleState.new()
	state.rng.seed = seed_
	state.shape = shape
	state.lesson = lesson
	for i in lineages.size():
		if lineages[i] == "":
			state.sides[0].append(BattleState.Row.new(fighters.cell(), 0))
		else:
			state.sides[0].append(BattleState.Row.new(fighters.lineage(lineages[i]), int(boss.row) if sizes.is_empty() else sizes[i]))
	var swallower := fighters.beast("swallower")
	swallower.health = float(boss.health)
	state.sides[1].append(BattleState.Row.new(swallower, 1))
	# Người chơi cầm lệnh, nên không bên nào tự vòng sườn
	state.auto_flank = [false, false]
	start(state)
	return state


func start(state: BattleState) -> void:
	super(state)
	_threaten(state)


## Dốc sức không phải là một lệnh đáp đòn, nên bấm riêng, xem fire_up().
func orders(state: BattleState) -> Array[String]:
	var found: Array[String] = []
	for order in super(state):
		if order != LEADER_SKILL and (not boss.orders.has(order) or _has_doer(state, order)):
			found.append(order)
	return found


## Lệnh này là việc của nhóm đứng ở chỗ nào, kể cả khi nhóm đó đã hết con. -1 là đội không có nhóm nào làm được.
func place_of(state: BattleState, order: String) -> int:
	var place := -1
	for i in state.sides[0].size():
		var row: BattleState.Row = state.sides[0][i]
		if row.count > 0 and row.stats.body == boss.orders.get(order, "?") and (place < 0 or row.alive() > 0):
			place = i
	return place


func _has_doer(state: BattleState, order: String) -> bool:
	var place := place_of(state, order)
	return place >= 0 and (state.sides[0][place] as BattleState.Row).alive() > 0


## Chỉ cần một nhóm còn đứng và đủ nhanh là vòng ra sau được. Cả đàn chậm không kéo nó lại.
func fast_enough(state: BattleState, side: int) -> bool:
	if side == 1:
		return super(state, side)
	var bar := _mean(state, 1, "speed") + float(rules.flank.faster)
	return state.standing(0).any(func(row: BattleState.Row) -> bool: return row.stats.speed > bar)


## Mỗi trận một lần, và chỉ ngay sau khi vừa đáp đúng một đòn.
func can_fire_up(state: BattleState) -> bool:
	return not state.over and state.opened and not state.skill_used


func fire_up(state: BattleState) -> bool:
	if not can_fire_up(state):
		return false
	state.skill_used = true
	state.fired_up = true
	return true


## Trong buổi tập ngắn, lần đầu gặp đòn mới thì nó đứng chờ, không có đồng hồ.
func waits(state: BattleState) -> bool:
	return state.lesson != "" and state.step == 0


func lesson_done(state: BattleState) -> bool:
	return state.lesson != "" and state.step >= (boss.lessons[state.lesson] as Array).size()


## Lệnh khắc được đòn sắp ra.
func answer(state: BattleState) -> String:
	return boss.moves[state.move].answer


## Người chơi có bao nhiêu giây để đáp đòn này. Nó bị thương nặng thì ra đòn dồn hơn.
func seconds_to_answer(state: BattleState, calm: bool = false) -> float:
	var foe: BattleState.Row = state.sides[1][0]
	var low := foe.pool / foe.full() <= float(boss.clock.low)
	return float(boss.clock.react_low if low else boss.clock.react) * (float(boss.clock.calm) if calm else 1.0)


## Những nhóm sắp trúng đòn, đếm theo chỗ đứng.
func threatened(state: BattleState) -> Array[int]:
	var places: Array[int] = []
	for i in state.sides[0].size():
		if state.sides[0][i].alive() > 0:
			places.append(i)
	return formations.struck(state.shape, places, boss.moves[state.move].row)


## Thêm vào chuyện của nhịp: move là đòn nó vừa ra, countered là mình đã đáp đúng, late là không kịp ra lệnh,
## fired là vừa Dốc sức trúng, lost là số con ngã ở từng nhóm, hurt là phần Máu nó mất, từ 0 tới 1.
func play(state: BattleState, order: String = NONE) -> Dictionary:
	var move := state.move
	var fired := state.fired_up
	var before: Array[int] = []
	for row: BattleState.Row in state.sides[0]:
		before.append(row.alive())
	var foe: BattleState.Row = state.sides[1][0]
	var health := foe.pool
	var report := super(state, order)
	if report.is_empty():
		return report
	report.move = move
	report.countered = order == boss.moves[move].answer
	report.late = order == NONE
	report.fired = fired and report.countered
	report.lost = []
	for i in before.size():
		report.lost.append(maxi(0, before[i] - state.sides[0][i].alive()))
	report.hurt = (health - foe.pool) / foe.full()
	state.opened = report.countered
	state.fired_up = false
	state.step += int(state.lesson != "" and report.countered)
	if practice:
		_refill(state)
	if not state.over:
		_threaten(state)
	return report


func _refill(state: BattleState) -> void:
	for side in 2:
		state.morale[side] = float(rules.morale)
		for row: BattleState.Row in state.sides[side]:
			row.pool = row.full()
	state.beat = 1
	state.over = false
	state.won = false
	state.swallowed = 0
	state.skill_used = false
	# Tập thì lúc nào cũng phải bấm được nút đang được dạy, nên không ai phải nghỉ
	state.rest = [0, 0]


## Còn mấy con ở mỗi nhóm khi trận xong. Thua thì nhóm nào cũng còn ít nhất một con chạy thoát.
func survivors(state: BattleState) -> Array[int]:
	var found: Array[int] = []
	for row: BattleState.Row in state.sides[0]:
		found.append(maxi(1, row.alive()))
	return found


## Xáo các đòn rồi ra lần lượt, đòn nào hay dùng thì có nhiều lượt hơn. Không đòn nào ra hai nhịp liền.
## Buổi tập ngắn thì theo kịch bản, đáp đúng mới sang đòn kế, nên một đòn ra liền mấy nhịp là chuyện thường.
func _threaten(state: BattleState) -> void:
	if state.lesson != "":
		var script: Array = boss.lessons[state.lesson]
		state.move = script[mini(state.step, script.size() - 1)]
		return
	var other := func(name_: String) -> bool: return name_ != state.move
	if not state.moves_left.any(other):
		state.moves_left.clear()
		for name_: String in boss.moves:
			for i in int(boss.moves[name_].often):
				state.moves_left.append(name_)
	var open := state.moves_left.filter(other)
	state.move = open[state.roll_index(open.size())]
	state.moves_left.erase(state.move)


func _share(state: BattleState, row: BattleState.Row, at: int) -> float:
	var place := state.sides[0].find(row)
	if place < 0:
		return super(state, row, at)
	# Hàm Cát rình cả trận chỉ để chờ lúc nó hở sườn
	var pounce := float(boss.pounce) if _answered and row.stats.lineage == "sand_maw" else 1.0
	return formations.deal(state.shape, place) * pounce


func _aim(state: BattleState, live: Array[Array], side: int, order: String) -> Blow:
	var move: Dictionary = boss.moves[state.move]
	var answered: bool = order == move.answer
	if side == 0:
		_answered = answered
		var mine := super(state, live, side, order)
		# Thân nó to nên nọc ngấm chậm. Đánh hụt thì nọc cũng hụt theo
		mine.sting = float(boss.sting) * (1.0 if answered else (0.0 if order == NONE else float(boss.clumsy)))
		if order == NONE:
			mine.hurt = 0.0
			mine.grabbed = 0.0
		elif not answered:
			mine.hurt *= float(boss.clumsy)
		else:
			mine.hurt *= float(boss.opening) * (float(rules.leader_skill) if state.fired_up else 1.0)
		return mine
	var blow := Blow.new()
	var struck := threatened(state)
	blow.target = state.sides[0][struck[0]]
	var power := _power(state, side, order) * float(move.power) * (float(boss.missed) if answered else 1.0)
	power *= formations.taken(state.shape, move.kind)
	# Đòn quét thì ai cũng trúng trọn. Đòn dồn vào một chỗ thì các nhóm đứng chung chỗ đó chia nhau
	var split := 1.0 if move.row == "all" else 1.0 / struck.size()
	var shield := _shield(state, 0, order)
	for row: BattleState.Row in live[0]:
		var hit := state.sides[0].find(row) in struck
		blow.spread.append(_damage(live[1][0].stats, row.stats, 1, state.beat) * power * split * _felt(state, row, 0, shield) if hit else 0.0)
	return blow


## Nó chỉ nuốt khi ra đòn nuốt, và chỉ khi chưa bị chặn họng. Nhóm đông nhất ở chỗ bị nuốt mất con trước.
func _swallow(state: BattleState, _live: Array[Array], order: String) -> int:
	var move: Dictionary = boss.moves[state.move]
	if order == move.answer or int(move.swallow) == 0:
		return 0
	var many := maxi(0, int(move.swallow) + int(formations.shapes[state.shape].swallow))
	var gone := 0
	while gone < many:
		var struck := threatened(state)
		if struck.is_empty():
			break
		struck.sort_custom(func(a: int, b: int) -> bool: return state.sides[0][a].alive() > state.sides[0][b].alive())
		gone += _eat_from(state, state.sides[0][struck[0]], 1)
	return gone
