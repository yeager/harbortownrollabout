extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.BUCKET_TRUCK)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.city_sun.shadow_enabled = false
	game.ambulance.global_position = Vector3(600, 0, 0)
	if DisplayServer.get_name() == "headless":
		game.bucket_mirrors = preload("res://vehicles/bucket_mirrors.gd").new()
		game.bucket_mirrors.fit(game.vehicle_model)
	game._toggle_camera_view()
	var mirrors = game.bucket_mirrors
	var item: Dictionary = game.traffic_data[0]
	var actor: Node3D = item.actor
	var model: Node3D = item.model
	var camera: Camera3D = game.camera
	game._make_walker("Mirror walker", 0, 0, 1, Color.YELLOW, Color.BLUE)
	var pedestrian: Dictionary = game.walker_data.back()
	pedestrian.stretch = Vector2(-1000, 1000)
	var person: Node3D = pedestrian.actor
	var pelvis: Node3D = person.get_node("TrouserSeat")
	for index in 2:
		var glass: MeshInstance3D = mirrors.screens[index]
		var eye: Camera3D = mirrors.cameras[index]
		camera.look_at(glass.global_position)
		mirrors.hide_views()
		mirrors.update_views(camera, 0)
		assert(glass.visible and not mirrors.traffic_views.is_empty())
		var ray := (glass.global_position - eye.global_position).normalized()
		actor.global_position = eye.global_position + ray * 53
		assert(eye.is_position_in_frustum(actor.global_position))
		# Force a main view looking directly away from the test actor.
		camera.look_at(camera.global_position - ray)
		game._update_traffic_render_distance()
		assert(model.visible)
		var target := eye.global_position + ray * 46
		assert(not game._traffic_in_view(camera.get_frustum(), target, 35.0))
		assert(eye.is_position_in_frustum(target))
		person.global_position = Vector3(target.x, game._foot_height(target.x, target.z), target.z)
		person.rotation.y = -PI * .5
		pedestrian.direction = 1.0
		var previous := pelvis.transform
		game._update_pedestrians(.06)
		assert(game._in_bucket_mirrors(person.global_position, 35.0))
		assert(pelvis.transform != previous, "Walking pose froze in side mirror")
		mirrors.hide_views()
		person.global_position = Vector3(target.x, game._foot_height(target.x, target.z), target.z)
		previous = pelvis.transform
		var phase: float = person.get_meta("gait").phase
		game._update_pedestrians(.06)
		assert(person.get_meta("gait").phase != phase, "Walker stopped moving")
		assert(pelvis.transform == previous, "Hidden walker still rewrote pose")
		game._update_traffic_render_distance()
		assert(not model.visible and actor.visible)
		camera.look_at(glass.global_position)
		mirrors.update_views(camera, 0)
		camera.look_at(camera.global_position - ray)
		game._update_traffic_render_distance()
		assert(model.visible)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var feed: SubViewport = mirrors.feeds[index]
			feed.get_texture().get_image().save_png("user://mirror%d.png" % index)
		mirrors.update_views(camera, .01)
		game._update_traffic_render_distance()
		assert(model.visible)
	print("Both side mirrors animate walkers and retain traffic between updates and release it on hide")
	game._finish_quit(false)
