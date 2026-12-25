extends TestCase
## Luật trận trong game so với bản tính mẫu tools/tran_dau.py và với các con số trong sổ thiết kế.

const LINEAGES: Array[String] = ["sand_maw", "bone_root", "cave_wright", "venom_bloom", "coral", "stone_shell", "lance_fin", "silk_fin", "nautilus"]
## Mỗi dòng trong bảng đánh chừng này trận, chia đều cho chín phái.
const BATTLES := 1008

var battle := Battle.new()
var fighters: Fighters = battle.fighters


## Trận mà mọi lần tung đã được ghi sẵn.
class Replay extends BattleState:
	var sample: Dictionary
	var _waters := 0
	var _lucks := 0

	func roll_swing(_spread: float) -> float:
		return sample.swing

	func roll_water() -> int:
		_waters += 1
		return int(sample.water[_waters - 1])

	func roll_luck() -> float:
		_lucks += 1
		return sample.luck[_lucks - 1]


func test_same_battles_as_the_reference() -> bool:
	var samples: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/battles.json"))
	equal(samples.size(), 1000, "Số trận mẫu")
	for i in samples.size():
		var sample: Dictionary = samples[i]
		var state := Replay.new()
		state.sample = sample
		for row: Array in sample.mine:
			state.sides[0].append(_row(row))
		for row: Array in sample.foe:
			state.sides[1].append(_row(row))
		state.terrain = sample.terrain
		state.aura = sample.aura
		state.guard = sample.guard
		state.watched = sample.watch
		state.auto_flank = [sample.flank, sample.flank]
		battle.start(state)
		for order: String in sample.orders:
			battle.play(state, order)
		var same: bool = state.over and state.won == sample.won \
			and absf(state.lost[0] - sample.lost[0]) < 0.0001 and absf(state.lost[1] - sample.lost[1]) < 0.0001
		ok(same, "Trận mẫu %d: thắng %s, mất %s, bản mẫu là %s, %s" % [i, state.won, state.lost, sample.won, sample.lost])
	return true


## Các bảng trong design.md, tự tung bằng bộ ngẫu nhiên của game.
func test_tables_in_the_design() -> bool:
	near(_wins(0.8), 12, 3, "Quân bằng 80% địch")
	near(_wins(1.0), 50, 3, "Quân ngang nhau")
	near(_wins(1.25), 88, 3, "Quân bằng 125% địch")
	near(_wins(1.0, func(state: BattleState) -> String: return ["", Battle.PRESS, Battle.HOLD][state.water]), 72, 3, "Đọc đúng dòng nước")
	near(_wins(1.0, func(state: BattleState) -> String: return ["", Battle.HOLD, Battle.PRESS][state.water]), 30, 3, "Đọc sai dòng nước")
	near(_wins(1.0, func(state: BattleState) -> String: return Battle.LEADER_SKILL if state.beat == 1 else ""), 64, 3, "Dùng kỹ năng thủ lĩnh")
	return true


func test_same_seed_same_battle() -> bool:
	var told: Array[Array] = []
	for turn in 2:
		var state := _state("lance_fin", 20, "coral", 20, 77)
		var story := []
		for order: String in [Battle.FLANK, Battle.PRESS, Battle.LEADER_SKILL, Battle.HOLD]:
			story.append(battle.play(state, order))
		told.append([story, state.lost, state.morale, state.won])
	equal(told[0], told[1], "Hai lần đánh cùng seed, cùng lệnh")
	# Đánh thử trên bản chép thì trận thật đứng yên, và ra đúng như trận thật
	var real := _state("silk_fin", 20, "sand_maw", 20, 5)
	battle.play(real, Battle.PRESS)
	var before := real.morale.duplicate()
	var trial := real.copy()
	var seen := battle.play(trial, Battle.HOLD)
	equal(real.morale, before, "Đánh thử không đụng trận thật")
	equal(battle.play(real, Battle.HOLD), seen, "Đánh thật sau khi đánh thử")
	return true


func test_orders() -> bool:
	var state := _state("lance_fin", 20, "coral", 20, 1)
	ok(Battle.FLANK in battle.orders(state), "Mũi Lao nhanh hơn San Hô nên vòng sườn được")
	battle.play(state, Battle.FLANK)
	ok(not Battle.FLANK in battle.orders(state), "Vòng sườn xong phải nghỉ")
	equal(battle.play(state, Battle.FLANK), {}, "Lệnh chưa dùng được thì trận đứng yên")
	equal(state.beat, 1, "Trận đứng yên thì không mất nhịp")
	battle.play(state, Battle.LEADER_SKILL)
	ok(not Battle.LEADER_SKILL in battle.orders(state), "Kỹ năng thủ lĩnh chỉ dùng một lần")
	ok(not Battle.FLANK in battle.orders(_state("coral", 20, "lance_fin", 20, 1)), "Chậm hơn thì không vòng sườn được")
	ok(not Battle.FLANK in battle.orders(_state("lance_fin", 20, "nautilus", 20, 1)), "Địch có Anh Vũ thì không vòng sườn được")

	# Tắt tự vòng sườn thì chỉ vòng khi có lệnh
	var held := _state("lance_fin", 20, "coral", 20, 1)
	held.auto_flank[0] = false
	equal(battle.play(held, Battle.HOLD).flanked[0], false, "Người chơi bảo Giữ thì không tự vòng sườn")
	return true


func test_retreat() -> bool:
	for pair: Array in [["coral", "lance_fin", 0.12], ["lance_fin", "coral", 0.0], ["nautilus", "lance_fin", 0.0]]:
		var state := _state(pair[0], 20, pair[1], 20, 1)
		battle.play(state, Battle.RETREAT)
		ok(state.over and not state.won, "Rút là hết trận và không thắng")
		near(state.lost[0], pair[2], 0.0001, "%s rút trước %s" % [pair[0], pair[1]])
		equal(battle.orders(state).size(), 0, "Hết trận thì không còn lệnh nào")
	return true


## Hàng: [loại, tên, bậc, hợp, số con, chỉ số khác thường]
func _row(from: Array) -> BattleState.Row:
	var stats: Dictionary
	match from[0]:
		"cell": stats = fighters.cell()
		"body": stats = fighters.body(from[1])
		"beast": stats = fighters.beast(from[1])
		_: stats = fighters.lineage(from[1], int(from[2]), int(from[3]))
	stats.merge(from[5], true)
	return BattleState.Row.new(stats, int(from[4]))


func _state(mine: String, many: int, foe: String, foes: int, seed_: int) -> BattleState:
	var state := BattleState.new()
	state.terrain = "kelp"
	state.rng.seed = seed_
	state.sides[0].append(BattleState.Row.new(fighters.lineage(mine), many))
	state.sides[1].append(BattleState.Row.new(fighters.lineage(foe), foes))
	battle.start(state)
	return state


## Phần trăm thắng, trung bình của chín phái, phái nào gặp đúng phái đó, địch 40 con.
func _wins(ratio: float, order: Callable = func(_battle: BattleState) -> String: return "") -> float:
	var won := 0
	for i in BATTLES:
		var lineage := LINEAGES[i % LINEAGES.size()]
		var state := _state(lineage, roundi(40 * ratio), lineage, 40, 1000 + i)
		while not state.over:
			battle.play(state, order.call(state))
		won += int(state.won)
	return 100.0 * won / BATTLES
