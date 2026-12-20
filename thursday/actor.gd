extends CharacterBody3D
# Wanderlust clip layout. Keep the same GLBs, stride in meters and local bone rotations.
static var data = {}
static var tracks = {}
var rig = Node3D.new()
var model
var sk: Skeleton3D
var character = ""
var woman = false
var nickname = ""
var home: Vector3
var phase = 0.
var stride = 0.
var pace = 0.
var gait = 0.
var stature = 1.
var moves = []
var mapping = []
var rests = []
var cup = Node3D.new()
var cheer = false
var drink = 0.
var talking = false
var groove = 0.
var interest = 0.
var base_yaw = 0.
var walk_to = Vector3.ZERO
var walk_speed = 0.
var sitting = false
var punch = 0.
var toss = 0.
var time = 0.
var face_shift = 0.

var bank
var strike_key = ""
var previous = ""
var previous_pose = []
var blend = 0.
var code = ""
var in_ring = false
var interrupted = []
var recovery = 0.
var last_move = ""
var guard_mix = 0.
var ragdoll


static func read_clip(key):
	if tracks.has(key):
		return tracks[key]
	var meta = data.clips[key]
	var buf = FileAccess.get_file_as_bytes("res://cast/clip_" + key + ".bin")
	var n = buf.decode_u32(0)
	var count = buf.decode_u32(4)
	var offset = 8 + n * 12
	var frames = []
	for f in n:
		var pose = []
		for j in count:
			var i = offset + (f * count + j) * 8
			pose.append(
				(
					Quaternion(
						buf.decode_s16(i),
						buf.decode_s16(i + 2),
						buf.decode_s16(i + 4),
						buf.decode_s16(i + 6)
					)
					. normalized()
				)
			)
		frames.append(pose)
	meta.frames = frames
	meta.root = buf.slice(8, offset).to_vector3_array()
	tracks[key] = meta
	return meta


func setup(id, display, at, yaw, height, tint = Color.WHITE):
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://cast/rocketbox.json"))
	var base = data.variants.get(id, {}).get("from", id)
	character = id
	nickname = display
	name = display
	phase = randf() * 14.
	woman = base[0] == "f"
	position = at
	home = at
	walk_to = home
	rotation.y = yaw
	base_yaw = yaw
	stature = height
	add_child(rig)
	model = load("res://cast/" + base + ".glb").instantiate()
	rig.add_child(model)
	rig.scale = Vector3.ONE * height
	rig.rotation.y = PI
	sk = model.find_children("*", "Skeleton3D", true, false)[0]
	for m in model.find_children("*", "MeshInstance3D", true, false):
		m.layers = 2
		m.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 3.3, 2))
		for i in m.mesh.get_surface_count():
			var part = m.mesh.surface_get_material(i).resource_name.get_slice("_", 1)
			var mat = StandardMaterial3D.new()
			var variant = (
				id if data.variants.get(id, {}).get("textures", {}).has(part + "_color") else base
			)
			mat.albedo_texture = load("res://cast/" + variant + "_" + part + "_color.webp")
			mat.roughness = .68
			if part == "opacity":
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mat.alpha_scissor_threshold = .39
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			else:
				mat.normal_enabled = true
				mat.normal_texture = load("res://cast/" + base + "_" + part + "_normal.webp")
				mat.normal_scale = .7
				if part == "body":
					mat.albedo_color = tint
			if part == "body" and display in ["Nell", "Bea", "Grant"]:
				var fabric = ShaderMaterial.new()
				fabric.shader = preload("res://thursday/thread.gdshader")
				fabric.set_shader_parameter("base_tex", mat.albedo_texture)
				fabric.set_shader_parameter("norm_tex", mat.normal_texture)
				fabric.set_shader_parameter("variant", ["Nell", "Bea", "Grant"].find(display) + 1)
				m.set_surface_override_material(i, fabric)
			else:
				m.set_surface_override_material(i, mat)
	bank = preload("res://motion/bank.gd").new(sk)
	code = "f_" if woman else "m_"
	for key in ["idle", "walk", "run", "sit"]:
		moves.append(read_clip(base[0] + "_" + key))
	for b in sk.get_bone_count():
		var line = []
		for clip in moves:
			line.append(clip.bones.find(str(sk.get_bone_name(b))))
		mapping.append(line)
		rests.append(sk.get_bone_rest(b).basis.get_rotation_quaternion())
	var c = CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = .294
	c.shape.height = 1.75 * height
	c.position.y = c.shape.height * .5
	add_child(c)
	collision_layer = 2
	collision_mask = 1 | 2
	motion_mode = MOTION_MODE_FLOATING
	rig.add_child(cup)
	var mesh = preload("res://scripts/geometry.gd").new()
	mesh.tube(Vector3.DOWN * .068, Vector3.UP * .067, .043, .058, Color("b70f21"), 20)
	mesh.tube(Vector3.UP * .067, Vector3.UP * .074, .059, .059, Color("ffe1c3"), 20)
	mesh.tube(Vector3.UP * .074, Vector3.UP * .075, .053, .053, Color("501c12"), 20)
	mesh.finish(cup, "Cup")
	cup.visible = false
	var foot = MeshInstance3D.new()
	foot.mesh = PlaneMesh.new()
	foot.mesh.size = Vector2(1.31, 1.14)
	foot.position.y = .023
	foot.material_override = ShaderMaterial.new()
	foot.material_override.shader = preload("res://thursday/contact.gdshader")
	foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(foot)
	if display in ["Grant", "Kit", "You"]:
		ragdoll = preload("res://thursday/fall.gd").new()
		ragdoll.attach(sk)
	animate(0., .02, 0.)


