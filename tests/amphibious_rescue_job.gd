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
	assert(job.wheels.size() == 8)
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
	for wheel in job.wheels:
		assert(wheel.get_child_count() == 2)
		var radius := 0.0
		var outside := 0.0
		for part in wheel.get_children():
			for vertex in part.mesh.get_faces():
				var p: Vector3 = part.transform * vertex
				radius = maxf(radius,Vector2(p.y,p.z).length())
				outside = maxf(outside,signf(wheel.position.x)*p.x)
		assert(absf(radius - wheel.get_meta("radius")) < .005)
		assert(outside > .245 and absf(wheel.position.x) + outside < 1.45)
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
	for wheel in job.wheels: wheel.rotation.x = 0
	for frame in 6: job.advance(Vector2(1,-1),.05)
	var left: float = job.wheels[0].rotation.x
	var right: float = job.wheels[4].rotation.x
	assert(left < right and right < 0, "Outside wheels must travel farther on a right turn")
	for wheel in job.wheels:
		assert(is_equal_approx(wheel.rotation.x,left if wheel.position.x < 0 else right))
	assert(job.leave(true) and job.restore(done,false) and job.completed)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and not job.carrying)
	print("AMPHIBIOUS_RESCUE_JOB_PASS land water rescue restore reset")
	game._finish_quit(false)
