extends SceneTree

func _initialize() -> void:
	create_timer(160).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var emergency := [0, 1, 2, game.XC60_POLICE, game.LADDER_TRUCK, game.POLICE_MOTORCYCLE, game.DOCTOR_CAR, game.SANDCAT]
	var failures := 0
	assert(game.police_boat.find_children("Flash*PatrolModule", "MeshInstance3D", true, false).size() == 8)
	for machine in [game.mobile_crane, game.harvest_landmark.combine]:
		assert(machine.find_child("Amber warning beacon*", true, false) != null)
	for index in emergency + game.AMBER_VEHICLES:
		game._on_vehicle_selected(index)
		game.lights_on = false
		game._toggle_lights()
		var model: Node3D = game.vehicle_model
		var ok: bool = game.lights_on and game.vehicle_index == index
		if index in game.AMBER_VEHICLES:
			assert(game.player_roof_spills.is_empty() and not game._player_emergency_response())
		if index in [game.RECOVERY, game.HEAVY_RECOVERY]:
			assert(model.find_child("Blue beacon*", true, false) == null)
			assert(model.find_child("Blue optic*", true, false) == null)
			assert(game.blue_light_meshes.is_empty() and game.red_light_meshes.is_empty())
		if index in emergency:
			for pattern in ["Flash*SideModule", "Flash*RearModule"]:
				var lamps := model.find_children(pattern, "MeshInstance3D", true, false)
				ok = ok and lamps.size() == (4 if "Side" in pattern else 2)
				for phase in [0.0, .6]:
					game.light_phase = phase
					game._update_emergency_lights()
					for lamp in lamps:
						ok = ok and lamp.visible == (lamp.name.begins_with("FlashBlue") == (phase == 0.0))
		elif index == game.FARM_TRACTOR:
			ok = ok and game.tractor_beacon != null
		elif index == game.REFUSE:
			ok = ok and game.refuse_beacon != null
		else:
			var lenses := model.find_children("*", "MeshInstance3D", true, false).filter(
				func(part): return part.material_override != null and part.material_override == game.amber_optics)
			ok = ok and not lenses.is_empty() and game.amber_optics.get_shader_parameter("strength") == 1.0
			game.calm_mode = false
			game.steady_player_lights = false
			game.light_phase = .75
			game._update_emergency_lights()
			assert(is_equal_approx(game.amber_optics.get_shader_parameter("angle"), .75 * PI))
			game.calm_mode = true
			game._update_emergency_lights()
			assert(game.amber_optics.get_shader_parameter("angle") == 0.0)
			assert(game.amber_optics.get_shader_parameter("strength") == 1.0)
			game.calm_mode = false
		if not ok:
			printerr("Lamp failure ", index, " ", game.VEHICLE_NAMES_ALL[index])
			failures += 1
		game._toggle_lights()
		assert(not game.lights_on)
		if game.amber_optics:
			assert(game.amber_optics.get_shader_parameter("strength") == 0.0)
	game._on_vehicle_selected(4)
	assert(not game._has_warning_lights())
	print("Checked ", emergency.size(), " emergency and ", game.AMBER_VEHICLES.size(), " work vehicles, failures ", failures)
	game._finish_quit(false, int(failures > 0))
