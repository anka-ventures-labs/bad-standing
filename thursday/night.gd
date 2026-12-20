extends Node3D
const Room = preload("res://thursday/room.gd")
const Actor = preload("res://thursday/actor.gd")
const Bout = preload("res://thursday/bout.gd")
const Hud = preload("res://thursday/display.gd")
var room = Room.new()
var cam = Camera3D.new()
var hud = Hud.new()
var sound = preload("res://thursday/score.gd").new()
var props = preload("res://thursday/props.gd").new()
var hero
var nell
var bea
var grant
var kit
var ray
var guests = []
var walkers = []
var clock = 0.
var phase = "party"
var paused = false
var fight
var two = false
var record = [0, 0]
var drinks = 0
var sip = 0.
var near = ""
var speaker = ""
var line = ""
var remaining = 0.
var yaw = 0.
var pitch = -.125

var first = false
var focus

var bond = 0
var slow_dance = false
var dancing = false
var dance_seconds = 0.
var toast = ""
var toast_time = 0.
var step = 0.

var show_fps = false
var hide = false
var last_win = false
var provoked = false
var lead_in = 0.

var toast_ray = false
var moving_group = false
var beat = 0.

const BAR = Vector3(4.94, 0, -4.04)
const ARCH = Vector3(0, 0, -8.5)
const START = Vector3(-.25, 0, 2.92)
const NAMES = [
	"Lou", "Pip", "Al", "Jay", "Charlie", "Chris", "Mo", "Stevie", "Max", "Ren", "Morgan", "Drew"
]


func guest(id, title, x, z, yaw_degrees, height = 1., cup = false, tint = Color.WHITE):
	var a = Actor.new()
	add_child(a)
	a.setup(id, title, Vector3(x, 0, z), deg_to_rad(yaw_degrees), height, tint)
	a.cup.visible = cup
	a.set_meta("cup", cup)
	guests.append(a)
	return a


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	props.process_mode = Node.PROCESS_MODE_PAUSABLE
	sound.process_mode = Node.PROCESS_MODE_PAUSABLE
	room.build()
	add_child(room)
	add_child(cam)
	cam.near = .047
	cam.fov = 58.
	add_child(sound)
	add_child(props)
	props.build(self)
	hero = guest("m08", "You", START.x, START.z, 0, 1.018)
	nell = guest("f03", "Nell", -3.68, -3.83, -148, 1.033)
	bea = guest("f05", "Bea", -4.74, -3.61, -108, 1., true)
	grant = guest("m01", "Grant", 3.28, -2.68, 138, 1.06, true, Color("ff9981"))
	kit = guest("pm", "Kit", 4.19, -1.93, 59, 1.01)
	ray = guest("m07", "Ray", -1.55, -5.48, -152, .971, true)
	for data in [
		["f01", -5., -.61, 146],
		["m07", -6.16, -.58, -122],
		["f12", 5.84, .96, 29],
		["f02", 4.58, .04, -102],
		["m01", -3.67, 3.4, 164],
		["f08", -2.42, 4.02, 94],
		["m05", 5.13, -5.94, 178],
		["f08", 1.59, -5.42, 58],
		["f01", 2.62, 3.61, -102],
		["f05", 3.98, 4.45, 34],
		["m07", 6.43, 2.82, 93],
		["pf", -6.61, 2.39, -81]
	]:
		var i = guests.size() - 6
		var a = guest(
			data[0],
			NAMES[i],
			data[1],
			data[2],
			data[3],
			randf_range(.94, 1.035),
			i % 3 == 1,
			[Color("ffe5bf"), Color("b1cad9"), Color("dcb7a4"), Color.WHITE][i % 4]
		)
		if i in [10, 11]:
			a.sitting = true
			a.collision_layer = 0
			a.position.x = sign(a.position.x) * 7.24
			a.position.y = .12
			a.home = a.position
		if i in [2, 7, 9]:
			a.groove = .65
	for i in 9:
		var pos = [
			[-2.9, -8.5],
			[-1.8, -8.22],
			[-1.23, -10.2],
			[1.6, -9.8],
			[2.48, -8.5],
			[.2, -10.7],
			[.12, -12.92],
			[1.6, -7.6],
			[-1.55, -7.48]
		][i]
		var a = guest(
			["pf", "m07", "f12", "m01", "f08", "f02", "m08", "f01", "pm"][i],
			["Izzy", "Matt", "Sarah", "Ben", "Kat", "Nina", "DJ", "Amy", "Jack"][i],
			pos[0],
			pos[1],
			-95 + i * 68 if i != 6 else 180,
			randf_range(.93, 1.05),
			false,
			Color("d99fa1")
		)
		a.groove = randf_range(.6, 1.)
	for i in 2:
		var a = guest(["f02", "pm"][i], ["Ana", "Sam"][i], -2. + i * 4., .5, 0, 1., i == 1)
		walkers.append(a)
		a.walk_to = Vector3(a.position.x, 0, -4.)
	hud.game = self
	add_child(hud)
	follow(1.)
	get_tree().auto_accept_quit = false


