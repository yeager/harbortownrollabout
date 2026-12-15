extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game=load('res://main.tscn').instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.PETERBILD)
	var glass=game.vehicle_model.find_children('Peterbild *beam lens*','MeshInstance3D',true,false)
	var dipped=game.vehicle_model.find_children('Peterbild dipped filament*','MeshInstance3D',true,false)
	var passive=game.vehicle_model.find_children('Peterbild lamp*','MeshInstance3D',true,false)
	passive.append_array(game.vehicle_model.find_children('Peterbild chrome lamp*','MeshInstance3D',true,false))
	assert(glass.size()==4 and dipped.size()==2 and passive.size()==8)
	assert(game.headlights.size()==2)
	for pane in glass:
		var material=pane.get_active_material(0)
		assert(material is StandardMaterial3D and material.albedo_color.a<.5)
	for night in [false,true]:
		game.time_mode=1 if night else 0
		game._update_daylight(0)
		for filament in dipped:
			var material=filament.get_active_material(0)
			assert((material.emission_enabled and material.emission_energy_multiplier>0)==night)
		for beam in game.headlights:assert(beam.visible==night)
		var optics=game._high_beam_lenses(game.vehicle_model,game.PETERBILD)
		assert(optics.size()==4)
		var originals:Array=[]
		for optic in optics:originals.append(optic.get_active_material(0))
		game.player_high_beams.show()
		for optic in optics:
			assert('filament' in String(optic.name))
			assert(optic.get_active_material(0).emission_energy_multiplier==4.0)
		for part in passive+glass:
			var material=part.get_active_material(0)
			assert(not material.emission_enabled or material.emission_energy_multiplier==0)
		game.player_high_beams.hide()
		for i in optics.size():assert(optics[i].get_active_material(0)==originals[i])
	print('PASS Peterbild transparent lenses, recessed passive housings, two dipped beams, four high-beam filaments and restoration')
	game._finish_quit(false)