func animate(t, dt, speed):
	time = t
	pace = move_toward(pace, clampf(speed / 1.2, 0., 1.), dt * 7.)
	gait = move_toward(gait, clampf((speed - 1.95) / 2., 0., 1.), dt * 5.)
	stride += dt * speed / stature
	var ids = [0, 1, 2] if not sitting else [3]
	var weights = [1. - pace, pace * (1. - gait), pace * gait, 1.]
	var samplers = []
	var root = Vector3.ZERO
	for i in ids:
		if weights[i] < .001:
			continue
		var clip = moves[i]
		var f = (
			fposmod((t + phase) / clip.duration if i == 0 or i == 3 else stride / clip.travel, 1.)
			* (clip.frames.size() - 1)
		)
		var a = int(f)
		samplers.append([i, clip.frames[a], clip.frames[a + 1], f - a, weights[i]])
		root += clip.root[a].lerp(clip.root[a + 1], f - a) * weights[i]
	for b in mapping.size():
		var total = 0.
		var q = rests[b]
		for s in samplers:
			var j = mapping[b][s[0]]
			if j < 0:
				continue
			total += s[4]
			var r = s[1][j].slerp(s[2][j], s[3])
			q = r if total == s[4] else q.slerp(r, s[4] / total)
		sk.set_bone_pose_rotation(b, q)
	sk.set_bone_pose_position(0, root)
	var key = ""
	if cheer:
		key = "cheer_03"
	elif groove > .02:
		key = ["dancing_cool", "dancing_neutral", "dancing_silly", "dancing_aggressive"][
			int(phase) % 4
		]
	elif talking:
		key = "gestic_talk_neutral_01"
	if cup.visible:
		key = "drink_drinking" if drink > .005 else "drink_idle"
	var state = key if key != "" else "base"
	if state != previous:
		blend = 1. if previous != "" else 0.
		previous = state
	if key != "":
		var path = code + key
		var u = fposmod((t + phase) / bank.clips[path].duration, 1.)
		if key == "drink_drinking":
			u = lerpf(.10, .42, drink) if woman else lerpf(.069, .15, drink)
		bank.apply(path, u, 1., sitting or speed > .18)
	else:
		rotate_joint(6, Vector3.UP, interest + sin(t * 1.7 + phase) * .067)
	if talking:
		rotate_joint(9, Vector3.RIGHT, absf(sin(t * 11.) * cos(t * 4.)) * .15)
	for k in [27, 28]:
		rotate_joint(
			k, Vector3.RIGHT, .7 * clampf(1. - absf(fposmod(t + phase, 4.45) - .1) * 11., 0., 1.)
		)
	if toss > 0:
		reach(-1, Vector3(-.32, 1.51, .53), toss)
		toss = maxf(0., toss - dt * 3.4)
	bank.ease_hands(32. if cup.visible else 26., .46 if key == "" else 0.)
	blend = move_toward(blend, 0., dt * 4.5)
	bank.mix_from(previous_pose, blend)
	previous_pose = bank.snapshot()
	if cup.visible:
		seat_cup()


func seat_cup():
	var w = bank.point(57)
	var m = bank.point(64)
	var fingers = (bank.point(62) + bank.point(65) + bank.point(68)) / 3.
	var palm = (m - w).normalized()
	var thumb = (bank.point(61) - bank.point(70)).normalized()
	var up = thumb if thumb.y >= 0. else -thumb
	up = up.lerp(Vector3.UP, .26).normalized()
	cup.position = fingers + palm * .006 + Vector3(.023, .012, -.016)
	var near = smoothstep(1.25, 1.52, w.y)
	var lips = bank.point(6) + Vector3(0., .017, .126)
	up = up.lerp(cup.position.direction_to(lips), near * .9).normalized()
	cup.basis = Basis(Quaternion(Vector3.UP, up))
	cup.position = cup.position.lerp(lips - up * .071, near * .52)


