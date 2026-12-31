extends SceneTree
## Use a fresh XDG_DATA_HOME, then reuse only that sandbox for -- --read-back.
const Probe = preload("res://tools/station_frame_times.gd").RouteProbe

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	var read_back := "--read-back" in OS.get_cmdline_user_args()
	if not read_back and FileAccess.file_exists(game.SETTINGS_PATH):
		printerr("Expected a fresh profile")
		game.free()
		quit(2)
		return
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var stars := PackedStringArray(game.STAR_SITES.keys())
	if read_back:
		assert(game.collected_stars == stars and game.star_markers.is_empty())
		assert(game.wallet == 64)
		print("Restart restored all stars and final wallet.")
		game._select_player_profile(false, true)
		assert(game.collected_stars.is_empty())
		var point: Vector3 = game.star_markers[stars[0]].global_position - Vector3.UP * 1.35
		game._collect_stars(point, point)
		game._select_player_profile(true, true)
		assert(game.collected_stars.is_empty())
		game._select_player_profile(false, true)
		assert(game.collected_stars == stars.slice(0, 1))
		game._select_player_profile(false, false)
		assert(game.collected_stars == stars and game.wallet == 64)
		print("Profile switch preserved independent star collections.")
		game._select_player_profile(true, true)
		check_sightline_and_sweep(game)
	else:
		var original := ConfigFile.new()
		original.set_value("future", "unmanaged", "retain")
		original.set_value("player", "unmanaged", 42)
		assert(original.save(game.SETTINGS_PATH) == OK)
		var probe := Probe.new()
		game.update_phase_probe = probe
		for i in 64:
			probe.begin()
			game.wallet = i + 1
			if i < stars.size():
				var marker: Label3D = game.star_markers[stars[i]]
				var point := marker.global_position - Vector3.UP * 1.35
				game._collect_stars(point, point)
			else:
				game._save_preferences("star")
			var values := probe.nested_times
			if not OS.has_feature("web"):
				assert(game.star_writer != null and values.has("save_star_dispatch_ms"))
			if i == 63:
				# Mutation after dispatch must not leak into the final save.
				game.wallet = 999
				game.collected_stars.clear()
				break
			if i == 20:
				# A newer synchronous save must not race an older snapshot.
				game.wallet = 101
				game._save_preferences()
				assert(game.star_writer == null)
			game._flush_star_save()
			var disk := ConfigFile.new()
			assert(disk.load(game.SETTINGS_PATH) == OK)
			assert(disk.get_value("future", "unmanaged") == "retain")
			assert(disk.get_value("player", "unmanaged") == 42)
			assert(disk.get_value(game._profile_section(), "stars") == stars.slice(0, mini(i + 1, stars.size())))
			assert(disk.get_value(game._profile_section(), "coins") == game.wallet)
			assert(not FileAccess.file_exists(game.SETTINGS_PATH + ".pending"))
			await process_frame
		game.update_phase_probe = null
		print("Verified 63 saves and queued final snapshot for exit.")
	game._finish_quit(false)

func check_sightline_and_sweep(game) -> void:
	var star: Label3D = game.star_markers.main_street
	var anchor := star.global_position
	var camera: Camera3D = game.camera
	for fov in [38.0, 58.0, 82.0]:
		camera.fov = fov
		for distance in [1.0, 4.0, 30.0]:
			camera.look_at_from_position(anchor + Vector3.BACK * distance, anchor)
			game._size_nearby_stars()
			assert(star.global_position == anchor)
			var view_height: float = 2.0 * distance * tan(deg_to_rad(fov * .5))
			assert(star.pixel_size * star.font_size * star.scale.x <= .07001 * view_height)
			if distance == 30.0:
				assert(star.scale == Vector3.ONE)
	# Exercise the exact pickup boundary and two removals in a single fast pass.
	star.global_position = Vector3(0, 1.35, 202)
	game.star_markers.park.global_position = Vector3(5, 1.35, 200)
	game.star_markers.canal.global_position = Vector3(8, 1.35, 202.01)
	game._collect_stars(Vector3(-10, 0, 200), Vector3(10, 0, 200))
	assert(game.collected_stars == PackedStringArray(["main_street", "park"]))
	assert(game.active_star_labels == game.star_markers.values())
	game._size_nearby_stars()
	print("Star height, distance recovery and multi-pickup boundary verified.")
