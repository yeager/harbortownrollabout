extends SceneTree
func _initialize():call_deferred("probe")
func walk_to(game, target: Vector3) -> void:
	game.walking_velocity=Vector3.ZERO
	Input.action_press("ui_up")
	for frame in 600:
		var difference:Vector3=target-game.walker.position
		difference.y=0
		if difference.length()<.10:break
		game.walker.rotation.y=atan2(-difference.x,-difference.z)
		game._walk(.025)
		assert(game._feet_supported(game.walker.position),"Approach lost real production foot support")
	Input.action_release("ui_up")
	print("WALK_SEGMENT target=",target," reached=",game.walker.position)
	assert(Vector2(game.walker.position.x-target.x,game.walker.position.z-target.z).length()<.12,"Real _walk could not reach end-on jetty")
func probe():
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	assert(game.walker.visible)
	var access=game.ferry_access
	var old_piers:int=game.pier_surfaces.size()
	access.build(game)
	assert(game.pier_surfaces.size()==old_piers)
	access.build(game)
	assert(game.pier_surfaces.size()==old_piers,"Building approaches twice duplicates collision/support")
	for landing in [0,1]:
		var sign_z:float=access.SIGNS[landing]
		var z:float=access.LANDINGS[landing]
		game.wave_time=landing*29.0+1.0
		game.ferry_delay=0
		game._update_moorings(0)
		game.walker.position=Vector3(54.0,game._foot_height(54.0,z),z)
		walk_to(game,Vector3(60.5,0,z))
		walk_to(game,Vector3(access.SHORE_X,0,z))
		walk_to(game,Vector3(access.SHORE_X,0,z+sign_z*8.0))
		walk_to(game,Vector3(68,0,z+sign_z*8.0))
		walk_to(game,Vector3(68,0,z+sign_z*7.40))
		assert(access.landing_at(game.walker.position)==landing)
		assert(access.near_boarding(game.walker.position)==landing)
		assert(is_nan(access.height(game,68,z+sign_z*6.70)),"Closed gate must not provide ramp support")
		var approach: Vector3 = game.walker.position
		game.walker.position = game.ferry.to_global(Vector3(0,.68,sign_z*5.2))
		access.advance(game,.5)
		assert(access.opening[landing]<.01, "Inward gate struck a waiting passenger")
		game.walker.position = approach
		access.advance(game,.5)
		assert(access.opening[landing]>.98)
		var near:Vector3=Vector3(68,0,z+sign_z*6.68)
		near.y=access.height(game,near.x,near.z)
		var far:Vector3=Vector3(68,0,z+sign_z*6.44)
		far.y=access.height(game,far.x,far.z)
		assert(is_finite(near.y) and is_finite(far.y))
		for point in [near, far]:
			assert(game._pier_height(point.x, point.z) == access.height(game, point.x, point.z))
		assert(access.can_board(game,near,far),"Child step through open ramp edge cannot board")
		assert(not access.can_board(game,far,near),"Alighting must not be mistaken for boarding")
		assert(access.can_disembark(game,far,near),"Open supported reverse crossing cannot alight")
		assert(not access.can_disembark(game,near,far),"Boarding must not be mistaken for alighting")
		assert(not access.can_board(game,near,far+Vector3.RIGHT*2),"Boarding accepts unsupported side jump")
		assert(not access.can_board(game,near+Vector3.UP*3,far+Vector3.UP*3),"Boarding accepts another deck or airborne position")
		var ramp:MeshInstance3D=access.ramps[landing]
		var sample:=Vector3(68,access.height(game,68,z+sign_z*6.8),z+sign_z*6.8)
		assert(absf(ramp.to_local(sample).y-.03)<.0001,"Support differs from visible ramp top")
		game.wave_time=landing*29.0+4.9
		game._update_moorings(0)
		game.walker.position=near
		assert(access.should_hold_departure(game,landing*29.0+4.9,landing*29.0+5.1))
		access.advance(game,.5)
		assert(access.opening[landing]>.98,"Gate closes on transferring child")
		game.walker.position = game.ferry.to_global(Vector3(0,.68,sign_z*5.2))
		assert(access.should_hold_departure(game,landing*29.0+4.9,landing*29.0+5.1))
		access.advance(game,.5)
		assert(access.opening[landing]>.98, "Closing gate struck a waiting passenger")
		game.walker.position=Vector3(54,0,z)
		access.advance(game,.5)
		assert(access.opening[landing]<.01)
		assert(not access.should_hold_departure(game,landing*29.0+4.9,landing*29.0+5.1),"Empty closed entrance holds every departure")
		assert(is_nan(access.height(game,68,z+sign_z*6.7)))
		game.wave_time=landing*29.0+10
		game._update_moorings(0)
		access.advance(game,.5)
		assert(access.docked_at(game)==-1 and not access.ramps[landing].visible)
		assert(not access.can_board(game,near,far))
		assert(not access.can_disembark(game,far,near))
		print("FERRY_END_APPROACH_OK landing=",landing," walked_to=",sample," static_sections=7 gate_pivot_present=",is_instance_valid(access.gates[landing]))
	# Regression: a 29/58-second empty macrostep has time to close during
	# the remaining dwell, while an occupied transfer still blocks it.
	for landing in [0,1]:
		var z:float=access.LANDINGS[landing]
		var sign_z:float=access.SIGNS[landing]
		var early:float=landing*29.0+1.0
		game.wave_time=early
		game.ferry_delay=0
		game._update_moorings(0)
		game.walker.position=Vector3(54,0,z)
		access.advance(game,.5)
		assert(access.opening[landing]>.98)
		assert(not access.should_hold_departure(game,early,early+29.0),"Empty macrostep freezes early dwell")
		assert(not access.should_hold_departure(game,early,early+58.0),"Empty full-cycle macrostep freezes early dwell")
		game.walker.position=Vector3(68,access.JETTY_TOP,z+sign_z*6.8)
		assert(access.should_hold_departure(game,early,early+29.0),"Macrostep departs through occupied transfer")
		assert(access.should_hold_departure(game,early,early+58.0),"Full-cycle macrostep skips occupied transfer")
		game.walker.position=Vector3(54,0,z)
		var late:float=landing*29.0+4.99
		game.wave_time=late
		game._update_moorings(0)
		assert(access.should_hold_departure(game,late,late+.016),"Late open gate permits premature departure")
		for tick in 32:
			access.advance(game,.016)
		assert(access.opening[landing]<.01,"Held-clock gate never finishes closing")
		assert(not access.should_hold_departure(game,late,late+.016),"Closed gate never releases late departure")
		game.wave_time=early
		game._update_moorings(0)
		access.advance(game,.5)
		assert(access.opening[landing]>.98,"Checkpoint rewind retains stale forced-closing state")
		print("FERRY_DEPARTURE_MACRO_OK landing=",landing)
	var hull:AABB=game.ferry_hull_bounds
	var max_roll:float=.045+288.0/game.Mass.FERRY_KG
	for distance in range(61):
		for heave in [-1.094,-.846]:
			for pitch in [-.045,.045]:
				for roll in [-max_roll,max_roll]:
					var pose:=Transform3D(Basis.from_euler(Vector3(pitch,0,roll)),Vector3(68,heave,lerpf(-72,-12,float(distance)/60)))
					var swept:AABB=pose*hull
					for fixed:AABB in access.fixed_bounds:
						assert(not swept.intersects(fixed),"Fixed end-on approach intersects moving/waving Lotten envelope")
	print("FERRY_END_ACCESS_OK: production walking approaches, ramp surface, gate hold/retraction, moving denial, swept fixed geometry")
	game._finish_quit(false)
