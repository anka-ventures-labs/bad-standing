extends "res://thursday/room.gd"
var gym = Node3D.new()
var studio = Node3D.new()
var chair = Node3D.new()
var teal = Color("74e8cf")
var ink = Color("16212b")
var cream = Color("ffe0ae")
var orange = Color("f0763d")


func ring(radius, y, width, col):
	for i in 128:
		var p = Vector3(cos(TAU * i / 128.), 0, sin(TAU * i / 128.))
		var q = Vector3(cos(TAU * (i + 1) / 128.), 0, sin(TAU * (i + 1) / 128.))
		var h = Vector3.UP * y
		g.quad(
			h + p * radius, h + q * radius, h + q * (radius + width), h + p * (radius + width), col
		)


func setup():
	add_child(gym)
	add_child(studio)
	add_child(chair)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("132126")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e4ff")
	env.ambient_light_energy = .44 if hd else .30
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.ssao_enabled = hd
	env.ssao_intensity = 1.35
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var key = DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48, -32, 0)
	key.light_color = Color("ffe7d1")
	key.light_energy = .94 if hd else .59
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 12.
	key.shadow_caster_mask = 2
	add_child(key)
	light(Vector3(1.9, 2.2, -1.5), Color("74dbed"), 2.3, 4.)
	light(Vector3(-2, 2.4, 1.6), Color("ffdbac"), .66, 5.)
	light(Vector3(-2.6, 1.8, -1.9), Color("ff995d"), 1.5, 4.)
	var ground = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(22, .1, 18)
	ground.add_child(shape)
	ground.position.y = -.053
	add_child(ground)
	surface("herringbone_parquet", Vector3(0, -.004, 0), Vector2(22, 18), Vector2(6, 5), .74)
	get_child(-1).material_override.albedo_color = Color("716361")
	for i in 64:
		var p = Vector3(0, 2.45, -4).rotated(Vector3.UP, i * TAU / 64.)
		var basis = Basis(Vector3.UP, i * TAU / 64.)
		g.box(p, Vector3(.407, 5, .09), Color("26383c"), basis)
		g.box(p + basis.z * .06, Vector3(.012, 5, .025), ink, basis)
		g.box(p + basis.z * .06 - Vector3.UP * 2.3, Vector3(.42, .28, .065), ink, basis)
		if i % 4 == 2:
			glow.box(p + basis.z * .09, Vector3(.029, 3.8, .035), Color("94ddcd"), basis)
	g.tube(Vector3.DOWN * .015, Vector3.ZERO, 1.55, 1.55, Color("283137"), 112)
	ring(1.46, .002, .014, teal)
	ring(1.52, .002, .004, cream)
	for i in 120:
		var axis = Basis(Vector3.UP, i * TAU / 120.)
		g.box(
			axis.z * 1.38 + Vector3.UP * .003,
			Vector3(.009, .002, .11 if i % 10 == 0 else .037),
			cream if i % 10 == 0 else Color("627776"),
			axis
		)
	# Geometry for the stool is separate from the plinth.
	g.finish(studio, "Stage")
	glow.finish(studio, "Light strips", true)
	for i in [-1, 1]:
		for j in [-1, 1]:
			g.box(Vector3(i * .175, .205, j * .17), Vector3(.033, .41, .033), Color("8f5e40"))
	g.box(Vector3(0, .42, 0), Vector3(.48, .08, .43), Color("954c35"))
	g.finish(chair, "Bench")
	for side in [-1, 1]:
		g.box(Vector3(0, 2.4, side * 5), Vector3(18, 5, .16), Color("3c373b"))
		g.box(Vector3(0, .64, side * 4.88), Vector3(18, 1.28, .13), Color("1e323b"))
		for i in range(-8, 9):
			g.box(Vector3(i, .65, side * 4.8), Vector3(.021, 1.3, .02), ink)
		for i in [-2, -1, 1, 2]:
			var a = Vector3(2.7 * i, 2.58, side * 4.85)
			glow.box(a, Vector3(2.19, 2.24, .02), Color("c39e75"))
			for v in range(-2, 3):
				g.box(a + Vector3(v * .55, 0, -side * .04), Vector3(.055, 2.36, .065), ink)
				g.box(a + Vector3(0, v * .56, -side * .04), Vector3(2.24, .05, .065), ink)
		for h in [.57, .92, 1.27] if side < 0 else []:
			g.tube(
				Vector3(-5, h, side * 3.14),
				Vector3(5, h, side * 3.14),
				.022,
				.022,
				cream if h < 1. else Color("b43930")
			)
		for i in [-1, 1]:
			g.box(
				Vector3(i * 4.9, .8, side * 3.14),
				Vector3(.23, 1.6, .23),
				Color("832f2c") if i == 1 else Color("314965")
			)
		g.box(Vector3(0, .002, 3. * side), Vector3(10, .002, .039), cream)
		g.box(Vector3(side * 6, 2., 0), Vector3(.4, 4., 11.), Color("272c32"))
	g.box(Vector3(0, -.026, 0), Vector3(10, .052, 6.32), Color("374249"))
	ring(1.47, .004, .03, cream)
	ring(1.55, .004, .012, cream)
	g.finish(gym, "Ring")
	glow.finish(gym, "Windows", true)
	var sign = Label3D.new()
	sign.text = "VARSITY\nBOXING"
	sign.font = preload("res://art/LiberationSerif-Bold.ttf")
	sign.modulate = cream
	sign.font_size = 108
	sign.outline_size = 0
	sign.pixel_size = .0029
	sign.position = Vector3(0, 2.18, -4.81)
	gym.add_child(sign)
