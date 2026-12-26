class_name BossBattle
extends Battle
## Trận với Kẻ Nuốt: vẫn luật trận chung, nhưng nó báo đòn trước, và đàn đứng theo một đội hình đã chọn.
##
## state.move là đòn sắp ra. Mỗi lệnh gọi một nhóm (boss.json, orders) xông lên đỡ. Đỡ được bao nhiêu phần thì tùy thân của
## nhóm đó và chỗ nó đang đứng (systems/cover.gd). Phần đỡ được càng lớn thì mình càng ít đau và đánh trả càng mạnh.
## Không kịp ra lệnh thì cả đàn khựng lại: không đánh được, và chịu trọn đòn.
##
## Con số nào cũng tính bằng sáu chỉ số (data/stats.json): Công của mình với Thủ của nó, Thủ của mình với Công của nó,
## Né và Lý trí của mình với Lý trí của nó, Sinh sản thì nở thêm con ngay trong trận.

const GULP := "gulp"
const SWEEP := "sweep"
const LUNGE := "lunge"
## Ghi vào danh sách lệnh của trận mỗi khi Dốc sức, để dựng lại đúng trận.
const FIRE := "fire"

var boss: Dictionary = DataFiles.read("boss")
var cover := Cover.new()
var formations := cover.formations
## Buổi tập: sau mỗi nhịp hai bên đầy lại như cũ, nên không ai thắng, không ai thua.
var practice: bool = false

func last_beat() -> int:
	return int(boss.beats)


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
			var stats := fighters.lineage(lineages[i])
			stats.health = float(boss.cell)
			state.sides[0].append(BattleState.Row.new(stats, int(boss.row) if sizes.is_empty() else sizes[i]))
		state.broods.append(0.0)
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
		if order != LEADER_SKILL and (not boss.orders.has(order) or can_call(state, order)):
			found.append(order)
	return found


## Lệnh này gọi nhóm đứng ở chỗ nào, kể cả khi nhóm đó đã hết con. Hai nhóm cùng thân thì gọi nhóm đỡ đòn sắp ra tốt hơn.
## -1 là đội không có nhóm nào làm được.
func place_of(state: BattleState, order: String) -> int:
	var place := -1
	var most := -1.0
	for i in state.sides[0].size():
		var row: BattleState.Row = state.sides[0][i]
		if row.count > 0 and row.stats.body == boss.orders.get(order, "?"):
			var worth := (1.0 + part_at(state, i)) if row.alive() > 0 else 0.0
			if worth > most:
				place = i
				most = worth
	return place


## Nhóm làm lệnh này còn con nào không.
func can_call(state: BattleState, order: String) -> bool:
	var place := place_of(state, order)
	return place >= 0 and (state.sides[0][place] as BattleState.Row).alive() > 0


## Nhóm nào còn con thì gọi được, không phải nghỉ giữa hai nhịp.
func can_flank(state: BattleState, side: int) -> bool:
	return side == 0 and can_call(state, FLANK)


## Nhóm đứng ở chỗ này chặn được mấy phần của đòn sắp ra.
func part_at(state: BattleState, place: int) -> float:
	var row: BattleState.Row = state.sides[0][place]
	if row.alive() == 0:
		return 0.0
	return cover.at(state.shape, state.move, place, row.stats.body, row.stats.lineage, float(foe_of(state).speed)).part * (float(boss.guessed[1]) if guessed(state, row.stats.body) else 1.0)


## Một lệnh gọi hai nhịp liền thì Kẻ Nuốt đoán ra, gọi nữa chỉ đỡ được một phần nhỏ. Đủ ba thân mà đọc đúng đòn thì không
## bao giờ gặp, vì nó không ra một đòn hai nhịp liền. Luật này để bấm mãi một nút không thắng được.
func guessed(state: BattleState, body: String) -> bool:
	return not practice and state.called_beats >= int(boss.guessed[0]) and boss.orders.get(state.called, "") == body


## Lệnh này chặn được mấy phần của đòn sắp ra.
func part_of(state: BattleState, order: String) -> float:
	return part_at(state, place_of(state, order)) if boss.orders.has(order) and can_call(state, order) else 0.0


## Số của Kẻ Nuốt lúc này. Máu xuống thấp thì nó nổi điên.
func foe_of(state: BattleState) -> Dictionary:
	return cover.foe("swallower", raging(state))


