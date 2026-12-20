extends SceneTree
var game
var errors = 0
var checks = 0


func _initialize():
	run.call_deferred()


func check(ok, note):
	checks += 1
	if ok:
		print("PASS ", note)
	else:
		errors += 1
		printerr("FAIL ", note, " at ", game.hero.position, " in ", game.phase)


func key(k, down = true):
	var e = InputEventKey.new()
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(k):
	key(k)
	key(k, false)


func wait(n):
	for i in n:
		await physics_frame


func run():
	game = load("res://thursday/ivy.tscn").instantiate()
	root.add_child(game)
	await wait(6)
	check(
		game.guests.size() == 29 and game.hero.sk.get_bone_count() == 81, "live cast and skeleton"
	)
	tap(KEY_V)
	await wait(3)
	check(not game.hero.rig.visible, "first person")
	tap(KEY_V)
	key(KEY_W)
	key(KEY_SHIFT)
	await wait(69)
	key(KEY_SHIFT, false)
	key(KEY_W, false)
	await wait(18)
	check(game.hero.position.z < -1.5, "run on rug")
	tap(KEY_SPACE)
	await wait(16)
	check(game.hero.position.y > .5, "jump")
	await wait(33)
	check(game.hero.position.y < .01, "land")
	tap(KEY_2)
	await wait(3)
	check(game.near in ["Nell", "Bea"], "talking range")
	for i in 3:
		tap(KEY_E)
		await wait(3)
	check(game.bond == 3, "invite to dance")
	await wait(362)
	print("FLOOR ", game.nell.position, " ", game.bea.position)
	check(game.nell.position.z < -7. and game.bea.position.z < -7., "follow through arch")
	tap(KEY_3)
	await wait(4)
	tap(KEY_E)
	await wait(192)
	check(game.bond == 4, "dance together")
	game.hero.position = game.BAR + Vector3.BACK * .45
	await wait(4)
	tap(KEY_E)
	check(game.hero.cup.visible, "pick up drink")
	tap(KEY_B)
	await wait(41)
	check(game.drinks == 1 and game.hero.drink > .8, "drink")
	var n = game.props.items.size()
	tap(KEY_Q)
	await wait(3)
	check(game.props.items.size() == n + 1 and not game.hero.cup.visible, "throw physics prop")
	tap(KEY_1)
	tap(KEY_F)
	await wait(160)
	check(game.phase == "fight" and game.fight.drank, "start 1v1")
	tap(KEY_P)
	var now = game.clock
	await wait(4)
	check(game.clock == now, "pause")
	tap(KEY_P)
	tap(KEY_R)
	await wait(61)
	print(
		"at 61 ",
		game.phase,
		" ",
		game.fight.elapsed,
		" ",
		game.fight.player.hp,
		" ",
		game.fight.target.move
	)
	tap(KEY_R)
	for i in 280:
		if (
			game.phase == "fight"
			and game.fight.target.move == "cross"
			and game.fight.cue(game.fight.target) == "PARRY"
		):
			break
		await wait(1)
	key(KEY_L)
	await wait(12)
	key(KEY_L, false)
	check(game.fight.player.bonus > 0, "parry")
	tap(KEY_K)
	await wait(30)
	check(game.fight.player.counter > 0, "counter")
	for i in 560:
		if game.phase != "fight":
			break
		var f = game.fight
		if f.player.move == "idle" and f.space_to(f.player, f.target) < 1.16:
			tap(KEY_K if f.player.energy >= 24 else KEY_J)
		await wait(1)
	print(game.record)
	check(game.phase == "party" and game.last_win, "return from win")
	tap(KEY_T)
	await wait(170)
	check(game.phase == "fight" and game.fight.rivals.size() == 2, "1v2")
	tap(KEY_SPACE)
	await wait(12)
	check(game.fight.player.move == "slip", "dodge")
	for i in 1350:
		if game.phase == "party":
			break
		await wait(1)
	check(game.phase == "party" and game.record[1] == 1, "loss and recovery")
	tap(KEY_1)
	game.hero.position = game.BAR + Vector3.BACK * .45
	await wait(4)
	tap(KEY_E)
	game.hero.position = game.ray.position + Vector3.BACK * .88
	await wait(4)
	tap(KEY_E)
	check(game.toast_ray, "raise a drink with Ray")
	game.start_fight(false)
	game.engage()
	game.fight.player.hp = 33
	await wait(2)
	check(game.fight.player.hp == 51 and not game.toast_ray, "one second wind")
	game.fight.target.hp = 1
	game.grant.position = game.hero.position + Vector3.RIGHT * .91
	tap(KEY_J)
	await wait(50)
	var r = game.grant.ragdoll
	check(r.live and r.bones[4].global_position.y < .53, "physical knockdown reaches rug")
	check(
		game.grant.sk.get_bone_pose_scale(57).is_equal_approx(Vector3.ONE),
		"stable wrist scale after extended simulation"
	)
	await wait(100)
	check(not r.live and game.phase == "party", "ragdoll released")
	print(checks, " checks and ", errors, " errors")
	game.queue_free()
	await wait(3)
	quit(1 if errors else 0)
