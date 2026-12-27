extends TestCase
## Nọc đuổi bầy săn (D-097) và cú lao của Mũi Lao ở khúc cua (D-098).

const Sample := preload("res://tests/test_trip.gd")


## Một nhóm Hoa Nọc ở Cửa Đá, ngay trên dòng nước chảy xuống Khe Thứ Hai, nơi một bầy đang nằm.
func _bloom(turn: Turn) -> RunState:
	var state := turn.start({"kin": Kins.BLOOM, "body": "dome", "size": 3})
	state.group_at = "stone_door"
	state.prey.clear()
	return state


func _scared(report: Array[Dictionary]) -> Array[Dictionary]:
	return report.filter(func(one: Dictionary) -> bool: return one.type == "scared")


func _bitten(report: Array[Dictionary]) -> bool:
	return report.any(func(one: Dictionary) -> bool: return one.type == "attack")


func _told(one: Dictionary) -> Array:
	return [one.id, one.from, one.path, one.was, one.mood]


## Lỗi L-033: nọc trôi tới mà bầy vẫn nằm yên trọn mùa đó.
func test_venom_wakes_a_sleeping_pack_at_once() -> bool:
	var turn := Sample.trip("dome")
	var state := _bloom(turn)
	var pack := Sample.gate(state)
	equal(pack.mood, "fed", "Đầu chuyến bầy còn ngủ, đang")
	var told := _scared(turn.play(state, Turn.VENOM))
	equal(told.map(_told), [["pack_b", "second_gap", ["blind_hollow", "deep_run"], "fed", "search"]], "Nọc vừa chạm là chạy hai ô, xa phía nọc tới")
	equal([pack.at, pack.mood], ["deep_run", "search"], "Bầy đã sang")
	for season in 2:
		turn.play(state, "stone_door")
		equal([pack.at, pack.mood], ["deep_run", "search"], "Lùng quanh mùa %d" % (season + 1))
	turn.play(state, "stone_door")
	equal([pack.at, pack.mood], ["second_gap", "return"], "Rồi mới bơi về chỗ cũ")
	return true


## Nọc mới ở ô bên cạnh thì bầy ngủ không biết gì.
func test_venom_next_door_goes_unnoticed() -> bool:
	var turn := Sample.trip("dome")
	var state := _bloom(turn)
	state.group_at = "sun_step"
	var report := turn.play(state, Turn.VENOM)
	equal([int(state.venom.get("stone_door", 0)), Sample.gate(state).at, Sample.gate(state).mood], [2, "second_gap", "fed"], "Nọc ở Cửa Đá, bầy vẫn ngủ")
	equal(_scared(report), [] as Array[Dictionary], "Không ai giật mình")
	equal(_scared(turn.play(state, "sun_step")).size(), 1, "Mùa sau nọc vào tới ô nó nằm thì nó chạy")
	return true


## Đang lần theo máu mà trúng nọc thì bỏ máu mà chạy.
func test_venom_beats_the_scent_of_blood() -> bool:
	var turn := Sample.trip("dome")
	var state := _bloom(turn)
	turn.hunters.rouse(state)
	state.blood["stone_door"] = 5
	var told := _scared(turn.play(state, Turn.VENOM))
	equal(told.map(_told), [["pack_b", "second_gap", ["blind_hollow", "deep_run"], "follow", "search"]], "Đang theo máu vẫn phải chạy")
	return true


## Thả nọc ngay ô bầy đang ngủ thì nó cũng bật dậy trong mùa đó.
func test_venom_dropped_on_top_of_a_sleeper() -> bool:
	var turn := Sample.trip("dome")
	var state := _bloom(turn)
	state.group_at = "second_gap"
	var report := turn.play(state, Turn.VENOM)
	equal(_scared(report).size(), 1, "Bầy ngủ chung ô phải giật mình một lần")
	ok(not Sample.gate(state).at in ["second_gap", "rock_cleft"], "Bầy phải rời ô, đang ở %s" % Sample.gate(state).at)
	ok(not _bitten(report), "Bầy đang hoảng thì không cắn")
	return true


