extends SceneTree

func _initialize() -> void:
	check_villas.call_deferred()

func _part(group: MultiMesh, index: int) -> Transform3D:
	if DisplayServer.get_name() == "headless":
		return group.get_meta("source_transforms")[index]
	return group.get_instance_transform(index)

func _check_hip_caps(batch: MultiMesh, slot: int) -> void:
	for end: int in [-1,1]:
		var apex := Vector3.BACK * (2.2 * end)
		for side: int in [-1,1]:
			var corner := Vector3(4.65 * side, -tan(.34)*4.25, 4.85 * end)
			var direction := apex.direction_to(corner)
			var previous := apex
			for i in 16:
				var tile := batch.get_instance_transform(slot)
				assert(tile.basis.z.normalized().dot(direction) > .9999)
				assert(tile.basis.y.y > .95 and tile.basis.determinant() > 0)
				var half := tile.basis.z * batch.mesh.get_aabb().size.z * .5
				var overlap := previous - (tile.origin - half)
				var expected := .02 if i == 0 else .04
				assert(overlap.distance_to(direction * expected) < .002)
				previous = tile.origin + half
				slot += 1
			assert(previous.distance_to(corner - direction*.20) < .002)

func _check_fence(fence: MultiMesh) -> void:
	var spans := [Vector2(-8.1, -2.60), Vector2(-.70, 3.30), Vector2(7.32, 8.45)]
	var posts := [0, 0, 0]
	for i in fence.instance_count:
		var bounds := _part(fence, i) * fence.mesh.get_aabb()
		assert(bounds.position.z >= 8.339 and bounds.end.z <= 8.501)
		var inside := false
		for j in spans.size():
			if bounds.position.x >= spans[j].x - .001 and bounds.end.x <= spans[j].y + .001:
				inside = true
				if is_zero_approx(bounds.position.y):
					posts[j] += 1
		assert(inside, "Fence obstructs an entrance or extends beyond the lot")
	assert(posts == [4, 3, 2])

func _check_veranda(game: Node3D, lot: Node3D) -> void:
	var deck: MultiMesh = lot.get_node("Veranda plinths").multimesh
	var paint: MultiMesh = lot.get_node("Veranda joinery").multimesh
	var bench: MultiMesh = lot.get_node("Garden bench metalwork").multimesh
	assert(bench.instance_count == 22 and deck.instance_count == 2)
	assert(paint.instance_count == 64)
	var beam := _part(paint, 0) * paint.mesh.get_aabb()
	var posts := 0
	for i in paint.instance_count:
		var part := _part(paint, i) * paint.mesh.get_aabb()
		if part.position.y < 2:
			assert(part.end.x <= -2.74 or part.position.x >= -.56)
		if part.size.y > 2:
			assert(is_equal_approx(part.position.y, .34))
			assert(is_equal_approx(part.end.y, beam.position.y))
			posts += 1
	assert(posts == 4)
	for i in deck.instance_count:
		var base := _part(deck, i) * deck.mesh.get_aabb()
		assert(is_equal_approx(base.end.y, .34))
		assert(not game._on_foot_clear(lot.to_global(base.get_center())))
	for i in 12:
		var point := lot.to_global(Vector3(-1.65, .34, .55 + i * .2))
		assert(game._on_foot_clear(point), "Keep the veranda entrance open")

func _check_balcony(lot: Node3D) -> void:
	var slab := lot.get_node("Balcony slab") as MeshInstance3D
	var deck := slab.transform * slab.get_aabb()
	var rails := (lot.get_node("Balcony railing") as MultiMeshInstance3D).multimesh
	var posts := 0
	var boards := 0
	for i in rails.instance_count:
		var part := _part(rails, i) * rails.mesh.get_aabb()
		assert(part.position.y >= deck.end.y - .001)
		if is_equal_approx(part.position.y, deck.end.y):
			assert(deck.grow(.001).has_point(part.get_center() - Vector3.UP * part.size.y * .5))
			assert(is_equal_approx(part.end.y, deck.end.y + .98))
			posts += 1
		elif part.size.y > .5:
			assert(is_equal_approx(part.position.y, deck.end.y + .15))
			assert(is_equal_approx(part.end.y, deck.end.y + .98))
			boards += 1
	assert(posts == 5 and boards == 30)

