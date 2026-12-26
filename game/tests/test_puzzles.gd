extends TestCase
## Ba thế cờ: dạng nào nuôi ra được cũng giải được, không có chiêu thì chịu. Dạng chưa nuôi ra thì không có trong đó.

const ANSWERS := {
	"puzzle_1": {
		"lance_fin": "moss_shelf,moss_shelf,slant,stone_door,rock_cleft",
		"bone_root": "clean,sun_step,stone_door,second_gap,rock_cleft",
		"sand_maw": "trap,sun_step,stone_door,second_gap,rock_cleft",
		"stone_shell": "seal,sun_step,stone_door,second_gap,rock_cleft",
		"venom_bloom": "venom,sun_step,stone_door,second_gap,rock_cleft"},
	"puzzle_2": {
		"lance_fin": "sun_step,narrow_gap,before_gap,narrow_gap,open_sky,open_sky,sun_step,second_gap,rock_cleft",
		"bone_root": "clean,sun_step,sun_step,sun_step,open_sky,sun_step,clean,stone_door,second_gap,rock_cleft",
		"sand_maw": "trap,slant,moss_shelf,trap,slant,open_sky,slant,stone_door,second_gap,rock_cleft",
		"stone_shell": "seal,sun_step,open_sky,sun_step,open_sky,sun_step,sun_step,stone_door,second_gap,rock_cleft",
		"venom_bloom": "sun_step,venom,open_sky,slant,moss_shelf,moss_shelf,slant,stone_door,second_gap,rock_cleft"},
	"puzzle_3": {
		"lance_fin": "open_sky,narrow_gap,before_gap,warm_pool,gravel_flat,before_gap,open_sky,open_sky,slant,stone_door,rock_cleft",
		"bone_root": "sun_step,open_sky,clean,sun_step,sun_step,clean,stone_door,second_gap,rock_cleft",
		"sand_maw": "sun_step,open_sky,trap,sun_step,sun_step,trap,stone_door,second_gap,rock_cleft",
		"stone_shell": "seal,open_sky,open_sky,sun_step,sun_step,seal,stone_door,second_gap,rock_cleft",
		"venom_bloom": "open_sky,sun_step,open_sky,slant,venom,moss_shelf,slant,stone_door,venom,second_gap,rock_cleft"},
}


func test_every_form_solves_every_puzzle() -> bool:
	for level: String in PuzzleScreen.LEVELS:
		var turn := Turn.new("zone_1", level)
		for kin in Forms.all():
			var state := turn.start({"kin": kin})
			for step: String in ANSWERS[level][kin].split(","):
				ok(not turn.play(state, step).is_empty(), "%s bằng %s: không đi được %s" % [level, kin, step])
			ok(state.reached_nest, "%s bằng %s: đi đúng đáp án mà không về được" % [level, kin])
			ok(not Solver.puzzle(turn, turn.start({"kin": kin})).is_empty(), "%s bằng %s: máy không tự giải được" % [level, kin])
	return true


## Dạng nào cũng phải có câu mở màn nhắc chiêu và câu mách nước riêng cho từng màn.
func test_every_form_has_its_words() -> bool:
	for level: String in PuzzleScreen.LEVELS:
		var turn := Turn.new("zone_1", level)
		for kin in Forms.all():
			var state := turn.start({"kin": kin})
			for stuck: bool in [false, true]:
				var line: String = TripGuide.new().advise_puzzle(turn, state, level, kin, {}, stuck).line
				ok(line.length() > 20 and line.length() < 170 and not "[" in line, "%s bằng %s, %s: '%s'" % [level, kin, "kẹt" if stuck else "mở màn", line])
	return true


## Chỉ dạng đã nuôi ra mới chơi được: từ những ván trước (sổ tiến độ) và từ ván đang lưu.
func test_only_raised_forms_are_open() -> bool:
	var files := [Progress.file, SaveGame.file]
	Progress.file = "user://tien-do-thu-dang.cfg"
	SaveGame.file = "user://luu-thu-dang.json"
	SaveGame.clear()
	DirAccess.remove_absolute(Progress.file)
	equal(Forms.raised().keys(), [], "chưa nuôi được gì")
	Progress.meet([Kins.BLOOM])
	var roster := Trips.new().begin(4, 7)
	roster.slots.crawler = {"kin": Kins.MAW, "leader": "Bống", "size": 4}
	SaveGame.write({"stage": SaveGame.HOME, "roster": roster.pack()})
	equal(Forms.raised(), {Kins.MAW: "Bống", Kins.BLOOM: ""} as Dictionary[String, String], "dạng đã nuôi và tên đầu đàn")
	equal(Forms.untried("puzzle_1", Kins.MAW), Kins.BLOOM, "qua màn bằng Hàm Cát rồi thì mời thử")
	Progress.solve("puzzle_1:" + Kins.BLOOM)
	equal(Forms.untried("puzzle_1", Kins.MAW), "", "dạng nào cũng qua rồi thì thôi mời")
	equal(Forms.untried("puzzle_2", Kins.BLOOM), Kins.MAW, "màn khác thì tính riêng")
	SaveGame.clear()
	DirAccess.remove_absolute(Progress.file)
	Progress.file = files[0]
	SaveGame.file = files[1]
	return true


func test_nobody_solves_without_a_skill() -> bool:
	for level: String in PuzzleScreen.LEVELS:
		var turn := Turn.new("zone_1", level)
		equal(Solver.puzzle(turn, turn.start({"kin": "none"})), [] as Array[String], "đường giải %s mà không dùng chiêu" % level)
	return true


## So từng mùa: ít nhất một nửa số nước phải khác nhau.
func test_two_kins_take_two_roads() -> bool:
	for level: String in ANSWERS:
		var one: PackedStringArray = ANSWERS[level].lance_fin.split(",")
		var two: PackedStringArray = ANSWERS[level].bone_root.split(",")
		var longest := maxi(one.size(), two.size())
		var same := range(mini(one.size(), two.size())).filter(func(i: int) -> bool: return one[i] == two[i]).size()
		ok((longest - same) * 2 >= longest, "%s: hai đường giống nhau tới %d trên %d nước" % [level, same, longest])
	return true


func test_puzzle_limits() -> bool:
	var turn := Turn.new("zone_1", "puzzle_1")
	var state := turn.start({"kin": Kins.LANCE})
	state.group_at = "second_gap"
	equal(turn.refusal(state, turn.board.data.nest), "few", "chưa đủ con mà vào tổ, lý do")
	state.group_at = "warm_pool"
	for i in 5:
		ok(not state.lost, "chưa hết mùa mà đã thua")
		turn.play(state, "warm_pool")
	ok(state.lost, "hết mùa mà chưa thua")
	return true
