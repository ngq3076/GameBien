extends TestCase
## Năm phút đầu: luật vết, bầy săn, và hai bài đố đầu tiên.


func _play(turn: Turn, state: RunState, steps: Array[String]) -> Array[Dictionary]:
	var last: Array[Dictionary] = []
	for step in steps:
		last = turn.play(state, step)
	return last


func test_board_is_sound() -> bool:
	var board := Board.new()
	for id in board.areas:
		for link: String in board.links(id):
			ok(id in board.links(link), "%s nối %s một chiều" % [id, link])
		var here := id
		for i in board.areas.size() + 1:
			if here != "":
				here = board.flows_to(here)
		ok(here == "", "nước từ %s chảy quẩn vòng" % id)
		if not board.is_locked(id):
			ok(board.distance(board.data.start, id) < 99, "không bơi tới được %s" % id)
	return true


func test_blood_goes_down_one_area_and_fades() -> bool:
	var turn := Turn.new()
	var state := turn.start()
	turn.traces.leave(state, "moss_shelf", 3)
	var seen: Array = []
	for i in 3:
		turn.traces.drift(state, turn.board)
		seen.append(state.blood.duplicate())
	ok(str(seen) == str([{"deep_run": 2}, {"blind_hollow": 1}, {}]), "máu trôi sai: %s" % str(seen))
	return true


func test_narrow_gap_opens_by_itself() -> bool:
	var turn := Turn.new()
	var state := turn.start()
	_play(turn, state, ["warm_pool", "gravel_flat", "before_gap"])
	ok(state.hunter_in("narrow_gap").is_empty(), "bầy đầu tiên phải bỏ khe đi theo cá")
	_play(turn, state, ["narrow_gap", "open_sky"])
	ok(state.group_at == "open_sky", "phải qua được Khe Hẹp")
	ok(state.hunters[0].mood == "fed", "bầy đầu tiên phải no và ngủ")
	return true


func test_second_gap_is_a_trick() -> bool:
	var turn := Turn.new()
	var state := turn.start()
	_play(turn, state, ["warm_pool", "warm_pool", "gravel_flat", "before_gap", "narrow_gap", "open_sky", "slant", "stone_door"])
	ok(turn.refusal(state, "second_gap") == "hunter", "Khe Thứ Hai phải bị chặn")
	_play(turn, state, ["slant", "moss_shelf", "slant", "stone_door", "second_gap", "rock_cleft"])
	ok(state.reached_nest, "dụ bầy đi rồi thì phải tới được Khe Đá, đang ở %s" % state.group_at)
	return true


func test_eating_upstream_brings_the_pack() -> bool:
	var turn := Turn.new()
	var state := turn.start()
	var report := _play(turn, state, ["warm_pool", "gravel_flat", "before_gap", "narrow_gap", "open_sky", "sun_step"])
	var hit := report.filter(func(one: Dictionary) -> bool: return one.type == "attack")
	ok(hit.size() == 1, "ăn ở Bậc Nắng thì bầy phải tìm tới")
	return true


func test_forecast_matches_what_happens() -> bool:
	var turn := Turn.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for run in 60:
		var state := turn.start()
		for i in 25:
			var choices: Array = turn.board.links(state.group_at).duplicate()
			choices.append(state.group_at)
			var pick: String = choices[rng.randi() % choices.size()]
			if state.reached_nest or turn.refusal(state, pick) != "":
				continue
			var seen := turn.forecast(state, pick)
			var real := turn.play(state, pick)
			ok(str(seen.report) == str(real), "xem trước khác với thật ở mùa %d" % state.season)
			ok(state.group_size >= 1, "đàn không được về 0")
	return true


## Từ bất cứ thế cờ nào người chơi bừa tạo ra, luôn còn đường tới Khe Đá trong 30 mùa.
func test_never_stuck() -> bool:
	var turn := Turn.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for run in 40:
		var state := turn.start()
		for i in rng.randi_range(0, 30):
			var choices: Array = turn.board.links(state.group_at).duplicate()
			choices.append(state.group_at)
			turn.play(state, choices[rng.randi() % choices.size()])
		var left := Solver.shortest(turn, state, 30)
		ok(state.reached_nest or left > 0, "kẹt ở %s, mùa %d" % [state.group_at, state.season])
	return true


