extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var renders_frames := DisplayServer.get_name() != "headless"
	if renders_frames:
		for frame in 3:
			await RenderingServer.frame_post_draw
	for index in [0,1,2,game.XC60_POLICE,game.LADDER_TRUCK]:
		game._on_vehicle_selected(index)
		assert(game.player_roof_spills.size()==2,"Every emergency vehicle needs both alternating spill banks")
		var front_modules: Array[Node] = game.vehicle_model.find_children("Flash*FrontModule", "MeshInstance3D", true, false)
		assert(front_modules.size() == 4)
		var side_modules: Array[Node] = game.vehicle_model.find_children("Flash*SideModule", "MeshInstance3D", true, false)
		var rear_modules: Array[Node] = game.vehicle_model.find_children("Flash*RearModule", "MeshInstance3D", true, false)
		var mirror_modules: Array[Node] = game.vehicle_model.find_children("Flash*MirrorModule", "MeshInstance3D", true, false)
		var has_surround: bool = index in [0, 2, game.LADDER_TRUCK]
		assert(side_modules.size() == (4 if has_surround else 0))
		assert(rear_modules.size() == (2 if has_surround else 0))
		assert(mirror_modules.size() == (2 if index == game.XC60_POLICE else 0))
		game.lights_on=true
		game.last_night=1.0
		for phase in [0.0,.6]:
			game.light_phase=phase
			game._update_emergency_lights()
			var lit := 0
			for spill in game.player_roof_spills:
				assert(is_equal_approx(spill.omni_range,7.0))
				assert(is_equal_approx(spill.light_energy,2.4))
				assert(spill.light_color.b>spill.light_color.r*2.0)
				if spill.is_visible_in_tree(): lit+=1
			assert(lit==1,"Spill must follow the visible flashing bank")
			var front_lit := 0
			var white_lit := 0
			for module: MeshInstance3D in front_modules:
				if module.is_visible_in_tree():
					front_lit += 1
					var finish := module.get_active_material(0) as StandardMaterial3D
					if finish.emission.r > .8:
						white_lit += 1
			assert(front_lit == 2 and white_lit == 1, "Each phase needs one blue and one white front module")
			if has_surround:
				var live_sides := side_modules.filter(func(lamp: Node3D) -> bool: return lamp.is_visible_in_tree())
				assert(live_sides.size() == 2)
				var left: Vector3 = game.vehicle_model.to_local(live_sides[0].global_position)
				var right: Vector3 = game.vehicle_model.to_local(live_sides[1].global_position)
				assert(left.x * right.x < 0.0,
					"Each flash phase must show on both sides")
				assert(rear_modules.filter(func(lamp: Node3D) -> bool: return lamp.is_visible_in_tree()).size() == 1)
			if not mirror_modules.is_empty():
				assert(mirror_modules.filter(func(lamp: Node3D) -> bool: return lamp.is_visible_in_tree()).size() == 1)
		game.calm_mode = true
		game._update_emergency_lights()
		for spill in game.player_roof_spills: assert(spill.is_visible_in_tree())
		for module: MeshInstance3D in front_modules + side_modules + rear_modules + mirror_modules: assert(module.is_visible_in_tree())
		game.calm_mode = false
		game.steady_player_lights = true
		game.time_mode = 0
		game._update_daylight(0.0)
		for spill in game.player_roof_spills: assert(not spill.is_visible_in_tree() and is_zero_approx(spill.light_energy))
		for module: MeshInstance3D in front_modules + side_modules + rear_modules + mirror_modules: assert(module.is_visible_in_tree())
		game.time_mode = 1
		game._update_daylight(0.0)
		for spill in game.player_roof_spills:
			assert(spill.is_visible_in_tree() and is_equal_approx(spill.light_energy, 2.4))
		game.steady_player_lights = false
		game.lights_on=false
		game._update_emergency_lights()
		for spill in game.player_roof_spills: assert(not spill.is_visible_in_tree())
		for module: MeshInstance3D in front_modules + side_modules + rear_modules + mirror_modules: assert(not module.is_visible_in_tree())
	for index in [game.FARM_TRACTOR,game.HEAVY_RECOVERY]:
		game._on_vehicle_selected(index)
		assert(game.player_roof_spills.is_empty(),"Orange warning beacons must not cast blue light")
	game.last_night=1.0
	game.mode="playing"
	game.paused=false
	game.traffic_light_mode=0
	game._update_traffic_signals(0.0)
	for unit in game.emergency_traffic:
		assert(is_equal_approx(unit.spill.light_energy,2.4))
		assert(is_equal_approx(unit.spill.omni_range,7.0))
		for bank: Array in [unit.first_lamps, unit.second_lamps]:
			var front := bank.filter(func(lamp: Node) -> bool: return String(lamp.name).ends_with("FrontModule"))
			assert(front.size() == 2)
			var white := front.filter(func(lamp: MeshInstance3D) -> bool:
				return (lamp.get_active_material(0) as StandardMaterial3D).emission.r > .8)
			assert(white.size() == 1, "Traffic must retain the white emitter in each bank")
	for settings: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 2)]:
		game.calm_mode = settings.x == 1
		game.traffic_light_mode = settings.y
		var lit := settings.y != 2
		for phase in [.08, .45, .70, .95]:
			for unit in game.emergency_traffic:
				unit.phase = phase
			game._update_traffic_signals(0.0)
			for unit in game.emergency_traffic:
				assert(unit.spill.visible == lit)
				assert(not unit.high_beams.visible)
				for bank: Array in [unit.first_lamps, unit.second_lamps]:
					for lamp: MeshInstance3D in bank:
						assert(lamp.visible == lit)
	game.calm_mode = false
	game.traffic_light_mode = 1
	game.last_night = 0.0
	game._update_traffic_signals(0.0)
	for unit in game.emergency_traffic:
		assert(not unit.spill.visible)
		assert(unit.first_lamps[0].visible and unit.second_lamps[0].visible)
	game.last_night = 1.0
	game.paused=true
	game._update_traffic_signals(0.0)
	for unit in game.emergency_traffic:
		assert(not unit.spill.visible)
		for bank: Array in [unit.first_lamps, unit.second_lamps]:
			for lamp: MeshInstance3D in bank:
				assert(not lamp.visible)
	game.police_boat_lights_on=true
	assert(game.police_boat_spills.size()==2)
	for phase in [0.0,.6]:
		game.light_phase=phase
		game._update_emergency_lights()
		for i in 2:
			assert(game.police_boat_spills[i].visible==game.police_boat_beacons[i].emission_enabled)
			assert(is_equal_approx(game.police_boat_spills[i].light_energy,2.4))
	game.police_boat_lights_on=false
	game._update_emergency_lights()
	for spill in game.police_boat_spills: assert(not spill.visible)
	game.police_boat_lights_on = true
	game.calm_mode = true
	game.time_mode = 0
	game._update_daylight(0.0)
	for spill in game.police_boat_spills: assert(not spill.is_visible_in_tree() and is_zero_approx(spill.light_energy))
	for lens in game.police_boat_beacons: assert(lens.emission_enabled)
	game.time_mode = 1
	game._update_daylight(0.0)
	for spill in game.police_boat_spills:
		assert(spill.visible and is_equal_approx(spill.light_energy, 2.4))
	print("PASS: five emergency vehicles, alternating/steady/off/day/night spill, traffic and police boat")
	if renders_frames:
		# Let the final night sky complete its incremental radiance update.
		for frame in 10:
			await RenderingServer.frame_post_draw
	game._finish_quit(false)