func direction():
	var x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var z = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	return Vector3(x, 0, z).normalized()


func speak(who, words, seconds = 3.):
	speaker = who
	line = words
	remaining = seconds


func tip(words, duration = 3.):
	toast = words
	toast_time = duration


func distance(a):
	return hero.position.distance_to(a.position)


func find_prompt():
	near = ""
	var closest = 2.16
	for a in [nell, bea, grant, kit, ray]:
		if distance(a) < closest:
			near = a.nickname
			closest = distance(a)
	if (
		hero.position.distance_to(BAR) < 1.75
		or (hero.position.z < -3.15 and hero.position.x > 3.1 and hero.position.x < 6.8)
	):
		near = "bar"
	if hero.position.z < -7.1:
		near = "floor"
	if near == "":
		for p in props.tables:
			if p.distance_to(hero.position) < 1.74:
				near = "table"


func face(a, p, dt):
	var v = p - a.position
	if v.length_squared() > .01:
		a.rotation.y = lerp_angle(a.rotation.y, atan2(-v.x, -v.z), minf(1., 8. * dt))


func interact():
	if near in ["bar", "table"]:
		if sip > 0:
			return
		if hero.cup.visible:
			take_sip()
		else:
			hero.cup.visible = true
			sound.play("tick")
			tip("Beer in hand    ·    B   Sip      Q   Throw")
	elif near in ["Nell", "Bea"]:
		focus = nell if near == "Nell" else bea
		if bond == 0 and last_win:
			bond = 1
			speak(
				"Bea",
				"Grant’s buying you breakfast? His dad’s going to put a plaque on the table.",
				4.
			)
		elif bond == 0 and record[1] > 0:
			bond = 1
			speak("Nell", "I saw you get dropped. Please tell me you got his number first.", 4.)
		elif bond == 0:
			bond = 1
			speak("Nell", "You’ve been counting the exits. Bored or expecting trouble?", 4.)
		elif bond == 1:
			bond = 2
			speak(
				"You",
				(
					"I was hoping to get yours."
					if record[0] + record[1] > 0
					else "Neither. Checking how far I’d have to walk to get you out of here."
				),
				4.
			)
		elif bond == 2:
			bond = 3
			speak("Bea", "That was awful. She’s going to make you dance for it.", 4.)
			moving_group = true
			nell.walk_to = Vector3(-.69, 0, -8.96)
			bea.walk_to = Vector3(.82, 0, -9.21)
			focus = null
		else:
			speak("Nell", "You coming? The music’s better through the arch.")
	elif near == "floor":
		dance()
	elif near in ["Grant", "Kit"]:
		focus = grant
		if record[0] + record[1] > 0:
			speak(
				"Grant",
				(
					"Okay, double or nothing?"
					if last_win
					else "You’ve got guts, I’ll give you that. Again?"
				),
				3.4
			)
		else:
			speak("Grant", "First one on the floor buys breakfast. You in?", 3.4)
		tip("F   Take Grant on     ·     T   Take on both", 4.)
	elif near == "Ray":
		focus = ray
		if hero.cup.visible and not toast_ray:
			toast_ray = true
			ray.cup.visible = true
			sip = 1.45
			speak(
				"Ray",
				"To the only guy on the Street I’d trust with my real résumé. I’ll get the next round.",
				5.
			)
			tip("Ray’s got your back   ·   Second wind in your next fight", 5.)
		elif bond == 4:
			speak(
				"Ray", "You got Nell’s number? Well, fuck me. I’ll set an alarm for breakfast.", 4.
			)
		else:
			speak(
				"Ray",
				"When Grant loads up that right hand, tap guard. Then hit the bastard back.",
				5.
			)
	else:
		tip("Fireplace   ·   Nell & Bea      Bar   ·   Grant      Arch   ·   Music")


