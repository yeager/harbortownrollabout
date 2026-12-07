# Run graphically with a fresh XDG_DATA_HOME; see the linked model review.
extends SceneTree

var output: String

func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("This review needs a graphical renderer.")
		quit(1)
		return
	output = OS.get_environment("SHADOW_REVIEW_OUT")
	if output.is_empty():
		output = ProjectSettings.globalize_path("res://.cache/sun-shadow-review")
	assert(DirAccess.make_dir_recursive_absolute(output) == OK)
	run.call_deferred()

func capture(label: String) -> void:
	for frame in 12:
		await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	picture.resize(1200, 750)
	assert(picture.save_png(output.path_join(label + ".png")) == OK)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	for frame in 5:
		await process_frame
	game.set_process(false)
	game.ui.hide()
	assert(game.city_sun.shadow_enabled and game.city_sun.shadow_reverse_cull_face)
	var asset: Node3D = game.find_child("KebabVan", true, false).get_child(0)
	var doctor: Node3D = get_first_node_in_group("parked_doctor_vehicle")
	assert(doctor != null)
	var cameras := [
		[asset.to_global(Vector3(6,5,9)), asset.to_global(Vector3(0,1.1,2.1))],
		[doctor.to_global(Vector3(-5,3,-7)), doctor.to_global(Vector3(0,1,0))],
		[Vector3(0,18,30), Vector3(0,0,0)],
	]
	var report := {"engine": Engine.get_version_info().string,
		"renderer": RenderingServer.get_current_rendering_method(), "states": []}
	for label in ["day", "night", "morning", "evening"]:
		game.time_mode = 0 if label == "day" else 1 if label == "night" else 2
		game.day_phase = .25 if label == "evening" else .75
		game._update_daylight(0)
		for frame in 40:
			await RenderingServer.frame_post_draw
		for index in cameras.size():
			game.camera.global_position = cameras[index][0]
			game.camera.look_at(cameras[index][1])
			await capture(label + "-after-" + str(index))
			game.city_sun.shadow_reverse_cull_face = false
			await capture(label + "-before-" + str(index))
			game.city_sun.shadow_reverse_cull_face = true
		assert(game.city_sun.shadow_enabled)
		report.states.append({"label": label, "sun_energy": game.city_sun.light_energy,
			"sun_rotation": str(game.city_sun.rotation), "shadow_bias": game.city_sun.shadow_bias,
			"normal_bias": game.city_sun.shadow_normal_bias,
			"shadow_range": game.city_sun.directional_shadow_max_distance})
	var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
	assert(file != null)
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	print("Sun shadow comparison captured for day, night, morning and evening; cast shadows remain enabled.")
	game._finish_quit(false)