func raging(state: BattleState) -> bool:
	var foe: BattleState.Row = state.sides[1][0]
	return foe.pool <= foe.full() * float(cover.stats.foes.swallower.rage.below)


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


## Lệnh chặn được nhiều nhất đòn sắp ra. Nhóm đúng thân không còn thì là nhóm gượng đỡ, không ai đỡ nổi thì rỗng.
func answer(state: BattleState) -> String:
	var best := NONE
	for order: String in boss.orders:
		if part_of(state, order) > part_of(state, best) + 0.001:
			best = order
	return best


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


## Đánh một nhịp. Trả về chuyện đã xảy ra: move là đòn nó vừa ra, part là phần mình chặn được, countered là đã gọi đúng nhóm,
## late là không kịp ra lệnh, fired là vừa Dốc sức trúng, lost và born là số con ngã và nở ở từng nhóm, swallowed là số con
## bị nuốt, hurt là phần Máu nó mất, từ 0 tới 1. Lệnh không ra được thì trả về rỗng và trận đứng yên.
func play(state: BattleState, order: String = NONE) -> Dictionary:
	if state.over or (order != NONE and not order in orders(state)):
		return {}
	if order == RETREAT:
		return super(state, order)
	var move := state.move
	var part := part_of(state, order)
	var countered := order != NONE and part > 0.0 and is_equal_approx(part, part_of(state, answer(state)))
	var fired := state.fired_up and countered
	var foe: BattleState.Row = state.sides[1][0]
	var health := foe.pool
	var before: Array[int] = []
	for row: BattleState.Row in state.sides[0]:
		before.append(row.alive())
	state.beat += 1
	# Đúng nhóm mà lại đứng sẵn đúng chỗ thì không ai gọi nó cũng tự đỡ được một phần
	var kept := maxf(part, _own_cover(state))
	state.called_beats = state.called_beats + 1 if order == state.called else 1
	state.called = order
	var struck := threatened(state)
	var them := foe_of(state)
	# Hai bên ra đòn cùng lúc: tính xong cả hai rồi mới trừ Máu
	var given := 0.0 if order == NONE else _dealt(state, kept, them) * (float(rules.leader_skill) if fired else 1.0)
	_take(state, struck, kept, them)
	var gulped := _swallow_up(state, struck, kept, them)
	foe.pool = maxf(0.0, foe.pool - given)
	var lost: Array[int] = []
	for i in before.size():
		lost.append(maxi(0, before[i] - state.sides[0][i].alive()))
	var gone: int = lost.reduce(func(sum: int, one: int) -> int: return sum + one, 0)
	state.morale[0] -= float(boss.morale_loss) * gone / state.brought(0) * (1.0 - Cover.share(_calm(state), float(them.reason)))
	var report := {"move": move, "order": order, "part": kept, "countered": countered, "late": order == NONE, "fired": fired, "lost": lost,
		"born": _breed(state), "swallowed": gulped, "hurt": (health - foe.pool) / foe.full(), "water": state.water}
	state.opened = countered
	state.fired_up = false
	state.step += int(state.lesson != "" and countered)
	if state.morale[0] <= 0.0 or state.beat >= last_beat() or foe.alive() == 0 or state.alive(0) == 0:
		_finish(state)
	if practice:
		_refill(state)
	if not state.over:
		state.water = state.roll_water()
		_threaten(state)
	return report


## Làm lại một bước đã ghi trong ván lưu: một lệnh, hoặc một lần Dốc sức.
func redo(state: BattleState, order: String) -> Dictionary:
	if order == FIRE:
		fire_up(state)
		return {}
	return play(state, order)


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
	state.broods.fill(0.0)
	state.called = NONE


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


## Chỉ thắng khi nó gục. Hết nhịp hay đàn bỏ chạy đều là thua.
func _finish(state: BattleState) -> void:
	state.over = true
	state.won = not state.retreated and state.alive(1) == 0


func _own_cover(state: BattleState) -> float:
	for i in state.sides[0].size():
		var row: BattleState.Row = state.sides[0][i]
		if row.alive() > 0 and not guessed(state, row.stats.body):
			var one := cover.at(state.shape, state.move, i, row.stats.body, row.stats.lineage, float(foe_of(state).speed))
			if one.whole and one.near:
				return float(boss.own)
	return 0.0


