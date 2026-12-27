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
## Mất mấy con dù đã gọi đúng nhóm.
var _weak: int = 0
var _bodies: Dictionary = DataFiles.read("kins").bodies


## Lệnh nên ra: nhóm chặn được nhiều nhất. Không ai chặn được thì gọi nhóm nào còn, đánh trả được chừng nào hay chừng ấy.
static func best(battle: BossBattle, state: BattleState) -> String:
	var open := battle.orders(state)
	for order: String in [battle.answer(state), Battle.HOLD, Battle.PRESS, Battle.FLANK]:
		if order != Battle.NONE and order in open:
			return order
	return Battle.NONE


## Lệnh của thân đỡ trọn được đòn này.
static func _right(battle: BossBattle, move: String) -> String:
	return battle.boss.moves[move].answer


## Lời trước một nhịp của buổi tập: [câu dẫn, việc cần làm, nút cần sáng].
## Lần đầu gặp một đòn, hay vừa đáp sai, thì nói rõ và chỉ nút. Không thì chỉ nhắc nó đang làm gì, trừ khi được hỏi.
func before(battle: BossBattle, state: BattleState, asked: bool) -> Array[String]:
	var order := best(battle, state)
	var fresh := battle.waits(state) if state.lesson != "" else not _seen.has(state.move)
	_seen[state.move] = true
	if not fresh and not asked and not _again:
		return [_say(state.move + "_again", battle, state), _say("choose_fast" if state.lesson != "" else "choose", battle, state), ""]
	var key := state.move + ("_call" if state.lesson != "" else "_tell")
	if not battle.can_call(state, _right(battle, state.move)):
		key = _alone(battle, state)
	elif order != _right(battle, state.move):
		key = "far_call"
	return [_say(key, battle, state), Words.fill(Words.of("battle", "do"), {"order": Words.of("battle", order)}), order]


## Trận thật không mách lệnh, chỉ gọi tên cái dáng đang thấy. Nhóm đỡ đòn đó hết con thì nói thẳng còn ai gượng đỡ.
func sign_of(battle: BossBattle, state: BattleState) -> String:
	return _say(state.move + "_sign" if battle.can_call(state, _right(battle, state.move)) else _alone(battle, state), battle, state)


func _alone(battle: BossBattle, state: BattleState) -> String:
	return state.move + ("_bare" if battle.answer(state) == Battle.NONE else "_alone")


func after(battle: BossBattle, state: BattleState, report: Dictionary) -> String:
	_again = state.lesson != "" and not report.countered
	var gone := _sum(report.lost)
	var words := {"n": gone, "move": report.move, "part": roundi(100.0 * float(report.part))}
	if report.countered:
		if report.fired:
			return Words.of("battle", "fired")
		if report.part >= 0.8:
			return Words.of("battle", report.move + "_blocked")
		_weak += gone
		words.gone = Words.fill(Words.of("battle", "partial_gone" if gone > 0 else "partial_none"), words)
		words.name = names.get(report.order, "")
		return _say("partial", battle, state, words)
	_taken[report.move] = _taken.get(report.move, 0) + gone
	_late += int(report.late)
	if _again:
		return _say("lesson_late" if report.late else "lesson_miss", battle, state, words)
	if not battle.can_call(state, _right(battle, report.move)):
		return _say("gone_hit", battle, state, words)
	if report.late:
		return _say("late" if gone > 0 else "late_none", battle, state, words)
	return _say("scraped" if gone == 0 else str(report.move) + "_hit", battle, state, words)


## Một câu nói vì sao thua: đòn nào lấy nhiều quân nhất, và lúc đó nên làm gì. Gọi đúng mà vẫn mất nhiều là tại chỗ đứng.
func why(battle: BossBattle, state: BattleState) -> String:
	if _late * 3 >= state.beat:
		return Words.fill(Words.of("battle", "why_late"), {"n": _late})
	var worst := ""
	for move in _taken:
		if _taken[move] > 0 and (worst == "" or _taken[move] > _taken[worst]):
			worst = move
	if _weak > 0 and (worst == "" or _weak >= _taken[worst]):
		return Words.fill(Words.of("battle", "why_place"), {"n": _weak})
	if worst == "":
		return Words.of("battle", "why_soft")
	var alone := not battle.can_call(state, _right(battle, worst))
	return _say("why_gone" if alone else "why_" + worst, battle, state, {"n": _taken[worst], "move": worst})


## Điền tên nhóm, tên lệnh và tên đòn vào câu. move trong words là đòn đang nói tới, không có thì là đòn sắp ra.
## Đội không mang thân đó thì gọi bằng tên thân.
func _say(key: String, battle: BossBattle, state: BattleState, words: Dictionary = {}) -> String:
	var move: String = words.get("move", state.move)
	var order := _right(battle, move)
	var owner: String = names.get(order, _bodies[battle.boss.orders[order]].name)
	var other := battle.answer(state)
	return Words.fill(Words.of("battle", key), words.merged({"name": names.get(other, "") if key == "far_call" else owner, "right": owner, "other": names.get(other, ""),
		"order": Words.of("battle", order), "blow": Words.of("blow", move), "look": Words.of("board", move + "_look")}))


func _sum(lost: Array) -> int:
	return lost.reduce(func(total: int, one: int) -> int: return total + one, 0)
