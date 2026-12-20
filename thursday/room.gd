extends Node3D
const Batch = preload("res://scripts/geometry.gd")
const WALNUT = Color("462820")
const DARK = Color("261720")
const WOOD = Color("60392c")
const OAK = Color("946240")
const BRASS = Color("d79b47")
const STONE = Color("d3bc9e")
const MILK = Color("ffe794")
const RED = Color("be2035")
const BLUE = Color("263075")
const INK = Color("170f25")
var g = Batch.new()
var glow = Batch.new()
var world_env: Environment
var club_light
var blue
var amber
var hd = RenderingServer.get_current_rendering_method() == "forward_plus"
var dancing_light
var fire_light


func build():
	seed(716)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	world_env = env
	env.background_color = Color("231621")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e0d9e5")
	env.ambient_light_energy = .25 if hd else .32
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .91
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.025
	env.adjustment_saturation = .87
	env.fog_enabled = true
	env.fog_light_color = Color("533540")
	env.fog_light_energy = .6
	env.fog_density = .022
	env.glow_enabled = hd
	env.glow_bloom = .06
	env.glow_intensity = .72
	env.ssao_enabled = hd
	env.ssao_radius = .82
	env.ssao_intensity = 2.8
	env.ssil_enabled = hd
	env.ssil_intensity = .58
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var key = DirectionalLight3D.new()
	key.light_color = Color("ffe1c0")
	key.light_energy = .23
	key.rotation_degrees = Vector3(-52, 26, -18)
	key.shadow_enabled = true
	key.shadow_bias = .062
	key.directional_shadow_max_distance = 24
	key.shadow_blur = 1.6
	key.light_cull_mask = 2 | 4
	key.shadow_caster_mask = 2
	add_child(key)
	fire_light = light(Vector3(-5, 1.32, -4.82), Color("ff984f"), 2.3, 5.2)
	dancing_light = light(Vector3(.45, 2.7, -7.8), Color("b91950"), 6., 6.)
	club_light = light(Vector3(-1.6, 2.8, -10.6), Color("8752ff"), 7.4, 5.3)
	blue = light(Vector3(6.5, 3.2, -4.6), Color("699aff"), 3.26, 6.)
	amber = light(Vector3(0, 3.8, 1.1), Color("ffdfb8"), 2.25, 8.5)
	light(Vector3(-6, 2.9, 2.9), Color("ffac66"), 3.2, 6.)
	light(Vector3(6, 2.9, 3.1), Color("dc714a"), 4.5, 6.)
	light(Vector3(-2., 2.4, -2.2), Color("ffd9bd"), 1.15, 4.)
	surface("herringbone_parquet", Vector3.ZERO, Vector2(18.1, 14.1), Vector2(5, 4), .4)
	surface("451367", Vector3(0, .009, .3), Vector2(3.8, 8.6), Vector2.ONE, .95)
	for i in 4:
		var r = Basis(Vector3.UP, i * PI / 2.)
		var length = 9 if i % 2 == 0 else 7
		g.frame = Transform3D(r, r * Vector3(0, 0, -7 if i % 2 == 0 else -9))
		glow.frame = g.frame
		wall(length, i == 0)
		if i == 0:
			fireplace(-5.05)
			archway(0)
			for x in [3.8, 6.78]:
				window(x)
		if i % 2 == 1:
			for x in [-4, 0, 4]:
				window(x)
			for x in [-6, -2, 2, 6]:
				sconce(x, 2.6)
		if i == 2:
			portrait(-3., 3.02, 10497, 2.7)
			portrait(0, 3.1, 436105, 3.8)
			for x in [-6, 6]:
				portrait(x, 3.1, 12127 if x < 0 else 459082)
		for x in [-7.9, -2.42, 2.42, 7.95]:
			if abs(x) < length:
				sconce(x, 3.35)
		finish_wood("Paneling")
		glow.finish(self, "Lamplight", true)
	g.frame = Transform3D.IDENTITY
	glow.frame = g.frame
	g.box(Vector3(0, 6.53, 0), Vector3(18.4, .3, 14.4), WALNUT)
	for i in range(-3, 4):
		for h in [6.12, 6.26]:
			g.box(Vector3(i * 2.65, h, 0), Vector3(.19 if h < 6.2 else .36, .27, 14.), WOOD)
			g.box(Vector3(0, h, i * 2.22), Vector3(18, .25, .19 if h < 6.2 else .36), WOOD)
	for x in [-5, 0, 5]:
		for z in [-3.1, 3.1]:
			chandelier(Vector3(x, 4.25, z))
	for j in 2:
		var a = Vector3(-8, 4.52, -2.1 + j * 4.1)
		for i in range(1, 43):
			var t = i / 42.
			var b = Vector3(-8 + 16 * t, 4.52 - .82 * abs(sin(t * TAU)), a.z)
			g.beam(a, b, .018, .018, DARK)
			glow.orb(b + Vector3.DOWN * .06, Vector3(.044, .069, .044), MILK, 6, 4)
			a = b
	bar()
	for x in [-7.55, 7.55]:
		sofa(Vector3(x, 0, 1.7))
		sofa(Vector3(x, 0, -2.2))
	extension()
	physics()
	for i in 12:
		var p = Vector3(randf_range(-8, 8), 0, randf_range(-6.5, 6.5))
		if abs(p.x) < 4.5 and abs(p.z) < 3.5:
			continue
		cup(p)
	finish_wood("Furnishings")
	glow.finish(self, "Chandeliers", true)


