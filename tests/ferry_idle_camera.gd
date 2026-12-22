extends SceneTree
func _initialize():call_deferred("probe")
func require(condition:bool,message:String)->bool:
	if condition:return true
	printerr("FERRY_IDLE_CAMERA_FAIL: ",message)
	quit(1)
	return false
func arm_idle(game)->bool:
	game._update_camera(0,true)
	game._update_camera(0)
	game._update_camera(20.1)
	return game.idle_camera_active
func bridge_ray_clear(game,anchor:Vector3,eye:Vector3)->bool:
	for solid:Dictionary in game.bridge_camera_solids:
		var bounds:AABB=solid.bounds
		var from:Vector3=solid.inverse*anchor
		if bounds.has_point(from):continue
		if bounds.intersects_segment(from,solid.inverse*eye)!=null:return false
	return true
func held_wave_idle(game,landing:int)->bool:
	game.ferry_passenger=false
	game.ferry_exit_requested=false
	game.ferry_walk.reset(game)
	game.wave_time=landing*29.0+1
	game.ferry_delay=0
	game._update_moorings(.5)
	if not require(game.ferry_walk.begin(game,Vector3(0,.68,game.ferry_access.SIGNS[landing]*5.2)),"Wave fixture could not board"):return false
	game.ferry_passenger=true
	game.ferry_walk.local_heading=0
	game.ferry_walk.sync(game)
	game._update_camera(0,true)
	game._update_camera(0)
	var stable:Vector3=game.ferry_walk.local_position
	var previous_recovered:Transform3D=game.ferry.global_transform.affine_inverse()*game.walker.global_transform
	var inverse_jitter:=0
	var heading_changes:=0
	var horizontal_changes:=0
	var resets:=0
	for frame in 1500:
		var seconds:float=game.idle_camera_seconds
		game.wave_time+=1.0/60
		game.ferry_delay+=1.0/60
		game._update_moorings(0)
		var recovered:Transform3D=game.ferry.global_transform.affine_inverse()*game.walker.global_transform
		if not recovered.is_equal_approx(previous_recovered):inverse_jitter+=1
		previous_recovered=recovered
		var heading:=Vector2(game.ferry.global_basis.z.x,game.ferry.global_basis.z.z).normalized()
		if heading.distance_squared_to(game.idle_camera_heading)>.0004:heading_changes+=1
		var movement:Vector3=game.ferry.global_position-game.idle_camera_origin
		if Vector2(movement.x,movement.z).length_squared()>.0004:horizontal_changes+=1
		game._update_camera(1.0/60)
		if game.idle_camera_seconds<seconds:resets+=1
		if not require(game.ferry_walk.local_position.is_equal_approx(stable),"Held waves changed authoritative local position"):return false
	print("FERRY_IDLE_WAVES landing=",landing," active=",game.idle_camera_active," idle_seconds=",game.idle_camera_seconds," world_inverse_jitter=",inverse_jitter," heading_changes=",heading_changes," horizontal_changes=",horizontal_changes," resets=",resets)
	return require(game.idle_camera_active,"Stationary attached ferry never arms idle orbit under real waves")

func probe():
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	for landing in [0,1]:
		if not held_wave_idle(game,landing):return
		game.ferry_passenger=false
		game.ferry_exit_requested=false
		game.ferry_walk.reset(game)
		game.wave_time=landing*29.0+1
		game.ferry_delay=0
		game._update_moorings(.5)
		var point:=Vector3(0,.68,game.ferry_access.SIGNS[landing]*5.2)
		if not require(game.ferry_walk.begin(game,point),"Actual deck begin failed"):return
		game.ferry_passenger=true
		if not require(arm_idle(game),"Stationary ferry did not enter orbit"):return
		var previous:Vector3=game.ferry_walk.local_position
		game.ferry_walk.advance(game,.10,Vector2.UP)
		if not require(game.ferry_walk.local_position.distance_to(previous)>.01,"Walking fixture did not move"):return
		game._update_camera(1.0/60)
		if not require(not game.idle_camera_active,"Local walking aboard left ferry idle orbit active"):return
		if not require(arm_idle(game),"Ferry orbit did not rearm for turning"):return
		game.ferry_walk.local_heading+=.005
		game.ferry_walk.sync(game)
		game._update_camera(1.0/60)
		if not require(not game.idle_camera_active,"Local turn aboard left ferry idle orbit active"):return
		if not require(arm_idle(game),"Ferry orbit did not rearm for bridge ray sweep"):return
		for step in 120:
			game._update_camera(TAU/(120*game.IDLE_CAMERA_ORBIT_SPEED))
			var focus:Vector3=game.ferry.global_position+Vector3.UP*1.8
			if not require(bridge_ray_clear(game,focus,game.camera.global_position),"Ferry idle ray crosses bridge solid"):return
		print("FERRY_IDLE_ONBOARD_PASS landing=",landing)
		game.ferry_passenger=false
		game.ferry_walk.reset(game)
		var z:float=game.FERRY_LANDINGS[landing]+game.ferry_access.SIGNS[landing]*8
		game.walker.position=Vector3(68,game._foot_height(68,z,-.28),z)
		game.walker.rotation.y=PI if landing==0 else 0
		game.walking_velocity=Vector3.ZERO
		game.exit_camera_origin=Vector3.INF
		if not require(arm_idle(game),"Lower landing did not enter walking orbit"):return
		for step in 120:
			game._update_camera(TAU/(120*game.IDLE_CAMERA_ORBIT_SPEED))
			var focus:Vector3=game.walker.global_position+Vector3.UP*1.1
			if not require(bridge_ray_clear(game,focus,game.camera.global_position),"Lower-landing idle ray crosses bridge solid"):return
		print("FERRY_IDLE_LOWER_LANDING_PASS landing=",landing)
	# The old idle camera's default clearance path misses the actual slab.
	var lower_focus:=Vector3(68,-.28+1.1,-4)
	var blocked_desired:=lower_focus+Vector3(0,3.0,4.8)
	var old_eye:Vector3=game._clear_camera_view(lower_focus,blocked_desired)
	if not require(not bridge_ray_clear(game,lower_focus,old_eye),"Occlusion fixture does not reproduce the original concrete blocker"):return
	var new_eye:Vector3=game._clear_camera_view(lower_focus,blocked_desired,true)
	if not require(bridge_ray_clear(game,lower_focus,new_eye),"Opt-in idle bridge clearance failed blocked fixture"):return
	print("FERRY_IDLE_CAMERA_PASS: both ends, real local walking/turning interruption and 480 bridge-ray checks")
	game._finish_quit(false)
