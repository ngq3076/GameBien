extends TestCase
## Nhạc: phái nào cũng có tiếng riêng, nghe lâu không quen tai, và báo nguy trước khi đàn kịp bơi.

## Lấy thẳng từ bảng phái, để thêm phái mới mà quên nhạc là đỏ ngay.
var kins: Array[String] = _all_kins()


static func _all_kins() -> Array[String]:
	var found: Array[String] = []
	for body: Dictionary in DataFiles.read("kins").bodies.values():
		found.append_array(body.kins)
	return found


func test_every_kin_has_its_recordings() -> bool:
	var music := Music.new()
	var names: Array[String] = ["hunt", "war_low", "war_high"]
	for one in kins + ([Music.NOBODY] as Array[String]):
		for i in int(music.rules.phrases):
			names.append("%s_%d" % [one, i + 1])
	for one in kins:
		for i in int(music.rules.calls):
			names.append("%s_call_%d" % [one, i + 1])
	for i in int(music.rules.far.count):
		names.append("far_%d" % (i + 1))
	for name_ in names:
		ok(ResourceLoader.exists(Music.DIR % name_), "thiếu câu nhạc " + name_)
	for order: String in music.rules.orders:
		for body: Dictionary in DataFiles.read("kins").bodies.values():
			var callers: Array = music.rules.orders[order]
			ok(callers.all(func(kin: String) -> bool: return kin in kins), "lệnh %s có người xướng lạ" % order)
			# Đội nào cũng phải có người xướng: hoặc cả hai ngả của một thân, hoặc không ngả nào
			ok(callers.filter(func(kin: String) -> bool: return kin in body.kins).size() in [0, body.kins.size()], "lệnh %s im lặng với một ngả" % order)
	music.free()
	return true


## Mười lăm phút đứng yên ở một nhóm: không nghe lại một câu trong vòng ba câu, và có nhiều khoảng lặng.
func test_fifteen_minutes_do_not_wear_out() -> bool:
	for kin in kins:
		var music := Music.new()
		var clock := 0.0
		var last := {}
		var times := {}
		var sounding := 0.0
		var soonest := INF
		while clock < 900.0:
			var one := music.choose(kin, int(music.rules.phrases))
			if last.has(one):
				soonest = minf(soonest, clock - last[one])
			last[one] = clock
			times[one] = times.get(one, 0) + 1
			music._sung += 1
			var long: float = load(Music.DIR % ("%s_%d" % [kin, one])).get_length()
			sounding += long
			clock += long + music._between(music.rules.breath.rest if music._sung % int(music.rules.breath.after) == 0 else music.rules.gap)
		ok(soonest > 30.0, "%s lặp lại một câu sau %.0f giây" % [kin, soonest])
		ok(times.values().max() <= 18, "%s hát một câu %d lần" % [kin, times.values().max()])
		ok(sounding / clock < 0.62, "%s hát kín %.0f phần trăm thời gian" % [kin, 100.0 * sounding / clock])
		music.free()
	return true


## Bốn mức của nút Nhạc và nút Tiếng động, và lựa chọn cũ chỉ có bật tắt.
func test_levels() -> bool:
	var board := SoundBoard.new()
	for bus: String in [SoundBoard.MUSIC_BUS, SoundBoard.SOUND_BUS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	board.set_levels(0, 2)
	ok(AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundBoard.MUSIC_BUS)), "tắt nhạc mà nhạc còn kêu")
	ok(not AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundBoard.SOUND_BUS)), "tắt nhạc mà mất luôn tiếng động")
	near(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(SoundBoard.SOUND_BUS)), 0.6, 0.01, "mức vừa")
	board.set_levels(3, 3)
	board.music.free()
	board.free()
	return true
