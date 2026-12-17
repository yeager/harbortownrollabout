extends 'res://tests/vehicle_gallery_drive.gd'
## Focused cab regression, reusing the gallery's measured wheel-roll assertions.
## Broad gallery preflight currently stops on an unrelated automatic-traffic driver.
func _initialize() -> void:check_cab_drive.call_deferred()
func check_cab_drive() -> void:
	var game=preload('res://main.tscn').instantiate();root.add_child(game)
	for index in [game.REFUSE,game.TIMBER_TRUCK]:
		game.mode='menu';game._on_vehicle_selected(index);await game._start_game()
		game.set_process(false);game.set_physics_process(false)
		assert(game.player_wheels.size()==6 and game.road_driver.is_visible_in_tree())
		var before:Vector3;var roll:Array[Basis]
		Input.action_press('ui_up');Input.action_press('ui_right',.35)
		for frame in 60:
			before=game.ambulance.global_position;roll=wheel_bases(game.player_wheels)
			game._drive(1.0/60)
		Input.action_release('ui_up');Input.action_release('ui_right')
		var forward:Vector3=-game.ambulance.global_basis.z
		var travel:float=(game.ambulance.global_position-before).dot(forward)
		assert(travel>0 and check_roll(game.player_wheels,roll,travel,forward,game.VEHICLE_NAMES_ALL[index]))
		Input.action_press('ui_down')
		for frame in 90:game._drive(1.0/60)
		Input.action_release('ui_down');assert(is_zero_approx(game.speed))
		game._drive(1.0/60)
		Input.action_press('ui_down')
		for frame in 60:
			before=game.ambulance.global_position;roll=wheel_bases(game.player_wheels)
			game._drive(1.0/60)
		Input.action_release('ui_down')
		forward=-game.ambulance.global_basis.z
		travel=(game.ambulance.global_position-before).dot(forward)
		assert(travel<0 and check_roll(game.player_wheels,roll,travel,forward,game.VEHICLE_NAMES_ALL[index]))
		print('PASS cab forward, braking, reverse and all six measured wheel rolls ',game.VEHICLE_NAMES_ALL[index])
	game._finish_quit(false)
