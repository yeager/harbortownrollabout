extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for path in ["tipper", "heavy_recovery", "track_coupe", "hooklift_truck"]:
		var actor := Node3D.new()
		root.add_child(actor)
		var model = load("res://vehicles/"+path+".glb").instantiate()
		actor.add_child(model)
		var lenses = game._auxiliary_high_beam_lenses(model)
		assert(lenses.size()==(2 if path=="track_coupe" else 6),path)
		var originals: Array = []
		for lens in lenses: originals.append(lens.get_surface_override_material(0))
		var origins: Array[Vector3] = [Vector3.ZERO]
		var beams = game._add_emergency_high_beams(actor,model,game.HEAVY_RECOVERY if path=="heavy_recovery" else -1,origins)
		assert(beams.get_child_count()==1+lenses.size())
		beams.show()
		for lens in lenses:
			var origin: Vector3 = actor.to_local(lens.to_global(lens.get_aabb().get_center())) + Vector3.FORWARD * .04
			var matching_beams: Array = beams.get_children().filter(func(beam: SpotLight3D) -> bool:
				return beam.position.is_equal_approx(origin))
			assert(matching_beams.size() == 1, "Each auxiliary lens needs one beam at its optical center")
			assert(lens.get_active_material(0).emission_enabled)
			assert(lens.get_active_material(0).emission_energy_multiplier==4.0)
		if path=="heavy_recovery":
			var capsules = model.find_children("Heavy headlamp emitter*","MeshInstance3D",true,false)
			assert(capsules.size()==4)
			for capsule in capsules: assert(capsule.get_active_material(0).emission_enabled)
			for cover in model.find_children("Heavy headlamp clear cover*","MeshInstance3D",true,false):
				assert(not cover.get_active_material(0).emission_enabled,"Clear covers must stay glass")
		beams.hide()
		for i in lenses.size(): assert(lenses[i].get_surface_override_material(0)==originals[i])
		actor.free()
	# Regression: previously unmatched authored optics must flash and restore.
	for index in [4,5,6,7,8,11,16,19,23,44,45,46,47,50,51]:
		var actor := Node3D.new()
		root.add_child(actor)
		var model = load(game.VEHICLE_SCENES_ALL[index]).instantiate()
		actor.add_child(model)
		var optics = game._high_beam_lenses(model,index)
		assert(optics.size()>=2 if index!=16 else optics.size()>=1,game.VEHICLE_NAMES_ALL[index])
		for optic in optics:
			assert("retaining ring" not in String(optic.name).to_lower() and "pod" not in String(optic.name).to_lower())
		var originals: Array = []
		for optic in optics: originals.append(optic.get_surface_override_material(0))
		var origins: Array[Vector3] = [Vector3.ZERO]
		var beams = game._add_emergency_high_beams(actor,model,index,origins)
		beams.show()
		for optic in optics:
			assert(optic.get_active_material(0).emission_energy_multiplier==4.0)
		beams.hide()
		for i in optics.size(): assert(optics[i].get_surface_override_material(0)==originals[i])
		actor.free()
	for index in [game.SPORT_SEDAN, game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK]:
		game._on_vehicle_selected(index)
		var finished_optics = game._high_beam_lenses(game.vehicle_model,index)
		assert(finished_optics.size() >= 2)
		var finished_originals: Array = []
		for optic in finished_optics: finished_originals.append(optic.get_surface_override_material(0))
		game.player_high_beams.show()
		for optic in finished_optics:
			assert(optic.get_active_material(0) is ShaderMaterial)
			assert(optic.get_active_material(0).get_shader_parameter("high_beam_energy")==4.0)
		game.player_high_beams.hide()
		for i in finished_optics.size(): assert(finished_optics[i].get_surface_override_material(0)==finished_originals[i])
	game._on_vehicle_selected(game.TIPPER)
	game.start_button.pressed.emit()
	game.lights_on = false
	game._update_player_high_beams()
	assert(not game.player_high_beams.visible)
	for beam in game.headlights: assert(beam.position.y<3.0,"Roof extras must not be dipped beams")
	game.flash_button.pressed.emit()
	assert(game.player_high_beams.visible,"Touch button must trigger high beams")
	game._update_complaint_flashes(.22)
	game._update_player_high_beams()
	assert(not game.player_high_beams.visible)
	game._update_complaint_flashes(.13)
	game._update_player_high_beams()
	assert(game.player_high_beams.visible)
	game.paused = true
	game._update_player_high_beams()
	assert(not game.player_high_beams.visible)
	game.paused = false
	game._update_complaint_flashes(1.0)
	game._update_player_high_beams()
	assert(not game.player_high_beams.visible)
	var key := InputEventKey.new()
	key.keycode = KEY_L
	key.pressed = true
	game._unhandled_key_input(key)
	assert(game.player_high_beams.visible,"L key must trigger high beams")
	game._update_complaint_flashes(1.3)
	game._update_player_high_beams()
	game.phone.handset.show()
	game._unhandled_key_input(key)
	assert(not game.player_high_beams.visible,"Phone must block light horn")
	game.phone.handset.hide()
	game.walker.show()
	game._unhandled_key_input(key)
	assert(not game.player_high_beams.visible,"Walking must block light horn")
	game.walker.hide()
	game.calm_mode = true
	game._unhandled_key_input(key)
	game._update_complaint_flashes(.22)
	game._update_player_high_beams()
	assert(game.player_high_beams.visible,"Calm mode must use a continuous pulse")
	game._update_complaint_flashes(.30)
	game._update_player_high_beams()
	assert(not game.player_high_beams.visible,"Calm pulse must end")
	print("PASS: roof and front auxiliary lamps, real beams and material restoration")
	game._finish_quit(false)
