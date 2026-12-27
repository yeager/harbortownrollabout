extends SceneTree
func _initialize():call_deferred("probe")
func select(game, alma: bool) -> void:
	game._select_player_profile(alma,false)
	game.ferry_walk.sync(game)
	var expected: Vector3 = Vector3.ONE * game._standing_scale()
	assert(game.walker.global_basis.get_scale().is_equal_approx(expected),"Attached boat pose overwrote selected avatar scale")
	assert(game.ferry_walk.avatar_scale.is_equal_approx(expected),"Collision measurements retained previous avatar scale")
func probe():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	game.walker.show()
	var nav=game.ferry_walk
	assert(nav.begin(game,Vector3(0,.68,5.2)))
	game.ferry_passenger=true
	game._toggle_pause()
	var open_position:Vector3=nav.local_position
	var axel_height:float=nav.body_height
	select(game,true)
	assert(nav.body_height<axel_height-.07,"Selected smaller avatar retained larger collision height")
	assert(nav.local_position.is_equal_approx(open_position))
	select(game,false)
	assert(absf(nav.body_height-axel_height)<.001)
	assert(nav.local_position.is_equal_approx(open_position))
	select(game,true)
	var smaller_points:Array[Vector3]=[]
	for x in [.9,1.0,1.135,1.25,1.35]:
		for sample in 25:
			var point:=Vector3(x,.68,3.8+sample*.025)
			var floor:float=nav.surface(game,point)
			if is_nan(floor):continue
			point.y=floor
			if nav.clear(game,point):smaller_points.append(point)
	select(game,false)
	var tight:=Vector3(INF,INF,INF)
	for point in smaller_points:
		if not nav.clear(game,point):tight=point;break
	assert(tight.is_finite(),"Actual stair fixture must distinguish the two avatar heights")
	select(game,true)
	assert(nav.begin(game,tight))
	nav.local_heading=.7
	nav.sync(game)
	var smaller_height:float=nav.body_height
	var recovery_before:int=nav.recovery_count
	select(game,false)
	assert(nav.body_height>smaller_height+.07)
	assert(nav.active and nav.clear(game,nav.local_position),"Larger avatar remained inside stair overhead")
	assert(nav.recovery_count==recovery_before+1)
	assert(nav.local_position.distance_to(tight)>.01 and nav.local_position.distance_to(tight)<1.1)
	assert(absf(nav.local_heading-.7)<.00001,"Recovery changed local heading")
	assert(nav.world_velocity(game)==Vector3.ZERO,"Paused avatar change introduced listener motion")
	var recovered:Vector3=nav.local_position
	select(game,true)
	assert(nav.local_position.is_equal_approx(recovered),"Smaller avatar moved despite valid clearance")
	assert(nav.clear(game,nav.local_position))
	print("FERRY_AVATAR_CHANGE_PASS tight=",tight," recovered=",recovered," axel_height=",axel_height," alma_height=",nav.body_height," scale=",game.walker.global_basis.get_scale())
	game._finish_quit(false)
