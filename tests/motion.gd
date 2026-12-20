extends SceneTree
const Bank = preload("res://motion/bank.gd")
var checks = 0
var errors = 0


func check(condition, msg):
	checks += 1
	if not condition:
		printerr("FAIL ", msg)
		errors += 1


func _initialize():
	run.call_deferred()


func run():
	var g = load("res://lab/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.quiet = true
	var seen = {}
	var largest = 0.
	for id in g.cast_ids:
		check(g.lead.sk.get_bone_count() == 81, id)
		var b = g.lead.bank
		for tab in g.groups.size():
			g.tab = tab
			g.fill()
			check(g.catalog.size() > 0, id + " " + g.groups[tab])
			for key in g.catalog:
				seen[key] = true
				check(not Bank.get_data(key).is_empty(), key)
				b.reset()
				b.apply(key, .45)
				check(b.point(0).is_finite() and b.point(6).is_finite(), id + " " + key)
				for side in b.sides:
					largest = maxf(largest, b.angle(side))
				b.ease_hands(25.)
				for side in b.sides:
					check(b.angle(side) < 25.1, id + " hand " + key)
			g.choose(g.catalog[0])
			g.preview(.1)
		g.change_actor(1)
	check(seen.size() == Bank.clips.size() and seen.size() == 252, "unreachable clips")
	print(
		seen.size(),
		" clips across ",
		g.cast_ids.size(),
		" appearances. Peak sampled source wrist bend ",
		largest
	)
	var bank = g.lead.bank
	var mixer = AnimationPlayer.new()
	g.lead.model.add_child(mixer)
	var keys = ["m_drink_idle", "box1_338", "m_walk"]
	var lib = bank.make_library(keys, g.lead.model.get_path_to(bank.sk), ["m_walk"])
	mixer.add_animation_library("lab", lib)
	for k in keys:
		bank.reset()
		bank.apply(k, .42)
		var palm = bank.point(64)
		bank.reset()
		mixer.play("lab/" + k)
		mixer.seek(Bank.clips[k].duration * .42, true)
		check(bank.point(64).distance_to(palm) < .001, "AnimationPlayer " + k)
		mixer.stop()
	mixer.free()
	g.action("fight")
	await physics_frame
	await physics_frame
	var f = g.fight
	var takes = 0
	for move in ["jab", "cross", "hook", "body", "push"]:
		for i in maxi(1, f.attacks[move].takes.size()):
			f.player.actor.position = Vector3(-.49, 0, 0)
			f.target.actor.position = Vector3(.49, 0, 0)
			f.target.hp = 200
			f.player.energy = 100.
			f.command(move)
			for j in 30:
				f.tick(1. / 30., Vector3.ZERO, false)
			takes += 1
			check(
				f.contact_log.size() == takes and f.target.hp == 200 - int(f.attacks[move].damage),
				move + " " + str(i) + " " + str(f.target.hp)
			)
			print(
				move,
				" ",
				f.player.actor.strike_key,
				" ",
				f.contact_log.back() if not f.contact_log.is_empty() else "-"
			)
	f.player.actor.position = Vector3(-2, 0, 0)
	f.target.actor.position = Vector3(2, 0, 0)
	f.command("cross")
	for j in 12:
		f.tick(1. / 12., Vector3.ZERO, false)
	check(f.contact_log.size() == takes, "range")
	g.action("spar")
	f = g.fight
	for j in 110:
		f.tick(1. / 60., Vector3.ZERO, true)
	check(f.player.hp == 98 and f.player.energy < 100 and f.player.bonus <= 0, "held guard")
	g.action("reset")
	f = g.fight
	for j in 110:
		f.tick(1. / 60., Vector3.ZERO, false)
	check(f.player.hp == 81, "live spar")
	g.action("char")
	g.preview(.01)
	check(g.partner == null and g.fight == null and g.lead.visible, "return")
	g.queue_free()
	await physics_frame
	await physics_frame
	print(checks, " checks and ", errors, " failures")
	quit(1 if errors else 0)
