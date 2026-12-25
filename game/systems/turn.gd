class_name Turn
extends RefCounted
## Một mùa: mỗi nhóm đi một nước cùng lúc, rồi biển đi một nước.
##
## Muốn xem trước thì gọi play() trên bản chép của trạng thái. Xem trước và chơi thật
## dùng chung một đường code, nên game nói trước điều gì thì điều đó phải xảy ra.

## Lệnh đặc biệt của Rễ Xương: ở lại và rút sạch máu trong ô.
const CLEAN := "clean"
## Lệnh đặc biệt của Mai Đá: ở lại và bịt ô, nước và kẻ săn không qua được.
const SEAL := "seal"
## Lệnh đặc biệt của Hàm Cát: ở lại và giăng bẫy, bầy săn bơi vào thì bị ghìm lại.
const TRAP := "trap"
## Lệnh đặc biệt của Hoa Nọc: ở lại và thả nọc, nọc trôi theo dòng, bầy săn phải tránh.
const VENOM := "venom"
const SKILLS := {CLEAN: Kins.ROOT, SEAL: Kins.SHELL, TRAP: Kins.MAW, VENOM: Kins.BLOOM}

var board: Board
var traces: Traces
var hunters: Hunters
var leaders: Leaders
var kins: Kins


func _init(zone: String = "zone_1", level: String = "") -> void:
	board = Board.new(zone, level)
	traces = Traces.new()
	hunters = Hunters.new()
	leaders = Leaders.new()
	kins = Kins.new()


## flock là số con sống sót từ chặng trước, chia đều cho các nhóm.
## gifts là điểm thuộc tính đã chia, ví dụ {"armor": 2, "brood": 1}. Thế cờ thì cho sẵn phái: {"kin": "bone_root"}. Lượt đầu thì chưa có gì.
func start(gifts: Dictionary = {}, name_seed: int = 0) -> RunState:
	var state := RunState.new()
	state.name_seed = name_seed
	state.group_at = board.data.start
	state.safe_at = board.data.start
	if board.data.has("groups"):
		state.groups.clear()
		for entry: Dictionary in board.data.groups:
			state.groups.append(RunState.new_group(entry.at, int(entry.size)))
			state.groups[-1].kin = gifts.get("kin", "")
			leaders.crown(state, state.groups.size() - 1, "wave")
	for i in range(state.groups.size(), int(gifts.get("flock", 0))):
		state.groups[i % state.groups.size()].size += 1
	for i in int(gifts.get("brood", 0)):
		state.groups[i % state.groups.size()].size += 1
	state.armor = int(gifts.get("armor", 0))
	state.recall = int(gifts.get("recall", 0))
	for id in board.areas:
		state.prey[id] = int(board.areas[id].prey)
	for entry: Dictionary in board.data.hunters:
		state.hunters.append(hunters.create(entry))
	return state


## Thua Kẻ Nuốt thì về nuôi tiếp: mỗi nhóm còn sizes con, giữ thân, phái và đầu đàn, dạt về ô nhà của thân mình.
## Mùa vẫn đếm tiếp, tên đã dùng và những con đã mất vẫn được nhớ. Mồi và bầy săn thì như lúc mới tới.
func regroup(old: RunState, sizes: Array[int]) -> RunState:
	var state := start({"armor": old.armor, "recall": old.recall}, old.name_seed)
	state.season = old.season
	state.named = old.named.duplicate()
	state.fallen = old.fallen.duplicate(true)
	var free: Array = board.data.groups.map(func(entry: Dictionary) -> String: return entry.at)
	for i in sizes.size():
		var home: Array = free.filter(func(area: String) -> bool: return kins.home_of(board.areas[area].terrain) == old.groups[i].body)
		var at: String = free[0] if home.is_empty() else home[0]
		free.erase(at)
		state.groups[i] = RunState.new_group(at, sizes[i])
		for key: String in ["leader", "body", "kin", "lived"]:
			state.groups[i][key] = old.groups[i][key]
		if state.groups[i].leader == "":
			state.groups[i].heir = int(leaders.rules.heir_seasons)
	return state


## Vì sao nhóm này không bơi tới ô đó được. Rỗng là đi được. Đứng yên thì luôn được.
func refusal(state: RunState, target: String, index: int = 0) -> String:
	var here: String = state.groups[index].at
	if SKILLS.has(target):
		return "" if kins.ready(state.groups[index], SKILLS[target]) else "tired"
	if target == here:
		return ""
	if not target in board.links(here) and dash_via(state, index, target) == "":
		return "far"
	if board.is_locked(target):
		return "locked"
	if target == board.data.nest and state.groups[index].size < int(board.data.get("need", 0)):
		return "few"
	if target == board.data.nest and not fit(state.groups[index]):
		return "young"
	var hunter := state.hunter_in(target)
	return "hunter" if Hunters.hungry(hunter) else ""


