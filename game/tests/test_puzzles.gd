extends TestCase
## Ba thế cờ: phái nào cũng giải được, không có chiêu thì chịu, và hai đường giải phải khác nhau.

const ANSWERS := {
	"puzzle_1": {
		"lance_fin": "moss_shelf,moss_shelf,slant,stone_door,rock_cleft",
		"bone_root": "clean,sun_step,stone_door,second_gap,rock_cleft"},
	"puzzle_2": {
		"lance_fin": "sun_step,narrow_gap,before_gap,narrow_gap,open_sky,open_sky,sun_step,second_gap,rock_cleft",
		"bone_root": "clean,sun_step,sun_step,sun_step,open_sky,sun_step,clean,stone_door,second_gap,rock_cleft"},
	"puzzle_3": {
		"lance_fin": "warm_pool,warm_pool,gravel_flat,before_gap,open_sky,open_sky,slant,stone_door,rock_cleft",
		"bone_root": "narrow_gap,open_sky,sun_step,open_sky,narrow_gap,open_sky,sun_step,clean,stone_door,second_gap,rock_cleft"},
}


func test_both_kins_solve_every_puzzle() -> bool:
	for level: String in PuzzleScreen.LEVELS:
		var turn := Turn.new("zone_1", level)
		for kin: String in ANSWERS[level]:
			var state := turn.start({"kin": kin})
			for step: String in ANSWERS[level][kin].split(","):
				ok(not turn.play(state, step).is_empty(), "%s bằng %s: không đi được %s" % [level, kin, step])
			ok(state.reached_nest, "%s bằng %s: đi đúng đáp án mà không về được" % [level, kin])
			ok(not Solver.puzzle(turn, turn.start({"kin": kin})).is_empty(), "%s bằng %s: máy không tự giải được" % [level, kin])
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
