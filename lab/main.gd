extends Node3D
const Actor = preload("res://thursday/actor.gd")
const Bout = preload("res://thursday/bout.gd")
const Bank = preload("res://motion/bank.gd")
const cast_ids = ["m08", "pm", "pf", "m01", "f03", "f05", "m05", "f01", "m07", "f02", "f08", "f12"]
const groups = [
	"Props",
	"Party",
	"Conversation",
	"Idle",
	"Movement",
	"Seat",
	"Action",
	"Boxing",
	"Jabs",
	"Crosses",
	"Hooks",
	"Body shots"
]
const rate = [1., .5, .25, 1.5]
var stage = preload("res://lab/stage.gd").new()
var hud = preload("res://lab/ui.gd").new()
var cam = Camera3D.new()
var lead
var partner
var catalog = []
var clip = ""
var index = 0
var tab = 0
var selected = 0
var timer = 0.
var paused = false
var speed = 0
var natural = true
var before = [0., 0.]
var framing = 0
var yaw = -.29
var pitch = .1
var zoom = 1.
var scrubbing = false
var fight
var spar = false
var zones = false
var held = false
var last = []
var dissolve = 0.
var audio = {}
var phone = Node3D.new()
var quiet = false
var elapsed = 0.


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	stage.setup()
	add_child(stage)
	add_child(cam)
	cam.near = .025
	var mesh = preload("res://scripts/geometry.gd").new()
	mesh.box(Vector3.ZERO, Vector3(.072, .139, .011), Color("171a1f"))
	mesh.box(Vector3(0, 0, -.006), Vector3(.063, .125, .002), Color("b3e2dd"))
	mesh.finish(phone, "Handset")
	for k in ["heavy", "swish", "block", "body"]:
		var p = AudioStreamPlayer.new()
		add_child(p)
		p.stream = load("res://thursday/" + k + ".wav")
		p.volume_db = -5
		audio[k] = p
	hud.game = self
	add_child(hud)
	change_actor(0)
	choose("m_drink_drinking")
	timer = 3.5
	if OS.has_feature("web"):
		var mode = str(JavaScriptBridge.eval("location.search"))
		if "combat" in mode:
			start(true)
		elif "ivy" in mode:
			action.call_deferred("ivy")
	elif "--combat" in OS.get_cmdline_user_args():
		start(true)
	_process(0.)


func play(key):
	if not quiet and audio.has(key):
		audio[key].play()


func spawn(id, n):
	var a = Actor.new()
	add_child(a)
	a.setup(id, n, Vector3.ZERO, PI, 1.)
	return a


func change_actor(delta):
	if lead:
		lead.rig.remove_child(phone)
		lead.free()
	selected = posmod(selected + delta, cast_ids.size())
	lead = spawn(cast_ids[selected], "You")
	lead.rig.add_child(phone)
	last = []
	var wanted = lead.code + clip.substr(2) if clip.length() > 2 and clip[1] == "_" else clip
	fill()
	choose(wanted)


func fill():
	catalog.clear()
	for k in Bank.clips:
		var m = Bank.clips[k]
		if m.actor != "all" and m.actor != lead.code[0]:
			continue
		if tab >= 8:
			if m.get("style", "") == ["jab", "cross", "hook", "body"][tab - 8]:
				catalog.append(k)
		elif groups[tab] == m.group and not m.has("style"):
			catalog.append(k)
	catalog.sort()


func choose(k):
	if not catalog.has(k):
		k = catalog[0]
	index = catalog.find(k)
	if not clip.is_empty() and last.size() > 0:
		last = lead.bank.snapshot()
		dissolve = 1.
	clip = k
	timer = 0.


func start(play_live):
	if partner:
		partner.free()
		partner = null
	fight = null
	last = []
	dissolve = 0.
	paused = false
	held = false
	speed = 0
	zoom = 1.
	pitch = .1
	yaw = -.29
	lead.ragdoll.recover()
	lead.collision_layer = 2
	lead.velocity = Vector3.ZERO
	lead.position = Vector3.ZERO
	lead.rotation.y = PI
	lead.cup.visible = false
	phone.visible = false
	if play_live:
		partner = spawn("m01" if selected != 3 else "m08", "Grant")
		fight = Bout.new(lead, [partner], self, false)
		fight.spar = spar
		lead.position = Vector3(-.5, 0, 0)
		partner.position = Vector3(.5, 0, 0)
		yaw = .12
		pitch = .19
		elapsed = 0.


func preview(dt):
	var m = Bank.clips[clip]
	if not paused:
		timer = fposmod(timer + dt * rate[speed], m.duration)
	var b = lead.bank
	b.reset()
	b.apply(clip, timer / m.duration)
	before = [b.angle(b.sides[0]), b.angle(b.sides[1])]
	if natural:
		var relax = .45 if m.group in ["Idle", "Movement", "Seat"] else 0.
		b.ease_hands(15. if m.group == "Boxing" else 30., relax)
	if dissolve > 0:
		dissolve = maxf(0., dissolve - dt * 5.)
		b.mix_from(last, smoothstep(0., 1., dissolve))
	if last.is_empty():
		last = b.snapshot()
	stage.chair.visible = m.group == "Seat"
	if stage.chair.visible:
		var p = b.point(0)
		stage.chair.position = Vector3(p.x, p.y - .578, p.z)
	lead.cup.visible = "drink_" in clip
	if lead.cup.visible:
		lead.seat_cup()
	phone.visible = "cell_phone" in clip or "take_picture" in clip
	if phone.visible:
		var hand = 57
		if b.point(38).y > b.point(57).y + .09:
			hand = 38
		var center = b.point(hand + 7)
		if "textmessage" in clip or "picture" in clip:
			center = (b.point(64) + b.point(45)) * .5
		phone.position = center + Vector3(0, .023, .025)
		phone.rotation = Vector3(
			-.55 if "textmessage" in clip else 0.,
			1.45 if "talk" in clip or "listen" in clip else 0.,
			0.
		)
	var focus = Vector3(0, .85, 0)
	var distance = 3.66
	if framing == 1:
		focus = b.point(4)
		distance = 1.98
	elif framing >= 2:
		var h = 57 if framing == 2 else 38
		focus = (b.point(h) + b.point(h + 7)) * .5
		distance = .78
	elif m.group == "Seat":
		focus.y = .76
	camera(focus, distance)


