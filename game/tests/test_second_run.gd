extends TestCase
## Chặng nuôi đàn: ba nhóm đi cùng lúc, mọc thân, lên phái, đủ con mới vào tổ, và ba loại điểm thuộc tính.

const Film := preload("res://tests/film_second.gd")

var turn := Turn.new("zone_1", "second_run")


func test_solution_brings_everyone_home() -> bool:
	for way: Array in [[Film.SOLUTION, [Kins.ROOT, Kins.SHELL, Kins.LANCE], ["clean", "seal"]],
			[Film.OTHERS, [Kins.MAW, Kins.BLOOM, Kins.LANCE], ["trap", "caught", "venom", "venom_drift"]]]:
		var state := turn.start()
		var seen := {}
		for season: String in (way[0] as String).split("/"):
			var orders := {}
			for order in season.split(","):
				orders[int(order.get_slice(":", 0))] = order.get_slice(":", 1)
			var report := turn.play_all(state, orders)
			ok(not report.is_empty(), "mùa %d không đi được: %s" % [state.season + 1, turn.clash(state, orders)])
			ok(not _bitten(report), "mùa %d có nhóm bị cắn" % state.season)
			for one in report:
				seen[one.type] = true
		ok(state.reached_nest, "đi đúng lời giải mà chưa về tổ")
		for kin: String in way[1]:
			ok(state.groups.any(func(group: Dictionary) -> bool: return group.kin == kin), "lời giải phải nuôi ra %s" % kin)
		ok(seen.has_all(way[2] as Array), "lời giải phải có đủ các chuyện %s" % [way[2]])
	return true


## Nhóm mất trắng thì nhóm đông nhất tách một con sang, bắt đầu lại từ vi khuẩn. Mất cả ba mới là thua.
func test_a_lost_group_is_founded_again() -> bool:
	for sizes: Array in [[0, 5, 4], [0, 1, 1]]:
		var state := turn.start()
		state.hunters.clear()
		for i in 3:
			state.groups[i].size = sizes[i]
			state.groups[i].kin = Kins.LANCE
		state.groups[1].at = "sun_step"
		state.prey.clear()
		var report := turn.play_all(state, {})
		equal(report.filter(func(one: Dictionary) -> bool: return one.type == "founded").size(), 1, "Số nhóm được gây lại")
		equal([state.groups[0].size, state.groups[0].kin, state.groups[0].body], [1, "", ""], "Nhóm gây lại là một con vi khuẩn")
		equal(state.groups[1].size, 4 if sizes[1] == 5 else 1, "Nhóm dư con thì cho đi một, không dư thì thôi")
		ok(not state.lost, "Còn con thì chưa thua")
		for wait in 4:
			turn.play_all(state, {})
		ok(state.groups[0].leader != "", "Nhóm mới rồi cũng có đầu đàn")
	var gone := turn.start()
	for group in gone.groups:
		group.size = 0
	turn.play_all(gone, {})
	ok(gone.lost and not gone.reached_nest, "Mất cả ba nhóm thì thua")
	return true


## 200 ván bừa: xem trước phải đúng y như lúc chơi thật, không ô nào có hai nhóm, không ai kẹt.
func test_forecast_matches_play() -> bool:
	for seed_ in 200:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_
		var state := turn.start({"armor": seed_ % 3, "brood": seed_ % 4})
		for season in 40:
			var orders := {}
			for i in 3:
				var choices: Array = turn.reach(state, i) + [state.groups[i].at] + Turn.SKILLS.keys().filter(func(skill: String) -> bool: return turn.refusal(state, skill, i) == "")
				orders[i] = choices[rng.randi() % choices.size()]
				if turn.clash(state, orders) != "":
					orders.erase(i)
			if turn.clash(state, orders) != "":
				orders = {}
			var seen := turn.forecast_all(state, orders)
			var report := turn.play_all(state, orders)
			ok(str(seen.report) == str(report) and str(seen.state.groups) == str(state.groups) and str(seen.state.fallen) == str(state.fallen), "seed %d mùa %d: xem trước khác lúc chơi" % [seed_, season])
			var places := range(3).filter(func(i: int) -> bool: return state.active(i)).map(func(i: int) -> String: return state.groups[i].at)
			ok(places.all(func(at: String) -> bool: return places.count(at) == 1), "seed %d mùa %d: hai nhóm chung một ô" % [seed_, season])
			for i in 3:
				if state.active(i):
					ok(not Hunters.hungry(state.hunter_in(state.groups[i].at)), "seed %d mùa %d: nhóm %d đứng cùng bầy còn đói" % [seed_, season, i + 1])
			if state.reached_nest or state.lost:
				break
	return true


