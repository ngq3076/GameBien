class_name BattleCoach
extends RefCounted
## Người dẫn trong trận. Buổi tập thì chỉ rõ nên bấm lệnh gì. Trận thật thì chỉ nói nó vừa làm gì, và thua vì đâu.

## Mỗi lệnh gọi nhóm nào: {lệnh: tên đầu đàn}.
var names: Dictionary[String, String] = {}
var _seen: Dictionary[String, bool] = {}
## Vừa đáp sai hay đáp chậm trong buổi tập ngắn, nên phải chỉ nút lần nữa.
var _again: bool = false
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


## Lời trước một nhịp của buổi tập: [câu dẫn, việc cần làm, nút cần sáng].
## Lần đầu gặp một đòn, hay vừa đáp sai, thì nói rõ và chỉ nút. Không thì chỉ nhắc nó đang làm gì, trừ khi được hỏi.
func before(battle: BossBattle, state: BattleState, asked: bool) -> Array[String]:
	var order := best(battle, state)
	var fresh := battle.waits(state) if state.lesson != "" else not _seen.has(state.move)
	_seen[state.move] = true
	if not fresh and not asked and not _again:
		return [_say(state.move + "_again", battle, state), _say("choose_fast" if state.lesson != "" else "choose", battle, state), ""]
	var key := state.move + ("_call" if state.lesson != "" else "_tell")
	if not battle.can_call(state, battle.answer(state)):
		key = state.move + "_alone"
	elif order != battle.answer(state):
		key = "flank_resting"
	return [_say(key, battle, state), Words.of("battle", "do").format({"order": Words.of("battle", order)}), order]


## Trận thật không mách lệnh, chỉ gọi tên cái dáng đang thấy. Nhóm đỡ đòn đó hết con thì nói thẳng.
func sign_of(battle: BossBattle, state: BattleState) -> String:
	return _say(state.move + ("_sign" if battle.can_call(state, battle.answer(state)) else "_alone"), battle, state)


func after(battle: BossBattle, state: BattleState, report: Dictionary) -> String:
	_again = state.lesson != "" and not report.countered
	if report.countered:
		return Words.of("battle", "fired" if report.fired else report.move + "_blocked")
	var gone := _sum(report.lost)
	_taken[report.move] = _taken.get(report.move, 0) + gone
	_late += int(report.late)
	var words := {"n": gone, "move": report.move}
	if _again:
		return _say("lesson_late" if report.late else "lesson_miss", battle, state, words)
	if not battle.can_call(state, battle.boss.moves[report.move].answer):
		return _say("gone_hit", battle, state, words)
	if report.late:
		return _say("late" if gone > 0 else "late_none", battle, state, words)
	return _say("scraped" if gone == 0 else str(report.move) + "_hit", battle, state, words)


## Một câu nói vì sao thua: đòn nào lấy nhiều quân nhất, và lúc đó nên làm gì.
func why(battle: BossBattle, state: BattleState) -> String:
	if _late * 3 >= state.beat:
		return Words.of("battle", "why_late").format({"n": _late})
	var worst := ""
	for move in _taken:
		if _taken[move] > 0 and (worst == "" or _taken[move] > _taken[worst]):
			worst = move
	if worst == "":
		return Words.of("battle", "why_soft")
	var alone := not battle.can_call(state, battle.boss.moves[worst].answer)
	return _say("why_gone" if alone else "why_" + worst, battle, state, {"n": _taken[worst], "move": worst})


## Điền tên nhóm, tên lệnh và tên đòn vào câu. move trong words là đòn đang nói tới, không có thì là đòn sắp ra.
func _say(key: String, battle: BossBattle, state: BattleState, words: Dictionary = {}) -> String:
	var move: String = words.get("move", state.move)
	var order: String = battle.boss.moves[move].answer
	return Words.of("battle", key).format(words).format({"name": names.get(order, ""), "order": Words.of("battle", order),
		"blow": Words.of("blow", move), "look": Words.of("board", move + "_look")})


func _sum(lost: Array) -> int:
	return lost.reduce(func(total: int, one: int) -> int: return total + one, 0)