func camera(p, d):
	cam.fov = 44
	var v = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	cam.position = p + v * d * zoom
	if fight:
		cam.position.x = clampf(cam.position.x, -5.54, 5.54)
		cam.position.z = clampf(cam.position.z, -4.57, 4.57)
	else:
		var xz = Vector2(cam.position.x, cam.position.z).limit_length(3.83)
		cam.position.x = xz.x
		cam.position.z = xz.y
	cam.position.y = maxf(.16, cam.position.y)
	cam.look_at(p)


func _process(dt):
	stage.studio.visible = fight == null
	stage.gym.visible = fight != null
	if not fight:
		preview(dt)
	else:
		stage.chair.visible = false
		if not paused:
			var dir = (
				Vector3(
					float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
					0,
					float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
				)
				. normalized()
			)
			var delta = dt * rate[speed]
			fight.tick(
				delta, dir, held or Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_L)
			)
			elapsed += delta
		var mid = (lead.position + partner.position) * .5
		var dist = lead.position.distance_to(partner.position)
		var target = mid + Vector3.UP * 1.04
		if fight.outcome != "":
			target.y = .76
		var frame = maxf(4.15, dist * .79 + 1.95)
		camera(target, frame)
		cam.position.y += sin(elapsed * 137.) * fight.shake * .22
	hud.queue_redraw()


func action(k):
	match k:
		"char":
			start(false)
		"fight":
			start(true)
		"ivy":
			get_tree().change_scene_to_file("res://thursday/ivy.tscn")
		"actor":
			change_actor(1)
		"actor_back":
			change_actor(-1)
		"view":
			framing = (framing + 1) % 4
			zoom = 1.
		"pose":
			natural = not natural
		"pause":
			paused = not paused
		"speed":
			speed = (speed + 1) % rate.size()
		"reset":
			start(fight != null)
		"spar":
			spar = not spar
			start(true)
		"zones":
			zones = not zones
		"sound":
			quiet = not quiet
		"next", "prev":
			choose(catalog[posmod(index + (1 if k == "next" else -1), catalog.size())])
		"cat", "back":
			tab = posmod(tab + (1 if k == "cat" else -1), groups.size())
			fill()
			choose(catalog[0])
		"jab", "cross", "hook", "body", "push", "slip":
			if fight and not paused:
				fight.command(k)
		"guard":
			held = true
		_:
			if k.begins_with("clip"):
				choose(catalog[int(k.substr(4))])


func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var common = {
			KEY_1: "char",
			KEY_2: "fight",
			KEY_3: "ivy",
			KEY_P: "pause",
			KEY_R: "reset",
			KEY_T: "speed",
			KEY_M: "sound"
		}
		var keys = (
			{
				KEY_J: "jab",
				KEY_K: "cross",
				KEY_U: "hook",
				KEY_I: "body",
				KEY_E: "push",
				KEY_SPACE: "slip",
				KEY_F: "spar",
				KEY_X: "zones"
			}
			if fight
			else {
				KEY_SPACE: "pause",
				KEY_A: "actor",
				KEY_V: "view",
				KEY_C: "pose",
				KEY_LEFT: "prev",
				KEY_RIGHT: "next",
				KEY_DOWN: "cat",
				KEY_UP: "back"
			}
		)
		if e.keycode in common:
			action(common[e.keycode])
		elif e.keycode in keys:
			action(keys[e.keycode])
		elif not fight and e.keycode in [KEY_COMMA, KEY_PERIOD]:
			paused = true
			timer = clampf(
				(
					timer
					+ (
						(1. if e.keycode == KEY_PERIOD else -1.)
						* Bank.clips[clip].duration
						/ (Bank.clips[clip].frames - 1)
					)
				),
				0.,
				Bank.clips[clip].duration
			)
		elif e.keycode == KEY_H:
			hud.visible = not hud.visible
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed:
				scrubbing = false
				held = false
			elif hud.visible:
				for k in hud.areas:
					if hud.areas[k].has_point(e.position):
						if k == "timeline":
							scrubbing = true
							seek(e.position.x)
						else:
							action(k)
						return
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			zoom = clampf(
				zoom * (1.1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else .91), .55, 1.16
			)
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and not held:
		if scrubbing:
			seek(e.position.x)
		else:
			yaw -= e.relative.x * .006
			pitch = clampf(pitch + e.relative.y * .004, -.1, .75)


func seek(x):
	paused = true
	timer = clampf((x - 188.) / 890., 0., 1.) * Bank.clips[clip].duration
