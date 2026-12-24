extends TestCase
## Lượt hai: ba nhóm đi cùng lúc, và ba loại điểm thuộc tính.

const Film := preload("res://tests/film_second.gd")

## Đường về của từng nhóm khi chỉ còn mình nó, máy tìm ra.
const LONE: Array[String] = [
	"gravel_flat,before_gap,gravel_flat,before_gap,gravel_flat,warm_pool,gravel_flat,before_gap,narrow_gap,open_sky,slant,moss_shelf,slant,stone_door,second_gap,rock_cleft",
	"slant,moss_shelf,slant,stone_door,second_gap,rock_cleft",
	"moss_shelf,slant,stone_door,second_gap,rock_cleft",
]

var turn := Turn.new("zone_1", "second_run")


func test_solution_brings_everyone_home() -> bool:
	var state := turn.start()
	for season: String in Film.SOLUTION.split("/"):
		var orders := {}
		for order in season.split(","):
			orders[int(order.get_slice(":", 0))] = order.get_slice(":", 1)
		var report := turn.play_all(state, orders)
		ok(not report.is_empty(), "mùa %d không đi được: %s" % [state.season + 1, turn.clash(state, orders)])
		ok(not report.any(func(one: Dictionary) -> bool: return one.type == "attack"), "mùa %d có nhóm bị cắn" % state.season)
	ok(state.reached_nest, "đi đúng lời giải mà chưa về tổ")
	return true


## Còn đúng một nhóm thì vẫn về được mà không bị cắn, nhưng nhóm ở xa nhất chậm hơn cả ba nhóm đi cùng.
func test_nobody_is_ever_stuck() -> bool:
	for who in 3:
		var state := turn.start()
		for i in 3:
			if i != who:
				state.groups[i].size = 0
		var bitten := false
		for area: String in LONE[who].split(","):
			bitten = bitten or turn.play_all(state, {who: area}).any(func(one: Dictionary) -> bool: return one.type == "attack")
		ok(state.reached_nest and not bitten, "nhóm %d đi một mình thì kẹt" % (who + 1))
	ok(Film.SOLUTION.split("/").size() < LONE[0].split(",").size(), "ba nhóm giúp nhau phải nhanh hơn đi một mình")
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
				var choices: Array = turn.reach(state, i) + [state.groups[i].at] + ([Turn.CLEAN] if turn.kins.ready(state.groups[i], Kins.ROOT) else [])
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
					ok(state.hunter_in(state.groups[i].at).get("mood", "fed") == "fed", "seed %d mùa %d: nhóm %d đứng cùng bầy còn đói" % [seed_, season, i + 1])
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
	for armor in [0, 1]:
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
	ok(sizes == [4, 3, 3], "Sinh sản chia lần lượt cho các nhóm, đang là %s" % str(sizes))
	ok(turn.start({"recall": 2}).recall == 2, "Lý trí vào trạng thái")
	return true


## Mất sạch ba nhóm thì thua, còn một con về tổ thì vẫn là về.
func test_lost_and_home() -> bool:
	var state := turn.start()
	for i in 3:
		state.groups[i].size = 0
	state.groups[0].size = 1
	state.groups[0].at = "second_gap"
	state.hunters.clear()
	turn.play_all(state, {0: turn.board.data.nest})
	ok(state.reached_nest and not state.lost, "một con về tổ là về")
	return true


## Nhóm ít con bị cắn thì mất đầu đàn, đúng 3 mùa sau có con khác lên với tên khác.
func test_leader_falls_and_heir_rises() -> bool:
	for size in [2, 3, 4]:
		var state := turn.start()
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


## Bơi liền ba mùa thì vào phái Mũi Lao, lao hai ô một mùa rồi nghỉ đúng hai mùa.
func test_lance_fin() -> bool:
	var state := turn.start()
	for orders: Dictionary in [{1: "slant"}, {1: "stone_door"}, {1: "slant"}]:
		equal(turn.dash_via(state, 1, "second_gap"), "", "chưa vào phái mà đã lao được")
		turn.play_all(state, orders)
	equal(state.groups[1].kin, Kins.LANCE, "bơi ba mùa liền thì phái")
	state.hunters.clear()
	ok("second_gap" in turn.reach(state, 1), "từ Sườn Nghiêng phải lao được tới Khe Thứ Hai")
	var move: Dictionary = turn.play_all(state, {1: "second_gap"})[1]
	equal([move.to, move.via, state.groups[1].at], ["second_gap", "stone_door", "second_gap"], "đường lao")
	for wait in 2:
		ok(not turn.kins.ready(state.groups[1], Kins.LANCE), "còn đang nghỉ mà đã lao được")
		turn.play_all(state, {})
	ok(turn.kins.ready(state.groups[1], Kins.LANCE), "nghỉ hai mùa rồi thì phải lao được")
	state.groups[1].leader = ""
	ok(not turn.kins.ready(state.groups[1], Kins.LANCE), "mất đầu đàn thì mất chiêu")
	return true


## Ăn rồi rút xương ngay thì không để lại vết nào, và nghỉ đúng hai mùa.
func test_bone_root() -> bool:
	var state := turn.start()
	equal(turn.refusal(state, Turn.CLEAN, 2), "tired", "chưa vào phái mà đã rút xương được, lý do")
	for i in 2:
		turn.play_all(state, {})
	equal(state.groups[2].kin, Kins.ROOT, "hai mùa giữa máu thì phái")
	state.hunters.clear()
	state.blood.clear()
	state.prey["moss_shelf"] = 2
	var seen := turn.forecast_all(state, {2: Turn.CLEAN})
	turn.play_all(state, {2: Turn.CLEAN})
	equal(str(seen.state.blood), str(state.blood), "xem trước vết máu")
	equal(int(state.blood.get(turn.board.flows_to("moss_shelf"), 0)), 0, "ăn xong rút xương mà máu vẫn trôi đi")
	for wait in 2:
		equal(turn.refusal(state, Turn.CLEAN, 2), "tired", "còn nghỉ, lý do")
		turn.play_all(state, {})
	equal(turn.refusal(state, Turn.CLEAN, 2), "", "nghỉ đủ rồi, lý do")
	return true


func test_first_run_has_no_kin() -> bool:
	var first := Turn.new()
	var state := first.start()
	for i in 8:
		first.play(state, state.group_at)
	equal(state.groups[0].kin, "", "lượt đầu chưa có phái")
	return true


## Đầu đàn đã hóa hình thì lượt sau quay lại dẫn đúng nhóm của nó, không nhóm nào trùng tên.
func test_the_risen_leader_comes_back() -> bool:
	for seed_ in 12:
		var turn := Turn.new("zone_1", "second_run")
		var state := turn.start({}, seed_)
		var taken: String = state.groups[2].leader
		turn.leaders.bring_back(state, 0, taken)
		equal(state.groups[0].leader, taken, "Tên đầu đàn cũ")
		var names := state.groups.map(func(group: Dictionary) -> String: return group.leader)
		ok(names[0] != names[1] and names[1] != names[2] and names[0] != names[2], "Ba tên phải khác nhau: %s" % [names])
	return true
