class_name Guide
extends RefCounted
## Người dẫn đường: nhìn ván đang tới đâu rồi chọn nói câu nào, việc kế là gì, chỉ vào chỗ nào.
##
## Chỉ đọc trạng thái, không đổi luật. Chữ nằm ở nhóm "guide" và "task" trong text_vi.json.
## Bài đố ở Khe Thứ Hai không bị nói lời giải ngay: nói cái đích trước, kẹt lâu mới chỉ rõ dần.

const DOOR := "stone_door"
const GAP := "second_gap"
const SHELF := "moss_shelf"
const EAT := "eat"

var eaten: int = 0
## Đã mấy mùa không tới được chỗ nào mới. Càng lâu thì lời dẫn càng rõ.
var stalled: int = 0
var been: Dictionary[String, bool] = {}
## Câu nào về chuyện đủ con đã nói rồi, mỗi câu chỉ nói một lần trong một ván (D-095).
var told: Array[String] = []
var _bitten: String = ""
var _fed: bool = false
var _full: String = ""


## Gọi sau mỗi mùa, với đúng những gì luật vừa báo về.
func note(state: RunState, report: Array[Dictionary]) -> void:
	var here := state.group_at
	stalled = stalled + 1 if been.has(here) else 0
	been[here] = true
	_bitten = ""
	_fed = false
	_full = ""
	var moods: Dictionary[String, String] = {}
	for one in report:
		match one.type:
			"eat":
				eaten += 1
				_fed = true
			"hunter":
				moods[one.id] = one.mood
			"attack":
				stalled += 2
				_bitten = "bitten_path" if moods.get(one.id, "") == "return" else "bitten"


## line: câu dẫn. task: việc cần làm. at: ô nên bấm, "eat" là con mồi gần nhất, rỗng là không chỉ. see: ô phải nằm trong màn hình.
func advise(turn: Turn, state: RunState) -> Dictionary:
	var now := _beat(turn, state)
	if now.at != "" and now.at != EAT and not _safe(turn, state, now.at):
		now.at = ""
	# Nói tới bầy chắn khe thì phải thấy được bầy đó trên màn hình
	now.see = GAP if now.task == "lure" and state.group_at == DOOR else now.at
	if _bitten != "":
		now.line = _bitten
	elif _why_full(turn, state) != "":
		now.line = _full
	return now


## Đàn đủ con mà mồi vẫn còn: vừa ăn xong thì nói vì sao không thêm con nữa. Câu giữ nguyên tới hết mùa đó.
func _why_full(turn: Turn, state: RunState) -> String:
	if _full == "" and _fed and state.group_size >= int(turn.hunters.kinds.first_cell.max):
		for key: String in ["full", "full_eat"]:
			if key not in told:
				told.append(key)
				_full = key
				break
	return _full


func _beat(turn: Turn, state: RunState) -> Dictionary:
	var here := state.group_at
	if eaten < 2:
		return _say("hungry" if eaten == 0 else "more", "eat" if eaten == 0 else "eat_again", EAT)
	if not been.has("open_sky"):
		match here:
			"gravel_flat":
				return _say("season", "to_before_gap", "before_gap")
			"before_gap":
				return _say("scent", "to_narrow_gap", "narrow_gap")
			"narrow_gap":
				return _say("preview", "to_open_sky", "open_sky")
			"warm_pool":
				return _say("leave", "to_gravel", "gravel_flat")
		return _say("lost", "to_narrow_gap", _toward(turn, state, "narrow_gap"))
	if state.group_size < int(turn.board.data.need):
		return _gather(turn, state)
	if here == GAP:
		return _say("last", "to_nest", turn.board.data.nest)
	if turn.refusal(state, GAP) != "hunter" and _open(state):
		if here == DOOR:
			return _say("gap_empty", "through_gap", GAP)
		return _say("lured", "back_to_door" if been.has(DOOR) else "to_door", _toward(turn, state, DOOR))
	if not been.has(DOOR):
		var line := "blood" if here == "open_sky" else "ahead"
		return _say(line, "to_door", _toward(turn, state, DOOR))
	var back := _toward(turn, state, DOOR) if here != DOOR else here
	if _leaves(turn, state, back):
		return _say("lured_soon", "back_to_door" if here != DOOR else "wait", back)
	if stalled >= 3:
		return _say("lure_shelf", "to_shelf", _toward(turn, state, SHELF))
	return _say("lure_flow" if stalled >= 1 else "blocked", "lure", "")


## Chưa đủ con thì vào Khe Đá cũng không được: chỉ tới chỗ còn mồi gần nhất.
func _gather(turn: Turn, state: RunState) -> Dictionary:
	var best := ""
	for area: String in state.prey:
		if state.prey[area] > 0 and (best == "" or turn.board.distance(state.group_at, area) < turn.board.distance(state.group_at, best)):
			best = area
	if best == state.group_at:
		return _say("too_few", "eat_here", best)
	return _say("too_few", "to_food", _toward(turn, state, best) if best != "" else "")


func _say(line: String, task: String, at: String) -> Dictionary:
	return {"line": line, "task": task, "at": at}


func _open(state: RunState) -> bool:
	var pack := state.hunter_in(GAP)
	return not Hunters.hungry(pack)


## Đi nước này thì mùa sau bầy chắn khe có bỏ đi không. Hỏi thẳng luật, không đoán.
func _leaves(turn: Turn, state: RunState, target: String) -> bool:
	if target == "" or turn.refusal(state, target) != "":
		return false
	return _open(turn.forecast(state, target).state)


## Ô kế tiếp trên đường ngắn nhất. Có hai đường dài bằng nhau thì chọn đường không bị cắn.
func _toward(turn: Turn, state: RunState, goal: String) -> String:
	var here := state.group_at
	var best := here
	for link: String in turn.board.links(here):
		if turn.board.distance(link, goal) < turn.board.distance(here, goal):
			best = link
			if _safe(turn, state, link):
				break
	return best


## Không bao giờ chỉ vào chỗ đi không được, chỗ có bầy đang ngủ, hoặc chỗ bước vào là bị cắn.
func _safe(turn: Turn, state: RunState, target: String) -> bool:
	if turn.refusal(state, target) != "" or not state.hunter_in(target).is_empty():
		return false
	var report: Array[Dictionary] = turn.forecast(state, target).report
	return not report.any(func(one: Dictionary) -> bool: return one.type == "attack")