func rotate_joint(b, axis, angle):
	var tr = sk.get_bone_global_pose(b)
	tr.basis = Basis(axis, angle) * tr.basis
	pose_rotation(b, tr.basis)


func aim_bone(b, target, w):
	var tr = sk.get_bone_global_pose(b)
	var segment = sk.get_bone_global_pose(b + 1).origin - tr.origin
	var delta = Quaternion(segment.normalized(), tr.origin.direction_to(target))
	tr.basis = Basis(Quaternion.IDENTITY.slerp(delta, w)) * tr.basis
	pose_rotation(b, tr.basis)


# Two-link solver. The wrist target can be shared by differently proportioned actors.
func reach(side, target, w, fist = false):
	var b = 36 if side == 1 else 55
	var joint = sk.get_bone_global_pose(b).origin
	var dir = joint.direction_to(target)
	var a = sk.get_bone_rest(b + 1).origin.length()
	var c = sk.get_bone_rest(b + 2).origin.length()
	var dist = clampf(joint.distance_to(target), .06, a + c - .001)
	var along = (dist * dist + a * a - c * c) / (2. * dist)
	var pole = Vector3(.45 * side, -1., -.37).slide(dir).normalized()
	aim_bone(b, joint + dir * along + pole * sqrt(maxf(0., a * a - along * along)), w)
	aim_bone(b + 1, target, w)
	# Let the captured wrist follow the arm. The anatomical limit is applied last.


func boxing(t, dt, speed, move, u, right, guard):
	if ragdoll.live:
		return
	cup.visible = false
	groove = 0.
	cheer = false
	talking = false
	if dt == 0:
		recovery = 0.
		guard_mix = 0.
	elif move == "stun" and last_move != "stun":
		interrupted = bank.snapshot()
		recovery = 1.
	last_move = move
	bank.reset()
	bank.apply("guard", .52 + .21 * sin(t * 3.4 + phase))
	for side in [-1, 1]:
		reach(side, Vector3(side * .18, 1.43 + side * .033, .3), .57)
	guard_mix = move_toward(guard_mix, 1. if guard else 0., dt * 10.)
	var swing = move in ["jab", "cross", "hook", "body"] and strike_key != ""
	if swing:
		var weight = smoothstep(0., .29, u) * (1. - smoothstep(.64, 1., u))
		bank.apply(strike_key, u, weight)
	elif move == "push":
		var push = smoothstep(.08, .45, u) * (1. - smoothstep(.48, .92, u))
		rotate_joint(2, Vector3.RIGHT, .20 * push)
		for s in [-1, 1]:
			reach(s, Vector3(.145 * s, 1.36, .83), push)
			var hand = 38 if s == 1 else 57
			for j in range(4, 16):
				var i = hand + j
				sk.set_bone_pose_rotation(
					i, sk.get_bone_pose_rotation(i).slerp(rests[i], push * .9)
				)
	elif guard_mix > .01:
		for s in [-1, 1]:
			reach(s, Vector3(.13 * s, 1.535, .24), guard_mix * .89)
	var hurt = sin(PI * pow(u, .65)) if move == "stun" else 0.
	var slip = sin(PI * u) if move == "slip" else 0.
	var dir = 1. if right else -1.
	var h = bank.point(0)
	h += Vector3(.16 * slip * dir, -slip * .155, -hurt * .072)
	if speed > .1:
		stride += speed * dt
		for i in [73, 77]:
			var cycle = stride * 6.1 + (PI if i == 77 else 0.)
			rotate_joint(i, Vector3.RIGHT, .24 * sin(cycle))
			rotate_joint(i + 1, Vector3.RIGHT, -.24 * maxf(0., cos(cycle)))
	sk.set_bone_pose_position(0, h)
	rotate_joint(2, Vector3.RIGHT, -.26 * hurt + .35 * slip)
	rotate_joint(4, Vector3.FORWARD, dir * (.19 * hurt + .27 * slip))
	rotate_joint(6, Vector3.RIGHT, -.32 * hurt)
	rotate_joint(6, Vector3.UP, dir * .32 * hurt)
	if recovery > 0.:
		recovery = move_toward(recovery, 0., dt * 12.)
		bank.mix_from(interrupted, smoothstep(0., 1., recovery))
	bank.ease_hands(15.)
	previous = "ring"


func landmark(i):
	return sk.to_global(bank.point(i))


func pose_rotation(b, joint_basis):
	# Keep imported bind scales intact even during repeated IK solves.
	var parent_basis = sk.get_bone_global_pose(sk.get_bone_parent(b)).basis
	sk.set_bone_pose_rotation(
		b, (parent_basis.inverse() * joint_basis).orthonormalized().get_rotation_quaternion()
	)
