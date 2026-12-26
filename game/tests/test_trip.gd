extends TestCase
## Chuyến nuôi: một nhóm rời tổ, mọc thân, chọn ngả, lên phái, đủ con thì về. Bầy Mút ngủ tới khi có đứa lột xác.

const TRIPS := {"crawler": [Kins.ROOT, Kins.MAW], "dome": [Kins.SHELL, Kins.BLOOM], "glider": [Kins.LANCE]}
## Năm đường mẫu trong docs/features/nuoi-dan/design.md, đi từ một con.
const ROADS := {
	Kins.ROOT: "second_gap,blind_hollow,second_gap,stone_door,slant,open_sky,narrow_gap,before_gap,gravel_flat,warm_pool,warm_pool,gravel_flat,before_gap,narrow_gap,open_sky,clean,slant,stone_door,second_gap,rock_cleft",
	Kins.MAW: "second_gap,blind_hollow,second_gap,stone_door,slant,open_sky,narrow_gap,before_gap,gravel_flat,warm_pool,warm_pool,warm_pool,trap,gravel_flat,before_gap,lower_run,narrow_gap,open_sky,trap,slant,stone_door,second_gap,rock_cleft",
	Kins.SHELL: "second_gap,stone_door,sun_step,open_sky,open_sky,slant,moss_shelf,moss_shelf,moss_shelf,moss_shelf,seal,slant,stone_door,second_gap,rock_cleft",
	Kins.BLOOM: "second_gap,stone_door,sun_step,open_sky,open_sky,slant,moss_shelf,slant,stone_door,second_gap,blind_hollow,venom,deep_run,blind_hollow,second_gap,rock_cleft",
	Kins.LANCE: "second_gap,stone_door,sun_step,open_sky,narrow_gap,lower_run,whirl_pit,lower_run,narrow_gap,open_sky,moss_shelf,slant,stone_door,rock_cleft",
}

## Mồi trong chuyến nuôi rải ngẫu nhiên (D-090), nên đường mẫu phải đi trên một lần rải cố định.
const LAID := {"warm_pool": 3, "blind_hollow": 2, "sun_step": 2, "moss_shelf": 2, "open_sky": 2, "whirl_pit": 3}


## Đặt mồi đúng chỗ của đường mẫu.
static func laid(state: RunState) -> RunState:
	for id in state.prey:
		state.prey[id] = LAID.get(id, 0)
	return state


static func trip(body: String) -> Turn:
	return Turn.new("zone_1", "trip_" + body)


## Bầy nằm ngay ngoài cửa tổ, ở Khe Thứ Hai.
static func gate(state: RunState) -> Dictionary:
	return state.hunters.filter(func(one: Dictionary) -> bool: return one.id == "pack_b")[0]


## Đi năm đường mẫu: mọc thân đúng thân của chuyến, chọn ngả, lên phái, dùng chiêu, không ai bị cắn, về đủ bốn con.
func test_the_five_sample_roads() -> bool:
	for body: String in TRIPS:
		var turn := trip(body)
		for aim: String in TRIPS[body]:
			var state := laid(turn.start())
			ok(state.groups[0].leader != "", "Con rời tổ phải có tên ngay")
			equal([state.group_at, state.group_size], [turn.board.data.nest, 1], "Lên đường từ tổ với một con")
			for step: String in ROADS[aim].split(","):
				var report := turn.play(state, step)
				ok(not report.is_empty(), "%s: mùa %d không đi được %s" % [aim, state.season + 1, step])
				ok(not _bitten(report), "%s: mùa %d bị cắn" % [aim, state.season])
				if state.groups[0].body != "" and state.groups[0].aim == "":
					equal(state.groups[0].body, body, "Chuyến này chỉ mọc được thân")
					ok(turn.kins.choose(state.groups[0], aim), "Có thân rồi thì chọn được ngả %s" % aim)
			equal([state.groups[0].kin, state.reached_nest, state.total()], [aim, true, 5 if aim == Kins.MAW else 4], "Đi hết đường mẫu của %s" % aim)
	return true