func _check_villa18_trim(group: MultiMesh, panes: MultiMesh, joint: float) -> void:
	assert(group.instance_count == 8 + panes.instance_count + 4 + 5)
	var belts := 0
	var corners := 0
	for i in 8:
		var part := _part(group, i) * group.mesh.get_aabb()
		if part.size.y > 5.0:
			corners += 1
		else:
			assert(is_equal_approx(part.get_center().y, joint))
			belts += 1
	assert(belts == 4 and corners == 4)
	for i in panes.instance_count:
		var pane := _part(panes, i)
		var surround := _part(group, i + 8)
		assert(is_equal_approx(pane.origin.x, surround.origin.x))
		assert(surround.basis.x.length() > pane.basis.x.length())
		assert((pane.origin - surround.origin).dot(pane.basis.z) > surround.basis.z.length() * .5)

func _check_picture_windows(lot: Node3D, panes: MultiMesh, frames: MultiMesh, sills: MultiMesh) -> void:
	var roof := lot.get_node("Single-slope metal roof") as MeshInstance3D
	var lower := _part(panes, 2)
	var upper := _part(panes, 4)
	assert(is_equal_approx(lower.origin.x, upper.origin.x))
	assert(lower.basis.x.is_equal_approx(upper.basis.x))
	assert(lower.basis.y.length() > 1.9 and upper.basis.y.length() > .8)
	var lower_cap := _part(frames, 3 * panes.instance_count + 3) * frames.mesh.get_aabb()
	var upper_sill := _part(sills, 4) * sills.mesh.get_aabb()
	assert(lower_cap.end.y < upper_sill.position.y)
	var cap := _part(frames, frames.instance_count - 1)
	var local := roof.transform.affine_inverse() * cap * frames.mesh.get_aabb()
	assert(local.end.y < roof.get_aabb().position.y)
	for i in range(2, 5):
		var glass := _part(panes, i)
		for side in 2:
			var bar := _part(frames, i * 3 + side + 1)
			assert(is_equal_approx(bar.origin.x - glass.origin.x, -1.04 if side == 0 else 1.04))
			assert(bar.basis.y.length() > glass.basis.y.length())
			assert((bar * frames.mesh.get_aabb()).position.z < glass.origin.z)
	if DisplayServer.get_name() != "headless":
		assert(panes.get_instance_custom_data(2) == panes.get_instance_custom_data(4))

func _check_garden_doors(panes: MultiMesh, frames: MultiMesh, sills: MultiMesh) -> void:
	var door := panes.instance_count - 1
	var glass := _part(panes, door)
	var casing := _part(frames, door * 3) * frames.mesh.get_aabb()
	var threshold := _part(sills, door) * sills.mesh.get_aabb()
	var landing := _part(sills, door + 1) * sills.mesh.get_aabb()
	var step := _part(sills, door + 2) * sills.mesh.get_aabb()
	assert(is_equal_approx(glass.origin.x, -1.65) and glass.basis.z.z < 0)
	assert(is_equal_approx(landing.end.y, threshold.position.y))
	assert(is_equal_approx(landing.position.z, step.end.z))
	assert(is_zero_approx(step.position.y) and is_equal_approx(step.end.y * 2, landing.end.y))
	assert(landing.size.x > casing.size.x and step.size.x > landing.size.x)
	for side in 2:
		var panel := _part(frames, 3 * panes.instance_count + side * 2) * frames.mesh.get_aabb()
		assert(panel.position.y <= threshold.end.y and panel.position.z < glass.origin.z)
		assert(panel.position.x >= casing.position.x and panel.end.x <= casing.end.x)
	if DisplayServer.get_name() != "headless":
		assert(panes.get_instance_custom_data(door) == panes.get_instance_custom_data(door - 2))

