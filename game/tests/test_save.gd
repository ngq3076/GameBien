extends TestCase
## Lưu game: mở lại đúng chỗ, file hỏng thì lùi về bản trước, file của bản khác thì đọc được hoặc báo rõ.

const Trip := preload("res://tests/test_trip.gd")

var trips := Trips.new()


func _use(name_: String) -> void:
	SaveGame.file = "user://thu-%s.json" % name_
	SaveGame.clear()


func _roster(sizes: Array[int]) -> Roster:
	var roster := trips.begin(4, 9)
	trips.pack_bags(roster, {"armor": 1, "recall": 2})
	for i in sizes.size():
		roster.slots[Trips.ORDER[i]] = {"kin": Trip.TRIPS[Trips.ORDER[i]][0], "leader": ["Dạt", "Trôi", "Khách"][i], "size": sizes[i]}
	return roster


func _trip(roster: Roster, body: String, state: RunState) -> Dictionary:
	return {"stage": SaveGame.TRIP, "roster": roster.pack(), "body": body, "state": SaveGame.pack(state), "past": []}


## Tắt rồi mở lại sau mỗi mùa của cả năm đường mẫu, chơi tiếp tới tổ: phải giống hệt ván chơi một lèo.
func test_closing_every_season_changes_nothing() -> bool:
	_use("tung-mua")
	for body: String in Trip.TRIPS:
		for aim: String in Trip.TRIPS[body]:
			var turn := trips.turn_for(body)
			var roster := _roster([])
			var straight := Trip.laid(trips.set_out(roster, body, turn))
			var stopped := straight.copy()
			for step: String in Trip.ROADS[aim].split(","):
				for state: RunState in [straight, stopped]:
					turn.play(state, step)
					turn.kins.choose(state.groups[0], aim)
				SaveGame.write(_trip(roster, body, stopped))
				var found := SaveGame.read()
				equal(found.how, SaveGame.FINE, "Đọc lại được mùa %d" % straight.season)
				stopped = SaveGame.unpack(found.data.state, turn.board)
				equal(SaveGame.pack(stopped), SaveGame.pack(straight), "%s mùa %d giống hệt" % [aim, straight.season])
				equal([Roster.unpack(found.data.roster).pack(), found.data.body], [roster.pack(), body], "Đội và chuyến đang đi")
			ok(stopped.reached_nest, "Vẫn về tới tổ")
	SaveGame.clear()
	equal(SaveGame.read().how, SaveGame.NONE, "Xóa rồi thì không còn ván nào")
	return true


## Chỗ nào người chơi dừng được thì chỗ đó mở lại được: vừa tới tổ, bảng đội, giữa chuyến, buổi tập ngắn, giữa trận.
func test_every_stage_reads_back() -> bool:
	_use("moi-chang")
	var home := Turn.new().start()
	home.reached_nest = true
	var full := _roster([4, 5, 4])
	for sheet: Dictionary in [
			{"stage": SaveGame.FIRST, "state": SaveGame.pack(home)},
			{"stage": SaveGame.HOME, "roster": trips.begin(3, 1).pack()},
			_trip(_roster([4]), "glider", trips.set_out(_roster([4]), "glider", trips.turn_for("glider"))),
			{"stage": SaveGame.LESSON, "roster": _roster([4]).pack(), "body": "dome"},
			{"stage": SaveGame.BATTLE, "roster": full.pack(), "places": [Kins.SHELL, Kins.LANCE, Kins.ROOT], "shape": "crescent", "seed": 3, "orders": ["press"]}]:
		SaveGame.write(sheet.duplicate(true))
		var found := SaveGame.read()
		equal(found.how, SaveGame.FINE, "Mở lại được chặng %s" % sheet.stage)
		sheet.played = found.data.get("played")
		equal(found.data, sheet, "Chặng %s đọc lại" % sheet.stage)
	# Đội chưa đủ mà ghi là đang đánh, tập với nhóm chưa có: không mở được
	for sheet: Dictionary in [
			{"stage": SaveGame.BATTLE, "roster": _roster([4]).pack(), "places": [Kins.SHELL, Kins.LANCE, Kins.ROOT], "seed": 3, "orders": []},
			{"stage": SaveGame.BATTLE, "roster": full.pack(), "places": [Kins.SHELL, Kins.LANCE, Kins.MAW], "seed": 3, "orders": []},
			{"stage": SaveGame.BATTLE, "roster": full.pack(), "places": [Kins.SHELL, Kins.LANCE, Kins.LANCE], "seed": 3, "orders": []},
			{"stage": SaveGame.LESSON, "roster": _roster([4]).pack(), "body": "crawler"},
			{"stage": SaveGame.HOME}]:
		SaveGame.clear()
		SaveGame.write(sheet)
		equal(SaveGame.read().how, SaveGame.OTHER_VERSION, "Ván vô lý ở chặng %s" % sheet.stage)
	SaveGame.clear()
	return true


