extends SceneTree
func _initialize() -> void:
	var bulb_arrays=preload("res://environment/winter_facade_lights.gd").octahedron(.035).surface_get_arrays(0)
	for index in bulb_arrays[Mesh.ARRAY_VERTEX].size():
		assert(bulb_arrays[Mesh.ARRAY_NORMAL][index].dot(bulb_arrays[Mesh.ARRAY_VERTEX][index])>0,"Bulb normals must face outwards")
	create_timer(330,true,false,true).timeout.connect(func():quit(1))
	run.call_deferred()
func run() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var winter=game.winter_facades
	assert(winter.hosts.size()>=20 and winter.groups.size()==winter.hosts.size(),"Decorate many actual buildings")
	assert(winter.counts.strings>=20 and winter.counts.stars>=40 and winter.counts.bulbs>=500)
	assert(winter.counts.meshes<=120 and winter.counts.triangles<=80000,"Seasonal geometry budget")
	var courtyard = game.city_infill.get_node("western_courtyard_homes")
	assert(courtyard in winter.hosts)
	var anchors: Array = courtyard.get_meta(winter.META)
	assert(anchors.filter(func(a): return a.kind == "string").size() == 4)
	assert(anchors.filter(func(a): return a.kind == "star").size() == 4)
	assert(winter.groups[winter.hosts.find(courtyard)].get_child_count() == 3)
	# Check the finished geometry, including the folded paper behind each star.
	var yard_group: Node3D = winter.groups[winter.hosts.find(courtyard)]
	for part: MeshInstance3D in yard_group.get_children():
		if part.mesh.surface_get_material(0) == winter.bulb_finish:
			for vertex: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if vertex.y > 5.5:
					assert(vertex.z > -1.60 + 3.604 + .065 * .5, "Bulb intersects courtyard bargeboard")
	var panes := {}
	for part: MeshInstance3D in yard_group.get_children():
		if part.mesh.surface_get_material(0) != winter.paper_finish:
			continue
		for point: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var side := signf(point.x)
			var front := point.z > 0
			var x := point.x - side * 4.15
			var y := point.y - (4.65 if front else 1.70)
			var pane_offset := (x - side * 1.10) * side if front else -side * x
			assert(pane_offset > .0275 and pane_offset < (.60 if front else 1.15))
			assert(absf(y) < .775)
			assert(absf(point.z + 1.6) > 3.4875, "Paper star intersects window glass")
			panes[Vector2(side, signf(point.z))] = true
	assert(panes.size() == 4)
	var lights:=0
	var meshes:=0
	var wire_triangles := 0
	var wire_vertices := 0
	var wire_bytes := 0
	for group:Node3D in winter.groups:
		assert(group.get_parent() in winter.hosts)
		assert(group.find_children("*","CollisionObject3D",true,false).is_empty())
		lights+=group.find_children("*","Light3D",true,false).size()
		for part:MeshInstance3D in group.find_children("*","MeshInstance3D",true,false):
			assert(part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
			assert(part.mesh.get_surface_count()==1 and part.get_aabb().size.length()>0)
			if part.mesh.surface_get_material(0) == winter.wire_finish:
				wire_vertices += part.mesh.surface_get_array_len(0)
				var surface := RenderingServer.mesh_get_surface(part.mesh.get_rid(), 0)
				for key in ["vertex_data", "attribute_data", "index_data"]:
					wire_bytes += surface.get(key, PackedByteArray()).size()
				wire_triangles += part.mesh.surface_get_array_index_len(0) / 3
				assert(part.visibility_range_end >= 30 and part.visibility_range_end_margin == 3)
			else:
				assert(part.visibility_range_end == 0)
			meshes+=1
	# Each wreath has six direct-mounted lights. All remaining bulbs have a
	# twelve-triangle cable segment and a ten-triangle pendant.
	var drops: int = winter.counts.bulbs - 6 * winter.counts.wreaths
	assert(wire_triangles == 22 * drops + 12 * winter.counts.stars)
	assert(wire_vertices == 44 * drops + 24 * winter.counts.stars)
	var source: Array = BoxMesh.new().surface_get_arrays(0)
	var reduced: Array = winter.drop_mesh.surface_get_arrays(0)
	var direction := Vector3.DOWN * .025
	var rotation := Basis(Quaternion(Vector3.UP, direction.normalized()))
	var scale := Vector3(winter.DROP_WIDTH, direction.length(), winter.DROP_WIDTH)
	var removed := 0
	var kept := 0
	for index in source[Mesh.ARRAY_INDEX]:
		if source[Mesh.ARRAY_NORMAL][index].y < .99:
			var mapped: int = reduced[Mesh.ARRAY_INDEX][kept]
			assert(source[Mesh.ARRAY_VERTEX][index] == reduced[Mesh.ARRAY_VERTEX][mapped])
			assert(source[Mesh.ARRAY_NORMAL][index].distance_to(reduced[Mesh.ARRAY_NORMAL][mapped]) < .001)
			kept += 1
			continue
		var point: Vector3 = rotation * (source[Mesh.ARRAY_VERTEX][index] * scale)
		var offset: Vector3 = (point - direction * .5 + Vector3.UP * winter.DROP_INSET).abs()
		assert(offset.x + offset.y + offset.z < winter.BULB_RADIUS)
		removed += 1
	assert(removed == 6 and kept == 30)
	print("Winter wire triangles ", wire_triangles, " vertices ", wire_vertices, " packed bytes ", wire_bytes)
	assert(lights==0 and meshes==winter.counts.meshes)
	var original_solids=game.roadside_solids.duplicate()
	var original_buildings=game.building_bounds.duplicate()
	for enabled in [false,true,false,true]:
		var previous:=-1.0
		for night in [0.0,.03,.15,.25,.40,.7,1.0]:
			winter.update_lights(enabled,night)
			game.suburban_villas.update_lights(enabled, night)
			for finish in game.suburban_villas.bulb_finishes:
				assert(is_equal_approx(finish.emission_energy_multiplier / 1.93, winter.bulb_finish.emission_energy_multiplier / 3.0))
			assert(winter.groups.all(func(group):return group.visible==enabled))
			var energy:float=winter.bulb_finish.emission_energy_multiplier
			assert(energy>=previous)
			if not enabled or night==0:assert(is_zero_approx(energy) and is_zero_approx(winter.paper_finish.emission_energy_multiplier))
			if enabled and night>=.4:assert(energy>2.9 and winter.paper_finish.emission_energy_multiplier>1.6)
			previous=energy
	assert(game.roadside_solids==original_solids and game.building_bounds==original_buildings,"Decorations must not add collision reservations")
	for season in [1,2,3,4,2,4]:
		game.weather.season=season
		game.weather.snow=0.0
		game.time_mode=1
		game._update_daylight(0)
		assert(winter.groups.all(func(group):return group.visible==(season==4)))
		assert((winter.bulb_finish.emission_energy_multiplier>0)==(season==4),"Winter lighting must not depend on snowfall")
		game.time_mode=0
		game._update_daylight(0)
		assert(is_zero_approx(winter.bulb_finish.emission_energy_multiplier))
	# Change only the season, keeping the porch and windows at night strength.
	game.time_mode = 1
	for season in [4, 2, 4]:
		game.weather.season_setting = season
		game._update_daylight(0)
		var villas = game.suburban_villas
		assert(villas.winter_trim.visible == (season == 4))
		assert(is_equal_approx(villas.porch_glass.emission_energy_multiplier, 1.65))
		for finish in villas.bulb_finishes:
			assert(is_equal_approx(finish.emission_energy_multiplier, 1.93 if season == 4 else 0.0))
	for arg in OS.get_cmdline_user_args():
		var yard := arg.begins_with("--courtyard-output=")
		if not yard and not arg.begins_with("--villa-output="):
			continue
		var folder := arg.get_slice("=", 1)
		game.ui.hide()
		game.camera.make_current()
		game.camera.global_position = Vector3(-390, 2.4, -53)
		game.camera.look_at(Vector3(-388, 2.7, -68))
		if yard:
			game.camera.global_position = Vector3(-320, 2.4, -59)
			game.camera.look_at(Vector3(-320, 3.5, -74))
		for sample in [[4,0,"day"],[4,1,"night"],[2,1,"summer"],[4,1,"winter-again"]]:
			game.weather.season_setting = sample[0]
			game.time_mode = sample[1]
			game._update_daylight(0)
			for frame in 8:
				await RenderingServer.frame_post_draw
			var result := root.get_texture().get_image().save_png(folder.path_join(sample[2]+".png"))
			assert(result == OK)
		if yard:
			for side in [-1, 1]:
				var window_center: Vector3 = courtyard.to_global(Vector3(side * 4.15, 1.70, -4.92))
				game.camera.global_position = window_center + Vector3(.35 * side, 0, -3.4)
				game.camera.look_at(window_center)
				for season in [4, 2]:
					game.weather.season_setting = season
					game._update_daylight(0)
					for frame in 8:
						await RenderingServer.frame_post_draw
					var path := folder.path_join("rear-%d-season-%d.png" % [side, season])
					var status := root.get_texture().get_image().save_png(path)
					assert(status == OK)
	print("WINTER_FACADES_OK: ",winter.hosts.size()," decoration hosts, ",winter.counts," no local lights/collisions; season/day/night and snow-free winter pass")
	game._finish_quit(false)
