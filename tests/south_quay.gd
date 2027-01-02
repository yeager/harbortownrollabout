extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func tap_help(pad: TouchScreenButton) -> void:
	touch_pad(pad, 3, true)
	touch_pad(pad, 3, false)

func touch_pad(pad: TouchScreenButton, finger: int, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = pad.get_global_transform_with_canvas().origin
	event.pressed = pressed
	root.push_input(event, true)
	Input.flush_buffered_events()

func check_cabin_roof(boat: Node3D, length: float, center_z: float) -> void:
	var roof := boat.get_node("Wheelhouse roof") as MeshInstance3D
	var bounds := roof.transform * roof.get_aabb()
	assert(bounds.size.is_equal_approx(Vector3(3.16, .19, length)))
	assert(bounds.get_center().is_equal_approx(Vector3(0, 2.88, center_z)))
	assert(roof.mesh.get_surface_count() == 1)
	var paint := roof.get_active_material(0) as StandardMaterial3D
	assert(paint.vertex_color_use_as_albedo and paint.normal_texture and paint.roughness_texture)
	check_flat_panels(roof.mesh, 320)


func check_flat_panels(mesh: Mesh, budget: int) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	assert(not indices.is_empty() and indices.size() <= budget * 3 and arrays[Mesh.ARRAY_TANGENT].size() == 4 * positions.size())
	for i in range(0, indices.size(), 3):
		var a := indices[i]
		var b := indices[i + 1]
		var c := indices[i + 2]
		var normal := (positions[c] - positions[a]).cross(positions[b] - positions[a]).normalized()
		assert(normal.dot(normals[a]) > .95 and normal.dot(normals[b]) > .95 and normal.dot(normals[c]) > .95)


func check_workboat_windows(boat: Node3D) -> void:
	var shell := boat.get_node("Workboat cabin shell") as MeshInstance3D
	check_flat_panels(shell.mesh, 1300)
	var mesh := shell.mesh.generate_triangle_mesh()
	var to_shell := shell.transform.affine_inverse()
	var panes := boat.find_children("Wheelhouse side pane*", "MeshInstance3D", false, false)
	panes.append_array(boat.find_children("Wheelhouse end glazing*", "MeshInstance3D", false, false))
	panes.append(boat.get_node("Aft door glazing"))
	assert(panes.size() == 14)
	var seals := boat.get_node("Wheelhouse glazing gaskets") as MeshInstance3D
	assert(seals.mesh.get_surface_count() == 1)
	var rubber := seals.mesh.generate_triangle_mesh()
	for pane: MeshInstance3D in panes:
		var frame := to_shell * pane.transform
		var half := pane.get_aabb().size * .5
		assert(pane.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		for x in [-half.x + .01, 0.0, half.x - .01]:
			var probe := pane.transform * Vector3(x, 0, 0)
			var hit := rubber.intersect_segment(probe + pane.basis.z * .05, probe - pane.basis.z * .05)
			assert(hit.is_empty() == is_zero_approx(x))
		# Each sight line must pass through the opening and meet metal just outside.
		for point in [Vector3.ZERO, Vector3.RIGHT * half.x, Vector3.LEFT * half.x,
				Vector3.UP * half.y, Vector3.DOWN * half.y]:
			for margin in [-.025, .025]:
				var probe: Vector3 = frame * (point + point.normalized() * margin)
				var hit := mesh.intersect_segment(probe + frame.basis.z * .19, probe - frame.basis.z * .19)
				assert(hit.is_empty() == (point == Vector3.ZERO or margin < 0))
	for side in [-1, 0, 1]:
		var pane := boat.get_node("Wheelhouse end glazing fore %s" % side) as MeshInstance3D
		var blade := boat.get_node("Marine wiper blade %s" % side) as MeshInstance3D
		var local := pane.transform.affine_inverse() * blade.transform
		assert(absf(local.basis.y.z) < .001)
		assert(is_equal_approx(local.origin.z, .025))
		assert(is_equal_approx(pane.basis.z.x, side * sin(atan2(.34, 1.01))))
	for label in ["Workboat helm console", "Workboat helm console/Workboat helm counter", "Workboat wheelhouse flooring"]:
		var part := boat.get_node(label) as MeshInstance3D
		var local := shell.global_transform.affine_inverse() * part.global_transform
		var faces := part.mesh.get_faces()
		for i in range(0, faces.size(), 3):
			for edge in 3:
				var a := local * faces[i + edge]
				var b := local * faces[i + (edge + 1) % 3]
				assert(mesh.intersect_segment(a, b).is_empty(), label)


func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	if "--quay-fittings-candidate" in OS.get_cmdline_user_args():
		for berth:Dictionary in game.south_moored_vessels:
			assert(preload("res://scripts/quay_fixed_fittings.gd").fit(berth.boat)>20)
		print("QUAY_FIXED_CANDIDATE enabled only for this scenario")
	if "--verify-patrol-receipt" in OS.get_cmdline_user_args():
		var receipt := "Canal patrol complete. You earned 15 coins."
		if game.wallet != 15 or game.delivery_points != 15 \
				or game.phone.delivery_receipts.count(receipt) != 1 \
				or game.phone.delivery_receipt_vehicles.get(game.phone.delivery_receipts.find(receipt)) != "Police boat":
			printerr("The saved police boat patrol lost its reward, receipt, or vehicle label")
			quit(1)
			return
		print("A fresh process restored the police boat patrol receipt and its reward.")
		game._finish_quit(false)
		return
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	assert(game.CANAL_BOUNDS.end.y == 105.0 and game.SOUTH_BASIN.size.x == 39.0)
	assert(game.south_berth_bounds.size() == 2)
	var old_windsock_angle: float = game.quay_windsock.rotation.y
	game.weather.tick(8.0)
	game._update_moorings(0.0)
	assert(not is_equal_approx(game.quay_windsock.rotation.y, old_windsock_angle))
	assert(is_equal_approx(game.quay_windsock.rotation.y, -game.weather.wind_angle))
	assert(is_equal_approx(game.quay_windsock_finish.get_shader_parameter("wind_time"), game.weather.wind_time))
	assert(is_equal_approx(game.quay_windsock_finish.get_shader_parameter("wind_load"), game.weather.wind_load))
	assert(game.windsock_swivels.size() == 2)
	for swivel: Node3D in game.windsock_swivels:
		var fabric := swivel.get_node("Windsock fabric") as MeshInstance3D
		assert(fabric.material_override == game.quay_windsock_finish)
		assert(is_equal_approx(swivel.rotation.y, -game.weather.wind_angle))
	assert(not game._feet_supported(Vector3(51,0,94)))
	assert(is_zero_approx(game._launch_obstacle_overlap(Vector3(54.5,-.94,94), 0.0)))
	game.ambulance.position = Vector3(39,game._surface_height(39,92),92)
	game.ambulance.rotation.y = -PI*.5
	game.mouse_gas = true
	for i in 190:
		game._drive(1.0/60)
	game.mouse_gas = false
	assert(game.ambulance.position.x > 40.0 and absf(game.speed) < .1)
	assert(game._shore_overlap(game.OPEN_WATER[-1],game.ambulance.position,game._player_extent()) <= .01)
	for berth: Rect2 in game.south_berth_bounds:
		var center := berth.get_center()
		assert(game._launch_obstacle_overlap(Vector3(center.x,-.94,center.y),0.0) > 0.0)
	var workboat: Node3D = game.get_node("Kajens arbetsbåt")
	for part: String in ["Foredeck nonslip panels", "Afterdeck nonslip panels", "Towing drum", "Wound towline", "Winch motor", "Fairlead roller", "Foredeck watertight hatch/Painted steel hatch cover"]:
		assert(workboat.has_node(part))
	assert(workboat.find_children("Bow guardrail*", "MeshInstance3D", false, false).size() == 16)
	assert(workboat.find_children("Hanging rubber fender*", "MeshInstance3D", false, false).size() == 8)
	assert(workboat.find_children("Wheelhouse end glazing*", "MeshInstance3D", false, false).size() == 5)
	assert(workboat.find_children("Wheelhouse side pane*", "MeshInstance3D", false, false).size() == 8)
	assert(workboat.has_node("Workboat helm console") and workboat.has_node("Workboat helm seat"))
	var chart_screen := workboat.find_child("Workboat chart screen", true, false) as MeshInstance3D
	var radar_screen := workboat.find_child("Workboat radar screen", true, false) as MeshInstance3D
	assert(chart_screen != null and radar_screen != null)
	assert(chart_screen.material_override.albedo_texture != radar_screen.material_override.albedo_texture)
	assert(workboat.find_children("Workboat throttle lever*", "MeshInstance3D", true, false).size() == 2)
	assert(workboat.find_children("Workboat gauge needle*", "MeshInstance3D", true, false).size() == 2)
	assert(workboat.find_children("Workboat engine push button*", "MeshInstance3D", true, false).size() == 3)
	var workboat_bounds: AABB = game._model_bounds(workboat, workboat)
	assert(workboat_bounds.size.x <= 4.01 and workboat_bounds.size.z <= 15.01)
	var passenger_boat: Node3D = game.get_node("Kajens passagerarbåt")
	check_cabin_roof(passenger_boat, 12.89, .65)
	check_cabin_roof(workboat, 5.45, 2.0)
	check_workboat_windows(workboat)
	assert(passenger_boat.has_node("Forward passenger deck") and passenger_boat.has_node("Aft passenger deck"))
	var rails := passenger_boat.find_children("Passenger guardrail*", "MeshInstance3D", false, false)
	assert(rails.size() == 20)
	for rail: MeshInstance3D in rails:
		var tube := rail.mesh as CylinderMesh
		assert(tube and tube.cap_top and tube.cap_bottom and tube.radial_segments == 10)
		assert(is_equal_approx(tube.top_radius, .021) and is_equal_approx(tube.bottom_radius, .021))
		assert(tube.get_faces().size() == 40 * 3)
	assert(passenger_boat.has_node("Lifebuoy -1") and passenger_boat.has_node("Lifebuoy 1"))
	assert(passenger_boat.find_children("Saloon end window*", "MeshInstance3D", true, false).size() == 6)
	assert(passenger_boat.find_children("Saloon deck door*", "Node3D", false, false).size() == 2)
	assert(passenger_boat.find_children("Door hinge*", "MeshInstance3D", true, false).size() == 4)
	assert(passenger_boat.find_children("Saloon side pane*", "MeshInstance3D", false, false).size() == 18)
	assert(passenger_boat.find_children("Saloon table top*", "MeshInstance3D", false, false).size() == 7)
	assert(passenger_boat.has_node("Passenger boat helm/Passenger helm wheel"))
	var passenger_bounds: AABB = game._model_bounds(passenger_boat, passenger_boat)
	assert(passenger_bounds.size.x <= 4.01 and passenger_bounds.size.z <= 19.01)
	var restaurant: Node3D = game.get_node("Kajrestaurangen")
	_check_festoon(restaurant, game.restaurant_glow)
	assert(restaurant.position.z > 81.0)
	var upper := restaurant.get_node("Upper restaurant glazing") as MeshInstance3D
	assert(upper.mesh.get_surface_count() == 1 and upper.mesh.get_faces().size() == 42)
	assert(upper.material_override == game.city_infill.apartment_glass)
	var corners := upper.mesh.surface_get_arrays(0)
	var bay_counts := [0, 0, 0, 0, 0, 0, 0]
	for i in corners[Mesh.ARRAY_VERTEX].size():
		var point: Vector3 = corners[Mesh.ARRAY_VERTEX][i]
		var bay := roundi(point.z / 2.02) + 3
		bay_counts[bay] += 1
		assert(absf(point.x + 5.245) < .001 and corners[Mesh.ARRAY_NORMAL][i].x < -.99)
		assert(is_zero_approx(corners[Mesh.ARRAY_TEX_UV2][i].y) == (bay == 2))
	assert(bay_counts == [4, 4, 4, 4, 4, 4, 4])
	var trim := restaurant.get_node("Upper sash trim")
	assert(trim.get_child_count() == 3)
	assert(trim.get_node("Window frames").multimesh.instance_count == 14)
	assert(trim.get_node("Oak sashes").multimesh.instance_count == 28)
	assert(trim.get_node("Folded sills").multimesh.instance_count == 14)
	var rear := restaurant.get_node("Quay service facade")
	var rear_glass := rear.get_node("Service glazing") as MeshInstance3D
	assert(rear_glass.material_override == upper.material_override)
	var rear_arrays := rear_glass.mesh.surface_get_arrays(0)
	var bays := {}
	for i in rear_arrays[Mesh.ARRAY_VERTEX].size():
		var vertex: Vector3 = rear_arrays[Mesh.ARRAY_VERTEX][i]
		var floor_index := int(vertex.y > 3.13)
		var slot := roundi(vertex.z / 2.88)
		assert(abs(slot) <= 2 and (floor_index == 1 or slot != 0))
		assert(is_equal_approx(vertex.x, 5.21 if floor_index else 4.96))
		assert(rear_arrays[Mesh.ARRAY_NORMAL][i].x > .99)
		assert(rear_arrays[Mesh.ARRAY_TEX_UV2][i].x >= 0.0) # Negative values select shop decals.
		var key := Vector2i(slot, floor_index)
		bays[key] = bays.get(key, 0) + 1
	assert(bays.size() == 9)
	for count in bays.values():
		assert(count == 4)
	var doors: MultiMesh = rear.get_node("Kitchen doors").multimesh
	assert(doors.instance_count == 2)
	if DisplayServer.get_name() != "headless":
		var flashing: MultiMesh = trim.get_node("Folded sills").multimesh
		var frames: MultiMesh = trim.get_node("Window frames").multimesh
		for bay in 7:
			var sill := flashing.get_instance_transform(2 * bay)
			var frame := frames.get_instance_transform(2 * bay)
			assert(is_equal_approx(frame.origin.z, (bay - 3) * 2.02))
			assert(is_equal_approx(frame.origin.z, sill.origin.z))
			assert(sill.origin.x < frame.origin.x and sill.basis.x.y > 0.0)
		for i in 2:
			var leaf := doors.get_instance_transform(i) * doors.mesh.get_aabb()
			assert(leaf.end.x <= 5.0 and leaf.position.y <= .061)
			assert(leaf.position.z > -1.0 and leaf.end.z < 1.0)
	var dining: Node3D = restaurant.get_node("Restaurant dining room")
	var kitchen_landing := restaurant.get_node("Kitchen landing") as MeshInstance3D
	var approach := restaurant.get_node("Kitchen approach") as MeshInstance3D
	var promenade := game.find_child("Promenade to tower", true, false) as MeshInstance3D
	var landing_bounds := kitchen_landing.global_transform * kitchen_landing.get_aabb()
	var path := approach.global_transform * approach.get_aabb()
	var walk := promenade.global_transform * promenade.get_aabb()
	assert(kitchen_landing.material_override == game.quay_finish and approach.material_override == game.quay_finish)
	assert(is_equal_approx(path.position.z, walk.end.z) and is_equal_approx(path.end.z, landing_bounds.position.z))
	assert(path.position.x >= landing_bounds.position.x and path.end.x <= landing_bounds.end.x + .001)
	assert(is_equal_approx(landing_bounds.position.x, restaurant.global_position.x + 5.0))
	for z in [81.0, 82.4, 86.5, 90.6, 92.0]:
		assert(is_equal_approx(game._surface_height(path.get_center().x, z), walk.end.y))
	var boards: MultiMesh = restaurant.get_node("Lapped timber cladding").multimesh
	assert(boards.instance_count == 4 * 21 + 18)
	if DisplayServer.get_name() != "headless":
		var kitchen := restaurant.get_node("Restaurant dining room/Service rooms") as MeshInstance3D
		var wall := kitchen.transform * kitchen.get_aabb()
		for i in range(84, 102):
			var board := boards.get_instance_transform(i) * boards.mesh.get_aabb()
			assert(board.position.x < wall.end.x and board.end.x > wall.end.x)
			assert(board.end.x < 4.93 and board.position.y >= wall.position.y and board.end.y <= wall.end.y)
	assert(dining.find_children("Dining table*", "MeshInstance3D", false, false).size() == 5)
	assert(dining.find_children("Dining window glass*", "MeshInstance3D", false, false).size() == 6)
	var entrance: Node3D = dining.get_node("Terrace entrance")
	assert(entrance.find_children("Door glazing*", "MeshInstance3D", true, false).size() == 2)
	assert(entrance.find_children("Pull handle grip*", "MeshInstance3D", true, false).size() == 2)
	assert(restaurant.find_children("Terrace tabletop*", "MeshInstance3D", false, false).size() == 6)
	var terrace_sources := {}
	var terrace_groups := 0
	var terrace_finishes := {}
	var terrace_boards := Vector2i.ZERO
	for group: MultiMeshInstance3D in restaurant.find_children("*", "MultiMeshInstance3D", false, false):
		if not group.has_meta(&"static_detail_sources"):
			continue # The timber siding already has its own MultiMesh.
		terrace_groups += 1
		var sources: Array = group.get_meta(&"static_detail_sources")
		assert(group.visible and group.multimesh.instance_count == sources.size())
		assert(group.material_override != game.restaurant_glow)
		terrace_finishes[group.material_override] = true
		for i in sources.size():
			var source: MeshInstance3D = sources[i]
			assert(not source.visible and source.get_parent() == restaurant)
			assert(source.mesh == group.multimesh.mesh and source.mesh is BoxMesh)
			assert(source.get_active_material(0) == group.material_override)
			assert(not terrace_sources.has(source))
			terrace_sources[source] = true
			assert(group.multimesh.custom_aabb.grow(.00001).encloses(source.transform * source.get_aabb()))
			if DisplayServer.get_name() != "headless":
				assert((group.transform * group.multimesh.get_instance_transform(i)).is_equal_approx(source.transform))
			var size := (source.mesh as BoxMesh).size
			if size == Vector3(.149,.041,1.02):
				terrace_boards.x += 1
			elif size == Vector3(.096,.048,.83):
				terrace_boards.y += 1
	assert(terrace_groups == 13 and terrace_sources.size() == 186 and terrace_finishes.size() == 5)
	assert(terrace_boards == Vector2i(24,36))
	for tabletop in restaurant.find_children("Terrace tabletop*", "MeshInstance3D", false, false):
		assert(terrace_sources.has(tabletop))
	assert(game.restaurant_lights.size() == 7)
	var tower: Node3D = game.get_node("Sjöstadstornet")
	assert(tower.find_children("*", "MultiMeshInstance3D", false, false).size() == 6)
	var fin_batch: MultiMesh = tower.get_node("Tower copper fins").multimesh
	var fin_faces := fin_batch.mesh.get_faces()
	assert(fin_faces.size() == 28 * 3)
	for cap_y in [-.5, .5]:
		var cap_area := 0.0
		for i in range(0, fin_faces.size(), 3):
			var a := fin_faces[i]
			var b := fin_faces[i + 1]
			var c := fin_faces[i + 2]
			if a.y == cap_y and b.y == cap_y and c.y == cap_y:
				var area := (c - a).cross(b - a).y * .5
				assert(area * cap_y > 0.0)
				cap_area += absf(area)
		assert(is_equal_approx(cap_area, .924))
	var dark_windows: MultiMesh = tower.get_node("Tower dark glazing").multimesh
	assert(dark_windows.instance_count == 782)
	var dark_finish := dark_windows.mesh.material as ShaderMaterial
	assert(dark_finish.shader == preload("res://environment/tower_glass.gdshader"))
	var office_windows: MultiMesh = tower.get_node("Tower office glazing").multimesh
	var office_walls: MultiMesh = tower.get_node("Tower office back walls").multimesh
	var office_fixtures: MultiMesh = tower.get_node("Tower office fixtures").multimesh
	assert(office_windows.instance_count > 0)
	assert(office_windows.instance_count == office_walls.instance_count)
	var fixture_index := 0
	var cube := AABB(Vector3.ONE * -.5, Vector3.ONE)
	for bay in office_windows.instance_count:
		var pieces: int = [6, 7, 7, 7, 7, 4][bay % 6]
		if DisplayServer.get_name() != "headless" and pieces > 4:
			var floor_box := office_fixtures.get_instance_transform(fixture_index) * cube
			assert(floor_box.position.y >= 4.8999)
			var first := office_fixtures.get_instance_transform(fixture_index + 4) * cube
			var second := office_fixtures.get_instance_transform(fixture_index + 5) * cube
			if pieces == 7:
				var screen := office_fixtures.get_instance_transform(fixture_index + 6) * cube
				assert(is_equal_approx(second.position.y, floor_box.end.y))
				assert(is_equal_approx(second.end.y, first.position.y))
				assert(is_equal_approx(screen.position.y, first.end.y))
				assert(first.grow(.001).intersects(screen) and first.grow(.001).intersects(second))
			else:
				assert(is_equal_approx(first.position.y, floor_box.end.y))
				assert(second.position.y > first.end.y)
		fixture_index += pieces
	assert(office_fixtures.instance_count == fixture_index)
	var office_glass := office_windows.mesh.material as StandardMaterial3D
	assert(office_glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
	assert(office_glass.albedo_color.a < .30)
	var window_profiles: MultiMeshInstance3D = tower.get_node("Tower glazing profiles")
	var profiles := window_profiles.multimesh
	assert(profiles.instance_count == 1395)
	# The headless dummy renderer does not retain MultiMesh transforms.
	if DisplayServer.get_name() != "headless":
		var bands := 0
		for i in profiles.instance_count:
			var band := profiles.get_instance_transform(i)
			if not is_equal_approx(band.basis.y.length(), .36):
				continue
			bands += 1
			var normal := band.basis.z.normalized()
			if absf(normal.x) > .5:
				assert(is_zero_approx(band.origin.z))
				assert(is_equal_approx(band.basis.x.length(), 15.02))
			else:
				assert(is_equal_approx(absf(band.origin.x), 5.5))
				assert(is_equal_approx(band.basis.x.length(), 10.53))
			var core_edge := 10.55 if absf(normal.x) > .5 else 7.55
			assert(band.origin.dot(normal) - band.basis.z.length() * .5 < core_edge)
			for j in [i - 2, i - 1]:
				var rail := profiles.get_instance_transform(j)
				assert(rail.basis.x.is_equal_approx(band.basis.x))
				assert(is_zero_approx((rail.origin - band.origin).dot(band.basis.x.normalized())))
		assert(bands == 147)
	var upper_roof: Node3D = game.get_node("Sjöstadstornet/Tower rooftop upper")
	var lower_roof: Node3D = game.get_node("Sjöstadstornet/Tower rooftop lower")
	assert(upper_roof.find_children("Fan grille rim*", "MeshInstance3D", true, false).size() == 2)
	assert(lower_roof.find_children("Fan grille rim*", "MeshInstance3D", true, false).size() == 4)
	var lobby := tower.get_node("Tower lobby") as Node3D
	var lift_doors: MultiMesh = lobby.get_node("Satin bronze lift doors").multimesh
	var surrounds: MultiMesh = lobby.get_node("Lift reveals and controls").multimesh
	var indicators: MultiMesh = lobby.get_node("Lift indicators").multimesh
	assert(lift_doors.instance_count == 24 and surrounds.instance_count == 12)
	assert(indicators.instance_count == 8)
	assert(lobby.get_node("Lobby mullions").multimesh.instance_count == 18)
	var counter := lobby.get_node("Reception desk base") as MeshInstance3D
	assert(counter.mesh.get_surface_count() == 3)
	assert(counter.get_aabb().size.is_equal_approx(Vector3(3.58, 1.1, .904)))
	var walnut := counter.get_active_material(0) as StandardMaterial3D
	assert(walnut.resource_name == "Walnut" and walnut.albedo_texture == preload("res://art/surfaces/wood.png"))
	var triangles := counter.mesh.generate_triangle_mesh()
	for x in [-.8, .8]:
		# There must be a working shelf, open knee space and an uninterrupted counter.
		var top := triangles.intersect_ray(Vector3(x, 2, -.34), Vector3.DOWN)
		var shelf := triangles.intersect_ray(Vector3(x, 2, .25), Vector3.DOWN)
		assert(absf(top.position.y - 1.1) < .001 and absf(shelf.position.y - .85) < .001)
		assert(triangles.intersect_segment(Vector3(x, .55, .55), Vector3(x, .55, -.2)).is_empty())
	if DisplayServer.get_name() != "headless":
		var service := lobby.get_node("Lobby service block") as MeshInstance3D
		var stone_face := (service.transform * service.get_aabb()).position.z
		var floor_slab := lobby.get_node("Lobby stone floor") as MeshInstance3D
		var floor_height := (floor_slab.transform * floor_slab.get_aabb()).end.y
		var desk := lobby.get_node("Reception desk base") as MeshInstance3D
		assert(is_equal_approx((desk.transform * desk.get_aabb()).position.y, floor_height))
		for lift in 4:
			var opening := surrounds.get_instance_transform(3 * lift) * cube
			var sill := lift_doors.get_instance_transform(6 * lift + 5) * cube
			assert(is_equal_approx(opening.end.z, stone_face))
			assert(is_equal_approx(sill.position.y, floor_height))
			assert(is_equal_approx(opening.position.y, floor_height))
			for leaf in [0, 2]:
				var door := lift_doors.get_instance_transform(6 * lift + leaf) * cube
				assert(is_equal_approx(door.position.y, sill.end.y))
				assert(is_equal_approx(door.end.z, opening.position.z))
			for light in 2:
				var backing := surrounds.get_instance_transform(3 * lift + 1 + light) * cube
				var indicator := indicators.get_instance_transform(2 * lift + light) * cube
				assert(is_equal_approx(backing.end.z, stone_face))
				assert(is_equal_approx(indicator.end.z, backing.position.z))
	var side_panes := lobby.find_children("Lobby return glazing*", "MeshInstance3D", false, false)
	assert(side_panes.size() == 6)
	for pane: MeshInstance3D in side_panes:
		var glazing := pane.material_override as StandardMaterial3D
		assert(glazing.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		assert(glazing.albedo_color.a < .3)
	assert(lobby.find_children("Lobby rounded seat cushion*", "MeshInstance3D", false, false).size() == 4)
	assert(game.tower_lobby_lights.size() == 3)
	for part: GeometryInstance3D in lobby.find_children("*", "GeometryInstance3D", true, false):
		assert(part.get_layer_mask_value(1) and part.get_layer_mask_value(game.TOWER_LOBBY_LAYER))
	for light: OmniLight3D in game.tower_lobby_lights:
		assert(light.light_cull_mask == 1 << (game.TOWER_LOBBY_LAYER - 1))
		assert((window_profiles.layers & light.light_cull_mask) == 0)
	game.time_mode = 1
	game._update_daylight(0.0)
	assert(game.restaurant_glow.emission_energy_multiplier > 2.0)
	assert(upper.material_override.get_shader_parameter("night") > .99)
	assert(game.tower_glow.emission_energy_multiplier > 1.0)
	for light: OmniLight3D in game.tower_lobby_lights:
		assert(light.visible and light.light_energy > 2.0)
	for light: OmniLight3D in game.restaurant_lights:
		assert(light.visible and light.light_energy > 2.0)
	game.time_mode = 0
	game._update_daylight(0.0)
	assert(is_zero_approx(game.restaurant_glow.emission_energy_multiplier))
	assert(is_zero_approx(upper.material_override.get_shader_parameter("night")))
	assert(is_zero_approx(game.tower_glow.emission_energy_multiplier))
	for light: OmniLight3D in game.tower_lobby_lights:
		assert(not light.visible)
	for light: OmniLight3D in game.restaurant_lights:
		assert(not light.visible)
	var landing: Vector2 = game.POLICE_BOAT_LANDING
	game.free_drive = true
	game.ambulance.position = game.LAUNCH_ROAD_STOP + Vector3(0,0,-12)
	game.ambulance.rotation.y = PI
	game.map_button.pressed.emit()
	var chart: Control = game.find_child("TownMapChart", true, false)
	var pin: Button
	for button: Button in chart.find_children("*", "Button", false, false):
		if button.tooltip_text == game.tr("Police boat"):
			pin = button
			break
	assert(pin != null)
	pin.pressed.emit()
	assert(game.map_goal == game.POLICE_BOAT_MAP_STOP and game.route_arrows[0].visible)
	game.ambulance.position = game.LAUNCH_ROAD_STOP
	game.ambulance.rotation.y = 0.0
	game._update_route_arrows()
	assert(game.map_goal == game.POLICE_BOAT_MAP_STOP and not game.route_arrows[0].visible)
	game._change_seat()
	assert(game.walker.visible)
	game._update_route_arrows()
	assert(game.map_goal == game.POLICE_BOAT_MAP_STOP and game.route_arrows[0].visible)
	game.map_button.pressed.emit()
	assert(chart.route_preview[-1] == landing)
	game.find_child("TownMap", true, false).hide()
	var walking_path: PackedVector2Array = game._police_boat_walking_path(Vector2(game.walker.position.x,game.walker.position.z))
	assert(walking_path[-1] == landing)
	for segment in range(1,walking_path.size()):
		var from := walking_path[segment-1]
		var to := walking_path[segment]
		var samples := maxi(1,ceili(from.distance_to(to)/.35))
		for step in range(samples+1):
			var point := from.lerp(to,float(step)/samples)
			assert(game._on_foot_clear(Vector3(point.x,game._foot_height(point.x,point.y),point.y)))
	game.launch.position.z += .45
	game.launch.rotation.y = .32
	var civilian_pose: Transform3D = game.launch.transform
	game.walker.position = Vector3(landing.x,game._foot_height(landing.x,landing.y),landing.y)
	assert(game._on_foot_clear(game.walker.position))
	game._update_route_arrows()
	assert(not game.map_goal.is_finite())
	game._change_seat()
	assert(game.boating and game.police_boating and not game.walker.visible)
	var wheelhouse: Node3D = game.police_boat.get_node("Patrol wheelhouse windows")
	assert(game.launch.is_ancestor_of(wheelhouse))
	assert(wheelhouse.find_children("* window glass*", "MeshInstance3D", false, false).size() == 8)
	assert(wheelhouse.find_children("Wiper blade*", "MeshInstance3D", false, false).size() == 2)
	assert(game.light_button.visible and not game.police_boat_lights_on)
	var road_lights: bool = game.lights_on
	game.calm_mode = false
	game.steady_player_lights = false
	game.light_phase = 0.0
	game.light_button.pressed.emit()
	assert(game.police_boat_lights_on and game.lights_on == road_lights)
	assert(game.police_boat_beacons[0].emission_enabled and not game.police_boat_beacons[1].emission_enabled)
	var reflections: PackedVector4Array = game.water_finish.get_shader_parameter("police_reflections")
	assert(reflections[0].w == 1.0 and reflections[1].w == 0.0)
	game.light_phase = .5
	game._update_emergency_lights()
	assert(not game.police_boat_beacons[0].emission_enabled and game.police_boat_beacons[1].emission_enabled)
	game.calm_mode = true
	game._update_emergency_lights()
	assert(game.police_boat_beacons[0].emission_enabled and game.police_boat_beacons[1].emission_enabled)
	var lit_position: Vector3 = game.launch.position
	game.launch.position.z += 2.0
	game._update_moorings(0.0)
	var moved_reflections: PackedVector4Array = game.water_finish.get_shader_parameter("police_reflections")
	assert(moved_reflections[0].z > reflections[0].z + 1.9 and moved_reflections[1].w == 1.0)
	game.launch.position = lit_position
	game.light_button.pressed.emit()
	var extinguished: PackedVector4Array = game.water_finish.get_shader_parameter("police_reflections")
	assert(extinguished[0].w == 0.0 and extinguished[1].w == 0.0)
	game.light_button.pressed.emit()
	assert(game.police_boat_lights_on and game.police_boat_beacons[0].emission_enabled)
	game.calm_mode = false
	assert(game.parked_launch.is_ancestor_of(game.launch_stern_lens))
	assert(game.launch_stern_lens.is_visible_in_tree())
	assert(game.parked_launch.transform.is_equal_approx(civilian_pose))
	var open_water := Vector3(66,-.94,90)
	assert(is_zero_approx(game._launch_obstacle_overlap(open_water, 0.0)))
	game.parked_launch.position = open_water
	assert(game._launch_obstacle_overlap(open_water, 0.0) > 0.0)
	game.parked_launch.transform = civilian_pose
	var start: Vector3 = game.launch.position
	assert(is_zero_approx(game._launch_obstacle_overlap(start, 0.0)),
		"The police boat begins with its hull touching the dock")
	var locale := TranslationServer.get_locale()
	TranslationServer.set_locale("sv")
	game.paused = true
	for number_keys in [false, true]:
		game.number_movement = number_keys
		game._refresh_ui()
		var help: String = game.subtitle_label.text
		assert(not help.contains("{left}") and not help.contains("{right}"))
		if game._shows_controller_hints():
			assert(help == game._gamepad_control_hint())
		elif game.tablet_controls:
			assert(help.contains("◀") and help.contains("▶") and not help.contains("musknapp"))
		else:
			assert(help.contains("4/6" if number_keys else "A/D"))
	var original_gamepad: int = game.active_gamepad
	game.active_gamepad = 0
	game._refresh_ui()
	assert(game.subtitle_label.text == game._gamepad_control_hint())
	game.active_gamepad = original_gamepad
	game.number_movement = false
	game.paused = false
	TranslationServer.set_locale(locale)
	game._refresh_ui()
	Input.action_press("ui_up")
	for i in 35:
		game._drive_launch(1.0/60)
	Input.action_release("ui_up")
	assert(game.launch.position.z < start.z - .1)
	game.launch_speed = 0.0
	Input.action_press("ui_down")
	for i in 35:
		game._drive_launch(1.0/60)
	Input.action_release("ui_down")
	assert(game.launch_speed < 0.0 and game.launch.position.z > start.z - .3)
	game.launch.transform = Transform3D(Basis.IDENTITY, start)
	game.launch_speed = 0.0
	game.mouse_gas = true
	game.mouse_steering = -1.0
	for tick in 90:
		game._drive_launch(1.0 / 60)
	game._release_mouse_pedals()
	assert(game.launch.position.x < start.x - .12 and game.launch.position.z < start.z - .2,
		"The police boat could not leave the berth while steering away from the pier")
	if game.tablet_controls:
		game.launch.transform = Transform3D(Basis.IDENTITY, start)
		game.launch_speed = 0.0
		var accelerator: TouchScreenButton = game.tablet_controls.pedals.get_node("pad_accelerate")
		var left: TouchScreenButton = game.tablet_controls.steering.get_node("pad_left")
		touch_pad(accelerator, 1, true)
		touch_pad(left, 2, true)
		for tick in 90:
			game._drive_launch(1.0 / 60)
		touch_pad(left, 2, false)
		touch_pad(accelerator, 1, false)
		assert(game.launch.position.x < start.x - .12 and game.launch.position.z < start.z - .2,
			"The police boat could not leave the berth with two touch controls held")
		assert(not Input.is_action_pressed("pad_accelerate") and not Input.is_action_pressed("pad_left"))
	game.launch.transform = Transform3D(Basis.IDENTITY, start)
	game.launch_speed = 0.0
	var patrol_receipt := "Canal patrol complete. You earned 15 coins."
	var receipts_before: int = game.phone.delivery_receipts.count(patrol_receipt)
	var before: int = game.wallet
	var points_before: int = game.delivery_points
	if game.tablet_controls:
		var pad: TouchScreenButton = game.tablet_controls.help_pad
		game.launch_speed = .9
		game._refresh_status()
		assert(not pad.visible)
		game.launch_speed = 0.0
		game._refresh_status()
		assert(pad.visible)
		tap_help(pad)
		assert(not pad.visible)
	else:
		var focus := root.gui_get_focus_owner()
		if focus:
			focus.release_focus()
		var help := InputEventJoypadButton.new()
		help.button_index = JOY_BUTTON_A
		help.pressed = true
		root.push_input(help, true)
		Input.flush_buffered_events()
	assert(game.police_patrol_stage == 1 and game.police_patrol_marker.visible)
	var patrol_pose: Transform3D = game.launch.transform
	game.start_button.pressed.emit()
	assert(game.police_boating and game.police_patrol_stage == 1 and game.launch.transform.is_equal_approx(patrol_pose))
	game._toggle_pause()
	assert(game.paused)
	game.start_button.pressed.emit()
	assert(not game.paused and game.police_boating and game.police_patrol_stage == 1)
	assert(game.launch.transform.is_equal_approx(patrol_pose) and game.police_patrol_marker.visible)
	game._help_at_target()
	assert(game.police_patrol_stage == 1)
	game.launch.position = Vector3(67,-.94,68)
	game.launch.rotation.y = PI
	game.launch_speed = 0.0
	Input.action_press("ui_up")
	for i in 480:
		game._drive_launch(1.0/60)
		if game.launch.position.z >= 96.0:
			break
	Input.action_release("ui_up")
	assert(game.launch.position.z >= 96.0)
	game._save_checkpoint()
	assert(game._valid_checkpoint(game.road_checkpoint))
	assert(game.road_checkpoint.police_boating and game.road_checkpoint.police_patrol_stage == 1)
	assert(game.road_checkpoint.civilian_launch_transform.is_equal_approx(civilian_pose))
	game.civilian_launch_pose = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
	var saved_pose: Transform3D = game.launch.transform
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.police_boating and game.boating and game.police_patrol_stage == 1)
	assert(game.launch.transform.is_equal_approx(saved_pose))
	assert(game.parked_launch.transform.is_equal_approx(civilian_pose))
	game._recover_position()
	assert(game.launch.position.is_equal_approx(game.POLICE_BOAT_BERTH))
	game._change_seat()
	assert(game.walker.visible and not game.police_patrol_marker.visible)
	assert(game.launch.transform.is_equal_approx(civilian_pose))
	var disk := ConfigFile.new()
	assert(disk.load(game.SETTINGS_PATH) == OK)
	var section: String = game._profile_section()
	var dock_checkpoint: Dictionary = disk.get_value(section, "road_checkpoint")
	assert(dock_checkpoint.police_patrol_stage == 1 and not dock_checkpoint.has("launch_transform"))
	assert(dock_checkpoint.walk_position.is_equal_approx(game.walker.position))
	game.police_patrol_stage = 0
	game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
	game.road_checkpoint = dock_checkpoint
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.walker.visible and not game.boating and game.police_patrol_stage == 1)
	assert(game.launch.transform.is_equal_approx(civilian_pose))
	game._change_seat()
	assert(game.police_boating and game.police_patrol_marker.visible)
	var radar: Node3D = game.police_radar
	assert(game.launch.is_ancestor_of(radar))
	var antenna_heading := radar.rotation.y
	game._update_moorings(.2)
	assert(not is_equal_approx(radar.rotation.y, antenna_heading))
	assert(disk.load(game.SETTINGS_PATH) == OK)
	assert(disk.get_value(section, "road_checkpoint").police_boating)
	var patrol_instructions := ["Patrol the canal and check both buoys.", "Check the next buoy.", "Return to the police landing."]
	for index in game.POLICE_PATROL_STOPS.size():
		var checkpoint: Vector3 = game.POLICE_PATROL_STOPS[index]
		assert(disk.load(game.SETTINGS_PATH) == OK)
		assert(disk.get_value(section, "road_checkpoint").police_patrol_stage == index + 1,
			"Each completed patrol leg must save the next target.")
		game._advance_police_patrol()
		assert(game.police_patrol_stage == index + 1 and game.wallet == before,
			"The patrol must not advance before reaching the active target.")
		assert(game.phone.current_job == patrol_instructions[index])
		assert(game.mission_label.text == game.tr("%d/%d buoys checked") % [index, 2])
		game._refresh_status()
		var metres := ceili(Vector2(game.launch.position.x - checkpoint.x, game.launch.position.z - checkpoint.z).length())
		assert(game.status_label.text == game.tr(patrol_instructions[index]) + " · %d m" % metres)
		var approach_pose: Transform3D = game.launch.transform
		var speed_before: float = game.launch_speed
		var arrival_radius: float = game.BOAT_BERTH_RADIUS if index == 2 else game.POLICE_PATROL_RADIUS
		game.launch.position = checkpoint + Vector3.BACK * (arrival_radius + 4.0)
		game.launch.rotation.y = 0.0
		game.launch_speed = 7.0
		game._refresh_status()
		assert(game.status_label.text == game.tr("Slow down to register your arrival."))
		assert(game.police_patrol_stage == index + 1 and game.wallet == before)
		game.launch.rotation.y = PI
		game._refresh_status()
		assert(game.status_label.text.begins_with(game.tr(patrol_instructions[index])))
		game.launch.transform = approach_pose
		game.launch_speed = speed_before
		game.map_button.pressed.emit()
		assert(chart.patrol_goal == Vector2(checkpoint.x, checkpoint.z))
		var marker_area := Rect2(chart.plot(chart.patrol_goal) - Vector2(9,9), Vector2(18,18))
		for button: Button in chart.find_children("*", "Button", false, false):
			assert(not button.get_rect().intersects(marker_area))
		game.find_child("TownMap", true, false).hide()
		if index == 0:
			# Back clear of the landing before swinging the stern into open water.
			var exit := Vector2(game.POLICE_BOAT_BERTH.x, 88.0)
			assert(drive_patrol_leg(game, [exit, Vector2(checkpoint.x, checkpoint.z)], true, 2))
		elif index == 1:
			# Pass the ferry on the east before turning toward the second buoy.
			assert(drive_patrol_leg(game, [Vector2(74.5, 88), Vector2(74.5, 63),
				Vector2(checkpoint.x, checkpoint.z)], false, 3))
		else:
			# Line up south of the pier, with enough room on the east side of the hull.
			assert(drive_patrol_leg(game, [Vector2(74.5, 64), Vector2(74.5, 83),
				Vector2(79.50, 87), Vector2(79.60, 94)], true, -1))
			assert(drive_patrol_leg(game, [Vector2(checkpoint.x - .80, checkpoint.z)], false, 0))
			assert(game._launch_at_berth())
	game.map_button.pressed.emit()
	assert(not chart.patrol_goal.is_finite() and game.phone.current_job.is_empty())
	assert(game.mission_label.text == "Police boat")
	game.find_child("TownMap", true, false).hide()
	assert(game.wallet == before + 15 and not game.police_patrol_marker.visible)
	assert(game.phone.delivery_receipts.count(patrol_receipt) == receipts_before + 1)
	assert(game.phone.delivery_receipt_vehicles.get(game.phone.delivery_receipts.size() - 1) == "Police boat")
	assert(game.phone.messages.count(patrol_receipt) == 1)
	assert(disk.load(game.SETTINGS_PATH) == OK)
	assert(disk.get_value(section, "coins") == before + 15)
	var saved_receipts: PackedStringArray = disk.get_value(section, "delivery_receipts")
	assert(saved_receipts.count(patrol_receipt) == receipts_before + 1)
	assert(not disk.get_value(section, "road_checkpoint").has("police_patrol_stage"))
	game._help_at_target()
	game._help_at_target()
	assert(game.police_patrol_stage == 1 and game.police_patrol_marker.visible)
	assert(game.wallet == before + 15 and game.delivery_points == points_before + 15)
	assert(game.phone.delivery_receipts.count(patrol_receipt) == receipts_before + 1)
	game._change_seat()
	assert(game.walker.visible and not game.boating and not game.police_boating)
	assert(not game.police_boat_beacons[0].emission_enabled and not game.police_boat_beacons[1].emission_enabled)
	var off_reflections: PackedVector4Array = game.water_finish.get_shader_parameter("police_reflections")
	assert(off_reflections[0].w == 0.0 and off_reflections[1].w == 0.0)
	assert(game.launch.transform.is_equal_approx(civilian_pose))
	var exit_path: PackedVector2Array = game._waterfront_pier_exit_path(landing)
	assert(exit_path[-1].x > game.POLICE_BOAT_PIER.end.x)
	print("Southern basin, both berths, night lighting, police boat map guidance and the 15-coin patrol verified.")
	game._finish_quit(false)

func drive_patrol_leg(game, waypoints: Array[Vector2], reverse: bool, next_stage: int) -> bool:
	var waypoint := 0
	var step := 1.0 / 60.0
	for frame in 3600:
		var position := Vector2(game.launch.position.x, game.launch.position.z)
		if waypoint < waypoints.size() - 1 and position.distance_to(waypoints[waypoint]) < 1.0:
			waypoint += 1
		var offset := waypoints[waypoint] - position
		var yaw: float = game.launch.rotation.y
		var heading := Vector2(sin(yaw), cos(yaw)) * (1.0 if reverse else -1.0)
		var error := heading.angle_to(offset)
		game.mouse_steering = clampf(error * (-2.4 if reverse else 2.4), -1.0, 1.0)
		var final_waypoint := waypoint == waypoints.size() - 1
		var forward_cutoff := .42 if next_stage == 0 else 2.45
		game.mouse_brake = reverse and (not final_waypoint or offset.length() > 2.65)
		var approach_speed := .85 if next_stage == 0 and offset.length() < 3.0 else 2.0
		game.mouse_gas = not reverse and game.launch_speed < approach_speed and (not final_waypoint or offset.length() > forward_cutoff)
		game._drive_launch(step)
		game._update_moorings(step)
		if game.police_patrol_stage == next_stage or (next_stage < 0 and final_waypoint and offset.length() < 3.2):
			game.mouse_brake = false
			game.mouse_gas = false
			game.mouse_steering = 0.0
			return true
	printerr("Police boat missed patrol waypoint ", waypoints[waypoint], " at ", game.launch.position)
	return false

func _check_festoon(restaurant: Node3D, glow: Material) -> void:
	var strand := restaurant.get_node("Terrace festoon")
	assert(strand.get_child_count() == 19)
	var hangers: MultiMesh = strand.get_node("Canopy cable hangers").multimesh
	assert(hangers.instance_count == 7)
	assert(get_nodes_in_group("restaurant_string_lights").size() == 6)
	var points: Array[Vector3] = []
	for span in 6:
		var lights := strand.get_node("Bulbs %d" % span) as MultiMeshInstance3D
		assert(lights.is_in_group("restaurant_string_lights"))
		var bulbs := lights.multimesh
		var sockets: MultiMesh = strand.get_node("Sockets %d" % span).multimesh
		var cable: MultiMesh = strand.get_node("Cable %d" % span).multimesh
		assert(bulbs.instance_count == (8 if span == 5 else 7))
		assert(sockets.instance_count == bulbs.instance_count and cable.instance_count == 7)
		assert(bulbs.mesh.material == glow and sockets.mesh.material == cable.mesh.material)
		# The dummy renderer does not retain per-instance transforms.
		if DisplayServer.get_name() == "headless":
			continue
		for i in bulbs.instance_count:
			var point := bulbs.get_instance_transform(i).origin + Vector3.UP * .107
			assert(absf(point.x + 5.74) < .00001 and absf(point.z + 7.35 - .35 * points.size()) < .00001)
			assert(point.y > 2.86 and point.y < 2.981)
			_check_span(sockets, i, point, point + Vector3.DOWN * .058, .026)
			points.append(point)
	if DisplayServer.get_name() == "headless":
		return
	assert(points.size() == 43)
	for i in 7:
		var anchor := points[7 * i]
		assert(is_equal_approx(anchor.y, 2.98))
		_check_span(hangers, i, anchor, anchor + Vector3.UP * .06, .014)
		if i < 6:
			var wire: MultiMesh = strand.get_node("Cable %d" % i).multimesh
			for j in 7:
				_check_span(wire, j, points[7 * i + j], points[7 * i + j + 1], .008)

func _check_span(batch: MultiMesh, index: int, start: Vector3, end: Vector3, radius: float) -> void:
	var pose := batch.get_instance_transform(index)
	var mesh := batch.mesh as CylinderMesh
	var overlap := (end - start).normalized() * radius * .5
	assert(is_equal_approx(mesh.top_radius * pose.basis.x.length(), radius))
	assert(is_equal_approx(mesh.bottom_radius * pose.basis.z.length(), radius))
	assert((pose * (Vector3.DOWN * mesh.height * .5)).distance_to(start - overlap) < .00001)
	assert((pose * (Vector3.UP * mesh.height * .5)).distance_to(end + overlap) < .00001)