## Mùa nào làm được việc thì báo ngay trong mùa đó, để bảng góc trái và biển cùng cho thấy.
func test_good_seasons_are_told() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	equal(_gains(turn.play(state, "second_gap")), [], "Lối qua thì không nắn được gì")
	equal(_gains(turn.play(state, "blind_hollow")), [Kins.BODY], "Mùa đầu ở vùng sống thứ nhất báo là")
	equal(_gains(turn.play(state, "blind_hollow")), [], "Vùng này sống đủ rồi thì ở thêm không báo gì")
	state.groups[0].lived["sand"] = 1
	turn.play(state, "blind_hollow")
	equal(state.groups[0].body, "crawler", "Đủ cả hai vùng thì thân")
	turn.kins.choose(state.groups[0], Kins.ROOT)
	state.blood["blind_hollow"] = 3
	equal(_gains(turn.play(state, "blind_hollow")), [Kins.ROOT], "Mùa đúng việc của ngả báo là")
	turn.kins.choose(state.groups[0], Kins.MAW)
	equal(_gains(turn.play(state, "second_gap")), [Kins.BROKEN], "Bỏ dở việc phải làm liền thì cũng báo là")
	equal(_gains(turn.play(state, "rock_cleft")), [], "Nằm trong tổ thì không có gì để báo")
	var fresh := trip("dome")
	var other := fresh.start()
	fresh.play(other, "second_gap")
	equal(_gains(fresh.play(other, "blind_hollow")), [], "Ở vùng sống của thân khác thì không có gì để báo")
	return true


func _gains(report: Array[Dictionary]) -> Array:
	return report.filter(func(one: Dictionary) -> bool: return one.type == "deed").map(func(one: Dictionary) -> String: return one.gain)


## Chưa có thân thì chưa chọn được, thân nào chỉ chọn được ngả của thân đó, lên phái rồi thì thôi. Chưa chọn thì chưa lên phái.
func test_choosing_a_path() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	var group := state.groups[0]
	ok(not turn.kins.choose(group, Kins.ROOT), "Chưa có thân mà đã chọn được ngả")
	group.merge({"body": "crawler", "at": "blind_hollow"}, true)
	ok(not turn.kins.choose(group, Kins.SHELL), "Trườn mà chọn được ngả của Vòm")
	for i in 3:
		turn.play(state, "blind_hollow")
	equal(group.kin, "", "Làm đủ việc mà chưa chọn thẻ nào thì phái")
	ok(turn.kins.choose(group, Kins.MAW) and turn.kins.choose(group, Kins.ROOT), "Đổi ngả được tới lúc lên phái")
	equal(turn.kins.deed_left(group, Kins.MAW), 0, "Việc của ngả kia đã làm thì không mất, còn")
	turn.play(state, "blind_hollow")
	equal(group.kin, Kins.ROOT, "Chọn rồi, đủ việc rồi thì mùa sau lên phái")
	ok(not turn.kins.choose(group, Kins.MAW), "Lên phái rồi mà vẫn đổi được ngả")
	return true


## Mỗi thân đúng hai vùng sống, phải ở mỗi vùng một mùa. Ở lì một vùng, ở vùng của thân khác, hay nằm trong tổ đều không ra gì.
func test_bodies_need_both_places() -> bool:
	var pairs := {"crawler": ["warm_pool", "blind_hollow"], "dome": ["sun_step", "moss_shelf"], "glider": ["open_sky", "whirl_pit"], "": ["slant", "rock_cleft"]}
	for body: String in TRIPS:
		var turn := trip(body)
		for owner: String in pairs:
			for order: Array in [pairs[owner], [pairs[owner][1], pairs[owner][0]]]:
				var state := turn.start()
				state.hunters.clear()
				for area: String in order:
					for season in 3:
						state.group_at = area
						equal(state.groups[0].body, "" if area == order[0] or season == 0 or owner != body else body, "Chuyến %s, đang ở %s mùa %d, thân" % [body, area, season])
						turn.play(state, area)
				equal(state.groups[0].body, body if owner == body else "", "Chuyến %s, sống đủ ở %s thì thân" % [body, order])
	return true


