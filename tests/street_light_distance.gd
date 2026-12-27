extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.time_mode = 2
	game.day_phase = .25
	game._update_daylight(0)
	game._update_street_light_render_distance(.2)
	var count: int = game.culled_street_lights.size()
	assert(count > 0)
	var target: SpotLight3D = game.culled_street_lights.keys()[0]
	var diffuser: MeshInstance3D = target.get_meta("street_diffuser")
	var changes := [0]
	target.visibility_changed.connect(func(): changes[0] += 1)
	var scans := 0
	var energy_changes := 0
	for step in range(1, 11):
		var previous_energy := target.light_energy
		game.day_phase = .25 + step * .004
		game._update_daylight(0)
		game._update_street_light_render_distance(.016)
		assert(not target.visible)
		if game.street_light_scan_age == 0.0:
			scans += 1
		if previous_energy != target.light_energy:
			energy_changes += 1
		for lamp: SpotLight3D in game.street_lights:
			if lamp.visible:
				assert(is_equal_approx(lamp.light_energy, game.last_night * 3.2))
	print("Dusk scans: ", scans, ", sampled hidden energy changes: ", energy_changes)
	print("Distant lights: ", count, ", sampled visibility changes during dusk: ", changes[0])
	if changes[0] != 0 or energy_changes != 0 or scans != 1:
		game._finish_quit(false, 1)
		return
	target.set_meta("service_outage", true)
	game._refresh_street_lamp_fault(target)
	assert(diffuser.material_override == game.broken_lamp_glass)
	target.remove_meta("service_outage")
	game._refresh_street_lamp_fault(target)
	if target.visible or changes[0] != 0 or diffuser.material_override != game.lamp_glass:
		printerr("Distant repair should restore only the diffuser")
		game._finish_quit(false, 1)
		return
	game.camera.global_position = target.global_position + Vector3.RIGHT * 67
	game._update_street_light_render_distance(.2)
	assert(not target.visible)
	game.camera.global_position = target.global_position + Vector3.RIGHT * 60
	game._update_street_light_render_distance(.2)
	assert(target.visible and changes[0] == 1)
	assert(is_equal_approx(target.light_energy, game.last_night * 3.2))
	# Move away while the lamp is broken, then repair it at a distance.
	target.set_meta("service_outage", true)
	game._refresh_street_lamp_fault(target)
	assert(not target.visible)
	game.camera.global_position = target.global_position + Vector3.RIGHT * 80
	game._update_street_light_render_distance(.2)
	target.remove_meta("service_outage")
	game._refresh_street_lamp_fault(target)
	assert(not target.visible and changes[0] == 2)
	game.camera.global_position = target.global_position + Vector3.RIGHT * 20
	game._update_street_light_render_distance(.2)
	assert(target.visible and changes[0] == 3)
	game.time_mode = 0
	game._update_daylight(0)
	game._update_street_light_render_distance(.2)
	assert(not target.visible and game.culled_street_lights.is_empty())
	# Compare the accelerated scans with independent per-lamp hysteresis.
	var outside := {}
	var checked := 0
	game.time_mode = 1
	game._update_daylight(0)
	for z in [-500, -88, 0, 110]:
		for i in 420:
			var view := Vector3(-410 + i * 1.1, 4, z)
			game.camera.global_position = view
			game._update_street_light_render_distance(.11)
			for lamp: SpotLight3D in game.street_lights:
				var distance := view.distance_squared_to(lamp.global_position)
				if distance > 70 * 70:
					outside[lamp] = true
				elif distance < 65 * 65:
					outside.erase(lamp)
				assert(game.culled_street_lights.has(lamp) == outside.has(lamp))
				assert(lamp.visible == (not outside.has(lamp) and not game._street_lamp_faulted(lamp)))
				checked += 1
	print("Street light state comparisons: ", checked)
	print("Street light distance passed")
	game._finish_quit(false)