## Đủ điều kiện ở trong tổ chưa: đủ con, và ở chặng nuôi đàn thì phải lên phái rồi.
func fit(group: Dictionary) -> bool:
	return group.size >= int(board.data.get("need", 0)) and (group.kin != "" or not board.is_growing())


## Lệnh chiêu tại chỗ của phái này, rỗng là không có.
static func skill_of(kin: String) -> String:
	return SKILLS.find_key(kin) if SKILLS.values().has(kin) else ""


## Mũi Lao lao tới ô cách hai ô thì đi ngang ô nào. Rỗng là không lao tới đó được.
func dash_via(state: RunState, index: int, target: String) -> String:
	var here: String = state.groups[index].at
	if target == here or target in board.links(here) or not kins.ready(state.groups[index], Kins.LANCE):
		return ""
	for middle: String in board.links(here):
		if target in board.links(middle) and not board.is_locked(middle):
			if not Hunters.hungry(state.hunter_in(middle)):
				return middle
	return ""


## Mọi ô bấm vào được: các ô kề, và các ô cách hai ô nếu lao được.
func reach(state: RunState, index: int) -> Array[String]:
	var found: Array[String] = []
	found.assign(board.links(state.groups[index].at))
	if kins.ready(state.groups[index], Kins.LANCE):
		for id in board.areas:
			if dash_via(state, index, id) != "":
				found.append(id)
	return found