func dance():
	dancing = not dancing
	if dancing:
		if hero.cup.visible:
			drop()
		focus = null
		sound.play("tick")
		if bond >= 3 and hero.position.z < -7.:
			speak("Nell", "Oh, shit. You can actually dance.")
			slow_dance = true
			face(hero, nell.position, 1.)
	else:
		slow_dance = false


func take_sip():
	if hero.cup.visible and sip <= 0:
		sip = 1.45
		drinks = mini(drinks + 1, 4)
		tip(
			[
				"",
				"One beer   ·   Heavier punches, slower recovery",
				"Two beers   ·   Guard timing tightens",
				"Three beers   ·   Watch your footing",
				"Water next. Seriously."
			][drinks]
		)
	else:
		tip("Pick up a cup at the bar or a high table.")


func drop():
	if hero.cup.visible:
		props.bottle(hero.position - hero.basis.z * .49 + Vector3.UP * .91)
	hero.cup.visible = false
	hero.drink = 0.
	sip = 0.


func _input(e):
	if e is InputEventKey and e.pressed and e.keycode in [KEY_F1, KEY_0]:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://lab/main.tscn")
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not paused:
		yaw -= e.screen_relative.x * .003
		pitch = clampf(pitch - e.screen_relative.y * .0028, -.64, .35)
	if e is InputEventMouseButton and e.pressed and not paused:
		if phase == "fight":
			if e.button_index == MOUSE_BUTTON_LEFT:
				fight.command("jab")
			if e.button_index == MOUSE_BUTTON_RIGHT:
				fight.command("cross")
		elif e.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = (
				Input.MOUSE_MODE_VISIBLE
				if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
				else Input.MOUSE_MODE_CAPTURED
			)
	if e is InputEventMouseButton and e.pressed and not sound.playing:
		sound.play("tick")
	if not e is InputEventKey or e.echo or not e.pressed:
		return
	var k = e.keycode
	if not sound.playing:
		sound.play("tick")
	if k == KEY_M:
		sound.toggle()
	if k == KEY_H:
		hide = not hide
	if k == KEY_F3:
		show_fps = not show_fps
	if k in [KEY_P, KEY_ESCAPE]:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			paused = not paused
			get_tree().paused = paused
			hud.queue_redraw()
		return
	if paused:
		if k == KEY_R:
			get_tree().paused = false
			get_tree().reload_current_scene()
		return
	if phase == "fight":
		match k:
			KEY_U:
				fight.command("hook")
			KEY_I:
				fight.command("body")
			KEY_J:
				fight.command("jab")
			KEY_K:
				fight.command("cross")
			KEY_E:
				fight.command("push")
			KEY_SPACE:
				fight.command("slip")
			KEY_Q:
				fight.command("swap")
			KEY_R:
				start_fight(two)
			KEY_T:
				start_fight(not two)
		return
	if phase == "gather":
		if k == KEY_R:
			cancel_match()
		return
	if phase != "party":
		return
	match k:
		KEY_F:
			start_fight(false)
		KEY_T:
			start_fight(true)
		KEY_C:
			yaw = 0.
			pitch = -.125
			focus = null
		KEY_V:
			first = not first
			focus = null
		KEY_E:
			interact()
		KEY_G:
			dance()
		KEY_B:
			take_sip()
		KEY_X:
			focus = null
			dancing = false
		KEY_Q:
			if hero.cup.visible:
				var dir = Vector3.FORWARD.rotated(Vector3.UP, yaw)
				face(hero, hero.position + dir, 1.)
				hero.cup.visible = false
				props.toss(hero, dir)
				sip = 0.
				hero.drink = 0.
			else:
				tip("Grab a cup at the bar first.")
		KEY_SPACE:
			if hero.position.y <= .025:
				hero.velocity.y = 4.32
		KEY_1, KEY_2, KEY_3:
			bookmark(k - KEY_1)


func bookmark(i):
	hero.velocity = Vector3.ZERO
	hero.position = [START, Vector3(-4.25, 0, -2.22), Vector3(0, 0, -7.84)][i]
	yaw = 0.
	pitch = -.125
	first = false
	focus = nell if i == 1 and not moving_group else null
	if focus:
		remaining = 4.
		speaker = ""
		line = ""
	face(hero, hero.position + Vector3.FORWARD, 1.)
	follow(1.)


