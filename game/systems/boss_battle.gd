class_name BossBattle
extends Battle
## Trận với Kẻ Nuốt: vẫn luật trận ba hàng, nhưng nó báo đòn trước một nhịp.
##
## state.move là đòn sắp ra, có sẵn trước khi người chơi ra lệnh. Mỗi đòn có đúng một lệnh đáp.
## Đáp đúng thì đòn gần như trượt và nó hở sườn trong nhịp đó.

const GULP := "gulp"
const SWEEP := "sweep"
const LUNGE := "lunge"

var boss: Dictionary = DataFiles.read("boss")


func last_beat() -> int:
	return int(boss.beats)


## Ba nhóm đã về tổ thành ba hàng ra trận. Ở tổ nhóm nào thiếu thì đẻ bù cho đủ một hàng,
## nhóm nào đông hơn thì được giữ phần hơn. Nhóm chưa vào phái thì nhận phái hợp với chỗ đứng.
func muster(groups: Array[Dictionary]) -> Array[Dictionary]:
	var crew: Array[Dictionary] = []
	for i in groups.size():
		var group := groups[i]
		crew.append({"name": group.leader if group.size > 0 else "", "kin": group.kin if group.kin != "" and group.size > 0 else boss.places[i],
			"size": clampi(group.size, int(boss.row), int(boss.row_most))})
	return crew


## Xếp trận từ tên phái của ba hàng, từ trước ra sau. sizes rỗng thì hàng nào cũng bằng nhau.
func line_up(lineages: Array[String], seed_: int, sizes: Array[int] = []) -> BattleState:
	var state := BattleState.new()
	state.rng.seed = seed_
	for i in lineages.size():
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


## Lệnh khắc được đòn sắp ra.
func answer(state: BattleState) -> String:
	return boss.moves[state.move].answer


## Những hàng của mình sắp trúng đòn, đếm từ 0 là hàng trước.
func threatened(state: BattleState) -> Array[int]:
	var found: Array[int] = []
	for row in state.standing(0):
		found.append(state.sides[0].find(row))
	match boss.moves[state.move].row:
		"front": return [found[0]]
		"back": return [found[-1]]
	return found


## Thêm vào chuyện của nhịp: move là đòn nó vừa ra, countered là mình đã đáp đúng,
## lost là số con ngã ở từng hàng của mình, hurt là phần Máu nó mất, từ 0 tới 1.
func play(state: BattleState, order: String = NONE) -> Dictionary:
	var move := state.move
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
	report.lost = []
	for i in before.size():
		report.lost.append(maxi(0, before[i] - state.sides[0][i].alive()))
	report.hurt = (health - foe.pool) / foe.full()
	if not state.over:
		_threaten(state)
	return report


## Xáo ba đòn rồi ra lần lượt, xáo lại khi hết. Không đòn nào ra hai nhịp liền.
func _threaten(state: BattleState) -> void:
	if state.moves_left.is_empty():
		state.moves_left.assign(boss.moves.keys())
	var open := state.moves_left.filter(func(name_: String) -> bool: return name_ != state.move)
	state.move = open[state.roll_index(open.size())]
	state.moves_left.erase(state.move)


func _aim(state: BattleState, live: Array[Array], side: int, order: String) -> Blow:
	var move: Dictionary = boss.moves[state.move]
	var answered: bool = order == move.answer
	if side == 0:
		var mine := super(state, live, side, order)
		mine.hurt *= float(boss.opening) if answered else 1.0
		return mine
	var blow := Blow.new()
	blow.target = live[0][-1 if move.row == "back" else 0]
	var power := _power(state, side, order) * float(move.power) * (float(boss.missed) if answered else 1.0)
	var shield := _shield(state, 0, order)
	for row: BattleState.Row in live[0]:
		var hit: bool = move.row == "all" or row == blow.target
		blow.spread.append(_damage(live[1][0].stats, row.stats, 1, state.beat) * power * _felt(state, row, 0, shield) if hit else 0.0)
	return blow


## Nó chỉ nuốt khi ra đòn nuốt, và chỉ khi chưa bị chặn họng.
func _swallow(state: BattleState, _live: Array[Array], order: String) -> int:
	var move: Dictionary = boss.moves[state.move]
	return 0 if order == move.answer else _gulp(state, int(move.swallow))
