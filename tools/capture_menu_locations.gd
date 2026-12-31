extends SceneTree
## Capture the stock road gallery with local bodies disabled at 960 x 760.
## MENU_CAPTURE_OUT sets the staging folder. MENU_CAPTURE_ONLY accepts comma-separated IDs.

const RETAKES := {
	23: 5, 38: 6, 47: 4, 57: 5, 60: 4,
	7: 1, 8: 2, 11: 3, 17: 3, 19: 1, 24: 3, 27: 3, 29: 3,
	31: 2, 39: 1, 49: 3, 50: 2, 51: 1, 52: 5, 53: 3,
	55: 1, 58: 1, 59: 3, 61: 3, 62: 6, 63: 2, 64: 2, 65: 2,
	68: 3, 71: 2, 81: 1, 83: 3, 85: 3,
}

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	assert(DisplayServer.get_name() != "headless")
	assert(OS.get_environment("HARBORTOWN_VEHICLE_BODIES").is_empty())
	root.disable_3d = true
	seed(634)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for frame in 20:
		await process_frame
	await game._start_game()
	game.time_mode = 0
	game._update_daylight(0.0)
	for frame in 10:
		await process_frame
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.disable_3d = false
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.far = 140.0
	game.set_physics_process(false)
	game.ui.hide()
	# Keep the town scenery but remove transient road users from portraits.
	for item in game.traffic_data + game.tram.road_cars:
		if item.has("actor"): item.actor.visible = false
	for item in game.walker_data:
		if item.has("actor"): item.actor.visible = false
	var out := OS.get_environment("MENU_CAPTURE_OUT")
	assert(not out.is_empty())
	DirAccess.make_dir_recursive_absolute(out)
	var count: int = game.VEHICLE_NAMES_ALL.size()
	# Each index has its own street location, independent of capture order.
	var sites := [
		Vector2(-485, 2.35), Vector2(-455, 2.35), Vector2(-425, 2.35), Vector2(-395, 2.35),
		Vector2(-365, 2.35), Vector2(-335, 2.35), Vector2(-147, 2.35), Vector2(-140, 2.35),
		Vector2(-268, 2.35), Vector2(-215, 2.35), Vector2(-185, 2.35), Vector2(-115, 2.35),
		Vector2(-125, 2.35), Vector2(-95, 2.35), Vector2(-65, 2.35), Vector2(-35, 2.35),
		Vector2(-107, 2.35), Vector2(-397, 2.35), Vector2(-20, 2.35), Vector2(-329, 2.35),
		Vector2(-485, -45.65), Vector2(-470, -45.65), Vector2(-445, -45.65), Vector2(-466, 2.35),
		Vector2(-351, 2.35), Vector2(-376, 2.35), Vector2(-382, 2.35), Vector2(-117, 2.35),
		Vector2(-322, 2.35), Vector2(-211, 2.35), Vector2(-259, 2.35), Vector2(-224, 2.35),
		Vector2(-110, 37.35), Vector2(-183, 2.35), Vector2(-450, -48), Vector2(-145, -45.65),
		Vector2(-125, -45.65), Vector2(-105, 2.35), Vector2(-127, 2.35), Vector2(-144, 2.35),
		Vector2(-485, 32.65), Vector2(-368, 2.35), Vector2(-445, 32.65), Vector2(-196, 2.35),
		Vector2(-135, -45.65), Vector2(-326, 2.35), Vector2(-352, 2.35), Vector2(-388, 2.35),
		Vector2(-132, -45.65), Vector2(-401, 2.35), Vector2(-367, 2.35), Vector2(-333, 2.35),
		Vector2(-325.5, 2.35), Vector2(-214, 2.35), Vector2(-66, -45.65), Vector2(-146, 2.35),
		Vector2(-164, -45.65), Vector2(-189, 2.35), Vector2(-287, 2.35), Vector2(-121, 2.35),
		Vector2(-249, 2.35), Vector2(-211.5, 2.35), Vector2(-130, 2.35), Vector2(-228, 2.35),
		Vector2(-275, 2.35), Vector2(-318.5, 2.35), Vector2(-132, 2.35), Vector2(-138, -45.65),
		Vector2(-169, 2.35), Vector2(-142, -45.65), Vector2(-176, 2.35), Vector2(-229, 2.35),
		Vector2(-237, 2.35), Vector2(-301, -45.65), Vector2(-122, 2.35), Vector2(-89, -45.65),
		Vector2(-348.5, 2.35), Vector2(-102, -45.65), Vector2(-438, 2.35), Vector2(-137, -45.65),
		Vector2(-181, 2.35), Vector2(-243, 2.35), Vector2(-284, 2.35), Vector2(-124, 2.35),
		Vector2(-62, 2.35), Vector2(-218, 2.35),
	]
	assert(sites.size() == count)
	var only := OS.get_environment("MENU_CAPTURE_ONLY")
	var car: Node3D = game.ambulance
	for other in game.parked_cars:
		other.visible = false
	for index in range(count):
		if not only.is_empty() and not ("," + only + ",").contains(",%d," % index): continue
		game.vehicle_index = index
		game._load_vehicle_model()
		# Gameplay seats the driver during UI refresh after a vehicle switch.
		game._refresh_ui()
		game.ui.hide()
		# Repeat reviewed angles independently of the order of the captures.
		var attempt: int = RETAKES.get(index, 0)
		var site: Vector2 = sites[index]
		camera.fov = 34.0
		if attempt:
			camera.fov = 46.0 if index in [24, 31, 37, 39, 51, 52, 55, 58, 59, 63, 64] else 36.0
		car.global_position = Vector3(site.x, game._surface_height(site.x, site.y), site.y)
		car.visible = true
		car.rotation.y = -PI * .5
		if index == 60:
			for pattern in ["Windscreen POLIS marking", "Translated marking"]:
				for marking in car.find_children(pattern, "MeshInstance3D", true, false):
					marking.hide()
		var random := RandomNumberGenerator.new()
		random.seed = 634 + index * 739 + 1381 * attempt
		var yaw := deg_to_rad(random.randf_range(31, 78)) * (-1.0 if random.randf() < .5 else 1.0)
		if random.randf() < .23:
			yaw += PI
		if attempt:
			yaw = -absf(yaw) if attempt in [1, 4] else absf(yaw)
		var pitch := deg_to_rad(random.randf_range(8, 21))
		var direction := car.global_basis * Vector3(0, sin(pitch), -cos(pitch)).rotated(Vector3.UP, yaw)
		var focus := game.vehicle_model as Node3D
		frame_model(camera, focus, direction, game.road_driver_mount if index in [11, 16, 23, 25, 44, 50, 60, 65, 76, 79] else null)
		camera.make_current()
		game.city_sun.rotation_degrees = Vector3(-47, rad_to_deg(atan2(direction.x, direction.z)) + 35, 0)
		for frame in 2:
			await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var size := img.get_size()
		img = img.get_region(Rect2i(0, (size.y - size.x / 2) / 2, size.x, size.x / 2))
		assert(img.save_png(out.path_join("vehicle-%02d-high.png" % index)) == OK)
		img.resize(256, 128, Image.INTERPOLATE_LANCZOS)
		var filename := "vehicle-%02d.png" % index if index < 66 else String(game.VEHICLE_SCENES_ALL[index]).get_file().get_basename() + "_thumbnail.png"
		assert(img.save_png(out.path_join(filename)) == OK)
		print("MENU_CAPTURE ", index, " ", car.global_position, " ", camera.position, " ", filename)
	game._finish_quit(false)


