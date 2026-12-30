extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	root.get_node("ThemeMusic").leave_menu(true)
	game.set_process(false)
	game.set_physics_process(false)
	var museum := game.get_node("Rymdhamnen") as Node3D
	_check_entrance_markers(game, museum)
	_check_gallery(game, museum)
	var outlets := museum.find_children("Open outlet shoe", "MeshInstance3D", true, false)
	assert(outlets.size() == 4)
	for outlet: MeshInstance3D in outlets:
		var pipe := outlet.get_parent() as Node3D
		var vertical := pipe.get_node("Rectangular rainwater pipe") as MeshInstance3D
		var collar := outlet.transform * outlet.get_aabb()
		assert(collar.intersects(vertical.transform * vertical.get_aabb()))
		assert(outlet.basis.x.x * signf(pipe.position.x) > .99)
		assert(collar.position.y > 0 and absf(pipe.position.x) + .365 < 22.11)
		var path := museum.to_global(Vector3(signf(pipe.position.x) * 23.3, 0, pipe.position.z))
		path.y = game._foot_height(path.x, path.z)
		assert(game._on_foot_clear(path) and game._feet_supported(path))
		var faces := outlet.mesh.get_faces()
		assert(not faces.is_empty())
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.segment_intersects_triangle(Vector3(.45,.21,0), Vector3(.26,.21,0),
				faces[i], faces[i + 1], faces[i + 2])
			assert(hit == null, "Keep the outlet throat open")
	var rear := museum.find_child("Back wall", true, false) as MeshInstance3D
	var painted := rear.material_override as ShaderMaterial
	var skin := museum.find_child("Rear closed gable", true, false).material_override as ShaderMaterial
	assert(painted != skin and painted.shader == skin.shader)
	assert(painted.get_shader_parameter("painted") and not skin.get_shader_parameter("painted"))
	assert(painted.get_shader_parameter("mural") == preload("res://environment/orbiter_mural.svg"))
	assert(rear.get_aabb().size.is_equal_approx(Vector3(42.7, 19, .44)))
	assert(rear.global_basis.z.normalized().dot(Vector3.BACK) > .999)
	assert(rear.global_basis.get_scale().is_equal_approx(Vector3.ONE * .8))
	assert(skin and skin.shader == preload("res://environment/hangar_cladding.gdshader"))
	var original := preload("res://environment/rymdhamnen.glb").instantiate()
	for label in ["Entrance closed gable", "Rear closed gable"]:
		var panel := museum.find_child(label, true, false) as MeshInstance3D
		var imported := original.find_child(label, true, false) as MeshInstance3D
		assert(panel.material_override == skin and panel.mesh.get_faces() == imported.mesh.get_faces())
		var arrays := panel.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, indices.size(), 3):
			var plane := Plane(vertices[indices[i]], vertices[indices[i + 1]], vertices[indices[i + 2]])
			for j in 3:
				assert(plane.normal.dot(normals[indices[i + j]]) > .9999, "Keep metal folds aligned across each gable")
	original.free()
	assert(museum.find_children("*gable standing seam*", "MeshInstance3D", true, false).is_empty())
	var fascia := museum.find_child("Front fascia", true, false).material_override as ShaderMaterial
	assert(fascia and fascia.shader == preload("res://environment/hangar_fascia.gdshader"))
	var piers := museum.find_children("Clerestory wall *pier*", "MeshInstance3D", true, false)
	assert(piers.size() == 16)
	for pier: MeshInstance3D in piers:
		assert(pier.material_override == skin)
	assert(museum.find_children("Clerestory glass pane*", "MeshInstance3D", true, false).size() == 42)
	verify_instances(museum, "Roof truss vertical web*", "Truss vertical web ", 7, 9)
	verify_instances(museum, "Roof truss gusset plate*", "Truss plates ", 9, 28)
	verify_instances(museum, "Clerestory mullion*", "Clerestory mullion group ", 2, 28)
	verify_instances(museum, "Clerestory channel frame*", "Clerestory channel frame group ", 2, 14)
	var orbiter := museum.find_child("Orbiter 103", true, false) as Node3D
	var floor := museum.find_child("Hangar floor", true, false) as MeshInstance3D
	if not orbiter or not floor or not orbiter.is_visible_in_tree():
		fail("The hangar must display the parked orbiter on its floor.")
		return
	var floor_bounds := floor.global_transform * floor.get_aabb()
	var tug := museum.get_node("Aircraft towing tractor") as Node3D
	var wheels := tug.find_children("Wheel*", "MeshInstance3D", true, false)
	assert(wheels.size() == 4)
	var tug_bounds := AABB(tug.global_position, Vector3.ZERO)
	for part: MeshInstance3D in tug.find_children("*", "MeshInstance3D", true, false):
		var box := part.global_transform * part.get_aabb()
		tug_bounds = tug_bounds.merge(box)
		if part in wheels:
			assert(absf(box.position.y - floor_bounds.end.y) < .005)
	assert(tug_bounds.size.distance_to(Vector3(2.98,1.755,8.83)) < .01)
	assert(not game._on_foot_clear(tug.global_position))
	var tires := orbiter.find_children("*gear rounded tire*", "MeshInstance3D", true, false)
	if tires.size() != 6:
		fail("The parked orbiter must stand on all six landing-gear tires.")
		return
	for tire: MeshInstance3D in tires:
		var bounds := tire.global_transform * tire.get_aabb()
		var contact := Vector3(bounds.get_center().x, floor_bounds.end.y - .005, bounds.get_center().z)
		if not floor_bounds.has_point(contact) or absf(bounds.position.y - floor_bounds.end.y) > .05:
			fail("Landing gear must meet the hangar floor: %s." % tire.name)
			return
	var shuttle_bounds: AABB = (museum.global_transform.affine_inverse() * orbiter.global_transform) * game._model_bounds(orbiter, orbiter)
	var exhibit := Rect2(-13.1,-19.0,26.2,38.5)
	var footprint := Rect2(Vector2(shuttle_bounds.position.x,shuttle_bounds.position.z), Vector2(shuttle_bounds.size.x,shuttle_bounds.size.z))
	if not exhibit.grow(-.75).encloses(footprint):
		fail("The orbiter should be clear of the display barrier on all sides.")
		return
	for side: int in [-1, 1]:
		for z in range(-20,21):
			var point := museum.to_global(Vector3(side * 15.0,0,z))
			point.y = game._foot_height(point.x,point.z)
			if not game._on_foot_clear(point):
				fail("The passage beside the orbiter is obstructed at %s." % point)
				return
		var rail := museum.to_global(Vector3(side * 13.1,0,4))
		rail.y = game._foot_height(rail.x,rail.z)
		if game._on_foot_clear(rail):
			fail("The visible side rail does not stop visitors.")
			return
	for z in [-20.5, 21.0]:
		for x in range(-15,16):
			var point := museum.to_global(Vector3(x,0,z))
			point.y = game._foot_height(point.x,point.z)
			if not game._on_foot_clear(point):
				fail("The passage around the nose or tail is obstructed at %s." % point)
				return
	var marquee := museum.find_child("Entrance marquee",true,false) as MeshInstance3D
	var back := museum.find_child("Back wall",true,false) as MeshInstance3D
	if marquee == null or back == null or museum.to_local(marquee.global_position).z >= 0 or museum.to_local(back.global_position).z <= 0:
		fail("The model entrance must face the museum forecourt, opposite the back wall.")
		return
	for side in [-1, 1]:
		for seam in [-26.14, 26.13]:
			for offset in [-.10, 0.0, .10]:
				var corner := museum.to_global(Vector3(side * 21.3, 0.0, seam + offset))
				corner.y = game._foot_height(corner.x, corner.z)
				if game._on_foot_clear(corner):
					fail("The hangar wall joints must block walking at each corner.")
					return

	var approach := museum.to_local(game.SpaceMuseum.MAP_STOP)
	for z in range(-32,-22):
		var point := museum.to_global(Vector3(approach.x,0,z))
		point.y = game._foot_height(point.x,point.z)
		if not game._on_foot_clear(point):
			fail("The path from the map stop into the hangar is blocked at %s." % point)
			return
	var drain := museum.get_node_or_null("Hangar entrance trench drain") as Node3D
	if not drain:
		fail("The entrance is missing its threshold drain.")
		return
	var ribs := drain.get_node_or_null("Trench drain iron grate ribs") as MultiMeshInstance3D
	if not ribs or ribs.multimesh.instance_count != 132:
		fail("The cast grate should cover all twelve drain panels.")
		return
	for x in [-5.0, 0.0, 5.0]:
		var crossing := museum.to_global(Vector3(x, 0, -27.54))
		var grade: float = game._foot_height(crossing.x, crossing.z)
		var grate_top := museum.to_global(Vector3(x, -.013, -27.54)).y
		if absf(grade - grate_top) > .005 or not game._on_foot_clear(Vector3(crossing.x, grade, crossing.z)):
			fail("The grate must sit flush across the entrance path.")
			return
	var main_doors := museum.find_children("Open main gear door*", "MeshInstance3D", true, false)
	var main_hinges := museum.find_children("Main gear door hinge pin*", "MeshInstance3D", true, false)
	var exhibit_tires := museum.find_children("*gear rounded tire*", "MeshInstance3D", true, false)
	if main_doors.size() != 2 or main_hinges.size() != 4 or exhibit_tires.size() != 6:
		fail("The exhibit needs both main gear doors, four hinge pins and six tires.")
		return
	var exhibition_floor := museum.find_child("Hangar floor", true, false) as MeshInstance3D
	var floor_height := (exhibition_floor.global_transform * exhibition_floor.get_aabb()).end.y
	for tire: MeshInstance3D in exhibit_tires:
		var bounds := tire.global_transform * tire.get_aabb()
		if absf(bounds.position.y - floor_height) > .02:
			fail("A landing gear tire does not touch the exhibition floor.")
			return
	var back_position := back.global_position
	back_position.y = game._foot_height(back_position.x,back_position.z)
	if game._on_foot_clear(back_position):
		fail("The back wall does not block the player.")
		return

	var facade := museum.find_children("Entrance clear glass bay*", "MeshInstance3D", true, false)
	if facade.size() != 24:
		fail("The two entrance wings need 24 glazed panels.")
		return
	for pane: MeshInstance3D in facade:
		var glazing := pane.get_active_material(0) as BaseMaterial3D
		if glazing.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED or glazing.albedo_color.a > .5:
			fail("The entrance glass should be transparent.")
			return

	var gallery_surfaces := museum.find_children("Gallery stair tread*", "MeshInstance3D", true, false)
	gallery_surfaces.append(museum.find_child("Overlook deck",true,false))
	if gallery_surfaces.size() != 31 or gallery_surfaces.back() == null:
		fail("The gallery needs a deck and 30 stair treads.")
		return
	for surface: MeshInstance3D in gallery_surfaces:
		var bounds := surface.get_aabb()
		var point := surface.to_global(bounds.get_center() + Vector3.UP*bounds.size.y*.5)
		if absf(game._foot_height(point.x,point.z) - point.y) > .05:
			fail("The player surface is misaligned with the visible %s." % surface.name)
			return
	_walk_gallery(game, museum)
	print("Rymdhamnen's entrance, walkable route, glass, threshold drain and gallery surfaces verified.")
	for player in game.find_children("*", "AudioStreamPlayer", true, false) + game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	await create_timer(.10).timeout
	game.queue_free()
	await process_frame
	quit(0)

