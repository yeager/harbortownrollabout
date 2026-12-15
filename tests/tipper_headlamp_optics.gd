extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for index in [game.TIPPER, game.HOOKLIFT_TRUCK]:
		game._on_vehicle_selected(index)
		var lenses = game.vehicle_model.find_children("Projector headlight*", "MeshInstance3D", true, false)
		var passive = game.vehicle_model.find_children("Tipper headlamp*", "MeshInstance3D", true, false)
		assert(lenses.size() == 2 and passive.size() == 8)
		assert(game.headlights.size() == 2)
		for night in [false, true]:
			game.time_mode = 1 if night else 0
			game._update_daylight(0)
			for lens in lenses:
				var material = lens.get_active_material(0)
				assert((material.emission_enabled and material.emission_energy_multiplier > 0) == night)
			for beam in game.headlights: assert(beam.visible == night)
			var optics = game._high_beam_lenses(game.vehicle_model, index)
			assert(optics.size() == 8)
			var originals: Array = []
			for optic in optics: originals.append(optic.get_active_material(0))
			game.player_high_beams.show()
			for optic in optics:
				var material = optic.get_active_material(0)
				assert(material.emission_enabled and material.emission_energy_multiplier == 4.0)
			for optic in passive:
				var material = optic.get_active_material(0)
				assert(not material.emission_enabled or material.emission_energy_multiplier == 0)
			game.player_high_beams.hide()
			for i in optics.size(): assert(optics[i].get_active_material(0) == originals[i])
		print("PASS headlamp optics, passive housings, day/night and high-beam restoration: ", index)
	game._finish_quit(false)