## Mồi chỉ có ở sáu vùng sống. Lối qua thì trơ trọi, nên đứng một chỗ mà nuôi là không được.
func test_food_grows_only_in_living_places() -> bool:
	for body: String in TRIPS:
		var turn := trip(body)
		var seen := {}
		for luck in 40:
			var state := turn.start({}, luck)
			for area in state.prey:
				if state.prey[area] > 0:
					seen[area] = true
		for area: String in turn.board.areas:
			equal(seen.has(area), turn.kins.home_of(turn.board.areas[area].terrain) != "", "Chuyến %s: rải 40 lần, %s có lúc có mồi" % [body, area])
	return true


## Có thân rồi thì ở đúng nhà một con mồi bằng hai.
func test_home_feeds_better() -> bool:
	var turn := trip("crawler")
	for body: String in ["", "crawler"]:
		var state := turn.start()
		state.groups[0].merge({"body": body, "at": "blind_hollow"}, true)
		state.prey["blind_hollow"] = 2
		turn.play(state, "blind_hollow")
		equal([state.group_size, state.food], [2, 0] if body != "" else [1, 1], "Ăn ở Hốc Cụt với thân '%s'" % body)
	return true


## Bầy no ngủ say thì đứng cùng ô, ăn sát bên, máu chảy tới tận chỗ nó cũng không sao.
func test_a_sleeping_pack_harms_nobody() -> bool:
	for body: String in TRIPS:
		var turn := trip(body)
		equal(turn.start().hunters.map(func(one: Dictionary) -> Array: return [one.at, one.size]), [["narrow_gap", 4], ["second_gap", 6]], "Hai bầy nằm chắn hai khe")
		for i in 2:
			var state := turn.start()
			var pack := state.hunters[i]
			state.group_at = pack.at
			for season in 12:
				state.blood[pack.at] = 6
				ok(not _bitten(turn.play(state, pack.at)), "Bầy đang ngủ mà vẫn cắn")
			equal([pack.mood, pack.at], ["fed", pack.home], "Bầy vẫn ngủ ở")
	return true


## Lên phái là lột xác: ba vết máu ngay chỗ đứng, và bầy tỉnh dậy trong cùng mùa đó.
func test_shedding_wakes_the_pack() -> bool:
	var turn := trip("glider")
	var state := turn.start()
	state.groups[0].merge({"body": "glider", "aim": Kins.LANCE, "swims": 2, "at": "moss_shelf"}, true)
	state.prey.clear()
	var report := turn.play(state, "slant")
	var types := report.map(func(one: Dictionary) -> String: return one.type)
	ok(types.find("kin") >= 0 and types.find("rouse") > types.find("kin"), "Lên phái rồi bầy mới tỉnh: %s" % [types])
	equal(int(state.blood.get("slant", 0)), 3, "Máu ở chỗ lột xác")
	for pack in state.hunters:
		equal([pack.mood, pack.at], ["guard", pack.home], "Bầy vừa tỉnh")
	return true


## Tỉnh rồi mà ba mùa không ngửi thấy gì thì ngủ lại đúng ba mùa, rồi lại tỉnh.
func test_the_pack_naps_again() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	var pack := gate(state)
	turn.hunters.rouse(state)
	for season in 2:
		turn.play(state, "rock_cleft")
		ok(Hunters.hungry(pack), "Mới thức %d mùa mà đã ngủ" % (season + 1))
	turn.play(state, "rock_cleft")
	equal([pack.mood, pack.rest], ["fed", 3], "Thức đủ ba mùa thì ngủ, còn")
	for season in 3:
		ok(not Hunters.hungry(pack), "Đang trong giấc ngủ")
		turn.play(state, "rock_cleft")
	ok(Hunters.hungry(pack), "Ngủ đủ ba mùa thì lại tỉnh")
	return true


