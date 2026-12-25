class_name Battle
extends RefCounted
## Luật trận ba hàng. Mỗi lần gọi play() là một nhịp.
##
## tools/tran_dau.py là bản tính mẫu của cùng luật này, dùng để thử số mới.
## Sửa luật thì sửa cả hai, tests/test_battle.gd so từng trận một.

const NONE := ""
const PRESS := "press"
const HOLD := "hold"
const FLANK := "flank"
const LEADER_SKILL := "leader_skill"
const RETREAT := "retreat"
const WATERS := {1: "favorable", 0: "still", -1: "adverse"}


## Đòn của một bên trong một nhịp.
class Blow:
	var target: BattleState.Row
	var hurt: float = 0.0
	## Hàm Cát lôi hàng giữa ra, phần này tính riêng.
	var middle: BattleState.Row
	var grabbed: float = 0.0
	var flanked: bool = false
	## Đòn quét: sát thương riêng cho từng hàng còn đứng, thay cho hurt. Rỗng là đòn thường.
	var spread: Array[float] = []
	## Nọc ngấm được bao nhiêu phần. Bằng 0 là đòn này không chạm tới da.
	var sting: float = 1.0


var rules: Dictionary = DataFiles.read("battle")
var fighters := Fighters.new()
var _instincts: Dictionary = fighters.rules.instincts


## Bắt đầu trận khi state đã có đủ hai bên.
func start(state: BattleState) -> void:
	for side in 2:
		state.morale[side] = float(rules.morale)
	state.swing = state.roll_swing(float(rules.swing))
	state.water = state.roll_water()


## Những lệnh ra được ở nhịp này.
func orders(state: BattleState) -> Array[String]:
	if state.over:
		return []
	var found: Array[String] = [PRESS, HOLD]
	if can_flank(state, 0):
		found.append(FLANK)
	if not state.skill_used:
		found.append(LEADER_SKILL)
	found.append(RETREAT)
	return found


## Quá nhịp này mà chưa ngã ngũ thì tính thắng thua theo Khí thế và số quân còn lại.
func last_beat() -> int:
	return int(rules.beats)


func can_flank(state: BattleState, side: int) -> bool:
	return state.rest[side] <= 0 and fast_enough(state, side)


## Đủ nhanh để vòng ra sau lưng địch, chưa kể còn đang nghỉ hay không. Địch có Anh Vũ thì không vòng được.
func fast_enough(state: BattleState, side: int) -> bool:
	return not _has(state, 1 - side, "nautilus") \
		and _mean(state, side, "speed") > _mean(state, 1 - side, "speed") + float(rules.flank.faster)


## Đánh một nhịp. Trả về chuyện đã xảy ra để màn hình diễn lại:
## water, flanked, target (hàng bị đánh), dead (số con ngã), swallowed. Mảng xếp theo bên ra đòn,
## riêng dead xếp theo bên mất quân. Lệnh không ra được thì trả về rỗng và trận đứng yên.
func play(state: BattleState, order: String = NONE) -> Dictionary:
	if state.over or (order != NONE and not order in orders(state)):
		return {}
	if order == RETREAT:
		state.retreated = true
		_finish(state)
		return {"water": state.water, "flanked": [false, false], "target": [-1, -1], "dead": [0, 0], "swallowed": 0}
	state.beat += 1
	if order == LEADER_SKILL:
		state.skill_used = true

	var live: Array[Array] = [state.standing(0), state.standing(1)]
	var before: Array[int] = [state.alive(0), state.alive(1)]
	# Hai bên ra đòn cùng lúc: tính xong cả hai rồi mới trừ Máu
	var blows: Array[Blow] = [_aim(state, live, 0, order), _aim(state, live, 1, order)]
	var back: Array[float] = [0.0, 0.0]
	for side in 2:
		back[1 - side] = _poison(blows[side], live[side], before[side])
	for side in 2:
		_land(blows[side], live[1 - side], back[side])
	var gulped := _swallow(state, live, order)

	var dead: Array[int] = [maxi(0, before[0] - state.alive(0)), maxi(0, before[1] - state.alive(1))]
	var corpses := 0.0
	for side in 2:
		corpses += dead[side] * float(state.sides[side][0].stats.health)
	for side in 2:
		_recover(live[side], corpses)
		state.morale[side] -= _shaken(state, side, dead[side])

	var report := {"water": state.water, "swallowed": gulped, "dead": dead,
		"flanked": [blows[0].flanked, blows[1].flanked],
		"target": [state.sides[1].find(blows[0].target), state.sides[0].find(blows[1].target)]}
	if state.morale[0] <= 0.0 or state.morale[1] <= 0.0 or state.beat >= last_beat() \
			or state.alive(0) == 0 or state.alive(1) == 0:
		_finish(state)
	else:
		state.water = state.roll_water()
	return report


