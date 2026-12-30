extends "res://tools/review_quay_residents.gd"

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		printerr("Supply the absolute directory containing the three rest GLBs.")
		quit(2)
		return
	var passed := true
	for i in COATS.size():
		var model := _candidate(args[0].path_join(COATS[i] + "-rest.glb"), 15 if i == 0 else 65)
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
		model.free()
	quit(0 if passed else 1)

func _measure(body: MeshInstance3D, gait: RefCounted, speed: float) -> bool:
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
	for frame in range(ceili(2 * gait.STRIDE / speed * 60)):
		var distance := frame * speed / 60
		gait.pose_at(distance)
		for j in matrices.size():
			var bone := body.skin.get_bind_bone(j)
			matrices[j] = gait.rig.get_bone_global_pose(bone) * body.skin.get_bind_pose(j)
		var lows := [INF, INF]
		for i in samples:
			var point := Vector3.ZERO
			for j in range(i * 4, i * 4 + 4):
				point += (matrices[indices[j]] * vertices[i]) * weights[j]
			var side := int(vertices[i].x > 0)
			lows[side] = minf(lows[side], point.y)
			var phase := fposmod(distance / gait.STRIDE + .5 * side, 1)
			if phase > gait.STANCE:
				anchors.erase(i)
			elif vertices[i].y < .03:
				point.z -= distance
				if not anchors.has(i):
					anchors[i] = point
				slip = maxf(slip, point.distance_to(anchors[i]))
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
	print(speed, " m/s slip ", slip, " sink ", sink, " hover ", hover, " stretch ", stretch, " clearance ", clearance, " knee step ", knee_step)
	return slip < .001 and sink < .001 and hover < .001 and stretch < .001 \
			and clearance.min() > .07 and knee_step < .06
