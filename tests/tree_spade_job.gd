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
	assert(job.nearest_target() == 1)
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
	var after: Vector3 = job.trees[index].position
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
