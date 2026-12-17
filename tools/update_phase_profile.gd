extends SceneTree
## CPU attribution only. Headless results are not rendered FPS measurements.
## Use isolated XDG_DATA_HOME. Optional -- --samples=120.
class PhaseProbe extends RefCounted:
	var previous := 0
	var durations := {}
	func begin() -> void:
		previous = Time.get_ticks_usec()
		durations.clear()
	func mark(label: String) -> void:
		var now := Time.get_ticks_usec()
		durations[label] = (now - previous) / 1000.0
		previous = now

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var count := 120
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--samples="):
			count = option.trim_prefix("--samples=").to_int()
	assert(count > 0)
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.time_mode = 1
	game.radio_enabled = false
	game.radio.stop()
	game._sync_radio()
	var probe := PhaseProbe.new()
	game.update_phase_probe = probe
	var samples := {}
	var drive := "--drive" in OS.get_cmdline_user_args()
	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	var tram_trace := HashingContext.new()
	tram_trace.start(HashingContext.HASH_SHA256)
	var start: Vector3 = game.ambulance.position
	if drive: game.mouse_gas = true
	for frame in count + 10:
		game._process(1.0 / 60.0)
		if frame >= 10:
			for label in probe.durations:
				if not samples.has(label):
					samples[label] = []
				samples[label].append(probe.durations[label])
		if drive:
			var state := [game.ambulance.transform, game.speed]
			for item in game.traffic_data:
				state.append_array([item.actor.transform, item.speed, item.distance])
			trace.update(var_to_bytes(state))
			var rail := [game.tram.distance, game.tram.return_distance, game.tram.dwell, game.tram.return_wait_seconds]
			for car in game.tram.road_cars:
				rail.append_array([car.actor.transform, car.speed, car.offset, car.yield_target, car.get("yield_offset",0.0)])
			tram_trace.update(var_to_bytes(rail))
		await process_frame
	if drive:
		print("TRAM cars ", game.tram.road_cars.size(), " trace ", tram_trace.finish().hex_encode())
		print("DRIVE displacement ", game.ambulance.position.distance_to(start), " vehicles ", game.traffic_data.size(), " trace ", trace.finish().hex_encode())
	for label in samples:
		var values: Array = samples[label]
		values.sort()
		print("UPDATE_PHASE ", label, " median_ms=", values[values.size()/2], " samples=", values.size())
	print("CPU attribution only, display=", DisplayServer.get_name(), " vehicle=", game.vehicle_index)
	game.update_phase_probe = null
	game._finish_quit(false)
