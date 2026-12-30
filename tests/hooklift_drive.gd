extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var index: int = game.HOOKLIFT_TRUCK
	var tile := game.vehicle_selector.get_child(index) as Button
	assert(tile.text == "Hooklift truck" and tile.icon != null)
	tile.pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	game.set_physics_process(false)
	assert(game.vehicle_index == index and not game.free_drive and game.ambulance.visible and not game.parked_cars[index].visible)
	assert(game.player_wheels.size() == 6 and game.front_knuckles.size() == 2 and game.rear_tire_contacts.size() == 4)
	var panels := 0
	var shared: StandardMaterial3D
	for part: MeshInstance3D in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var base := part.mesh.surface_get_material(surface)
			if not base or base.resource_name != "Deep marine blue cab enamel":
				continue
			var enamel := part.get_active_material(surface) as StandardMaterial3D
			assert(enamel != base and (not shared or enamel == shared))
			assert(enamel.albedo_color == base.albedo_color and enamel.metallic == 0.0)
			assert(enamel.normal_enabled and enamel.normal_texture and enamel.roughness_texture)
			assert(enamel.cull_mode == BaseMaterial3D.CULL_BACK)
			preload("res://tests/helpers/closed_surface.gd").check(part.mesh, surface)
			shared = enamel
			panels += 1
	assert(panels == 8)
	var tyres = game.vehicle_model.find_children("Däck*", "MeshInstance3D", true, false)
	assert(tyres.size() == 6)
	for tyre: MeshInstance3D in tyres:
		assert(tyre.get_active_material(0).cull_mode == BaseMaterial3D.CULL_BACK)
		preload("res://tests/helpers/closed_surface.gd").check(tyre.mesh, 0)
	var start: Vector3 = game.ambulance.position
	var exit_z := start.z - 10.0
	var initial_wheels: Array[Basis] = []
	for wheel: Node3D in game.player_wheels:
		initial_wheels.append(wheel.basis)
	Input.action_press("ui_up", .4)
	for frame in 130:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.distance_to(start) > 2.2:
			break
	Input.action_release("ui_up")
	assert(game.ambulance.position.z < start.z - 2.0)
	for i in game.player_wheels.size():
		assert(not game.player_wheels[i].basis.is_equal_approx(initial_wheels[i]))
	var forward: Vector3 = game.ambulance.position
	game.speed = 0.0
	Input.action_press("ui_down", .4)
	for frame in 130:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.z > forward.z + 1.0:
			break
	Input.action_release("ui_down")
	assert(game.ambulance.position.z > forward.z + .8)
	game.speed = 0.0
	game._update_camera(0, true)
	print("Flakväx selected in gallery, six rolling wheels, two steered wheels, four rear contacts, forward and reverse verified.")
	game.cockpit_view = false
	Input.action_press("ui_up", .4)
	for frame in 800:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.z < exit_z:
			break
	Input.action_release("ui_up")
	assert(game.ambulance.position.z < exit_z, "The parked cars block the exit: " + str(game.ambulance.position))
	game.speed = 0.0
	game._change_seat()
	assert(game.walker.visible and game.parked_cars[index].visible)
	game._change_seat()
	assert(not game.walker.visible and not game.parked_cars[index].visible)
	game._finish_quit(false)