func _physics_process(dt):
	if paused:
		return
	clock += dt
	remaining -= dt
	toast_time -= dt

	room.pulse(clock)
	beat = fposmod(clock * 2., 1.)
	sound.fade(-8. if hero.position.z < -6.6 else (-15. if phase == "party" else -11.), dt)
	if phase == "party":
		if provoked:
			provoked = false
			start_fight(false)
			speak("Grant", "Did you just throw a fucking beer at me?", 2.2)
			return
		walk(dt)
		find_prompt()
		follow(dt)
	elif phase == "gather":
		lead_in += dt
		var ready = true
		for a in [hero, grant, kit] if two else [hero, grant]:
			var d = a.walk_to - a.position
			if d.length() > .16:
				ready = false
				var dest = a.walk_to if a.position.z > -6. else Vector3(0., 0, -5.5)
				if a.position.z < -7. and abs(a.position.x) > 1.4:
					dest = Vector3(0, 0, -8.)
				move_guest(a, dest, dt, 3.9)
			a.animate(clock, dt, a.velocity.length())
		if ready or lead_in > 4.:
			engage()
		if phase == "gather":
			ring_cam(dt)
	elif phase == "fight":
		if toast_ray and fight.player.hp > 0 and fight.player.hp < 48 and fight.outcome == "":
			toast_ray = false
			fight.player.hp = mini(fight.player.hp + 18, 100)
			fight.player.energy = 100
			fight.notice("RAY   /   Second wind")
			sound.play("cash")
		fight.tick(dt, direction(), Input.is_key_pressed(KEY_L) or Input.is_key_pressed(KEY_SHIFT))
		ring_cam(dt)
		if fight.outcome != "":
			for f in fight.combatants:
				if f.actor.ragdoll.live:
					f.actor.ragdoll.influence = smoothstep(.0, .57, fight.finish_time)
			if fight.finish_time <= 0:
				finish()
	for a in guests:
		if a == hero or (phase != "party" and (a == grant or (a == kit and two))):
			continue
		var onfloor = a in [nell, bea] and moving_group
		var active = phase != "party" and a.position.z > -6.
		var spot = a.home
		if active:
			if a.home.length() < 5.85 and not a.sitting and not a in [nell, bea]:
				spot = Vector3(5.35 * signf(a.home.x), 0, clampf(a.home.z, -2.95, 1.65))
				if absf(a.home.x) < 1.8:
					spot = Vector3(a.home.x, 0, -4.35)
			a.cheer = true
		elif a in walkers:
			if a.position.distance_to(a.walk_to) < .28 or a.get_meta("stuck", 0.) > 1.:
				a.walk_to = Vector3(
					sign(a.home.x) * randf_range(1.18, 2.44), 0, 4. if a.position.z < 0 else -4.2
				)
				a.set_meta("stuck", 0.)
			spot = a.walk_to
		elif onfloor:
			a.collision_mask = 1 if a.position.z > -7.42 else 3
			spot = a.walk_to
			if a.position.z > -6.35:
				spot = Vector3(-.39 if a == nell else .48, 0, -6.64)
			if a.position.z < -7.5:
				a.groove = .9
		if not a.sitting and spot.distance_to(a.position) > .24:
			move_guest(a, spot, dt, 3.1 if active else 1.35)
		else:
			a.velocity = Vector3.ZERO
			if active:
				face(a, Vector3.ZERO, dt)
			elif onfloor:
				face(a, hero.position if distance(a) < 2.6 else ARCH, dt)
			elif a in [nell, bea, grant, kit, ray]:
				if distance(a) < 2.6:
					face(a, hero.position, dt)
				else:
					a.rotation.y = lerp_angle(a.rotation.y, a.base_yaw, dt * 2.)
		a.talking = (
			(speaker == a.nickname and remaining > 0.)
			or (not active and sin(clock * 1.1 + a.phase) > .72)
		)
		if a == ray and sip > 0 and toast_ray:
			a.drink = hero.drink
		elif a.cup.visible:
			a.drink = smoothstep(.94, .995, sin(clock * .59 + a.phase + 1.42))
		a.animate(clock, dt, a.velocity.length())
	hud.queue_redraw()