## Tổ là nhà: bầy đói mấy, máu trong tổ đậm mấy cũng không vào. Lột xác ngay trong tổ cũng vậy.
func test_the_pack_never_enters_the_nest() -> bool:
	for body: String in TRIPS:
		var turn := trip(body)
		var nest: String = turn.board.data.nest
		var state := turn.start()
		turn.hunters.rouse(state)
		gate(state).at = "second_gap"
		for season in 10:
			state.blood[nest] = 6
			ok(not _bitten(turn.play(state, nest)), "Đang ở trong tổ mà bị cắn")
			ok(gate(state).at != nest, "Chuyến %s, mùa %d: bầy vào tận tổ" % [body, state.season])
	return true


## Đổi ngả trong tổ khi việc của ngả kia đã đủ thì lột xác ngay trong tổ, máu đổ ra đó.
func test_shedding_inside_the_nest_is_safe() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	state.groups[0].merge({"body": "crawler", "aim": Kins.ROOT, "in_blood": 2, "done": [Kins.ROOT]}, true)
	gate(state).at = "second_gap"
	turn.play(state, turn.board.data.nest)
	equal([state.groups[0].kin, int(state.blood.get(turn.board.data.nest, 0))], [Kins.ROOT, 3], "Lột xác trong tổ")
	for season in 5:
		ok(not _bitten(turn.play(state, turn.board.data.nest)), "Lột xác trong tổ rồi bị cắn")
		ok(gate(state).at != turn.board.data.nest, "Bầy theo máu vào tận tổ")
	return true


## Vào tổ lúc nào cũng được. Xong chuyến thì phải đủ con, đã lên phái và đang có đầu đàn.
func test_a_trip_ends_only_when_ready() -> bool:
	var turn := trip("crawler")
	var nest: String = turn.board.data.nest
	for case: Array in [[4, Kins.ROOT, "Dạt", true], [3, Kins.ROOT, "Dạt", false], [4, "", "Dạt", false], [4, Kins.ROOT, "", false], [9, Kins.MAW, "Dạt", true]]:
		var state := turn.start()
		state.groups[0].merge({"at": "second_gap", "size": case[0], "kin": case[1], "leader": case[2]}, true)
		equal(turn.refusal(state, nest), "", "Vào tổ lúc còn thiếu, lý do")
		turn.play(state, nest)
		equal(state.reached_nest, case[3], "%d con, phái '%s', đầu đàn '%s' thì xong chuyến" % case.slice(0, 3))
	return true


## Đầu đàn vừa mất thì nằm trong tổ mà đợi, có con lên thay là xong ngay mùa đó.
func test_the_nest_waits_for_an_heir() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	state.groups[0].merge({"size": 4, "kin": Kins.ROOT, "leader": "", "heir": 2}, true)
	turn.play(state, turn.board.data.nest)
	ok(not state.reached_nest, "Chưa có con lên thay mà đã xong")
	turn.play(state, turn.board.data.nest)
	ok(state.reached_nest and state.groups[0].leader != "", "Có con lên thay thì xong ngay mùa đó")
	return true


## Mất cả nhóm giữa chuyến là hỏng chuyến, không có con nào được trả lại như chặng một.
func test_losing_everyone_ends_the_trip() -> bool:
	var turn := trip("crawler")
	var state := turn.start()
	state.group_at = "blind_hollow"
	turn.hunters.rouse(state)
	gate(state).at = "deep_run"
	state.blood["blind_hollow"] = 5
	var report := turn.play(state, "blind_hollow")
	ok(_bitten(report) and state.total() == 0, "Một con mà gặp bầy đói thì mất")
	ok(state.lost and not state.reached_nest, "Mất cả nhóm thì hỏng chuyến")
	ok(turn.play(state, "blind_hollow").is_empty(), "Hỏng rồi thì không đi tiếp được")
	return true


## Đi nuôi lại sau khi thua: giữ phái, tên và chiêu. Bầy chỉ ngủ nốt một giấc ba mùa rồi tỉnh.
func test_raising_again_after_a_lost_battle() -> bool:
	var turn := trip("dome")
	var state := turn.start({"size": 2, "body": "dome", "kin": Kins.SHELL, "aim": Kins.SHELL, "leader": "Trôi"})
	equal([state.group_size, state.groups[0].leader], [2, "Trôi"], "Nhóm đi nuôi lại")
	equal(turn.refusal(state, Turn.SEAL), "", "Chiêu dùng được ngay từ đầu, lý do")
	for season in 3:
		ok(not Hunters.hungry(gate(state)), "Bầy đang ngủ nốt giấc")
		turn.play(state, "rock_cleft")
	ok(Hunters.hungry(gate(state)), "Ngủ ba mùa thì tỉnh")
	return true


