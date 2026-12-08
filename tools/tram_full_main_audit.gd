extends SceneTree
## Check driving, boarding and checkpoints using a fresh XDG_DATA_HOME.

func _initialize() -> void:
	run.call_deferred()

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)

func run() -> void:
	var save_path := preload("res://l10n/localization.gd").SETTINGS_PATH
	if FileAccess.file_exists(save_path):
		fail("Use a fresh XDG_DATA_HOME so this audit cannot overwrite an existing profile.")
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var tram = game.tram
	if tram.full_main == null or tram.section_axles.size() != 8:
		fail("The full-length train did not load onto the main track.")
		return
	game._select_gallery_activity(3)
	tram.stop_at_station(0)
	var route: Curve3D = tram.track
	var route_length := route.get_baked_length()
	tram.advance(1.0, true, 1.0, 0.0)
	if game.tram_mode != 2 or tram.open_station() != 0:
		fail("Driving mode did not start at an open A35 platform.")
		return
	var bellows := tram.full_main.visual.find_child("Inter-car bellows*", false, false) as MeshInstance3D
	if bellows == null:
		fail("Missing A35 articulation bellows.")
		return
	var initial_bellows := bellows.mesh
	tram.place_sections()
	if bellows.mesh != initial_bellows:
		fail("An unchanged articulation rebuilt its mesh.")
		return
	var changed_poses := 0
	var reused_poses := 0
	var covered := 0.0
	var seen: Dictionary[int, bool] = {}
	var span: float = tram.track.get_baked_length()
	for tick in 2300:
		var before: float = tram.distance
		var previous_mesh := bellows.mesh
		tram.advance(.25, true, 1.0, 0.0)
		if not is_equal_approx(tram.distance, before):
			if bellows.mesh == previous_mesh:
				reused_poses += 1
			else:
				changed_poses += 1
		covered += fposmod(tram.distance - before, span)
		var stop: int = tram.open_station()
		if stop >= 0:
			seen[stop] = true
		if seen.size() == 4 and covered >= span - .001 and stop >= 0:
			break
	if seen.size() != 4 or covered < span - .001:
		fail("Player-driven A35 missed stations or failed to complete the loop: %s, %.1f m" % [seen.keys(), covered])
		return
	if changed_poses == 0 or reused_poses == 0:
		fail("The bellows must bend in curves and reuse their mesh on straight track.")
		return
	print("A35 articulation rebuilt %d moving poses and reused %d." % [changed_poses, reused_poses])
	game._change_seat()
	if game.tram_mode != 0 or not game.walker.visible or tram.platform_at(game.walker.position) < 0:
		fail("The player did not step onto the A35 boarding platform.")
		return
	game._change_seat()
	if game.tram_mode != 1 or game.listener.get_parent() != tram.sections[1]:
		fail("The player could not reboard into the full-length saloon.")
		return
	print("Drove %.1f m in the A35, served four stops, exited and reboarded." % covered)
	# Save a trip between the last and first stops, then load it into a fresh game.
	var next_stop := 0
	var previous: int = tram.stops.size() - 1
	var progress := .43
	var expected := route_position(tram.stops[previous], tram.stops[next_stop], progress, route_length)
	tram.next_stop = next_stop
	tram.distance = expected
	tram.dwell = 0.0
	tram.velocity = 3.25
	game._save_checkpoint()
	var profile: String = game._profile_section()
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		fail("The current A35 checkpoint was not saved to disk.")
		return
	var current: Dictionary = config.get_value(profile, "road_checkpoint")
	if current.tram.get("full_length") != true:
		fail("The current A35 checkpoint did not record its geometry.")
		return
	var legacy: Dictionary = current.duplicate(true)
	legacy.tram.erase("full_length")
	var old_from: Vector2 = tram.STATION_CENTRES[previous]
	var old_to: Vector2 = tram.STATION_CENTRES[next_stop]
	legacy.tram.distance = route_position(
		route.get_closest_offset(Vector3(old_from.x, .04, old_from.y)),
		route.get_closest_offset(Vector3(old_to.x, .04, old_to.y)), progress, route_length)
	for checkpoint: Dictionary in [current, legacy]:
		config.set_value(profile, "road_checkpoint", checkpoint)
		if config.save(save_path) != OK:
			fail("Could not write the A35 checkpoint fixture.")
			return
		game.free()
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		tram = game.tram
		if game.tram_mode != 1 or tram.next_stop != next_stop or absf(tram.distance - expected) > .01 \
				or not is_equal_approx(tram.velocity, 3.25) or tram.open_station() != -1 \
				or game.listener.get_parent() != tram.sections[1]:
			fail("Could not resume the saved A35 passenger trip across the start of the loop.")
			return
	print("Current and legacy passenger checkpoints preserve route progress, speed and seat across the loop origin.")
	game._finish_quit(false)

func route_position(from: float, to: float, progress: float, span: float) -> float:
	return fposmod(from + progress * fposmod(to - from, span), span)
