extends SceneTree

func _initialize() -> void:
	probe.call_deferred()

func state(game, key: String) -> Vector3:
	match key:
		"combine": return game.harvest_landmark.combine.position
		"mobile_crane": return Vector3(game.mobile_crane.swing,game.mobile_crane.hook_height,0)
		"warehouse_forklift": return Vector3(0,0,game.warehouse.loader.position.z)
		"road_grader": return game.road_grader_job.machine.position
		"forestry_harvester": return game.forestry_harvester_job.machine.position
		"round_baler": return game.baler_job.machine.position
		"tree_spade": return game.tree_spade_job.machine.position
		"watering_tanker": return game.tanker_job.machine.position
		"wood_chipper": return game.wood_chipper_job.machine.position
		"snow_groomer": return game.snow_groomer_job.machine.position
		"road_rail": return game.road_rail_job.machine.position
		"track_tamper": return game.track_tamper_job.machine.position
		"amphibious_rescue": return game.amphibious_rescue_job.machine.position
		"rescue_hovercraft": return game.rescue_hovercraft_job.machine.position
		"telescopic_handler": return game.telehandler_job.machine.position
	return Vector3.ZERO

func probe() -> void:
	var arguments:=OS.get_cmdline_user_args()
	var key:=arguments[0]
	var stage:=arguments[1]
	var alma:=arguments.has("--alma")
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	if stage=="save":
		game._select_player_profile(alma,false)
		game.workplace_activities.select(game,key)
		game._start_game()
		Input.action_press(("ui_right" if stage=="resume" else "ui_left") if key=="mobile_crane" else "ui_up")
		for frame in 30:game._process(.02)
		Input.action_release("ui_up")
		Input.action_release("ui_left")
		Input.action_release("ui_right")
		for frame in 40:game._process(.02)
		game._save_checkpoint()
		var file:=FileAccess.open("user://workplace-resume-fixture.bin",FileAccess.WRITE)
		file.store_var({"key":key,"pose":state(game,key),"alma":alma})
		file.close()
		print("WORKPLACE_FRESH_SAVE ",key," alma=",alma)
	else:
		var file:=FileAccess.open("user://workplace-resume-fixture.bin",FileAccess.READ)
		assert(file!=null and not game.road_checkpoint.is_empty())
		var saved:Dictionary=file.get_var()
		file.close()
		var resume_button:Button=game.start_button.get_parent().get_node("ResumeCheckpoint")
		assert(game.tr(game.workplace_activities.entry(key).name) in resume_button.text,"Resume caption names the inactive road vehicle")
		game._resume_road_checkpoint()
		assert(game.play_as_alma==alma and saved.alma==alma)
		assert(game.workplace_activities.active(game)==key)
		assert(not game.ambulance.visible and state(game,key).distance_to(saved.pose)<.002)
		var before:=state(game,key)
		Input.action_press(("ui_right" if stage=="resume" else "ui_left") if key=="mobile_crane" else "ui_up")
		for frame in 10:game._process(.02)
		Input.action_release("ui_up")
		Input.action_release("ui_left")
		Input.action_release("ui_right")
		assert(state(game,key).distance_to(before)>.005,"Resumed normal process lost controls")
		print("WORKPLACE_FRESH_RESUME_PASS ",key," alma=",alma)
	game._finish_quit(false)
