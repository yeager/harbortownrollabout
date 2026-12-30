extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for index in game.VEHICLE_SCENES_ALL.size():
		game._on_vehicle_selected(index)
		var optics = game._high_beam_lenses(game.vehicle_model,index)
		assert(not optics.is_empty(),game.VEHICLE_NAMES_ALL[index])
		assert(game.player_high_beams.get_child_count()>0)
		var originals: Array = []
		for optic in optics: originals.append(optic.get_active_material(0))
		var rear: Array = []
		if index == game.DUMPER:
			assert(optics.size() == 1)
			assert(optics[0].mesh.surface_get_material(0).resource_name == "M_AX40_LED")
			assert(game.player_high_beams.get_child_count() == 2)
			for lamp in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
				if lamp.material_override == game.dumper_work_lens:
					rear.append([lamp, lamp.get_active_material(0)])
			assert(rear.size() == 2)
		if index == game.SPORT_SEDAN:
			assert(optics.size() == 4)
			var centers := []
			for lens: MeshInstance3D in optics:
				var glass := lens.get_active_material(0) as ShaderMaterial
				assert(glass and glass.shader == preload("res://environment/e33_headlamp_glass.gdshader"))
				assert(preload("res://tools/closed_enamel_import.gd")._closed_at_all_distances(lens.mesh))
				# The shader uses mesh coordinates to separate the two optics.
				var bounds := lens.get_aabb()
				var center := bounds.get_center()
				assert(is_equal_approx(center.y, .6789))
				assert(is_equal_approx(bounds.size.x, .192) and is_equal_approx(bounds.size.y, .192))
				centers.append(roundi(center.x * 1000))
			centers.sort()
			assert(centers == [-687, -461, 461, 687])
		if index == game.CLASSIC_ESTATE:
			assert(optics.size() == 2)
			for finish in originals:
				assert(finish is ShaderMaterial)
				assert(finish.shader == preload("res://environment/estate_headlamp_glass.gdshader"))
				assert(finish.get_shader_parameter("high_beam_energy") == 0.0)
		if index==game.PAVER:
			assert(optics.size()==6)
			assert(game.player_high_beams.get_child_count()==2)
			for optic in game.vehicle_model.find_children("Work lamp LED lens*","MeshInstance3D",true,false):
				if not optics.has(optic): rear.append([optic,optic.get_active_material(0)])
		if index==game.ROAD_MILL:
			assert(optics.size()==6)
			assert(game.player_high_beams.get_child_count()==2)
		if index in [game.SWEEPER,40]: assert(optics.size()==2)
		if index in [38,39,41,42]: assert(optics.size()==4)
		if index==game.POLICE_MOTORCYCLE:
			assert(optics.size()==2)
			for optic in optics:assert(String(optic.name).begins_with("Headlamp optic"))
		if index==game.DOCTOR_CAR:
			assert(optics.size()==6)
			for optic in optics:assert(String(optic.name).begins_with("Headlamp LED optical centre"))
		for beam in game.player_high_beams.get_children(): assert(not beam.is_visible_in_tree(),"Lights must start disabled")
		game.player_high_beams.show()
		for beam in game.player_high_beams.get_children(): assert(beam.is_visible_in_tree())
		for optic in optics:
			var finish = optic.get_active_material(0)
			if finish is ShaderMaterial:
				assert(finish.get_shader_parameter("high_beam_energy")==4.0)
			else:
				assert(finish.emission_enabled)
				assert(finish.emission_energy_multiplier==4.0)
		for entry in rear: assert(entry[0].get_active_material(0)==entry[1],"Rear work lights must not flash")
		game.player_high_beams.hide()
		for beam in game.player_high_beams.get_children(): assert(not beam.is_visible_in_tree(),"Lights must stop illuminating after the pulse")
		for i in optics.size(): assert(optics[i].get_active_material(0)==originals[i],"Restore original lamp finish")
		await process_frame
	print("PASS: ",game.VEHICLE_SCENES_ALL.size()," loaded vehicles, real beams, active emission, material restoration and front-only work lamps")
	game._finish_quit(false)