## May rủi của một đòn, quanh 1.
func _luck(state: BattleState) -> float:
	return 1.0 + float(boss.luck) * (2.0 * state.roll_luck() - 1.0)


## Đàn đánh trả bao nhiêu. Đỡ được càng nhiều thì nó hở càng rộng.
func _dealt(state: BattleState, part: float, them: Dictionary) -> float:
	var force := 0.0
	var venom := 0.0
	for i in state.sides[0].size():
		var row: BattleState.Row = state.sides[0][i]
		if row.alive() == 0:
			continue
		var one := row.alive() * Cover.share(cover.point(row.stats.lineage, "attack"), float(them.armor)) * formations.deal(state.shape, i)
		# Hàm Cát rình cả trận chỉ để chờ lúc nó hở sườn
		if row.stats.lineage == "sand_maw" and part >= 0.8:
			one *= float(boss.pounce)
		force += one
		if row.stats.lineage == "venom_bloom":
			venom = float(boss.sting[0]) + float(boss.sting[1]) * part
	return force * float(boss.force) * (float(boss.clumsy) + float(boss.opening) * part) * (1.0 + float(rules.current) * state.water * 0.5) * _luck(state) + venom


## Đòn của nó. Quét thì ai cũng trúng trọn, đòn dồn vào một chỗ thì các nhóm đứng chung chỗ đó chia nhau.
func _take(state: BattleState, struck: Array[int], part: float, them: Dictionary) -> void:
	var move: Dictionary = boss.moves[state.move]
	var power := float(move.power) * formations.taken(state.shape, move.kind) * _luck(state) * (1.0 - float(boss.blunt) * part)
	for i in struck:
		var row: BattleState.Row = state.sides[0][i]
		var felt := power / (1.0 if move.row == "all" else float(struck.size()))
		felt *= 1.0 - Cover.share(cover.point(row.stats.lineage, "armor"), float(them.attack))
		felt *= 1.0 - Cover.share(cover.point(row.stats.lineage, "dodge"), float(them.reason))
		row.pool = maxf(0.0, row.pool - felt)


## Cú nuốt lấy sống vài con ở chỗ nó nhắm, nhóm đông nhất mất trước. Con nào né giỏi thì trượt khỏi miệng nó.
func _swallow_up(state: BattleState, struck: Array[int], part: float, them: Dictionary) -> int:
	var move: Dictionary = boss.moves[state.move]
	if int(move.swallow) == 0:
		return 0
	var many := int(maxf(0.0, float(move.swallow) + float(formations.shapes[state.shape].swallow)) * (1.0 - part) + state.roll_luck())
	var gone := 0
	for i in many:
		var open := struck.filter(func(at: int) -> bool: return state.sides[0][at].alive() > 0)
		if open.is_empty():
			break
		open.sort_custom(func(a: int, b: int) -> bool: return state.sides[0][a].alive() > state.sides[0][b].alive())
		var row: BattleState.Row = state.sides[0][open[0]]
		if state.roll_luck() > Cover.share(cover.point(row.stats.lineage, "dodge"), float(them.reason)):
			gone += _eat_from(state, row, 1)
			row.pool = row.alive() * float(row.stats.health)
	return gone


## Nhóm nào Sinh sản giỏi thì cứ vài nhịp lại nở bù một con đã mất. Không bao giờ đông hơn lúc vào trận.
func _breed(state: BattleState) -> Array[int]:
	var born: Array[int] = []
	for i in state.sides[0].size():
		var row: BattleState.Row = state.sides[0][i]
		var had := row.alive()
		if had > 0:
			state.broods[i] += Cover.share(cover.point(row.stats.lineage, "brood"), float(boss.birth))
			if state.broods[i] >= 1.0:
				state.broods[i] -= 1.0
				row.heal(float(row.stats.health))
		born.append(row.alive() - had)
	return born


## Lý trí của cả đàn, tính theo quân lúc vào trận.
func _calm(state: BattleState) -> float:
	var total := 0.0
	for row: BattleState.Row in state.sides[0]:
		if row.count > 0:
			total += row.count * cover.point(row.stats.lineage, "reason")
	return total / state.brought(0)
