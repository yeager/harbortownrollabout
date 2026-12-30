extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "telescopic_handler")
	game._start_game()
	var job = game.telehandler_job
	assert(job.driving and not game.walker.visible)
	var home: Vector3 = job.machine.position
	for frame in 15: job.advance(Vector2(.6, -1), .05)
	assert(job.machine.position.distance_to(home) > .5)
	assert(job.knuckles[0].rotation.y < 0 and job.knuckles[1].rotation.y > 0)
	job.drive_speed = 0
	job.machine.rotation.y = 0
	var socket: Vector3 = job.forks.to_global(job.PALLET_SOCKET)
	job.machine.global_position += job.pallet.global_position - socket
	game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
	job.transfer()
	assert(job.attached and job.pallet.get_parent() == job.forks)
	check_support(job)
	job.toggle_lift()
	job.toggle_reach()
	var low: float = job.pallet.global_position.y
	for frame in 30: job.advance(Vector2.ZERO, .05)
	assert(job.lift > .3 and job.reach > 1 and job.pallet.global_position.y > low + 1)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true))
	assert(job.restore(saved) and job.driving and job.attached)
	check_support(job)
	job.toggle_lift()
	for frame in 40: job.advance(Vector2.ZERO, .05)
	var bay: Vector3 = job.to_global(job.BAY)
	var shift: Vector3 = bay - job.pallet.global_position
	job.machine.global_position += Vector3(shift.x, 0, shift.z)
	game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
	var reward: int = game.delivery_points
	job.transfer()
	assert(job.delivered and not job.attached and game.delivery_points == reward + 25)
	job.transfer()
	assert(game.delivery_points == reward + 25)
	assert(job.restore(job.checkpoint()) and job.delivered)
	assert(job.leave(true) and game.walker.visible)
	job.restore(null, false)
	assert(not job.delivered and not job.attached and job.machine.position.is_equal_approx(job.HOME))
	print("TELEHANDLER_JOB_PASS boarding steering lift extension pallet reward save exit")
	game._finish_quit(false)

func check_support(job: Node3D) -> void:
	var pair := job.forks.get_node("Forged forks") as MeshInstance3D
	var faces := pair.transform * pair.mesh.get_faces()
	preload("res://tests/helpers/closed_surface.gd").check(pair.mesh, 0)
	var boards: Array[MeshInstance3D] = []
	# Duplicate source names are replaced by Godot when the boards are added.
	for part: MeshInstance3D in job.pallet.find_children("*", "MeshInstance3D", true, false):
		if part.mesh is BoxMesh and part.mesh.size.x > 1.0:
			boards.append(part)
	assert(boards.size() == 5)
	for board: MeshInstance3D in boards:
		var bounds: AABB = (job.pallet.transform * board.transform) * board.get_aabb()
		var interior := bounds.grow(-.0001)
		for i in range(0, faces.size(), 3):
			for edge in 3:
				var hit = interior.intersects_segment(faces[i+edge], faces[i+(edge+1)%3])
				assert(hit == null, "Heel crosses pallet deck")
		for x in [-.29, .29]:
			var start := Vector3(x, bounds.end.y, bounds.get_center().z)
			var highest := -INF
			for i in range(0, faces.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(start, Vector3.DOWN, faces[i], faces[i+1], faces[i+2])
				if hit != null and hit.y > highest:
					highest = hit.y
			assert(absf(highest - bounds.position.y) < .0001, "Fork misses deck underside")
