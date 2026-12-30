extends SceneTree
func _initialize():call_deferred("probe")
func ray_clear(game, anchor: Vector3, eye: Vector3) -> bool:
	for solid:Dictionary in game.bridge_camera_solids:
		var bounds:AABB=solid.bounds
		var start:Vector3=solid.inverse*anchor
		if bounds.has_point(start):continue
		if bounds.intersects_segment(start,solid.inverse*eye)!=null:return false
	return true
func walk_level(game, position: Vector3) -> void:
	game.walker.position=position
	game.walker.rotation.y=PI*.5
	game.walking_velocity=Vector3.ZERO
	Input.action_press("ui_up")
	game._walk(.10)
	Input.action_release("ui_up")
	assert(game.walker.position.distance_to(position)>.01,"Walking level test did not move")
	assert(absf(game.walker.position.y-position.y)<.02,"Walking changed to the other bridge/jetty level")
func probe():
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	assert(game.walker.visible)
	var x:=68.0
	var z:=-4.0
	var low:float=game._pier_height(x,z)
	var high:float=game._surface_height(x,z)
	assert(absf(low+.28)<.001 and high>low+2)
	assert(absf(game._foot_height(x,z,low)-low)<.001)
	assert(absf(game._foot_height(x,z,high)-high)<.001)
	assert(game.ferry_access.landing_at(Vector3(x,low,z))==1)
	assert(game.ferry_access.landing_at(Vector3(x,high,z))==-1,"Bridge road is reported as ferry landing")
	walk_level(game,Vector3(x,high,z))
	walk_level(game,Vector3(x,low,z))
	var car:Node3D=game.parked_cars[7]
	game._set_parked_pose(7,Transform3D(Basis.IDENTITY,Vector3(67,high,z)))
	car.show()
	var exit:Vector3=game._road_exit_position(car,7)
	assert(exit.is_finite(),"No real clear bridge car exit found")
	assert(is_finite(game._pier_height(exit.x,exit.z)),"Car-exit case missed layered pier overlap")
	assert(absf(exit.y-game._surface_height(exit.x,exit.z))<.02,"Bridge car exit dropped to lower jetty")
	print("LAYERED_CAR_EXIT position=",exit," pier=",game._pier_height(exit.x,exit.z))
	car.hide()
	game.walk_camera_orbit=0
	game.walk_camera_height=0
	game.exit_camera_origin=Vector3.INF
	var solids:int=game.bridge_camera_solids.size()
	assert(solids>10)
	check_bridge_groups(game)
	for landing in [0,1]:
		var stop_z:float=game.FERRY_LANDINGS[landing]+game.ferry_access.SIGNS[landing]*8
		game.walker.position=Vector3(68,game._foot_height(68,stop_z,-.28),stop_z)
		game.walker.rotation.y=PI if landing==0 else 0
		game.ferry_passenger=false
		game._update_camera(0,true)
		var anchor:Vector3=game.walker.position+Vector3.UP*1.2
		assert(ray_clear(game,anchor,game.camera.position),"Normal landing camera sees through bridge slab")
		assert(game.camera.position.distance_to(anchor)>.4,"Camera collapsed onto player")
		if landing==1:assert(game.camera.position.y<game._surface_height(game.camera.position.x,game.camera.position.z)-.4,"Lower camera lifted onto bridge road")
		print("LAYERED_CAMERA landing=",landing," player=",game.walker.position," eye=",game.camera.position)
	for landing in [0,1]:
		game.ferry_passenger=false
		game.ferry_exit_requested=false
		game.ferry_walk.reset(game)
		game.wave_time=landing*29.0+1
		game.ferry_delay=0
		game._update_moorings(.5)
		assert(game.ferry_walk.begin(game,Vector3(0,.68,game.ferry_access.SIGNS[landing]*5.2)))
		game.ferry_passenger=true
		game.orbit_angle=0
		game.orbit_height=0
		game._update_camera(0,true)
		var sign_z:float=game.ferry_access.SIGNS[landing]
		assert((game.camera.position.z-game.walker.position.z)*sign_z>0,"Ferry end camera looks through the vessel at the player")
		assert(ray_clear(game,game.walker.position+Vector3.UP*.95,game.camera.position))
	var below:=Vector3(68,.8,-4)
	var above:=Vector3(68,4.0,-4)
	assert(game._clear_camera_view(below,above).is_equal_approx(above),"Opt-in bridge clipping changed unrelated cameras")
	var clipped:Vector3=game._clear_camera_view(below,above,true)
	assert(clipped.y<above.y and ray_clear(game,below,clipped))
	assert(game.bridge_camera_solids.size()==solids,"Camera updates rebuild bridge cache")
	print("FERRY_BRIDGE_CAMERA_HEIGHT_PASS low=",low," high=",high," cached_solids=",solids)
	game._finish_quit(false)

func check_bridge_groups(game) -> void:
	var saved_near: float = game.camera.near
	for solid: Dictionary in game.bridge_camera_solids:
		var pose: Transform3D = solid.transform
		assert(pose.basis.get_scale().is_equal_approx(Vector3.ONE))
		for near_clip in [.04, .05, .3]:
			game.camera.near = near_clip
			var offset := Vector3(1.5, 4, .5)
			var start := pose.origin - offset
			var end := pose.origin + offset
			var expected: Vector3 = game._clear_camera_view(start, end)
			# Compare the grouped result with every deck and beam in build order.
			for other: Dictionary in game.bridge_camera_solids:
				var bounds: AABB = other.bounds.grow(game.camera.near + .10)
				var local_start: Vector3 = other.inverse * start
				var hit = bounds.intersects_segment(local_start, other.inverse * expected)
				if hit != null and not bounds.has_point(local_start):
					var distance := start.distance_to(other.transform * hit)
					expected = start + start.direction_to(end) * maxf(.04, distance - .08)
			assert(game._clear_camera_view(start, end, true) == expected)
	game.camera.near = saved_near
