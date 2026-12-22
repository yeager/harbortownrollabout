extends SceneTree
const Walk = preload("res://scripts/ferry_walk.gd")
func _initialize():call_deferred("probe")
func probe():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	game.walker.show()
	var nav:=Walk.new()
	var access=game.ferry_access
	for landing in 2:
		nav.reset(game)
		game.ferry_passenger=false
		game.wave_time=landing*29.0+1.0
		game.ferry_delay=0
		game._update_moorings(0)
		var sign_z:float=access.SIGNS[landing]
		var z:float=access.LANDINGS[landing]
		game.walker.position=Vector3(68,-.28,z+sign_z*7.4)
		access.advance(game,1.0)
		assert(access.opening[landing]>.98)
		var outside:=Vector3(68,0,z+sign_z*6.68)
		var inside:=Vector3(68,0,z+sign_z*6.44)
		outside.y=access.height(game,outside.x,outside.z)
		inside.y=access.height(game,inside.x,inside.z)
		var scale:Vector3=game.walker.global_basis.get_scale()
		assert(not nav.try_board_step(game,outside+Vector3.UP*3,inside+Vector3.UP*3))
		assert(nav.try_board_step(game,outside,inside),"Supported physical ramp crossing did not attach nav")
		assert(nav.active and nav.clear(game,nav.local_position))
		nav.local_heading=0.0 if sign_z>0 else PI
		for frame in 100:
			nav.advance(game,.02,Vector2(0,-1))
			if absf(nav.local_position.z)<5.4:break
		assert(absf(nav.local_position.z)<5.4,"Open gate/deck transition blocked")
		nav.velocity=Vector3.ZERO
		nav.local_heading=PI if sign_z>0 else 0.0
		for frame in 100:
			nav.advance(game,.02,Vector2(0,-1))
			if not nav.active:break
		assert(not nav.active,"Supported outward ramp crossing did not release nav")
		assert(game.walker.global_basis.get_scale().is_equal_approx(scale))
		var sole:Vector3=game.walker.global_position+Vector3.UP*nav.foot_offset
		assert(absf(sole.y-access.height(game,sole.x,sole.z))<.005)
		assert(nav.checkpoint(game).is_empty())
		game.wave_time=landing*29.0+10
		game._update_moorings(0)
		access.advance(game,1.0)
		assert(not nav.try_board_step(game,outside,inside),"Underway vessel allowed attachment")
		print("FERRY_NAV_TRANSFER_PASS landing=",landing," sole=",sole," scale=",scale)
	nav.dispose()
	game._finish_quit(false)
