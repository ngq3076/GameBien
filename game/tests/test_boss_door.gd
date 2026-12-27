extends TestCase
## Kẻ Nuốt chui lên rồi mắc kẹt (D-093). Hình lóe của bản cũ là do nó được vẽ một hình ở dáng mặc định trước khi vào dáng (L-032).


func _boss() -> StuckBossView:
	var boss := StuckBossView.new()
	boss.place(Vector2(1000.0, 1000.0), NoiseTexture2D.new())
	return boss


func test_not_drawn_before_it_has_a_shape() -> bool:
	var boss := _boss()
	ok(not boss.visible, "Vừa sinh ra thì chưa vẽ")
	boss._process(0.02)
	near(boss.modulate.a, 0.0, 0.001, "Hình đầu tiên còn chìm dưới đáy hố")
	near(boss.mouth().distance_to(Vector2(1000.0, 1000.0)), 0.0, 90.0, "Đầu còn nằm trong hố")
	boss.rim.free()
	boss.free()
	return true


## Mở lại ván sau cảnh này thì thấy ngay dáng kẹt, đúng chỗ cảnh kết thúc.
func test_settled_is_where_the_scene_ends() -> bool:
	var boss := _boss()
	boss.settle()
	boss._process(0.02)
	near(boss.modulate.a, 1.0, 0.001, "Hiện rõ")
	near(boss.mouth().distance_to(Vector2(1000.0, 1000.0)), 740.0, 80.0, "Nửa thân trước vắt qua miệng hố")
	near(boss.rim.crack, 1.0, 0.001, "Miệng hố đã nứt hẳn")
	equal([boss.out, boss.twist, boss.gape, boss.wriggle], [StuckBossView.STUCK.out, StuckBossView.STUCK.twist, 0.0, 0.0], "Nằm im, ngậm miệng")
	boss.rim.free()
	boss.free()
	return true


## Bụng phải to bằng miệng hố ngay ở miệng hố, không thì nhìn không ra là mắc.
func test_belly_fills_the_hole() -> bool:
	var boss := _boss()
	boss.settle()
	var at_rim := (float(boss.out) - RimView.HOLE) / StuckBossView.WHOLE
	ok(StuckBossView.plug(at_rim + 0.10) > StuckBossView.plug(at_rim) + 0.05, "Ngay dưới miệng hố thì bụng phình ra")
	boss.rim.free()
	boss.free()
	return true


## Cảnh hù dọa chỉ dành cho ô sát Cửa Vực, và chỉ khi có Kẻ Nuốt ở đó (D-099).
func test_only_the_cell_beside_the_door_wakes_it() -> bool:
	var stage := Stage.new()
	stage.turn = Turn.new("zone_1", "trip_dome")
	ok(not stage.near_boss("blind_hollow"), "Chưa có Kẻ Nuốt thì không diễn gì")
	stage.boss = _boss()
	var cells: Array = stage.turn.board.areas.keys().filter(func(id: String) -> bool: return stage.near_boss(id))
	equal(cells, ["blind_hollow"], "Chỉ Hốc Cụt mới làm nó giãy, đang là")
	stage.boss.rim.free()
	stage.boss.free()
	stage.free()
	return true


## Con cá đang trôi thì thấy lưng, bị cắn mới lật ngang (D-100).
func test_the_fish_drifts_back_up() -> bool:
	var fish := FishView.new()
	fish.setup(Vector2.ZERO, 0.0, NoiseTexture2D.new())
	equal(fish.roll, 0.0, "Đang trôi thì nhìn từ trên xuống, độ lật")
	ok(fish._shape(0.3) < FishView._profile(0.3) * 0.8, "Nhìn từ trên thì thân hẹp hơn lúc nằm nghiêng")
	fish.roll = 1.0
	near(fish._shape(0.3), FishView._profile(0.3), 0.001, "Lật ngang hẳn thì thấy cả sườn")
	fish.free()
	return true
