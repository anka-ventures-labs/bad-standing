extends Node3D
const Batch = preload("res://scripts/geometry.gd")
var owner_game
var items = []
var tables = []
var grabs = 0
var cooldown = 0.


func build(game):
	owner_game = game
	for point in [
		Vector3(-5.62, 0., .24),
		Vector3(5.55, 0., .12),
		Vector3(3.45, 0., 3.73),
		Vector3(-3.45, 0., 4.3),
		Vector3(2.94, 0., -9.89)
	]:
		tables.append(point)
		var b = Batch.new()
		b.tube(point, point + Vector3.UP * .085, .36, .28, Color("331d1e"), 28)
		b.tube(point, point + Vector3.UP * .94, .069, .054, Color("e4b05a"), 16)
		b.tube(point + Vector3.UP * .87, point + Vector3.UP * .95, .61, .62, Color("552318"), 40)
		b.tube(point + Vector3.UP * .95, point + Vector3.UP * .97, .62, .62, Color("c2924a"), 40)
		b.tube(point + Vector3.UP * .97, point + Vector3.UP * .99, .617, .617, Color("511c16"), 40)
		b.finish(self, "CocktailTable")
		game.room.solid(point + Vector3.UP * .49, Vector3(.98, .99, .98))
		for j in 4:
			var a = j * TAU / 4. + .36
			bottle(point + Vector3(.34 * cos(a), 1.01, .34 * sin(a)), j == 2)
	for i in 6:
		bottle(Vector3(3.47 + i * .53, 1.24, -4.48), i % 3 == 0)


func bottle(at, green = false):
	var item = RigidBody3D.new()
	item.mass = .38 if green else .13
	item.collision_layer = 8
	item.collision_mask = 1 | 2 | 8
	item.physics_material_override = PhysicsMaterial.new()
	item.physics_material_override.bounce = .26
	item.physics_material_override.friction = .71
	var c = CollisionShape3D.new()
	var h = .297 if green else .151
	c.shape = CylinderShape3D.new()
	c.shape.radius = .049
	c.shape.height = h
	item.add_child(c)
	item.position = at + Vector3.UP * h * .5
	var g = Batch.new()
	if green:
		g.tube(Vector3.DOWN * .148, Vector3.UP * .047, .053, .053, Color("185137"), 16)
		g.tube(Vector3.UP * .047, Vector3.UP * .09, .053, .019, Color("185137"), 16)
		g.tube(Vector3.UP * .09, Vector3.UP * .148, .019, .019, Color("164137"), 16)
		g.tube(Vector3.DOWN * .104, Vector3.UP * .008, .054, .054, Color("dfbc79"), 16)
	else:
		g.tube(Vector3.DOWN * .073, Vector3.UP * .068, .042, .061, Color("ac1023"), 20)
		g.tube(Vector3.UP * .068, Vector3.UP * .075, .062, .062, Color("f4d9c1"), 20)
		g.tube(Vector3.UP * .075, Vector3.UP * .076, .054, .054, Color("64210e"), 20)
	g.finish(item, "Glass")
	add_child(item)
	item.contact_monitor = true
	item.max_contacts_reported = 3
	item.body_entered.connect(contact.bind(item))
	items.append(item)
	if items.size() > 52:
		items.pop_front().queue_free()
	return item


func contact(body, item):
	if item.linear_velocity.length() < 2.4 or owner_game.clock < 1. or cooldown > 0.:
		return
	cooldown = .13
	owner_game.sound.play("block")
	if (
		body is CharacterBody3D
		and body != owner_game.hero
		and item.get_meta("thrown", false)
		and owner_game.phase == "party"
	):
		item.set_meta("thrown", false)
		if body == owner_game.grant or body == owner_game.kit:
			owner_game.provoked = true
		else:
			body.toss = 1.
		owner_game.speak(body.nickname, "What the fuck, man?", 1.7)


func toss(actor, dir):
	var item = bottle(actor.position + Vector3.UP * 1.39 + dir * .52)
	item.add_collision_exception_with(actor)
	item.set_meta("thrown", true)
	item.continuous_cd = true
	item.linear_velocity = dir * 8. + Vector3.UP * 2.26
	item.angular_velocity = Vector3(3, 2, 11)
	actor.toss = 1.
	owner_game.sound.play("swish")
	return item


func _physics_process(dt):
	cooldown -= dt
