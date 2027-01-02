extends "res://tools/review_quay_residents.gd"

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		printerr("Supply the absolute directory containing the three rest GLBs.")
		quit(2)
		return
	var passed := true
	for i in COATS.size():
		var model := Cast._candidate(args[0].path_join(COATS[i] + "-rest.glb"), 15 if i == 0 else 65)
		if not model:
			quit(1)
			return
		root.add_child(model)
		var gait := preload("res://tools/quay_resident_gait.gd").new()
		if not gait.setup(model.find_children("*", "Skeleton3D", true, false)[0]) \
				or not gait.fit_shoes(model.find_children("*", "MeshInstance3D", true, false)[0]):
			quit(1)
			return
		for speed in [1.15, 1.25, 1.60]:
			if not _measure(model.find_children("*", "MeshInstance3D", true, false)[0], gait, speed):
				passed = false
			for direction in [-1, 1]:
				if not _continuous(gait, speed, direction):
					passed = false
				if not _measure(model.find_children("*", "MeshInstance3D", true, false)[0], gait, speed, direction):
					passed = false
		model.free()
	quit(0 if passed else 1)

# Probe either side of every join, including the fingers and head.
func _continuous(gait: RefCounted, speed: float, direction: int) -> bool:
	var duration: float = gait.STRIDE * .5 / speed
	for time in [-duration, 0.0, gait.TURN_SECONDS, gait.TURN_SECONDS + duration]:
		# A matching pose can still hide an abrupt change in lateral speed.
		var lateral: Array[float] = []
		for sample in [-.001, 0.0, .001]:
			var root_pose: Transform3D = gait.turnaround(time + sample, speed, direction)
			var pelvis: Vector3 = root_pose * gait.rig.get_bone_global_pose(gait.hips).origin
			lateral.append(pelvis.x)
		var jump := absf(lateral[2] - 2 * lateral[1] + lateral[0]) / .001
		if jump > .01:
			printerr("Lateral hip velocity changed by ", jump, " m/s at ", time)
			return false
		var before: Array[Transform3D] = []
		var actor: Transform3D = gait.turnaround(time - .000001, speed, direction)
		for bone in gait.rig.get_bone_count():
			before.append(actor * gait.rig.get_bone_global_pose(bone))
		actor = gait.turnaround(time + .000001, speed, direction)
		for bone in before.size():
			var after: Transform3D = actor * gait.rig.get_bone_global_pose(bone)
			if before[bone].origin.distance_to(after.origin) > .0001 or not before[bone].basis.is_equal_approx(after.basis):
				printerr("Pose jump at ", time, " s on ", gait.rig.get_bone_name(bone))
				return false
	return true

func _measure(body: MeshInstance3D, gait: RefCounted, speed: float, direction := 0) -> bool:
	var arrays := body.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var samples: Array[int] = []
	for i in vertices.size():
		if vertices[i].y < .16:
			samples.append(i)
	var matrices: Array[Transform3D] = []
	matrices.resize(body.skin.get_bind_count())
	var slip := 0.0
	var sink := 0.0
	var hover := 0.0
	var stretch := 0.0
	var last_knee := [Vector3.ZERO, Vector3.ZERO]
	var knee_step := 0.0
	var anchors := {}
	var clearance := [0.0, 0.0]
	var gap := INF
	var pivot_frames := roundi(gait.TURN_SECONDS * 60)
	var frames := pivot_frames + 121 if direction else ceili(2 * gait.STRIDE / speed * 60)
	for frame in frames:
		var distance := frame * speed / 60
		var yaw := 0.0
		var travel := -distance
		var pivot_frame := frame - 60
		var departing := pivot_frame > pivot_frames
		var away := maxf(-pivot_frame, pivot_frame - pivot_frames) / 60
		var duration: float = gait.STRIDE * .5 / speed
		if direction:
			var actor: Transform3D = gait.turnaround(pivot_frame / 60.0, speed, direction)
			yaw = actor.basis.get_euler().y
			travel = actor.origin.z
			if pivot_frame == pivot_frames and not is_equal_approx(absf(yaw), PI):
				return false
			var stride: float = maxf(0, away - duration) * speed
			distance = gait.JOIN_PHASE * gait.STRIDE + (stride if departing else -stride)
		else:
			gait.pose_at(distance)
		for j in matrices.size():
			var bone := body.skin.get_bind_bone(j)
			matrices[j] = gait.rig.get_bone_global_pose(bone).rotated(Vector3.UP, yaw) * body.skin.get_bind_pose(j)
		var lows := [INF, INF]
		var edges := [-INF, INF]
		for i in samples:
			var point := Vector3.ZERO
			for j in range(i * 4, i * 4 + 4):
				point += (matrices[indices[j]] * vertices[i]) * weights[j]
			var side := int(vertices[i].x > 0)
			if vertices[i].y < .10:
				var lateral := point.rotated(Vector3.UP, -yaw).x
				edges[side] = minf(edges[side], lateral) if side else maxf(edges[side], lateral)
			lows[side] = minf(lows[side], point.y)
			var phase := fposmod(distance / gait.STRIDE + .5 * side, 1)
			var airborne: bool = phase > gait.STANCE
			if direction and away <= 0:
				airborne = pivot_frame % 18 != 0 and side == (floori(pivot_frame / 18.0) + int(direction < 0)) % 2
			elif direction and away < duration:
				airborne = side == (0 if departing else 1)
			if airborne:
				anchors.erase(i)
			elif vertices[i].y < .03:
				point.z += travel
				if not anchors.has(i):
					anchors[i] = point
				slip = maxf(slip, point.distance_to(anchors[i]))
		gap = minf(gap, edges[1] - edges[0])
		hover = maxf(hover, minf(lows[0], lows[1]))
		for side in 2:
			var hip: Vector3 = gait.rig.get_bone_global_pose(gait.thighs[side]).origin
			var knee: Vector3 = gait.rig.get_bone_global_pose(gait.shins[side]).origin
			var ankle: Vector3 = gait.rig.get_bone_global_pose(gait.feet[side]).origin
			if not knee.is_finite() or knee.z >= hip.lerp(ankle, (hip.y - knee.y) / (hip.y - ankle.y)).z:
				printerr("Invalid knee at frame ", frame)
				return false
			if frame:
				knee_step = maxf(knee_step, knee.distance_to(last_knee[side]))
			last_knee[side] = knee
			sink = maxf(sink, -lows[side])
			clearance[side] = maxf(clearance[side], lows[side])
			for bone in [gait.shins[side], gait.feet[side]]:
				var change: float = gait.rig.get_bone_pose(bone).origin.length() - gait.rig.get_bone_rest(bone).origin.length()
				stretch = maxf(stretch, absf(change))
	print("Minimum lateral shoe gap ", gap)
	print(speed, " m/s turn ", direction, " slip ", slip, " sink ", sink, " hover ", hover, " stretch ", stretch, " clearance ", clearance, " knee step ", knee_step)
	return gap > .02 and slip < .001 and sink < .001 and hover < .001 and stretch < .001 \
			and clearance.min() > .07 and knee_step < .06