func test_one_area_holds_one_group() -> bool:
	var state := turn.start()
	ok(turn.clash(state, {1: "slant", 2: "slant"}) == "crowded", "hai nhóm tới cùng một ô mà không báo")
	ok(turn.clash(state, {1: "slant", 2: "moss_shelf"}) == "", "hai ô khác nhau thì phải đi được")
	ok(turn.play_all(state, {1: "slant", 2: "slant"}).is_empty() and state.season == 0, "lệnh không đi được mà mùa vẫn qua")
	return true


## Đi vào ô có máu loang tới khi bị cắn, có Giáp thì không mất con nào.
func test_armor_takes_one_bite() -> bool:
	for armor: int in [0, 1]:
		var state := turn.start({"armor": armor})
		var bite := {}
		for season in 8:
			var found := turn.play_all(state, {1: "open_sky"}).filter(func(one: Dictionary) -> bool: return one.type == "attack" and one.group == 1)
			if not found.is_empty():
				bite = found[0]
				break
		ok(not bite.is_empty(), "ăn mãi ở Khoảng Trời mà bầy không tới")
		ok(bite.get("blocked", false) == (armor == 1) and (int(bite.get("lost", 0)) == 0) == (armor == 1), "Giáp %d đỡ sai" % armor)
		ok(state.armor == 0, "Giáp dùng rồi phải hết")
	return true


func test_points() -> bool:
	ok(Reward.points(1) == 1 and Reward.points(4) == 4 and Reward.points(5) == 5, "mỗi con một điểm")
	ok(Reward.points(8) == 5, "nhiều nhất năm điểm")
	var sizes := turn.start({"brood": 4}).groups.map(func(group: Dictionary) -> int: return group.size)
	ok(sizes == [3, 2, 2], "Sinh sản chia lần lượt cho các nhóm, đang là %s" % str(sizes))
	ok(turn.start({"recall": 2}).recall == 2, "Lý trí vào trạng thái")
	return true


## Thiếu con hay chưa lên phái thì không vào tổ được. Cả ba vào rồi mới xong.
func test_the_nest_takes_only_grown_groups() -> bool:
	var state := turn.start()
	state.hunters.clear()
	var nest: String = turn.board.data.nest
	var kins: Array[String] = [Kins.ROOT, Kins.SHELL, Kins.LANCE]
	for i in 3:
		state.groups[i].at = "second_gap"
		state.groups[i].size = 3
		equal(turn.refusal(state, nest, i), "few", "Ba con thì chưa vào được, lý do")
		state.groups[i].size = 4
		equal(turn.refusal(state, nest, i), "young", "Chưa lên phái thì chưa vào được, lý do")
		state.groups[i].kin = kins[i]
		ok(not state.reached_nest, "Chưa đủ ba nhóm mà đã xong")
		turn.play_all(state, {i: nest})
	ok(state.reached_nest and not state.lost and state.total() >= 12, "Đủ ba nhóm về tổ thì xong, có ít nhất 12 con")
	return true


## Sống ba mùa ở nhà của một thân thì có thân đó, và mỗi thân chỉ một nhóm theo.
func test_bodies_come_from_places() -> bool:
	var places := {"warm_pool": "crawler", "blind_hollow": "crawler", "slant": "dome", "moss_shelf": "dome", "whirl_pit": "glider", "deep_run": "glider"}
	for area: String in places:
		var state := turn.start()
		state.hunters.clear()
		state.groups[0].at = area
		state.groups[1].size = 0
		state.groups[2].size = 0
		for season in 3:
			equal(state.groups[0].body, "", "Chưa đủ mùa, thân")
			turn.play_all(state, {})
		equal(state.groups[0].body, places[area], "Ba mùa ở %s thì thân" % area)
	var two := turn.start()
	two.hunters.clear()
	two.groups[0].body = "dome"
	two.groups[2].at = "moss_shelf"
	for season in 5:
		turn.play_all(two, {})
	equal(two.groups[2].body, "", "Thân đã có nhóm khác theo")
	return true