func _walk_gallery(game: Node3D, museum: Node3D) -> void:
	game.walker.position = museum.to_global(Vector3(-18.32, 0, -9.5))
	for leg in 4:
		if leg == 2:
			game.walker.position = museum.to_global(Vector3(-14.4, 0, 8))
		elif leg == 3:
			game.walker.position = museum.to_global(Vector3(-19.0, 0, 2.2))
		game.walker.rotation.y = [0.0, PI, -PI / 2, PI][leg]
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		var rise := 0.0
		for frame in (740 if leg < 2 else 85):
			var previous: float = game.walker.position.y
			game._walk(1.0 / 60)
			rise = maxf(rise, absf(game.walker.position.y - previous))
			if leg == 1 and museum.to_local(game.walker.position).z <= -9.2:
				break
		Input.action_release("ui_up")
		var at := museum.to_local(game.walker.position)
		print("Gallery leg ", leg, " ", at, " rise ", rise)
		assert(rise < .22)
		match leg:
			0: assert(at.z > 20 and at.z < 20.94 and absf(at.y - 6.22) < .02)
			1: assert(at.z <= -9.2 and absf(at.y) < .05)
			2: assert(at.x < -17 and absf(at.y) < .05)
			3: assert(at.z > .35 and at.z < 1 and absf(at.y) < .05)

