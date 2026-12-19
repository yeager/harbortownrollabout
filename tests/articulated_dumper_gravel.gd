extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var sand = game.excavation_sand
	sand.remaining = 0
	sand.delivered = 4
	sand.hauled = 2
	game.tipper_load = 2
	game._update_tipper_load()
	game._update_mission_marker()
	assert(game.mission_marker.visible)
	var before: int = game.wallet
	for stop in [game.DUMPER_PICKUP,game.DUMPER_DROP]:
		if stop == game.DUMPER_PICKUP:
			game.ambulance.transform = Transform3D(Basis(Vector3.UP,-PI/2 - .43),stop)
		else:
			var empty: Array[AABB] = []
			for tick in 65:
				game.speed = 4
				game._drive_articulated_dumper(.05,empty)
				if game.speed == 0: break
			print("Drop ",game.ambulance.position, " aligned ",game._dumper_at_drop())
			assert(game._dumper_at_drop())
		game.speed = 0
		var rails: Array[AABB] = []
		game._drive_articulated_dumper(.05,rails)
		game._help_at_target()
		if stop == game.DUMPER_PICKUP:
			assert(game.dumper_load == 4 and sand.delivered == 0 and sand.hauled == 6)
			assert(game._vehicle_payload() == 2000 and game.dumper_gravel.visible)
			game.dumper_load = 0
			game._restore_gravel_progress()
			assert(game.dumper_load == 4 and game.tipper_load == 2 and game.parked_dumper_gravel.visible)
			game._help_at_target()
			assert(not game.dumper_vehicle.tipping)
			await capture(game,"loaded")
		else:
			assert(game.dumper_vehicle.tipping)
			assert(not game.mission_marker.visible)
			var heard := false
			game.sound_on = true
			for i in 121:
				game._process(.05)
				var sound: AudioStreamPlayer3D = game.vehicle_audio.tipper_gravel
				var running := is_instance_valid(sound) and sound.playing
				assert(running == game.tipper_falling_gravel.emitting)
				if running:
					assert(sound.global_position.is_equal_approx(game.tipper_falling_gravel.global_position))
				heard = heard or running
				if i == 30: await capture(game,"pour")
			assert(heard and not game.vehicle_audio.tipper_gravel.playing)
			assert(game.dumper_load == 0 and game.tipper_load == 2 and game.tipper_stockpile == 4)
			assert(sand.remaining == 0 and sand.hauled == 6 and game.wallet == before + 15)
			assert(not game.dumper_gravel.visible and not game.parked_dumper_gravel.visible)
			game._restore_gravel_progress()
			assert(game.tipper_stockpile == 4 and game.dumper_load == 0 and game.wallet == before + 15)
	print("AX40_GRAVEL PASS")
	game._finish_quit(false)

func capture(game: Node3D, stage: String) -> void:
	if not "--capture" in OS.get_cmdline_user_args(): return
	game.camera.global_position = game.ambulance.to_global(Vector3(10,9,10))
	game.camera.look_at(game.ambulance.position + Vector3.UP*2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("ax40-"+stage+".png"))