## Ở đúng nhà của thân mình thì một con mồi bằng hai.
func test_home_feeds_better() -> bool:
	for body: String in ["", "crawler", "dome"]:
		var state := turn.start()
		state.hunters.clear()
		state.groups[0].body = body
		turn.play_all(state, {})
		equal([state.groups[0].size, state.groups[0].food], [2, 0] if body == "crawler" else [1, 1], "Ăn ở Vũng Ấm với thân %s" % body)
	return true


## Thua Kẻ Nuốt thì về nuôi tiếp: còn phái, còn tên, mỗi nhóm về đúng nhà mình, và về lại tổ được.
func test_regrouping_after_a_lost_battle() -> bool:
	var old := turn.start({"armor": 1, "recall": 2}, 5)
	old.season = 23
	var bodies: Array[String] = ["glider", "crawler", "dome"]
	for i in 3:
		old.groups[i].body = bodies[i]
		old.groups[i].kin = turn.kins.rules.bodies[bodies[i]].kins[i % turn.kins.rules.bodies[bodies[i]].kins.size()]
		old.groups[i].size = 4
	var state := turn.regroup(old, [1, 3, 1])
	equal(state.groups.map(func(group: Dictionary) -> int: return group.size), [1, 3, 1], "Số con còn lại")
	equal([state.season, state.armor, state.recall], [23, 1, 2], "Mùa, Giáp, Lý trí")
	for i in 3:
		equal([state.groups[i].kin, state.groups[i].leader], [old.groups[i].kin, old.groups[i].leader], "Phái và đầu đàn nhóm %d" % (i + 1))
		equal(turn.kins.home_of(turn.board.areas[state.groups[i].at].terrain), bodies[i], "Nhóm %d về nhà của" % (i + 1))
	return true


## Nhóm ít con bị cắn thì mất đầu đàn, đúng 3 mùa sau có con khác lên với tên khác.
func test_leader_falls_and_heir_rises() -> bool:
	for size: int in [2, 3, 4]:
		var state := turn.start()
		state.groups[0].size = 4
		state.groups[1].size = size
		var first: String = state.groups[1].leader
		var died := -1
		while state.season < 8 and died < 0:
			for one in turn.play_all(state, {}):
				if one.type == "attack" and one.group == 1:
					died = state.season
					ok((one.leader == first) == (size < 4), "nhóm %d con: đầu đàn chết sai luật" % size)
		ok(died > 0, "nhóm ở Khoảng Trời ăn mãi mà không bị cắn")
		if size >= 4:
			ok(state.groups[1].leader == first and state.fallen.is_empty(), "đông thì phải che được đầu đàn")
			continue
		equal(state.fallen[0].name, first, "tên ghi lại")
		equal(state.fallen[0].season, died, "mùa ghi lại")
		state.hunters.clear()
		for wait in 3:
			equal(state.groups[1].leader, "", "còn %d mùa nữa mới có con kế thừa, đầu đàn" % (3 - wait))
			turn.play_all(state, {})
		ok(not state.groups[1].leader in ["", first], "sau 3 mùa phải có đầu đàn tên khác")
	return true


func test_names_never_repeat() -> bool:
	var tables: Dictionary = DataFiles.read("names")
	var all: Array = tables.wave + tables.alone + tables.blood + tables.grown
	for name_: String in all:
		equal(all.count(name_), 1, "số lần có tên " + name_)
	for seed_ in 20:
		var state := turn.start({}, seed_)
		for i in all.size() - 3:
			turn.leaders.crown(state, i % 3, ["alone", "blood", "grown"][i % 3])
		equal(state.named.size(), all.size(), "số tên đã đặt")
		for name_ in state.named:
			ok(state.named.count(name_) == 1, "tên %s lặp với hạt giống %d" % [name_, seed_])
	return true


