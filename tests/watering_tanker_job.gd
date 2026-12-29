extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"watering_tanker")
	game._start_game()
	var job = game.tanker_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	var chassis: Node3D = job.machine.get_node("Tanker chassis")
	var painted := 0
	for part in chassis.get_children():
		if not part is MeshInstance3D: continue
		var finish := part.material_override as StandardMaterial3D
		if not finish or finish.albedo_color != job.Model.PAINT: continue
		if part.name == "Rounded cab roof":
			assert(finish.uv1_triplanar and finish.normal_enabled and finish.roughness_texture)
			continue
		assert(finish.normal_enabled and finish.normal_texture)
		assert(finish.albedo_texture and finish.roughness_texture and finish.metallic == 0)
		var bounds: AABB = part.get_aabb()
		assert(bounds.end.y > 2.92 and bounds.position.y < 1.1)
		painted += 1
	assert(painted == 1)
	_check_steps(job, chassis)
	assert(job.wheels.size() == 6)
	for first in [0,3]:
		var front: Node3D = job.wheels[first]
		assert(front.get_parent() in job.knuckles)
		for index in [first+1,first+2]:
			var rear: Node3D = job.wheels[index]
			assert(rear.get_parent() == chassis and rear.get_child_count() == front.get_child_count())
			for i in front.get_child_count():
				assert(front.get_child(i).mesh == rear.get_child(i).mesh)
			var rest := rear.transform
			front.rotate_x(.2)
			assert(rear.transform == rest)
			front.rotate_x(-.2)
	var vessel := job.machine.find_child("Dished water tank", true, false) as MeshInstance3D
	assert(vessel != null and vessel.mesh.get_surface_count() == 1)
	var arrays := vessel.mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bands := [false, false]
	for i in colors.size():
		if colors[i].r < .5: continue
		var z := vertices[i].z
		var side := 0 if z < 0 else 1
		assert(absf(z - [-.75, 2.52][side]) < .065)
		bands[side] = true
	assert(bands.all(func(found): return found), "Both restraints must sit above their saddles")
	var home: Vector3 = job.machine.position
	job.set_spray(true)
	for frame in 30: job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.distance_to(home) > .3)
	assert(job.moisture.count(255) > 0, "Rear fans must water while driving")
	job.toggle_mode()
	assert(job.gun_mode)
	_check_targets(job)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving and job.spraying)
	_check_stream(job)
	for x in [-4.0,0.0,4.0]:
		job.machine.transform = Transform3D(Basis.IDENTITY,Vector3(x,0,-1))
		game.replace_building_bound(job.machine_bound,job.machine.global_transform * job.HULL)
		for frame in 160:
			if job.completed: break
			job.advance(Vector2.ZERO,.1)
	assert(job.completed, "The gun must reach the entire nursery")
	var points: int = game.delivery_points
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished,false) and job.completed)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and job.moisture.count(255) == 0)
	print("WATERING_TANKER_JOB_PASS driving fans gun coverage restore reset")
	game._finish_quit(false)

func _check_targets(job: Node3D) -> void:
	var pose: Transform3D = job.machine.transform
	var moisture: PackedByteArray = job.moisture
	var rng := RandomNumberGenerator.new()
	rng.seed = 293
	for wet in [0.0, .5, .95, 1.0]:
		for sample in 32:
			job.moisture = moisture.duplicate()
			for i in moisture.size():
				job.moisture[i] = 255 if rng.randf() < wet else 0
			job.machine.position = Vector3(rng.randf_range(-18,18),0,rng.randf_range(-10,10))
			var origin := job.to_local(job.turret.global_position)
			var best := Vector3.INF
			var distance := 11.0
			for z in job.HEIGHT:
				for x in job.WIDTH:
					if job.moisture[z*job.WIDTH+x]: continue
					var point := Vector3((x+.5)*job.CELL-job.HALF.x,0,(z+.5)*job.CELL-job.HALF.y)
					var d := Vector2(point.x-origin.x,point.z-origin.z).length()
					if d > 1.2 and d < distance:
						distance = d
						best = point
			assert(job._spray_target() == best)
	job.moisture = moisture
	job.machine.transform = pose

func _check_stream(job: Node3D) -> void:
	if DisplayServer.get_name() == "headless": return
	for heading in [0.0, 1.65, -1.65, 0.0]:
		if heading != 0.0 or job.turret.rotation.y != 0.0:
			job.turret.rotation.y = heading
			job._draw_spray()
		var origin := job.to_local(job.tip.global_position)
		var direction: Vector3 = job.global_basis.inverse() * job.tip.global_basis.z
		var forward := Vector3(direction.x,0,direction.z).normalized()
		var reach := 0.0
		for i in 60:
			var drop: Vector3 = job.spray_mesh.multimesh.get_instance_transform(i).origin
			var along := (drop-origin).dot(forward)
			assert(along > -.001, "Water behind barrel")
			reach = maxf(reach,along)
		assert(reach > 5.0)

func _check_steps(job: Node3D, chassis: Node3D) -> void:
	# Find the outer edge of each steel tread in the merged truck geometry.
	var step_front := [INF, INF]
	for part in chassis.get_children():
		if not part is MeshInstance3D: continue
		var finish := part.material_override as StandardMaterial3D
		if not finish or finish.albedo_color != job.Model.STEEL: continue
		for point: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p: Vector3 = part.transform * point
			if absf(p.x) < 1.20 or p.y > .80 or p.y < .65 or p.z > -1.5: continue
			var index := 0 if p.x < 0 else 1
			step_front[index] = minf(step_front[index],p.z)
	for side in 2:
		assert(is_finite(step_front[side]))
		var wheel: Node3D = job.wheels[side*3]
		var knuckle: Node3D = wheel.get_parent()
		for part: MeshInstance3D in wheel.get_children():
			for point: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = part.transform * point
				# At any wheel rotation, the radial distance bounds longitudinal reach.
				var radius := Vector2(p.y,p.z).length()
				assert(knuckle.position.y + radius < 1.11)
				# The vertex distance bounds rearward travel for every steering angle.
				assert(knuckle.position.z + p.length() + .045 < step_front[side])
