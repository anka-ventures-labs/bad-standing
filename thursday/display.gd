extends Control
const R = preload("res://art/LiberationSerif-Bold.ttf")
const S = preload("res://art/LiberationSans-Bold.ttf")
const INK = Color("100d15d9")
const GOLD = Color("ffc576")
const IVORY = Color("fff5e7")
const WINE = Color("e3533e")
var game
var width = 1280.
var height = 720.


func _ready():
	var edge = ColorRect.new()
	edge.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	edge.material = ShaderMaterial.new()
	edge.material.shader = preload("res://thursday/shade.gdshader")
	edge.show_behind_parent = true
	edge.mouse_filter = MOUSE_FILTER_IGNORE
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(edge)


func box(x, y, w, h, col = INK):
	draw_rect(Rect2(x, y, w, h), col)


func label(t, x, y, sz = 17, col = IVORY, font = S, align = 0):
	x -= font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x * align * .5
	draw_string_outline(font, Vector2(x, y), t, 0, -1, sz, 4, Color("0e0a0daa"))
	draw_string(font, Vector2(x, y), t, 0, -1, sz, col)


func _draw():
	if not game:
		return
	width = get_viewport_rect().size.x
	height = get_viewport_rect().size.y
	var w = width
	var h = height
	var g = game
	if g.paused:
		box(0, 0, w, h, Color("100c15eb"))
		label(
			"B A D    S T A N D I N G     /     A F T E R   H O U R S",
			w * .5,
			h * .5 - 262,
			14,
			GOLD,
			S,
			1
		)
		label("A night at Ivy", w * .5, h * .5 - 192, 57, IVORY, R, 1)
		var actions = [
			["W A S D    /    Shift    /    Space", "Walk, sprint, jump"],
			["Click    /    Arrows", "Toggle mouse look or turn with the keyboard"],
			["V    /    C", "First person or third person, recenter"],
			["E    /    G", "Talk, pick up a drink or join the dance"],
			["B    /    Q", "Sip or throw your cup"],
			["F    /    T", "Call out Grant or fight both guys"],
			["J  K  U  I  E", "Jab, cross, hook, body, shove"],
			["L    /    Space    /    Q", "Guard, dodge, switch target"],
			["1    /    2    /    3", "Jump to the entrance, fireplace or dance room"],
			["M    /    H    /    F3", "Sound, hide interface, frame rate"],
			["R    /    P    /    0", "Restart, resume or return to the labs"]
		]
		for i in actions.size():
			label(actions[i][0], w * .5 - 330, h * .5 - 132 + 35 * i, 17, GOLD)
			label(actions[i][1], w * .5 - 51, h * .5 - 132 + 35 * i, 17)
		label("PRINCETON     /     FALL 2012", w * .5, h * .5 + 292, 14, GOLD, S, 1)
		return
	if g.hide:
		return
	if g.show_fps:
		label(
			(
				"%d FPS     %s"
				% [Engine.get_frames_per_second(), RenderingServer.get_current_rendering_method()]
			),
			w * .5,
			37,
			16,
			GOLD,
			S,
			1
		)
	if g.phase == "fight":
		fight_ui()
		return
	var floor = g.hero.position.z < -7.
	var focus = g.focus != null
	if not focus:
		box(38, 33, 4, 62, GOLD)
		label("P R O S P E C T    A V E N U E", 57, 49, 13, GOLD)
		label("Ivy Club" if not floor else "The dance floor", 56, 88, 37, IVORY, R)
		label(
			"THU    /    11:%02d PM" % (17 + int(g.clock / 15.) % 43), w - 38, 49, 16, IVORY, S, 2
		)
		var state = ["Sober", "One beer", "Buzzed", "Drunk", "Wasted"][g.drinks]
		label(state + ("   ·   Muted" if g.sound.muted else ""), w - 38, 76, 16, GOLD, S, 2)
	else:
		box(0, 0, w, 42, Color.BLACK)
		box(0, h - 42, w, 42, Color.BLACK)
	var action = ""
	match g.near:
		"Nell", "Bea":
			action = [
				"E    Meet Nell & Bea",
				"E    Flirt back",
				"E    Ask them to dance",
				"E    Talk to Nell",
				"E    Talk to Nell"
			][g.bond]
		"bar", "table":
			action = (
				"B    Take a sip        Q    Throw" if g.hero.cup.visible else "E    Grab a beer"
			)
		"floor":
			action = "E    Stop dancing" if g.dancing else "E    Join the dance"
		"Ray":
			action = (
				"E    Toast Ray" if g.hero.cup.visible and not g.toast_ray else "E    Talk to Ray"
			)
		"Grant", "Kit":
			action = "E    Talk to Grant       F    Fight"
	if g.phase == "gather":
		action = "Clearing the rug     /     R   Cancel"
	if g.remaining > 0 and g.line != "":
		label(g.speaker.to_upper(), w * .5, h - 141, 15, GOLD, S, 1)
		label(g.line, w * .5, h - 110, 22, IVORY, S, 1)
	if g.toast_time > 0:
		label(g.toast, w * .5, 133, 17, GOLD, S, 1)
	if action != "":
		var length = S.get_string_size(action, 0, -1, 17).x + 42
		box((w - length) * .5, h - 90, length, 38)
		label(action, w * .5, h - 65, 17, GOLD, S, 1)
	if not focus:
		var tasks = [
			"Meet Nell & Bea by the fireplace",
			"See if Nell takes the bait",
			"Invite them through the arch",
			"Dance with Nell through the arch",
			"Nell’s number saved   ·   Breakfast tomorrow"
		]
		label(tasks[g.bond], 38, h - 34, 18, IVORY, S)
		label(
			"F   Fight     T   1 vs 2     P   Controls     0   Labs",
			w - 38,
			h - 34,
			16,
			IVORY,
			S,
			2
		)
		if g.clock < 14. and g.near == "":
			label(
				"WASD   Move       Click   Mouse look       E   Interact       V   View",
				w * .5,
				h - 86,
				17,
				GOLD,
				S,
				1
			)