## Nút chơi tiếp nói đúng chỗ đang dở, với đúng số mùa mà góc trái của chuyến đang ghi.
func test_the_title_says_where() -> bool:
	var roster := trips.begin(4, 9)
	var turn := trips.turn_for("dome")
	var state := trips.set_out(roster, "dome", turn)
	state.season = 3
	var told: Array[String] = []
	for one: Dictionary in [
		{"stage": SaveGame.FIRST, "state": {"season": 5}},
		{"stage": SaveGame.TRIP, "roster": roster.pack(), "body": "dome", "state": SaveGame.pack(state)},
		{"stage": SaveGame.HOME, "roster": roster.pack()},
		{"stage": SaveGame.HOME, "roster": roster.pack(), "open": "points"},
		{"stage": SaveGame.LESSON, "roster": roster.pack(), "body": "dome"},
		{"stage": SaveGame.BATTLE, "roster": roster.pack()}]:
		told.append(FirstMinutes.where(one))
	equal(told[1], "Chơi tiếp: chuyến 1, nuôi nhóm Vòm, mùa 4", "Đang trong chuyến")
	for one in told:
		ok(one.begins_with("Chơi tiếp") and not "[" in one and not "{" in one and not "%" in one, "Chữ trên nút: " + one)
		equal(told.count(one), 1, "Hai chỗ dở khác nhau không được ghi giống nhau: " + one)
	return true


func test_a_broken_file_falls_back() -> bool:
	_use("hong")
	var state := trips.set_out(_roster([]), "crawler", trips.turn_for("crawler"))
	for season in 3:
		state.season = season
		SaveGame.write(_trip(_roster([]), "crawler", state))
	var whole := FileAccess.get_file_as_string(SaveGame.file)
	for bad: String in ["", "{", whole.left(whole.length() >> 1), whole.replace("\"body\":\"", "\"body\":\"AAAA"), "[1,2]"]:
		_put(SaveGame.file, bad)
		var found := SaveGame.read()
		equal(found.how, SaveGame.OLDER_COPY, "File hỏng thì dùng bản trước")
		equal(found.data.state.season, 1, "Bản trước là của mùa ngay trước đó")
	# Ghi tiếp lúc file mới nhất đang hỏng thì bản trước vẫn còn lành
	_put(SaveGame.file, "{")
	state.season = 9
	SaveGame.write(_trip(_roster([]), "crawler", state))
	_put(SaveGame.file, "{")
	equal(SaveGame.read().how, SaveGame.OLDER_COPY, "File hỏng không đè lên bản trước")
	_put(SaveGame.before(), "{")
	equal(SaveGame.read().how, SaveGame.BROKEN, "Hỏng cả hai thì nói là hỏng")
	SaveGame.clear()
	return true


func test_files_of_other_versions() -> bool:
	_use("ban-khac")
	var turn := trips.turn_for("crawler")
	# Bản cũ chưa có vài mục, và có một mục giờ không dùng nữa
	var old := SaveGame.pack(trips.set_out(_roster([]), "crawler", turn))
	for key: String in ["fallen", "named", "seen"]:
		old.erase(key)
	for group: Dictionary in old.groups:
		group.erase("in_blood")
	old.mood = "cũ"
	var sheet := {"stage": SaveGame.TRIP, "roster": _roster([]).pack(), "body": "crawler", "state": old}
	SaveGame.write(sheet.duplicate(true))
	var found := SaveGame.read()
	equal(found.how, SaveGame.FINE, "Đọc được file thiếu mục")
	var state := SaveGame.unpack(found.data.state, turn.board)
	ok(not turn.play(state, "second_gap").is_empty(), "Chơi tiếp được từ file cũ")
	# Ô không còn trên bàn
	old.groups[0].at = "nowhere"
	SaveGame.clear()
	SaveGame.write(sheet)
	equal(SaveGame.read().how, SaveGame.OTHER_VERSION, "Ô không còn thì báo là của bản khác")
	_put(SaveGame.file, JSON.stringify({"version": SaveGame.VERSION + 1, "body": "x", "check": "y"}))
	equal(SaveGame.read().how, SaveGame.OTHER_VERSION, "Bản mới hơn thì báo rõ")
	SaveGame.clear()
	return true


