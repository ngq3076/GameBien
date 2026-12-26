extends TestCase
## Đội đánh Kẻ Nuốt: ba chỗ, ba chuyến nuôi theo thứ tự, thứ mang theo, và nuôi lại sau khi thua.

const Roads := preload("res://tests/test_trip.gd")
const SAMPLE := {"crawler": Kins.ROOT, "dome": Kins.SHELL, "glider": Kins.LANCE}

var trips := Trips.new()


func _kinds(roster: Roster) -> Array:
	return Trips.ORDER.map(func(body: String) -> String: return trips.kind_of(roster, body))


## Đi một chuyến theo đường mẫu rồi mang nhóm đó về bảng.
func _raise(roster: Roster, body: String) -> RunState:
	var turn := trips.turn_for(body)
	var state := Roads.laid(trips.set_out(roster, body, turn))
	for step: String in Roads.ROADS[SAMPLE[body]].split(","):
		turn.play(state, step)
		if trips.asks_name(roster, body, state):
			trips.christen(roster, body, state, turn.leaders.ideas(state.named, 5)[0])
		turn.kins.choose(state.groups[0], SAMPLE[body])
	ok(state.reached_nest, "Đường mẫu của %s phải về tới tổ" % body)
	trips.bring_home(roster, body, state)
	return state


func _full(sizes: Array[int]) -> Roster:
	var roster := trips.begin(3, 5)
	trips.pack_bags(roster, {})
	for i in 3:
		roster.slots[Trips.ORDER[i]] = {"kin": SAMPLE[Trips.ORDER[i]], "leader": ["Dạt", "Trôi", "Khách"][i], "size": sizes[i]}
	return roster


## Vừa thấy Kẻ Nuốt xong: ba chỗ trống, chuyến đầu là Vòm, điểm theo số con và đã chia sẵn.
func test_a_fresh_roster() -> bool:
	var roster := trips.begin(4, 11)
	equal(_kinds(roster), [Trips.DUE, Trips.EMPTY, Trips.EMPTY], "Bảng lúc chưa nuôi nhóm nào")
	equal([trips.next(roster), roster.packed, trips.points(roster)], ["dome", false, 4], "Chuyến kế, đã xếp đồ chưa, mấy điểm")
	var wanted := {3: [1, 1, 1], 4: [2, 1, 1], 5: [2, 2, 1], 9: [2, 2, 1]}
	for size: int in wanted:
		var split := trips.split(trips.points(trips.begin(size, 0)))
		equal([split.armor, split.brood, split.recall], wanted[size], "Về nhà với %d con thì chia sẵn Giáp, Sinh sản, Lý trí" % size)
	for points in 6:
		var split := trips.split(points)
		equal(split.armor + split.brood + split.recall, points, "Chia sẵn phải hết đúng số điểm")
	trips.pack_bags(roster, {"armor": 2, "brood": 1, "recall": 1})
	equal([roster.packed, roster.armor, roster.brood, roster.recall], [true, 2, 1, 1], "Thứ mang theo")
	return true


## Điểm Sinh sản rơi lần lượt vào chuyến 1, 2, 3 rồi quay lại từ đầu.
func test_brood_falls_on_each_trip_in_turn() -> bool:
	var wanted := [[1, 1, 1], [2, 1, 1], [2, 2, 1], [2, 2, 2], [3, 2, 2], [3, 3, 2]]
	for points in wanted.size():
		var roster := trips.begin(5, 0)
		trips.pack_bags(roster, {"brood": points})
		equal(Trips.ORDER.map(func(body: String) -> int: return trips.size_for(roster, body)), wanted[points], "%d điểm Sinh sản thì mỗi chuyến đi với" % points)
		equal(trips.set_out(roster, "glider", trips.turn_for("glider")).group_size, wanted[points][1], "Chuyến Lướt lên đường với")
	return true


## Đi trọn ba chuyến: mỗi chuyến sáng một chỗ, Giáp và Lý trí dùng chung, tên không lặp, xong thì ra trận được.
func test_three_trips_fill_the_board() -> bool:
	var roster := trips.begin(5, 21)
	trips.pack_bags(roster, {"armor": 2, "recall": 3})
	var kinds := [[Trips.READY, Trips.DUE, Trips.EMPTY], [Trips.READY, Trips.READY, Trips.DUE], [Trips.READY, Trips.READY, Trips.READY]]
	for i in 3:
		var body: String = Trips.ORDER[i]
		equal([trips.next(roster), Trips.number(body)], [body, i + 1], "Chuyến thứ %d" % (i + 1))
		var state := _raise(roster, body)
		equal(_kinds(roster), kinds[i], "Bảng sau chuyến %d" % (i + 1))
		equal(roster.slots[body], {"kin": SAMPLE[body], "leader": state.groups[0].leader, "size": 4}, "Chỗ của %s" % body)
		equal([roster.armor, roster.recall], [2, 3], "Giáp và Lý trí còn lại")
	equal(trips.next(roster), "", "Đủ ba nhóm thì không còn chuyến nào, chuyến kế")
	var names: Array = Trips.ORDER.map(func(body: String) -> String: return roster.slots[body].leader)
	ok(names[0] != names[1] and names[1] != names[2] and names[0] != names[2] and not "" in names, "Ba đầu đàn ba tên: %s" % [names])
	return true