func _check_gallery(game: Node3D, museum: Node3D) -> void:
	var rails: MultiMesh = museum.get_node("Orbiter rails").multimesh
	var plates: MultiMesh = museum.get_node("Orbiter base plates").multimesh
	assert(rails.instance_count == 42 and plates.instance_count == 34)
	var edges: MultiMesh = museum.get_node("Gallery safety yellow").multimesh
	assert(edges.instance_count == 32)
	for group in [edges, museum.get_node("Gallery steel").multimesh]:
		var finish := group.mesh.material as StandardMaterial3D
		assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
	var previous := 0.0
	for i in 30:
		var step := Vector3(-18.32, .23 + i * .199, -8.2 + i * .287)
		var marking: Transform3D = edges.get_meta("source_transforms")[i] if DisplayServer.get_name() == "headless" else edges.get_instance_transform(i)
		var stripe := marking * edges.mesh.get_aabb()
		assert(absf(stripe.position.y - step.y) < .002)
		assert(stripe.position.z >= step.z - .17 and stripe.end.z < step.z - .10)
		var point := museum.to_global(step)
		var y: float = game._foot_height(point.x, point.z, previous)
		assert(game._on_foot_clear(point) and absf(point.y - y) < .005)
		assert(y > previous and y - previous < .20)
		previous = y
		for side in [-1, 1]:
			assert(not game._on_foot_clear(museum.to_global(step + Vector3.RIGHT * side * 1.30)))
	for i in 40:
		var z := .65 + .5 * i
		var point := museum.to_global(Vector3(-18.32, 6.22, z))
		assert(game._on_foot_clear(point) and absf(point.y - game._foot_height(point.x, point.z, previous)) < .005)
		assert(absf(game._foot_height(point.x, point.z, 0.0)) < .005)
		previous = point.y
		for x in [-20.50, -15.75]:
			assert(not game._on_foot_clear(museum.to_global(Vector3(x, 6.22, z))))
		var aisle := museum.to_global(Vector3(-15, 0, z))
		assert(game._foot_height(aisle.x, aisle.z) < .1 and game._on_foot_clear(aisle))
	for z in [1.0, 20.0]:
		assert(not game._on_foot_clear(museum.to_global(Vector3(-17.73, 0, z))))
	for x in [-19.9, -18.3, -16.3]:
		assert(not game._on_foot_clear(museum.to_global(Vector3(x, 6.22, 20.94))))
	for x in [-20.1, -16.3]:
		assert(not game._on_foot_clear(museum.to_global(Vector3(x, 6.22, -.94))))

