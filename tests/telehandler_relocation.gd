extends SceneTree
## Keep the telehandler job separate from Kornvik roads and migrate old pallet poses.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var job = game.telehandler_job
	assert(job.SITE.is_equal_approx(Vector3(-275, .02, 91)))
	assert(absf(game._surface_height(-540, 60) + .02) < .005)
	var yard := Rect2(-292, 80, 34, 22)
	var approach := Rect2(-277, 76, 4, 4)
	for region: Rect2 in [yard, approach]:
		for i in game.building_bounds.size():
			if i == job.machine_bound: continue
			var box: AABB = game.building_bounds[i]
			assert(not region.intersection(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)).has_area())
		for box: AABB in game.roadside_solids:
			assert(not region.intersection(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)).has_area())
	var old: Dictionary = job.checkpoint()
	old.version = 1
	old.pallet = Transform3D(Basis.IDENTITY, job.PRE_RELOCATION_SITE + job.PICKUP)
	assert(job.restore(old, false))
	assert(job.pallet.global_position.distance_to(job.to_global(job.PICKUP)) < .001)
	var current: Dictionary = job.checkpoint()
	assert(current.version == 2 and job.restore(current, false))
	assert(job.pallet.global_position.distance_to(job.to_global(job.PICKUP)) < .001)
	game.walker.show()
	game.walker.position = Vector3(-275, game._foot_height(-275, 73), 73)
	game.walker.rotation.y = PI
	game.walking_velocity = Vector3.ZERO
	Input.action_press("ui_up")
	for frame in 420:
		game._walk(1.0 / 60.0)
		if game.walker.position.z > 84: break
	Input.action_release("ui_up")
	assert(game.walker.position.z > 84)
	game.walker.rotation.y = 0
	game.walking_velocity = Vector3.ZERO
	Input.action_press("ui_up")
	for frame in 420:
		game._walk(1.0 / 60.0)
		if game.walker.position.z < 73: break
	Input.action_release("ui_up")
	assert(game.walker.position.z < 73)
	print("TELEHANDLER_RELOCATION_PASS road seam, site clearance, old/new save, walking approach")
	game._finish_quit(false)
