extends Control
const S = preload("res://art/LiberationSans-Bold.ttf")
const R = preload("res://art/LiberationSerif-Bold.ttf")
const paper = Color("f5f1e6")
const subtle = Color("a1b7ba")
const dark = Color("0b1519ed")
const mid = Color("203037")
const mint = Color("9cead1")
const red = Color("ff8c5f")
var areas = {}
var game


func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func box(x, y, w, h, col = dark):
	draw_rect(Rect2(x, y, w, h), col)


func text(t, x, y, size = 16, col = paper, font = S, align = 0):
	var w = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2(x - w * align * .5, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func btn(k, title, x, y, w, active = false, h = 34, accent = mint):
	var r = Rect2(x, y, w, h)
	areas[k] = r
	var hover = r.has_point(get_local_mouse_position())
	draw_rect(r, accent if active else (Color("415255") if hover else mid))
	text(title, x + w * .5, y + h * .5 + 5, 14, dark if active else paper, S, 1)


func _draw():
	if not game or not game.lead:
		return
	var g = game
	areas.clear()
	box(0, 0, 1280, 70)
	for i in 5:
		var size = [11, 21, 32, 22, 10][i]
		box(31 + 6 * i, 35 - size * .5, 3, size, mint)
	text("MOTION STUDIES", 72, 42, 20)
	btn("char", "01   Character Lab", 383, 15, 168, not g.fight, 40)
	btn("fight", "02   Combat Lab", 555, 15, 164, g.fight != null, 40, red)
	btn("ivy", "03   After Hours", 723, 15, 156, false, 40)
	text("DRAG   Orbit     /     SCROLL   Zoom     /     H   Hide", 1246, 41, 13, subtle, S, 2)
	if g.fight:
		combat(g)
	else:
		character(g)


func character(g):
	var b = g.lead.bank
	var m = b.clips[g.clip]
	var n = g.catalog.size()
	box(28, 96, 321, 475)
	text("MOTION LIBRARY", 49, 126, 13, mint)
	text("%02d   /   %02d" % [g.tab + 1, g.groups.size()], 327, 126, 13, subtle, S, 2)
	text(g.groups[g.tab], 48, 168, 32, paper, R)
	btn("back", "‹", 260, 140, 31)
	btn("cat", "›", 296, 140, 31)
	box(50, 191, 276, 1, mid)
	var offset = clampi(g.index - 3, 0, maxi(0, n - 8))
	for i in range(offset, mini(offset + 8, n)):
		var y = 204 + (i - offset) * 37
		var tag = "clip" + str(i)
		var rect = Rect2(41, y, 295, 34)
		areas[tag] = rect
		var on = g.index == i
		if on or rect.has_point(get_local_mouse_position()):
			draw_rect(rect, Color("23443e") if on else mid)
		if on:
			box(41, y, 3, 34, mint)
		var title = b.clips[g.catalog[i]].title
		if title.length() > 29:
			title = title.left(27) + "…"
		text(title, 53, y + 22, 15, mint if on else paper)
		text("%.1fs" % b.clips[g.catalog[i]].duration, 324, y + 22, 13, subtle, S, 2)
	btn("prev", "←", 49, 517, 64)
	btn("next", "→", 263, 517, 64)
	text("%d  of  %d" % [g.index + 1, n], 187, 540, 15, subtle, S, 1)
	box(950, 96, 302, 273)
	text("PERFORMER", 970, 126, 13, mint)
	text("%02d  /  %02d" % [g.selected + 1, g.cast_ids.size()], 1232, 126, 13, subtle, S, 2)
	btn("actor_back", "‹", 971, 145, 31)
	btn("actor", "›", 1200, 145, 31)
	text(
		(
			g.cast_ids[g.selected].to_upper()
			+ "    /    "
			+ (
				"After Hours"
				if not g.selected
				else ("Wanderlust" if g.selected < 3 else "Ensemble")
			)
		),
		1100,
		168,
		16,
		paper,
		S,
		1
	)
	btn(
		"view",
		"V    " + ["Full body", "Upper body", "Right hand", "Left hand"][g.framing],
		970,
		194,
		125
	)
	btn("pose", "C    " + ("Corrected" if g.natural else "Source"), 1101, 194, 131, g.natural)
	text("WRIST BEND", 970, 259, 13, mint)
	text("source   /   live", 1230, 259, 13, subtle, S, 2)
	for i in 2:
		var value = b.angle(b.sides[i])
		var y = 295 + i * 39
		text(["Left", "Right"][i], 970, y, 15)
		box(1026, y - 10, 102, 6, mid)
		box(1026, y - 10, minf(value * 1.15, 102.), 6, mint if value < 34 else red)
		text("%d°    /    %d°" % [roundi(g.before[i]), roundi(value)], 1230, y, 15, paper, S, 2)
	box(0, 601, 1280, 119)
	text(m.title, 34, 637, 25, paper, R)
	text(
		(
			"CMU GRAPHICS LAB    /    BOXING"
			if m.group == "Boxing"
			else "MICROSOFT ROCKETBOX    /    " + m.group.to_upper()
		),
		1245,
		634,
		13,
		subtle,
		S,
		2
	)
	btn("pause", "Play" if g.paused else "Pause", 33, 658, 80, true)
	btn("speed", str(g.rate[g.speed]) + "×", 119, 658, 55)
	areas.timeline = Rect2(187, 652, 894, 44)
	box(188, 673, 890, 5, mid)
	var w = g.timer / m.duration * 890.
	box(188, 673, w, 5, mint)
	draw_circle(Vector2(188 + w, 675), 7, mint)
	if m.has("contact"):
		box(188 + 890 * m.contact, 661, 2, 28, red)
	text("%.2f   /   %.2f s" % [g.timer, m.duration], 1245, 681, 15, paper, S, 2)


func combat(g):
	var f = g.fight
	var i = 0
	for a in [f.player, f.target]:
		var x = 33 if i == 0 else 831
		var color = mint if not i else red
		box(x, 90, 416, 87)
		text(
			"YOU" if i == 0 else ("GRANT" if g.spar else "TRAINING PARTNER"), x + 15, 116, 15, color
		)
		text(str(a.hp) + " HP", x + 400, 116, 15, paper, S, 2)
		box(x + 16, 130, 384, 11, mid)
		var w = 384. * a.hp / (100. if not i else 90.)
		box(x + 16 if not i else x + 400 - w, 130, w, 11, color)
		box(x + 16, 150, 384, 5, mid)
		w = 3.84 * clampf(a.energy, 0., 100.)
		box(x + 16 if not i else x + 400 - w, 150, w, 5, Color("f6c260"))
		i += 1
	btn(
		"spar",
		"F    " + ("Sparring   /   Live" if g.spar else "Practice   /   Start sparring"),
		514,
		90,
		252,
		true,
		38,
		red if g.spar else mint
	)
	btn("reset", "R   Reset", 514, 134, 104)
	btn("zones", "X   Contact", 624, 134, 142, g.zones)
	var callout = f.cue(f.target)
	if g.spar and callout != "":
		box(559, 181, 162, 35, red if callout == "PARRY" else mid)
		text(callout, 640, 204, 15, dark if callout == "PARRY" else paper, S, 1)
	if g.zones:
		for a in f.combatants:
			for k in [6, 5, 4, 3, 2, 45, 64]:
				var v = a.actor.landmark(k)
				if g.cam.is_position_behind(v):
					continue
				var rad = .085 if k >= 45 else (.205 if k in [6, 5] else .244)
				var xy = g.cam.unproject_position(v)
				var radius = xy.distance_to(g.cam.unproject_position(v + g.cam.basis.x * rad))
				draw_arc(xy, radius, 0, TAU, 40, Color("ffb16d") if k >= 45 else mint, 1.6, true)
	if f.flash > 0 and not g.cam.is_position_behind(f.impact):
		draw_arc(
			g.cam.unproject_position(f.impact),
			12. + (1. - f.flash / .115) * 24.,
			0,
			TAU,
			28,
			Color(1., .76, .46, f.flash * 6.),
			2.,
			true
		)
	if f.outcome != "":
		box(413, 273, 454, 136)
		text("Knockout" if f.outcome == "win" else "Down for the count", 640, 325, 33, paper, R, 1)
		btn("reset", "R    New round", 540, 348, 200, true)
	elif f.slow > 0:
		box(474, 506, 332, 39)
		text(f.label, 640, 531, 17, mint, S, 1)
	box(0, 601, 1280, 119)
	text(
		"WASD    Move      /      Shift    Guard or tap to parry      /      Space    Slip",
		32,
		637,
		16
	)
	text(
		str(f.player.landed) + "   LANDED      /      " + str(f.player.counter) + "   COUNTERS",
		1248,
		637,
		13,
		mint,
		S,
		2
	)
	var keys = ["jab", "cross", "hook", "body", "push", "guard", "slip", "speed", "pause", "sound"]
	var words = [
		"J   Jab",
		"K   Cross",
		"U   Hook",
		"I   Body",
		"E   Shove",
		"L   Guard",
		"Slip",
		"T    " + str(g.rate[g.speed]) + "×",
		"P   Play" if g.paused else "P   Pause",
		"M   Muted" if g.quiet else "M   Sound"
	]
	for j in keys.size():
		btn(
			keys[j],
			words[j],
			32 + 122 * j,
			655,
			116,
			f.player.move == keys[j] or (j == 5 and f.player.guard),
			39
		)
