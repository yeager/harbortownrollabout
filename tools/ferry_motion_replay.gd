extends RefCounted
## Test-only replay boundary. Keep production wake physics unchanged.
static func reset(game:Node3D) -> void:
	game.boat_wakes.clear()
	game._clear_wake_trails()
	game.ferry_delay=0.0
	game.ferry_speed_factor=1.0
	game.wave_time=0.0
	# Eight-second packet lifetime: replay the full history from departure.
	# No elapsed render time is used for this deterministic physics history.
	for frame in 450:
		game._update_moorings(1.0/60)
	game._clear_wake_trails()

static func snapshot(game:Node3D) -> Dictionary:
	return {"packets":game.boat_wakes.packets.duplicate(),"courses":game.boat_wakes.courses.duplicate(),
		"launch_cooldown":game.boat_wakes.launch_cooldown,"ferry_cooldown":game.boat_wakes.ferry_cooldown,
		"delay":game.ferry_delay,"speed":game.ferry_speed_factor,"pose":game.ferry.transform,
		"water_count":game.water_finish.get_shader_parameter("wake_packet_count"),
		"water_packets":game.water_finish.get_shader_parameter("wake_packets"),
		"water_courses":game.water_finish.get_shader_parameter("wake_courses")}
