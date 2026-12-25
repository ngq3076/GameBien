extends TestCase
## Hàng chấm đếm: đầy, nửa, rỗng, và chấm vừa thêm thì nảy.


func test_dots_fill_one_by_one() -> bool:
	equal(range(4).map(func(i: int) -> float: return Pips.fill(2.5, i)), [1.0, 1.0, 0.5, 0.0], "hai con rưỡi trên bốn")
	equal(range(4).map(func(i: int) -> float: return Pips.fill(0.0, i)), [0.0, 0.0, 0.0, 0.0], "chưa có gì")
	return true


func test_only_a_gain_pops() -> bool:
	var pips := Pips.new()
	pips.show_count(1.0, 4)
	equal(pips.fresh, -1, "lần đầu hiện lên thì chưa có gì để nảy")
	pips.show_count(1.5, 4)
	equal(pips.fresh, 1, "thêm nửa con thì chấm thứ hai nảy")
	pips.show_count(2.0, 4)
	equal(pips.fresh, 1, "đủ con thứ hai thì vẫn là chấm đó nảy")
	pips.show_count(1.0, 4)
	equal(pips.fresh, -1, "mất con thì không nảy")
	pips.show_count(2.0, 5)
	equal(pips.fresh, -1, "đổi sang việc khác thì không nảy")
	pips.show_count(0.0, 0)
	equal(pips.visible, false, "không có gì để đếm thì cất đi")
	pips.free()
	return true
