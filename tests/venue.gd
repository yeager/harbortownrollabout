extends SceneTree
## Protect the salon's display, pavement and the residential wing.
func _initialize() -> void:
	create_timer(180, true, false, true).timeout.connect(func(): quit(1))
	run.call_deferred()

func surface(item: MeshInstance3D, label: String) -> int:
	for i in item.mesh.get_surface_count():
		if item.mesh.surface_get_material(i).resource_name == label:
			return i
	assert(false, "Missing Venue material " + label)
	return -1

func check_guards(lot: Node3D) -> void:
	var parts: Dictionary = lot.get_meta("semantic_parts")
	assert(parts["front guard pane"] == 6 and parts["side guard pane"] == 4)
	assert(parts["balcony post"] == 8 and parts["wall channel"] == 4)
	var panels := lot.get_node("Infill balcony glass") as MeshInstance3D
	assert(panels.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert(panels.mesh.get_surface_count() == 1)
	var tint := panels.mesh.surface_get_material(0) as StandardMaterial3D
	assert(tint.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
	assert(tint.cull_mode == BaseMaterial3D.CULL_DISABLED and tint.albedo_color.a > .2 and tint.albedo_color.a < .4)
	# Each pair of triangles should fill a different opening, including the 5 mm channel overlap.
	var openings: Array[AABB] = []
	for base in [6.40, 9.46]:
		for x in [.61, 1.51, 2.41]:
			openings.append(AABB(Vector3(x - .4325, base + .1975, -1.12), Vector3(.865, .905, 0)))
		for x in [.16, 2.86]:
			openings.append(AABB(Vector3(x, base + .1975, -2.3875), Vector3(0, .905, 1.25)))
	var faces := panels.mesh.get_faces()
	assert(faces.size() == 60)
	for i in range(0, faces.size(), 6):
		var bounds := AABB(faces[i], Vector3.ZERO)
		for j in range(1, 6):
			bounds = bounds.expand(faces[i + j])
		var index := openings.find_custom(func(opening: AABB): return opening.is_equal_approx(bounds))
		assert(index >= 0, str(bounds))
		openings.remove_at(index)
	assert(openings.is_empty(), str(openings))

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var lot = game.city_infill.get_node("Venue")
	var court := game.find_child("Infill pedestrian path Venue", true, false) as MeshInstance3D
	var stone := game.city_infill.salon_paving as ShaderMaterial
	assert(court.material_override == stone and stone in game.ground_finishes)
	assert(court.get_aabb().size.is_equal_approx(Vector3(13.36, .14, 6.7)))
	var window_center: Vector2 = stone.get_shader_parameter("window_center")
	assert(window_center.is_equal_approx(Vector2(lot.position.x, lot.position.z + 2.5)))
	assert(stone != game.quay_finish and stone.shader == preload("res://environment/venue_court.gdshader"))
	var shell := lot.find_child("Venue facade", true, false) as MeshInstance3D
	var steps := shell.get_surface_override_material(surface(shell, "Nickel")) as ShaderMaterial
	assert(steps and steps.shader == preload("res://environment/venue_steps.gdshader"))
	var lamp_slot := surface(shell, "Opal")
	var lamps := shell.get_surface_override_material(lamp_slot) as StandardMaterial3D
	var original := shell.mesh.surface_get_material(lamp_slot) as StandardMaterial3D
	assert(lamps != original and lamps.emission_enabled and original.emission_energy_multiplier > 1.0)
	var windows := lot.get_node("Infill apartment panes") as MeshInstance3D
	assert(windows.get_instance_shader_parameter("residential_interior") == true)
	var rooms := windows.get_active_material(0) as ShaderMaterial
	assert(rooms == game.city_infill.apartment_glass)
	var occupancy: PackedVector2Array = windows.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
	var lit := 0
	for corner in occupancy:
		assert(corner.x >= 0.0, "Residential windows must not use shop entrance decals")
		if corner.y > 0.0:
			lit += 1
	assert(lit == 21 * 4 and occupancy.size() == 43 * 4)
	var energy := original.emission_energy_multiplier
	game.city_infill.update_lights(.525)
	assert(is_equal_approx(rooms.get_shader_parameter("night"), .5))
	assert(is_equal_approx(steps.get_shader_parameter("lamp_light"), .5))
	assert(is_equal_approx(lamps.emission_energy_multiplier, energy * .5))
	for mode in [1, 0]:
		game.time_mode = mode
		game._update_daylight(0)
		var spill: float = stone.get_shader_parameter("window_light")
		assert(is_equal_approx(rooms.get_shader_parameter("night"), spill))
		assert(is_equal_approx(steps.get_shader_parameter("lamp_light"), spill))
		assert(is_equal_approx(lamps.emission_energy_multiplier, energy * spill))
		assert(original.emission_energy_multiplier == energy)
		assert(spill > .8 if mode == 1 else spill < .2)
	assert(game.scooter_walk_surfaces.has(court.global_transform * court.get_aabb()))
	_check_landing(shell.mesh.surface_get_arrays(surface(shell, "Nickel")))
	_check_terrace(shell)
	var opal: PackedVector3Array = shell.mesh.surface_get_arrays(surface(shell, "Opal"))[Mesh.ARRAY_VERTEX]
	for tread: int in [0, 5, 10, 14]:
		var center := Vector3(-4.052, .77, 2.35) + Vector3(0, .188, -.245) * tread
		var bounds := AABB(center, Vector3.ZERO)
		for point in opal:
			if point.distance_to(center) < .14:
				bounds = bounds.expand(point)
		assert(bounds.size.y > .12 and bounds.get_center().distance_to(center) < .001)
	var sign := lot.find_child("VENUE vertical sign", true, false) as MeshInstance3D
	assert(sign.get_aabb().size.y > 4 * sign.get_aabb().size.x and sign.get_aabb().position.z > 2.5)
	var timber := shell.mesh.surface_get_material(surface(shell, "Venue timber")) as StandardMaterial3D
	assert(timber.albedo_texture != null and timber.albedo_texture.get_width() > 0)
	var glass := surface(shell, "Clear facade")
	var pane := shell.mesh.surface_get_material(glass) as StandardMaterial3D
	assert(pane.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and pane.albedo_color.a < .25)
	var front := false
	var side := false
	var stair_window := false
	for point: Vector3 in shell.mesh.surface_get_arrays(glass)[Mesh.ARRAY_VERTEX]:
		if point.x > 3.8 and point.z > 2.4: front = true
		if point.x < -3.8 and point.z > 1.0 and point.y < 1.0: side = true
		if point.x < -3.8 and point.z < -.5 and point.y > 5.0: stair_window = true
	assert(front and side and stair_window)
	var artist := lot.find_child("Blonde stylist", true, false) as MeshInstance3D
	var hair := artist.mesh.surface_get_material(surface(artist, "Wheat blonde")) as StandardMaterial3D
	assert(hair.albedo_color.r > .9 and hair.albedo_color.g > .8 and hair.albedo_color.b < .7)
	assert(absf(artist.position.y + artist.get_aabb().position.y - .36) < .005)
	var stations := lot.find_child("Arched mirrors and reception", true, false) as MeshInstance3D
	var mirrors := surface(stations, "Silvered mirror")
	var chairs: Array = lot.find_children("Hydraulic styling chair*", "MeshInstance3D", true, false)
	assert(chairs.size() == 2)
	for chair: MeshInstance3D in chairs:
		assert(absf(chair.position.y + chair.get_aabb().position.y - .36) < .005)
		var aligned := false
		for point: Vector3 in stations.mesh.surface_get_arrays(mirrors)[Mesh.ARRAY_VERTEX]:
			if absf(point.x - chair.position.x) < .2 and point.z < chair.position.z and point.y > 1.4:
				aligned = true
		assert(aligned)
	assert(lot.buildings.size() == 4)
	assert(lot.semantic_parts["balcony door"] == 2)
	assert(lot.semantic_parts["window glass"] == 40)
	var wing: AABB = lot.buildings[0]
	assert(wing.end.z < -2.34 and wing.end.y > 12)
	var rear: AABB = lot.global_transform * wing
	# Allow the shared wall with the salon, but no other lot or roadside prop.
	for other: AABB in game.building_bounds:
		if other != rear and other != lot.global_transform * lot.buildings[1]:
			assert(not rear.intersects(other))
	for prop: AABB in game.roadside_solids:
		assert(not rear.intersects(prop))
	var batches: Array[Node] = lot.find_children("Infill *", "MeshInstance3D", false, false)
	assert(batches.size() == 7)
	check_guards(lot)
	var triangles := 0
	for batch: MeshInstance3D in batches:
		var finish := batch.mesh.surface_get_material(0)
		if batch.name != &"Infill balcony glass":
			if finish is BaseMaterial3D:
				assert(finish.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			else:
				assert(finish is ShaderMaterial and finish.shader == preload("res://environment/infill_pane.gdshader"))
		triangles += batch.mesh.get_faces().size() / 3
	assert(triangles < 3000)
	print("Venue residential wing triangles ", triangles)
	for obstacle: AABB in lot.buildings:
		assert(game.building_bounds.has(lot.global_transform * obstacle))
		var z := obstacle.get_center().z if obstacle == wing else 2.31
		assert(not game._on_foot_clear(lot.to_global(Vector3(obstacle.get_center().x, .265, z))))
	for i in range(32):
		var door := Vector3(3.24, .265, lerpf(9.2, 2.92, i / 31.0))
		var apron := Vector3(lerpf(3.24, -4.87, i / 31.0), .265, 3.39)
		var vestibule := Vector3(lerpf(-4.87, -7.46, i / 31.0), .265, 3.39)
		assert(game._on_foot_clear(lot.to_global(vestibule)))
		assert(game._scooter_on_walkway(lot.to_global(vestibule)))
		assert(game._on_foot_clear(lot.to_global(door)), str(door))
		assert(game._on_foot_clear(lot.to_global(apron)), str(apron))
		assert(game._scooter_on_walkway(lot.to_global(door)))
		assert(game._scooter_on_walkway(lot.to_global(apron)))
	assert(not game._on_foot_clear(lot.to_global(Vector3(3.24, .265, 2.45))))
	# Exercise the work-map branch with an actual ploughed and gritted strip.
	var strip := Transform3D(Basis.IDENTITY, lot.to_global(Vector3(0, 0, 3)))
	var sample_point := strip.origin + Vector3.BACK * 2
	var work = game.ground_work
	for grit in [false, true]:
		var changed: bool = work.sweep(strip, strip.translated(Vector3.BACK * 5), Vector3.LEFT, Vector3.RIGHT, false, grit)
		assert(changed)
	work.update(1.0, 1.0)
	assert(stone.get_shader_parameter("work_map_active"))
	assert(stone.get_shader_parameter("work_map") == work.texture)
	var patch: Vector4 = stone.get_shader_parameter("work_bounds")
	var region := Rect2(patch.x, patch.y, patch.z, patch.w)
	for step in [0.0, 5.0]:
		var point: Vector3 = strip.origin + Vector3.BACK * step
		assert(region.has_point(Vector2(point.x, point.z)))
	assert(work.winter_coverage_at(sample_point) == Vector2.ONE)
	assert(work.winter_coverage_at(sample_point + Vector3.LEFT * 2) == Vector2.ZERO)
	work.update(1.0, 0.0)
	assert(work.winter_coverage_at(sample_point) == Vector2.ZERO)
	assert(not stone.get_shader_parameter("work_map_active"))
	print("VENUE_OK: sign, corner glazing, stylist, two stations, four solids, 96 approach points and winter work reset")
	game._finish_quit(false)

func _check_landing(arrays: Array) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	# Sample the last tread, the old 86.5 mm gap and the landing across its width.
	for x in [-5.6, -4.87, -4.1]:
		for z in [-1.08, -1.21, -1.25, -1.29, -1.82, -2.30]:
			var supported := false
			for i in range(0, indices.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(Vector3(x, 4, z), Vector3.DOWN,
					vertices[indices[i]], vertices[indices[i+1]], vertices[indices[i+2]])
				if hit != null and absf(hit.y - 3.10) < .001:
					supported = true
					break
			assert(supported, "Gap in Venue landing at %s" % Vector2(x, z))

func _check_terrace(shell: MeshInstance3D) -> void:
	for label in ["Linen", "Brass", "Silvered mirror", "Ink", "Opal", "Venue timber"]:
		assert(shell.get_active_material(surface(shell, label)).cull_mode == BaseMaterial3D.CULL_BACK)
	assert(shell.get_active_material(surface(shell, "Clear facade")).cull_mode == BaseMaterial3D.CULL_DISABLED)
	var slot := surface(shell, "Terrace concrete")
	assert(shell.mesh.surface_get_material(slot).cull_mode == BaseMaterial3D.CULL_BACK)
	var terrace := shell.get_active_material(slot) as ShaderMaterial
	assert(terrace.shader == preload("res://environment/venue_terrace.gdshader"))
	assert(terrace.shader.code.contains("render_mode cull_back;"))
	assert(terrace.get_shader_parameter("mineral") is Texture2D)
	# Flat hardware selection must agree across every triangle.
	var arrays := shell.mesh.surface_get_arrays(slot)
	var concrete: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var counts := [0, 0, 0]
	for i in range(0, indices.size(), 3):
		var kind := -1
		for j in 3:
			var p := concrete[indices[i + j]]
			var group := 2 if p.y > 3.11 else (1 if p.z < -2.365 and p.y < 2.95 else 0)
			assert(kind == -1 or kind == group)
			kind = group
		counts[kind] += 1
	assert(counts == [40, 72, 192])
	var ink: PackedVector3Array = shell.mesh.surface_get_arrays(surface(shell, "Ink"))[Mesh.ARRAY_VERTEX]
	# The terrace meets the last tread at the same height. A railing must not cross the opening.
	assert(Array(concrete).any(func(p: Vector3): return p.distance_to(Vector3(-5.7615, 3.10, -2.395)) < .002))
	var opening := AABB(Vector3(-6, 3.13, -2.15), Vector3(.5, 1.12, .94))
	for point in ink:
		assert(not opening.has_point(point), "Blocked terrace landing")
	# Both tyres rest on the slab and share the same 1.08 m wheelbase.
	for hub in [-7.90, -6.82]:
		for height in [3.10, 3.80]:
			var contact := Vector3(hub, height, 1.89)
			assert(Array(ink).any(func(p: Vector3): return p.distance_to(contact) < .023))
