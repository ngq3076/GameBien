extends TestCase
## Đặt tên đầu đàn: hỏi đúng một lần cho mỗi nhóm, và tên đó còn mãi dù lùi mùa, đi lại chuyến hay mở lại ván.

const Roads := preload("res://tests/test_trip.gd")

var trips := Trips.new()
var turn := trips.turn_for("crawler")


func _fresh() -> Roster:
	var roster := trips.begin(4, 7)
	trips.pack_bags(roster, trips.split(4))
	return roster


## Đi đường mẫu tới đúng mùa mọc thân.
func _grow(state: RunState) -> void:
	Roads.laid(state)
	for step: String in Roads.ROADS[Kins.ROOT].split(","):
		if state.groups[0].body != "":
			return
		turn.play(state, step)


## Trước lúc mọc thân thì chưa con nào có tên riêng, nhưng vẫn có con dẫn đầu nên luật đầu đàn chạy như cũ.
func test_nobody_is_named_before_the_body() -> bool:
	var roster := _fresh()
	var state := trips.set_out(roster, "crawler", turn)
	equal(state.groups[0].leader, Leaders.nobody(), "tên lúc rời tổ")
	ok(not trips.asks_name(roster, "crawler", state), "chưa mọc thân mà đã hỏi tên")
	_grow(state)
	ok(state.groups[0].body != "", "đường mẫu phải mọc thân")
	ok(trips.asks_name(roster, "crawler", state), "mọc thân rồi mà không hỏi tên")
	return true


func test_a_name_is_asked_only_once() -> bool:
	var roster := _fresh()
	var state := trips.set_out(roster, "crawler", turn)
	var before := state.copy()
	_grow(state)
	trips.christen(roster, "crawler", state, "Bống")
	equal(state.groups[0].leader, "Bống", "đầu đàn sau khi đặt tên")
	ok(not trips.asks_name(roster, "crawler", state), "vừa đặt xong lại hỏi")
	# Lùi về trước lúc mọc thân
	trips.recognise(roster, "crawler", before)
	equal(before.groups[0].leader, "Bống", "đầu đàn sau khi lùi")
	ok("Bống" in before.named, "lùi rồi thì con kế thừa không được lấy trùng tên")
	_grow(before)
	ok(not trips.asks_name(roster, "crawler", before), "lùi rồi mọc thân lại mà hỏi lần hai")
	# Đi lại chuyến từ lúc rời tổ
	equal(trips.set_out(roster, "crawler", turn).groups[0].leader, "Bống", "đầu đàn khi đi lại chuyến")
	# Tắt rồi mở lại
	var loaded := Roster.unpack(roster.pack())
	equal(trips.set_out(loaded, "crawler", turn).groups[0].leader, "Bống", "đầu đàn sau khi mở lại ván")
	return true


## Mỗi nhóm một đầu đàn, nên chuyến sau lại được đặt tên cho con khác.
func test_each_flock_has_its_own_name() -> bool:
	var roster := _fresh()
	var state := trips.set_out(roster, "crawler", turn)
	_grow(state)
	trips.christen(roster, "crawler", state, "Bống")
	state.groups[0].kin = Kins.ROOT
	trips.bring_home(roster, "crawler", state)
	equal(trips.set_out(roster, "dome", trips.turn_for("dome")).groups[0].leader, Leaders.nobody(), "con đi đầu của chuyến sau")
	equal(trips.taken(roster, "dome"), ["Bống"], "tên nhóm khác đang mang")
	equal(trips.taken(roster, "crawler"), [], "nhóm này thì không vướng tên của chính nó")
	return true


## Con đã có tên chết thì con lên thay tự có tên, game không hỏi nữa. Lùi lại thì con cũ sống lại với tên cũ.
func test_an_heir_names_itself() -> bool:
	var roster := _fresh()
	var state := trips.set_out(roster, "crawler", turn)
	_grow(state)
	trips.christen(roster, "crawler", state, "Bống")
	turn.leaders.fall(state, 0, state.group_at)
	state.groups[0].heir = 1
	turn.leaders.grow(state, [] as Array[Dictionary])
	ok(not state.groups[0].leader in ["", "Bống", Leaders.nobody()], "con lên thay tên là '%s'" % state.groups[0].leader)
	ok(not trips.asks_name(roster, "crawler", state), "con lên thay mà lại hỏi tên")
	var heir: String = state.groups[0].leader
	trips.recognise(roster, "crawler", state)
	equal(state.groups[0].leader, heir, "con lên thay giữ tên của nó")
	return true


## Mọc thân đúng lúc đang đợi con lên thay thì hỏi sau, khi đã có con dẫn đầu.
func test_no_leader_means_ask_later() -> bool:
	var roster := _fresh()
	var state := trips.set_out(roster, "crawler", turn)
	_grow(state)
	state.groups[0].leader = ""
	ok(not trips.asks_name(roster, "crawler", state), "không có đầu đàn mà hỏi tên")
	state.groups[0].leader = "Sót"
	ok(trips.asks_name(roster, "crawler", state), "có đầu đàn lại rồi thì hỏi")
	return true


## Nhóm đi nuôi lại đã có đầu đàn từ trước, kể cả ván lưu ở bản chưa có màn đặt tên.
func test_a_raised_flock_is_never_asked() -> bool:
	var roster := _fresh()
	roster.slots.crawler = {"kin": Kins.ROOT, "leader": "Vượt", "size": 2}
	var state := trips.set_out(roster, "crawler", turn)
	equal(state.groups[0].leader, "Vượt", "đầu đàn của nhóm đi nuôi lại")
	ok(not trips.asks_name(roster, "crawler", state), "nhóm đi nuôi lại mà hỏi tên")
	equal(trips.taken(roster, "dome"), ["Vượt"], "tên đầu đàn cũ cũng tính là đã có")
	return true


func test_an_old_save_has_no_given_names() -> bool:
	var old := _fresh().pack()
	old.erase("given")
	var roster := Roster.unpack(old)
	ok(roster != null and roster.given.is_empty(), "ván lưu của bản cũ phải mở được")
	return true


## Tên gõ vào có thể là bất cứ thứ gì.
func test_typed_names_are_tidied() -> bool:
	var typed := {"  Bống  ": "Bống", "Cá   Con": "Cá Con", "": "", "   ": "", "{name}": "name", "a%sb": "asb", "[b]To[/b]": "bTo/b",
		"Tí\nNị\t": "Tí Nị", "Bé Đậu 2": "Bé Đậu 2", "Mười hai chữ cái": "Mười hai chữ", "\u200b": "", "D'Or-1.": "D'Or-1."}
	for raw: String in typed:
		equal(Leaders.tidy(raw), typed[raw], "tên gõ '%s'" % raw.c_escape())
	return true


func test_three_ready_names() -> bool:
	var leaders := Leaders.new()
	var ideas := leaders.ideas(["Vượt", "Êm"] as Array[String], 7)
	equal(ideas.size(), 3, "số tên gợi ý")
	for one in ideas:
		ok(not one in ["Vượt", "Êm"] and ideas.count(one) == 1, "tên gợi ý '%s' phải chưa ai mang và không lặp" % one)
		equal(Leaders.tidy(one), one, "tên gợi ý phải gõ được y như vậy")
	equal(leaders.ideas(["Vượt", "Êm"] as Array[String], 7), ideas, "hỏi lại thì vẫn ba tên đó")
	return true