func _check_spruces(villas: Node3D) -> void:
	var count := 0
	for tree in villas.get_children():
		var boughs := tree.get_node_or_null("Spruce boughs") as MeshInstance3D
		if not boughs:
			continue
		count += 1
		assert(boughs.mesh.get_surface_count() == 1)
		assert(boughs.get_active_material(0) == villas.spruce_finish)
		var coords: PackedVector2Array = boughs.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var vertices: PackedVector3Array = boughs.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert(vertices.size() <= 2100)
		assert(coords.size() == vertices.size())
		for i in coords.size():
			assert((coords[i].x < 0.0) == (i < 24), "Only trunk vertices should exclude snow")
		var extent := boughs.mesh.get_aabb()
		assert(extent.size.y > 2.85 and extent.size.y < 3.30)
		assert(is_equal_approx(vertices[2].y, extent.end.y))
		var tips := {}
		for i in range(0, vertices.size(), 3):
			var a := vertices[i]
			assert((vertices[i + 1] - a).cross(vertices[i + 2] - a).length() > .00001)
			for k in 3:
				var point := vertices[i + k]
				assert(point.y >= 0.0 and Vector2(point.x, point.z).length() <= 1.03)
				tips[boughs.to_global(point)] = true
		var lights := 0
		for positions: PackedVector3Array in villas.bulb_positions:
			for bulb in positions:
				if tips.has(bulb):
					lights += 1
		assert(lights == 32, "Every garden spruce needs 32 bulbs attached to branch tips")
	assert(count == 4)

