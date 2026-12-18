extends SceneTree
const Replay=preload("res://tools/ferry_motion_replay.gd")
func _initialize() -> void:run.call_deferred()
func run() -> void:
	Engine.time_scale=0
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	Replay.reset(game)
	var baseline:Dictionary=Replay.snapshot(game)
	assert(not baseline.packets.is_empty(),"Replay must retain actual ferry wake")
	var path:Array=[]
	for sample in 128:
		game.wave_time=7.5+sample/60.0
		game._update_moorings(1.0/60)
		path.append(var_to_bytes(Replay.snapshot(game)))
	var dirty:Dictionary=Replay.snapshot(game)
	assert(var_to_bytes(dirty)!=var_to_bytes(baseline),"Negative control must detect persistent history")
	for repeat in 3:
		Replay.reset(game)
		assert(var_to_bytes(Replay.snapshot(game))==var_to_bytes(baseline),"Reset must restore packets, cooldowns and shader state")
		for sample in 128:
			game.wave_time=7.5+sample/60.0
			game._update_moorings(1.0/60)
			assert(var_to_bytes(Replay.snapshot(game))==path[sample],"Exact replay diverged")
	print("FERRY_MOTION_REPLAY_OK: 3 x 128 exact wake/pose/shader snapshots; dirty-history negative control differs")
	game._finish_quit(false)