# Fit projected geometry into the middle 2:1 crop, including long trailers.
func frame_model(camera: Camera3D, model: Node3D, direction: Vector3, rider: Node3D) -> void:
	var basis := Basis.looking_at(-direction, Vector3.UP)
	var points := PackedVector3Array()
	var parts := model.find_children("*", "GeometryInstance3D", true, false)
	if rider:
		parts.append_array(rider.find_children("*", "GeometryInstance3D", true, false))
	for part: GeometryInstance3D in parts:
		if not part.layers or not part.is_visible_in_tree() or not (part is MeshInstance3D or part is MultiMeshInstance3D):
			continue
		var bounds := part.get_aabb()
		for i in 8:
			points.append(basis.inverse() * (part.global_transform * bounds.get_endpoint(i) - model.global_position))
	assert(not points.is_empty())
	var box := AABB(points[0], Vector3.ZERO)
	for point in points:
		box = box.expand(point)
	var center := box.get_center()
	var slope := tan(deg_to_rad(camera.fov * .5)) * root.size.x / root.size.y * .90
	var distance := 0.0
	for point in points:
		var delta := point - center
		distance = maxf(distance, delta.z + maxf(absf(delta.x), absf(delta.y) * 2.0) / slope)
	camera.global_transform = Transform3D(basis, model.global_position + basis * center + direction * distance)