func fight_ui():
	var f = game.fight
	var w = width
	var h = height
	if f.hurt > 0:
		box(0, 0, w, h, Color(1, .05, .03, f.hurt * .56))
	for i in f.combatants.size():
		var a = f.combatants[i]
		var x = 39 if i == 0 else w - 289
		var y = 52 + maxi(0, i - 1) * 63
		label((">  " if a == f.target else "") + a.actor.nickname, x, y, 25, IVORY, R)
		box(x, y + 12, 250, 8)
		box(x, y + 12, 250. * a.hp / a.max_hp, 8, GOLD if i == 0 else WINE)
		if i == 0:
			box(x, y + 26, 250, 4)
			box(x, y + 26, a.energy * 2.5, 4, IVORY)
		var loc = game.cam.unproject_position(a.actor.position + Vector3.UP * 2.04)
		if a.tag_time > 0:
			label(a.tag, loc.x, loc.y - 22, 21, GOLD, S, 1)
		var signal_text = f.cue(a)
		if i > 0 and signal_text != "":
			box(loc.x - 51, loc.y - 22, 102, 32, WINE if signal_text == "PARRY" else INK)
			label(signal_text, loc.x, loc.y, 16, IVORY, S, 1)
	if f.outcome != "":
		label("You win" if f.outcome == "win" else "Down", w * .5, h * .4, 57, IVORY, R, 1)
	elif f.slow > 0:
		label(f.label, w * .5, 92, 26, GOLD, S, 1)
	elif f.elapsed < 4.:
		label("Tap L as the cue turns red. Counter with K.", w * .5, 56, 18, IVORY, S, 1)
	label(
		"J Jab    K Cross    U Hook    I Body    E Shove    L Guard    Space Slip    Q Target    0 Labs",
		w * .5,
		h - 56,
		19,
		IVORY,
		S,
		1
	)
	label(
		"WASD    Footwork       R    Restart       T    Switch opponents       P    Pause",
		w * .5,
		h - 26,
		15,
		GOLD,
		S,
		1
	)
