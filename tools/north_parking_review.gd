extends SceneTree
## Diagnostic hardware views; captures go to the isolated user-data directory.
var output: String
func _initialize(): capture.call_deferred()
func capture():
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	output = OS.get_user_data_dir().path_join("north-parking-hardware")
	DirAccess.make_dir_recursive_absolute(output)
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game.radio_enabled = false
	game._sync_radio()
	game.time_mode = 2
	game.day_phase = .18
	game._update_daylight(0)
	if game.paused: game._toggle_pause()
	game._change_seat()
	game.walker.position=Vector3(-215.5,game._foot_height(-215.5,49),49)
	game._update_camera(0,true)
	game.ui.hide()
	game.camera.current=true
	game.camera.fov=52
	await shot(game,"overhead",Vector3(-206,24,44),Vector3(-207,0,50))
	await shot(game,"estate",Vector3(-216.9,1.3,46.6),Vector3(-213,.65,51.7))
	await shot(game,"entry",Vector3(-206.4,1.6,41.8),Vector3(-210,.2,48.5))
	await shot(game,"junction",Vector3(-223,1.6,47.5),Vector3(-214,.2,48.2))
	await shot(game,"approach",Vector3(-203,1.4,57),Vector3(-196,.55,53))
	var count:=0
	for batch in game.find_children("Depot parking paint*","MultiMeshInstance3D",true,false):
		for n in batch.multimesh.instance_count:
			var t:Transform3D=batch.global_transform*batch.multimesh.get_instance_transform(n)
			if absf(t.origin.z-52)<.02 and absf(t.origin.x+207)<16:
				count+=1
				for corner in [-.5,.5]:
					var p:=t*Vector3(corner,-.5,0)
					print("PAINT ",p," gap ",p.y - game._surface_height(p.x,p.z))
	print("MARKINGS ",count)
	game._finish_quit(false)
func shot(game,label,eye,target):
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	game.camera.global_position=eye
	game.camera.look_at(target)
	for i in 4:
		if game.paused:game._toggle_pause()
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==Vector2i(1280,800))
	assert(image.save_png(output.path_join(label+".png"))==OK)
	print("NORTH_PARKING_HARDWARE ",label," size=",image.get_size()," output=",output)