func test_venom_with_little_room_to_run() -> bool:
	var turn := Sample.trip("dome")
	# Chỉ còn một ô trống
	var state := _bloom(turn)
	state.hunters[0].at = "deep_run"
	equal(_scared(turn.play(state, Turn.VENOM))[0].path, ["blind_hollow"] as Array[String], "Chỉ một ô trống thì chạy một ô")
	# Hết đường: Hố Xoáy chỉ có một lối, mà nọc vào từ lối đó
	state = _bloom(turn)
	state.group_at = "lower_run"
	state.hunters[0].at = "whirl_pit"
	turn.hunters.rouse(state)
	equal(_scared(turn.play(state, Turn.VENOM)).map(_told), [["pack_a", "whirl_pit", [], "return", "held"]], "Hết đường thì co rúm tại chỗ")
	ok(not _bitten(turn.play(state, "whirl_pit")), "Mùa co rúm thì không cắn được ai")
	return true


## Đang choáng hay đang mắc bẫy thì không chạy được, nằm lại đúng hạn.
func test_held_pack_cannot_run() -> bool:
	var turn := Sample.trip("dome")
	var state := _bloom(turn)
	turn.hunters.hold(Sample.gate(state), 2)
	equal(_scared(turn.play(state, Turn.VENOM)), [] as Array[Dictionary], "Bầy đang kẹt")
	equal([Sample.gate(state).at, Sample.gate(state).mood, Sample.gate(state).rest], ["second_gap", "held", 1], "Vẫn nằm lại, còn")
	return true


## Đi bừa thật nhiều: bầy đói không bao giờ còn nằm trong nọc lúc hết mùa.
func test_no_pack_ever_lies_in_venom() -> bool:
	var rng := RandomNumberGenerator.new()
	var turn := Sample.trip("dome")
	var runs := 0
	for number in 120:
		rng.seed = number
		var state := turn.start({"kin": Kins.BLOOM, "body": "dome", "size": 4, "armor": 9})
		while state.season < 40 and not state.reached_nest and not state.lost:
			var ways: Array = turn.reach(state, 0) + [state.group_at, Turn.VENOM, Turn.VENOM, Turn.VENOM]
			var report := turn.play(state, ways[rng.randi() % ways.size()])
			for one in _scared(report):
				runs += 1
				ok((one.path as Array).size() <= 2, "Chạy quá hai ô")
				ok(one.mood == ("held" if (one.path as Array).is_empty() else "search"), "Chạy được thì phải tỉnh: %s" % one)
			for pack in state.hunters:
				if pack.mood != "held" and state.venom.get(pack.at, 0) > 0:
					ok(false, "Ván %d mùa %d: bầy còn nằm trong nọc ở %s" % [number, state.season, pack.at])
	ok(runs > 100, "Phải có đủ nhiều lần bị nọc đuổi, mới có %d" % runs)
	return true


# --- Mũi Lao ---------------------------------------------------------------------

const TOO_SHARP := [["slant", "sun_step"], ["slant", "narrow_gap"], ["slant", "deep_run"], ["deep_run", "second_gap"]]


## Cua từ 85 độ thì không lao được. Danh sách này là đúng bốn cặp ghi trong docs/features/phai-he/design.md.
func test_sharp_turns_stop_the_dash() -> bool:
	var turn := Sample.trip("glider")
	var state := turn.start({"kin": Kins.LANCE, "body": "glider", "size": 3})
	state.hunters.clear()
	var able := 0
	var refused: Array = []
	for from in turn.board.areas:
		for to in turn.board.areas:
			if from >= to or turn.board.distance(from, to) != 2 or turn.board.is_locked(from) or turn.board.is_locked(to):
				continue
			state.group_at = from
			var goes := turn.dash_via(state, 0, to)
			equal(turn.refusal(state, to), "" if goes != "" else "far", "%s tới %s" % [from, to])
			state.group_at = to
			equal(turn.dash_via(state, 0, from) != "", goes != "", "Lao về cũng như lao đi: %s, %s" % [from, to])
			if goes != "":
				able += 1
			else:
				refused.append([from, to])
	equal(able, 17, "Số cặp ô lao được")
	for pair: Array in TOO_SHARP:
		ok(pair in refused or [pair[1], pair[0]] in refused, "Cua gấp mà vẫn lao được: %s" % [pair])
	equal(refused.size(), TOO_SHARP.size(), "Số cặp ô cua gấp")
	return true
