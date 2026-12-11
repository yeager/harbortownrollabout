extends SceneTree
## Separate processes: -- --seed-bus (or --seed-truck), then -- --resume.
func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var recovery = game.heavy_recovery
	var args := OS.get_cmdline_user_args()
	if args==PackedStringArray(["--resume"]):
		var file := FileAccess.open("user://heavy-swap-expectation.dat",FileAccess.READ)
		assert(file!=null)
		var expected: Dictionary = file.get_var()
		file.close()
		assert(not game.road_checkpoint.is_empty())
		game._resume_road_checkpoint()
		assert(game.vehicle_index==3 and not game.free_drive)
		assert(recovery.loaded() and recovery.leg==expected.leg)
		assert(game.parked_cars[game.HEAVY_RECOVERY].transform.is_equal_approx(expected.truck))
		assert(game.ambulance.transform.is_equal_approx(expected.car))
		recovery.advance(0)
		assert(recovery.targets[expected.leg/2].global_transform.is_equal_approx(expected.target))
		game.paused=true
		game._on_vehicle_selected(game.HEAVY_RECOVERY)
		game.paused=false
		recovery.advance(0)
		assert(game.ambulance.transform.is_equal_approx(expected.truck))
		assert(recovery.targets[expected.leg/2].global_transform.is_equal_approx(expected.target))
		assert(recovery.convoy_clear(game.ambulance.transform))
		assert(game._mission_destination().x==recovery.HOME.x)
		print("PASS: reopened parked loaded convoy, reboarded and retained delivery destination, leg ",recovery.leg)
	else:
		assert(args in [PackedStringArray(["--seed-bus"]),PackedStringArray(["--seed-truck"])])
		game._on_vehicle_selected(game.HEAVY_RECOVERY)
		game.start_button.pressed.emit()
		game.phone.open_button.pressed.emit()
		game.phone.take_job.pressed.emit()
		recovery.leg=2 if args[0]=="--seed-truck" else 0
		recovery.advance(0)
		game.ambulance.position=recovery.destination()
		game.ambulance.position.y=game._surface_height(game.ambulance.position.x,game.ambulance.position.z)
		game.ambulance.rotation.y=PI
		game.speed=0
		recovery.action()
		assert(recovery.elapsed>0)
		for step in 230: recovery.advance(1.0/60)
		assert(recovery.loaded())
		var truck: Transform3D = game.ambulance.transform
		game.paused=true
		game._on_vehicle_selected(3)
		game.paused=false
		recovery.advance(0)
		game._save_checkpoint()
		var file := FileAccess.open("user://heavy-swap-expectation.dat",FileAccess.WRITE)
		file.store_var({"leg":recovery.leg,"truck":truck,"car":game.ambulance.transform,"target":recovery.targets[recovery.leg/2].global_transform})
		file.close()
		print("PASS: saved other car with parked heavy load, leg ",recovery.leg)
	game._finish_quit(false)
