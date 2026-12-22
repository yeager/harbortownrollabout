extends SceneTree
const Walk = preload("res://scripts/ferry_walk.gd")
var nav = Walk.new()
var game
var graphical := DisplayServer.get_name()!="headless"
func _initialize():call_deferred("probe")
func shot(label:String,eye:Vector3,target:Vector3):
	if graphical:
		game.camera.global_position=game.ferry.to_global(eye)
		game.camera.look_at(game.ferry.to_global(target))
		game.camera.current=true
		game.camera.fov=65
		for i in 2:await process_frame
		await RenderingServer.frame_post_draw
		var output := OS.get_user_data_dir().path_join("ferry-walk-route")
		DirAccess.make_dir_recursive_absolute(output)
		assert(root.get_texture().get_image().save_png(output.path_join(label+".png")) == OK)
func probe():
	root.mode = Window.MODE_WINDOWED
	root.size=Vector2i(1050,760)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	game._start_game()
	game.set_process(false)
	if game.paused:game._toggle_pause()
	game._change_seat()
	game.walker.show()
	nav.build(game)
	for leg in 2:
		game.ferry_helm.rotation.y=leg*PI
		game.ferry_helm.position.x=leg*.68
		nav._sync_geometry()
		var route:Array[Vector2]=[Vector2(0,5.79),Vector2(1.135,5.79),Vector2(1.135,4.69),Vector2(1.135,3.28),Vector2(-1.414,3.28),Vector2(-1.414,.46),Vector2(-.5,.46),Vector2(-.5,1.30),Vector2(.68,1.30)]
		if not nav.begin(game,Vector3(0,.68,5.2)):print("BEGIN FAILED");game._finish_quit(false,1);return
		var goal=route.back()
		var reverse=route.duplicate()
		reverse.reverse()
		route.append_array(reverse.slice(1))
		route.append(Vector2(0,5.2))
		for target in route:
			var start=nav.local_position
			var previous_scale:Vector3=game.walker.global_basis.get_scale()
			var distance:=0.0
			for i in 650:
				var p=nav.local_position
				var d:Vector2=target-Vector2(p.x,p.z)
				if d.length()<.001:break
				nav.local_heading=atan2(-d.x,-d.y)
				var speed=minf(1.35,d.length()*5)
				var travel=nav.advance(game,.01,Vector2(0,-speed/2.25))
				distance+=travel
				if travel<.0000005:
					print("STOP ",leg," ",p," -> ",target)
					game._finish_quit(false,1)
					return
			assert(game.walker.global_basis.get_scale().is_equal_approx(previous_scale),"Walking changed avatar scale")
			var saved:Dictionary=nav.checkpoint(game)
			assert(nav.restore(game,saved),"Waypoint checkpoint failed restore")
			print("TRAVERSED ",leg," ",start," -> ",nav.local_position," distance=",distance)
			if leg==0 and target==Vector2(1.135,4.69) and start.z>5:await shot("climb",Vector3(3.55,3.97,6.12),Vector3(.92,2.52,4.48))
			if leg==0 and target==Vector2(1.135,3.28) and start.z>4:await shot("landing",Vector3(3.9,5.44,6.54),Vector3(.33,3.52,3.12))
			if target==goal:await shot("helm"+str(leg),Vector3(-1.62,4.14,.36),Vector3(.45,3.69,.99))
		print("BOTH WAYS ",leg," height=",nav.body_height)
	game.ferry_helm.position.x=0
	game.ferry_helm.rotation.y=0
	assert(nav.begin(game,Vector3(-.6,2.8,.46)))
	var before_turn:Vector3=nav.local_position
	game.ferry_helm.rotation.y=PI
	nav.sync(game)
	assert(nav.clear(game,nav.local_position),"Rotating captain trapped stationary avatar")
	assert(nav.local_position.distance_to(before_turn)<.6,"Helm recovery moved too far")
	print("HELM_DYNAMIC_RECOVERY before=",before_turn," after=",nav.local_position," count=",nav.recovery_count)
	nav.dispose()
	game._finish_quit(false)