## Tên không lặp cả qua ba chuyến, và thứ mang theo vào đúng chỗ.
func test_gifts_go_into_the_trip() -> bool:
	var turn := trip("dome")
	for seed_ in 40:
		var used: Array[String] = ["Dạt", "Khách"]
		var state := turn.start({"size": 2, "armor": 3, "recall": 1, "named": used}, seed_)
		equal([state.group_size, state.armor, state.recall], [2, 3, 1], "Số con, Giáp, Lý trí")
		ok(not state.groups[0].leader in used, "Tên %s đã có nhóm khác mang" % state.groups[0].leader)
		equal(state.named.size(), 3, "Số tên đã đặt")
		equal(used.size(), 2, "Sổ tên mang vào không bị sửa, còn")
	return true


## Đi bừa: xem trước đúng y như lúc chơi, không mùa nào đứng chung với bầy đói, và bầy không bao giờ ở trong tổ.
func test_forecast_matches_play() -> bool:
	for luck in 200:
		var body: String = TRIPS.keys()[luck % 3]
		var turn := trip(body)
		var dice := RandomNumberGenerator.new()
		dice.seed = luck
		var state := turn.start({"size": 1 + luck % 2, "armor": luck % 3}, luck)
		var group := state.groups[0]
		for season in 40:
			if group.body != "" and group.kin == "" and dice.randf() < 0.4:
				turn.kins.choose(group, TRIPS[body][dice.randi() % TRIPS[body].size()])
			var ways := (turn.reach(state, 0) + [state.group_at] + Turn.SKILLS.keys()).filter(func(id: String) -> bool: return turn.refusal(state, id) == "")
			var pick: String = ways[dice.randi() % ways.size()]
			var seen := turn.forecast(state, pick)
			var report := turn.play(state, pick)
			ok(str(seen.report) == str(report) and str(seen.state.groups) == str(state.groups) and str(seen.state.hunters) == str(state.hunters), "ván %d mùa %d: xem trước khác lúc chơi" % [luck, season])
			ok(state.hunters.all(func(one: Dictionary) -> bool: return one.at != turn.board.data.nest), "ván %d mùa %d: bầy vào tổ" % [luck, season])
			if state.reached_nest or state.lost:
				break
			# Lột xác ngay cạnh bầy đang ngủ thì nó vừa tỉnh dậy, mùa sau mới cắn
			var woken := report.any(func(one: Dictionary) -> bool: return one.type == "rouse")
			ok(woken or not Hunters.hungry(state.hunter_in(state.group_at)), "ván %d mùa %d: đứng cùng bầy còn đói" % [luck, season])
	return true


# --- Năm chiêu -----------------------------------------------------------------

## Mũi Lao lao hai ô một mùa, vọt qua cả đầu bầy đang đói, rồi nghỉ đúng hai mùa. Mất đầu đàn thì mất chiêu.
func test_lance_fin() -> bool:
	var turn := trip("glider")
	var state := turn.start({"kin": Kins.LANCE, "body": "glider", "size": 3})
	state.group_at = "stone_door"
	turn.hunters.rouse(state)
	equal(gate(state).at, "second_gap", "Bầy đang đói đứng ở")
	equal(turn.refusal(state, "second_gap"), "hunter", "Bơi thẳng vào bầy đói thì không được, lý do")
	ok("rock_cleft" in turn.reach(state, 0), "Từ Cửa Đá phải lao được qua đầu bầy vào tổ")
	var report := turn.play(state, "rock_cleft")
	equal([report[0].to, report[0].via, _bitten(report)], ["rock_cleft", "second_gap", false], "Đường lao")
	_rests(turn, state, Kins.LANCE)
	state.groups[0].leader = ""
	ok(not turn.kins.ready(state.groups[0], Kins.LANCE), "mất đầu đàn thì mất chiêu")
	return true