## Chọn hàng bị đánh rồi tính sát thương của một bên.
func _aim(state: BattleState, live: Array[Array], side: int, order: String) -> Blow:
	var other := 1 - side
	var blow := Blow.new()
	var target := 0
	var push := 1.0
	var ordered := side == 0 and order == FLANK
	if (ordered or state.auto_flank[side]) and can_flank(state, side):
		var lance: bool = _has(state, side, "lance_fin")
		blow.flanked = true
		target = live[other].size() - 1
		push = float(_instincts.lance_fin.pierce if lance else rules.flank.deal)
		state.rest[side] = int(_instincts.lance_fin.rest if lance else rules.flank.rest) + 1
	state.rest[side] -= 1
	if state.beat == 1 and live[side].any(func(row: BattleState.Row) -> bool: return row.stats.pounce):
		target = live[other].size() - 1
	blow.target = live[other][target]
	if live[other].size() > 1 and live[other][1].stats.body != "dome":
		blow.middle = live[other][1]
	_strike(state, blow, live[side])

	var power := _power(state, side, order) * push
	var shield := _shield(state, other, order)
	blow.hurt *= power * _felt(state, blow.target, other, shield)
	if blow.middle:
		blow.grabbed *= power * _felt(state, blow.middle, other, shield)
	return blow


## Đòn của một bên nặng nhẹ thế nào ở nhịp này: vận, dòng nước, hào quang và lệnh.
func _power(state: BattleState, side: int, order: String) -> float:
	var lifts: Array[float] = [state.aura * (1.0 + state.swing), 1.0 - state.swing]
	var spread: float = rules.fortune
	var luck := pow(state.roll_luck(), 10.0 / maxf(3.0, _mean(state, side, "luck")))
	var water := state.water if side == 0 else -state.water
	var power := lifts[side] / lifts[1 - side] * (1.0 - spread + 2.0 * spread * luck) * (1.0 + float(rules.current) * water)
	if side == 1:
		return power
	if state.beat == 1 and _surprised(state):
		return 0.0
	if order == LEADER_SKILL:
		power *= float(rules.leader_skill)
	return power * _stance(state, order)[0]


## Phần sát thương lọt qua lệnh Giữ, đất nhà và hào của bên đang đỡ.
func _shield(state: BattleState, side: int, order: String) -> float:
	var shield: float = _stance(state, order)[1] * state.guard if side == 0 else 1.0
	if state.beat == 1 and _has(state, side, "cave_wright"):
		shield *= float(_instincts.cave_wright.trench)
	return shield


## Dồn và Giữ đổi [phần gây ra, phần nhận vào] theo dòng nước.
func _stance(state: BattleState, order: String) -> Array:
	return rules[order][WATERS[state.water]] if order in [PRESS, HOLD] else [1.0, 1.0]


## Cộng sát thương của từng hàng. Hàng sau đánh yếu hơn, trừ giác quan Âm và Hoa Nọc.
func _strike(state: BattleState, blow: Blow, rows: Array) -> void:
	var room := int(rules.fighters[state.terrain])
	var maw: Dictionary = _instincts.sand_maw
	for i in rows.size():
		var row: BattleState.Row = rows[i]
		var many := mini(row.alive(), room)
		room -= many
		var share := _share(state, row, i)
		if row.stats.lineage == "sand_maw":
			if state.beat == 1 and blow.middle:
				blow.grabbed += _damage(row.stats, blow.middle.stats, many, state.beat) * share * float(maw.grab)
				continue
			if state.beat == 1 and blow.target.stats.body != "dome":
				share *= float(maw.grab)
			elif state.beat >= int(maw.fade_beat):
				share *= float(maw.fade)
		blow.hurt += _damage(row.stats, blow.target.stats, many, state.beat) * share