func test_fallen_are_remembered() -> bool:
	Progress.file = "user://tien-do-thu-ten.cfg"
	DirAccess.remove_absolute(Progress.file)
	Progress.earn(3)
	Progress.remember([{"name": "Lì", "group": 0, "at": "slant", "season": 4}] as Array[Dictionary])
	Progress.earn(4)
	equal(Progress.points(), 4, "điểm")
	equal(Progress.fallen().size(), 1, "số tên biển nhớ")
	equal(Progress.fallen()[0].name, "Lì", "tên biển nhớ")
	DirAccess.remove_absolute(Progress.file)
	return true


## Lướt có ba con, bơi liền ba mùa thì lên Mũi Lao, lao hai ô một mùa rồi nghỉ đúng hai mùa.
func test_lance_fin() -> bool:
	var state := turn.start()
	state.hunters.clear()
	state.groups[1].body = "glider"
	state.groups[1].size = 3
	for orders: Dictionary in [{1: "slant"}, {1: "stone_door"}, {1: "slant"}]:
		equal(turn.dash_via(state, 1, "second_gap"), "", "chưa vào phái mà đã lao được")
		turn.play_all(state, orders)
	equal(state.groups[1].kin, Kins.LANCE, "bơi ba mùa liền thì phái")
	ok("second_gap" in turn.reach(state, 1), "từ Sườn Nghiêng phải lao được tới Khe Thứ Hai")
	var move: Dictionary = turn.play_all(state, {1: "second_gap"})[1]
	equal([move.to, move.via, state.groups[1].at], ["second_gap", "stone_door", "second_gap"], "đường lao")
	_rests(state, 1, Kins.LANCE)
	state.groups[1].leader = ""
	ok(not turn.kins.ready(state.groups[1], Kins.LANCE), "mất đầu đàn thì mất chiêu")
	return true


## Trườn đứng hai mùa giữa máu thì lên Rễ Xương. Ăn rồi rút xương ngay thì không để lại vết nào.
func test_bone_root() -> bool:
	var state := turn.start()
	state.hunters.clear()
	state.groups[0].body = "crawler"
	state.groups[0].size = 3
	equal(turn.refusal(state, Turn.CLEAN, 0), "tired", "chưa vào phái mà đã rút xương được, lý do")
	for i in 2:
		turn.play_all(state, {})
	equal(state.groups[0].kin, Kins.ROOT, "hai mùa giữa máu thì phái")
	state.blood.clear()
	state.groups[0].at = "moss_shelf"
	state.groups[2].at = "warm_pool"
	state.prey["moss_shelf"] = 2
	var seen := turn.forecast_all(state, {0: Turn.CLEAN})
	turn.play_all(state, {0: Turn.CLEAN})
	equal(str(seen.state.blood), str(state.blood), "xem trước vết máu")
	equal(int(state.blood.get(turn.board.flows_to("moss_shelf"), 0)), 0, "ăn xong rút xương mà máu vẫn trôi đi")
	_rests(state, 0, Kins.ROOT)
	return true


## Vòm nằm yên ba mùa thì lên Mai Đá. Khép tổ thì máu không ra, bầy săn không vào.
func test_stone_shell() -> bool:
	var state := turn.start()
	state.groups[2].body = "dome"
	state.groups[2].size = 3
	state.groups[2].still = 0
	var pack := state.hunters[1]
	state.hunters.clear()
	for i in 3:
		equal(state.groups[2].kin, "", "nằm chưa đủ mùa, phái")
		turn.play_all(state, {})
	equal(state.groups[2].kin, Kins.SHELL, "nằm yên ba mùa thì phái")
	state.hunters.append(pack)
	pack.at = "slant"
	pack.mood = "follow"
	state.blood.clear()
	state.prey["moss_shelf"] = 2
	for order: String in [Turn.SEAL, "moss_shelf"]:
		var trial := state.copy()
		var report := turn.play_all(trial, {2: order})
		var bitten := report.any(func(one: Dictionary) -> bool: return one.type == "attack" and one.group == 2)
		equal(bitten, order != Turn.SEAL, "Bầy săn sát bên, bị cắn khi ra lệnh %s" % order)
		if order == Turn.SEAL:
			equal(int(trial.blood.get("deep_run", 0)), 0, "Khép tổ thì máu không trôi ra")
			ok(int(trial.blood.get("moss_shelf", 0)) > 0, "Máu dồn lại trong ô")
			_rests(trial, 2, Kins.SHELL)
	return true