func fail(message: String) -> void:
	printerr(message)
	quit(1)

func verify_instances(museum: Node3D, pattern: String, prefix: String,
		group_count: int, per_group: int) -> void:
	var source := preload("res://environment/rymdhamnen.glb").instantiate()
	var originals := source.get_node("Rymdhamnen").find_children(pattern, "MeshInstance3D", false, false)
	var groups := museum.find_children(prefix + "*", "MultiMeshInstance3D", true, false)
	assert(originals.size() == group_count * per_group and groups.size() == group_count)
	assert(museum.find_children(pattern, "MeshInstance3D", true, false).is_empty())
	var positions := {}
	# The dummy renderer returns identity for every MultiMesh transform.
	var readback := DisplayServer.get_name() != "headless"
	for group: MultiMeshInstance3D in groups:
		var grid := group.multimesh
		assert(grid.instance_count == per_group and group.is_visible_in_tree())
		assert(group.get_parent().name == "Rymdhamnen")
		if not readback:
			continue
		for i in grid.instance_count:
			var pose := grid.get_instance_transform(i)
			assert(not positions.has(pose))
			positions[pose] = group
	for part: MeshInstance3D in originals:
		var station := roundi(part.position.z)
		if pattern == "Roof truss vertical web*":
			station = roundi(part.position.x)
		elif pattern.begins_with("Clerestory"):
			station = int(part.position.x > 0)
		var group := museum.find_child(prefix + str(station), true, false) as MultiMeshInstance3D
		assert(group != null)
		if readback:
			assert(positions.get(part.transform) == group)
			positions.erase(part.transform)
		assert(group.layers == part.layers and group.cast_shadow == part.cast_shadow)
		assert(group.lod_bias == part.lod_bias)
		var mesh := group.multimesh.mesh
		assert(mesh.get_surface_count() == 1 and part.mesh.get_surface_count() == 1)
		assert(mesh.surface_get_material(0) == part.get_active_material(0))
		var grouped := mesh.surface_get_arrays(0)
		var original := part.mesh.surface_get_arrays(0)
		# Godot packs the frame tangent basis with small rounding differences.
		# Compare the remaining attributes exactly.
		if pattern != "Roof truss gusset plate*":
			for channel in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]:
				assert(grouped[channel].size() == original[channel].size())
				for i in original[channel].size():
					var delta: Variant = grouped[channel][i] - original[channel][i]
					var distance: float = delta.length() if delta is Vector3 else absf(delta)
					assert(distance < .00012)
				grouped[channel] = null
				original[channel] = null
		assert(grouped == original)
	assert(positions.is_empty())
	source.free()

