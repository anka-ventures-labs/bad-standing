extends RefCounted


## A bout owns its participants and timing. The venue supplies actors, sound and camera.
class Fighter:
	var actor
	var hp = 100
	var max_hp = 100
	var energy = 100.
	var move = "idle"
	var time = 0.
	var duration = 1.
	var hand = false
	var last_fist = Vector3.ZERO
	var connected = false
	var repeat = {}
	var opponent
	var last_contact = Vector3.ZERO
	var facing = Vector3.RIGHT
	var motion = Vector3.ZERO
	var guard = false
	var guard_age = 0.
	var regen_wait = 0.
	var bonus = 0.
	var brain = .9
	var next = 0
	var counter = 0
	var landed = 0
	var step = Vector3.ZERO
	var tag = ""
	var tag_time = 0.

	func _init(body, at, mhealth):
		actor = body
		actor.position = at
		actor.visible = true
		hp = mhealth
		max_hp = hp
		facing = Vector3.RIGHT if body.nickname == "You" else Vector3.LEFT
		actor.rotation.y = atan2(-facing.x, -facing.z)

	func begin(which, seconds):
		move = which
		time = 0.
		duration = seconds
		guard = false
		guard_age = 0.

	func pop(word):
		tag = word
		tag_time = .64

	func anim(t, dt):
		actor.boxing(t, dt, step.length(), move, minf(time / duration, 1.), hand, guard)


var spar = true
var contact_log = []
# Cue drives audio and UI. Only probe() can award a hit.
static var attacks = JSON.parse_string(FileAccess.get_file_as_string("res://motion/moves.json"))
var player
var rivals = []
var target
var sound
var elapsed = 0.
var freeze = 0.
var shake = 0.
var hurt = 0.
var outcome = ""
var finish_time = 0.
var queue = ""
var queue_time = 0.
var flash = 0.
var impact = Vector3.ZERO
var label = ""
var slow = 0.
var drank = false
var combatants = []
var selected_timer = 0.


func _init(lead, opponents, audio, tipsy):
	sound = audio
	drank = tipsy
	player = Fighter.new(lead, Vector3(-1.18, 0, .1), 100)
	combatants.append(player)
	for i in opponents.size():
		var rival = Fighter.new(
			opponents[i], Vector3(1.12 + i * 1.02, 0, -i * 1.47), 90 if i == 0 else 54
		)
		rival.brain = .83 + i * 1.42
		rivals.append(rival)
		combatants.append(rival)
	target = rivals[0]
	for a in combatants:
		a.anim(0, 0)


func command(what):
	if outcome != "":
		return
	if what == "swap":
		for a in rivals:
			if a != target and a.hp > 0:
				target = a
				selected_timer = 2.
				return
	else:
		queue = what
		queue_time = .19


func space_to(a, b):
	return a.actor.position.distance_to(b.actor.position)


func notice(line):
	label = line
	slow = .77


func attack(a, which):
	var data = attacks[which]
	if a.energy < data.stamina and a == player:
		a.pop("Winded")
		return
	a.energy -= data.stamina
	a.regen_wait = .63
	a.begin(which, data.duration if a == player else data.duration * 1.55 + .14)
	a.connected = false
	a.opponent = weakref(target if a == player else player)
	a.actor.strike_key = ""
	if not data.takes.is_empty():
		var choices = data.takes
		var index = a.repeat.get(which, 0)
		a.actor.strike_key = choices[index % choices.size()]
		a.repeat[which] = index + 1
		a.hand = a.actor.bank.clips[a.actor.strike_key].side == "r"
	a.last_fist = fist(a)
	a.motion = a.facing * (1.8 if which == "jab" else 2.24)
	if a == player:
		sound.play("swish")


func fist(a):
	if a.move == "push":
		return (a.actor.landmark(45) + a.actor.landmark(64)) * .5
	var hand = 57 if a.hand else 38
	return a.actor.landmark(hand + 7)


