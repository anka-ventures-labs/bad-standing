extends RefCounted
## Skeleton adapter for the Wanderlust packed pose format. t is a normalized phase.
static var clips = {}
static var bytes = {}
static var recent = []
var sk: Skeleton3D
var maps = {}
var rest = []
var lead = ""
var root_id = 0
var sides = []
var finger_joints = []


func _init(s: Skeleton3D):
	sk = s
	if clips.is_empty():
		for file in ["social", "boxing"]:
			clips.merge(
				JSON.parse_string(FileAccess.get_file_as_string("res://motion/" + file + ".json"))
			)
		var src = JSON.parse_string(FileAccess.get_file_as_string("res://cast/rocketbox.json"))
		for key in src.clips:
			var item = src.clips[key]
			item.group = (
				"Movement"
				if key.ends_with("run") or key.ends_with("walk")
				else ("Seat" if key.ends_with("sit") else "Idle")
			)
			item.actor = key[0]
			item.title = key.substr(2).capitalize()
			item.legacy = true
			clips[key] = item
	root_id = sk.find_bone("Bip01")
	for i in sk.get_bone_count():
		rest.append(sk.get_bone_rest(i).basis.get_rotation_quaternion())
		if "Finger" in str(sk.get_bone_name(i)):
			finger_joints.append(i)
	for s2 in ["L", "R"]:
		var p = "Bip01 " + s2 + " "
		sides.append(
			[sk.find_bone(p + "Forearm"), sk.find_bone(p + "Hand"), sk.find_bone(p + "Finger2")]
		)


static func get_data(key):
	if not bytes.has(key):
		if recent.size() >= 26:
			bytes.erase(recent.pop_front())
		var path = (
			("res://cast/" if clips[key].has("legacy") else "res://motion/")
			+ "clip_"
			+ key
			+ ".bin"
		)
		var buf = FileAccess.get_file_as_bytes(path)
		if buf.size() < 8:
			return buf
		var n = buf.decode_u32(0)
		var b = buf.decode_u32(4)
		if (
			n != clips[key].frames
			or b != clips[key].bones.size()
			or buf.size() != 8 + n * (12 + b * 8)
		):
			push_error("Invalid motion " + key)
			return PackedByteArray()
		bytes[key] = buf
		recent.append(key)
	return bytes[key]


static func quat(buf: PackedByteArray, i: int) -> Quaternion:
	return (
		Quaternion(
			buf.decode_s16(i), buf.decode_s16(i + 2), buf.decode_s16(i + 4), buf.decode_s16(i + 6)
		)
		. normalized()
	)


static func vec(buf: PackedByteArray, i: int):
	return Vector3(buf.decode_float(i), buf.decode_float(i + 4), buf.decode_float(i + 8))


func apply(key, t, w = 1., upper = false):
	if w <= .0001 or not clips.has(key):
		return
	var buf: PackedByteArray = get_data(key)
	if buf.is_empty():
		return
	var n = buf.decode_u32(0)
	var b = buf.decode_u32(4)
	if not maps.has(key):
		var mapping = []
		for name in clips[key].bones:
			mapping.append(sk.find_bone(name))
		maps[key] = mapping
	var f = clampf(t, 0., 1.) * (n - 1)
	var a = mini(int(f), n - 2)
	var q = f - a
	var off = 8 + n * 12 + a * b * 8
	for j in b:
		var i = maps[key][j]
		if i < 0:
			continue
		if upper and (i < 2 or i >= 73):
			continue
		var rot = quat(buf, off + j * 8).slerp(quat(buf, off + (b + j) * 8), q)
		sk.set_bone_pose_rotation(i, rot if w >= 1 else sk.get_bone_pose_rotation(i).slerp(rot, w))
	if not upper:
		var r = vec(buf, 8 + a * 12).lerp(vec(buf, 20 + a * 12), q)
		sk.set_bone_pose_position(root_id, sk.get_bone_pose_position(root_id).lerp(r, w))


func angle(side):
	var a = point(side[0])
	var b = point(side[1])
	return rad_to_deg((b - a).angle_to(point(side[2]) - b))


func point(i):
	return sk.get_bone_global_pose(i).origin


func ease_hands(limit = 29., release = 0.):
	for side in sides:
		var b = point(side[1])
		var a = (b - point(side[0])).normalized()
		var c = (point(side[2]) - b).normalized()
		var bend = rad_to_deg(c.angle_to(a))
		if bend <= limit:
			continue
		var delta = Quaternion.IDENTITY.slerp(Quaternion(c, a), 1. - limit / bend)
		var joint = sk.get_bone_global_pose(side[1])
		var parent = sk.get_bone_global_pose(side[0])
		sk.set_bone_pose_rotation(
			side[1],
			(
				(parent.basis.inverse() * Basis(delta) * joint.basis)
				. orthonormalized()
				. get_rotation_quaternion()
			)
		)
	if release > 0:
		for i in finger_joints:
			sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i).slerp(rest[i], release))


func reset():
	sk.reset_bone_poses()


func snapshot():
	var q = []
	for i in rest.size():
		q.append(sk.get_bone_pose_rotation(i))
	q.append(point(root_id))
	return q


func mix_from(q, w):
	if w <= 0 or q.is_empty():
		return
	for i in rest.size():
		sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i).slerp(q[i], w))
	sk.set_bone_pose_position(root_id, point(root_id).lerp(q.back(), w))


## Build a native AnimationLibrary for an existing AnimationPlayer or AnimationTree.
## The path is relative to the player's root_node. Build only required actions.
func make_library(keys: Array, skeleton_path: NodePath, loops: Array = []) -> AnimationLibrary:
	var result = AnimationLibrary.new()
	for k in keys:
		var data: PackedByteArray = get_data(k)
		if data.is_empty():
			continue
		var info = clips[k]
		var n = int(info.frames)
		var count = info.bones.size()
		var offset = 8 + 12 * n
		var anim = Animation.new()
		anim.length = info.duration
		anim.step = info.duration / (n - 1)
		if k in loops:
			anim.loop_mode = Animation.LOOP_LINEAR
		var root_track = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(root_track, NodePath(str(skeleton_path) + ":Bip01"))
		for i in n:
			anim.position_track_insert_key(
				root_track, info.duration * i / (n - 1), vec(data, 8 + 12 * i)
			)
		for j in count:
			var name = info.bones[j]
			if sk.find_bone(name) < 0:
				continue
			var track = anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track, NodePath(str(skeleton_path) + ":" + name))
			for i in n:
				anim.rotation_track_insert_key(
					track, info.duration * i / (n - 1), quat(data, offset + 8 * (i * count + j))
				)
		result.add_animation(k, anim)
	return result
