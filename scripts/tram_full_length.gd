extends RefCounted
## Model construction and service setup shared by the preview and route audit.

const Articulation := preload("res://scripts/tram_articulation.gd")
const Weather := preload("res://scripts/city_weather.gd")
const BODY_HALF_WIDTH := 1.325
const HALF_LENGTHS := [5.05, 4.3, 5.05]


static func place_study(route: Curve3D, at: float, length: float, train: Dictionary) -> void:
	Articulation.place(route, at, length, train.cars, train.joints, train.bogies)


static func make_study(document: GLTFDocument, state: GLTFState, parent: Node) -> Dictionary:
	var study := document.generate_scene(state) as Node3D
	return prepare_train(study, parent)


static func prepare_train(study: Node3D, parent: Node) -> Dictionary:
	parent.add_child(study)
	var cars: Array[Node3D] = []
	var joints: Array[Node3D] = []
	var bogies: Array[Node3D] = []
	for i in 3:
		cars.append(study.find_child("StudyCar%d" % (2-i),true,false))
	for i in 2:
		joints.append(study.find_child("StudyJoint%d" % (1-i),true,false))
	for i in 4:
		bogies.append(study.find_child("StudyBogie%d" % (3-i),true,false))
	var step_mesh := BoxMesh.new()
	step_mesh.size = Vector3(.50, .032, 1.15)
	var step_finish := StandardMaterial3D.new()
	step_finish.albedo_color = Color("#353d41")
	step_finish.roughness = .78
	step_mesh.material = step_finish
	var edge_mesh := BoxMesh.new()
	edge_mesh.size = Vector3(.036, .005, 1.15)
	var edge_finish := StandardMaterial3D.new()
	edge_finish.albedo_color = Color("#ffcd45")
	edge_finish.roughness = .76
	edge_mesh.material = edge_finish
	var steps: Array[Dictionary] = []
	var door_parts: Array[Dictionary] = []
	for i in cars.size():
		var car := cars[i]
		# Inset the protected volume from the body skin and roof bevel. Keeping it
		# in car coordinates lets it follow articulated turns and gradients.
		var roof := car.find_child("Rounded roof*", false, false) as MeshInstance3D
		var roof_bounds := roof.transform * roof.get_aabb()
		Weather.add_cabin_shelter(car, AABB(
			Vector3(-1.20, .45, roof_bounds.position.z + .06),
			Vector3(2.40, roof_bounds.end.y - .55, roof_bounds.size.z - .12)))
		var cab_shell := car.find_child("Swept cab shell*", true, false) as MeshInstance3D
		if cab_shell != null:
			var cab := cab_shell.get_parent() as Node3D
			var cab_in_car := car.global_transform.affine_inverse() * cab.global_transform
			var cab_bounds := cab_in_car * AABB(Vector3(-.90, .64, -2.80), Vector3(1.80, 2.10, 1.25))
			var cab_shelter := Weather.add_cabin_shelter(car, cab_bounds)
			cab_shelter.name = "Driver cab precipitation shelter"
		var leaves := car.find_children("Sliding door leaf*", "MeshInstance3D", true, false)
		assert(leaves.size() == 4)
		var doorway := 0.0
		for leaf: MeshInstance3D in leaves:
			doorway += car.to_local(leaf.global_position).z / leaves.size()
		for side in [-1.0, 1.0]:
			var step := MeshInstance3D.new()
			step.name = "Boarding step"
			step.mesh = step_mesh
			step.position = Vector3(side * 1.03, .31, doorway)
			car.add_child(step, true)
			step.hide()
			var lip := MeshInstance3D.new()
			lip.mesh = edge_mesh
			lip.position = Vector3(side * .228, .0185, 0)
			step.add_child(lip)
			steps.append({"node": step, "car": car, "closed": step.position, "doorway": doorway})
		for node: MeshInstance3D in leaves:
			var closed := car.to_local(node.global_position)
			node.set_meta("closed_position_in_car", closed)
			door_parts.append({"node": node, "car": car, "closed": closed, "doorway": doorway})
	for joint in joints:
		Weather.add_cabin_shelter(joint, AABB(Vector3(-.80, .45, -.75), Vector3(1.60, 2.45, 1.50)))
	assert(door_parts.size() == 12)
	return {"root": study, "cars": cars, "joints": joints, "bogies": bogies, "door_parts": door_parts, "steps": steps}


