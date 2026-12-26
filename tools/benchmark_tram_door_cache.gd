extends SceneTree
const Candidate := preload("res://scripts/tram_full_length.gd")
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
	var tram = game.tram
	var asset := preload("res://vehicles/tram_full_length.glb")
	var a: Dictionary = Candidate.prepare_train(asset.instantiate(), tram)
	var b: Dictionary = Candidate.prepare_train(asset.instantiate(), tram)
	var span: float = tram.track.get_baked_length()
	Candidate.place_study(tram.track, tram.stops[0], span, a)
	Candidate.place_study(tram.track, tram.stops[0], span, b)
	var platform: MeshInstance3D = tram.stations[0].get_node("Island platform")
	# Prime the open plateau before timing repeated stationary calls.
	baseline.pose_study_doors(a, platform, 0, 1.0)
	Candidate.pose_study_doors(b, platform, 0, 1.0)
	for mode in [0,1,1,0]:
		var start := Time.get_ticks_usec()
		for i in 500:
			if mode == 0: baseline.pose_study_doors(a, platform, 0, 1.0)
			else: Candidate.pose_study_doors(b, platform, 0, 1.0)
		print("DOOR_CACHE_BENCH mode=", mode, " us=", Time.get_ticks_usec()-start)
	game.queue_free()
	await process_frame
	quit()
