extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func check_toys(game: Node, activity: Node) -> void:
	var mesh: Mesh = activity.toy_mesh
	assert(mesh.get_surface_count() == 1)
	assert(mesh.surface_get_material(0).vertex_color_use_as_albedo)
	var perches := game.find_children("Landing duck*", "MeshInstance3D", false, false)
	assert(perches.size() == 3)
	for perch: MeshInstance3D in perches:
		assert(perch.mesh == mesh and is_zero_approx(perch.get_aabb().position.y))
	for little in activity.ducklings:
		assert(little.get_node("Rubber shell").mesh == mesh)
	var shell := activity.duck.get_node("Rubber shell") as MeshInstance3D
	assert(shell.mesh == mesh)
	var bounds := shell.transform * mesh.get_aabb()
	assert(is_equal_approx(bounds.position.y, -.21) and bounds.size.x < 2)
	# The line ends just inside the chest. A short ray toward the boat must exit it.
	var bow := Vector3(0, .40, -1.0)
	var faces := mesh.get_faces()
	assert(faces.size() <= 3200 * 3)
	var attached := false
	for i in range(0, faces.size(), 3):
		var a := shell.transform * faces[i]
		var b := shell.transform * faces[i+1]
		var c := shell.transform * faces[i+2]
		assert((b-a).cross(c-a).length_squared() > 0)
		if Geometry3D.segment_intersects_triangle(bow, bow + Vector3.FORWARD*.05, a, b, c) != null:
			attached = true
	assert(attached)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._select_gallery_activity(4)
	game._select_police_boat(true)
	game._refresh_dispatch()
	var activity = game.runaway_duck
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(activity.stage == activity.Stage.SEARCHING and game.phone.current_job == activity.SEARCH)
	assert(not activity.quack.playing and activity.quack.get_parent() == activity.duck)
	check_toys(game, activity)
	if not drive_to(game, Vector2(game.POLICE_BOAT_BERTH.x, 90), true, 1.0):
		quit(1)
		return
	if not drive_to(game, Vector2(activity.START.x + 3, 90), true, 1.0):
		quit(1)
		return
	assert(activity.stage == activity.Stage.TOWING and activity.towline.visible)
	assert(activity.ducklings.size() == 3 and activity.ducklings[2].visible)
	assert(game.phone.current_job == activity.TOW)
	assert(activity.quack.playing and activity.quack.stream.resource_path == "res://audio/duck_found.wav")
	if not drive_to(game, Vector2(79.65, 87), false, 1.0):
		quit(1)
		return
	if not drive_to(game, Vector2(79.65, game.POLICE_BOAT_BERTH.z), false, 0.9):
		quit(1)
		return
	for frame in 130:
		game._drive_launch(1.0 / 60)
		activity.advance(game, 1.0 / 60)
	assert(activity.stage == activity.Stage.HOME and game.police_boat_lights_on)
	assert(not activity.towline.visible and game.phone.messages.front() == activity.DONE)
	assert(activity.quack.playing and activity.quack.stream.resource_path == "res://audio/duck_home.wav")
	var ducks: Array[Node3D] = [activity.duck]
	ducks.append_array(activity.ducklings)
	for duck in ducks:
		game.boat_wakes.clear()
		activity.advance(game, 0.0)
		var calm := duck.position
		var sample := Vector2(calm.x, calm.z)
		var across := .355 * 4.0 + 1.2 * 3.0
		var source := sample + Vector2(-across, 4)
		game.boat_wakes.update(.01, source, .29, Vector2.ZERO, 0.0, Vector2.UP)
		game.boat_wakes.update(3.0, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
		activity.advance(game, 0.0)
		assert(duck.position.is_equal_approx(calm), "The duck must stay calm ahead of the wake")
		source = sample + Vector2(-across - .16, -4)
		game.boat_wakes.clear()
		game.boat_wakes.update(.01, source, .29, Vector2.ZERO, 0.0, Vector2.UP)
		game.boat_wakes.update(3.0, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
		activity.advance(game, 0.0)
		assert(duck.position.y > calm.y + .05 and Vector2(duck.rotation.x, duck.rotation.z).length() > .05)
		var wave: Vector3 = game.boat_wakes.surface(duck.position)
		assert(duck.basis.y.dot(Vector3(wave.x, 0, wave.z)) < -.01)
		assert(Vector2(duck.position.x, duck.position.z) == sample)
		var wakes = game.boat_wakes
		for i in 3:
			wakes.packets.append(wakes.packets[0])
			wakes.courses.append(wakes.courses[0])
		activity.advance(game, 0.0)
		assert(is_equal_approx(duck.position.y - calm.y, .20))
		assert(Vector2(duck.rotation.x, duck.rotation.z).length() <= .338)
	game.boat_wakes.clear()
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(activity.stage == activity.Stage.SEARCHING and not activity.ducklings[0].visible)
	assert(not activity.quack.playing)
	activity.quack.play()
	activity.reset()
	assert(not activity.quack.playing)
	print("Duck rescue: drove from the landing to the duck and back, then replayed from the phone.")
	game._finish_quit(false)

func drive_to(game, target: Vector2, reverse: bool, radius: float) -> bool:
	var step := 1.0 / 60.0
	for frame in 2400:
		var offset := target - Vector2(game.launch.position.x, game.launch.position.z)
		if offset.length() <= radius:
			game.mouse_steering = 0.0
			game.mouse_gas = false
			game.mouse_brake = false
			return true
		var yaw: float = game.launch.rotation.y
		var heading := Vector2(sin(yaw), cos(yaw)) * (1.0 if reverse else -1.0)
		game.mouse_steering = clampf(heading.angle_to(offset) * (-2.4 if reverse else 2.4), -1.0, 1.0)
		game.mouse_gas = not reverse and game.launch_speed < 1.5
		game.mouse_brake = reverse
		game._drive_launch(step)
		game._update_moorings(step)
		game.runaway_duck.advance(game, step)
	printerr("Duck rescue missed ", target, " at ", game.launch.position)
	return false