static func fit_study_cabs(game: Node3D, train: Dictionary) -> bool:
	var leading: Node3D = train.cars.front()
	for car: Node3D in [leading, train.cars.back()]:
		var shells := car.find_children("Swept cab shell*", "MeshInstance3D", true, false)
		if shells.size() != 1:
			return false
		var shell := shells[0] as MeshInstance3D
		var cab := shell.get_parent() as Node3D
		game._fit_occupant_glazing(cab, str(shell.name), "Cab safety glass")
		game.tram._fit_driver_cab(game, cab, car == leading)
		if not cab.has_node("Traction lever grip") or not cab.has_node("Tram console display"):
			return false
		if car != leading:
			continue
		var screen := cab.get_node("Tram console display") as MeshInstance3D
		var reading := Label3D.new()
		reading.name = "Cab speed readout"
		reading.text = "0"
		reading.pixel_size = .00105
		reading.font_size = 34
		reading.outline_size = 0
		reading.modulate = Color("#d3faff")
		reading.no_depth_test = false
		reading.position.z = screen.get_aabb().end.z + .002
		screen.add_child(reading)
		var neutral := {}
		for part_name in ["Traction lever", "Traction lever grip"]:
			var part := cab.get_node(part_name) as Node3D
			neutral[part] = part.transform
		train.cab_controls = {"readout": reading, "neutral": neutral,
			"pivot": Vector3(-.227, 1.38, -2.695), "angle": 0.0}
		var cushion := cab.get_node("Tram driver seat cushion") as MeshInstance3D
		var footboard := cab.get_node("Tram cab footboard") as MeshInstance3D
		var driver := cab.get_node("TramDriver/Driver") as Node3D
		var hips := cushion.to_local(driver.to_global(Vector3(0, .64, 0)))
		if absf(hips.y - cushion.get_aabb().end.y) > .02 or absf(hips.z) > .10:
			return false
		for boot_name in ["Left boot", "Right boot"]:
			var boot := driver.get_node("Tram driver legs").get_node(boot_name) as MeshInstance3D
			var sole := boot.get_aabb().get_center()
			sole.y = boot.get_aabb().position.y
			var on_board := footboard.to_local(boot.to_global(sole))
			var bounds := footboard.get_aabb()
			if absf(on_board.y - bounds.end.y) > .005 or absf(on_board.x) > bounds.end.x or absf(on_board.z) > bounds.end.z:
				return false
		var transparent := false
		for surface in shell.mesh.get_surface_count():
			var glass := shell.get_surface_override_material(surface) as StandardMaterial3D
			transparent = transparent or (glass != null and glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		if not transparent:
			return false
	return true


static func fit_study_windows(game: Node3D, car: Node3D, glass: StandardMaterial3D) -> bool:
	var panes := car.find_children("Side glass*", "MeshInstance3D", true, false)
	var frames := car.find_children("Bonded window surround*", "MeshInstance3D", true, false)
	if panes.is_empty() or frames.size() != panes.size():
		return false
	for pane: MeshInstance3D in panes:
		pane.material_override = glass
	for frame: MeshInstance3D in frames:
		var pose := car.global_transform.affine_inverse() * frame.global_transform
		var bounds := pose * frame.get_aabb()
		var center := bounds.get_center()
		var rubber := Color("#172327")
		var inward := -signf(center.x)
		var reveal_x := center.x + inward * (bounds.size.x * .5 + .009)
		for edge in [-1, 1]:
			game._make_box("Interior window jamb", Vector3(.018, bounds.size.y, .061),
				Vector3(reveal_x, center.y, center.z + edge * (bounds.size.z + .015) * .5),
				Color("#dfcba4"), false, car)
		for side in [-1, 1]:
			game._make_box("Window horizontal gasket", Vector3(bounds.size.x, .09, bounds.size.z),
				center + Vector3.UP * side * (bounds.size.y - .09) * .5, rubber, false, car)
			game._make_box("Window vertical gasket", Vector3(bounds.size.x, bounds.size.y - .18, .043),
				center + Vector3.BACK * side * (bounds.size.z - .043) * .5, rubber, false, car)
		frame.free()
	return true


static func fit_study_door_glass(game: Node3D, car: Node3D, glass: StandardMaterial3D) -> bool:
	var leaves := car.find_children("Sliding door leaf*", "MeshInstance3D", true, false)
	var panes := car.find_children("Door window*", "MeshInstance3D", true, false)
	if leaves.size() != 4 or panes.size() != 4:
		return false
	for leaf: MeshInstance3D in leaves:
		var pane: MeshInstance3D
		for candidate: MeshInstance3D in panes:
			var offset := leaf.to_local(candidate.global_position)
			if absf(offset.x) < .08 and absf(offset.z) < .02:
				pane = candidate
				break
		if pane == null:
			return false
		panes.erase(pane)
		pane.reparent(leaf, true)
		pane.material_override = glass
		var seal := Color("#1e292e")
		var finish := leaf.mesh.surface_get_material(0)
		var inner_x := -signf(leaf.position.x)
		var bounds := leaf.get_aabb()
		var opening := pane.transform * pane.get_aabb()
		# Leave a clear opening while keeping the perimeter within the original sliding leaf.
		for band: Vector2 in [Vector2(bounds.position.y, opening.position.y), Vector2(opening.end.y, bounds.end.y)]:
			var panel := game._make_box("Door skin", Vector3(bounds.size.x, band.y - band.x, bounds.size.z),
				Vector3(0, (band.x + band.y) * .5, bounds.get_center().z), Color.WHITE, false, leaf) as MeshInstance3D
			panel.material_override = finish
			game._make_box("Interior door panel", Vector3(.012, band.y - band.x, bounds.size.z),
				Vector3(inner_x * (bounds.size.x * .5 + .006), panel.position.y, panel.position.z),
				Color("#e3cda5"), false, leaf)
		for edge: Vector2 in [Vector2(bounds.position.z, opening.position.z), Vector2(opening.end.z, bounds.end.z)]:
			var stile := game._make_box("Door stile", Vector3(bounds.size.x, opening.size.y, edge.y - edge.x),
				Vector3(0, opening.get_center().y, (edge.x + edge.y) * .5), Color.WHITE, false, leaf) as MeshInstance3D
			stile.material_override = finish
			game._make_box("Interior door trim", Vector3(.012, opening.size.y, edge.y - edge.x),
				Vector3(inner_x * (bounds.size.x * .5 + .006), stile.position.y, stile.position.z),
				Color("#e3cda5"), false, leaf)
		for direction in [-1, 1]:
			var pane_center := opening.get_center()
			var y: float = pane_center.y + direction * opening.size.y * .5
			var z: float = pane_center.z + direction * opening.size.z * .5
			game._make_box("Door glazing horizontal seal", Vector3(.026, .016, opening.size.z + .016),
				Vector3(pane_center.x, y, pane_center.z), seal, false, leaf)
			game._make_box("Door glazing vertical seal", Vector3(.026, opening.size.y - .016, .016),
				Vector3(pane_center.x, pane_center.y, z), seal, false, leaf)
		leaf.mesh = null
	return true


static func isolate_study_seat(source: MeshInstance3D, bay: Node3D) -> ArrayMesh:
	# The source saloon batches the upholstered chairs by material. Keep one chair's UVs.
	var pose := bay.global_transform.affine_inverse() * source.global_transform
	var reference := Vector3(.462, 0, 1.785)
	var crop := AABB(Vector3(.255, .86, 1.385), Vector3(.414, .66, .65))
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	builder.set_material(source.mesh.surface_get_material(0))
	var arrays := source.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for offset in range(0, indices.size(), 3):
		var face := [indices[offset], indices[offset + 1], indices[offset + 2]]
		if not face.all(func(index: int): return crop.has_point(pose * vertices[index])):
			continue
		for index: int in face:
			builder.set_normal((pose.basis * normals[index]).normalized())
			builder.set_uv(uv[index])
			builder.add_vertex(pose * vertices[index] - reference)
	return builder.commit()


static func add_study_seat_support(game: Node3D, parent: Node3D, x: float, z: float, facing: int) -> void:
	var shell := Color("#202b38")
	game._make_box("Seat pedestal", Vector3(.13, .33, .17), Vector3(x, .69, z), Color("#49535a"), false, parent)
	game._make_box("Seat base shell", Vector3(.40, .085, .46), Vector3(x, .872, z), shell, false, parent)
	var back: Node3D = game._make_box("Seat back shell", Vector3(.405, .57, .048),
		Vector3(x, 1.19, z + facing * .25), shell, false, parent)
	back.rotation.x = facing * deg_to_rad(7)


static func vestibule_screen(glass: Material) -> ArrayMesh:
	# Round the two upper corners while seating the straight lower edge in the sill.
	var outline := PackedVector2Array([Vector2(-.298, 0), Vector2(.298, 0)])
	for corner in [Vector2(.188, .69), Vector2(-.188, .69)]:
		var start := 0.0 if corner.x > 0 else PI * .5
		for i in range(7):
			outline.append(corner + Vector2.from_angle(start + i * PI / 12.0) * .11)
	var edge_material := StandardMaterial3D.new()
	edge_material.albedo_color = Color("#404846")
	edge_material.roughness = .65
	edge_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh := ArrayMesh.new()
	var edge := SurfaceTool.new()
	var pane := SurfaceTool.new()
	edge.begin(Mesh.PRIMITIVE_TRIANGLES)
	pane.begin(Mesh.PRIMITIVE_TRIANGLES)
	edge.set_material(edge_material)
	pane.set_material(glass)
	var centre := Vector2(0, .4)
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var inner_a := a.lerp(centre, .038)
		var inner_b := b.lerp(centre, .038)
		for point in [a, b, inner_b, a, inner_b, inner_a]:
			edge.add_vertex(Vector3(point.x, point.y, 0))
		for point in [centre, inner_a, inner_b]:
			pane.add_vertex(Vector3(point.x, point.y, 0))
	edge.generate_normals()
	pane.generate_normals()
	edge.commit(mesh)
	pane.commit(mesh)
	return mesh


static func add_study_vestibule(game: Node3D, car: Node3D, door: float, glass: Material, rail_finish: Material, roof_rise: float) -> bool:
	var support := CylinderMesh.new()
	support.top_radius = .023
	support.bottom_radius = .023
	support.height = 1.715 + roof_rise
	support.radial_segments = 16
	support.rings = 0 # Straight tube: retain radial profile without coplanar length rings.
	support.material = rail_finish
	var screen_mesh := vestibule_screen(glass)
	for side in [-1, 1]:
		for edge in [-1, 1]:
			var z: float = door + edge * .71
			var pole := MeshInstance3D.new()
			pole.name = "Vestibule grab pole"
			pole.mesh = support
			pole.position = Vector3(side * .63, 1.385 + roof_rise * .5, z)
			car.add_child(pole, true)
			var panel := MeshInstance3D.new()
			panel.name = "Vestibule glass screen"
			panel.mesh = screen_mesh
			panel.position = Vector3(side * .933, .643, z)
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			car.add_child(panel, true)
			game._make_box("Screen sill", Vector3(.62, .05, .049),
				Vector3(side * .933, .625, z), Color("#e9d8b8"), false, car)
			game._make_box("Screen plinth", Vector3(.064, .079, .062),
				Vector3(side * .665, .561, z), Color("#e9d8b8"), false, car)
			for part in [pole, panel]:
				var bounds: AABB = part.transform * part.get_aabb()
				if bounds.position.z < door + .65 and bounds.end.z > door - .65:
					return false
				if bounds.position.x < .24 and bounds.end.x > -.50:
					return false
	return true


static func add_study_seat_rows(game: Node3D, car: Node3D, seat: ArrayMesh, index: int, door: float) -> bool:
	var middle := index == 1
	var mirror := -1.0 if index == 2 else 1.0
	# Each entry stores the cushion centre in X/Z and the seat yaw in Y.
	var layout: Array[Vector3] = []
	if middle:
		for end in [-1, 1]:
			for row in [Vector2(1.16, 0), Vector2(1.76, PI), Vector2(2.85, 0), Vector2(3.45, PI)]:
				for x in [-.89, -.466, .466, .89]:
					layout.append(Vector3(x, row.y if end == 1 else row.y + PI, row.x * end))
	else:
		for row in [Vector2(-2.31, 0), Vector2(-1.25, 0), Vector2(-.65, PI)]:
			for x in [-.89, -.466, .466, .89]:
				layout.append(Vector3(x * mirror, row.y if mirror == 1.0 else row.y + PI, row.x * mirror))
		for z in [3.58, 4.12, 4.66]:
			for side in [-1, 1]:
				layout.append(Vector3(side * 1.003, -side * PI * .5, z * mirror))
		for z in [1.84, 2.90]:
			layout.append(Vector3(.99 * mirror, -mirror * PI * .5, z * mirror))
	var handle := TorusMesh.new()
	handle.inner_radius = .069
	handle.outer_radius = .095
	handle.rings = 20
	handle.ring_segments = 10
	handle.material = game._material(Color("#ffd020"), .36)
	var passengers := Node3D.new()
	passengers.name = "SeatedPassengers"
	car.add_child(passengers)
	var housings: Array[AABB] = []
	for node in car.get_children():
		if node.has_meta("wheel_housing"):
			var housing := node as MeshInstance3D
			housings.append(housing.transform * housing.get_aabb())
	for place: Vector3 in layout:
		var chair := MeshInstance3D.new()
		chair.name = "Moquette seat"
		chair.mesh = seat
		chair.position = Vector3(place.x, 0, place.z)
		chair.rotation.y = place.y
		car.add_child(chair, true)
		var bounds := chair.transform * chair.get_aabb()
		if (bounds.position.z < door + .65 and bounds.end.z > door - .65) \
				or (bounds.position.x < .252 and bounds.end.x > -.252) \
				or bounds.position.z < -HALF_LENGTHS[index] or bounds.end.z > HALF_LENGTHS[index] \
				or bounds.position.x < -BODY_HALF_WIDTH or bounds.end.x > BODY_HALF_WIDTH:
			return false
		add_study_seat_support(game, chair, 0, 0, -1)
		if is_equal_approx(absf(place.x), .466):
			var grip := MeshInstance3D.new()
			grip.name = "Aisle seat grab loop"
			grip.mesh = handle
			var aisle := -signf(place.x * cos(place.y))
			grip.rotation.z = PI * .5
			grip.scale = Vector3(1.13, 1, .63)
			grip.position = Vector3(aisle * .198, 1.325, -.214)
			chair.add_child(grip)
			for end in [-1, 1]:
				var y: float = 1.325 + end * .087
				var mount_name := "Upper grab loop mount" if end > 0 else "Lower grab loop mount"
				game._make_box(mount_name, Vector3(.064, .028, .062),
					Vector3(aisle * .185, y, -.214), Color("#ffd020"), false, chair)
		if passengers.get_child_count() < 3 and is_equal_approx(place.x, .89 * mirror):
			var foot := chair.transform * Vector3(0, .60, .2664)
			var floor_y := .525
			for housing in housings:
				if housing.has_point(foot):
					floor_y = housing.end.y
			game.tram._seat_passenger(game, passengers, chair.position + Vector3.UP * .99,
				place.y + PI, floor_y, .13)
	return true


static func fit_study_saloons(game: Node3D, train: Dictionary) -> bool:
	var template := preload("res://vehicles/tram_saloon.glb")
	var floor_finish := StandardMaterial3D.new()
	floor_finish.roughness = .86
	floor_finish.uv1_triplanar = true
	floor_finish.uv1_scale = Vector3.ONE * 1.5
	var floor_tile := Image.create_empty(128, 128, false, Image.FORMAT_RGB8)
	var speckle := RandomNumberGenerator.new()
	speckle.seed = 32
	for y in floor_tile.get_height():
		for x in floor_tile.get_width():
			var shade := speckle.randf_range(-.035, .035)
			floor_tile.set_pixel(x, y, Color(.39 + shade, .40 + shade, .41 + shade))
	floor_tile.generate_mipmaps()
	floor_finish.albedo_texture = ImageTexture.create_from_image(floor_tile)
	for joint: Node3D in train.joints:
		var bridge := joint.find_child("Gangway floor*", true, false) as MeshInstance3D
		if bridge != null:
			bridge.material_override = floor_finish
			var deck: AABB = joint.global_transform.affine_inverse() * bridge.global_transform * bridge.get_aabb()
			for side in [-1, 1]:
				game._make_box("Gangway threshold trim", Vector3(deck.size.x - .10, .004, .032),
					Vector3(deck.get_center().x, deck.end.y + .002, deck.get_center().z + side * .34),
					Color("#868581"), false, joint)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.albedo_color = Color(.22, .36, .40, .15)
	glass.roughness = .24
	var screen_glass := glass.duplicate() as StandardMaterial3D
	screen_glass.albedo_color = Color(.16, .19, .20, .40)
	var rail_finish: Material = game._material(Color("#ffd020"), .36)
	var light_finish: Material = game._material(Color("#fff1da"), .55, true)
	var lining_finish: Material = game._material(Color("#e4d4b8"), .68)
	for i in train.cars.size():
		var car: Node3D = train.cars[i]
		var floor_mesh := car.find_child("Section floor*", true, false) as MeshInstance3D
		if floor_mesh != null:
			floor_mesh.material_override = floor_finish
		var door: float = train.steps[i * 2].doorway
		car.set_meta("door_center", door)
		var roof := car.find_child("Rounded roof*", false, false) as MeshInstance3D
		if roof == null:
			return false
		var roof_rise := maxf(0, (roof.transform * roof.get_aabb()).end.y - 2.70)
		for header: MeshInstance3D in car.find_children("Vestibule header*", "MeshInstance3D", true, false):
			header.material_override = lining_finish
		if not fit_study_windows(game, car, glass) or not fit_study_door_glass(game, car, glass) \
				or not add_study_vestibule(game, car, door, screen_glass, rail_finish, roof_rise):
			return false
		if i == 1:
			# The platform is on the other side at all scheduled stops.
			var stroller_bay: MeshInstance3D = game.tram._mark_stroller_bay(car, Vector3(-.91, .529, 0))
			stroller_bay.rotation.y = PI * .5
			stroller_bay.scale.z = .80
		var axles: Array = [-2.5, 2.5] if i == 1 else [float(i - 1) * 1.75]
		for along in axles:
			for side in [-1, 1]:
				game._make_box("Wheel housing", Vector3(.69, .16, 2.64), Vector3(side * .91, .599, along),
					Color("#455156"), false, car).set_meta("wheel_housing", true)
		var span: float = minf(HALF_LENGTHS[i] * 2.0 - 1.25, 8.15)
		if roof_rise > .01:
			game._make_box("Saloon centre ceiling", Vector3(1.63, .06, span + .15),
				Vector3(0, 2.263 + roof_rise, 0), Color("#e8e1d3"), false, car)
		var grab_rail := CylinderMesh.new()
		grab_rail.top_radius = .018
		grab_rail.bottom_radius = .018
		grab_rail.height = span
		grab_rail.radial_segments = 12
		grab_rail.rings = 0
		grab_rail.material = rail_finish
		for side in [-1, 1]:
			var rail := MeshInstance3D.new()
			rail.name = "Overhead saloon grab rail"
			rail.mesh = grab_rail
			rail.position = Vector3(side * .63, 2.19, 0)
			rail.rotation.x = PI * .5
			car.add_child(rail)
			if roof_rise > .01:
				for end in [-1, 1]:
					game._make_box("Overhead rail ceiling bracket", Vector3(.045, .053 + roof_rise, .045),
						Vector3(side * .63, 2.216 + roof_rise * .5, end * (span * .5 - .13)),
						Color("#d2b345"), false, car)
			game._make_box("Cream ceiling liner", Vector3(.30, .047, span),
				Vector3(side * .94, 2.233 + roof_rise, 0), Color("#e6d3ad"), false, car)
			var ceiling := game._make_box("Saloon ceiling diffuser", Vector3(.105, .02, span),
				Vector3(side * .88, 2.203 + roof_rise, 0), Color("#fff1da"), false, car) as MeshInstance3D
			ceiling.material_override = light_finish
		var source := template.instantiate() as Node3D
		car.add_child(source)
		var upholstery := source.find_child("Moquette cushion", true, false) as MeshInstance3D
		var single_seat := isolate_study_seat(upholstery, source) if upholstery != null else null
		source.free()
		if single_seat == null or single_seat.get_surface_count() != 1 \
				or not add_study_seat_rows(game, car, single_seat, i, door):
			printerr("Seat rows did not fit in full-length car ", i)
			return false
	return true


static func platform_allows_door(car: Node3D, platform: MeshInstance3D, side: float, doorway: float) -> bool:
	var bounds := platform.get_aabb()
	var center := platform.to_local(car.to_global(Vector3(side * BODY_HALF_WIDTH, 0, doorway)))
	var faces_platform := side * car.to_local(platform.global_position).x > 0.0
	var side_gap := maxf(bounds.position.x - center.x, center.x - bounds.end.x)
	var beside_platform := side_gap >= 0.0 and side_gap <= .35
	var along_platform := center.z - .65 >= bounds.position.z and center.z + .65 <= bounds.end.z
	return faces_platform and beside_platform and along_platform


static func pose_study_doors(train: Dictionary, platform: MeshInstance3D, speed: float, opening: float) -> void:
	var can_open := platform != null and is_zero_approx(speed) and opening > 0.0
	# At the open plateau the same stopped consist is posed every frame.
	# Reuse it only while the platform and all car transforms are unchanged.
	if can_open and opening == 1.0:
		var held: Dictionary = train.get("held_door_pose", {})
		if not held.is_empty() and held.platform == platform and held.platform_pose == platform.global_transform:
			var unchanged := true
			for i in train.cars.size():
				if train.cars[i].global_transform != held.cars[i]:
					unchanged = false
					break
			if unchanged: return
	else:
		train.erase("held_door_pose")
	var open_sides: Dictionary[Node3D, float] = {}
	for part: Dictionary in train.steps:
		var car: Node3D = part.car
		var step: MeshInstance3D = part.node
		var closed: Vector3 = part.closed
		var side := signf(closed.x)
		var extension := 0.0
		if can_open and platform_allows_door(car, platform, side, part.doorway):
			open_sides[car] = side
			# Fit the tread to this platform lip rather than pushing a fixed
			# stroke deeply through the deck. Keep 25 mm of supported overlap.
			var lip := platform.to_local(car.to_global(Vector3(closed.x,0,part.doorway)))
			var slab := platform.get_aabb()
			lip.x = slab.position.x if lip.x < slab.get_center().x else slab.end.x
			var contact := car.to_local(platform.to_global(lip))
			var half_tread := step.get_aabb().size.x*.5
			var travel := clampf(absf(contact.x)+.025-half_tread-absf(closed.x),0.0,.34)
			extension = smoothstep(.25, .85, opening) * travel
		step.position = closed + Vector3.RIGHT * side * extension
		step.visible = extension > .001
	# One emitter per train, on the side where the middle doorway actually moves.
	if train.has("slide_sound"):
		var sound: AudioStreamPlayer3D = train.slide_sound
		var platform_side: float = open_sides.get(train.cars[1], 0.0)
		var previous: float = train.last_opening
		train.last_opening = opening if platform_side != 0.0 else 0.0
		if platform_side != 0.0 and (previous == 0.0 or (previous == 1.0 and opening < previous)):
			sound.position = Vector3(platform_side * 1.25, 1.65, 0)
			sound.stream = preload("res://audio/tram_slide_open.wav") if previous == 0.0 else preload("res://audio/tram_slide_close.wav")
			sound.play()
	# Each side's step and both door leaves share the same doorway.
	var slide := smoothstep(.25, 1.0, opening) * .644
	var unplug := smoothstep(0.0, .25, opening) * .132
	for part: Dictionary in train.door_parts:
		var car: Node3D = part.car
		var node: MeshInstance3D = part.node
		var closed: Vector3 = part.closed
		var side := signf(closed.x)
		var local_position := closed
		if open_sides.get(car, 0.0) == side:
			local_position += Vector3(side * unplug, 0, signf(closed.z - part.doorway) * slide)
		node.global_position = car.to_global(local_position)
	if can_open and opening == 1.0:
		var poses: Array[Transform3D] = []
		for car: Node3D in train.cars:
			poses.append(car.global_transform)
		train.held_door_pose = {"platform": platform, "platform_pose": platform.global_transform, "cars": poses}


static func passenger_path(part: Dictionary, platform: MeshInstance3D) -> PackedVector3Array:
	var step: MeshInstance3D = part.node
	if not step.visible:
		return PackedVector3Array()
	var car: Node3D = part.car
	var side := signf(step.position.x)
	var board := step.get_aabb()
	var slab := platform.get_aabb()
	var on_step := step.to_global(Vector3(side * .10, board.end.y + .005, 0))
	var on_platform := platform.to_local(on_step)
	on_platform.x = clampf(on_platform.x, slab.position.x + .46, slab.end.x - .46)
	on_platform.y = slab.end.y + .02
	return PackedVector3Array([
		platform.to_global(on_platform),
		on_step,
		car.to_global(Vector3(side * 1.08, .525, part.doorway)),
		car.to_global(Vector3(side * .40, .525, part.doorway)),
	])


static func start_world_service(game: Node3D, model: PackedScene) -> bool:
	var tram: Node3D = game.tram
	var first := prepare_train(model.instantiate() as Node3D, tram)
	var second := prepare_train(model.instantiate() as Node3D, tram)
	if not fit_study_cabs(game, first) or not fit_study_cabs(game, second) \
			or not fit_study_saloons(game, first) or not fit_study_saloons(game, second):
		first.root.free()
		second.root.free()
		return false
	var retired: Array = tram.sections + tram.return_sections + tram.gangways + tram.return_gangways
	for part: Node3D in retired:
		part.hide()
	mount_full_length_service(game, first, second)
	retire_short_train(game, retired)
	if "--experimental-tram-seats" in OS.get_cmdline_user_args():
		for car: Node3D in first.cars + second.cars:
			car.set_meta("tram_seat_instance_counts",preload("res://scripts/tram_seat_instances.gd").build(car))
	return true


static func retire_short_train(game: Node3D, retired: Array) -> void:
	var tram = game.tram
	# Keep the exchanging rider's hidden frame until normal boarding reparents it.
	# Audio and active vehicle references have already moved to the new trains.
	var rider_frame: Node = tram.onboard_rider.get_parent()
	for part: Node3D in retired:
		if part == rider_frame:
			for child: Node in part.get_children():
				if child != tram.onboard_rider: child.free()
		else:
			part.free()
	tram.gangways.clear()
	tram.return_gangways.clear()
	tram.boarding_steps.clear()
	tram.return_boarding_steps.clear()
	tram.platform_door_leaves.clear()
	tram.return_door_leaves.clear()
	for index in range(game.wardrobe.garments.size() - 1, -1, -1):
		if not is_instance_valid(game.wardrobe.garments[index]):
			game.wardrobe.garments.remove_at(index)


static func add_destination_display(game: Node3D, parent: Node3D, destination: String,
		at: Vector3, yaw: float, size: Vector2, housed: bool) -> Label3D:
	var tram = game.tram
	var display: Label3D = tram.sign_at(parent, destination, at, yaw, size.y / 85.0)
	display.name = "Next stop display"
	display.modulate = Color("#ffc267")
	display.outline_size = 0
	game._size_world_sign(display, size.x - .10)
	if housed:
		tram._fit_stop_display_frame(game, display, size.x, size.y)
	return display


static func fit_destination_displays(game: Node3D, first: Dictionary, second: Dictionary) -> void:
	var tram = game.tram
	tram.interior_displays.clear()
	tram.return_displays.clear()
	for train in [first, second]:
		var returning: bool = train.root == second.root
		var destination: String = tram.STATION_NAMES[tram.MEETING_STATIONS[0] if returning else 1]
		var front: Node3D = train.cars.front()
		var rear: Node3D = train.cars.back()
		var ends: Array[Label3D] = []
		for car in [front, rear]:
			var panel := car.find_child("Amber matrix panel*", true, false) as MeshInstance3D
			var bounds := panel.transform * panel.get_aabb()
			var at := bounds.get_center()
			at.z = bounds.position.z - .012
			ends.append(add_destination_display(game, panel.get_parent(), destination,
				at, PI, Vector2(bounds.size.x, bounds.size.y), false))
		var side := add_destination_display(game, front, destination,
			Vector3(1.326, 2.875, -1.55), PI * .5, Vector2(1.42, .20), true)
		if returning:
			tram.return_displays.assign(ends + [side])
		else:
			tram.front_display = ends[0]
			tram.rear_display = ends[1]
			tram.next_stop_display = side
		for car: Node3D in train.cars:
			game._make_box("Next stop display ceiling bracket", Vector3(.27, .11, .11),
				Vector3(0, 2.82, -2.14), Color("#263337"), false, car)
			var display := add_destination_display(game, car, destination,
				Vector3(0, 2.72, -2.14), 0.0, Vector2(1.15, .16), true)
			display.set_meta("next_stop_caption", true)
			if returning:
				tram.return_displays.append(display)
			else:
				tram.interior_displays.append(display)
	tram.refresh_destination_displays()
	tram.refresh_destination_displays(true)


static func fit_traffic_lights(game: Node3D, train: Dictionary) -> Array[RefCounted]:
	var fitted: Array[RefCounted] = []
	for index in [0, 2]:
		var car: Node3D = train.cars[index]
		var shell := car.find_child("Swept cab shell*", true, false) as MeshInstance3D
		var cab := shell.get_parent() as Node3D
		var leading: bool = index == 0
		if not leading:
			game.tram._fit_tail_lenses(cab)
		else:
			for lens: MeshInstance3D in cab.find_children("Dipped LED lens*", "MeshInstance3D", true, false):
				var center := cab.to_local(lens.to_global(lens.get_aabb().get_center()))
				game.tram._add_dipped_beam(game, cab, center + Vector3.FORWARD * .12)
		var indicators := preload("res://scripts/turn_indicators.gd").new()
		var left: Array[Vector3] = []
		var right: Array[Vector3] = []
		for lens: MeshInstance3D in cab.find_children("Marker light*", "MeshInstance3D", true, false):
			var center := cab.to_local(lens.to_global(lens.get_aabb().get_center()))
			var anchor := center + Vector3(0, -.065, -.064)
			# The rear cab faces the opposite way, so its local sides are reversed.
			var lamps := left if (center.x < 0.0) == leading else right
			lamps.append(anchor)
		indicators.fit_anchors(cab, left, right, Vector3(.14, .045, .024))
		fitted.append(indicators)
	return fitted


static func align_platform_markers(tram: Node3D, train: Dictionary, returning: bool) -> void:
	var route: Curve3D = tram.return_track if returning else tram.track
	var stops: Array[float] = tram.return_stops if returning else tram.stops
	var length := route.get_baked_length()
	for index in stops.size():
		var station: Node3D = tram.stations[tram.MEETING_STATIONS[index] if returning else index]
		var slab := station.get_node("Island platform") as MeshInstance3D
		var prefix := "Return door chevron*" if returning else "Boarding chevron*"
		var marks := station.find_children(prefix, "MeshInstance3D", false, false)
		marks.sort_custom(func(a: Node3D, b: Node3D): return a.position.z < b.position.z)
		place_study(route, stops[index], length, train)
		var thresholds: Array[float] = []
		for part: Dictionary in train.steps:
			var step: Node3D = part.node
			if platform_allows_door(part.car, slab, signf(step.position.x), part.doorway):
				thresholds.append(station.to_local(step.global_position).z)
		thresholds.sort()
		for mark in mini(marks.size(), thresholds.size() * 2):
			marks[mark].position.z = thresholds[mark / 2] + (-.13 if mark % 2 == 0 else .13)
	place_study(route, stops[0], length, train)


static func mount_full_length_service(game: Node3D, first: Dictionary, second: Dictionary) -> void:
	var tram = game.tram
	for train in [first, second]:
		if train.root.get_parent() != tram:
			train.root.reparent(tram, true)
	for old_car: Node3D in tram.sections + tram.return_sections:
		for beam: SpotLight3D in old_car.find_children("*", "SpotLight3D", true, false):
			game.traffic_headlights.erase(beam)
	tram.cab_indicators.assign(fit_traffic_lights(game, first))
	tram.long_return_indicators.assign(fit_traffic_lights(game, second))
	fit_destination_displays(game, first, second)
	tram.short_model_stops.assign(tram.stops)
	install_full_length_service(game, first, second)
	for train in [first, second]:
		tram._fit_pantograph(game, train.cars[1], true)
		var axles: Array[Node3D] = []
		for bogie: Node3D in train.bogies:
			for axle: Node3D in bogie.find_children("TramWheelset*", "Node3D", true, false):
				axle.set_meta("radius", .315)
				axles.append(axle)
		if train.root == first.root:
			tram.section_axles = axles
		else:
			tram.return_axles = axles
	align_platform_markers(tram, first, false)
	align_platform_markers(tram, second, true)
	tram.rolling_sound.reparent(first.cars[1], false)
	tram.return_rolling_sound.reparent(second.cars[1], false)
	tram.door_chime.reparent(first.cars[1], false)
	tram.return_door_chime.reparent(second.cars[1], false)
	for consist: Dictionary in [first, second]:
		var slide_sound := AudioStreamPlayer3D.new()
		slide_sound.name = "DoorMotor"
		slide_sound.bus = &"Traffic and radio"
		slide_sound.unit_size = 5.0
		slide_sound.max_distance = 23.0
		slide_sound.volume_db = -11.0
		consist.cars[1].add_child(slide_sound)
		consist.slide_sound = slide_sound
		consist.last_opening = 0.0


static func install_full_length_service(game: Node3D, first: Dictionary, second: Dictionary) -> void:
	var tram = game.tram
	tram.main_cab_controls = first.get("cab_controls", {})
	tram.return_cab_controls = second.get("cab_controls", {})
	tram.sections = first.cars
	tram.return_sections = second.cars
	tram.long_main_bogies = first.bogies
	tram.long_main_joints = first.joints
	tram.long_return_bogies = second.bogies
	tram.long_return_joints = second.joints
	tram.long_main_door_pose = func(station: Node3D, speed: float, opening: float):
		var index: int = tram.stations.find(station)
		var span: float = tram.track.get_baked_length()
		var aligned := index >= 0 and absf(wrapf(tram.distance-tram.stops[index],-span*.5,span*.5))<=.01
		pose_study_doors(first, station.get_node("Island platform"), speed, opening if aligned else 0.0)
	tram.long_return_door_pose = func(station: Node3D, speed: float, opening: float):
		var index: int = tram.MEETING_STATIONS.find(tram.stations.find(station))
		var span: float = tram.return_track.get_baked_length()
		var aligned := index >= 0 and absf(wrapf(tram.return_distance-tram.return_stops[index],-span*.5,span*.5))<=.01
		pose_study_doors(second, station.get_node("Island platform"), speed, opening if aligned else 0.0)
	tram.long_main_passenger_path = func(station: Node3D) -> PackedVector3Array:
		var slab := station.get_node("Island platform") as MeshInstance3D
		for part: Dictionary in first.steps:
			if part.car == first.cars.front() and part.node.visible:
				return passenger_path(part, slab)
		return PackedVector3Array()
	set_full_length_stops(tram)
	tram.stop_at_station(0)
	tram.return_stop = 0
	tram.return_waiting = true
	tram.return_wait_seconds = 0.0
	tram.return_velocity = 0.0
	tram.return_distance = tram.return_stops[0]
	var route: Curve3D = tram.return_track
	place_study(route, tram.return_distance, route.get_baked_length(), second)


static func set_full_length_stops(tram: Node3D) -> void:
	var main: Array[float] = []
	var returning: Array[float] = []
	for index in tram.stations.size():
		var station: Node3D = tram.stations[index]
		var slab := station.get_node("Island platform") as MeshInstance3D
		var point := slab.global_position + station.global_basis.z * .85
		main.append(tram.track.get_closest_offset(point))
		if index in tram.MEETING_STATIONS:
			returning.append(tram.return_track.get_closest_offset(point))
	tram.stops = main
	tram.return_stops = returning
