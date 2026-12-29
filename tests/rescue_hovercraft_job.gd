extends SceneTree

func _initialize() -> void: run.call_deferred()

func check_wake(job) -> void:
	var home: Transform3D = job.machine.transform
	var mesh: Mesh = job.wake.mesh
	var faces := mesh.get_faces()
	assert(faces.size() == 64 * 3)
	job.velocity = Vector2.RIGHT * 3
	job._update_wake()
	assert(not job.wake.visible)
	for at in [Vector3(6.7,-.36,0), Vector3(3,-.36,0), Vector3(8,-.36,5)]:
		job.machine.position = at
		for i in 64:
			job.velocity = Vector2.from_angle(i * TAU / 64) * 3
			job._update_wake()
			if is_equal_approx(at.x, 6.7):
				assert(job.wake.visible)
			if not job.wake.visible:
				continue
			assert(job.wake.mesh == mesh)
			for vertex in faces:
				var p: Vector3 = job.wake.transform * vertex
				assert(p.x >= 2.0 - .0001 and p.x <= 11.8 + .0001 and absf(p.z) <= 7.6001)
				assert(is_equal_approx(p.y, -.45))
				assert(Vector2(p.x-at.x, p.z-at.z).dot(job.velocity) < 0)
	job.velocity = Vector2.ZERO
	job._update_wake()
	assert(not job.wake.visible)
	job.machine.transform = home

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"rescue_hovercraft")
	game._start_game()
	var job = game.rescue_hovercraft_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	check_wake(job)
	job.rescue()
	assert(job.stage == 0)
	# Fly to each marker using the same inertial controls as the player.
	for target: Vector3 in job.MARKERS:
		for frame in 1400:
			var offset := Vector2(target.x-job.machine.position.x,target.z-job.machine.position.z)
			if offset.length() < 1.7: break
			var desired := atan2(-offset.x,-offset.y)
			var error := wrapf(desired-job.yaw,-PI,PI)
			var steering := clampf(-error*1.6,-1,1)
			var gas := -.65 if absf(error) < .45 else 0.0
			job.advance(Vector2(steering,gas),.04)
		for frame in 60: job.advance(Vector2.ZERO,.04)
		job.rescue()
		assert(job.stage > 0 and not job.markers[0].visible)
	assert(job.stage == 2, "Both water markers must be reachable")
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.stage == 2 and job.driving)
	for frame in 1500:
		if job.machine.position.x < -5.3: break
		var offset := Vector2(-7-job.machine.position.x,-job.machine.position.z)
		var desired := atan2(-offset.x,-offset.y)
		var error := wrapf(desired-job.yaw,-PI,PI)
		job.advance(Vector2(clampf(-error*1.6,-1,1),-.65 if absf(error)<.45 else 0),.04)
	for frame in 60: job.advance(Vector2.ZERO,.04)
	job.rescue()
	assert(job.stage == 3, "The craft must return to the apron")
	var points: int = game.delivery_points
	job.rescue()
	assert(game.delivery_points == points)
	var done: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(done,false) and job.stage == 3)
	job.reset()
	assert(job.stage == 0)
	print("RESCUE_HOVERCRAFT_JOB_PASS inertia markers return restore reset")
	game._finish_quit(false)
