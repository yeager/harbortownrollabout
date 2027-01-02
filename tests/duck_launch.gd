extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._select_gallery_activity(4)
	game._refresh_dispatch()
	var task = game.duck_launch
	assert(game.boating and not game.police_boating and game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(task.stage == task.Stage.COLLECT and game.phone.current_job == task.PICKUP)
	task.advance(game, 1.0)
	assert(task.stage == task.Stage.COLLECT and not task.flock)
	if not approach(game, task.target(game)):
		quit(1)
		return
	game.launch_speed = 0.0
	task.advance(game, .1)
	assert(task.stage == task.Stage.CARRY and game.phone.current_job == task.RELEASE)
	if not approach(game, task.BUOY):
		quit(1)
		return
	assert(absf(game.launch_speed) > 1.0)
	task.advance(game, 1.0)
	assert(task.stage == task.Stage.CARRY)
	game.launch_speed = 0.0
	task.advance(game, .1)
	var batch: MultiMesh = task.flock.multimesh
	assert(batch.visible_instance_count == 0 and not task.marker.visible)
	task.advance(game, 2.5)
	assert(batch.visible_instance_count == 500)
	game.paused = true
	task.advance(game, 3.0)
	game.paused = false
	assert(batch.visible_instance_count == 500)
	task.advance(game, 2.5)
	assert(batch.instance_count == 1000 and batch.visible_instance_count == 1000)
	assert(game.phone.messages.front() == task.DONE and game.phone.town_activity.visible)
	var hull: Rect2 = game._launch_footprint(game.launch.position, game.launch.rotation.y)
	# The dummy renderer returns identity for every MultiMesh transform.
	var layout: Array[Transform3D] = task._layout(hull)
	assert(layout.size() == batch.instance_count)
	for index in batch.instance_count:
		if RenderingServer.get_rendering_device() or DisplayServer.get_name() != "headless":
			assert(batch.get_instance_transform(index).is_equal_approx(layout[index]))
		var point: Vector3 = task.BUOY + layout[index].origin
		assert(not hull.has_point(Vector2(point.x, point.z)))
		assert(game.LAUNCH_CHANNEL.has_point(Vector2(point.x, point.z)))
	game.phone.town_activity.pressed.emit()
	assert(task.stage == task.Stage.COLLECT and not task.flock.visible)
	task.reset()
	assert(not task.active() and not task.marker.visible)
	print("Motorboat pickup, stop, pause, 1000 ducks, replay and reset verified.")
	quit()

func approach(game: Node, destination: Vector3) -> bool:
	var step := 1.0 / 60.0
	for frame in 2000:
		var offset := Vector2(destination.x - game.launch.position.x, destination.z - game.launch.position.z)
		if offset.length() < 3.0:
			game.mouse_brake = false
			game.mouse_steering = 0.0
			return true
		var yaw: float = game.launch.rotation.y
		var heading := Vector2(sin(yaw), cos(yaw))
		game.mouse_steering = clampf(-2.4 * heading.angle_to(offset), -1.0, 1.0)
		game.mouse_brake = true
		game._drive_launch(step)
		game._update_moorings(step)
	printerr("Missed ", destination, " at ", game.launch.position)
	return false
