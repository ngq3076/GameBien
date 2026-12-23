extends TestCase
## Dữ liệu đọc được và khớp với sổ thiết kế.


func test_every_file_reads() -> bool:
	for problem in DataFiles.check_all():
		ok(false, problem)
	ok(DataFiles.names().size() > 0, "Phải có ít nhất một file dữ liệu")
	return true


func test_seasons_match_the_design() -> bool:
	var seasons := DataFiles.read("seasons")
	equal(seasons.order, ["bloom", "warm", "flow", "cold"], "Thứ tự mùa")
	near(seasons.food.warm, 1.3, 0.001, "Thức ăn mùa Ấm")
	near(seasons.food.cold, 0.6, 0.001, "Thức ăn mùa Lạnh")
	near(seasons.fertility.bloom, 1.6, 0.001, "Sinh sản mùa Nở")
	near(seasons.fertility.cold, 0.4, 0.001, "Sinh sản mùa Lạnh")
	return true