## Người mới chỉ biết làm đúng theo lời dẫn: có mũi tên thì đi theo, không có thì đứng chờ. Vẫn phải tới được Khe Đá, không bị cắn.
func test_following_the_guide_reaches_the_nest() -> bool:
	var turn := Turn.new()
	var state := turn.start()
	var guide := Guide.new()
	while not state.reached_nest and state.season < 40:
		var at: String = guide.advise(turn, state).at
		ok(at != "" or state.group_at == Guide.DOOR, "đang đi mà không có mũi tên, ở %s" % state.group_at)
		var report := turn.play(state, at if at in turn.board.areas else state.group_at)
		ok(not report.any(func(one: Dictionary) -> bool: return one.type == "attack"), "đi theo lời dẫn mà bị cắn ở mùa %d" % state.season)
		guide.note(state, report)
	ok(state.reached_nest, "đi theo lời dẫn thì kẹt ở %s" % state.group_at)
	return true


## Bấm bừa kiểu gì thì lời dẫn cũng có chữ thật, và mũi tên không bao giờ chỉ vào chỗ chết.
func test_guide_never_points_at_danger() -> bool:
	var turn := Turn.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for run in 40:
		var state := turn.start()
		var guide := Guide.new()
		for i in 30:
			if state.reached_nest:
				break
			var now := guide.advise(turn, state)
			ok(not Words.of("guide", now.line).begins_with("[") and not Words.of("task", now.task).begins_with("["), "thiếu chữ cho %s, %s" % [now.line, now.task])
			if now.at in turn.board.areas:
				ok(turn.refusal(state, now.at) == "", "mũi tên chỉ vào chỗ không đi được: %s" % now.at)
				ok(not turn.forecast(state, now.at).report.any(func(one: Dictionary) -> bool: return one.type == "attack"), "mũi tên chỉ vào chỗ bị cắn")
			var choices: Array = turn.board.links(state.group_at).duplicate()
			choices.append(state.group_at)
			guide.note(state, turn.play(state, choices[rng.randi() % choices.size()]))
	return true


## Một mùa có đúng những việc này, rồi hỏi lời dẫn. Bầy săn vắng mặt để chỉ còn chuyện ăn.
func _after(guide: Guide, turn: Turn, size: int, report: Array[Dictionary]) -> Dictionary:
	var state := turn.start()
	state.groups[0].size = size
	state.hunters.clear()
	guide.eaten = 9
	guide.note(state, report)
	return guide.advise(turn, state)


## Đủ 5 con mà mồi vẫn còn: phải nói vì sao, mỗi câu một lần, việc cần làm thì không đổi (D-095).
func test_guide_says_why_the_flock_stops_at_five() -> bool:
	var turn := Turn.new()
	var most := int(turn.hunters.kinds.first_cell.max)
	var guide := Guide.new()
	var ate: Array[Dictionary] = [{"type": "eat"}]
	var grew: Array[Dictionary] = [{"type": "eat"}, {"type": "split", "size": most}]
	var still: Array[Dictionary] = []
	ok(not guide.told.has("full"), "chưa đủ con thì chưa nói")
	ok(_after(guide, turn, most - 1, ate).line not in ["full", "full_eat"], "chưa đủ con mà đã nói đủ")
	var plain := _after(Guide.new(), turn, most, still)
	var first := _after(guide, turn, most, grew)
	ok(first.line == "full", "con thứ năm ra đời phải nói vì sao dừng, đang nói %s" % first.line)
	ok(first.task == plain.task and first.at == plain.at, "lời dẫn đổi thì việc cần làm và mũi tên phải giữ nguyên")
	ok(_after(guide, turn, most, still).line == plain.line, "mùa sau phải trở lại câu dẫn thường")
	ok(_after(guide, turn, most, ate).line == "full_eat", "ăn thêm lúc đủ con phải nói vì sao không tách")
	ok(_after(guide, turn, most, ate).line == plain.line, "câu đó chỉ được nói một lần")
	return true


func test_a_bite_speaks_before_the_full_line() -> bool:
	var turn := Turn.new()
	var most := int(turn.hunters.kinds.first_cell.max)
	var guide := Guide.new()
	var hurt: Array[Dictionary] = [{"type": "eat"}, {"type": "attack", "id": "x"}]
	ok(_after(guide, turn, most, hurt).line == "bitten", "vừa bị cắn thì phải nói chuyện bị cắn trước")
	var ate: Array[Dictionary] = [{"type": "eat"}]
	ok(_after(guide, turn, most, ate).line == "full", "câu bị nhường thì mùa sau vẫn còn để nói")
	return true


func test_full_lines_name_the_real_number() -> bool:
	for key: String in ["full", "full_eat"]:
		ok(not Words.of("guide", key).begins_with("["), "thiếu chữ cho %s" % key)
	ok("{size}" in Words.of("guide", "full"), "số con phải lấy từ luật, không viết cứng")
	ok(Words.of("machine", "full").count("%d") == 2, "dòng máy phải ghi số con trên mức")
	return true