func light(at, color, energy, radius):
	var l = OmniLight3D.new()
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.24
	add_child(l)
	return l


func pulse(t):
	fire_light.light_energy = 2.43 + .41 * sin(t * 13) + .32 * sin(19 * t)
	dancing_light.light_energy = 3.6 + sin(t * 6.28)
	club_light.light_energy = 6. + 2.5 * sin(12.56 * t)
	club_light.position.x = 1.8 * sin(t * 1.2)


func wall(n, open = false):
	for i in range(-n, n):
		var x = i + .5
		if open and abs(x) < 2.:
			g.box(Vector3(x, 5.42, -.1), Vector3(1, 2., .2), WALNUT)
			continue
		g.box(Vector3(x, 3.2, -.1), Vector3(1, 6.4, .2), WALNUT)
		for h in [.18, 1.1, 1.26, 4.76, 5., 5.77, 6.1]:
			g.box(Vector3(x, h, .045), Vector3(1, .14, .18), WOOD)
			g.box(Vector3(x, h + .073, .11), Vector3(1, .038, .08), OAK)
		g.box(Vector3(i, 2.93, .068), Vector3(.15, 5.96, .15), WOOD)
		g.box(Vector3(x, 5.44, .085), Vector3(.25, .25, .09), BRASS, Basis(Vector3.BACK, PI / 4))
		for h in [1.46, 4.56]:
			g.box(Vector3(x, h, .07), Vector3(.85, .044, .06), OAK)
		for s in [-1, 1]:
			g.box(Vector3(x + s * .36, 3.01, .07), Vector3(.045, 3.1, .06), OAK)
	for s in [-1, 1]:
		var w = n - 2 if open else n
		panel(
			"dark_paneled_wood",
			Vector3((n - w * .5) * s, 2.93, .012),
			Vector2(w, 5.86),
			Vector2(w / 4., 1.)
		)


func window(x):
	halo(g.frame * Vector3(x, 2.96, .38), 5., Color(.24, .36, 1., .42))
	g.box(Vector3(x, 2.96, .155), Vector3(2.36, 3.47, .14), DARK)
	for i in 4:
		for j in 5:
			var p = Vector3(x - .795 + i * .53, 1.72 + j * .61, .25)
			glow.box(p, Vector3(.496, .576, .04), BLUE.lightened(randf_range(-.13, .09)))
			if randf() < .11:
				glow.orb(p + Vector3.BACK * .035, Vector3.ONE * .038, Color("ffb25c"))
			for s in [-1, 1]:
				g.beam(
					p + Vector3(.245, s * .28, .03),
					p - Vector3(.245, s * .28, -.03),
					.019,
					.013,
					DARK
				)
	for k in [-1, 0, 1]:
		g.box(Vector3(x + k * 1.12, 2.96, .28), Vector3(.098, 3.47, .15), OAK)
	for y in [1.26, 3.22, 4.64]:
		g.box(Vector3(x, y, .285), Vector3(2.44, .09, .2), OAK)


func sconce(x, y):
	var p = Vector3(x, y, .32)
	halo(g.frame * (p + Vector3(0, .33, .35)), 2.6, Color(1., .57, .19, .64))
	g.box(p, Vector3(.22, .55, .24), BRASS)
	for s in [-1, 1]:
		var f = p + Vector3(s * .26, .02, .23)
		g.beam(p, f, .033, .04, BRASS)
		g.tube(f, f + Vector3.UP * .28, .045, .045, BRASS)
		glow.tube(f + Vector3.UP * .21, f + Vector3.UP * .53, .185, .103, Color("ffc06a"), 12)
		glow.orb(f + Vector3.UP * .21, Vector3(.155, .04, .155), MILK)