## Ăn rồi rút xương ngay thì không để lại vết nào, bầy đói sát bên cũng không hay.
func test_bone_root() -> bool:
	var turn := trip("crawler")
	var state := turn.start({"kin": Kins.ROOT, "body": "crawler", "size": 3})
	equal(turn.refusal(trip("crawler").start(), Turn.CLEAN), "tired", "chưa có phái mà đã rút xương được, lý do")
	state.group_at = "blind_hollow"
	turn.hunters.rouse(state)
	var plain := state.copy()
	ok(_bitten(turn.play(plain, "blind_hollow")), "Bầy đói sát bên mà ăn không rút xương thì phải bị cắn")
	var report := turn.play(state, Turn.CLEAN)
	ok(not _bitten(report) and report.any(func(one: Dictionary) -> bool: return one.type == "eat"), "Rút xương thì vẫn ăn được mà không bị cắn")
	equal(state.blood, {} as Dictionary[String, int], "Máu còn trong nước")
	_rests(turn, state, Kins.ROOT)
	return true


## Khép tổ thì máu không ra, bầy săn đâm vào rồi choáng hai mùa.
func test_stone_shell() -> bool:
	var turn := trip("dome")
	var state := turn.start({"kin": Kins.SHELL, "body": "dome", "size": 3})
	state.group_at = "stone_door"
	state.prey["stone_door"] = 2
	turn.hunters.rouse(state)
	var plain := state.copy()
	ok(_bitten(turn.play(plain, "stone_door")), "Bầy đói sát bên mà ăn thường thì phải bị cắn")
	var report := turn.play(state, Turn.SEAL)
	ok(not _bitten(report) and report.any(func(one: Dictionary) -> bool: return one.type == "dazed"), "Bầy đâm vào mai đá thì choáng: %s" % [report])
	equal([gate(state).mood, gate(state).at, gate(state).rest], ["held", "second_gap", 2], "Bầy choáng tại chỗ")
	equal(int(state.blood.get("second_gap", 0)), 0, "Khép tổ thì máu không trôi ra, máu ở khe")
	ok(int(state.blood.get("stone_door", 0)) > 0, "Máu dồn lại trong ô")
	equal(turn.refusal(state, "second_gap"), "", "Bơi ngang qua bầy đang choáng thì được, lý do")
	_rests(turn, state, Kins.SHELL)
	return true


## Bầy săn bơi vào bẫy thì không cắn được, nằm lại hai mùa rồi mới vùng ra.
func test_sand_maw() -> bool:
	var turn := trip("crawler")
	var state := turn.start({"kin": Kins.MAW, "body": "crawler", "size": 3})
	state.group_at = "blind_hollow"
	turn.hunters.rouse(state)
	var pack := gate(state)
	var report := turn.play(state, Turn.TRAP)
	ok(not _bitten(report) and report.any(func(one: Dictionary) -> bool: return one.type == "caught"), "Bẫy phải giữ được bầy săn: %s" % [report])
	equal([pack.at, pack.mood, state.group_size], ["blind_hollow", "held", 4], "Bầy mắc bẫy nằm ở")
	var stays := state.copy()
	ok(not _bitten(turn.play(stays, "blind_hollow")), "Mùa đầu bầy còn kẹt")
	ok(_bitten(turn.play(stays, "blind_hollow")), "Hết hạn mà còn nằm chung thì bị cắn")
	turn.play(state, "second_gap")
	equal(turn.refusal(state, "blind_hollow"), "", "Ô có bầy mắc bẫy thì vẫn đi qua được, lý do")
	turn.play(state, "rock_cleft")
	equal(pack.mood, "return", "Hết hạn thì bầy vùng ra")
	return true


