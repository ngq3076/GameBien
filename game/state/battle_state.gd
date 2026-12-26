class_name BattleState
extends RefCounted
## Trạng thái một trận. Bên 0 là đàn mình, bên 1 là địch.
##
## Mọi thứ may rủi đều lấy từ ba hàm roll_*, nên cùng seed và cùng lệnh thì ra cùng kết quả.


## Một hàng quân. pool là tổng Máu còn lại của cả hàng, count là số con lúc vào trận.
class Row:
	var stats: Dictionary
	var count: int
	var pool: float
	## Nọc ngấm mấy tầng rồi
	var venom: int = 0
	var revived: bool = false

	func _init(stats_: Dictionary, count_: int) -> void:
		stats = stats_.duplicate()
		count = count_
		pool = full()

	func full() -> float:
		return count * float(stats.health)

	func alive() -> int:
		return maxi(0, ceili(pool / float(stats.health) - 1e-9))

	func heal(amount: float) -> void:
		pool = minf(full(), pool + amount)

	func copy() -> Row:
		var other := Row.new(stats, count)
		other.pool = pool
		other.venom = venom
		other.revived = revived
		return other


## Hai bên, mỗi bên tối đa ba hàng: trước, giữa, sau.
var sides: Array[Array] = [[], []]
var terrain: String = "open_water"
## Hào quang thủ lĩnh, và phần sát thương mình nhận khi giữ đất nhà.
var aura: float = 1.0
var guard: float = 1.0
## Có con gác. Không có thì gặp kẻ phục kích là nhịp đầu không đánh trả được.
var watched: bool = true
## Bên nào tự vòng sườn mỗi khi đủ nhanh. Người chơi tự ra lệnh thì tắt của bên 0.
var auto_flank: Array[bool] = [true, true]

## Đã đánh xong mấy nhịp.
var beat: int = 0
## Dòng nước của nhịp sắp đánh: 1 thuận, 0 đứng, -1 ngược. Có từ trước để người chơi đọc.
var water: int = 0
## Đòn trùm sắp ra ở nhịp này, và những đòn còn lại trong lượt xáo. Rỗng là địch không báo đòn.
var move: String = ""
var moves_left: Array[String] = []
## Buổi tập ngắn sau chuyến nuôi thân nào, và đã đáp đúng mấy đòn trong kịch bản. Rỗng là trận thường.
var lesson: String = ""
var step: int = 0
## Đội hình của mình, tên trong data/formations.json. Rỗng là ba hàng của luật trận chung.
var shape: String = ""
## Vừa đáp đúng xong thì được Dốc sức. fired_up là đã bấm, đòn đáp đúng kế tiếp mạnh hơn.
var opened: bool = false
var fired_up: bool = false
var morale: Array[float] = [100.0, 100.0]
## Còn mấy nhịp nữa mới vòng sườn lại được.
var rest: Array[int] = [0, 0]
## Thế trận, tung một lần cho cả trận.
var swing: float = 0.0
var skill_used: bool = false
var swallowed: int = 0
## Mỗi nhóm đã gom được mấy phần của một con mới nở.
var broods: Array[float] = []
## Lệnh vừa gọi, và đã gọi mấy nhịp liền.
var called: String = ""
var called_beats: int = 0
var retreated: bool = false
var over: bool = false
var won: bool = false
## Phần quân đã mất của mỗi bên, từ 0 tới 1. Chỉ có khi trận đã xong.
var lost: Array[float] = [0.0, 0.0]
var rng := RandomNumberGenerator.new()


func roll_swing(spread: float) -> float:
	return rng.randfn(0.0, spread)


func roll_water() -> int:
	return rng.randi_range(-1, 1)


func roll_luck() -> float:
	return rng.randf()


func roll_index(size: int) -> int:
	return rng.randi_range(0, size - 1)


## Những hàng còn quân, từ trước ra sau.
func standing(side: int) -> Array[Row]:
	var found: Array[Row] = []
	for row: Row in sides[side]:
		if row.alive() > 0:
			found.append(row)
	return found


## Số con đang còn của một bên.
func alive(side: int) -> int:
	var total := 0
	for row: Row in sides[side]:
		total += row.alive()
	return total


## Số con một bên mang vào trận.
func brought(side: int) -> int:
	var total := 0
	for row: Row in sides[side]:
		total += row.count
	return total


func copy() -> BattleState:
	var other := BattleState.new()
	for side in 2:
		for row: Row in sides[side]:
			other.sides[side].append(row.copy())
	other.terrain = terrain
	other.aura = aura
	other.guard = guard
	other.watched = watched
	other.auto_flank = auto_flank.duplicate()
	other.beat = beat
	other.water = water
	other.move = move
	other.moves_left = moves_left.duplicate()
	other.lesson = lesson
	other.step = step
	other.shape = shape
	other.opened = opened
	other.fired_up = fired_up
	other.morale = morale.duplicate()
	other.rest = rest.duplicate()
	other.swing = swing
	other.skill_used = skill_used
	other.swallowed = swallowed
	other.broods = broods.duplicate()
	other.called = called
	other.called_beats = called_beats
	other.retreated = retreated
	other.over = over
	other.won = won
	other.lost = lost.duplicate()
	other.rng.seed = rng.seed
	other.rng.state = rng.state
	return other
