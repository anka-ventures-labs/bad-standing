extends PhysicalBoneSimulator3D
## Build collision volumes from the avatar's actual rest lengths, in skeleton space.
var bones = {}
var live = false
var sk: Skeleton3D


func attach(skeleton):
	sk = skeleton
	skeleton.add_child(self)
	for spec in [
		[1, 2, .132, 10.],
		[2, 4, .125, 9.],
		[4, 5, .155, 16.],
		[6, -1, .111, 5.],
		[36, 37, .063, 3.],
		[37, 38, .053, 2.],
		[55, 56, .063, 3.],
		[56, 57, .053, 2.],
		[73, 74, .092, 7.],
		[74, 75, .069, 4.],
		[77, 78, .092, 7.],
		[78, 79, .069, 4.]
	]:
		var idx = spec[0]
		var bone = PhysicalBone3D.new()
		bone.bone_name = sk.get_bone_name(idx)
		bone.name = "Body" + str(idx)
		bone.mass = spec[3]
		bone.angular_damp = 3.2
		bone.linear_damp = .21
		bone.collision_layer = 16
		bone.collision_mask = 1 | 8
		var tr = sk.get_bone_global_rest(idx)
		var d = tr.basis.inverse() * Vector3.UP * .11
		if spec[1] >= 0:
			d = tr.affine_inverse() * sk.get_bone_global_rest(spec[1]).origin
		var shape = CollisionShape3D.new()
		shape.shape = CapsuleShape3D.new()
		shape.shape.radius = spec[2]
		shape.shape.height = maxf(2. * spec[2], d.length() + .045)
		shape.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
		bone.add_child(shape)
		bone.body_offset = Transform3D(Basis.IDENTITY, d * .5)
		if idx != 1:
			bone.joint_type = PhysicalBone3D.JOINT_TYPE_CONE
			bone.set("joint_constraints/swing_span", 24. if idx in [2, 4, 6] else 55.)
			bone.set("joint_constraints/twist_span", 20. if idx in [2, 4, 6] else 45.)
		add_child(bone)
		bones[idx] = bone
	physical_bones_stop_simulation()


func launch(direction):
	if live:
		return
	influence = 1.
	live = true
	physical_bones_start_simulation()
	for idx in bones:
		var bone = bones[idx]
		var strength = 4.1 if idx in [4, 6, 36, 55] else (.45 if idx >= 73 else 1.55)
		bone.linear_velocity = direction * strength + Vector3.UP * .28


func recover():
	if not live:
		return
	live = false
	physical_bones_stop_simulation()
