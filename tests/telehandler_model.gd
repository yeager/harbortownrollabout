extends SceneTree

const Model := preload("res://environment/telehandler_model.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var machine := Node3D.new()
	game.add_child(machine)
	var parts := Model.new().build(machine, game.work_vehicle_yard)
	if parts.steering_knuckles.size() != 4 or not machine.get_node_or_null("Rounded engine cover") is MeshInstance3D:
		printerr("Telehandler wheels or Bob engine cover missing")
		quit(1)
		return
	var cab := machine.get_node("Operator cab") as Node3D
	var pedestal := cab.get_node("Column pedestal") as MeshInstance3D
	var support := pedestal.transform * pedestal.get_aabb()
	var dash := cab.get_node("Dashboard") as MeshInstance3D
	assert(is_equal_approx(support.position.y, 1.165))
	assert(support.intersects(dash.transform * dash.get_aabb()))
	var rim := parts.steering_wheel.get_node("Steering rim") as MeshInstance3D
	assert(rim.mesh.get_faces().size() <= 384 * 3)
	assert(parts.seat == cab.get_node("Seat cushion"))
	assert(parts.seat.position.is_equal_approx(Vector3(0,1.43,.27)))
	var support_top := 0.0
	for label in ["Cab floor", "Seat plinth", "Suspension core", "Seat pan", "Seat cushion"]:
		var part := cab.get_node(label) as MeshInstance3D
		var bounds := part.transform * part.get_aabb()
		if label != "Cab floor":
			assert(is_equal_approx(bounds.position.y, support_top), "Gap under " + label)
		support_top = bounds.end.y
	var cloth := parts.seat.material_override as StandardMaterial3D
	assert(cloth.albedo_texture == preload("res://art/surfaces/weave.png"))
	assert(cloth.normal_enabled and cloth.normal_texture and cloth.roughness_texture)
	var upholstery := 0
	var visible_vertices := 0
	var upholstery_vertices := 0
	for part: MeshInstance3D in cab.find_children("*", "MeshInstance3D", false, false):
		if part.material_override != cloth:
			continue
		if part.visible:
			assert(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV] != null)
			assert(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_TANGENT] != null)
			visible_vertices += part.mesh.get_faces().size()
		else:
			upholstery += 1
			upholstery_vertices += part.mesh.get_faces().size()
	assert(upholstery == 6 and visible_vertices == upholstery_vertices)
	var graphite: StandardMaterial3D = game.work_vehicle_yard.cylinder_finishes[Model.FRAME]
	var shaft_count := 0
	var source_vertices := 0
	var batch_vertices := 0
	for part: MeshInstance3D in cab.find_children("*", "MeshInstance3D", false, false):
		if part.material_override != graphite:
			continue
		if part.mesh is CylinderMesh:
			assert(not part.visible)
			shaft_count += 1
			source_vertices += part.mesh.get_faces().size()
		elif part.visible:
			assert(not graphite.vertex_color_use_as_albedo)
			assert(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] == null)
			batch_vertices += part.mesh.get_faces().size()
	assert(shaft_count == 7 and source_vertices == batch_vertices)
	var hood := machine.get_node("Rounded engine cover") as MeshInstance3D
	var enamel := hood.material_override as StandardMaterial3D
	var arrays := hood.mesh.surface_get_arrays(0)
	if not enamel.normal_enabled or not enamel.normal_texture or not enamel.roughness_texture \
			or arrays[Mesh.ARRAY_TEX_UV] == null or arrays[Mesh.ARRAY_TANGENT] == null:
		printerr("Engine cover missing mapped paint or tangent space")
		quit(1)
		return
	var pin := machine.get_node("Boom pivot pin") as MeshInstance3D
	var chassis := machine.get_node("Box-section chassis") as MeshInstance3D
	var supports := 0
	for part: MeshInstance3D in machine.find_children("*", "MeshInstance3D", false, false):
		if not part.has_meta("pivot_support"):
			continue
		var bounds := part.transform * part.get_aabb()
		if bounds.intersects(pin.transform * pin.get_aabb()) and bounds.intersects(chassis.transform * chassis.get_aabb()):
			supports += 1
	if supports != 2:
		printerr("Boom pivot requires two chassis supports")
		quit(1)
		return
	for joint: Node3D in parts.steering_knuckles:
		joint.rotation.y = .3 if joint.position.z < 0 else -.3
		if absf(joint.rotation.y) < .29:
			printerr("Telehandler steering joint did not turn")
			quit(1)
			return
	var boom: Node3D = parts.boom
	var forks: Node3D = parts.forks
	var before := forks.global_position
	boom.rotation.x = .55
	if forks.global_position.y <= before.y + 1.0:
		printerr("Telehandler forks did not lift with the boom")
		quit(1)
		return
	var extension: Node3D = parts.extension
	var sleeve := boom.get_node("Outer boom") as MeshInstance3D
	var slider := extension.get_node("Inner boom") as MeshInstance3D
	var housing := sleeve.transform * sleeve.get_aabb()
	var rest := extension.position
	for step in 16:
		extension.position = rest + Vector3.FORWARD * step * .1
		var inner := extension.transform * slider.transform * slider.get_aabb()
		var overlap := housing.intersection(inner)
		if overlap.size.z < .33 or not is_equal_approx(overlap.size.x, inner.size.x) \
				or not is_equal_approx(overlap.size.y, inner.size.y):
			printerr("Boom disconnected or off axis at reach step ", step)
			quit(1)
			return
	extension.position = rest
	before = forks.global_position
	extension.position.z -= .5
	if forks.global_position.distance_to(before) < .49:
		printerr("Telehandler fork carriage did not follow extension")
		quit(1)
		return
	print("Telehandler imported hood, four steering joints, boom and fork extension verified")
	game._finish_quit(false)
