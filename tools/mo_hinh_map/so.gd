extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(a[0]))
	var out := FileAccess.open(a[1], FileAccess.WRITE)
	var turns := {}
	for j: Dictionary in jobs:
		var key: String = j.zone + "/" + j.level
		if not turns.has(key):
			turns[key] = Turn.new(j.zone, j.level)
		var t: Turn = turns[key]
		var s: RunState = t.start(j.gifts, 7)
		var lines: Array[String] = [show(t, s)]
		for step: String in j.steps:
			if step.begins_with("aim:"):
				s.groups[0].aim = step.substr(4)
			else:
				t.play(s, step)
			lines.append(show(t, s))
		out.store_line("\n".join(lines) + "\n=")
	out.close()
	quit()
func pairs(d: Dictionary) -> String:
	var k: Array = d.keys()
	k.sort()
	return ",".join(k.map(func(x: Variant) -> String: return "%s:%s" % [x, d[x]]))
func show(t: Turn, s: RunState) -> String:
	var g: Dictionary = s.groups[0]
	var ok: Array[String] = []
	for id in t.board.areas:
		if t.refusal(s, id) == "":
			ok.append(id)
	ok.sort()
	var hs: Array[String] = []
	for h in s.hunters:
		hs.append("%s %s %d %d" % [h.at, h.mood, h.patience, h.rest])
	var sk := t.skill_of(g.kin)
	var done: Array = g.done.duplicate()
	done.sort()
	return "|".join([str(s.season), g.at, str(g.size), str(g.food), g.safe_at, str(g.home), str(g.leader != ""), str(g.heir), g.body, g.kin, g.aim, str(g.tired),
		"%d %d %d %d %d" % [g.swims, g.in_blood, g.still, g.lurk, g.near], ",".join(done), pairs(g.lived), str(s.armor), pairs(s.prey), pairs(s.blood), pairs(s.venom), "; ".join(hs),
		str(s.fish.get("id", "")) + str(s.fish.get("step", "")), str(s.reached_nest), str(s.lost), ",".join(ok), str(sk != "" and t.refusal(s, sk) == "")])