## Nọc trôi như máu, bầy săn không vào và không ở lại được ô có nọc, mồi trong đó cũng không ăn được.
func test_venom_bloom() -> bool:
	var turn := trip("dome")
	var state := turn.start({"kin": Kins.BLOOM, "body": "dome", "size": 3})
	var pack := gate(state)
	state.group_at = "stone_door"
	state.prey["stone_door"] = 2
	turn.hunters.rouse(state)
	turn.play(state, Turn.VENOM)
	equal(int(state.venom.get("second_gap", 0)), 2, "Nọc trôi xuống khe, còn")
	equal(int(state.venom.get("stone_door", 0)), 0, "Chỗ cũ sạch nọc, còn")
	turn.play(state, "stone_door")
	ok(pack.at != "second_gap" and pack.at != "stone_door", "Nọc tới thì bầy phải bỏ khe, đang ở %s" % pack.at)
	equal(turn.refusal(state, "second_gap"), "", "Khe trống rồi thì vào được, lý do")
	turn.play(state, "stone_door")
	ok(state.venom.is_empty(), "Ba mùa thì nọc tan hết: %s" % state.venom)
	# Ô có nọc thì mồi cũng hỏng, kể cả với đàn mình
	state.venom["stone_door"] = 3
	state.prey["stone_door"] = 2
	turn.play(state, "stone_door")
	equal(state.prey["stone_door"], 2, "Ô có nọc thì không ai ăn được, mồi còn")
	# Bị nọc vây kín thì nằm im, và không cắn ai
	var boxed := turn.start()
	turn.hunters.rouse(boxed)
	boxed.venom = {"second_gap": 3, "stone_door": 3, "blind_hollow": 3}
	var report := turn.play(boxed, "rock_cleft")
	equal(gate(boxed).at, "second_gap", "Bị nọc vây thì nằm im ở")
	ok(not _bitten(report), "Đang trúng nọc mà vẫn cắn được")
	return true


## Hai ngả của một thân đếm riêng, việc cần liền mùa mà đứt thì đếm lại, việc đã đủ thì không mất.
func test_deeds_are_counted_for_both_paths() -> bool:
	var turn := trip("dome")
	var state := turn.start()
	var group := state.groups[0]
	gate(state).at = "stone_door"
	group.merge({"body": "dome", "at": "sun_step"}, true)
	for season in 2:
		turn.play(state, "sun_step")
	equal([turn.kins.deed_left(group, Kins.SHELL), turn.kins.deed_left(group, Kins.BLOOM)], [1, 0], "Nằm yên sát bầy đang ngủ hai mùa, còn thiếu")
	turn.play(state, "open_sky")
	equal([turn.kins.deed_left(group, Kins.SHELL), turn.kins.deed_left(group, Kins.BLOOM)], [3, 0], "Bơi đi thì việc nằm yên đếm lại, việc đã đủ thì còn nguyên")
	return true


# --- Đầu đàn và tên --------------------------------------------------------------

## Nhóm ít con bị cắn thì mất đầu đàn, đúng 3 mùa sau có con khác lên với tên khác. Từ 4 con thì che được.
func test_leader_falls_and_heir_rises() -> bool:
	var turn := trip("crawler")
	for size: int in [2, 3, 4]:
		var state := turn.start({"size": size, "body": "crawler"})
		var first: String = state.groups[0].leader
		state.group_at = "blind_hollow"
		state.prey.clear()
		state.blood["blind_hollow"] = 5
		turn.hunters.rouse(state)
		ok(_bitten(turn.play(state, "blind_hollow")), "Bầy đói sát bên, máu đầy ô mà không cắn")
		if size >= 4:
			ok(state.groups[0].leader == first and state.fallen.is_empty(), "đông thì phải che được đầu đàn")
			continue
		equal([state.groups[0].leader, state.fallen[0].name], ["", first], "%d con thì đầu đàn bị bắt trước" % size)
		state.hunters.clear()
		for wait in 3:
			equal(state.groups[0].leader, "", "còn %d mùa nữa mới có con kế thừa, đầu đàn" % (3 - wait))
			turn.play(state, "rock_cleft" if state.group_at == "second_gap" else "second_gap")
		ok(not state.groups[0].leader in ["", first], "sau 3 mùa phải có đầu đàn tên khác")
	return true


