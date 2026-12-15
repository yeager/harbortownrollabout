extends SceneTree
## The actual exit path must drain audio and quit while simulation time is zero.
## -- --method-only isolates the actual extracted method; add
## --legacy-simulation-timer for the expected-failing regression control.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var method_only := "--method-only" in OS.get_cmdline_user_args()
	var game: Node
	if method_only:
		var source := FileAccess.get_file_as_string("res://scripts/main.gd")
		var first := source.find("func _finish_quit(")
		var last := source.find("\nfunc ",first+1)
		assert(first >= 0 and last > first)
		var method := source.substr(first,last-first)
		if "--legacy-simulation-timer" in OS.get_cmdline_user_args():
			assert(method.contains(", true, false, true).timeout"))
			method = method.replace(", true, false, true).timeout", ").timeout")
		var script := GDScript.new()
		script.source_code = "extends Node3D\nfunc _save_checkpoint() -> void: pass\n"+method
		assert(script.reload() == OK)
		game = Node3D.new()
		game.set_script(script)
	else:
		game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var deadline := maxf(2.0 if method_only else 20.0,AudioServer.get_output_latency()+1.0)
	create_timer(deadline,true,false,true).timeout.connect(func():
		printerr("FAIL: real-time quit deadline expired")
		quit(1))
	Engine.time_scale = 0
	print("CHECK: invoking actual quit path at zero simulation time; deadline ",deadline," real seconds")
	game._finish_quit(false)
