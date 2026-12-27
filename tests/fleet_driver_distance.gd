extends SceneTree
## Attach and remove a temporary driver on either side of both distance gates.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	game.long_view_distance = false
	game.limit_parked_vehicle_view = true
	game.limit_parked_vehicle_shadows = true
	game.city_sun.shadow_enabled = true
	game.ambulance.position = Vector3(-298, -.1, -85)
	var id: int = game.CLASSIC_ESTATE
	var car: Node3D = game.parked_cars[id]
	var lot = game.fleet_apron
	var failures := 0
	for distance in [91.0, 40.0, 10.0]:
		view(game, car, distance)
		if distance > 80:
			await capture("91-empty")
		var before := counts(game, car)
		lot.delay = 0.0
		lot.tick(game, .05)
		assert(lot.active == id)
		var person := car.get_node("Driver")
		var parts := person.find_children("*", "GeometryInstance3D", true, false)
		assert(parts.size() > 10)
		var leaked := 0
		for part: GeometryInstance3D in parts:
			if distance > 80 and part.layers != 0:
				leaked += 1
			elif distance > 26 and part.layers != 0 and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
				leaked += 1
		print("Attached at ", distance, " m, unmasked parts ", leaked)
		failures += leaked
		await capture(str(int(distance)) + "-attached")
		view(game, car, 10.0)
		var face: MeshInstance3D = person.get_node("Face")
		assert(face.layers != 0 and face.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
		await capture(str(int(distance)) + "-near")
		view(game, car, distance)
		lot.stop(game)
		if counts(game, car) != before:
			print("Retained driver records ", counts(game, car) - before)
			failures += 1
		view(game, car, 10.0)
		assert(counts(game, car) == Vector2i.ZERO)
	print("Fleet driver distance failures ", failures)
	game._finish_quit(false, int(failures != 0))

func view(game, car: Node3D, distance: float) -> void:
	game.camera.fov = 9.0 if distance > 26 else 38.0
	var eye := car.position + Vector3(0, .52 if distance > 26 else .13, 1).normalized() * distance
	game.camera.look_at_from_position(eye, car.position + Vector3.UP)
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()

func counts(game, car: Node3D) -> Vector2i:
	return Vector2i(game.culled_parked_layers.get(car, {}).size(), game.suppressed_parked_shadows.get(car, []).size())

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for i in 6:
		await process_frame
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("user://range-" + label + ".png") == OK)
