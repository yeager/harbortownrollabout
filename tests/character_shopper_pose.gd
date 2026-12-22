extends SceneTree
## The walking and riding rigs share a hip, footwell and two handlebar targets.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.vehicle_selector.get_child(game.SHOPPER).pressed.emit()
	await game._start_game()
	game.set_process(false)
	var car: Node3D = game.ambulance
	var driver: Node3D = game.road_driver
	var player: Node3D = game.walker
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var rest := player.scale
		player.show()
		var landing := car.to_global(Vector3(-.96,0,.1))
		await game._step_through_shopper(car,landing,true)
		var gait = player.get_meta("gait")
		player.scale = driver.global_basis.get_scale()
		var pose: Node3D = driver.get_node("AlmaShopperLegs" if alma else "AxelShopperLegs")
		var mat: MeshInstance3D = game.vehicle_model.find_child("Rubber foot mat*",true,false)
		var space := car.global_transform.affine_inverse()
		var floor: AABB = (space*mat.global_transform)*mat.get_aabb()
		assert(player.global_position.distance_to(driver.global_position)<.001)
		for i in 2:
			var boot: MeshInstance3D = pose.get_node("Left boot" if i==0 else "Right boot")
			var sole: AABB = (space*boot.global_transform)*boot.get_aabb()
			var grip: Vector3 = game.cabin_wheel.to_global(game.driver_control_grip_points[i])
			var error: float = gait.palms[i].to_global(game.PALM_GRIP).distance_to(grip)
			var shoe: float = gait.shoes[i].global_position.distance_to(boot.global_position)
			print("TRIKE alma=",alma," side=",i," palm=",error," shoe=",shoe," tread=",sole.position.y-floor.end.y)
			assert(error < .005 and shoe < .001)
			assert(absf(sole.position.y-floor.end.y) < .009)
			assert(Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).encloses(Rect2(sole.position.x,sole.position.z,sole.size.x,sole.size.z)))
		await game._step_through_shopper(car,landing,false)
		assert(player.scale.is_equal_approx(rest))
		assert(player.position.distance_to(landing)<.001)
		player.hide()
	game._finish_quit(false)