## Bị cắn mà có Giáp thì chuyến sau còn ít Giáp hơn. Lùi mùa thì chuyến sau còn ít Lý trí hơn.
func test_gifts_run_down_across_trips() -> bool:
	var roster := trips.begin(5, 3)
	trips.pack_bags(roster, {"armor": 2, "recall": 2})
	var state := trips.set_out(roster, "crawler", trips.turn_for("crawler"))
	state.armor -= 1
	state.recall -= 2
	trips.bring_home(roster, "crawler", state)
	var later := trips.set_out(roster, "dome", trips.turn_for("dome"))
	equal([later.armor, later.recall], [1, 0], "Lên đường chuyến sau với")
	return true


## Ra trận nhiều nhất năm con mỗi nhóm. Thua thì con ở nhà vẫn còn, và nhóm nào cũng còn ít nhất một con, giữ tên và phái.
func test_a_lost_battle_only_costs_cells() -> bool:
	var roster := _full([7, 4, 5])
	roster.armor = 1
	var crew := trips.crew(roster)
	equal(crew.map(func(one: Dictionary) -> Array: return [one.body, one.name, one.size, one.home]), [["dome", "Dạt", 5, 2], ["glider", "Trôi", 4, 0], ["crawler", "Khách", 5, 0]], "Đội ra trận")
	trips.after_battle(roster, {Kins.SHELL: 1, Kins.LANCE: 4, Kins.ROOT: 0})
	equal(Trips.ORDER.map(func(body: String) -> int: return roster.slots[body].size), [3, 4, 1], "Còn lại")
	equal(_kinds(roster), [Trips.SHORT, Trips.READY, Trips.SHORT], "Bảng sau khi thua")
	equal([trips.next(roster), roster.slots.dome.kin, roster.slots.dome.leader, roster.armor], ["dome", Kins.SHELL, "Dạt", 1], "Nuôi lại nhóm nào trước, phái, tên, Giáp")
	return true


## Nuôi lại: đi với số con còn sống, đúng tên, đúng phái, chiêu dùng được ngay, bầy chỉ ngủ một giấc ba mùa.
func test_raising_a_group_again() -> bool:
	var roster := _full([4, 1, 2])
	var turn := trips.turn_for("crawler")
	var state := Roads.laid(trips.set_out(roster, "crawler", turn))
	var group := state.groups[0]
	equal([group.size, group.leader, group.kin, group.body], [2, "Khách", Kins.ROOT, "crawler"], "Nhóm đi nuôi lại")
	equal([turn.refusal(state, Turn.CLEAN), state.hunters[0].rest], ["", 3], "Chiêu bấm được không, bầy ngủ mấy mùa")
	for step in "second_gap,blind_hollow,deep_run,moss_shelf,clean,slant,stone_door,second_gap,rock_cleft".split(","):
		turn.play(state, step)
	ok(state.reached_nest, "Đủ bốn con thì về là xong")
	trips.bring_home(roster, "crawler", state)
	equal([_kinds(roster), trips.next(roster)], [[Trips.READY, Trips.SHORT, Trips.READY], "glider"], "Bảng sau khi nuôi lại Trườn")
	return true


func _two_domes() -> Roster:
	var roster := _full([4, 4, 5])
	roster.given.dome = "Dạt"
	trips.seek(roster, Kins.BLOOM)
	roster.slots.dome = {"kin": Kins.BLOOM, "leader": "Lặng", "size": 4}
	roster.want = ""
	return roster