## Trườn nằm rình hai mùa liền trong nước sạch thì lên Hàm Cát. Bầy săn bơi vào bẫy thì không cắn được, nằm lại hai mùa.
func test_sand_maw() -> bool:
	var state := turn.start()
	var pack := state.hunters[0]
	state.hunters.clear()
	state.groups[0].merge({"body": "crawler", "size": 3, "at": "gravel_flat"}, true)
	equal(turn.refusal(state, Turn.TRAP, 0), "tired", "chưa vào phái mà đã giăng bẫy được, lý do")
	turn.play_all(state, {})
	equal(state.groups[0].kin, "", "rình một mùa, phái")
	turn.play_all(state, {})
	equal(state.groups[0].kin, Kins.MAW, "rình hai mùa liền thì phái")
	state.hunters.append(pack)
	pack.at = "before_gap"
	state.blood["gravel_flat"] = 3
	var plain := state.copy()
	ok(_bitten(turn.play_all(plain, {})), "Không giăng bẫy mà bầy đói bơi vào thì phải bị cắn")
	var seen := turn.forecast_all(state, {0: Turn.TRAP})
	var report := turn.play_all(state, {0: Turn.TRAP})
	equal(str(seen.report), str(report), "xem trước cú giăng bẫy")
	ok(not _bitten(report) and report.any(func(one: Dictionary) -> bool: return one.type == "caught"), "Bẫy phải giữ được bầy săn: %s" % [report])
	equal([pack.at, pack.mood, state.groups[0].size], ["gravel_flat", "held", 3], "Bầy mắc bẫy nằm ở")
	ok(not turn.kins.ready(state.groups[0], Kins.MAW), "Giăng bẫy xong phải nghỉ")
	var stays := state.copy()
	ok(not _bitten(turn.play_all(stays, {})), "Mùa đầu bầy còn kẹt")
	ok(_bitten(turn.play_all(stays, {})), "Hết hạn mà còn nằm chung thì bị cắn")
	turn.play_all(state, {0: "warm_pool"})
	equal(turn.refusal(state, "gravel_flat", 0), "", "Ô có bầy mắc bẫy thì vẫn đi qua được, lý do")
	turn.play_all(state, {})
	equal(pack.mood, "return", "Hết hạn thì bầy vùng ra")
	return true


## Ăn ở nhà thì có máu, nên không tính là rình. Vừa bơi tới cũng không tính.
func test_lurking_needs_clean_water() -> bool:
	var state := turn.start()
	state.hunters.clear()
	state.groups[0].merge({"body": "crawler", "size": 2}, true)
	turn.play_all(state, {})
	equal(state.groups[0].lurk, 0, "Vừa ăn xong, số mùa rình")
	turn.play_all(state, {0: "gravel_flat"})
	equal(state.groups[0].lurk, 0, "Vừa bơi tới, số mùa rình")
	turn.play_all(state, {})
	equal([state.groups[0].lurk, state.groups[0].in_blood], [1, 1], "Rình và đứng giữa máu đếm riêng")
	return true