func archway(x):
	var p = Vector3(x, 0, .21)
	for i in 20:
		var a = PI * i / 20.
		var b = a + PI / 20.
		var q = p + Vector3.UP * 2.79
		var u = q + Vector3(cos(a), sin(a) * .81, 0) * 1.95
		var v = q + Vector3(cos(b), sin(b) * .81, 0) * 1.95
		var top = Vector3(u.x, 4.47, .21)
		g.quad(u, top, Vector3(v.x, 4.47, .21), v, WALNUT)
		g.beam(u, v, .29, .46, WOOD)
		g.beam(u + Vector3.BACK * .25, v + Vector3.BACK * .25, .055, .06, BRASS)
	for side in [-1, 1]:
		g.box(p + Vector3(1.95 * side, 1.41, 0), Vector3(.29, 2.82, .46), WOOD)
		g.box(p + Vector3(1.95 * side, 1.41, .25), Vector3(.055, 2.82, .06), BRASS)
		glow.box(
			p + Vector3(1.72 * side, 1.39, .078),
			Vector3(.065, 2.78, .08),
			Color("ff315a" if side < 0 else "6972ff")
		)
	for i in 11:
		glow.orb(
			p + Vector3(-1.5 + .30 * i, 3.44 - .49 * sin(i * .314), .12), Vector3.ONE * .046, MILK
		)


func portrait(x, y, id = 437397, w = 2.12):
	var p = Vector3(x, y, .32)
	var h = 2.52
	if id == 12127:
		w = 1.53
	for i in 5:
		g.box(
			p + Vector3.BACK * i * .045,
			Vector3(w + .34 - i * .08, h + .34 - i * .08, .066),
			[WOOD, BRASS, DARK, OAK, BRASS][i]
		)
	panel(str(id), p + Vector3.BACK * .22, Vector2(w, h), Vector2.ONE)
	for side in [-1, 1]:
		for j in 32:
			g.orb(
				p + Vector3(side * (w * .5 + .104), -h * .5 + j * h / 31., .125),
				Vector3(.037, .046, .034),
				BRASS,
				6,
				4
			)


func fireplace(x):
	portrait(x, 3.44)
	var p = Vector3(x, 0, .42)
	g.box(p + Vector3.UP * .75, Vector3(3.2, 1.5, .68), STONE)
	g.box(p + Vector3(0, .7, .38), Vector3(2.26, 1.4, .2), INK)
	g.box(p + Vector3(0, .07, .51), Vector3(3.52, .14, 1.34), STONE)
	for j in 4:
		g.box(
			p + Vector3(0, 1.48 + j * .102, .05),
			Vector3(3.34 + .16 * j, .11, .78 + .1 * j),
			STONE if j != 2 else OAK
		)
	for side in [-1, 1]:
		for i in 4:
			g.tube(
				p + Vector3(side * (1.26 + i * .096), .15, .38),
				p + Vector3(side * (1.26 + i * .096), 1.49, .38),
				.063,
				.065,
				STONE
			)
	var fire = panel("", p + Vector3(0, .75, .93), Vector2(2.23, 1.3), Vector2.ONE)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://thursday/fire.gdshader")
	fire.material_override = mat
	halo(fire.position + Vector3.BACK * .18, 3., Color(1., .39, .04, .77))
	for j in 8:
		var q = p + Vector3(-.46 + j * .12, .22, .93)
		g.tube(
			q + Vector3(-.47, 0, 0),
			q + Vector3(.46, .1 + randf() * .21, 0),
			.1,
			.09,
			Color("2a1914")
		)
	for i in 11:
		g.box(p + Vector3(-1. + i * .2, .32, 1.), Vector3(.026, .64, .04), DARK)
	for x1 in [-1.44, -1.08, 1.32]:
		cup(p + Vector3(x1, 1.85, .37))


func chandelier(p):
	halo(p + Vector3.UP * .39, 3., Color(1., .56, .2, .58))
	g.tube(p, p + Vector3.UP * 2.4, .04, .04, BRASS)
	g.tube(p, p + Vector3.UP * .27, .16, .08, BRASS)
	for i in 8:
		var a = TAU * i / 8
		var q = p + Vector3(cos(a) * .78, .09, sin(a) * .78)
		g.beam(p, q, .054, .052, BRASS)
		g.tube(q, q + Vector3.UP * .13, .15, .08, BRASS)
		glow.tube(q + Vector3.UP * .12, q + Vector3.UP * .34, .07, .07, MILK)
		glow.orb(q + Vector3.UP * .39, Vector3(.046, .096, .046), Color("ffca77"))


