class_name Solver
## Máy tự giải: tìm số mùa ít nhất để tới tổ. Dùng để biết bài đố có lời giải và khó cỡ nào.


static func shortest(turn: Turn, from: RunState, limit: int, avoid_attack: bool = false) -> int:
	return path(turn, from, limit, avoid_attack).size()


static func path(turn: Turn, from: RunState, limit: int, avoid_attack: bool = false) -> Array[String]:
	var seen := {_key(from): true}
	var layer: Array = [[from, [] as Array[String]]]
	for depth in limit:
		var next: Array = []
		for item: Array in layer:
			var state: RunState = item[0]
			var choices: Array = turn.board.links(state.group_at).duplicate()
			choices.append(state.group_at)
			for pick: String in choices:
				if turn.refusal(state, pick) != "":
					continue
				var later := state.copy()
				var report := turn.play(later, pick)
				if avoid_attack and report.any(func(one: Dictionary) -> bool: return one.type == "attack"):
					continue
				var steps: Array[String] = (item[1] as Array[String]).duplicate()
				steps.append(pick)
				if later.reached_nest:
					return steps
				var key := _key(later)
				if not seen.has(key):
					seen[key] = true
					next.append([later, steps])
		layer = next
	return []


static func _key(state: RunState) -> String:
	var packs := ""
	for hunter in state.hunters:
		packs += "%s%s%d%d|" % [hunter.at, hunter.mood, hunter.patience, mini(hunter.rest, 9)]
	return "%s|%s|%s|%s|%s|%s" % [state.group_at, packs, str(state.blood), str(state.prey), str(state.fish), str(state.venom)]


## Như path, nhưng cho thế cờ: tính cả chiêu, đủ số con và hết mùa thì thôi. Rỗng là không có lời giải.
static func puzzle(turn: Turn, from: RunState) -> Array[String]:
	var seen := {}
	var skill := Turn.skill_of(from.groups[0].kin)
	var layer: Array = [[from, [] as Array[String]]]
	while not layer.is_empty():
		var next: Array = []
		for item: Array in layer:
			var state: RunState = item[0]
			for pick: String in turn.reach(state, 0) + ([state.group_at] if skill == "" else [state.group_at, skill]):
				if turn.refusal(state, pick) != "":
					continue
				var later := state.copy()
				turn.play(later, pick)
				var steps: Array[String] = (item[1] as Array[String]).duplicate()
				steps.append(pick)
				if later.reached_nest:
					return steps
				var key := "%s|%d%d%d" % [_key(later), later.group_size, later.food, later.groups[0].tired]
				if not later.lost and not seen.has(key):
					seen[key] = true
					next.append([later, steps])
		layer = next
	return []
