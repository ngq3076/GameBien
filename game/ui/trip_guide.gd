class_name TripGuide
extends RefCounted
## Người dẫn đường của một chuyến nuôi: chuyện gì vừa xảy ra hoặc vì sao, rồi làm gì, và đúng một chỗ được chỉ.
##
## Chỉ đọc trạng thái. Chỗ được chỉ lấy từ đường Gợi ý đã tính, nên không bao giờ dắt vào chỗ bị cắn khi còn nước khác.
## Chữ nằm ở nhóm "trip_guide" trong text_vi.json.

## Loại nước đi trong Gợi ý (Tip.reading) thuộc câu mời nào. Không có ở đây thì là "do_go".
const DO := {"home": "do_home", "in": "do_home", "hide": "do_hide", "dash": "do_dash", "dash_over": "do_dash",
	"eat_here": "do_eat_here", "eat_there": "do_eat_there", "past_asleep": "do_past", "dodge": "do_dodge",
	"toward": "do_toward", "go": "do_aside"}

var by_touch: bool = false
## Chuyện của mùa vừa rồi, rỗng là không có gì đáng nói. Hai chuyện cùng lúc thì giữ chuyện gấp hơn.
var _news: String = ""
var _rank: int = 0
var _bites: int = 0


## Lùi mùa hay đi lại từ đầu thì chuyện vừa rồi coi như chưa xảy ra.
func forget() -> void:
	_news = ""
	_rank = 0
	_bites = 0


## Gọi sau mỗi mùa, với trạng thái đã tính xong.
func note(turn: Turn, state: RunState, report: Array[Dictionary]) -> void:
	_news = ""
	_rank = 0
	var group := state.groups[0]
	for one in report:
		match one.type:
			"attack":
				_bites = one.lost
				_tell("leader_gone" if one.leader != "" else ("shielded" if one.blocked else "bitten"), 9)
			"kin":
				_tell("shed", 8)
			"heir":
				_tell("heir_" + str(one.why), 7)
			"venom":
				_tell("venom_far", 5)
			"scared":
				_tell("venom_cowed" if (one.path as Array).is_empty() else "venom_done", 6)
			"clean", "seal", "trap":
				_tell(str(one.type) + ("_done" if _worked(turn, state, report, one.type) else "_far"), 6)
			"move":
				if one.via != "":
					_tell("dash_done" if _was_awake(state, report, one.via) else "dash_far", 6)
			"split":
				if one.size == int(turn.board.data.need) and group.kin == "":
					_tell("enough", 3)
				elif one.size == int(turn.hunters.kinds.first_cell.max):
					_tell("full", 2)
	if state.season == 1 and state.hunters.any(func(hunter: Dictionary) -> bool: return hunter.rest > 50):
		_tell("asleep", 1)


func _tell(what: String, rank: int) -> void:
	if rank > _rank:
		_news = what
		_rank = rank


## Lúc nhóm vọt qua thì ở ô này có bầy đói nằm không. Bầy đi sau đàn, nên nó có thể vừa rời ô đó.
func _was_awake(state: RunState, report: Array[Dictionary], area: String) -> bool:
	return Hunters.hungry(state.hunter_in(area)) or report.any(func(one: Dictionary) -> bool:
		return one.type == "hunter" and one.from == area and not one.path.is_empty())


## Chiêu vừa dùng có cứu đàn khỏi chuyện gì không.
func _worked(turn: Turn, state: RunState, report: Array[Dictionary], skill: String) -> bool:
	match skill:
		Turn.TRAP:
			return report.any(func(one: Dictionary) -> bool: return one.type == "caught")
		Turn.SEAL:
			return report.any(func(one: Dictionary) -> bool: return one.type == "dazed")
	return state.hunters.any(func(hunter: Dictionary) -> bool: return turn.board.distance(hunter.at, state.group_at) <= 1)


## tip là đường đã tính sẵn cho mùa này. bitten là {nhóm sẽ bị cắn nếu đi nước đang xem: tên đầu đàn sẽ chết, rỗng là không}.
## Trả về line (vì sao), task (làm gì), at (chỗ được chỉ), skill (nút chiêu có phải sáng lên không).
func advise(turn: Turn, state: RunState, tip: Tip, bitten: Dictionary = {}) -> Dictionary:
	var now := tip.reading()
	var words := _words(turn, state)
	var skill := Turn.SKILLS.has(tip.best())
	var line := _news if _news != "" else _stage(turn, state, tip, now)
	var task := "think"
	if not now.is_empty():
		words.merge({"place": now.words.place, "food": now.words.n, "next": now.words.next})
		if _news == "shed" and (skill or str(now.key).begins_with("dash")):
			task = "use_" + str(state.groups[0].kin)
		elif skill:
			task = "do_skill"
		else:
			var here: bool = tip.best() == state.group_at and now.key != "eat_here"
			task = "do_stay" if here else str(DO.get(now.key, "do_go"))
	if not bitten.is_empty():
		words.who = bitten.values()[0]
		line = "danger_leader" if words.who != "" else "danger"
		task = "danger_do"
	return {"line": _say(line, words) if line != "wait" else _wait(now), "task": _say(task, words),
		"at": tip.best() if not skill else "", "skill": skill}


