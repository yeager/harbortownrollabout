extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"tree_spade")
	game._start_game()
	var job = game.tree_spade_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	var chassis: Node3D = job.machine.get_node("Truck chassis")
	_check_cab(chassis)
	preload("res://tests/municipal_steps.gd").check(job, chassis)
	assert(job.nearest_target() == 1)
	for i in 3:
		assert(job.trees[i].position.is_equal_approx(job.SOURCES[i] + Vector3.DOWN * job.PLANT_DEPTH))
	assert(job.blade_groups.size() == 3)
	var steel: MultiMeshInstance3D = job.carrier.get_node("Curved cutting blade")
	var arrays := steel.multimesh.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	assert(uv.size() == 42 and indices.size() == 180)
	assert(arrays[Mesh.ARRAY_TANGENT].size() == uv.size()*4)
	for i in range(0, indices.size(), 3):
		var a := uv[indices[i]]
		assert(absf((uv[indices[i+1]]-a).cross(uv[indices[i+2]]-a)) > .0001)
	var finish := steel.material_override as StandardMaterial3D
	assert(finish.normal_enabled and finish.normal_texture and finish.albedo_texture)
	assert(finish.roughness_texture and finish.metallic_texture)
	var points: int = game.delivery_points
	for index in [1,0,2]:
		job.machine.transform = Transform3D(Basis.IDENTITY, Vector3(job.SOURCES[index].x + (index-1)*.65,0,-15.7 + (index-1)*.40))
		game.replace_building_bound(job.machine_bound,job.machine.global_transform * job.HULL)
		for step in 50: job.advance(Vector2(0,1),.05)
		for step in 15: job.advance(Vector2.ZERO,.05)
		assert(absf(job.carrier.position.x + (index-1)*.65) < .001)
		assert(job.nearest_target() == index)
		job.operate()
		assert(job.operation == 1)
		for frame in 45:
			var before: Vector3 = job.trees[index].position
			job.advance(Vector2.ZERO,.05)
			_check_motion(job,index,frame,before,job.SOURCES[index])
		assert(job.carry_index == index)
		_check_blades(job,1)
		var carried: Dictionary = job.checkpoint()
		assert(job.restore(carried) and job.carry_index == index)
		_check_blades(job,1)
		for frame in 300:
			if job.nearest_target() == index: break
			job.advance(Vector2(0,1),.05)
		for frame in 30: job.advance(Vector2.ZERO,.05)
		assert(job.nearest_target() == index, "Reverse driving must reach the planting hole")
		job.operate()
		for frame in 45:
			var before: Vector3 = job.trees[index].position
			job.advance(Vector2.ZERO,.05)
			_check_motion(job,index,frame,before,job.TARGETS[index])
			if frame >= 21:
				assert(job.trees[index].position.is_equal_approx(job.TARGETS[index] + Vector3.DOWN*.35))
		_check_blades(job,0)
		assert(job.planted[index])
	assert(job.completed and game.delivery_points == points + 30)
	job.operate()
	assert(game.delivery_points == points + 30)
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished,false) and job.completed)
	for tree in job.trees:
		assert(is_equal_approx(tree.position.y,-.35))
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(job.carry_index == -1 and job.planted.count(true) == 0)
	for i in 3:
		assert(job.trees[i].position.is_equal_approx(job.SOURCES[i] + Vector3.DOWN * job.PLANT_DEPTH))
	print("TREE_SPADE_JOB_PASS driving digging planting reward restore reset")
	game._finish_quit(false)

func _check_blades(job: Node3D, closure: float) -> void:
	assert(job.blades.size() == 4)
	for blade: Node3D in job.blades:
		var rest: Vector3 = blade.get_meta("rest_position")
		var travel: Vector3 = blade.get_meta("down_offset")
		assert(blade.position.is_equal_approx(rest + travel * closure))
		var tip := blade.transform * Vector3(0,-.98,-.87)
		assert(is_equal_approx(Vector2(tip.x,tip.z).length(), .32 - closure*.24))

func _check_motion(job: Node3D, index: int, frame: int, before: Vector3, point: Vector3) -> void:
	for group in job.blade_groups:
		assert(group.multimesh.instance_count == 4)
		if DisplayServer.get_name() == "headless": continue
		for i in job.blades.size():
			var actual: Transform3D = group.multimesh.get_instance_transform(i)
			assert(actual.is_equal_approx(job.blades[i].transform * group.mount))
	var after: Vector3 = job.trees[index].position
	assert(absf(after.y - before.y) < .20, "Root ball must move continuously")
	assert(Vector2(after.x-before.x,after.z-before.z).length() < .13)
	if frame >= 10 and frame <= 28:
		var head: Vector3 = job.to_local(job.carrier.global_position)
		assert(Vector2(head.x-point.x,head.z-point.z).length() < .001)
		assert(Vector2(after.x-point.x,after.z-point.z).length() < .001)
	if frame >= 40:
		if job.carry_index >= 0:
			assert(is_zero_approx(job.carrier.position.x))
		else:
			var head: Vector3 = job.to_local(job.carrier.global_position)
			assert(Vector2(head.x-point.x,head.z-point.z).length() < .001)

func _check_cab(chassis: Node3D) -> void:
	var roof := chassis.get_node("Rounded cab roof") as MeshInstance3D
	var finish := roof.material_override as StandardMaterial3D
	assert(finish.uv1_triplanar and finish.normal_enabled and finish.roughness_texture)
	# Probe the rear wall, the former slit at each door and the front header.
	var targets := [Vector3(.32,1.54,-1.76), Vector3(-1.05,1.30,-2.62),
		Vector3(1.05,1.30,-2.62), Vector3(.32,2.904,-3.34)]
	for point: Vector3 in targets:
		var offset := Vector3.RIGHT * .16 if absf(point.x) > 1.0 else Vector3.BACK * .15
		var found := false
		for part: MeshInstance3D in chassis.find_children("*", "MeshInstance3D", false, false):
			var material := part.material_override as StandardMaterial3D
			if not material or material.albedo_color != finish.albedo_color:
				continue
			var faces := part.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				if Geometry3D.segment_intersects_triangle(point-offset, point+offset, part.transform * faces[i],
						part.transform * faces[i+1], part.transform * faces[i+2]) != null:
					found = true
					break
			if found:
				break
		assert(found, "Open cab panel at " + str(point))
