extends SceneTree
## Measure real planted sole motion while turning through the city walking loop.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	var player: Node3D = game.walker
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		for turning in [false,true]:
			player.position = Vector3(-582, game._foot_height(-582,-71), -71)
			player.rotation.y = 0
			game.walking_velocity = Vector3.ZERO
			for i in 90:
				game._walk(1./60)
			var gait = player.get_meta("gait")
			var previous := [Vector3.INF,Vector3.INF]
			var held := [false,false]
			var drift := 0.0
			var total := 0.0
			var samples := 0
			var lift := 0.0
			var y0 := player.position.y
			Input.action_press("ui_right")
			if not turning:
				Input.action_press("ui_up")
			for frame in 270:
				game._walk(1./90)
				for i in 2:
					var shoe: Node3D = gait.shoes[i]
					var toe := shoe.to_global(Vector3(0,-gait.SOLE_HEIGHT,-.155))
					var heel := shoe.to_global(Vector3(0,-gait.SOLE_HEIGHT,.075))
					var planted := absf(toe.y-y0)<.00012 and absf(heel.y-y0)<.00012
					if frame>70 and planted and held[i]:
						var slip := toe.distance_to(previous[i])
						drift = maxf(drift,slip)
						total += slip
						samples += 1
					lift = maxf(lift,minf(toe.y,heel.y)-y0)
					previous[i]=toe
					held[i]=planted
			Input.action_release("ui_right")
			Input.action_release("ui_up")
			print("GROUND Alma=",alma," standing turn=",turning," samples=",samples," max slip=",drift," mean=",total/maxi(1,samples)," swing lift=",lift," final=",player.position)
			assert(samples>20 and drift<.0005 and lift>.025)
			for i in 100:
				game._walk(1./60)
			assert(absf(gait.lateral_shift)<.001 and absf(gait.jacket.rotation.y)<.001)
	game._finish_quit(false)
