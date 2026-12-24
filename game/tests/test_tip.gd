extends TestCase
## Nút Gợi ý: cứ làm theo là về được tổ mà không bị cắn, từ đầu lượt hay từ một thế bất kỳ.


func test_tip_brings_everyone_home() -> bool:
	for level: String in ["", "second_run", "puzzle_1", "puzzle_2", "puzzle_3"]:
		for kin: String in ([Kins.LANCE, Kins.ROOT] if level.begins_with("puzzle") else [""]):
			var turn := Turn.new("zone_1", level) if level != "" else Turn.new()
			_follow(turn, turn.start({"kin": kin} if kin != "" else {}), "%s %s" % [level, kin])
	return true


## Đi bừa vài mùa trước rồi mới hỏi.
func test_tip_works_midway() -> bool:
	var turn := Turn.new("zone_1", "second_run")
	for luck in 16:
		var dice := RandomNumberGenerator.new()
		dice.seed = luck
		var state := turn.start({}, luck)
		for season in 3 + luck % 5:
			var tried := {}
			for i in state.groups.size():
				if state.active(i):
					var ways := turn.reach(state, i).filter(func(id: String) -> bool: return turn.refusal(state, id, i) == "")
					ways.append(state.groups[i].at)
					tried[i] = ways[dice.randi() % ways.size()]
			if turn.clash(state, tried) == "":
				turn.play_all(state, tried)
		if not state.lost and not state.reached_nest:
			_follow(turn, state, "thế bừa số %d" % luck, true)
	return true


## Không còn đường nào thì phải nói thật, không chỉ bừa.
func test_tip_admits_defeat() -> bool:
	var turn := Turn.new("zone_1", "puzzle_1")
	var state := turn.start({"kin": Kins.LANCE})
	turn.play(state, "narrow_gap")
	turn.play(state, "narrow_gap")
	turn.play(state, "narrow_gap")
	var tip := Tip.new()
	tip.ask(turn, state)
	while tip.thinking():
		tip.think()
	ok(state.lost or tip.hopeless(), "hết đường mà vẫn gợi ý")
	return true


## bites là được phép bị cắn: đi bừa rồi thì có khi không còn đường nào yên.
func _follow(turn: Turn, state: RunState, where: String, bites: bool = false) -> void:
	var tip := Tip.new()
	for season in 60:
		tip.ask(turn, state)
		while tip.thinking():
			tip.think()
		var best := tip.orders()
		ok(not best.is_empty(), "%s: mùa %d không có gợi ý" % [where, state.season])
		if best.is_empty():
			return
		for i: int in best:
			ok(not Words.of("tip", tip.reason(i)).begins_with("["), "thiếu lời gợi ý %s" % tip.reason(i))
		var report := turn.play_all(state, best)
		ok(bites or not report.any(func(one: Dictionary) -> bool: return one.type == "attack"), "%s: theo gợi ý mà bị cắn" % where)
		tip.played(best)
		if state.reached_nest:
			return
	ok(false, "%s: theo gợi ý 60 mùa mà chưa về" % where)
