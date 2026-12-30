extends SceneTree
## Geometry changes must retain authored lamps, supported beacons and real beams.
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var game=load('res://main.tscn').instantiate();root.add_child(game)
	for index in [game.ROAD_MARKER,game.VACUUM_TRUCK,game.TIMBER_TRUCK,game.PUMP_TRUCK,game.BUCKET_TRUCK,game.CONTAINER_TRUCK]:
		game.mode='menu';game._on_vehicle_selected(index);await game._start_game();game.set_process(false)
		var model:Node3D=game.vehicle_model
		var covers:=model.find_children('Clear headlamp cover*','MeshInstance3D',true,false)
		var projectors:=model.find_children('Headlamp projector*','MeshInstance3D',true,false)
		assert(covers.size()==2 and projectors.size()==4,'Both double-optic lamps must keep discoverable names')
		if index != game.CONTAINER_TRUCK:
			for pattern in ["Headlamp optic seat*", "Headlamp reflector*", "Headlamp gasket*"]:
				var optics := model.find_children(pattern, "MeshInstance3D", true, false)
				assert(optics.size() == (2 if pattern == "Headlamp gasket*" else 4))
				for optic: MeshInstance3D in optics:
					assert(optic.layers == 0)
		assert(game.headlights.size()==2)
		for cover:MeshInstance3D in covers:
			assert(cover.layers==1 and cover.is_visible_in_tree())
			var finish:=cover.get_active_material(0) as StandardMaterial3D
			assert(finish.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA and not finish.emission_enabled)
			var expected:Vector3=game.ambulance.to_local(cover.global_position)+Vector3.FORWARD*.035
			assert(game.headlights.any(func(beam):return beam.position.distance_to(expected)<.001),'Dipped beam misses the actual lamp')
		game.time_mode=1;game._update_daylight(0)
		for lamp:MeshInstance3D in projectors:
			assert(lamp.layers==1 and lamp.is_visible_in_tree(),'Functional optics must remain outside static batching')
			assert(lamp.get_active_material(0).emission_energy_multiplier>2.9)
		var originals:=projectors.map(func(lamp):return lamp.get_active_material(0))
		game.player_high_beams.show()
		for lamp:MeshInstance3D in projectors:assert(lamp.get_active_material(0).emission_energy_multiplier==4.0)
		game.player_high_beams.hide()
		for i in projectors.size():assert(projectors[i].get_active_material(0)==originals[i])
		for side in [-1,1]:
			var indicator:=model.find_child('Front amber indicator %s'%side,true,false) as MeshInstance3D
			assert(indicator!=null and indicator.layers==1 and indicator.has_node('Amber flash'))
			game.driven_turn_signals.advance(side,.01,true)
			assert(indicator.get_node('Amber flash').is_visible_in_tree(),'Authored front turn signal must flash')
			game.driven_turn_signals.advance(0,.01,true)
			assert(not indicator.get_node('Amber flash').visible)
		game.time_mode=0;game._update_daylight(0)
		for lamp:MeshInstance3D in projectors:assert(lamp.get_active_material(0).emission_energy_multiplier<.001)
		if index in [game.ROAD_MARKER,game.VACUUM_TRUCK,game.TIMBER_TRUCK,game.PUMP_TRUCK]:
			for beacon:Node3D in model.find_children('Amber warning beacon*','Node3D',false,false):
				var expected:float=game.work_vehicle_yard._carrier_roof_height(model,beacon.position.x,beacon.position.z)
				assert(absf(expected-beacon.position.y)<.001,'Beacon mounting foot floats or sinks into the formed roof')
		print('PASS carrier cab lighting ',index,': 4 projectors, clear covers, dipped origins, high-beam restore, indicators and supported roof beacons')
	for mesh:ArrayMesh in preload("res://vehicles/rounded_vehicle_panel.gd").cache.values():
		assert(mesh.surface_get_material(0)==null,"Per-instance lamp finishes must not mutate cached panel geometry")
	game._finish_quit(false)