## Trận chỉ lưu hạt giống và các lệnh đã ra. Đánh lại từng lệnh phải ra đúng trận cũ.
func test_a_battle_replays_to_the_same_beat() -> bool:
	var battle := BossBattle.new()
	var team: Array[String] = ["stone_shell", "lance_fin", "bone_root"]
	var sizes: Array[int] = [5, 4, 4]
	for seed_ in 20:
		var shape := battle.formations.names()[seed_ % 5]
		var state := battle.line_up(team, seed_, sizes, shape)
		var orders: Array[String] = []
		while not state.over:
			if battle.fire_up(state):
				orders.append(BossBattle.FIRE)
			# Thỉnh thoảng không kịp ra lệnh
			var order := BattleCoach.best(battle, state) if (state.beat + seed_) % 4 != 3 else Battle.NONE
			battle.play(state, order)
			orders.append(order)
			var again := battle.line_up(team, seed_, sizes, shape)
			for old in orders:
				battle.redo(again, old)
			equal([again.move, again.water, again.beat, again.sides[1][0].pool, again.morale, again.rng.state],
				[state.move, state.water, state.beat, state.sides[1][0].pool, state.morale, state.rng.state], "Nhịp %d của trận %d" % [state.beat, seed_])
	return true


## Ván của bản 4.2 trở về trước: chặng một chơi tiếp được, từ chặng hai thì báo là của bản khác.
func test_saves_from_before_bodies() -> bool:
	_use("ban-1")
	for stage: String in ["first", "second", "battle"]:
		_write_as(1, {"stage": stage, "state": SaveGame.pack(Turn.new().start()), "crew": []})
		equal(SaveGame.read().how, SaveGame.FINE if stage == "first" else SaveGame.OTHER_VERSION, "Ván cũ ở chặng %s" % stage)
	SaveGame.clear()
	return true


## Bản 5.1 nuôi ba nhóm cùng lúc. Nhóm đủ con đủ phái thì vào chỗ, có phái mà thiếu con thì nuôi lại, còn lại thì đi chuyến của thân đó.
func test_three_groups_become_a_roster() -> bool:
	_use("ban-5-1")
	var state := _old_flock([["crawler", Kins.MAW, 6, "Dạt"], ["dome", Kins.BLOOM, 2, "Trôi"], ["glider", "", 5, "Khách"]])
	_write_as(2, {"stage": "second", "state": state, "bites": 1, "past": [], "flock": 4, "played": 90000})
	var found := SaveGame.read()
	equal([found.how, found.data.stage, found.data.moved, found.data.played], [SaveGame.FINE, SaveGame.HOME, "trips", 90000], "Ván 5.1 đang nuôi")
	var roster := Roster.unpack(found.data.roster)
	equal([roster.flock, roster.packed, roster.armor, roster.recall, roster.brood], [4, true, 2, 1, 0], "Số con, đã xếp đồ, Giáp, Lý trí, Sinh sản")
	equal(roster.slots.crawler, {"kin": Kins.MAW, "leader": "Dạt", "size": 6}, "Nhóm đủ con đủ phái")
	equal(roster.slots.dome, {"kin": Kins.BLOOM, "leader": "Trôi", "size": 2}, "Nhóm có phái mà thiếu con")
	equal(roster.slots.glider.kin, "", "Nhóm chưa có phái thì đi chuyến của thân đó, phái")
	equal([trips.next(roster), roster.named], ["dome", ["Dạt", "Trôi", "Khách"]], "Chuyến kế, và tên đã đặt")
	# Nhóm đang đợi con kế thừa, hai nhóm cùng thân, một nhóm chết hết
	state = _old_flock([["crawler", Kins.ROOT, 4, ""], ["crawler", Kins.MAW, 7, "Trôi"], ["glider", Kins.LANCE, 0, ""]])
	_write_as(2, {"stage": "second", "state": state, "flock": 3})
	roster = Roster.unpack(SaveGame.read().data.roster)
	equal([roster.slots.crawler.leader, roster.slots.crawler.size, roster.slots.glider.kin], ["Trôi", 7, ""], "Hai nhóm cùng thân thì giữ nhóm đông")
	state = _old_flock([["crawler", Kins.ROOT, 4, ""], ["dome", Kins.SHELL, 4, "Trôi"], ["glider", Kins.LANCE, 4, "Khách"]])
	_write_as(2, {"stage": "second", "state": state, "flock": 3})
	roster = Roster.unpack(SaveGame.read().data.roster)
	ok(not roster.slots.crawler.leader in ["", "Trôi", "Khách"], "Nhóm không có đầu đàn thì được một tên mới")
	SaveGame.clear()
	return true


## Vừa xong chặng một của bản 5.1, chưa chia điểm: mở ra ở bảng đội, đủ số con đã mang về.
func test_a_flock_waiting_for_points() -> bool:
	_use("giua-chang")
	_write_as(2, {"stage": "second", "flock": 5})
	var found := SaveGame.read()
	var roster := Roster.unpack(found.data.roster)
	equal([found.how, found.data.stage, roster.flock, roster.packed], [SaveGame.FINE, SaveGame.HOME, 5, false], "Số con mang sang")
	SaveGame.clear()
	return true


