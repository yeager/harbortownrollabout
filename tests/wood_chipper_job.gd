extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"wood_chipper")
	game._start_game()
	var job = game.wood_chipper_job
	_check_steps(job)
	assert(job.driving and job.pose_allowed(job.machine.transform))
	assert(job.nearest_bundle() == 1)
	var home: Vector3 = job.machine.position
	for frame in 20: job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.distance_to(home) > .3)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving)
	# Recovery during the discharge tail must put all timber back on the ground.
	job.machine.position = home
	job.drive_speed = 0
	job.feed_bundle()
	job.advance(Vector2.ZERO,2.25)
	assert(job.piles[1].visible and job.piles[1].scale.x < 1)
	assert(not job.bundles[1].visible)
	assert(job.leave(true))
	assert(job.bundles[1].visible and not job.piles[1].visible)
	assert(job.bundles[1].transform.is_equal_approx(Transform3D(Basis.IDENTITY,job.LOGS[1])))
	assert(not job.chip_stream.visible and not job.chip_audio.playing)
	assert(job.restore(saved) and job.driving)
	for index in 3:
		job.machine.transform = Transform3D(Basis.IDENTITY, Vector3(job.LOGS[index].x,0,-4.55))
		game.replace_building_bound(job.machine_bound,job.machine.global_transform * job.HULL)
		assert(job.nearest_bundle() == index)
		job.feed_bundle()
		assert(job.feeding == index and not job.chip_stream.visible)
		# Both contact surfaces must pull wood toward the rotor at local -Z.
		var lower: Basis = job.rollers[0].basis
		var upper: Basis = job.rollers[1].basis
		job.advance(Vector2.ZERO,.05)
		assert((job.rollers[0].basis * lower.inverse() * Vector3.UP).z < -.3)
		assert((job.rollers[1].basis * upper.inverse() * Vector3.DOWN).z < -.3)
		for frame in 54:
			job.advance(Vector2.ZERO,.05)
			if frame == 18: assert(not job.chip_stream.visible)
			if frame == 20:
				var throat: Vector3 = (job.rollers[0].global_position + job.rollers[1].global_position)*.5
				var local: Vector3 = job.bundles[index].to_local(throat)
				assert(absf(local.z) < .825 and absf(local.y-.19) < .001)
				for roller in job.rollers:
					var centre: Vector3 = job.bundles[index].to_local(roller.global_position)
					assert(absf(centre.y-.19) > .17 + Vector2(.1825,.035).length())
			if frame == 30:
				assert(job.chip_stream.visible and not job.piles[index].visible)
				assert(job.launch_point.distance_to(job.to_local(job.discharge.global_position)) < .001)
				assert(job.chip_stream.multimesh.visible_instance_count in range(1,28))
			if frame == 43:
				assert(job.piles[index].visible and job.piles[index].scale.x < 1)
			if frame == 39: assert(not job.bundles[index].visible and job.chip_stream.visible)
		assert(job.piles[index].scale.is_equal_approx(Vector3.ONE))
		assert(job.processed[index] and not job.chip_stream.visible)
	assert(job.completed)
	var points: int = game.delivery_points
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished,false) and job.completed)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and job.processed.count(true) == 0)
	print("WOOD_CHIPPER_JOB_PASS driving feeding discharge restore reset")
	game._finish_quit(false)

func _check_steps(job) -> void:
	var chassis: Node3D = job.machine.get_node("Chipper truck chassis")
	var roof: MeshInstance3D = chassis.get_node("Rounded cab roof")
	assert(roof.material_override.uv1_triplanar and roof.material_override.normal_enabled)
	assert(job.knuckles.size() == 2)
	for pivot: Node3D in job.knuckles:
		var step_front := INF
		for part: MeshInstance3D in chassis.find_children("*", "MeshInstance3D", false, false):
			for vertex: Vector3 in part.mesh.get_faces():
				var p := part.transform * vertex
				if signf(pivot.position.x)*p.x > 1.2 and absf(p.y-.665) < .001 and p.z < -1.0:
					step_front = minf(step_front, p.z)
		assert(is_finite(step_front))
		for angle in [-.48, .48, 0.0]:
			job.steering = angle
			job._pose_steering()
			var meshes := pivot.find_children("*", "MeshInstance3D", true, false)
			assert(not meshes.is_empty())
			for mesh: MeshInstance3D in meshes:
				var bounds: AABB = (chassis.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
				assert(bounds.end.z + .05 < step_front)