func move_guest(a, spot, dt, speed):
	var d = spot - a.position
	d.y = 0.
	face(a, spot, dt)
	a.velocity = d.normalized() * minf(speed, d.length() * 6.)
	a.move_and_slide()
	a.position.y = 0.
	if a.get_position_delta().length() < .007:
		a.set_meta("stuck", a.get_meta("stuck", 0.) + dt)
	else:
		a.set_meta("stuck", 0.)


func walk(dt):
	yaw += Input.get_axis("ui_right", "ui_left") * dt * 2.32
	pitch = clampf(pitch + Input.get_axis("ui_down", "ui_up") * dt * 1.48, -.64, .32)
	var d = direction().rotated(Vector3.UP, yaw)

	if d.length() > .1:
		focus = null
		dancing = false
		slow_dance = false
		face(hero, hero.position + d, dt * 2.)
	elif first:
		face(hero, hero.position + Vector3.FORWARD.rotated(Vector3.UP, yaw), dt * 2)
	if focus != null and (remaining <= 0 or distance(focus) > 2.75):
		focus = null
	if focus != null:
		face(hero, focus.position, dt)
	var v = d * (4.62 if Input.is_key_pressed(KEY_SHIFT) else 1.77)
	var vertical = hero.velocity.y
	hero.velocity.y = 0.
	hero.velocity = hero.velocity.move_toward(v, dt * 13.)
	hero.velocity.y = vertical - dt * 12.8 if hero.position.y > .001 or vertical > 0. else 0.
	hero.move_and_slide()
	if hero.position.y <= .002:
		hero.position.y = 0.
		if hero.velocity.y < 0:
			hero.velocity.y = 0.
	for i in hero.get_slide_collision_count():
		var c = hero.get_slide_collision(i)
		if c.get_collider() is RigidBody3D:
			c.get_collider().apply_central_impulse(-c.get_normal() * .18)
	step -= dt
	if d.length() > .2 and step <= 0 and hero.position.y < .02:
		sound.play("step")
		step = .27 if v.length() > 3. else .41
	sip = maxf(0, sip - dt)
	hero.drink = sin(PI * sip / 1.45)
	hero.talking = remaining > 0 and speaker == "You"
	hero.groove = move_toward(hero.groove, 1. if dancing else 0., dt * 4.)
	hero.animate(clock, dt, Vector2(hero.velocity.x, hero.velocity.z).length())
	if hero.position.y > .02:
		hero.rotate_joint(2, Vector3.RIGHT, .14)
	if dancing and slow_dance and distance(nell) < 2.8:
		dance_seconds += dt
		if dance_seconds > 3. and bond == 3:
			bond = 4
			speak(
				"Nell",
				"I’m putting my number in your phone. Breakfast. Bring the friend who got you in.",
				5.
			)
			sound.play("cash")
			tip("Nell   ·   New contact")


func follow(dt):
	for a in guests:
		a.rig.visible = true
	var b = Basis.from_euler(Vector3(pitch, yaw, sin(clock * 2.24) * drinks * .007))
	var pivot = hero.position + Vector3.UP * 1.48
	var dest = pivot + b.z * 2.72 + b.x * .53
	var fov = 62. if hero.velocity.length() > 2.2 else 53.
	if first:
		dest = pivot + Vector3.UP * .16 - b.z * .19
		hero.rig.visible = false
		fov = 70.
	if focus != null and distance(focus) < 2.65:
		var eye = focus.position + Vector3.UP * 1.49
		if focus in [nell, bea]:
			eye = (nell.position + bea.position) * .5 + Vector3.UP * 1.5
		var front = Vector3(eye.x - pivot.x, 0, eye.z - pivot.z).normalized()
		if front.length() < .1:
			front = Vector3.FORWARD
		dest = eye - front * 1.84 + front.cross(Vector3.UP) * .41 + Vector3.UP * .11
		b = Basis.looking_at(eye - dest)
		fov = 39.
		hero.rig.visible = hero.position.distance_to(Vector3(dest.x, 0, dest.z)) > .9
	elif not first:
		var query = PhysicsRayQueryParameters3D.create(pivot, dest, 1)
		var result = get_world_3d().direct_space_state.intersect_ray(query)
		if result:
			dest = result.position + pivot.direction_to(result.position) * -.22
		if dest.distance_to(pivot) < .95:
			hero.rig.visible = false
	cam.position = cam.position.lerp(dest, clampf(dt * (7.5 if focus else 16.), 0, 1))
	if cam.position.distance_to(pivot) < .82:
		hero.rig.visible = false
	cam.basis = cam.basis.slerp(b, minf(1., dt * 15.))
	cam.fov = lerpf(cam.fov, fov, minf(dt * 8., 1.))
	for a in guests:
		if a != hero and cam.position.distance_to(a.position + Vector3.UP * 1.45) < .66:
			a.rig.visible = false