## Đứng ở hàng thứ mấy thì đánh được bao nhiêu phần sức.
func _share(_state: BattleState, row: BattleState.Row, at: int) -> float:
	var far: bool = at >= 2 and row.stats.sense != "hearing" and row.stats.lineage != "venom_bloom"
	return float(rules.back_row) if far else 1.0


func _damage(from: Dictionary, to: Dictionary, many: int, beat: int) -> float:
	var hit: Dictionary = rules.hit
	var crit: Dictionary = rules.crit
	var dodge: float = to.dodge if beat == 1 else 0.0
	var landing := clampf(float(hit.base) + float(hit.per_point) * (from.reason - to.guile - dodge), float(hit.low), float(hit.high))
	var critical := minf(float(crit.cap), float(crit.base) + float(crit.per_luck) * from.luck)
	var half := float(rules.armor_half)
	return many * from.attack * landing * (1.0 + float(crit.bonus) * critical) * half / (half + to.armor) * edge(from, to)


## Nhánh, thân và hệ đứng trước trong vòng thì khắc cái đứng ngay sau.
func edge(from: Dictionary, to: Dictionary) -> float:
	var total := 1.0
	for kind: String in ["branch", "body", "aspect"]:
		var ring: Array = fighters.rules.rings[kind]
		var at := ring.find(from[kind])
		if at >= 0 and ring[(at + 1) % ring.size()] == to[kind]:
			total *= float(fighters.rules.edge[kind])
	return total


## Phần sát thương một hàng thật sự nhận. Giảm kiểu gì thì cũng còn lại một mức sàn.
func _felt(state: BattleState, row: BattleState.Row, side: int, shield: float) -> float:
	var lineage: String = row.stats.lineage
	if lineage in ["silk_fin", "nautilus"] or (lineage == "stone_shell" and state.morale[side] < float(_instincts.stone_shell.below)):
		shield *= float(_instincts[lineage].taken)
	return maxf(float(rules.floor), shield)


## Nọc, phản đòn, bào Giáp. Trả về phần sát thương dội ngược lại bên ra đòn.
func _poison(blow: Blow, rows: Array, many: int) -> float:
	var hit := blow.target
	var blooms := 0
	var bite := 0.0
	var corrode := 0.0
	for row: BattleState.Row in rows:
		if row.stats.lineage == "venom_bloom":
			blooms += row.alive()
		bite = maxf(bite, row.stats.venom)
		corrode = maxf(corrode, row.stats.corrode)
	bite += float(_instincts.venom_bloom.venom) * minf(1.0, float(_instincts.crowd) * blooms / many)
	if bite > 0.0 and blow.sting > 0.0:
		hit.venom = mini(int(_instincts.venom_bloom.stacks), hit.venom + 1)
		blow.hurt += hit.pool * bite * hit.venom * blow.sting
	hit.stats.armor = maxf(0.0, hit.stats.armor - corrode)
	return blow.hurt * hit.stats.thorns


## Trừ Máu. Hàng vỡ thì phần dư dồn sang hàng kế, rồi Rêu đứng sau hồi Máu cho hàng trước.
func _land(blow: Blow, rows: Array, back: float) -> void:
	if blow.middle and blow.grabbed > 0.0:
		var taken := minf(blow.grabbed, blow.middle.pool)
		blow.middle.pool -= taken
		blow.hurt += blow.grabbed - taken
	blow.target.pool -= blow.hurt + back
	for i in blow.spread.size():
		rows[i].pool -= blow.spread[i]
	for i in rows.size():
		var row: BattleState.Row = rows[i]
		if row.pool < 0.0:
			var next := i + 1 if i + 1 < rows.size() else i - 1
			if next >= 0:
				rows[next].pool += row.pool
			row.pool = 0.0
		if i > 0 and row.stats.branch == "moss" and row.alive() > 0 and rows[0].alive() > 0:
			rows[0].heal(float(_instincts.moss.tend) * row.alive() * row.stats.health)