## Ô mỗi nhóm sẽ tới. Nhóm nào chưa có lệnh thì đứng yên.
func targets(state: RunState, orders: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for i in state.groups.size():
		var goal: String = orders.get(i, state.groups[i].at)
		if SKILLS.has(goal):
			goal = state.groups[i].at
		found.append(goal if state.active(i) else "")
	return found


## Lý do cả bộ lệnh chưa đi được: một ô chỉ chứa một nhóm, trừ tổ. Rỗng là đi được.
func clash(state: RunState, orders: Dictionary) -> String:
	var taken := {}
	var goals := targets(state, orders)
	for i in goals.size():
		if goals[i] == "":
			continue
		var why := refusal(state, orders.get(i, goals[i]), i)
		if why != "":
			return why
		if goals[i] != board.data.nest and taken.has(goals[i]):
			return "crowded"
		taken[goals[i]] = true
	return ""


## Lượt một nhóm: chơi một mùa ngay trên state. Trả về các chuyện đã xảy ra, đúng thứ tự.
func play(state: RunState, target: String) -> Array[Dictionary]:
	return play_all(state, {0: target})


## Chơi một mùa với lệnh của mọi nhóm, orders là {số thứ tự nhóm: ô}.
func play_all(state: RunState, orders: Dictionary) -> Array[Dictionary]:
	var report: Array[Dictionary] = []
	if state.reached_nest or state.lost or clash(state, orders) != "":
		return report
	state.season += 1
	state.sealed.clear()
	state.traps.clear()
	var came_from: Array[String] = []
	var goals := targets(state, orders)
	for i in state.groups.size():
		var from: String = state.groups[i].at
		came_from.append(from)
		if state.active(i):
			var via := dash_via(state, i, goals[i])
			if via != "":
				kins.spend(state.groups[i])
			state.groups[i].at = goals[i]
			report.append({"type": "move", "group": i, "from": from, "to": goals[i], "via": via})
	for i in state.groups.size():
		if state.active(i):
			_eat(state, i, report)
			if board.is_growing():
				kins.watch(state, state.groups[i], came_from[i] != goals[i], board.areas[goals[i]].terrain, _hunted(state, goals[i]))
			if SKILLS.has(orders.get(i, "")):
				report.append(_use_skill(state, i, orders[i]))
	_drift_fish(state, report)
	for hunter in state.hunters:
		_hunt(state, hunter, came_from, report)
	for move in traces.drift(state, board):
		move.type = "drift"
		report.append(move)
	for move in traces.drift_venom(state, board):
		move.type = "venom_drift"
		report.append(move)
	_regrow(state)
	leaders.grow(state, report)
	kins.settle(state, report)
	if board.is_growing():
		_found_again(state, report)
	for i in state.groups.size():
		if not state.active(i):
			continue
		if state.groups[i].at == board.data.nest and fit(state.groups[i]):
			state.groups[i].home = true
			report.append({"type": "nest", "group": i})
		elif state.hunter_in(state.groups[i].at).is_empty():
			state.groups[i].safe_at = state.groups[i].at
	if not range(state.groups.size()).any(func(i: int) -> bool: return state.active(i)):
		state.lost = state.total() == 0
		state.reached_nest = not state.lost
	if board.is_puzzle() and not state.reached_nest:
		var bitten := report.any(func(one: Dictionary) -> bool: return one.type == "attack")
		state.lost = bitten or state.season >= int(board.data.limit)
	return report


## Chiêu tại chỗ. Nhóm đã ăn xong rồi mới ra chiêu.
func _use_skill(state: RunState, index: int, skill: String) -> Dictionary:
	var here: String = state.groups[index].at
	kins.spend(state.groups[index])
	match skill:
		CLEAN:
			state.blood.erase(here)
		SEAL:
			state.sealed.append(here)
		TRAP:
			state.traps.append(here)
		VENOM:
			traces.poison(state, here, int(kins.rules[Kins.BLOOM].venom))
			return {"type": skill, "group": index, "at": here, "level": state.venom[here]}
	return {"type": skill, "group": index, "at": here}


## Có bầy săn còn đói ở ô kề không.
func _hunted(state: RunState, area: String) -> bool:
	return board.links(area).any(func(near: String) -> bool: return Hunters.hungry(state.hunter_in(near)))


func forecast(state: RunState, target: String) -> Dictionary:
	return forecast_all(state, {0: target})


func forecast_all(state: RunState, orders: Dictionary) -> Dictionary:
	var later := state.copy()
	return {"report": play_all(later, orders), "state": later}


func _eat(state: RunState, index: int, report: Array[Dictionary]) -> void:
	var group := state.groups[index]
	var here: String = group.at
	# Ô có nọc thì mồi cũng hỏng, kể cả với đàn mình
	if state.prey.get(here, 0) <= 0 or state.venom.get(here, 0) > 0:
		return
	var drifter: Dictionary = hunters.kinds.drifter
	var cell: Dictionary = hunters.kinds.first_cell
	state.prey[here] -= 1
	state.eaten_season[here] = state.season
	group.food += int(drifter.food) + kins.extra_food(group, board.areas[here].terrain)
	traces.leave(state, here, int(drifter.blood))
	report.append({"type": "eat", "group": index, "at": here, "blood": state.blood[here], "left": state.prey[here]})
	if group.food >= int(cell.split_food) and group.size < int(cell.max):
		group.food -= int(cell.split_food)
		group.size += 1
		report.append({"type": "split", "group": index, "size": group.size})


func _drift_fish(state: RunState, report: Array[Dictionary]) -> void:
	if not state.fish.is_empty():
		_step_fish(state, report)
		return
	for entry: Dictionary in board.data.get("wounded_fish", []):
		if _fish_due(state, entry):
			state.seen[entry.id] = state.season
			state.fish = {"id": entry.id, "step": -1}
			_step_fish(state, report)
			return


func _fish_due(state: RunState, entry: Dictionary) -> bool:
	if entry.has("enter"):
		return state.group_in(entry.enter) >= 0 and not state.seen.has(entry.id)
	if state.group_in(entry.after) >= 0 and not state.seen.has(entry.after):
		state.seen[entry.after] = state.season
	if not state.seen.has(entry.after):
		return false
	var since: int = state.season - state.seen[entry.after]
	return since >= int(entry.seasons) and (since - int(entry.seasons)) % int(entry.every) == 0


func _step_fish(state: RunState, report: Array[Dictionary]) -> void:
	var entry: Dictionary = {}
	for one: Dictionary in board.data.wounded_fish:
		if one.id == state.fish.id:
			entry = one
	var from_step: int = state.fish.step
	state.fish.step += 1
	var step: int = state.fish.step
	var last: bool = step == entry.path.size() - 1
	var at: String = entry.path[step]
	traces.leave(state, at, int(entry.last_blood if last else entry.blood))
	report.append({"type": "fish", "at": at, "from": entry.path[from_step] if from_step >= 0 else "",
		"last": last, "blood": state.blood[at]})
	if last:
		state.fish = {}
		state.seen["fish_at_" + at] = state.season


func _hunt(state: RunState, hunter: Dictionary, came_from: Array[String], report: Array[Dictionary]) -> void:
	var from: String = hunter.at
	var mood: String = hunter.mood
	var walked := hunters.act(state, board, hunter)
	if not walked.is_empty() or hunter.mood != mood:
		report.append({"type": "hunter", "id": hunter.id, "from": from, "path": walked, "mood": hunter.mood})
	var met := state.group_in(hunter.at)
	# Ăn hết con cá bị thương thì no tới hết đoạn này.
	if state.seen.get("fish_at_" + str(hunter.at), -1) == state.season:
		hunter.mood = "fed"
		hunter.rest = 99
		report.append({"type": "feast", "id": hunter.id, "at": hunter.at})
	elif met >= 0 and Hunters.hungry(hunter):
		if hunter.at in state.traps:
			hunters.hold(hunter, int(kins.rules[Kins.MAW].hold))
			report.append({"type": "caught", "id": hunter.id, "group": met, "at": hunter.at})
		else:
			_attack(state, hunter, met, came_from[met], report)


func _attack(state: RunState, hunter: Dictionary, index: int, came_from: String, report: Array[Dictionary]) -> void:
	var group := state.groups[index]
	var blocked := state.armor > 0
	var covered := blocked or leaders.shielded(group.size)
	var lost := 0 if blocked else ceili(group.size / 2.0)
	state.armor -= int(blocked)
	group.size -= lost
	var gone := "" if covered else leaders.fall(state, index, hunter.at)
	hunter.mood = "fed"
	hunter.rest = int(hunters.kinds[hunter.kind].fed_rest)
	var refuge := _refuge(state, hunter, index, came_from)
	report.append({"type": "attack", "id": hunter.id, "group": index, "at": hunter.at, "lost": lost,
		"left": group.size, "refuge": refuge, "blocked": blocked, "leader": gone})
	group.at = refuge
	if group.size <= 0 and board.is_first_run():
		# Hồi 1 chưa tính là thua: nước trả lại đúng một con ở chỗ yên gần nhất.
		group.size = 1
		group.food = 0
		report.append({"type": "reborn", "group": index, "at": refuge})


## Chỗ nhóm bị cắn chạy về: ô vừa rời, rồi chỗ yên gần nhất, rồi ô trống gần nhất.
func _refuge(state: RunState, hunter: Dictionary, index: int, came_from: String) -> String:
	for area: String in [came_from, state.groups[index].safe_at]:
		if _free(state, hunter, index, area):
			return area
	if board.is_first_run():
		return board.data.start
	var best: String = board.data.start
	for area in board.areas:
		if area != board.data.nest and not board.is_locked(area) and _free(state, hunter, index, area) \
				and board.distance(hunter.at, area) < board.distance(hunter.at, best):
			best = area
	return best


func _free(state: RunState, hunter: Dictionary, index: int, area: String) -> bool:
	var other := state.group_in(area)
	return area != hunter.at and state.hunter_in(area).is_empty() and (other < 0 or other == index)


## Nhóm nào mất trắng thì nhóm đông nhất tách một con sang gây lại, bắt đầu từ vi khuẩn.
## Không nhóm nào dư con thì nước trả lại một con. Mất cả đàn thì thôi.
func _found_again(state: RunState, report: Array[Dictionary]) -> void:
	if state.total() == 0:
		return
	for i in state.groups.size():
		if state.groups[i].size > 0:
			continue
		var place := _cradle(state, i)
		if place == "":
			continue
		var donor := -1
		for k in state.groups.size():
			var spare: int = state.groups[k].size - (int(board.data.need) if state.groups[k].home else 1)
			if spare > 0 and (donor < 0 or state.groups[k].size > state.groups[donor].size):
				donor = k
		if donor >= 0:
			state.groups[donor].size -= 1
		state.groups[i] = RunState.new_group(place, 1)
		state.groups[i].heir = int(leaders.rules.heir_seasons)
		report.append({"type": "founded", "group": i, "from": donor, "at": place})


## Chỗ trống và yên để nhóm mới bắt đầu, ưu tiên chỗ cũ của nhóm.
func _cradle(state: RunState, index: int) -> String:
	var places: Array = [board.data.groups[index].at] + board.data.groups.map(func(entry: Dictionary) -> String: return entry.at) + board.areas.keys()
	for area: String in places:
		if area != board.data.nest and not board.is_locked(area) and state.group_in(area) < 0 and state.hunter_in(area).is_empty():
			return area
	return ""


func _regrow(state: RunState) -> void:
	var wait := int(board.data.get("regrow", hunters.kinds.drifter.regrow))
	for id: String in state.eaten_season:
		var full := int(board.areas[id].prey)
		if state.prey[id] < full and state.season - state.eaten_season[id] >= wait:
			state.prey[id] += 1
			state.eaten_season[id] = state.season