## Đủ ba nhóm rồi thì được nuôi thêm dạng còn lại. Nhóm cũ nằm chờ ở tổ, giữ tên, và bỏ giữa chừng thì về lại chỗ.
func test_raising_a_fourth_form() -> bool:
	var roster := _full([4, 4, 3])
	equal([trips.open_kins(roster), trips.seek(roster, Kins.BLOOM)], [[], false], "Chưa đủ nhóm ra trận thì chưa nuôi thêm")
	roster = _full([4, 4, 5])
	roster.given.dome = "Dạt"
	equal(trips.open_kins(roster), [Kins.BLOOM, Kins.MAW], "Những dạng nuôi thêm được")
	ok(trips.seek(roster, Kins.BLOOM), "Đi nuôi Hoa Nọc")
	equal([trips.next(roster), roster.slots.dome.kin, roster.spare.dome.kin, roster.given.has("dome")], ["dome", "", Kins.SHELL, false], "Chỗ Vòm nhường cho nhóm mới")
	equal(trips.taken(roster, "dome"), ["Dạt", "Trôi", "Khách"], "Tên của nhóm nằm chờ vẫn không ai được trùng")
	var again := Roster.unpack(roster.pack())
	equal(again.pack(), roster.pack(), "Đội đang nuôi thêm, mở lại")
	trips.give_up(roster)
	equal([roster.want, roster.slots.dome, roster.given.dome, roster.spare, trips.next(roster)],
		["", {"kin": Kins.SHELL, "leader": "Dạt", "size": 4}, "Dạt", {}, ""], "Bỏ chuyến thì đội như cũ")
	var turn := trips.turn_for("dome")
	turn.kins.only = Kins.BLOOM
	equal([turn.kins.first_path("dome"), turn.kins.paths({"body": "dome"}), turn.kins.first_path("glider")], [Kins.BLOOM, [Kins.BLOOM], Kins.LANCE], "Chuyến nuôi thêm chỉ nhắm đúng dạng đang thiếu")
	return true


## Tổ có bốn, năm dạng thì chọn ba. Dạng đã chọn mà không còn đủ con thì nhóm cùng thân thay, rồi mới tới thân khác.
func test_choosing_three_of_five() -> bool:
	var roster := _two_domes()
	var kins := func(wanted: Array) -> Array: return trips.crew(roster, wanted).map(func(one: Dictionary) -> String: return one.kin)
	equal(trips.stock(roster).size(), 4, "Số nhóm ở tổ")
	equal(kins.call([Kins.ROOT, Kins.SHELL, Kins.LANCE]), [Kins.ROOT, Kins.SHELL, Kins.LANCE], "Đúng ba dạng đã chọn, đúng chỗ")
	equal(kins.call([Kins.ROOT, Kins.SHELL, Kins.BLOOM]), [Kins.ROOT, Kins.SHELL, Kins.BLOOM], "Được mang hai nhóm cùng thân")
	equal(kins.call([Kins.MAW, Kins.SHELL, Kins.LANCE]), [Kins.ROOT, Kins.SHELL, Kins.LANCE], "Hàm Cát chưa có thì Rễ Xương thay")
	trips.after_battle(roster, {Kins.ROOT: 2, Kins.SHELL: 1, Kins.LANCE: 4})
	equal(trips.stock(roster).map(func(one: Dictionary) -> int: return one.size), [4, 1, 4, 2], "Kẻ giữ tổ không bị cắn, số con từng nhóm")
	equal([trips.next(roster), trips.fit(roster).size()], ["crawler", 2], "Còn hai nhóm đủ con thì đi nuôi thân đang thiếu")
	roster.slots.crawler.size = 4
	equal([trips.next(roster), kins.call([Kins.ROOT, Kins.SHELL, Kins.LANCE])], ["", [Kins.ROOT, Kins.BLOOM, Kins.LANCE]], "Hoa Nọc thế chỗ Mai Đá, đánh lại được ngay")
	equal(trips.open_kins(roster), [Kins.SHELL, Kins.MAW], "Nhóm thiếu con cũng nuôi lại được")
	trips.seek(roster, Kins.SHELL)
	equal([roster.slots.dome.kin, roster.slots.dome.size, roster.spare.dome.kin, trips.size_for(roster, "dome")], [Kins.SHELL, 1, Kins.BLOOM, 1], "Nuôi lại nhóm đang nằm chờ")
	return true


## Đội là thứ được lưu: gói lại rồi mở ra phải y hệt. Phái không còn trong game thì coi như không đọc được.
func test_the_roster_packs() -> bool:
	var roster := _full([4, 2, 5])
	roster.named.assign(["Dạt", "Trôi", "Khách"])
	roster.learnt.assign(["crawler"])
	var again := Roster.unpack(roster.pack())
	equal(again.pack(), roster.pack(), "Đội sau khi mở lại")
	again.slots.dome.size = 1
	equal(roster.slots.dome.size, 4, "Hai bản không dính nhau, số con Vòm")
	var bad := roster.pack()
	bad.slots.dome.kin = "khong_co"
	ok(Roster.unpack(bad) == null, "Phái lạ mà vẫn đọc")
	ok(Roster.unpack({"slots": 3}) == null, "Sai kiểu mà vẫn đọc")
	equal(Roster.unpack({}).slots.keys(), Trips.ORDER, "Thiếu mục nào thì mục đó như lúc đầu, các chỗ")
	return true


## Mỗi thân đỡ đúng một đòn, khớp với boss.json: bảng đội, thẻ ngả và mục tiêu đều lấy tên đòn từ đây.
func test_each_body_answers_one_blow() -> bool:
	equal(Trips.ORDER.map(Trips.blow), ["sweep", "lunge", "gulp"], "Vòm, Lướt, Trườn lần lượt đỡ")
	return true