func _check_entrance_markers(game: Node, museum: Node3D) -> void:
	for side: int in [-1, 0, 1]:
		var signs := museum.get_node("Entrance markers %d" % side) as MeshInstance3D
		assert(signs.mesh.get_surface_count() == 1 and signs.mesh.get_faces().size() == 56 * 3)
		var enamel := signs.mesh.surface_get_material(0) as StandardMaterial3D
		assert(enamel.albedo_texture == preload("res://environment/hangar_marker.svg"))
		var data := signs.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var fronts := [0, 0]
		for i in vertices.size():
			var p := vertices[i]
			var front := is_equal_approx(p.z, 26.63) if side == 0 else is_equal_approx(p.x * side, 21.625)
			if not front:
				continue
			# U increases along the arrow, along the east, rear and west walks.
			var along := p.x if side == 0 else -side * p.z
			var center := signf(along) * 12.0
			assert(absf(uv[i].x - (.5 + (along - center) / 4.0)) < .001)
			assert(absf(uv[i].y - (.5 - (p.y - 3.2) / 1.6)) < .001)
			fronts[int(along > 0)] += 1
		assert(fronts[0] >= 8 and fronts[1] >= 8)
	var walks: Array[Rect2] = []
	for path in museum.get_children():
		if path.is_in_group("pedestrian_only_pavement"):
			var bounds: AABB = path.transform * path.get_aabb()
			assert(is_equal_approx(bounds.end.y, -.012) and path.material_override == game.sidewalk_finish)
			walks.append(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z))
	assert(walks.size() == 4)
	var route := [Vector2(-23.3, -18.9), Vector2(-23.3, 28), Vector2(23.3, 28),
		Vector2(23.3, -25.15), Vector2(23.3, -27.5), Vector2(15, -27.5),
		Vector2(15, -29), Vector2(0, -29)]
	for segment in range(1, route.size()):
		var start: Vector2 = route[segment - 1]
		var finish: Vector2 = route[segment]
		var count := ceili(start.distance_to(finish) * 2)
		for i in range(count + 1):
			var at := start.lerp(finish, float(i) / count)
			if segment <= 3:
				assert(walks.any(func(walk: Rect2): return walk.has_point(at)), str(at))
			var point := museum.to_global(Vector3(at.x, 0, at.y))
			point.y = game._foot_height(point.x, point.z)
			assert(game._feet_supported(point) and game._on_foot_clear(point), str(point))
			assert(absf(point.y + .0096) < .005, str(point))
