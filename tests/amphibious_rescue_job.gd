extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"amphibious_rescue")
	game._start_game()
	var job = game.amphibious_rescue_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	assert(job.banks.size() == 2)
	var floating := job.marker.get_node("Life ring") as MeshInstance3D
	var recovered := job.carried_marker.get_node("Life ring") as MeshInstance3D
	assert(floating.mesh == recovered.mesh)
	assert(floating.get_node("Grab line").mesh == recovered.get_node("Grab line").mesh)
	assert(floating.mesh.material.roughness_texture != null)
	var sling := job.machine.get_node("Rescue hull chassis/Rescue stretcher/Stretcher sling") as MeshInstance3D
	var contact := recovered.to_global(Vector3.UP * recovered.get_aabb().position.y)
	var support := sling.to_global(Vector3.UP * sling.get_aabb().end.y)
	assert(contact.distance_to(support) < .001)
	var line := recovered.get_node("Grab line") as MeshInstance3D
	assert(line.get_aabb().end.z <= .46 - .075 * .5)
	assert(line.get_aabb().position.z >= -.46 + .075 * .5)
	assert(job.marker.visible and not job.carried_marker.visible)
	var chassis: Node3D = job.machine.get_node("Rescue hull chassis")
	assert(chassis.find_children("*","MultiMeshInstance3D",false,false).size() == 4)
	var hull: MeshInstance3D = chassis.get_node("Dished watertight hull")
	assert(hull.material_override.normal_enabled and hull.material_override.roughness_texture)
	var graphical := DisplayServer.get_name() != "headless"
	for bank in job.banks:
		assert(bank.meshes.size() == 2)
		var radius := 0.0
		var outside := 0.0
		for i in bank.meshes.size():
			var instances: MultiMesh = bank.meshes[i]
			assert(instances.instance_count == 4)
			var pose: Transform3D = bank.offsets[i]
			for vertex in instances.mesh.get_faces():
				var p: Vector3 = pose.basis * vertex
				radius = maxf(radius,Vector2(p.y,p.z).length())
				outside = maxf(outside,signf(bank.x)*p.x)
		assert(absf(radius - .48) < .005)
		assert(outside > .245 and absf(bank.x) + outside < 1.45)
	job.rescue()
	assert(not job.carrying)
	for frame in 260:
		if job.machine.position.x >= 7: break
		job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.x >= 7, "Vehicle must cross the ramp and float to the marker")
	assert(job.machine.position.y < -.65)
	for frame in 40: job.advance(Vector2.ZERO,.05)
	job.rescue()
	assert(job.carrying and not job.marker.visible and job.carried_marker.visible)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.carrying and job.driving)
	assert(job.carried_marker.visible and not job.marker.visible)
	for frame in 320:
		if job.machine.position.x < -7.5: break
		job.advance(Vector2(0,1),.05)
	assert(job.machine.position.x < -7, "Vehicle must return to the dry apron")
	for frame in 40: job.advance(Vector2.ZERO,.05)
	job.rescue()
	assert(job.completed and not job.carrying)
	var points: int = game.delivery_points
	job.rescue()
	assert(game.delivery_points == points)
	var done: Dictionary = job.checkpoint()
	for bank in job.banks:
		bank.angle = 0.0
	for frame in 6: job.advance(Vector2(1,-1),.05)
	assert(job.banks[0].angle < job.banks[1].angle and job.banks[1].angle < 0,
		"Outside wheels must travel farther on a right turn")
	# The headless dummy renderer always returns identity on MultiMesh readback.
	if graphical:
		for bank in job.banks:
			for i in bank.meshes.size():
				var expected := Basis(Vector3.RIGHT,bank.angle) * (bank.offsets[i] as Transform3D).basis
				for axle in 4:
					var pose: Transform3D = bank.meshes[i].get_instance_transform(axle)
					assert(pose.basis.is_equal_approx(expected))
					assert(pose.origin.is_equal_approx(Vector3(bank.x,.48,[-1.60,-.54,.54,1.60][axle])))
		print("AMPHIBIOUS_WHEEL_TRANSFORMS_PASS")
	assert(job.leave(true) and job.restore(done,false) and job.completed)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and not job.carrying)
	print("AMPHIBIOUS_RESCUE_JOB_PASS land water rescue restore reset")
	game._finish_quit(false)