## Kẻ Nuốt: cứ hai nhịp nuốt sống vài con ở hàng trước.
func _swallow(state: BattleState, live: Array[Array], _order: String) -> int:
	var gulp := 0
	for row: BattleState.Row in live[1]:
		if row.alive() > 0:
			gulp = maxi(gulp, int(row.stats.swallow))
	return _gulp(state, gulp) if state.beat % int(rules.swallow_every) == 0 else 0


func _gulp(state: BattleState, many: int) -> int:
	var rows := state.standing(0)
	if many <= 0 or rows.is_empty():
		return 0
	return _eat_from(state, rows[0], many)


func _eat_from(state: BattleState, row: BattleState.Row, many: int) -> int:
	many = mini(many, row.alive())
	row.pool = maxf(0.0, row.pool - many * row.stats.health)
	state.swallowed += many
	return many


## Rễ Xương hút xác, San Hô liền thân, Tim Phụ dựng quân dậy.
func _recover(rows: Array, corpses: float) -> void:
	for row: BattleState.Row in rows:
		if row.alive() == 0:
			continue
		var whole: float = row.alive() * row.stats.health
		if row.stats.lineage == "bone_root":
			row.heal(minf(float(_instincts.bone_root.cap) * whole, float(_instincts.bone_root.feed) * corpses))
		elif row.stats.lineage == "coral":
			row.heal(float(_instincts.coral.regrow) * whole)
		if row.stats.revive > 0.0 and not row.revived and row.alive() < row.count / 2.0:
			row.heal(row.stats.revive * row.full())
			row.revived = true


## Mất quân thì tụt bao nhiêu Khí thế. Lý trí, Vây Lụa và đất nhà làm chậm lại.
func _shaken(state: BattleState, side: int, dead: int) -> float:
	var silk := 0
	for row: BattleState.Row in state.sides[side]:
		if row.stats.lineage == "silk_fin":
			silk += row.count
	var brought := float(state.brought(side))
	var calm := 1.0 - (1.0 - float(_instincts.silk_fin.nerve)) * minf(1.0, float(_instincts.crowd) * silk / brought)
	return float(rules.morale_loss) * dead / brought * (1.0 - _mean(state, side, "reason") / 100.0) * calm * (state.guard if side == 0 else 1.0)


func _finish(state: BattleState) -> void:
	state.over = true
	for side in 2:
		state.lost[side] = 1.0 - state.alive(side) / float(state.brought(side))
	# Hạ được Kẻ Nuốt thì những con trong bụng nó thoát ra
	if state.alive(1) == 0:
		state.lost[0] -= state.swallowed / float(state.brought(0))
	var weight := float(rules.lost_weight)
	state.won = not state.retreated and state.morale[0] - weight * state.lost[0] > state.morale[1] - weight * state.lost[1]
	var loser := 1 if state.won else 0
	var chased: bool = not _has(state, loser, "nautilus")
	# Chủ động rút thì chỉ bị đuổi khi chậm hơn địch
	if state.retreated:
		chased = chased and _mean(state, 0, "speed") < _mean(state, 1, "speed")
	if chased:
		state.lost[loser] = minf(1.0, state.lost[loser] + float(rules.chase))


func _surprised(state: BattleState) -> bool:
	return not state.watched and state.sides[1].any(func(row: BattleState.Row) -> bool: return row.stats.ambush)


## Tính theo quân lúc vào trận, nên không đổi giữa chừng.
func _mean(state: BattleState, side: int, key: String) -> float:
	var total := 0.0
	for row: BattleState.Row in state.sides[side]:
		total += row.stats[key] * row.count
	return total / state.brought(side)


func _has(state: BattleState, side: int, lineage: String) -> bool:
	return state.sides[side].any(func(row: BattleState.Row) -> bool: return row.stats.lineage == lineage)
