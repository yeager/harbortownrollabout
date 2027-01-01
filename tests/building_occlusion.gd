extends SceneTree
const SolidCore := preload("res://scripts/solid_core_occluder.gd")
## Every registered static core must occlude conservatively inside its real shell.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	if "--kitchen-timing" in OS.get_cmdline_user_args():
		await time_kitchen()
		return
	for flag in ["--police-views", "--partition-views", "--service-views", "--lobby-views", "--restaurant-views", "--kitchen-views", "--sawmill-views", "--brewery-views", "--courtyard-views", "--villa-views", "--workshop-views", "--west-north-views", "--ward-views", "--atlas-views", "--east-north-views", "--east-south-views"]:
		if flag in OS.get_cmdline_user_args():
			await compare_views(flag)
			return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	assert(game.building_occluder_cores.size() == 91)
	var museum := game.get_node("AviationMuseum") as Node3D
	var museum_panels := 0
	var renamed := 0
	var ceiling := game.get_node("Shop ceiling") as MeshInstance3D
	var ends := [-1, 1]
	assert(ceiling in game.building_occluder_cores and ceiling.mesh.size.is_equal_approx(Vector3(12,.15,4.4)))
	var arcade := game.get_node("Glasgarden") as Node3D
	var arcade_panels := 0
	var shop_walls := 0
	var rack_backs := 0
	var warehouse_walls := 0
	var windows := 0
	for part in game.warehouse.get_children():
		if not (part is MeshInstance3D and part.mesh is BoxMesh):
			continue
		if not part.mesh.size.is_equal_approx(Vector3(2.65,.79,.024)):
			continue
		assert(part.material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(part not in game.building_occluder_cores)
		var opening: AABB = (part.transform * part.get_aabb()).grow(-.001)
		for core: MeshInstance3D in game.building_occluder_cores:
			if core.get_parent() == game.warehouse:
				assert(not opening.intersects(core.transform * core.get_aabb()))
		var envelope: AABB = game.warehouse.global_transform * AABB(
			Vector3(9.1 if part.position.x > 0 else -12.88, 0, -10.125), Vector3(3.78,7.3,.25))
		var matches := 0
		for box: AABB in game.building_bounds:
			if box.is_equal_approx(envelope):
				matches += 1
		assert(matches == 1)
		windows += 1
	assert(windows == 2)
	var warehouse_roofs := 0
	var lintels := 0
	var hangar := 0
	var wings := 0
	for core: MeshInstance3D in game.building_occluder_cores:
		if core.get_parent() == museum:
			assert(core.mesh is BoxMesh and core.is_visible_in_tree())
			assert(core.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			var panel := core.transform * core.get_aabb()
			assert(not panel.intersects(AABB(Vector3(-2.79, 0, -9), Vector3(5.58, 4, 1))))
			assert(not panel.intersects(AABB(Vector3(-20.32, 0, -8.45), Vector3(40.64, 10, 25.42))))
			museum_panels += 1
			continue
		if core == ceiling or (core.mesh is BoxMesh and core.mesh.size.is_equal_approx(Vector3(.18,3.2,4.4))):
			assert(core.is_visible_in_tree() and core.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			if core != ceiling:
				var offset := core.global_position - ceiling.global_position
				var side := signi(roundi(offset.x))
				assert(side in ends and offset.distance_to(Vector3(5.91 * side,-1.42,0)) < .001)
				ends.erase(side)
			continue
		if core.get_parent() == game.warehouse:
			assert(core.mesh is BoxMesh and core.is_visible_in_tree())
			assert(core.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			var panel := core.transform * core.get_aabb()
			if is_equal_approx(panel.size.y, 2.72):
				assert(is_equal_approx(panel.position.y, 4.58))
				assert(is_equal_approx(absf(panel.get_center().x), 5.85))
				assert(is_equal_approx(panel.size.x, 6.50))
				lintels += 1
			for bay in [-5.4, 5.4]:
				assert(not panel.intersects(AABB(Vector3(bay - 2.79, 0, -10.2), Vector3(5.58, 4.57, .4))))
			if absf(core.rotation.z) > .1:
				warehouse_roofs += 1
			else:
				warehouse_walls += 1
			continue
		if core.get_parent() == game.shopping_center:
			assert(core.mesh is BoxMesh and core.mesh.size.is_equal_approx(Vector3(.13, 1.82, 5.15)))
			assert(core.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			rack_backs += 1
			continue
		if core.get_parent() in [game.shops, game.shops.toy_store]:
			var wall := core.mesh as BoxMesh
			assert(wall and wall.size.y >= 3.4 - .001)
			assert(is_equal_approx(wall.size.x, .18) or is_equal_approx(wall.size.z, .18))
			var paint := core.get_active_material(0) as BaseMaterial3D
			assert(paint and paint.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			shop_walls += 1
			continue
		if core.get_parent() == arcade:
			var finish := core.get_active_material(0) as ShaderMaterial
			assert(finish and "ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
			var panel := core.transform * core.get_aabb()
			assert(not panel.intersects(AABB(Vector3(-2.25, 0, -8.6), Vector3(4.5, 3.24, 15))))
			arcade_panels += 1
			continue
		if game.get_node("Rymdhamnen").is_ancestor_of(core):
			if core.name.begins_with("Folded roof sheet"):
				var finish := core.get_active_material(0) as ShaderMaterial
				assert(finish and finish.shader == preload("res://environment/hangar_roof.gdshader"))
				assert("ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
				continue
			if core.name == "Front fascia":
				var band := core.get_active_material(0) as ShaderMaterial
				assert(band and band.shader == preload("res://environment/hangar_fascia.gdshader"))
				assert("ALPHA" not in band.shader.code and "discard" not in band.shader.code)
				assert(core.get_aabb().size.is_equal_approx(Vector3(43, 3.8, .52)))
				continue
			if core.name.begins_with("Entrance wing cladding"):
				wings += 1
			else:
				assert(core.name.begins_with("Corrugated wall") or core.name == "Back wall")
			assert(core.material_override.shader == preload("res://environment/hangar_cladding.gdshader"))
			assert("ALPHA" not in core.material_override.shader.code and "discard" not in core.material_override.shader.code)
			hangar += 1
			continue
		if String(core.name) not in ["Townhouse", "Tower core", "Station shell", "School building", "Shop back wall", "Paint booth side wall"]: renamed += 1
	assert(ends.is_empty())
	assert(museum_panels == 10)
	assert(shop_walls == 21)
	assert(rack_backs == 4)
	assert(warehouse_walls == 14 and warehouse_roofs == 2 and lintels == 2)
	assert(arcade_panels == 6)
	assert(hangar == 13 and wings == 8)
	assert(renamed == 9, "Exercise generated sibling names rather than only the first matching node")
	var count: int = game._add_building_occluders()
	var fascia := game.get_node("Rymdhamnen").find_child("Front fascia", true, false) as MeshInstance3D
	var fascia_box := fascia.get_node("Building occluder") as OccluderInstance3D
	assert(fascia_box.position.is_equal_approx(fascia.get_aabb().get_center()))
	assert(fascia_box.occluder.size.is_equal_approx(fascia.get_aabb().grow(-.18).size))
	var instances: Array[Node] = game.find_children("Building occluder*", "OccluderInstance3D", true, false)
	var signs := 4 if "--station-sign-occluders" in OS.get_cmdline_user_args() else 0
	assert(game.station_sign_cores.size() == signs)
	assert(instances.size() == 48 + museum_panels + shop_walls + rack_backs + warehouse_walls + warehouse_roofs + signs)
	var hospital := game.get_node("Harbor Town hospital") as Node3D
	var ward := hospital.get_node("Ward facade behind vestibule") as MeshInstance3D
	var blocker := ward.get_node("Ward occluder") as SolidCore
	assert(blocker in game.solid_core_camera_guard.cores)
	assert(ward.is_visible_in_tree() and ward.mesh is BoxMesh)
	var render_finish := ward.get_active_material(0) as ShaderMaterial
	assert(render_finish and render_finish.shader == preload("res://environment/ward_render.gdshader"))
	assert("ALPHA" not in render_finish.shader.code and "discard" not in render_finish.shader.code)
	var panels := hospital.find_children("Ward facade *", "MeshInstance3D", false, false)
	assert(panels.size() == 4)
	for panel: MeshInstance3D in panels:
		assert(panel.get_active_material(0) == render_finish)
	assert(blocker.core_bounds.is_equal_approx(ward.get_aabb().grow(-.18)))
	assert(blocker.occluder.size.is_equal_approx(blocker.core_bounds.size))
	assert(blocker.position.is_equal_approx(blocker.core_bounds.get_center()))
	var coverage := ward.transform * blocker.core_bounds
	assert(coverage.end.z < -preload("res://environment/hospital.gd").VESTIBULE_DEPTH)
	instances.append(blocker)
	var roofs: Array[Node] = game.get_node("Rymdhamnen").find_children("Roof occluder", "OccluderInstance3D", true, false)
	assert(roofs.size() == 2)
	instances.append_array(roofs)
	var row := game.find_children("Townhouse occluder*", "OccluderInstance3D", true, false) as Array
	assert(row.size() == 2 and game.townhouse_shells.size() == 5)
	var envelope := AABB()
	for shell: MeshInstance3D in game.townhouse_shells:
		assert(shell.mesh is BoxMesh and shell.is_visible_in_tree())
		assert(shell.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		var bounds := shell.transform * shell.get_aabb()
		if envelope.has_volume():
			assert(is_equal_approx(envelope.end.x, bounds.position.x))
			assert(is_equal_approx(envelope.position.y, bounds.position.y) and is_equal_approx(envelope.position.z, bounds.position.z))
			assert(is_equal_approx(envelope.size.y, bounds.size.y) and is_equal_approx(envelope.size.z, bounds.size.z))
		envelope = envelope.merge(bounds) if envelope.has_volume() else bounds
	for item: OccluderInstance3D in row:
		assert(item in game.solid_core_camera_guard.cores)
		var bounds := AABB(item.position - item.occluder.size * .5, item.occluder.size)
		assert(bounds.is_equal_approx(item.core_bounds))
		if item.name == "Townhouse occluder walls":
			assert(bounds.is_equal_approx(envelope.grow(-.18)))
			continue
		var roof := game.city_infill.get_node("Townhouse details/Infill clay roofs") as MeshInstance3D
		var faces := roof.mesh.get_faces()
		for corner in 8:
			var point := bounds.get_endpoint(corner)
			assert(envelope.has_point(Vector3(point.x, envelope.get_center().y, point.z)))
			var covered := false
			for i in range(0, faces.size(), 3):
				if Geometry3D.ray_intersects_triangle(roof.to_local(point + Vector3.UP * .1), Vector3.UP,
						faces[i], faces[i+1], faces[i+2]) != null:
					covered = true
					break
			assert(covered, "Attic coverage must stay below the roof")
	var school := game.find_child("Sjöstadsskolan", true, false) as MeshInstance3D
	var school_cores := school.find_children("School occluder*", "OccluderInstance3D", false, false)
	assert(school_cores.size() == 2)
	# The two storeys have different widths. Sample each masonry bay
	# through its window recesses, including the narrower gable wings.
	var masonry := TriangleMesh.new()
	var built := masonry.create_from_faces(school.mesh.get_faces())
	assert(built)
	for item: SolidCore in school_cores:
		assert(item in game.solid_core_camera_guard.cores)
		var bounds := item.core_bounds
		assert(bounds.get_center().is_equal_approx(item.position))
		assert(bounds.size.is_equal_approx(item.occluder.size))
		var upper := bounds.end.y > 5.0
		assert(bounds.position.y >= 0 and bounds.end.y <= 6.6)
		assert(maxf(absf(bounds.position.x), absf(bounds.end.x)) <= (6.95 if upper else 10.70))
		assert(maxf(absf(bounds.position.z), absf(bounds.end.z)) <= (3.20 if upper else 2.70))
		for x in [-10.5, -10., -8., -6.7, -5.7, -4.3, -2.7, -.9, .9, 2.7, 4.3, 5.7, 6.7, 8., 10., 10.5]:
			if x < bounds.position.x or x > bounds.end.x:
				continue
			for height in [bounds.position.y + .03, 1.93, item.position.y, 4.03, 4.32, bounds.end.y - .03]:
				if height < bounds.position.y or height > bounds.end.y:
					continue
				for side in [-1, 1]:
					var origin := Vector3(x, height, side * 6.0)
					var hit := masonry.intersect_ray(origin, Vector3.FORWARD * side)
					assert(not hit.is_empty() and hit.position.z * side > bounds.size.z * .5 + item.position.z * side)
	var clinics := game.find_children("Clinic occluder", "OccluderInstance3D", true, false) as Array
	var clinic_count := 7 if "--no-clinic-occluders" not in OS.get_cmdline_user_args() else 0
	var police := game.find_children("Police station occluder", "OccluderInstance3D", true, false) as Array
	var args := OS.get_cmdline_user_args()
	var police_default: bool = OS.has_feature("linux") and game.graphics_quality.renderer == "gl_compatibility"
	var expect_police: bool = "--no-police-occluder" not in args and (police_default or "--police-occluder" in args)
	assert(police.size() == int(expect_police))
	var mall: Node3D = game.shopping_center
	assert(mall.find_children("Shopping panel occluder*", "OccluderInstance3D", false, false).is_empty())
	count += game.shopping_center.add_panel_occluders()
	var boxes := mall.find_children("Shopping panel occluder*", "OccluderInstance3D", false, false)
	var solids: Array[AABB] = [AABB(Vector3(-17.25, 5.155, -9.35), Vector3(34.5, .29, 18.7))]
	for side in [-1, 1]:
		solids.append(AABB(Vector3(side * 16.85 - .16, 0, -9.175), Vector3(.32, 3.08, 18.35)))
		solids.append(AABB(Vector3(-16.69, 3.335, side * 9.0 - .175), Vector3(33.38, 1.85, .35)))
	for box: OccluderInstance3D in boxes:
		var extent := (box.occluder as BoxOccluder3D).size
		var bounds := box.transform * AABB(-extent * .5, extent)
		for solid in solids:
			if solid.encloses(bounds.grow(.001)):
				solids.erase(solid)
				break
	assert(boxes.size() == 5 and solids.is_empty())
	var plaster_count := 0
	for site: Dictionary in game.city_infill.SITES:
		if site.kind not in ["home", "salon"]: continue
		var lot: Node3D = game.city_infill.get_node(site.id)
		var plaster := lot.get_node("Infill plaster " + site.id) as MeshInstance3D
		assert(plaster.is_visible_in_tree() and plaster.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		var corners: PackedVector3Array = plaster.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var blocks := lot.find_children("Plaster shell occluder*", "OccluderInstance3D", false, false)
		assert(blocks.size() == (1 if site.kind == "salon" else 2))
		for block: OccluderInstance3D in blocks:
			var size: Vector3 = block.occluder.size
			var shell := (block.transform * AABB(-size*.5, size)).grow(.18)
			for i in 8:
				var corner := shell.get_endpoint(i)
				assert(Array(corners).any(func(v): return v.distance_to(corner) < .001))
			if shell.position.y > 1:
				assert(shell.end.z < 3, "Leave the terrace clear")
			plaster_count += 1
	assert(plaster_count == 7)
	var guard = game.solid_core_camera_guard
	var villas := game.suburban_villas.find_children("Villa occluder", "OccluderInstance3D", true, false) as Array[Node]
	assert(villas.size() == 4)
	for item: SolidCore in villas:
		var wall := item.get_parent() as MeshInstance3D
		assert(wall.mesh is BoxMesh and item in guard.cores)
		assert(item.core_bounds.is_equal_approx(wall.get_aabb().grow(-.18)))
		assert(item.position.is_equal_approx(item.core_bounds.get_center()))
		assert(item.occluder.size.is_equal_approx(item.core_bounds.size))
	var courtyard := game.city_infill.get_node("western_courtyard_homes") as Node3D
	var halls: Array[Node] = game.find_children("Brewery occluder", "OccluderInstance3D", true, false)
	halls.append_array(game.find_children("Sawmill occluder", "OccluderInstance3D", true, false))
	assert(halls.size() == 2)
	var upper := game.get_node("Kajrestaurangen/Timber upper floor") as MeshInstance3D
	var restaurant := upper.get_node("Quay restaurant occluder") as SolidCore
	assert(upper.mesh is BoxMesh and upper.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	assert(restaurant.core_bounds.is_equal_approx(upper.get_aabb().grow(-.18)))
	assert(restaurant.position.is_equal_approx(restaurant.core_bounds.get_center()))
	assert(restaurant.occluder.size.is_equal_approx(restaurant.core_bounds.size))
	assert((upper.global_transform * restaurant.core_bounds).position.y > 3.13)
	var brickwork: Array = game.workshop_brickwork
	assert(brickwork.size() == 4 and game.workshop_shutters.size() == 2)
	for wall: MeshInstance3D in brickwork:
		var core := wall.get_node("Workshop brick occluder") as SolidCore
		assert(core in game.solid_core_camera_guard.cores)
		assert(wall.mesh is BoxMesh and wall.is_visible_in_tree())
		var finish := wall.get_active_material(0) as ShaderMaterial
		assert(finish and finish.shader == preload("res://environment/library_brick.gdshader"))
		assert("ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
		assert(core.position.is_equal_approx(core.core_bounds.get_center()))
		assert(core.occluder.size.is_equal_approx(core.core_bounds.size))
		assert(wall.get_aabb().encloses(core.core_bounds))
		var covered := wall.global_transform * core.core_bounds
		for door in game.workshop_shutters:
			assert(not covered.intersects(game._workshop_gate_bounds(door)))
	var kitchen := game.get_node("Kajrestaurangen/Restaurant dining room/Service rooms") as MeshInstance3D
	var kitchen_core := kitchen.get_node("Quay kitchen occluder") as SolidCore
	assert(kitchen.mesh is BoxMesh and kitchen.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	assert(kitchen_core.core_bounds.is_equal_approx(kitchen.get_aabb().grow(-.18)))
	assert(kitchen_core.position.is_equal_approx(kitchen_core.core_bounds.get_center()))
	assert(kitchen_core.occluder.size.is_equal_approx(kitchen_core.core_bounds.size))
	assert(kitchen_core in game.solid_core_camera_guard.cores)
	var service := game.get_node("Sjöstadstornet/Tower lobby/Lobby service block") as MeshInstance3D
	var lobby := service.get_node("Lobby service occluder") as SolidCore
	assert(service.mesh is BoxMesh and service.get_active_material(0).shader == preload("res://environment/lobby_stone.gdshader"))
	assert(lobby.core_bounds.is_equal_approx(service.get_aabb().grow(-.18)))
	assert(lobby.position.is_equal_approx(lobby.core_bounds.get_center()))
	assert(lobby.occluder.size.is_equal_approx(lobby.core_bounds.size))
	for pane: MeshInstance3D in service.get_parent().find_children("Lobby return glazing*", "MeshInstance3D", false, false):
		assert((pane.transform * pane.get_aabb()).end.z < (service.transform * lobby.core_bounds).position.z)
	for hall_core: SolidCore in halls:
		var hall := hall_core.get_parent() as MeshInstance3D
		assert(hall.mesh is BoxMesh and hall.is_visible_in_tree() and hall.layers)
		if hall_core.name == &"Brewery occluder":
			assert(hall == game.get_node("Kornvik/Brewery production hall"))
			assert(hall.get_active_material(0).shader == preload("res://environment/brewery_cladding.gdshader"))
		else:
			assert(hall == game.get_node("Work vehicle yard/Sawmill/Sawmill hall"))
			assert(hall.get_active_material(0).shader == preload("res://environment/brewery_cladding.gdshader"))
			assert(hall.material_override.get_shader_parameter("half_extent") == hall.get_aabb().size * .5)
		assert(hall_core.core_bounds.is_equal_approx(hall.get_aabb().grow(-.18)))
		assert(hall_core.position.is_equal_approx(hall_core.core_bounds.get_center()))
		assert(hall_core.occluder.size.is_equal_approx(hall_core.core_bounds.size))
	var houses := courtyard.find_children("Courtyard occluder*", "OccluderInstance3D", false, false)
	assert(houses.size() == 2)
	for item: SolidCore in houses:
		assert(item in guard.cores and item.position.is_equal_approx(item.core_bounds.get_center()))
		assert(item.occluder.size.is_equal_approx(item.core_bounds.size))
		var label := "Infill courtyard timber cladding" if item.position.x < 0 else "Infill courtyard ochre timber"
		var shell := courtyard.get_node(label) as MeshInstance3D
		var points: PackedVector3Array = shell.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for corner in 8:
			var point := item.core_bounds.grow(.18).get_endpoint(corner)
			assert(Array(points).any(func(v): return v.distance_to(point) < .001))
	var partitions := mall.find_children("Store partition occluder", "OccluderInstance3D", true, false)
	assert(partitions.size() == 2)
	var bays := [-1,1]
	for item: SolidCore in partitions:
		var divider := item.get_parent() as MeshInstance3D
		assert(item in guard.cores and divider in game.shopping_center.store_partitions)
		assert(divider.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		assert(divider.get_aabb().encloses(item.core_bounds))
		assert(item.core_bounds.size.is_equal_approx(Vector3(12.44,3.12,.08)))
		assert(item.occluder.size.is_equal_approx(item.core_bounds.size))
		assert(item.position.is_equal_approx(item.core_bounds.get_center()))
		var panel := divider.transform * item.core_bounds
		assert(not panel.intersects(AABB(Vector3(-3.1,0,-9),Vector3(6.2,4,18))))
		bays.erase(signi(roundi(divider.position.x)))
	assert(bays.is_empty())
	var diner := game.dax.find_children("Dax wall occluder", "OccluderInstance3D", true, false) as Array
	assert(diner.size() == 6)
	var hatch := AABB(Vector3(-2.02,1.08,6.20),Vector3(2.075,1.42,.40))
	var frontage := AABB(Vector3(-7.8,.5,-6.6),Vector3(15.6,2.56,.24))
	for item: SolidCore in diner:
		var wall := item.get_parent() as MeshInstance3D
		assert(item in guard.cores and wall in game.dax.opaque_shell)
		assert(wall.mesh is BoxMesh and wall.is_visible_in_tree())
		assert(wall.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		assert(wall.get_aabb().encloses(item.core_bounds) and item.core_bounds.has_volume())
		assert(item.occluder.size.is_equal_approx(item.core_bounds.size))
		assert(item.position.is_equal_approx(item.core_bounds.get_center()))
		var panel := wall.transform * item.core_bounds
		assert(not panel.intersects(hatch) and not panel.intersects(frontage))
	var intake := hospital.find_children("Intake occluder", "OccluderInstance3D", true, false)
	assert(intake.size() == 3)
	var open_lane := AABB(Vector3(-3.8,0,0), Vector3(7.6,3.85,6.6))
	for item: SolidCore in intake:
		var wall := item.get_parent() as MeshInstance3D
		assert(item in guard.cores and wall in hospital.intake_shell)
		assert(wall.mesh is BoxMesh and wall.is_visible_in_tree())
		assert(wall.get_aabb().encloses(item.core_bounds) and item.core_bounds.has_volume())
		assert(item.occluder.size.is_equal_approx(item.core_bounds.size))
		assert(item.position.is_equal_approx(item.core_bounds.get_center()))
		assert(not (wall.transform * item.core_bounds).intersects(open_lane))
	assert(guard.standard_bounds.size() == guard.cores.size())
	for i in guard.cores.size():
		var core := guard.cores[i] as SolidCore
		var home := core.get_parent() as Node3D
		for corner in 8:
			var local := core.core_bounds.grow(1.0).get_endpoint(corner)
			assert(guard.standard_bounds[i].has_point(home.to_global(local)))
	var defaults: Array[Node] = game.find_children("Stockholm core occluder", "OccluderInstance3D", true, false)
	var expected_sites := [Vector3(-468,0,-24), Vector3(-468,0,17), Vector3(-378,0,-24), Vector3(-378,0,17)]
	var workshops := [Vector2(-36,-66), Vector2(-16,-72), Vector2(17,-70), Vector2(36,-66)]
	assert(defaults.size() == expected_sites.size() + workshops.size())
	for core in defaults:
		if core.get_parent() in game.workshop_homes:
			var site: Vector3 = core.get_parent().position
			workshops.erase(Vector2(site.x, site.z))
			assert(core in game.solid_core_camera_guard.cores)
			continue
		assert(core.get_parent() in game.clinic_road_homes)
		assert(core in game.solid_core_camera_guard.cores)
		expected_sites.erase(core.get_parent().position)
	assert(expected_sites.is_empty() and workshops.is_empty())
	assert(clinics.size() == clinic_count and count == defaults.size() + plaster_count + instances.size() + school_cores.size() + row.size() + villas.size() + houses.size() + halls.size() + partitions.size() + diner.size() + intake.size() + brickwork.size() + [restaurant, kitchen_core, lobby].size() + clinics.size() + police.size() + boxes.size())
	for item: OccluderInstance3D in clinics + police:
		var facade := item.get_parent() as MeshInstance3D
		assert(item in game.solid_core_camera_guard.cores)
		assert(item.core_bounds.get_center().is_equal_approx(item.position))
		assert(facade.is_visible_in_tree() and facade.mesh.get_surface_count() == 1)
		var finish := facade.get_active_material(0) as ShaderMaterial
		var expected := preload("res://environment/library_brick.gdshader") if item in police else preload("res://environment/clinic_plaster.gdshader")
		assert(finish and finish.shader == expected)
		assert("ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
		var size := (item.occluder as BoxOccluder3D).size
		var bounds := AABB(item.position - size * .5, size).grow(.05)
		assert(facade.get_aabb().encloses(bounds))
		var faces := facade.mesh.get_faces()
		var crossings := 0
		# The recessed doorway makes this shell concave. Test every triangle
		# against the inflated box and require a single exit from its centre.
		for i in range(0, faces.size(), 3):
			var a := faces[i]
			var b := faces[i + 1]
			var c := faces[i + 2]
			assert(not bounds.intersects(AABB(a, Vector3.ZERO).expand(b).expand(c)))
			if Geometry3D.ray_intersects_triangle(item.position, Vector3(.13, .07, -1), a, b, c) != null:
				crossings += 1
		assert(crossings == 1)
	for sign_mesh: MeshInstance3D in game.station_sign_cores:
		var shape := sign_mesh.get_node("Building occluder").occluder as BoxOccluder3D
		assert(shape.size.is_equal_approx(Vector3(5.15, .83, .07)))
		assert(sign_mesh.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	for core: MeshInstance3D in game.building_occluder_cores:
		assert(core.find_children("*", "OccluderInstance3D", false, false).size() == (0 if core in game.townhouse_shells else 1))
	for item: OccluderInstance3D in instances:
		var core: MeshInstance3D = item.get_parent()
		var shape := item.occluder as BoxOccluder3D
		assert(shape != null and shape.size.x > 0 and shape.size.y > 0 and shape.size.z > 0)
		var faces := core.mesh.get_faces()
		assert(not faces.is_empty())
		for face in range(0, faces.size(), 3):
			var normal := (faces[face + 1] - faces[face]).cross(faces[face + 2] - faces[face]).normalized()
			if normal.length_squared() < .5: continue
			if normal.dot(item.position - faces[face]) > 0: normal = -normal
			for corner in 8:
				var at := item.position + shape.size * Vector3(1 if corner & 1 else -1, 1 if corner & 2 else -1, 1 if corner & 4 else -1) * .5
				assert(normal.dot(at - faces[face]) <= .0001, "Occluder protrudes through the visible shell: %s" % core.name)
	print("Building occlusion: ", count, " occluders fit inside their visible shells")
	var homes := 0
	for home in game.get_children():
		if home.get_script() == preload("res://environment/stockholm_apartment.gd"):
			homes += 1
	assert(homes == 11, "Actual city Stockholm coverage changed")
	assert(game._add_stockholm_occluders() == homes - defaults.size())
	assert(game._add_stockholm_occluders() == 0, "Registration must be idempotent")
	assert(game.solid_core_camera_guard.cores.size() == homes + school_cores.size() + clinics.size() + police.size() + row.size() + villas.size() + houses.size() + halls.size() + partitions.size() + diner.size() + intake.size() + brickwork.size() + [restaurant, kitchen_core, lobby, blocker].size())
	assert(restaurant in game.solid_core_camera_guard.cores and lobby in game.solid_core_camera_guard.cores)
	var other_world := SolidCore.new()
	root.add_child(other_world)
	game._refresh_core_guard()
	assert(other_world not in game.solid_core_camera_guard.cores)
	other_world.free()
	for candidate in game.find_children("*", "OccluderInstance3D", true, false):
		assert((candidate is SolidCore) == (candidate in game.solid_core_camera_guard.cores))
	var stockholm: Array[Node] = game.find_children("Stockholm core occluder", "OccluderInstance3D", true, false)
	assert(stockholm.size() == homes)
	for item: OccluderInstance3D in stockholm:
		var home = item.get_parent()
		var bounds: AABB = home.opaque_core_bounds.grow(-.18)
		assert(item.position.is_equal_approx(bounds.get_center()))
		assert(item.occluder.size.is_equal_approx(bounds.size))
	print("Stockholm candidate: all 11 actual city houses covered, idempotent, conservative bounds")
	game._finish_quit(false)

# Run each view flag on desktop Compatibility with its own fresh profile.
# Optional renderer comparison. Keep simulation work out of the measured frames.
func time_kitchen() -> void:
	root.disable_3d = true
	seed(74)
	var game = preload("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.paused = true
	game.ui.hide()
	game.time_mode = 0
	game._update_daylight(0.0)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var core := game.get_node("Kajrestaurangen/Restaurant dining room/Service rooms/Quay kitchen occluder") as SolidCore
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 55
	camera.far = 95
	var center := core.global_position
	root.disable_3d = false
	Engine.max_fps = 0
	for x: float in [9.0, -12.0]:
		var reference := PackedByteArray()
		var block := 0
		# Prime both states before two complementary blocks of eight samples.
		for mode in [0,1, 0,1,1,0,1,0,0,1, 1,0,0,1,0,1,1,0]:
			core.set_enabled(mode == 1)
			camera.look_at_from_position(center + Vector3(x, 0, 0), center)
			game.solid_core_camera_guard.refresh()
			assert(root.use_occlusion_culling)
			for i in 16:
				await RenderingServer.frame_post_draw
			var draws := 0
			var start := Time.get_ticks_usec()
			for i in 48:
				var step := mini(i % 8 + 1, 7 - i % 8)
				camera.look_at_from_position(center + Vector3(x, 0, .08 * step), center)
				await RenderingServer.frame_post_draw
				draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var mean_ms := (Time.get_ticks_usec() - start) / 48000.0
			var pixels := root.get_texture().get_image().get_data()
			if block == 0:
				reference = pixels
			elif pixels != reference:
				printerr("Kitchen return frame changed at offset ", x, " block ", block)
				game._finish_quit(false, 1)
				return
			if block >= 2:
				print("Kitchen timing ", x, " ", mode, " ", mean_ms, " ", draws / 48.0)
			block += 1
	await process_frame
	game._finish_quit(false)

func compare_views(flag: String) -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button) or not game.start_button.is_inside_tree():
		await process_frame
	game._on_vehicle_selected(2)
	game._start_game()
	game.set_process(false)
	game.paused = true
	game.ui.hide()
	game.time_mode = 0
	game._update_daylight(0)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	if flag in ["--partition-views", "--service-views", "--lobby-views", "--restaurant-views", "--kitchen-views", "--villa-views", "--courtyard-views", "--brewery-views", "--sawmill-views"]:
		await compare_box_cores(game, flag)
		return
	var building := game.get_node("Harbor Town hospital") as Node3D
	var core := building.get_node("Ward facade behind vestibule/Ward occluder") as SolidCore
	var police := flag == "--police-views"
	var atlas := not police and flag != "--ward-views"
	var workshop := flag == "--workshop-views"
	if police:
		building = game.get_node("Polisstationen/Polisstation")
		core = building.get_node("Facade/Police station occluder") as SolidCore
	elif workshop:
		building = game.workshop_homes[0]
		core = building.get_node("Stockholm core occluder") as SolidCore
	elif atlas:
		var site := Vector3(-468,0,-24 if flag == "--west-north-views" else 17)
		if flag.begins_with("--east"):
			site = Vector3(-378,0,-24 if flag == "--east-north-views" else 17)
		for home in game.clinic_road_homes:
			if home.position == site:
				building = home
		assert(building.position == site)
		core = building.get_node("Stockholm core occluder") as SolidCore
	var guard = game.solid_core_camera_guard
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 55
	camera.far = 95
	camera.global_position = core.global_position
	guard.refresh()
	assert(not root.use_occlusion_culling)
	camera.global_position = building.to_global(Vector3(0, 2, 8) if atlas else Vector3(0, 2, 6))
	guard.refresh()
	assert(root.use_occlusion_culling)
	var views: Array[Vector3] = []
	for i in 36:
		views.append(Vector3(-26 + i * 1.25, 3, 11))
	views.append_array([Vector3(0,2,6), Vector3(-9.3,1.8,2), Vector3(2,23,-7),
		Vector3(-29,4,-14), Vector3(30,4,-6), Vector3(1,6,-31)])
	if police:
		# Approach the recessed entrance and each side of the fenced yard.
		views[36] = Vector3(0, 1.65, 5.7)
		views[37] = Vector3(-8.5, 1.65, 2)
		views[38] = Vector3(8.5, 1.65, -2)
	if workshop:
		views.clear()
		for home in game.workshop_homes:
			for i in 12:
				views.append(home.position + Vector3(-14 + i * 2.5, 3, -13))
	var reference: Array[PackedByteArray] = []
	var totals: Array[int] = []
	for enabled in [false, true, false]:
		if workshop:
			for home in game.workshop_homes:
				home.get_node("Stockholm core occluder").set_enabled(enabled)
		else:
			core.set_enabled(enabled)
		game.time_mode = 0
		game._update_daylight(0)
		if workshop:
			camera.look_at_from_position(views[0], building.position + Vector3.UP * 3)
		else:
			camera.look_at_from_position(building.to_global(views[0]), building.to_global(Vector3(views[0].x * .35, 3, 0)))
		guard.refresh()
		for frame in 16:
			await RenderingServer.frame_post_draw
		var calls := 0
		for i in views.size():
			var eye := views[i]
			var aim := Vector3(eye.x * .35, 3, 0) if i < 36 else Vector3(0, 3, -7)
			if police and i >= 36:
				aim = Vector3(0, 2, 0)
			game.time_mode = 1 if i >= 39 else 0
			game._update_daylight(0)
			if workshop:
				var home: Node3D = game.workshop_homes[i / 12]
				camera.look_at_from_position(eye, home.position + Vector3.UP * 3)
			else:
				camera.look_at_from_position(building.to_global(eye), building.to_global(aim))
			guard.refresh()
			await RenderingServer.frame_post_draw
			var pixels := root.get_texture().get_image().get_data()
			calls += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			if totals.is_empty():
				reference.append(pixels)
			elif reference[i] != pixels:
				printerr(building.name, " coverage changed pixels at ", eye)
				game._finish_quit(false, 1)
				return
		totals.append(calls)
	print(building.name, " views matched across ", views.size(), " positions. Draws off, on, restored ", totals)
	assert(totals[1] < mini(totals[0], totals[2]))
	game._finish_quit(false)

func compare_box_cores(game: Node3D, flag: String) -> void:
	var partitions := flag == "--partition-views"
	var courtyard := flag == "--courtyard-views"
	var service_bays := flag == "--service-views"
	var lobby := flag == "--lobby-views"
	var restaurant := flag in ["--restaurant-views", "--kitchen-views"]
	var industrial := flag in ["--brewery-views", "--sawmill-views"]
	if flag == "--sawmill-views":
		# Pausing gameplay leaves shader TIME running on the nearby training pool.
		var frozen := false
		for surface in game.amphibious_rescue_job.get_children():
			if surface is MeshInstance3D and surface.mesh is PlaneMesh:
				var shader: Shader = surface.material_override.shader
				assert("TIME" in shader.code)
				shader.code = shader.code.replace("TIME", "1.0")
				frozen = true
		assert(frozen)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 55
	camera.far = 95
	var guard = game.solid_core_camera_guard
	var parent: Node = game.city_infill if courtyard else game.suburban_villas
	var label := "Courtyard occluder*" if courtyard else "Villa occluder"
	if service_bays:
		parent = game
		label = "Workshop brick occluder"
	if partitions:
		parent = game.shopping_center
		label = "Store partition occluder"
	if industrial:
		parent = game
		label = "Brewery occluder" if flag == "--brewery-views" else "Sawmill occluder"
	if restaurant:
		parent = game.get_node("Kajrestaurangen")
		label = "Quay kitchen occluder" if flag == "--kitchen-views" else "Quay restaurant occluder"
	if lobby:
		parent = game.get_node("Sjöstadstornet/Tower lobby")
		label = "Lobby service occluder"
	var cores := parent.find_children(label, "OccluderInstance3D", true, false)
	assert(cores.size() == (1 if industrial or restaurant or lobby else (2 if courtyard or partitions else 4)))
	for core: SolidCore in cores:
		camera.global_position = core.global_position
		guard.refresh()
		assert(not root.use_occlusion_culling)
	var reference: Array[PackedByteArray] = []
	var totals: Array[int] = []
	for enabled in [false, true, false]:
		for core: SolidCore in cores:
			core.set_enabled(enabled)
		var calls := 0
		var index := 0
		for core: SolidCore in cores:
			var center := core.global_position
			var offsets := [Vector3(0,0,14), Vector3(-11,0,2), Vector3(11,0,-2), Vector3(2,1,-14)]
			if service_bays:
				offsets = [Vector3(0,0,-8), Vector3(0,0,-4), Vector3(-2,0,4), Vector3(2,0,4)]
			if courtyard:
				var side := signf(core.position.x)
				offsets = [Vector3(0,0,12), Vector3(10*side,0,-2), Vector3(-4.15*side,0,0),
					Vector3(0,1,-12), Vector3(8*side,3,7), Vector3(-4.15*side,0,8)]
			if industrial:
				offsets = [Vector3(0,0,15), Vector3(-19,0,2), Vector3(19,0,-2),
					Vector3(0,1,-15), Vector3(-17,4,-12), Vector3(17,4,12)]
			if restaurant:
				offsets = [Vector3(-10,0,0), Vector3(11,1,2), Vector3(0,0,-13), Vector3(1,0,13),
					Vector3(-11,-3.1,-2), Vector3(-12,5,10)]
			if flag == "--kitchen-views":
				offsets = [Vector3(-12,0,0), Vector3(9,0,2), Vector3(0,0,-13), Vector3(0,0,13),
					Vector3(-5,0,0), Vector3(10,4,-9), Vector3(10,4,9), Vector3(-12,3,7)]
			if lobby:
				offsets = [Vector3(0,0,12), Vector3(-16,0,1), Vector3(16,0,1), Vector3(0,-.55,-17),
					Vector3(-15,-.55,-9), Vector3(15,-.55,-9), Vector3(5,-.55,-8)]
			if partitions:
				var inward := -signf(core.get_parent().position.x) * 7.16
				offsets = [Vector3(0,0,-4.4), Vector3(inward,0,-2.7), Vector3(0,.66,-13),
					Vector3(0,0,4.4), Vector3(inward,0,2.7), Vector3(0,.66,13)]
			for offset: Vector3 in offsets:
				var aim := center
				if service_bays:
					for door in game.workshop_shutters:
						door.scale.y = .012 if offset.z > 0 else 1.0
				if lobby and offset.z < 0: aim += Vector3(0, -.55, -9)
				if restaurant and offset.y < 0: aim.y = 1.65
				camera.look_at_from_position(center + offset, aim)
				guard.refresh()
				assert(root.use_occlusion_culling)
				for frame in (16 if index == 0 or service_bays or flag == "--sawmill-views" else 2):
					await RenderingServer.frame_post_draw
				var pixels := root.get_texture().get_image().get_data()
				calls += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				if totals.is_empty():
					reference.append(pixels)
				elif reference[index] != pixels:
					printerr(label, " coverage changed pixels at ", center + offset)
					game._finish_quit(false, 1)
					return
				index += 1
		totals.append(calls)
	print(label, " views matched across ", reference.size(), " positions. Draws off, on, restored ", totals)
	assert(totals[1] < mini(totals[0], totals[2]))
	game._finish_quit(false)