## Vòm ở sát bầy đói hai mùa thì lên Hoa Nọc. Nọc trôi như máu, bầy săn không vào và không ở lại được ô có nọc.
func test_venom_bloom() -> bool:
	var state := turn.start()
	state.groups[2].merge({"body": "dome", "size": 3, "at": "stone_door"}, true)
	# Dọn hết mồi để cả vùng không có giọt máu nào kéo bầy đi chỗ khác
	for area in state.prey:
		state.prey[area] = 0
	turn.play_all(state, {})
	equal(state.groups[2].kin, "", "ở sát một mùa, phái")
	turn.play_all(state, {})
	equal(state.groups[2].kin, Kins.BLOOM, "ở sát hai mùa thì phái")
	var pack := state.hunters[1]
	equal([pack.at, pack.mood], ["second_gap", "guard"], "Bầy chắn Khe Thứ Hai")
	turn.play_all(state, {2: Turn.VENOM})
	equal(int(state.venom.get("second_gap", 0)), 2, "Nọc trôi xuống khe, còn")
	equal(int(state.venom.get("stone_door", 0)), 0, "Chỗ cũ sạch nọc, còn")
	turn.play_all(state, {})
	ok(pack.at != "second_gap" and pack.at != "stone_door", "Nọc tới thì bầy phải bỏ khe, đang ở %s" % pack.at)
	equal(turn.refusal(state, "second_gap", 2), "", "Khe trống rồi thì vào được, lý do")
	equal(int(state.venom.get("blind_hollow", 0)), 1, "Nọc trôi tiếp, còn")
	turn.play_all(state, {})
	ok(state.venom.is_empty(), "Ba mùa thì nọc tan hết: %s" % state.venom)
	return true


func test_venom_stops_hunters_and_food() -> bool:
	var state := turn.start()
	var pack := state.hunters[1]
	state.hunters.remove_at(0)
	state.blood["stone_door"] = 5
	state.venom["stone_door"] = 2
	turn.play_all(state, {})
	equal(pack.at, "second_gap", "Máu gọi mà ô đó có nọc thì bầy đứng ngoài, ở")
	state.venom = {"moss_shelf": 3}
	state.groups[2].at = "moss_shelf"
	var had: int = state.prey["moss_shelf"]
	turn.play_all(state, {})
	equal(state.prey["moss_shelf"], had, "Ô có nọc thì không ai ăn được, mồi còn")
	# Không còn ô nào trống thì nằm im, và không cắn ai
	var boxed := turn.start()
	var held := boxed.hunters[1]
	boxed.hunters.remove_at(0)
	boxed.venom = {"second_gap": 3, "stone_door": 3, "blind_hollow": 3}
	var report := turn.play_all(boxed, {})
	equal(held.at, "second_gap", "Bị nọc vây thì nằm im ở")
	ok(not _bitten(report), "Đang trúng nọc mà vẫn cắn được")
	return true


## Hai ngả đếm riêng, xong trước theo trước, và việc đã xong thì không mất.
func test_the_first_deed_wins_and_stays() -> bool:
	var state := turn.start()
	state.hunters.clear()
	state.groups[2].merge({"body": "dome", "size": 2, "at": "slant"}, true)
	for i in 3:
		turn.play_all(state, {})
	equal([state.groups[2].kin, state.groups[2].calling], ["", Kins.SHELL], "Hai con thì đợi, việc đã xong")
	turn.play_all(state, {2: "stone_door"})
	equal([state.groups[2].still, state.groups[2].calling], [0, Kins.SHELL], "Bơi đi thì việc đã xong vẫn còn")
	state.groups[2].size = 3
	turn.play_all(state, {})
	equal(state.groups[2].kin, Kins.SHELL, "Đủ ba con là lên ngay")
	# Hai việc xong cùng mùa thì theo việc khó hơn
	var both := turn.start()
	both.groups[2].merge({"body": "dome", "size": 3, "at": "stone_door", "still": 2, "near": 1}, true)
	turn.play_all(both, {2: "stone_door"})
	equal(both.groups[2].kin, Kins.BLOOM, "Xong cả hai việc cùng mùa thì")
	return true


func _bitten(report: Array[Dictionary]) -> bool:
	return report.any(func(one: Dictionary) -> bool: return one.type == "attack")


## Ra chiêu xong phải nghỉ đúng hai mùa.
func _rests(state: RunState, index: int, kin: String) -> void:
	state.hunters.clear()
	for wait in 2:
		ok(not turn.kins.ready(state.groups[index], kin), "còn đang nghỉ mà đã ra chiêu được")
		turn.play_all(state, {})
	ok(turn.kins.ready(state.groups[index], kin), "nghỉ hai mùa rồi thì phải ra chiêu được")


func test_first_run_has_no_kin() -> bool:
	var first := Turn.new()
	var state := first.start()
	for i in 8:
		first.play(state, state.group_at)
	equal(state.groups[0].kin, "", "lượt đầu chưa có phái")
	return true
