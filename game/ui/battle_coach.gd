class_name BattleCoach
extends RefCounted
## Người dẫn trong trận. Buổi tập thì chỉ rõ nên bấm lệnh gì. Trận thật thì chỉ nói nó vừa làm gì, và thua vì đâu.

var _seen: Dictionary[String, bool] = {}
## Mỗi đòn đã lấy đi mấy con khi mình đáp sai.
var _taken: Dictionary[String, int] = {}
var _late: int = 0


## Lệnh nên ra. Nhóm đỡ đòn này hết con rồi thì co lại cho đỡ đau, không thì gọi nhóm nào còn.
static func best(battle: BossBattle, state: BattleState) -> String:
	var open := battle.orders(state)
	for order: String in [battle.answer(state), Battle.HOLD, Battle.PRESS, Battle.FLANK]:
		if order in open:
			return order
	return Battle.NONE


## Lời trước một nhịp: [câu dẫn, việc cần làm, nút cần sáng].
## Lần đầu gặp một đòn thì nói rõ và chỉ nút. Từ lần hai chỉ nhắc nó đang làm gì, trừ khi người chơi hỏi.
func before(battle: BossBattle, state: BattleState, asked: bool) -> Array[String]:
	var order := best(battle, state)
	var fresh := not _seen.has(state.move)
	_seen[state.move] = true
	if not fresh and not asked:
		return [Words.of("battle", state.move + "_again"), Words.of("battle", "choose"), ""]
	var key := state.move + ("_tell" if order == battle.answer(state) else "_tell_hold")
	return [Words.of("battle", key), Words.of("battle", "do").replace("{order}", Words.of("battle", order)), order]


## Trận thật không mách lệnh, chỉ gọi tên cái dáng đang thấy.
func sign_of(state: BattleState) -> String:
	return Words.of("battle", state.move + "_sign")


func after(battle: BossBattle, state: BattleState, report: Dictionary) -> String:
	if report.countered:
		return Words.of("battle", "fired" if report.fired else report.move + "_blocked")
	var gone := _sum(report.lost)
	_taken[report.move] = _taken.get(report.move, 0) + gone
	_late += int(report.late)
	if report.late:
		return Words.of("battle", "late").replace("{n}", str(gone))
	# Đội chậm thì đừng khuyên vòng sườn, vì có muốn cũng không làm được
	var slow: bool = report.move == BossBattle.LUNGE and not battle.fast_enough(state, 0)
	var key := ("scraped" if gone == 0 else str(report.move) + "_hit") + ("_slow" if slow else "")
	return Words.of("battle", key).replace("{n}", str(gone)).replace("{order}", Words.of("battle", battle.boss.moves[report.move].answer))


## Một câu nói vì sao thua: đòn nào lấy nhiều quân nhất, và lúc đó nên làm gì.
func why(battle: BossBattle, state: BattleState) -> String:
	if _late * 3 >= state.beat:
		return Words.of("battle", "why_late").replace("{n}", str(_late))
	var worst := ""
	for move in _taken:
		if _taken[move] > 0 and (worst == "" or _taken[move] > _taken[worst]):
			worst = move
	if worst == "":
		return Words.of("battle", "why_soft")
	if worst == BossBattle.LUNGE and not battle.fast_enough(state, 0):
		return Words.of("battle", "why_slow")
	return Words.of("battle", "why_" + worst).replace("{n}", str(_taken[worst]))


func _sum(lost: Array) -> int:
	return lost.reduce(func(total: int, one: int) -> int: return total + one, 0)
