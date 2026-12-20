extends SceneTree


func _initialize():
	var a = load("res://cast/m08.glb").instantiate()
	var s = a.find_children("*", "Skeleton3D", true, false)[0]
	var r = []
	for i in s.get_bone_count():
		var t = s.get_bone_rest(i)
		var q = t.basis.get_rotation_quaternion()
		var p = s.get_bone_global_rest(i).origin
		print(i, " ", s.get_bone_name(i), " ", p)
		r.append(
			[
				str(s.get_bone_name(i)),
				s.get_bone_parent(i),
				[t.origin.x, t.origin.y, t.origin.z],
				[q.x, q.y, q.z, q.w]
			]
		)
	FileAccess.open("res://tools/rig.json", FileAccess.WRITE).store_string(JSON.stringify(r))
	a.free()
	quit()