## Đầu đàn chết trước khi lên phái thì việc đã làm vẫn còn, có con lên thay là lên phái.
func test_deeds_wait_for_an_heir() -> bool:
	var turn := trip("crawler")
	var state := turn.start({"size": 2, "body": "crawler", "aim": Kins.ROOT})
	state.hunters.clear()
	state.groups[0].merge({"at": "blind_hollow", "in_blood": 2, "done": [Kins.ROOT], "leader": "", "heir": 2}, true)
	turn.play(state, "blind_hollow")
	equal(state.groups[0].kin, "", "Chưa có đầu đàn thì chưa lên phái được, phái")
	turn.play(state, "blind_hollow")
	equal(state.groups[0].kin, Kins.ROOT, "Có con lên thay thì lên phái ngay, phái")
	return true


func test_names_never_repeat() -> bool:
	var tables: Dictionary = DataFiles.read("names")
	var all: Array = tables.wave + tables.alone + tables.blood + tables.grown
	ok(not "Sóng Đánh" in all, "Giờ không còn con sóng nào đánh tan đàn")
	for name_: String in all:
		equal(all.count(name_), 1, "số lần có tên " + name_)
	var turn := trip("crawler")
	for seed_ in 20:
		var state := turn.start({}, seed_)
		for i in all.size() - 1:
			turn.leaders.crown(state, 0, ["alone", "blood", "grown"][i % 3])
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


# --- Thứ còn giữ lại cho Vùng 2 ----------------------------------------------------

## Nhiều nhóm cùng đi một mùa: một ô chỉ chứa một nhóm, trừ tổ, và phải về đủ mới xong.
func test_many_groups_still_work() -> bool:
	var turn := trip("dome")
	var state := turn.start({"size": 4, "kin": Kins.SHELL, "body": "dome"})
	state.hunters.clear()
	for at: String in ["stone_door", "sun_step"]:
		var other := RunState.new_group(at, 4)
		other.merge({"kin": Kins.SHELL, "body": "dome", "leader": "Trôi"}, true)
		state.groups.append(other)
	state.group_at = "slant"
	equal(turn.clash(state, {0: "stone_door"}), "crowded", "Hai nhóm tới cùng một ô, lý do")
	ok(turn.play_all(state, {0: "stone_door"}).is_empty() and state.season == 0, "Lệnh không đi được mà mùa vẫn qua")
	equal(turn.clash(state, {0: "stone_door", 1: "second_gap"}), "", "Nhóm kia đi chỗ khác thì được, lý do")
	for orders: Dictionary in [{0: "stone_door", 1: "second_gap"}, {0: "second_gap", 1: "rock_cleft", 2: "stone_door"}, {0: "rock_cleft", 2: "second_gap"}]:
		ok(not turn.play_all(state, orders).is_empty(), "Không đi được: %s" % turn.clash(state, orders))
		ok(not state.reached_nest, "Chưa đủ ba nhóm mà đã xong")
	turn.play_all(state, {2: "rock_cleft"})
	ok(state.reached_nest and state.total() >= 12, "Đủ ba nhóm về tổ thì xong")
	return true


func test_points() -> bool:
	ok(Reward.points(1) == 1 and Reward.points(4) == 4 and Reward.points(5) == 5, "mỗi con một điểm")
	ok(Reward.points(8) == 5, "nhiều nhất năm điểm")
	return true


func test_first_run_has_no_kin() -> bool:
	var first := Turn.new()
	var state := first.start()
	for i in 8:
		first.play(state, state.group_at)
	equal([state.groups[0].kin, state.groups[0].leader, state.group_size > 1], ["", "", true], "Chặng một chưa có phái, chưa có đầu đàn")
	return true


func _bitten(report: Array[Dictionary]) -> bool:
	return report.any(func(one: Dictionary) -> bool: return one.type == "attack")


## Ra chiêu xong phải nghỉ đúng hai mùa.
func _rests(turn: Turn, state: RunState, kin: String) -> void:
	state.hunters.clear()
	state.groups[0].size = 3
	for wait in 2:
		ok(not turn.kins.ready(state.groups[0], kin), "còn đang nghỉ mà đã ra chiêu được")
		turn.play(state, state.group_at)
	ok(turn.kins.ready(state.groups[0], kin), "nghỉ hai mùa rồi thì phải ra chiêu được")