func check_villas() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game._start_game()
	game.traffic_data.clear()
	var villas: Node3D = game.suburban_villas
	TranslationServer.set_locale("sv")
	await process_frame
	game.map_button.pressed.emit()
	var stop: Button
	for button: Button in game.get_node("TownMap").find_children("*", "Button", true, false):
		if button.text.ends_with("Villakvarteret"):
			stop = button
			break
	if not stop:
		printerr("Villakvarteret was missing from the Swedish town map")
		quit(1)
		return
	stop.pressed.emit()
	if game.map_goal != villas.MAP_STOP or not game.route_arrows.any(func(arrow): return arrow.visible):
		printerr("Selecting Villakvarteret did not provide directions")
		quit(1)
		return
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		printerr("Selecting the villa destination did not save a checkpoint")
		quit(1)
		return
	resume.pressed.emit()
	villas = game.suburban_villas
	game.traffic_data.clear()
	if game.map_goal != villas.MAP_STOP or not game.route_arrows.any(func(arrow): return arrow.visible):
		printerr("Villa directions did not return after resuming")
		quit(1)
		return
	# The goal is in the driveway, beyond the pavement.
	game.ambulance.position = villas.MAP_STOP + Vector3.BACK * 3.6
	game.ambulance.rotation.y = 0.0
	game._update_route_arrows()
	if not game.map_goal.is_finite() or not game.route_arrows.any(func(arrow): return arrow.visible):
		printerr("Directions ended at the pavement instead of the driveway")
		quit(1)
		return
	game.map_button.pressed.emit()
	var chart: Control = game.get_node("TownMap").get_child(0).get_child(0)
	if chart.route_preview.size() != 2 or not chart.route_preview[0].is_equal_approx(chart.player):
		printerr("The town map route doubled back at the driveway")
		quit(1)
		return
	game.get_node("TownMap").hide()
	game.ambulance.position = villas.MAP_STOP
	game._update_route_arrows()
	if game.map_goal.is_finite():
		printerr("Directions continued after reaching the villa driveway")
		quit(1)
		return
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	villas = game.suburban_villas
	game.traffic_data.clear()
	if game.map_goal.is_finite() or not game.ambulance.position.is_equal_approx(villas.MAP_STOP):
		printerr("Resuming after arrival should restore the parked position without directions")
		quit(1)
		return
	var driveways := get_nodes_in_group("villa_driveways")
	var parked := get_nodes_in_group("villa_resident_cars")
	var residents := get_nodes_in_group("villa_residents")
	if driveways.size() != 4 or parked.size() != 2 or residents.size() != 2:
		printerr("Expected four villa driveways, two parked cars and two residents")
		quit(1)
		return
	var sidewalk_entries := get_nodes_in_group("villa_driveway_crossings")
	assert(sidewalk_entries.size() == driveways.size())
	for i in driveways.size():
		var driveway := driveways[i] as MeshInstance3D
		var sidewalk := sidewalk_entries[i] as MeshInstance3D
		var drive := driveway.global_transform * driveway.get_aabb()
		var walk := sidewalk.global_transform * sidewalk.get_aabb()
		assert(absf(drive.end.z - walk.position.z) < .001)
		assert(absf(drive.position.x - walk.position.x) < .001 and absf(drive.end.x - walk.end.x) < .001)
		assert(absf(walk.end.z - (game.tram.NORTH - game.TRAM_AVENUE_HALF)) < .001)
		assert(walk.end.y < .03 and game._surface_height(walk.position.x - .10, walk.get_center().z) > .06)
	_check_spruces(villas)
	var paints: Array[Color] = []
	for number in [12, 14, 16, 18]:
		var lot := game.suburban_villas.get_node_or_null("Villa %d" % number) as Node3D
		if lot == null:
			printerr("Missing villa entrance at house ", number)
			quit(1)
			return
		if number == 14:
			_check_balcony(lot)
			_check_veranda(game, lot)
		if number != 16:
			var joints: MultiMesh = lot.get_node("Chimney mortar joints").multimesh
			var chimney := lot.get_node("Brick chimney") as MeshInstance3D
			assert(joints.instance_count == 6)
			for j in joints.instance_count:
				var joint := _part(joints, j) * joints.mesh.get_aabb()
				assert(is_equal_approx(joint.get_center().y, chimney.position.y - .12 + .138 * j))
				assert(joint.has_point(Vector3(chimney.position.x, joint.get_center().y, chimney.position.z)))
		_check_fence((lot.get_node("Garden fence") as MultiMeshInstance3D).multimesh)
		var wall := lot.get_node("Painted timber walls") as MeshInstance3D
		var boards := wall.material_override as ShaderMaterial
		assert(boards and boards.shader == preload("res://environment/villa_boards.gdshader"))
		var gable_count := 0
		for head: MeshInstance3D in lot.find_children("*", "MeshInstance3D", false, false):
			if head.mesh is ArrayMesh and head.material_override == boards:
				var vertices := head.mesh.get_faces()
				var normal := Plane(vertices[0], vertices[1], vertices[2]).normal
				assert(normal.z > .999 if is_zero_approx(vertices[0].z) else normal.z < -.999)
				gable_count += 1
		assert(gable_count == (0 if number == 14 else 2))
		assert(lot.find_children("*laps*", "MultiMeshInstance3D", false, false).is_empty())
		if number in [16, 18]:
			var first := .49 if number == 16 else 3.31
			var step := .19 if number == 16 else .23
			assert(is_equal_approx(boards.get_shader_parameter("course"), step))
			assert(is_equal_approx(boards.get_shader_parameter("first_lap"), first))
			var origin: Vector3 = boards.get_shader_parameter("origin")
			assert(is_equal_approx(origin.y, lot.global_position.y))
		var panes := (lot.get_node("Window panes") as MultiMeshInstance3D).multimesh
		var flank := (lot.get_node("Side glazing") as MultiMeshInstance3D).multimesh
		assert(flank.instance_count == (4 if number in [14, 18] else 2))
		assert(flank.mesh is QuadMesh and flank.mesh.material == villas.window_glass)
		var casings := lot.find_children("Side window frame and sill*", "MeshInstance3D", false, false)
		assert(casings.size() == flank.instance_count)
		for casing: MeshInstance3D in casings:
			assert(casing.mesh.get_faces().size() == (96 if number == 18 else 72) * 3)
		for i in flank.instance_count:
			var side_pane := _part(flank, i)
			assert(side_pane.basis.z.x * signf(side_pane.origin.x + 1.65) > .999)
			if number == 18:
				var backing := _part(lot.get_node("Sage timber trim").multimesh, 8 + panes.instance_count + i)
				assert(backing.basis.x.length() > side_pane.basis.x.length() + .23)
				assert((side_pane.origin - backing.origin).dot(side_pane.basis.z) > backing.basis.z.length() * .5)
		if number == 18:
			var trim := lot.get_node("Sage timber trim") as MultiMeshInstance3D
			_check_villa18_trim(trim.multimesh, panes, boards.get_shader_parameter("first_lap"))
		var frames := (lot.get_node("Window frames") as MultiMeshInstance3D).multimesh
		var sills := (lot.get_node("Window sills") as MultiMeshInstance3D).multimesh
		if number == 16:
			var steel := lot.get_node("Single-slope metal roof") as MeshInstance3D
			assert(steel.material_override.get_shader_parameter("coated_steel"))
			assert(steel.mesh.get_surface_count() == 1)
			var vertices: PackedVector3Array = steel.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var edges := {}
			for point in vertices:
				if point.y > .13:
					var z := roundi(point.z * 1000)
					edges[z] = int(edges.get(z, 0)) | (1 if point.x < -5.5 else (2 if point.x > 5.5 else 0))
			assert(edges.size() == 30)
			for mask in edges.values():
				assert(mask == 3)
		if number == 14:
			var hip := lot.get_node("Hipped tile roof") as MeshInstance3D
			var normals: PackedVector3Array = hip.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
			assert(normals.size() == 18)
			for i in range(0, normals.size(), 3):
				assert(normals[i].y > .8 and normals[i].y < .98)
				assert(normals[i].dot(normals[i + 1]) > .9999)
				assert(normals[i].dot(normals[i + 2]) > .9999)
		var ridge := lot.get_node_or_null("Ridge caps") as MultiMeshInstance3D
		assert(is_instance_valid(ridge) == (number in [14,18]))
		if ridge:
			var batch := ridge.multimesh
			var span := 4.4 if number == 14 else 8.96
			var straight := roundi(span / .34)
			assert(batch.instance_count == straight + (64 if number == 14 else 0))
			assert(is_equal_approx(batch.mesh.get_aabb().size.z - span / straight, .04))
			assert(not ridge.material_override.get_shader_parameter("tiled"))
			var junctions := ridge.get_node_or_null("Three-way hip caps") as MultiMeshInstance3D
			assert(is_instance_valid(junctions) == (number == 14))
			if junctions:
				var pair := junctions.multimesh
				assert(pair.instance_count == 2 and junctions.material_override == ridge.material_override)
				assert(junctions.visibility_range_end == ridge.visibility_range_end)
				assert(pair.mesh.get_aabb().end.y > .167)
				var normals: PackedVector3Array = pair.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
				assert(normals[0].y > .99)
				assert(batch.instance_count * batch.mesh.get_faces().size() + 2 * pair.mesh.get_faces().size() < 77 * 38 * 3)
				if DisplayServer.get_name() != "headless":
					for i in 2:
						var pose := pair.get_instance_transform(i)
						var outward := Vector3.BACK if i == 0 else Vector3.FORWARD
						assert(pose.origin.is_equal_approx(outward * span * .5))
						assert(pose.basis.z.dot(outward) > .9999)
			else:
				assert(batch.mesh.get_faces().size() == 38 * 3)
			var faces := batch.mesh.get_faces()
			for i in range(0,60,3):
				var normal := (faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
				assert(normal.y > 0.0)
			if DisplayServer.get_name() != "headless":
				var bounds := batch.get_aabb()
				assert(absf(bounds.get_center().z) < .001)
				if number == 18:
					assert(absf(bounds.size.z - span - .04) < .001)
				else:
					_check_hip_caps(batch, straight)
		var counts := {12: 5, 14: 8, 16: 5, 18: 10}
		assert(panes.instance_count == counts[number])
		assert(panes.mesh is QuadMesh and panes.use_custom_data)
		assert(panes.mesh.material == game.ward_glass)
		assert(game.ward_glass.shader == preload("res://environment/ward_glass.gdshader"))
		assert(frames.instance_count == panes.instance_count * 3 + {14: 16, 16: 12, 18: 5}.get(number, 0))
		assert(sills.instance_count == panes.instance_count + (2 if number == 18 else 0))
		if number == 16:
			_check_picture_windows(lot, panes, frames, sills)
		if number == 18:
			_check_garden_doors(panes, frames, sills)
		var rear := 0
		for i in panes.instance_count:
			var pane := _part(panes, i)
			var frame := _part(frames, i * 3)
			var sill := _part(sills, i)
			var facing := signf(pane.origin.z)
			if DisplayServer.get_name() != "headless":
				var garden: bool = number == 16 and facing < 0
				assert(panes.get_instance_custom_data(i).b == float(garden))
			if facing < 0:
				rear += 1
				if number in [14, 16]:
					var offset := 3 * panes.instance_count + (rear - 1) * 4
					var sash := frame * frames.mesh.get_aabb()
					var ledge := sill * sills.mesh.get_aabb()
					for side in 2:
						var jamb := _part(frames, offset + side) * frames.mesh.get_aabb()
						assert(is_equal_approx(jamb.position.y, ledge.end.y))
						assert(is_equal_approx(jamb.end.x if side == 0 else jamb.position.x,
							sash.position.x if side == 0 else sash.end.x))
					var head := _part(frames, offset + 2) * frames.mesh.get_aabb()
					var cap := _part(frames, offset + 3)
					assert(is_equal_approx(head.position.y, sash.end.y))
					assert(cap.basis.z.y > 0 and cap.basis.x.length() > head.size.x)
					assert((cap * Vector3(0, 0, -.5)).z < head.position.z)
				assert(is_equal_approx(pane.origin.z, wall.get_aabb().position.z + wall.position.z - .138))
			assert(is_equal_approx((pane.origin.z - frame.origin.z) * facing, .078))
			assert(pane.basis.z.is_equal_approx(Vector3.BACK * facing))
			assert(pane.basis.determinant() > 0.0)
			assert(is_equal_approx(sill.origin.y, frame.origin.y - frame.basis.y.length() * .5))
		assert(rear == {14: 4, 16: 3, 18: 5}.get(number, 2))
		var door := lot.get_node("Front door") as MeshInstance3D
		var glazed := false
		for surface in door.mesh.get_surface_count():
			var finish := door.get_active_material(surface) as StandardMaterial3D
			if finish == villas.window_glass:
				glazed = true
			if door.mesh.surface_get_material(surface).resource_name == "Paint" and finish.albedo_color not in paints:
				paints.append(finish.albedo_color)
		if not glazed:
			printerr("Missing shared day/night glazing at ", lot.name)
			quit(1)
			return
		var steps := lot.find_children("*", "MeshInstance3D", false, false).filter(func(part: MeshInstance3D) -> bool:
			return part.mesh is BoxMesh and is_equal_approx(part.position.x, door.position.x) \
				and is_equal_approx(part.mesh.size.x, 2.18) and is_equal_approx(part.mesh.size.y, .12)
		)
		if steps.size() != 3:
			printerr("Expected three entrance treads at ", lot.name)
			quit(1)
			return
		steps.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.y < b.position.y)
		var lower := steps.front() as MeshInstance3D
		var upper := steps.back() as MeshInstance3D
		var foot := lower.to_global(Vector3(0, 0, lower.get_aabb().end.z + .08))
		var grade: float = game._foot_height(foot.x, foot.z)
		var lower_top := lower.to_global(Vector3.UP * lower.get_aabb().end.y).y
		var upper_top := upper.to_global(Vector3.UP * upper.get_aabb().end.y).y
		var threshold := door.to_global(Vector3.UP * door.get_aabb().position.y).y
		if absf(lower_top - grade) > .20 or absf(upper_top - threshold) > .001:
			printerr("Villa entrance steps do not meet the approach and door: ", lot.name, " ", [grade, lower_top, upper_top, threshold])
			quit(1)
			return
	if paints.size() != 4:
		printerr("Expected four distinct villa door finishes")
		quit(1)
		return
	for index in [1, 3]:
		var driveway := driveways[index] as MeshInstance3D
		var bounds := driveway.global_transform * driveway.get_aabb()
		var x := bounds.get_center().x
		game.ambulance.position = Vector3(x, game._surface_height(x, -54.1), -54.1)
		game.ambulance.rotation.y = 0.0
		game.speed = 0.0
		game.mouse_gas = true
		for frame in 220:
			game._drive(1.0 / 60.0)
			if game.ambulance.position.z < bounds.get_center().z:
				break
		if game.ambulance.position.z >= bounds.get_center().z:
			printerr("Could not drive from the street into the free driveway at ", x)
			quit(1)
			return
	for car: Node3D in parked:
		var local_bounds: AABB = game._model_bounds(car, car)
		var bounds := car.global_transform * local_bounds
		var x := bounds.get_center().x
		var start_z := -54.1
		game.ambulance.position = Vector3(x, game._surface_height(x, start_z), start_z)
		game.ambulance.rotation.y = 0.0
		game.speed = 0.0
		for frame in 240:
			game._drive(1.0 / 60.0)
		var bumper: float = game.ambulance.position.z - game.front_reach
		if bumper < bounds.end.z - .03 or bumper > bounds.end.z + .65 or absf(game.speed) > .01:
			printerr("Player vehicle did not stop at the parked car: ", bumper, " vs ", bounds.end.z)
			quit(1)
			return
		var foot := Vector3(x, game._foot_height(x, bounds.get_center().z), bounds.get_center().z)
		if game._on_foot_clear(foot):
			printerr("The player could walk through a parked car")
			quit(1)
			return
	game.mouse_gas = false
	var resident := residents[0] as Node3D
	var start := resident.position
	for frame in 60:
		game._update_pedestrians(1.0 / 60.0)
	if resident.position.distance_to(start) < .50:
		printerr("A resident did not walk along the pavement")
		quit(1)
		return
	game.time_mode = 1
	game.weather.season = 4
	game.weather.snow = .85
	game._update_daylight(0)
	assert(game.ward_glass.get_shader_parameter("night") > .85)
	if villas.window_glass.emission_energy_multiplier < .9 or not villas.winter_trim.visible or villas.flower_heads.visible or villas.bulb_finishes[0].emission_energy_multiplier < 1.5:
		printerr("The gardens did not switch to winter evening decorations")
		quit(1)
		return
	assert(is_equal_approx(villas.spruce_finish.get_shader_parameter("snow_cover"), .85))
	villas.update_lights(true, 1.0, .35)
	assert(is_equal_approx(villas.spruce_finish.get_shader_parameter("snow_cover"), .35))
	villas.update_lights(true, 1.0, .85)
	assert(villas.ridge_finishes.size() == 2)
	for cap in villas.ridge_finishes:
		assert(cap.shader == preload("res://environment/villa_roof.gdshader"))
		assert(cap.get_shader_parameter("roof_color") in [villas.ROOFING[1], villas.ROOFING[3]])
		assert(is_equal_approx(cap.get_shader_parameter("snow_cover"), .85))
	if villas.roof_finishes.size() != 4:
		printerr("Expected one roof finish per villa")
		quit(1)
		return
	for index in villas.roof_finishes.size():
		var finish: ShaderMaterial = villas.roof_finishes[index]
		var culled := finish.shader == preload("res://environment/villa_closed_roof.gdshader")
		assert(culled == (index >= 2 and RenderingServer.get_current_rendering_method() == "gl_compatibility"))
		if finish.get_shader_parameter("tiled") != (index in [1, 3]):
			printerr("Tile relief must only cover the roofs of villas 14 and 18")
			quit(1)
			return
		if not is_equal_approx(float(finish.get_shader_parameter("snow_cover")), .85):
			printerr("A villa roof did not receive snow coverage")
			quit(1)
			return
	game.time_mode = 0
	game.weather.season = 2
	game.weather.snow = 0.0
	game._update_daylight(0)
	assert(game.ward_glass.get_shader_parameter("night") < .12)
	assert(is_zero_approx(villas.spruce_finish.get_shader_parameter("snow_cover")))
	if not is_zero_approx(villas.window_glass.emission_energy_multiplier) or villas.winter_trim.visible or not villas.flower_heads.visible:
		printerr("The gardens did not switch back to summer")
		quit(1)
		return
	print("Four villa driveways, two free approaches, two solid parked cars and both seasonal displays passed.")
	game._finish_quit(false)