## Không có chuyện gì mới thì nói đang ở việc nào, vì sao phải làm.
func _stage(turn: Turn, state: RunState, tip: Tip, now: Dictionary) -> String:
	var group := state.groups[0]
	var resting: bool = group.at == turn.board.data.nest
	if state.season == 0:
		return "out_again" if group.kin != "" else "out_" + str(turn.board.data.body)
	if group.leader == "":
		return "heir_nest" if resting else "heir"
	if resting and not turn.fit(group):
		return "rest_body" if group.body == "" else ("rest_few" if group.size < int(turn.board.data.need) else "rest_kin")
	if str(now.get("key", "")).begins_with("wait"):
		return "wait"
	if group.body == "":
		return "body"
	var awake := state.hunters.any(func(hunter: Dictionary) -> bool: return Hunters.hungry(hunter))
	if turn.fit(group):
		return "home_awake" if awake else "home"
	if group.kin == "" and (group.size >= int(turn.board.data.need) or tip.purpose() != "feed"):
		return "deed_" + turn.kins.next_kin(group)
	return "feed_awake" if awake else "feed"


## Phải đợi thì dùng luôn câu của Gợi ý, vì nó đã nói rõ đợi cái gì và mấy mùa.
func _wait(now: Dictionary) -> String:
	var line := Words.of("tip", "step_" + str(now.key)).format(now.words)
	return line.left(1).to_upper() + line.substr(1)


func _words(turn: Turn, state: RunState) -> Dictionary:
	var group := state.groups[0]
	var kins := turn.kins
	var need := int(turn.board.data.need)
	var body: String = turn.board.data.get("body", group.body)
	var words := {"name": group.leader, "size": int(group.size), "need": need, "few": need - int(group.size), "bites": _bites,
		"tired": int(group.tired), "lost": state.fallen[-1].name if not state.fallen.is_empty() else "",
		"skill": Words.of("skill", group.kin) if group.kin != "" else ""}
	words.n = int(group.heir) if group.leader == "" else (kins.body_left(group, body) if group.body == "" and body != "" else kins.deed_left(group))
	if body != "":
		words.merge({"body": kins.rules.bodies[body].name, "home": MapTour.places_left(turn, group, body) if group.body == "" else Words.of("tip", "home_" + body)})
	for hunter in state.hunters:
		words.merge({"rest": int(hunter.rest), "den": turn.board.areas[hunter.at].name}, true)
	return words


## Thế cờ: nói cái đích, báo trước lúc sắp bị cắn, và chỉ mách nước khi đã lùi lại nhiều lần.
func advise_puzzle(turn: Turn, state: RunState, level: String, kin: String, bitten: Dictionary, stuck: bool) -> Dictionary:
	var line := "goal"
	if not bitten.is_empty():
		line = "danger"
	elif stuck:
		line = "%s_%s" % [level, kin]
	elif state.season == 0:
		line = kin
	elif state.total() >= int(turn.board.data.need):
		line = "home"
	return {"line": Words.of("puzzle", line), "task": Words.by_hand("puzzle", "pick", by_touch),
		"at": turn.board.data.nest if line == "home" else "", "skill": false}


## Bốn việc của chuyến: {text, done, now (đang sáng), have, all (đếm mùa, 0 là khỏi đếm)}. tip cho biết đang nhắm việc nào trước.
static func tasks(turn: Turn, state: RunState, tip: Tip = null) -> Array[Dictionary]:
	var group := state.groups[0]
	var kins := turn.kins
	var body: String = turn.board.data.body
	var need := int(turn.board.data.need)
	var all := int(kins.rules.bodies[body].seasons) * (kins.rules.bodies[body].home as Array).size()
	var found: Array[Dictionary] = [
		{"text": Words.of("trip_guide", "task_body"), "done": group.body != "", "have": all - kins.body_left(group, body), "all": all},
		{"text": Words.of("trip_guide", "task_kin"), "done": group.kin != "", "have": 0, "all": 0},
		{"text": Words.of("trip_guide", "task_feed"), "done": group.size >= need, "have": 0, "all": 0},
		{"text": Words.of("trip_guide", "task_home"), "done": state.reached_nest, "have": 0, "all": 0}]
	if group.kin != "":
		found[1].text = Words.of("trip_guide", "task_kin_done").replace("{kin}", kins.rules[group.kin].name)
	elif group.aim != "":
		found[1].merge({"text": Words.of("trip_guide", "task_kin_" + str(group.aim)), "all": kins.deed_all(group.aim),
			"have": kins.deed_all(group.aim) - kins.deed_left(group, group.aim)}, true)
	var lit := -1
	for i in found.size():
		found[i].now = false
		found[i].text = found[i].text.replace("{body}", kins.rules.bodies[body].name).replace("{need}", str(need)).replace("{place}", turn.board.areas[turn.board.data.nest].name)
		if lit < 0 and not found[i].done:
			lit = i
	if lit == 1 and not found[2].done and tip != null and tip.purpose() == "feed":
		lit = 2
	if lit >= 0:
		found[lit].now = true
	return found


func _say(key: String, words: Dictionary) -> String:
	return Words.by_hand("trip_guide", key, by_touch).format(words)