## Trận 5.1 đánh dở thì về ngay trước trận, đủ quân như lúc vào. Đã hạ được Kẻ Nuốt rồi thì vẫn là đã hạ.
func test_an_old_battle_starts_over_full() -> bool:
	_use("tran-cu")
	var base := _old_flock([["dome", Kins.SHELL, 7, "Trôi"], ["glider", Kins.LANCE, 4, "Khách"], ["crawler", Kins.ROOT, 5, "Dạt"]])
	var sheet := {"stage": "battle", "crew": [{"kin": Kins.SHELL}, {"kin": Kins.LANCE}, {"kin": Kins.ROOT}], "base": base, "places": [2, 0, 1],
		"shape": "ball", "seed": 8, "orders": ["press", "hold"], "rewarded": false, "hero": 0, "flock": 5}
	_write_as(2, sheet.duplicate(true))
	var found := SaveGame.read()
	var roster := Roster.unpack(found.data.roster)
	equal([found.data.stage, trips.next(roster), roster.slots.dome.size], [SaveGame.HOME, "", 7], "Trận dở thì về trước trận, đủ quân")
	sheet.rewarded = true
	_write_as(2, sheet)
	found = SaveGame.read()
	equal([found.how, found.data.stage, found.data.places, found.data.shape, found.data.seed, found.data.orders, found.data.rewarded],
		[SaveGame.FINE, SaveGame.BATTLE, [Kins.ROOT, Kins.SHELL, Kins.LANCE], "ball", 8, [], true], "Trận đã thắng")
	# Bản 5.2 ghi chỗ đứng bằng tên thân. Đánh dở thì về trước trận, đã thắng thì chỗ đứng thành tên dạng
	for won: bool in [false, true]:
		_write_as(4, {"stage": "battle", "roster": _roster([4, 5, 4]).pack(), "places": ["dome", "glider", "crawler"], "shape": "wedge", "seed": 8, "orders": ["press"], "rewarded": won, "played": 9})
		found = SaveGame.read()
		equal([found.how, found.data.stage, found.data.get("moved", ""), found.data.get("places", [])],
			[SaveGame.FINE, SaveGame.BATTLE, "", [Kins.SHELL, Kins.LANCE, Kins.ROOT]] if won else [SaveGame.FINE, SaveGame.HOME, "battle", []], "Trận của bản 5.2, đã thắng: %s" % won)
	SaveGame.clear()
	return true


## Từ bản 5.2.6 đáy biển đổi chỗ, nên chuyến đang dở của bản cũ phải đi lại từ tổ. Mọi thứ khác vẫn còn nguyên.
func test_a_trip_on_the_old_map_starts_over() -> bool:
	_use("map-cu")
	var roster := _roster([4])
	roster.given["glider"] = "Trôi"
	var sheet := _trip(roster, "glider", trips.set_out(roster, "glider", trips.turn_for("glider")))
	_write_as(3, sheet.merged({"played": 5}))
	var found := SaveGame.read()
	equal([found.how, found.data.stage, found.data.moved, found.data.played], [SaveGame.FINE, SaveGame.HOME, "map", 5], "Chuyến dở trên map cũ")
	equal(Roster.unpack(found.data.roster).pack(), roster.pack(), "Đội, thứ mang theo và tên đã đặt")
	for stage: Dictionary in [{"stage": SaveGame.HOME, "roster": roster.pack()}, {"stage": SaveGame.LESSON, "roster": roster.pack(), "body": "dome"}]:
		_write_as(3, stage)
		equal(SaveGame.read().data.stage, stage.stage, "Không ở giữa chuyến thì mở ra đúng chỗ cũ")
	SaveGame.clear()
	return true


## Trạng thái ba nhóm như bản 5.1 đã lưu: mỗi nhóm là [thân, phái, số con, tên].
func _old_flock(groups: Array) -> Dictionary:
	var state := RunState.new()
	state.season = 12
	state.armor = 2
	state.recall = 1
	state.named.assign(["Dạt", "Trôi", "Khách"])
	state.groups.clear()
	for one: Array in groups:
		var group := RunState.new_group("slant", one[2])
		group.merge({"body": one[0], "kin": one[1], "leader": one[3]}, true)
		state.groups.append(group)
	return SaveGame.pack(state)


## Ghi một ván như thể bản cũ đã ghi nó.
func _write_as(version: int, data: Dictionary) -> void:
	SaveGame.clear()
	var body := Marshalls.variant_to_base64(data)
	_put(SaveGame.file, JSON.stringify({"version": version, "check": body.md5_text(), "body": body}))


func _put(path: String, text: String) -> void:
	var out := FileAccess.open(path, FileAccess.WRITE)
	out.store_string(text)
	out.close()
