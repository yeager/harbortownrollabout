extends SceneTree
## Inspect the moving avatar in the boat frame, including the actual treads.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	var nav = game.ferry_walk
	var player: Node3D = game.walker
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		for direction in [1,-1]:
			var start := Vector3(1.135,.68,5.89) if direction==1 else Vector3(1.135,2.785,3.38)
			assert(nav.begin(game,start))
			game.ferry_passenger=true
			nav.local_heading = 0 if direction==1 else PI
			nav.sync(game)
			for i in 50:
				game._animate_steps(player,0.0,1./60)
			var gait = player.get_meta("gait")
			var lowest := INF
			var highest := -INF
			var free := 0
			for i in 520:
				var stairs: bool = nav.on_companionway()
				var distance: float = nav.advance(game,.01,Vector2.UP)
				if stairs: assert(distance <= nav.STAIR_SPEED*.01+.00001)
				game._animate_steps(player,distance,.01,false,0,true,Vector3(0,0,-distance/player.scale.y))
				var minimum := INF
				for shoe: Node3D in gait.shoes:
					for z: float in [-.155,.075]:
						var local: Vector3 = game.ferry.to_local(shoe.to_global(Vector3(0,-gait.SOLE_HEIGHT,z)))
						var h: float = nav.surface(game,local,.49)
						if is_finite(h):
							minimum = minf(minimum,local.y-h)
				if is_finite(minimum):

					lowest=minf(lowest,minimum)
					highest=maxf(highest,minimum)
					if minimum>.005: free+=1
				if direction*(nav.local_position.z-(3.37 if direction==1 else 5.85))<0:break
			print("DECK Alma=",alma," direction=",direction," depth=",lowest," air=",highest," unsupported=",free," final=",nav.local_position," offset=",nav.foot_offset)
			assert(lowest>-.001 and highest<.005 and free==0)
			assert(absf(nav.local_position.y-(2.785 if direction==1 else .68))<.01)
			nav.active=false
			game.ferry_passenger=false
			player.position=Vector3(-582,game._foot_height(-582,-71),-71)
			for i in 50:
				game._animate_steps(player,0.0,1./60)
	game._finish_quit(false)
