extends SceneTree
## Run once with a fresh XDG_DATA_HOME, then reuse it with -- --lifting and -- --loaded.
func _initialize() -> void:
	create_timer(50).timeout.connect(func():quit(1))
	check_resume.call_deferred()

func remember(game: Node3D, phase: String) -> void:
	game._save_checkpoint()
	var recovery = game.heavy_recovery
	var file := FileAccess.open("user://heavy-resume-expectation.dat",FileAccess.WRITE)
	file.store_var({"phase":phase,"truck":game.ambulance.global_transform,"target":recovery.targets[0].global_transform,"elapsed":recovery.elapsed,"wallet":game.wallet,"wheel_angles":recovery.checkpoint().wheel_angles})
	file.close()

func check_resume() -> void:
	var args := OS.get_cmdline_user_args()
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var recovery = game.heavy_recovery
	if args.is_empty():
		game._on_vehicle_selected(game.HEAVY_RECOVERY)
		game.start_button.pressed.emit()
		game.camera_button.pressed.emit()
		assert(game.cockpit_view)
		game.phone.open_button.pressed.emit()
		game.phone.take_job.pressed.emit()
		game.ambulance.position = recovery.destination()
		game.ambulance.rotation.y = PI
		recovery.advance(0)
		recovery.action()
		recovery.advance(1.5)
		assert(recovery.elapsed>1.5 and recovery.leg==0)
		remember(game,"lifting")
		print("PASS: saved during heavy underlift animation")
	else:
		var file := FileAccess.open("user://heavy-resume-expectation.dat",FileAccess.READ)
		assert(file!=null)
		var expected: Dictionary = file.get_var()
		file.close()
		assert(not game.road_checkpoint.is_empty())
		game._resume_road_checkpoint()
		assert(game.cockpit_view)
		assert(game.vehicle_index==game.HEAVY_RECOVERY and not game.free_drive)
		assert(game.ambulance.global_transform.is_equal_approx(expected.truck))
		assert(recovery.targets[0].global_transform.is_equal_approx(expected.target))
		assert(game.wallet==expected.wallet)
		assert(is_equal_approx(recovery.elapsed,expected.elapsed))
		if args==PackedStringArray(["--lifting"]):
			assert(expected.phase=="lifting" and recovery.leg==0)
			for frame in 140: recovery.advance(1.0/60)
			assert(recovery.loaded() and recovery.elapsed==0)
			game.mouse_gas=true
			for frame in 100:
				game._drive(1.0/60)
				recovery.advance(1.0/60)
			game.mouse_gas=false
			game.speed=0
			remember(game,"loaded")
			print("PASS: reopened animation, completed pickup and saved loaded convoy")
		else:
			assert(args==PackedStringArray(["--loaded"]))
			assert(expected.phase=="loaded" and recovery.leg==1)
			assert(recovery.payload()>13000)
			recovery.advance(0)
			assert(recovery.targets[0].global_position.distance_to(expected.target.origin)<.005)
			assert(recovery.checkpoint().wheel_angles==expected.wheel_angles)
			assert(recovery.convoy_clear(game.ambulance.global_transform))
			print("PASS: reopened loaded convoy with attachment, wheel angles and delivery destination")
	game._finish_quit(false)