# Sweep the actual knuckles across the head and torso, including low frame rates.
func probe(a):
	if a.connected or not a.move in attacks:
		return
	var b = a.opponent.get_ref()
	if not b or b.hp <= 0:
		return
	var end = fist(a)
	var start = a.last_fist
	a.last_fist = end
	var u = a.time / a.duration
	if u < .26 or u > .69 or space_to(a, b) > attacks[a.move].reach:
		return
	for bone in [6, 5, 4, 3, 2]:
		var centre = b.actor.landmark(bone)
		var p = (
			Geometry3D.get_closest_point_to_segment(centre, start, end)
			if start.distance_squared_to(end) > .00000001
			else end
		)
		var radius = .205 if bone in [6, 5] else .244
		if p.distance_to(centre) > radius:
			continue
		a.connected = true
		a.last_contact = p
		contact_log.append([a.move, bone, p.distance_to(centre), u])
		if contact_log.size() > 40:
			contact_log.pop_front()
		connect_hit(a, b)
		return


func connect_hit(a, b):
	var data = attacks[a.move]
	if (
		space_to(a, b) > data.reach
		or a.facing.dot(a.actor.position.direction_to(b.actor.position)) < .28
	):
		return
	var dir = a.actor.position.direction_to(b.actor.position)
	if b.move == "slip" and b.time < .34:
		if b == player:
			b.bonus = .73
			notice("SLIP   /   Counter now")
		return
	if b.guard and b.guard_age <= (.135 if drank else .21) and a.move != "push":
		a.begin("stun", .72)
		a.motion = -dir * 2.5
		sound.play("block")
		freeze = .06
		b.bonus = .79
		if b == player:
			notice("PARRY   /   Counter now")
		return
	var damage = int(data.damage)
	var power = a.move in ["cross", "hook"]
	var pushing = a.move == "push"
	var blocked = b.guard and not pushing and b.energy > 12. and a.move != "body"
	if blocked:
		b.energy -= 18.
		b.regen_wait = .47
		damage = 2 if power else 0
		sound.play("block")
		b.pop("Guard")
	elif pushing:
		b.begin("stun", .8)
		b.pop("Off balance")
		sound.play("body")
	else:
		var counter = a.bonus > 0
		if counter:
			damage += 12
			a.counter += 1
			a.bonus = 0.
			notice("COUNTER   +12")
		if a != player:
			damage = 19 if power else 10
			hurt = .24
		elif drank:
			damage += 2
		b.begin("stun", .39 if power or counter else .22)
		b.pop("−" + str(damage))
		a.landed += 1
		sound.play("heavy" if power else "body")
	impact = a.last_contact
	flash = .115
	b.hp = maxi(0, b.hp - damage)
	b.motion = dir * (2. if blocked else (10. if pushing else (4.6 if power else 1.93)))
	shake = .036 if blocked else (.14 if power else .075)
	freeze = .029 if blocked else (.088 if power else .052)
	b.brain = .23 if power else .1
	if b.hp == 0:
		b.begin("down", .44)
		b.actor.ragdoll.launch(dir)
		b.actor.collision_layer = 0
		b.pop("Down")
		b.motion = dir * 3.9
		freeze = .135
		sound.play("heavy")
		if b == player:
			outcome = "loss"
		elif not rivals.any(func(f): return f.hp > 0):
			outcome = "win"
		else:
			target = rivals.filter(func(f): return f.hp > 0)[0]
		if outcome != "":
			finish_time = 1.85


func cue(a):
	if not a.move in attacks or a.connected:
		return ""
	var gap = a.duration * attacks[a.move].cue - a.time
	if gap < -.06:
		return ""
	if a.move == "push":
		return "SLIP"
	return "PARRY" if gap < (.105 if drank else .17) else a.move.to_upper()


