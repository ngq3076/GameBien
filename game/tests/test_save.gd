extends TestCase
## Lưu game: mở lại đúng chỗ, file hỏng thì lùi về bản trước, file của bản khác thì đọc được hoặc báo rõ.

const Film := preload("res://tests/film_second.gd")

var turn := Turn.new("zone_1", "second_run")


func _use(name_: String) -> void:
	Journey.flock = 3
	SaveGame.file = "user://thu-%s.json" % name_
	SaveGame.clear()


func _orders(season: String) -> Dictionary:
	var orders := {}
	for order in season.split(","):
		orders[int(order.get_slice(":", 0))] = order.get_slice(":", 1)
	return orders


## Tắt rồi mở lại sau mỗi mùa, chơi tiếp tới tổ: phải giống hệt ván chơi một lèo.
func test_closing_every_season_changes_nothing() -> bool:
	_use("tung-mua")
	for way: String in [Film.SOLUTION, Film.OTHERS]:
		var straight := turn.start({"armor": 1, "recall": 2}, 11)
		var stopped := straight.copy()
		for season in way.split("/"):
			turn.play_all(straight, _orders(season))
			turn.play_all(stopped, _orders(season))
			SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(stopped)})
			var found := SaveGame.read()
			equal(found.how, SaveGame.FINE, "Đọc lại được mùa %d" % straight.season)
			stopped = SaveGame.unpack(found.data.state, turn.board)
			equal(SaveGame.pack(stopped), SaveGame.pack(straight), "Mùa %d giống hệt" % straight.season)
		ok(stopped.reached_nest, "Vẫn về tới tổ")
	SaveGame.clear()
	equal(SaveGame.read().how, SaveGame.NONE, "Xóa rồi thì không còn ván nào")
	return true


func test_a_broken_file_falls_back() -> bool:
	_use("hong")
	var state := turn.start({}, 3)
	for season in 3:
		state.season = season
		SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(state)})
	var whole := FileAccess.get_file_as_string(SaveGame.file)
	for bad: String in ["", "{", whole.left(whole.length() >> 1), whole.replace("\"body\":\"", "\"body\":\"AAAA"), "[1,2]"]:
		_put(SaveGame.file, bad)
		var found := SaveGame.read()
		equal(found.how, SaveGame.OLDER_COPY, "File hỏng thì dùng bản trước")
		equal(found.data.state.season, 1, "Bản trước là của mùa ngay trước đó")
	# Ghi tiếp lúc file mới nhất đang hỏng thì bản trước vẫn còn lành
	_put(SaveGame.file, "{")
	state.season = 9
	SaveGame.write({"stage": SaveGame.SECOND, "state": SaveGame.pack(state)})
	_put(SaveGame.file, "{")
	equal(SaveGame.read().how, SaveGame.OLDER_COPY, "File hỏng không đè lên bản trước")
	_put(SaveGame.before(), "{")
	equal(SaveGame.read().how, SaveGame.BROKEN, "Hỏng cả hai thì nói là hỏng")
	SaveGame.clear()
	return true


func test_files_of_other_versions() -> bool:
	_use("ban-khac")
	# Bản cũ chưa có vài mục, và có một mục giờ không dùng nữa
	var old := SaveGame.pack(turn.start({}, 3))
	for key: String in ["fallen", "named", "seen"]:
		old.erase(key)
	for group: Dictionary in old.groups:
		group.erase("in_blood")
	old.mood = "cũ"
	SaveGame.write({"stage": SaveGame.SECOND, "state": old})
	var found := SaveGame.read()
	equal(found.how, SaveGame.FINE, "Đọc được file của bản cũ")
	var state := SaveGame.unpack(found.data.state, turn.board)
	ok(not turn.play_all(state, {}).is_empty(), "Chơi tiếp được từ file cũ")
	# Ô không còn trên bàn
	old.groups[0].at = "nowhere"
	SaveGame.clear()
	SaveGame.write({"stage": SaveGame.SECOND, "state": old})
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
				orders.append(BattleScreen.FIRE)
			# Thỉnh thoảng không kịp ra lệnh
			var order := BattleCoach.best(battle, state) if (state.beat + seed_) % 4 != 3 else Battle.NONE
			battle.play(state, order)
			orders.append(order)
			var again := battle.line_up(team, seed_, sizes, shape)
			for old in orders:
				if old == BattleScreen.FIRE:
					battle.fire_up(again)
				else:
					battle.play(again, old)
			equal([again.move, again.water, again.beat, again.sides[1][0].pool, again.morale, again.rng.state],
				[state.move, state.water, state.beat, state.sides[1][0].pool, state.morale, state.rng.state], "Nhịp %d của trận %d" % [state.beat, seed_])
	return true


## Ván của bản 4.2 trở về trước: chặng một chơi tiếp được, từ chặng hai thì báo là của bản khác.
func test_saves_from_before_bodies() -> bool:
	_use("ban-1")
	for stage: String in [SaveGame.FIRST, SaveGame.SECOND, SaveGame.BATTLE]:
		var state := Turn.new().start() if stage == SaveGame.FIRST else turn.start({}, 3)
		SaveGame.write({"stage": stage, "state": SaveGame.pack(state), "crew": []})
		var sheet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveGame.file))
		sheet.version = 1
		_put(SaveGame.file, JSON.stringify(sheet))
		equal(SaveGame.read().how, SaveGame.FINE if stage == SaveGame.FIRST else SaveGame.OTHER_VERSION, "Ván cũ ở chặng %s" % stage)
		SaveGame.clear()
	return true


## Vừa xong chặng một, chưa chia điểm: chỉ cần nhớ số con.
func test_the_flock_waits_between_stages() -> bool:
	_use("giua-chang")
	Journey.flock = 4
	SaveGame.write({"stage": SaveGame.SECOND})
	equal([SaveGame.read().how, SaveGame.read().data.flock], [SaveGame.FINE, 4], "Số con mang sang")
	Journey.flock = 0
	SaveGame.clear()
	return true


func _put(path: String, text: String) -> void:
	var out := FileAccess.open(path, FileAccess.WRITE)
	out.store_string(text)
	out.close()