func cup(p):
	g.tube(p, p + Vector3.UP * .144, .047, .065, RED, 10)
	g.tube(p + Vector3.UP * .14, p + Vector3.UP * .155, .066, .066, Color("fff0dc"), 10)


func bar():
	var p = Vector3(4.93, 0, -4.81)
	for j in 3:
		var y = .84 + j * .58
		g.box(Vector3(5., y, -6.4), Vector3(4.45, .13, .54), OAK)
		glow.box(Vector3(5., y - .066, -6.2), Vector3(4.4, .045, .04), MILK)
		for n in 22:
			var a = Vector3(3.01 + n * .19, y + .066, -6.38)
			var b = a + Vector3.UP * randf_range(.18, .28)
			var col = [Color("224232"), Color("8b4322"), Color("552628")].pick_random()
			g.tube(a, b, .067, .06, col)
			g.tube(b, b + Vector3.UP * .06, .061, .026, col)
			g.tube(b + Vector3.UP * .06, b + Vector3.UP * .14, .026, .026, col)
			g.tube(a + Vector3.UP * .048, a + Vector3.UP * .157, .068, .068, STONE)
	g.box(p + Vector3.UP * .56, Vector3(4., 1.12, .9), WALNUT)
	for i in 5:
		g.box(p + Vector3(-1.61 + .8 * i, .53, .45), Vector3(.75, .84, .08), OAK)
		g.box(p + Vector3(-1.61 + .8 * i, .53, .5), Vector3(.64, .73, .05), WOOD)
	g.box(p + Vector3.UP * 1.13, Vector3(4.15, .16, 1.08), DARK)
	glow.box(p + Vector3(0, 1.13, .55), Vector3(4.15, .035, .01), Color("ffb149"))
	for i in 11:
		cup(p + Vector3(randf_range(-1.85, 1.85), 1.22, randf_range(-.4, .4)))
	for i in 8:
		var q = p + Vector3(randf_range(-1.88, 1.87), 1.21, -.32)
		g.tube(q, q + Vector3.UP * .27, .061, .061, Color("26493e"))
		g.tube(q + Vector3.UP * .27, q + Vector3.UP * .39, .032, .024, Color("1d3128"))
		g.tube(q + Vector3.UP * .1, q + Vector3.UP * .21, .065, .065, STONE)


func sofa(p):
	var s = signf(p.x)
	g.box(p + Vector3.UP * .31, Vector3(1.22, .62, 3.55), Color("54132c"))
	g.box(p + Vector3(s * .47, .61, 0), Vector3(.32, 1.22, 3.55), Color("82213c"))
	for j in [-1, 0, 1]:
		g.box(p + Vector3(-s * .17, .594, j * 1.13), Vector3(.84, .18, 1.09), Color("9b3445"))


func finish_wood(title):
	var mesh = g.finish(self, title)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://thursday/oak.gdshader")
	mat.set_shader_parameter("oak", preload("res://surfaces/dark_wood_diff.jpg"))
	mat.set_shader_parameter("marble", preload("res://surfaces/marble_01_diff.jpg"))
	mesh.material_override = mat
	mesh.layers = 1


func panel(tex, p, size, uv):
	var node = MeshInstance3D.new()
	node.mesh = QuadMesh.new()
	node.mesh.size = size
	node.transform = g.frame * Transform3D(Basis.IDENTITY, p)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	if tex != "":
		var mat = StandardMaterial3D.new()
		var path = "res://surfaces/" + tex
		var pbr = ResourceLoader.exists(path + "_diff.jpg")
		mat.albedo_texture = load(path + ("_diff.jpg" if pbr else ".jpg"))
		mat.uv1_scale = Vector3(uv.x, uv.y, 1.)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if pbr:
			mat.normal_enabled = true
			mat.normal_texture = load(path + "_nor_gl.jpg")
			mat.roughness_texture = load(path + "_rough.jpg")
			mat.roughness = .67
			mat.normal_scale = .61
		node.material_override = mat
	return node


