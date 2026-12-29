extends SceneTree

const Model = preload("res://environment/road_rail_model.gd")

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"road_rail")
	game._start_game()
	var job = game.road_rail_job
	_check_cab(job.machine.get_node("Road-rail chassis"))
	assert(job.driving and job.pose_allowed(job.machine.transform))
	for frame in 12: job.advance(Vector2.RIGHT,.05)
	assert(absf(job.steering_angle) > .4)
	for wheel in job.rail_wheels:
		var rim = wheel.get_node("Machined guide wheel")
		var flange := false
		for vertex in rim.mesh.get_faces():
			var point: Vector3 = rim.transform * vertex
			if Vector2(point.y,point.z).length() > .251:
				flange = true
				assert(signf(wheel.position.x)*point.x < -.0475)
		assert(flange)
	job.toggle_rail()
	for frame in 40:
		job.advance(Vector2.ZERO,.05)
		assert(job.rail_wheels.size() == 4)
		for wheel: Node3D in job.rail_wheels:
			var center: Vector3 = job.to_local(wheel.global_position)
			assert(is_equal_approx(absf(center.z), .7175))
			var gap := center.y - .25 - .1175
			assert(gap >= -.0001)
			if job.machine.position.y > 0 or job.deployment == 1:
				assert(absf(gap) < .0001)
		for gear: Node3D in [job.front_gear, job.rear_gear]:
			var barrel: Node3D = gear.get_meta("barrel")
			var rod: Node3D = gear.get_meta("rod")
			var pin := gear.to_global(Vector3(0,0,signf(gear.rotation.x)*.62))
			assert(rod.to_global(Vector3.UP*.21).distance_to(pin) < .0001)
			var overlap := barrel.to_local(rod.to_global(Vector3.DOWN*.21))
			assert(absf(overlap.x)+absf(overlap.z) < .0001 and overlap.y > 0 and overlap.y < .51)
	assert(is_equal_approx(job.deployment,1))
	for pivot in job.knuckles: assert(is_zero_approx(pivot.rotation.y))
	assert(job.front_gear.rotation.x < 0 and job.rear_gear.rotation.x > 0)
	for frame in 200:
		if job.stage >= 1: break
		job.advance(Vector2(0,-1),.05)
	assert(job.stage == 1, "The rail truck must reach the far end")
	for frame in 200:
		if job.stage >= 2: break
		job.advance(Vector2(0,1),.05)
	assert(job.stage == 2, "The rail truck must return")
	for frame in 40: job.advance(Vector2.ZERO,.05)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving and job.stage == 2)
	job.toggle_rail()
	for frame in 40: job.advance(Vector2.ZERO,.05)
	assert(job.stage == 3 and job.deployment == 0)
	var points: int = game.delivery_points
	for frame in 10: job.advance(Vector2.ZERO,.05)
	assert(game.delivery_points == points)
	var done: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(done,false) and job.stage == 3)
	job.reset()
	assert(job.stage == 0 and not job.rail_requested)
	print("ROAD_RAIL_JOB_PASS deployment track inspection restore reset")
	game._finish_quit(false)

func _check_cab(chassis: Node3D) -> void:
	# Probe the assembled surfaces after the fixed parts have been merged.
	var beacon_hits := 0
	var header_hits := 0
	var grille_rear := -INF
	var shell_front := INF
	for part: MeshInstance3D in chassis.find_children("*", "MeshInstance3D", false, false):
		var finish := part.material_override as StandardMaterial3D
		if not finish:
			continue
		var faces := part.mesh.get_faces()
		for i in range(0, faces.size(), 3):
			var a := part.transform * faces[i]
			var b := part.transform * faces[i+1]
			var c := part.transform * faces[i+2]
			if Geometry3D.segment_intersects_triangle(Vector3(.763,3.54,-2.015), Vector3(.763,3.245,-2.015), a,b,c) != null:
				beacon_hits += 1
			if Geometry3D.segment_intersects_triangle(Vector3(.33,2.90,-3.6), Vector3(.33,2.90,-3.2), a,b,c) != null:
				header_hits += 1
			var hit = Geometry3D.segment_intersects_triangle(Vector3(.27,1.56,-3.65), Vector3(.27,1.56,-3.1), a,b,c)
			if hit != null:
				if finish.albedo_color == Model.FRAME:
					grille_rear = maxf(grille_rear, hit.z)
				if finish.albedo_color == Model.PAINT:
					shell_front = minf(shell_front, hit.z)
	assert(beacon_hits == 1, "The beacon must have a single top surface")
	assert(header_hits == 2, "The windscreen must meet the roof seal")
	assert(is_finite(grille_rear) and is_finite(shell_front) and grille_rear >= shell_front)
