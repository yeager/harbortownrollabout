extends SceneTree
const Candidate := preload("res://scripts/full_tram_geometry.gd")
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var baseline_path := OS.get_environment("TRAM_BASELINE_SCRIPT")
	if baseline_path.is_empty():
		printerr("Set TRAM_BASELINE_SCRIPT to the extracted baseline script.")
		quit(1)
		return
	var baseline = load(baseline_path)
	if baseline == null:
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	var routes: Array[Curve3D] = [game.tram.track, game.tram.return_track]
	for mode in [0,1,1,0]:
		var start := Time.get_ticks_usec()
		for route in routes:
			var span := route.get_baked_length()
			for i in 2000:
				if mode == 0: baseline.full_train_pose(route, i*.43, span)
				else: Candidate.full_train_pose(route, i*.43, span)
		print("FULL_SEARCH_BENCH mode=", mode, " us=", Time.get_ticks_usec()-start)
	game.queue_free()
	await process_frame
	quit()