func surface(tex, p, size, uv, roughness):
	var obj = panel(tex, p, size, uv)
	obj.rotation.x = -PI * .5
	obj.material_override.roughness = roughness
	if tex == "451367":
		obj.material_override.uv1_scale = Vector3(.91, .92, 1.)
		obj.material_override.uv1_offset = Vector3(.047, .04, 0)
		obj.material_override.albedo_color = Color("d6bdb8")
	obj.layers = 4
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func halo(p, r, tint):
	var a = MeshInstance3D.new()
	a.mesh = QuadMesh.new()
	a.mesh.size = Vector2.ONE * r
	a.position = p
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://thursday/radial.gdshader")
	mat.set_shader_parameter("tint", tint)
	a.material_override = mat
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(a)


func extension():
	surface("herringbone_parquet", Vector3(0, 0, -10.5), Vector2(9, 7.04), Vector2(3, 2), .34)
	for s in [-1, 1]:
		g.box(Vector3(s * 4.3, 2.9, -10.45), Vector3(.2, 5.8, 7.), WALNUT)
		for i in 14:
			g.box(Vector3(s * 4.14, 2.6, -7.18 - i * .5), Vector3(.14, 5.2, .29), WOOD)
		for h in [1.15, 4.1]:
			glow.box(Vector3(s * 4., h, -10.5), Vector3(.05, .035, 6.9), Color("fb3c85"))
		for i in 2:
			var p = Vector3(s * 2.95, .69 + i * 1.27, -13.45)
			g.box(p, Vector3(1.02, 1.25, .8), INK)
			for h in [.28, -.28]:
				g.tube(p + Vector3(0, h, .4), p + Vector3(0, h, .46), .276, .23, DARK, 24)
				g.tube(p + Vector3(0, h, .46), p + Vector3(0, h, .48), .223, .19, INK, 24)
	g.box(Vector3(0, 2.78, -14), Vector3(8.7, 5.6, .22), INK)
	g.box(Vector3(0, 5.6, -10.5), Vector3(8.7, .2, 7.), DARK)
	g.box(Vector3(0, .51, -12.04), Vector3(3.85, 1.02, .96), DARK)
	for j in 5:
		glow.box(Vector3(0, .26 + j * .14, -11.54), Vector3(3.56, .024, .04), Color("ff3863"))
	for j in 4:
		g.tube(
			Vector3(0, 2.85, -13.82),
			Vector3(0, 2.85, -13.8 + j * .04),
			1.12 - j * .065,
			1.12 - j * .065,
			[BRASS, INK, OAK, INK][j],
			64
		)
	for x in [-1, 1]:
		var node = Label3D.new()
		node.font = preload("res://art/LiberationSerif-Bold.ttf")
		node.font_size = 196
		node.pixel_size = .009
		node.text = "I"
		node.modulate = Color("ffc772")
		node.position = Vector3(0, 2.89, -13.62)
		node.outline_size = 0
		if x < 0:
			add_child(node)
		else:
			node.free()
		halo(Vector3(x * 2.1, 3., -12.4), 5., Color(1., .1, .33, .42))
		glow.orb(Vector3(x * 2.1, 3., -12.51), Vector3.ONE * .19, Color("ff3775"))
	for j in 3:
		for i in 24:
			glow.orb(
				Vector3(-3.8 + i * .32, 4.4 - .56 * sin(i * .137), -8. - j * 2.),
				Vector3.ONE * .041,
				MILK
			)
	for x in [-3.3, 3.3]:
		g.box(Vector3(x, 2.4, -7.21), Vector3(2.6, 4.8, .08), WOOD)


func solid(at, size):
	var body = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = at
	add_child(body)


func physics():
	solid(Vector3(0, -.16, -3), Vector3(20, .32, 25))
	solid(Vector3(0, 2., 6.86), Vector3(18, 4, .35))
	solid(Vector3(0, 2., -13.87), Vector3(9, 4, .34))
	solid(Vector3(0, .5, -12.06), Vector3(3.9, 1., 1.))
	solid(Vector3(4.93, .59, -4.81), Vector3(4.16, 1.2, 1.08))
	solid(Vector3(-5, .89, -6.25), Vector3(3.6, 1.78, 1.75))
	for s in [-1, 1]:
		solid(Vector3(s * 8.83, 2., 0), Vector3(.4, 4, 14))
		solid(Vector3(s * 5.53, 2., -6.94), Vector3(7.4, 4, .54))
		solid(Vector3(s * 4.18, 2., -10.5), Vector3(.35, 4, 7))
		solid(Vector3(s * 7.55, .55, -.25), Vector3(1.25, 1.1, 7.5))
		solid(Vector3(s * 2.97, 1., -13.45), Vector3(1.1, 2., .87))
