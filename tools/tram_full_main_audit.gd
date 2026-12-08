extends SceneTree
## Check player controls and boarding on the default full-length tram.

func _initialize() -> void:
	run.call_deferred()

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)

func run() -> void:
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
	var old_from := route.get_closest_offset(tram.stations[0].position)
	var old_to := route.get_closest_offset(tram.stations[1].position)
	var old_position := fposmod(old_from + .5 * fposmod(old_to - old_from, route_length), route_length)
	var resumed: float = tram.restore_trip_distance(old_position, false)
	var expected: float = fposmod(tram.stops[0] + .5 * fposmod(tram.stops[1] - tram.stops[0], route_length), route_length)
	if not is_equal_approx(resumed, expected):
		fail("An older save did not preserve progress between stops.")
		return
	tram.advance(1.0, true, 1.0, 0.0)
	if game.tram_mode != 2 or tram.open_station() != 0:
		fail("Driving mode did not start at an open A35 platform.")
		return
	var covered := 0.0
	var seen: Dictionary[int, bool] = {}
	var span: float = tram.track.get_baked_length()
	for tick in 2300:
		var before: float = tram.distance
		tram.advance(.25, true, 1.0, 0.0)
		covered += fposmod(tram.distance - before, span)
		var stop: int = tram.open_station()
		if stop >= 0:
			seen[stop] = true
		if seen.size() == 4 and covered >= span - .001 and stop >= 0:
			break
	if seen.size() != 4 or covered < span - .001:
		fail("Player-driven A35 missed stations or failed to complete the loop: %s, %.1f m" % [seen.keys(), covered])
		return
	game._change_seat()
	if game.tram_mode != 0 or not game.walker.visible or tram.platform_at(game.walker.position) < 0:
		fail("The player did not step onto the A35 boarding platform.")
		return
	game._change_seat()
	if game.tram_mode != 1 or game.listener.get_parent() != tram.sections[1]:
		fail("The player could not reboard into the full-length saloon.")
		return
	print("Drove %.1f m in the A35, served four stops, exited and reboarded." % covered)
	game._finish_quit(false)