func update_fighter(a, dt):
	a.time += dt
	a.tag_time -= dt
	a.regen_wait -= dt
	a.bonus -= dt
	if a.regen_wait < 0. and a.move == "idle":
		a.energy = minf(100., a.energy + dt * (14 if a.guard else (26 if drank else 36)))
	if a.move in attacks:
		var mark = a.duration * attacks[a.move].cue
		if a.time >= mark and a.time - dt < mark:
			if a != player:
				sound.play("swish")

	if a.move not in ["idle", "down"] and a.time >= a.duration:
		a.begin("idle", 1.)
	a.motion = a.motion.move_toward(Vector3.ZERO, dt * (12 if a.move != "slip" else 20))
	a.step = Vector3.ZERO


func steer(a, towards):
	var d = a.actor.position.direction_to(towards.actor.position)
	if d.length_squared() > .1 and a.move == "idle":
		a.facing = d
		a.actor.rotation.y = atan2(-d.x, -d.z)


func enemy_turn(a, dt):
	if not spar or a.move != "idle":
		return
	steer(a, player)
	var d = space_to(a, player)
	var other = rivals.any(func(r): return r != a and r.move in attacks)
	a.brain -= dt
	if d > .93:
		a.step = a.facing * minf((d - .87) * 6., 2.32)
	elif other:
		a.step = a.facing.cross(Vector3.UP) * .65
	elif a.brain <= 0:
		var pattern = ["cross", "jab", "body", "hook", "push", "cross"]
		attack(a, pattern[a.next % pattern.size()])
		a.next += 1
		a.brain = .52 if a.next % 3 else .86
	elif a.next % 3 == 2 and a.brain > .14:
		a.guard = true
		a.guard_age = .5
	else:
		a.guard = false


func tick(dt, dir: Vector3, blocking: bool):
	var remaining = minf(dt, .125)
	while remaining > .000001:
		var step = minf(remaining, 1. / 90.)
		step_fight(step, dir, blocking)
		remaining -= step


func step_fight(dt, dir, blocking):
	freeze -= dt
	if freeze > 0:
		return
	elapsed += dt
	slow -= dt
	flash -= dt
	shake = move_toward(shake, 0., dt * .94)
	hurt -= dt
	queue_time -= dt
	selected_timer -= dt
	if outcome != "":
		finish_time -= dt
		for a in combatants:
			if a.hp <= 0:
				a.time += dt
			a.anim(elapsed, dt)
		return
	for a in combatants:
		update_fighter(a, dt)
		if outcome != "":
			return
	var p = player
	if p.move == "idle":
		if selected_timer < 0.:
			for a in rivals:
				if a.hp > 0 and space_to(a, p) < space_to(target, p) - .32:
					target = a
		steer(p, target)
		p.guard = blocking and p.energy > 5.
		p.guard_age = p.guard_age + dt if p.guard else 0.
		p.step = dir * (1.5 if p.guard else 3.45)
		if queue_time > 0 and queue != "":
			if queue == "slip" and p.energy >= 15:
				p.energy -= 15
				p.regen_wait = .58
				p.begin("slip", .395)
				p.motion = (dir if dir.length() > .3 else -p.facing) * 6.
				p.hand = not p.hand
				sound.play("swish")
			elif queue in attacks:
				attack(p, queue)
			queue = ""
	for a in rivals:
		enemy_turn(a, dt)
	for a in combatants:
		if a.hp > 0:
			a.actor.velocity = a.motion + a.step
			a.actor.move_and_collide(a.actor.velocity * dt, false, .0002)
			for b in combatants:
				if b == a or b.hp <= 0:
					continue
				var gap = space_to(a, b)
				if gap < .78:
					a.actor.position += (
						b.actor.position.direction_to(a.actor.position) * (.78 - gap) * .6
					)
			a.actor.position = a.actor.position.clamp(Vector3(-4, 0, -2.2), Vector3(4, 0, 2.25))
		a.anim(elapsed, dt)
	for a in combatants:
		if a.hp > 0 and outcome == "":
			probe(a)
