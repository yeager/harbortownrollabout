extends SceneTree
## Render the actual playable machines in their authored workplaces.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(DisplayServer.get_name()!="headless")
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var output:=OS.get_environment("WORKPLACE_CAPTURE_OUT")
	assert(output.is_absolute_path())
	DirAccess.make_dir_recursive_absolute(output)
	for key in ["combine","mobile_crane","warehouse_forklift"]:
		var requested := OS.get_environment("WORKPLACE_CAPTURE_KEYS")
		if not requested.is_empty() and key not in requested.split(","): continue
		game.mode="menu"
		game._on_vehicle_selected(0)
		game.workplace_activities.select(game,key)
		game._start_game()
		game.time_mode=0
		game._update_daylight(0)
		game.weather.season_setting=2
		game.weather.weather_setting=1
		for tick in 100:game.weather.tick(1)
		game._process(.01)
		game.paused=true
		game.ui.hide()
		var subject:Node3D
		var target:Vector3
		var offset:Vector3
		match key:
			"combine":
				subject=game.harvest_landmark.combine
				target=subject.global_position+Vector3.UP*1.4
				offset=subject.global_basis*Vector3(-8,3.8,-7)
			"mobile_crane":
				subject=game.mobile_crane
				target=subject.global_position+Vector3(0,4.1,-.8)
				offset=Vector3(11,6,-10)
			"warehouse_forklift":
				subject=game.warehouse.loader
				target=subject.global_position+Vector3.UP*1.1
				offset=game.warehouse.global_basis*Vector3(-4.3,2.4,5.3)
		game.camera.global_position=target+offset
		game.camera.look_at(target)
		game.camera.fov=52 if key=="warehouse_forklift" else 45
		game.camera.current=true
		var points:Array[Vector3]=[]
		for part:GeometryInstance3D in subject.find_children("*","GeometryInstance3D",true,false):
			if not part.is_visible_in_tree():continue
			var bounds:AABB
			if part is MeshInstance3D and part.mesh: bounds=part.get_aabb()
			elif part is MultiMeshInstance3D and part.multimesh: bounds=part.get_aabb()
			else:continue
			for corner in 8:points.append(part.global_transform*bounds.get_endpoint(corner))
		assert(not points.is_empty())
		var safe:=root.get_visible_rect().grow(-12)
		var fitted:=false
		for attempt in 30:
			fitted=true
			for point in points:
				if game.camera.is_position_behind(point) or not safe.has_point(game.camera.unproject_position(point)):
					fitted=false
					break
			if fitted:break
			game.camera.global_position=target+(game.camera.global_position-target)*1.04
		assert(fitted,"Visible machine geometry would be cropped")
		for frame in 12:await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		assert(image.save_png(output.path_join(key+"-full.png"))==OK)
		image.resize(512,256,Image.INTERPOLATE_LANCZOS)
		assert(image.save_png("res://vehicles/menu_sites/"+key+".png")==OK)
		print("WORKPLACE_CAPTURE ",key," subject=",subject.get_path()," target=",target," camera=",game.camera.global_position," fitted_visible_corners=",points.size())
	game._finish_quit(false)
