extends SceneTree
const Scene:=preload("res://main.tscn")
func _initialize():run.call_deferred()
func normal(game):
	game.walker.hide()
	game.ambulance.show()
	game.cockpit_view=false
	game.ambulance.position=Vector3(-80,game._surface_height(-80,2.35),2.35)
	game.ambulance.rotation.y=-PI/2
	game.orbit_angle=0
	game._update_camera(0,true)
func height(game)->float:return game.camera.position.y-game.ambulance.position.y
func fresh():
	var game=Scene.instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	game._on_vehicle_selected(66)
	game._start_game()
	game.set_process(false)
	normal(game)
	return game
func unchanged_mode(game,label:String):
	game.orbit_height=0
	game.road_camera_height_untouched=true
	game._update_camera(0,true)
	var eye:Transform3D=game.camera.global_transform
	var fov:float=game.camera.fov
	var ear:Vector3=game.listener.global_position
	game.orbit_height=0 # An explicitly chosen legacy/custom view.
	game._update_camera(0,true)
	assert(game.camera.global_transform.is_equal_approx(eye),label+" inherited road-only elevation")
	assert(game.camera.fov==fov and game.listener.global_position.is_equal_approx(ear))
func run():
	var game=await fresh()
	assert(absf(height(game)-6.75)<.001,"Untouched normal road camera was not raised 0.75 m")
	assert(game.camera.fov==58)
	var ear:Vector3=game.listener.global_position
	game._look_around(Vector2.ZERO)
	game._update_camera(0,true)
	assert(absf(height(game)-6.75)<.001 and game.road_camera_height_untouched)
	game._look_around(Vector2(15,0))
	game._update_camera(0,true)
	assert(absf(height(game)-6.75)<.001,"First horizontal orbit jumps in height")
	assert(not game.road_camera_height_untouched and is_equal_approx(game.orbit_height,.75))
	game._look_around(Vector2(0,-10))
	game._update_camera(0,true)
	assert(absf(height(game)-6.53)<.001,"Mouse height rate changed")
	assert(game.listener.global_position.is_equal_approx(ear))
	for custom:float in [-1.8,0.0,1.5,4.0]:
		game.orbit_height=custom
		game._update_camera(0,true)
		assert(absf(height(game)-(6.0+custom))<.001,"Explicit custom orbit height was changed")
	game.free()
	await process_frame
	game=await fresh()
	Input.action_press("camera_raise")
	game._update_camera_height_input(1.0/60)
	Input.action_release("camera_raise")
	game._update_camera(0,true)
	assert(absf(height(game)-6.80)<.001,"First PgUp does not move continuously by 0.05 m")
	game.orbit_height=1.5
	game._toggle_pause()
	game._toggle_pause()
	game._load_preferences()
	game._update_camera(0,true)
	assert(absf(height(game)-7.5)<.001,"Pause/preferences reset a custom view")
	game._toggle_pause()
	game._on_vehicle_selected(game.SCHOOL_CAR)
	game._toggle_pause()
	normal(game)
	game._toggle_camera_view()
	assert(game.cockpit_view and game.vehicle_index in game.DRIVER_VIEW_VEHICLES)
	unchanged_mode(game,"Driver cockpit")
	game.cockpit_view=false
	for key:String in ["combine","mobile_crane","warehouse_forklift"]:
		assert(game.workplace_activities.start(game,key),"Actual work-site start failed: "+key)
		unchanged_mode(game,key+" site camera")
		game.workplace_activities.leave(game)
	game._toggle_pause()
	game._on_vehicle_selected(game.LADDER_TRUCK)
	game._toggle_pause()
	normal(game)
	game.ambulance.rotation.y=0
	game.orbit_height=0
	game.road_camera_height_untouched=true
	# Isolate the height blend here. Full garage/canopy geometry is covered
	# separately by the unchanged wash/bridge/height scenarios and screenshots.
	var buildings:Array[AABB]=game.building_bounds.duplicate()
	var canopies:Array[AABB]=game.canopy_camera_bounds.duplicate()
	game.building_bounds.clear()
	game.canopy_camera_bounds.clear()
	var previous:=INF
	for step in 13:
		var z:float=game.STATION_LADDER_BAY.y+18.2-step*.05
		game.ambulance.position=Vector3(game.STATION_LADDER_BAY.x,game._surface_height(game.STATION_LADDER_BAY.x,z),z)
		game._update_camera(0,true)
		var current:float=height(game)
		if is_finite(previous):assert(absf(current-previous)<.06,"Garage height blend jumps at its boundary")
		previous=current
	game.building_bounds=buildings
	game.canopy_camera_bounds=canopies
	game.free()
	await process_frame
	print("Default road elevation, continuous mouse/PgUp input, explicit custom views, pause/preferences and actual cockpit/site modes passed")
	quit()
