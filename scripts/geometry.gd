extends RefCounted
## Static scenery is grouped by district. Each batch has one material and draw call.
var vert := PackedVector3Array()
var norm := PackedVector3Array()
var cols := PackedColorArray()
var frame := Transform3D.IDENTITY


func tri(a: Vector3, b: Vector3, c: Vector3, col: Color):
	var n := frame.basis * (b - a).cross(c - a).normalized()
	vert.append(frame * a)
	vert.append(frame * c)
	vert.append(frame * b)
	for i in 3:
		norm.append(n)
		cols.append(col)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color):
	tri(a, b, c, col)
	tri(a, c, d, col)


func box(p: Vector3, size: Vector3, col: Color, rot := Basis.IDENTITY):
	var x := rot.x * size.x * .5
	var y := rot.y * size.y * .5
	var z := rot.z * size.z * .5
	quad(p - x - y + z, p + x - y + z, p + x + y + z, p - x + y + z, col)
	quad(p + x - y - z, p - x - y - z, p - x + y - z, p + x + y - z, col)
	quad(p + x - y + z, p + x - y - z, p + x + y - z, p + x + y + z, col)
	quad(p - x - y - z, p - x - y + z, p - x + y + z, p - x + y - z, col)
	quad(p - x + y + z, p + x + y + z, p + x + y - z, p - x + y - z, col)
	quad(p - x - y - z, p + x - y - z, p + x - y + z, p - x - y + z, col)


func beam(a: Vector3, b: Vector3, w: float, depth: float, col: Color):
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK if abs(y.z) < .99 else Vector3.RIGHT).normalized()
	box((a + b) * .5, Vector3(w, a.distance_to(b), depth), col, Basis(x, y, x.cross(y)))


func tube(a: Vector3, b: Vector3, r: float, s: float, col: Color, sides := 8, ratio := 1.0):
	var dir := (b - a).normalized()
	var x := dir.cross(Vector3.BACK if abs(dir.z) < .99 else Vector3.RIGHT).normalized()
	var z := x.cross(dir) * ratio
	var prev := x
	for i in sides:
		var t := TAU * (i + 1) / sides
		var v := x * cos(t) + z * sin(t)
		if r > 0:
			tri(a, a + prev * r, a + v * r, col)
			tri(a + prev * r, b + prev * s, a + v * r, col)
		if s > 0:
			tri(b, b + v * s, b + prev * s, col)
			tri(b + prev * s, b + v * s, a + v * r, col)
		prev = v


func orb(p: Vector3, r: Vector3, col: Color, sides := 8, rings := 5, jitter := 0.0):
	var row := []
	for j in rings + 1:
		var lat := PI * (float(j) / rings - .5)
		var next := []
		for i in sides:
			var lon := TAU * (i + .33 * (j % 2)) / sides
			var v := Vector3(cos(lon) * cos(lat), sin(lat), sin(lon) * cos(lat))
			next.append(
				(
					p
					+ (
						r
						* v
						* (
							1.0 + randf_range(-jitter, jitter)
							if jitter > 0 and j > 0 and j < rings
							else 1.0
						)
					)
				)
			)
		if j:
			for i in sides:
				if j < rings:
					tri(row[i - 1], next[i - 1], next[i], col)
				if j > 1:
					tri(row[i - 1], next[i], row[i], col)
		row = next


func finish(parent: Node3D, title: String, flat := false) -> MeshInstance3D:
	var surface := []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vert
	surface[Mesh.ARRAY_NORMAL] = norm
	surface[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if flat:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.surface_set_material(0, mat)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.name = title
	parent.add_child(node)
	vert = PackedVector3Array()
	norm = PackedVector3Array()
	cols = PackedColorArray()
	return node