func start_fight(pair):
	for a in guests:
		a.rig.visible = true
		if a.ragdoll:
			a.ragdoll.recover()
		a.rig.rotation.x = 0.
		a.rig.position.y = 0.
		if not a.sitting:
			a.collision_layer = 2
	phase = "gather"
	lead_in = 0.
	two = pair
	fight = null
	first = false
	focus = null
	dancing = false
	slow_dance = false
	remaining = 0.
	toast_time = 0.
	hero.position.y = 0
	for a in [hero, grant, kit] if two else [hero, grant]:
		if a.cup.visible:
			props.bottle(a.position + Vector3(.5, 1., 0))
		a.cup.visible = false
		a.drink = 0.
		a.cheer = false
		a.collision_layer = 0
	sip = 0.
	hero.walk_to = Vector3(-1.18, 0, .1)
	grant.walk_to = Vector3(1.12, 0, 0)
	kit.walk_to = Vector3(2.14, 0, -1.47)
	speak(
		"Grant", "Clear the rug! Both of us? You sure?" if pair else "You lot, clear the rug!", 1.65
	)


func engage():
	phase = "fight"
	for a in [hero, grant, kit] if two else [hero, grant]:
		a.collision_layer = 2
		a.velocity = Vector3.ZERO
	fight = Bout.new(hero, [grant, kit] if two else [grant], sound, drinks > 0)
	remaining = 0.


func ring_cam(dt):
	var centre = Vector3(0, 1.02, 0)
	var size = 3.
	var align = 0.
	if fight != null:
		var lo = hero.position
		if hero.ragdoll.live:
			lo = hero.ragdoll.bones[4].global_position * Vector3(1, 0, 1)
		var hi = lo
		for r in fight.rivals:
			if r.hp > 0 or fight.outcome != "":
				var at = r.actor.position
				if r.actor.ragdoll.live:
					at = r.actor.ragdoll.bones[4].global_position * Vector3(1, 0, 1)
				lo = lo.min(at)
				hi = hi.max(at)
		centre += (lo + hi) * .5
		if fight.outcome != "":
			centre.y = .83
		size = hi.distance_to(lo)
		align = smoothstep(.52, 1., absf(hero.position.direction_to(fight.target.actor.position).z))
	var at = centre + Vector3(-.24, 1.05 + align * 1.66, 3.29 + size * .53)
	at.z = minf(at.z, 6.26)
	cam.position = cam.position.lerp(at, minf(1., dt * 6.3))
	cam.look_at(centre)
	cam.fov = lerpf(cam.fov, 48., minf(dt * 6., 1.))
	if fight != null:
		cam.position += Vector3(sin(clock * 106.), cos(clock * 67.), 0.) * fight.shake * .36
	for a in guests:
		a.rig.visible = cam.position.distance_to(a.position + Vector3.UP * 1.4) > .99


func finish():
	last_win = fight.outcome == "win"
	record[0 if last_win else 1] += 1
	var hits = fight.player.landed
	var counters = fight.player.counter
	cancel_match()
	speak(
		"Grant",
		"Holy shit. Breakfast’s on me." if last_win else "Get up. I’m not carrying you home.",
		3.
	)
	tip(
		(
			"%s    ·    %d hits    ·    %d counters    ·    F  Rematch"
			% ["Won" if last_win else "Lost", hits, counters]
		),
		5.
	)


func cancel_match():
	phase = "party"
	fight = null
	yaw = 0.
	pitch = -.125
	for a in guests:
		a.cheer = false
		a.rig.visible = true
		if a.ragdoll:
			a.ragdoll.recover()
		a.rig.rotation.x = 0
		a.rig.position.y = 0
		a.velocity = Vector3.ZERO
		if not a.sitting:
			a.collision_layer = 2
		if a != hero:
			a.cup.visible = a.get_meta("cup")
	follow(1.)


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		for p in sound.players.values():
			p.stop()
		get_tree().quit()
