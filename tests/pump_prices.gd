extends SceneTree

func _initialize() -> void:
	call_deferred("check_prices")

func check_prices() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	_check_shop(game)
	_check_nozzles(game)
	_check_keypads(game)
	_check_tariff_mesh(game)
	var optimized_pumps := 0
	for child in game.get_children():
		if not child.has_meta("static_detail_counts"):
			continue
		var counts: Vector2i = child.get_meta("static_detail_counts")
		assert(counts.x > counts.y and counts.y > 0, "Every dispenser must instance repeated details")
		optimized_pumps += 1
	var expected_pumps := 4 if "--experimental-pump-instancing" in OS.get_cmdline_user_args() else 0
	assert(optimized_pumps == expected_pumps, "Pump instancing must follow its explicit experiment flag")
	if game.find_children("Fuel nozzle molded grip", "MeshInstance3D", true, false).size() != 24:
		printerr("Expected one molded grip for each of the twenty-four fuel nozzles")
		quit(1)
		return
	for part: String in ["Lower access panel gasket", "Lower access panel", "Service grille backing"]:
		if game.find_children(part, "MeshInstance3D", true, false).size() != 8:
			printerr("Each face needs a separate lower service assembly: ", part)
			quit(1)
			return
	if game.find_children("Service grille louvre*", "MeshInstance3D", true, false).size() != 40:
		printerr("Each service grille must have five louvres")
		quit(1)
		return
	var faces: Array[Node] = game.find_children("Recessed meter surround", "Node3D", true, false)
	if faces.size() != 8:
		quit(1)
		return
	for face: Node3D in faces:
		var panes := face.find_children("Fuel meter protective glass*", "MeshInstance3D", false, false)
		assert(panes.size() == 1)
		var pane := panes[0] as MeshInstance3D
		var finish := pane.material_override as StandardMaterial3D
		assert(finish != null and finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		assert(pane.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var lens := pane.transform * pane.get_aabb()
		assert(lens.end.z < -.384 and lens.position.z > -.40)
		var divider := face.get_node("Meter divider") as MeshInstance3D
		var bar := divider.transform * divider.get_aabb()
		assert(bar.position.z > lens.end.z)
		var seats := 0
		for edge: MeshInstance3D in face.find_children("*", "MeshInstance3D", false, false):
			if edge == pane or edge == divider or edge.name == "Meter top trim":
				continue
			var lip := edge.transform * edge.get_aabb()
			var overlap := lip.intersection(lens)
			assert(absf(minf(overlap.size.x, overlap.size.y) - .001) < .00001)
			assert(is_equal_approx(overlap.size.z, lens.size.z))
			if lip.size.x < lip.size.y:
				assert(lip.intersects(bar))
			seats += 1
		assert(seats == 4)
		for label in ["Transaction LCD", "Unit price LCD"]:
			var lcd := face.get_parent().get_node(label) as MeshInstance3D
			var panel := lcd.transform * lcd.get_aabb()
			assert(panel.position.z > lens.end.z)
			assert(panel.position.x >= lens.position.x and panel.end.x <= lens.end.x)
			assert(panel.position.y >= lens.position.y and panel.end.y <= lens.end.y + .00001)
	for locale in ["sv", "de", "es", "fi", "fr", "nb", "en"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if not check_displays(game, locale):
			quit(1)
			return
	var wash: Vector3 = game.wash_center
	assert(game.wash_jets.size() == 6)
	for i in 6:
		var jet: CPUParticles3D = game.wash_jets[i]
		var column := jet.get_parent().get_parent() as MeshInstance3D
		var shell := column.global_transform * column.get_aabb()
		var inward := Vector3.RIGHT if i < 3 else Vector3.LEFT
		var outlet := shell.end.x if i < 3 else shell.position.x
		assert(absf(shell.position.y - game._surface_height(column.global_position.x, column.global_position.z)) < .001)
		assert(absf(jet.global_position.x - outlet) < .001 and absf(jet.global_position.z - wash.z) < .001)
		assert(absf(jet.global_position.y - [.42, 1.05, 1.75][i % 3]) < .001)
		assert((jet.global_basis * jet.direction).dot(inward) > .99, "Water must spray into the lane")
	for distance in [-3.6, 0.0, 3.6]:
		for side in [-1.2, 0.0, 1.2]:
			var at := wash + Vector3(side, 0, distance)
			at.y = game._surface_height(at.x, at.z)
			if absf(at.y) > .04 or not game._on_foot_clear(at):
				printerr("The wash lane is blocked or off the wash apron at ", at)
				quit(1)
				return
	game.vehicle_dirt[game.vehicle_index] = .4
	game.speed = 0.0
	game._update_vehicle_dirt(wash, wash, 2.0)
	if game.vehicle_dirt[game.vehicle_index] > .01:
		printerr("The relocated wash lane did not clean a stopped vehicle")
		quit(1)
		return
	print("All eight pump displays and twenty-four nozzle prices matched their grades in all seven languages.")
	game._finish_quit()

func _check_tariff_mesh(game: Node) -> void:
	var display := game.get_node("Tariff display") as MeshInstance3D
	var tower := game.get_node("Price tower") as MeshInstance3D
	var housing := tower.transform * tower.get_aabb()
	var bounds := display.transform * display.get_aabb()
	assert(display.mesh.get_surface_count() == 1 and display.mesh.get_faces().size() == 40 * 3)
	assert(display.get_aabb().size.is_equal_approx(Vector3(.515, 2.48, 1.82)))
	assert(absf(bounds.get_center().y - 3.91) < .001)
	assert(bounds.position.z > housing.position.z and bounds.end.z < housing.end.z)
	assert(bounds.position.y > 2.52 and bounds.end.y < 5.28)
	var roof := game.get_node("station_canopy/StationCanopy/Soffit") as MeshInstance3D
	var cover := roof.global_transform * roof.get_aabb()
	var crown := game.get_node("Tower crown") as MeshInstance3D
	var cap := crown.transform * crown.get_aabb()
	assert(cover.position.z > maxf(bounds.end.z, cap.end.z) + .20)
	var island_mesh := (game.get_node("Pump island") as MeshInstance3D).mesh
	var islands := 0
	for island in game.get_children():
		if not island is MeshInstance3D or island.mesh != island_mesh:
			continue
		islands += 1
		var pad: AABB = island.transform * island.get_aabb()
		assert(pad.position.z > cover.position.z + 1 and pad.end.z < cover.end.z - 1)
		assert(pad.position.x > cover.position.x and pad.end.x < cover.end.x)
	assert(islands == 2)
	var data := display.mesh.surface_get_arrays(0)
	var corners := [0, 0]
	for i in data[Mesh.ARRAY_VERTEX].size():
		var vertex: Vector3 = data[Mesh.ARRAY_VERTEX][i]
		var normal: Vector3 = data[Mesh.ARRAY_NORMAL][i]
		if absf(normal.x) < .99 or absf(vertex.x) < .25:
			continue
		var uv: Vector2 = data[Mesh.ARRAY_TEX_UV][i]
		assert(normal.x * vertex.x > .25)
		assert(absf(uv.x - (.5 - signf(vertex.x) * vertex.z / 1.784)) < .001)
		assert(absf(uv.y - (.5 - vertex.y / 2.444)) < .001)
		corners[int(vertex.x > 0)] += 1
	assert(corners[0] >= 4 and corners[1] >= 4)
	if DisplayServer.get_name() != "headless":
		var image: Image = display.material_override.albedo_texture.get_image()
		assert(image.has_mipmaps())
		for row in 4:
			var y := 73 + row * 155
			assert(image.get_pixel(23, y).is_equal_approx(image.get_pixel(423, y)))
			assert(image.get_pixel(223, y).v < .15)
			assert(image.get_pixel(23, y).v > .55)

func check_displays(game: Node, locale: String) -> bool:
	var tower := {}
	var sides := [0, 0]
	var display := game.get_node("Tariff display") as MeshInstance3D
	var prices: Array[Label3D] = []
	var meters: Array[Label3D] = []
	for label: Label3D in game.station_readouts:
		if label.get_parent() == game:
			var at := display.to_local(label.global_position)
			var row := ["tower_95", "tower_98", "tower_D"].find(game.station_readouts[label])
			assert(row >= 0 and absf(at.y - (.93 - row * .62)) < .001)
			assert(absf(absf(at.x) - .266) < .001 and absf(at.z) < .001)
			assert(label.basis.z.x * at.x > .265)
			var font := label.font if label.font else ThemeDB.fallback_font
			assert(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x * label.pixel_size <= 1.521)
			sides[int(at.x > 0)] += 1
			var fields := label.text.split(" ", false)
			tower[fields[0]] = label.text.substr(fields[0].length()).strip_edges()
		elif label.text.ends_with("/L"):
			if is_zero_approx(label.position.x):
				meters.append(label)
			else:
				prices.append(label)
	var separator := "." if locale == "en" else ","
	var expected := {"95":"1,69 €", "98":"1,79 €", "D":"1,65 €"}
	match locale:
		"en": expected = {"95":"£1.45", "98":"£1.55", "D":"£1.49"}
		"sv": expected = {"95":"17,90 kr", "98":"18,90 kr", "D":"17,50 kr"}
		"nb": expected = {"95":"19,90 kr", "98":"20,90 kr", "D":"19,50 kr"}
	assert(sides == [3, 3])
	if tower != expected:
		printerr("Incorrect local tariff in ",locale,": ",tower)
		return false
	if tower.size() != 3 or prices.size() != 24 or meters.size() != 8:
		printerr("Expected three tower prices, eight pump displays and twenty-four nozzle labels")
		return false
	var fuel_on_main_displays := {}
	for meter in meters:
		var grade := ""
		for sibling in meter.get_parent().get_children():
			if sibling is Label3D and sibling.position.y < meter.position.y and tower.has(sibling.text):
				grade = sibling.text
				break
		if not tower.has(grade) or meter.text != tower[grade] + "/L":
			printerr("Main pump display disagrees with the tower in ", locale, ": ", meter.text)
			return false
		fuel_on_main_displays[grade] = true
	if fuel_on_main_displays.size() != tower.size():
		printerr("The main pump displays should advertise a mix of petrol and diesel")
		return false
	var grades_by_face := {}
	for price in prices:
		var matched := false
		for sibling in price.get_parent().get_children():
			if sibling is Label3D and is_equal_approx(sibling.position.x, price.position.x) and tower.has(sibling.text):
				var face := price.get_parent()
				if not grades_by_face.has(face): grades_by_face[face] = []
				grades_by_face[face].append(sibling.text)
				var unit_price: String = tower[sibling.text]
				matched = price.text == unit_price + "/L" and unit_price.contains(separator) and unit_price.trim_prefix("£").replace(",", ".").to_float() > 0
				break
		if not matched:
			printerr("Nozzle price disagrees with the tower in ", locale, ": ", price.text)
			return false
	for grades in grades_by_face.values():
		grades.sort()
		if grades != ["95","98","D"]:
			printerr("Missing fuel grade on a pump face")
			return false
	return true

func _check_service_wall(game: Node3D) -> void:
	var service := game.get_node("Station service fittings") as MultiMeshInstance3D
	var wall := game.get_node("Shop back wall") as MeshInstance3D
	assert(wall in game.building_occluder_cores)
	var wall_bounds := service.global_transform.affine_inverse() * wall.global_transform * wall.get_aabb()
	var batch := service.multimesh
	assert(batch.instance_count == 36)
	var boxes: Array[AABB] = []
	for i in batch.instance_count:
		boxes.append(batch.get_instance_transform(i) * batch.mesh.get_aabb())
	var frame := boxes[2]
	var door := boxes[3]
	var threshold := boxes[4]
	assert(frame.intersects(wall_bounds) and frame.intersects(door))
	assert(is_zero_approx(threshold.position.y) and threshold.intersects(door))
	assert(boxes[5].intersects(door))
	for hinge in boxes.slice(6,9): assert(hinge.intersects(door))
	var grip := boxes[11]
	assert(grip.position.z - door.end.z > .05)
	for foot in boxes.slice(9,11): assert(foot.intersects(grip) and foot.intersects(door))
	for grille in range(12,36,8):
		assert(boxes[grille].intersects(wall_bounds))
		var backing := boxes[grille+1]
		assert(backing.intersects(boxes[grille]))
		for blade in boxes.slice(grille+2,grille+8):
			assert(blade.intersects(backing) and blade.end.z > backing.end.z)

func _check_carton_profile(mesh: Mesh) -> void:
	assert(mesh.get_surface_count() == 1)
	assert(mesh.get_aabb().is_equal_approx(AABB(Vector3.ONE * -.5, Vector3.ONE)))
	var arrays := mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	assert(indices.size() == 28 * 3)
	var slopes := 0
	var seal := 0
	for i in range(0, indices.size(), 3):
		var face := normals[indices[i]]
		for corner in 3:
			assert(face.dot(normals[indices[i + corner]]) > .999, "The carton needs flat face normals")
		if face.y > .9 and absf(face.z) > .3:
			slopes += 1
		if face.y > .999:
			seal += 1
			for corner in 3:
				var tip := positions[indices[i + corner]]
				assert(is_equal_approx(tip.y, .5) and is_equal_approx(absf(tip.z), .02))
	assert(slopes == 4 and seal == 2)


func _check_shop(game: Node3D) -> void:
	var shelves := game.get_node("Station grocery bays") as MultiMeshInstance3D
	var batch := shelves.multimesh
	assert(batch.instance_count == 78 + 17 and batch.use_colors)
	_check_carton_profile(batch.mesh)
	if DisplayServer.get_name() == "headless":
		return
	_check_service_wall(game)
	var prints := {
		-347: preload("res://environment/station_disco.svg"),
		-153: preload("res://environment/station_rocket.svg"),
		373: preload("res://environment/station_yoga.svg"),
	}
	for item in game.get_children():
		if not item is MeshInstance3D or not item.material_override is ShaderMaterial:
			continue
		var ink := item.material_override as ShaderMaterial
		if ink.shader != preload("res://environment/station_poster.gdshader"):
			continue
		var local: Vector3 = item.position - shelves.position
		var key := roundi(local.x * 100)
		assert(prints.has(key) and ink.get_shader_parameter("artwork") == prints[key])
		assert(prints[key].get_image().has_mipmaps())
		assert(item.mesh.size.is_equal_approx(Vector3(1.42,.97,.016)))
		assert(is_equal_approx(local.z, -2.141) and item.basis.is_equal_approx(Basis.IDENTITY))
		prints.erase(key)
	assert(prints.is_empty())
	var material := batch.mesh.surface_get_material(0) as ShaderMaterial
	assert(material.shader == preload("res://environment/station_cartons.gdshader"))
	var atlas := material.get_shader_parameter("print_map") as Texture2D
	assert(atlas.get_image().has_mipmaps())
	var styles := [0, 0, 0, 0]
	for i in batch.instance_count:
		var column := roundi((1.0 - batch.get_instance_color(i).a) * 4.0)
		var carton := is_equal_approx(batch.get_instance_transform(i).basis.z.length(), .205)
		assert((column > 0) == carton)
		styles[column] += 1
	assert(styles == [39, 20, 20, 16])
	var windows := 0
	var doors := 0
	for pane in game.get_children():
		if not pane is MeshInstance3D or pane.position.distance_to(shelves.position) > 6.0:
			continue
		var glass := pane.material_override as ShaderMaterial
		if not glass or glass.shader != preload("res://environment/mall_entry.gdshader"):
			continue
		assert(pane.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(glass.next_pass == null)
		if pane.mesh.size.is_equal_approx(Vector3(1.08,2.08,.03)):
			assert(glass.get_shader_parameter("safety_marks") == true)
			doors += 1
		else:
			assert(pane.mesh.size.is_equal_approx(Vector3(2.30,1.55,.025)))
			assert(glass.get_shader_parameter("safety_marks") == false)
			windows += 1
	assert(doors == 1 and windows == 3)
	var floor_mesh := game.get_node("Shop tile floor") as MeshInstance3D
	var floor_box := shelves.global_transform.affine_inverse() * floor_mesh.global_transform * floor_mesh.get_aabb()
	var boards: Array[AABB] = []
	var boxes: Array[AABB] = []
	var posts: Array[AABB] = []
	var bases: Array[AABB] = []
	var checkout: Array[AABB] = []
	for i in range(78, batch.instance_count):
		var part := batch.get_instance_transform(i) * batch.mesh.get_aabb()
		assert(part.position.z > -2.0 and part.end.x < floor_box.end.x)
		checkout.append(part)
	assert(is_equal_approx(checkout[0].position.y, floor_box.end.y))
	for pair in [[0,1], [1,2], [2,4], [4,5], [2,16]]:
		assert(is_equal_approx(checkout[pair[0]].end.y, checkout[pair[1]].position.y))
		assert(checkout[pair[0]].grow(.0001).intersects(checkout[pair[1]]))
	assert(checkout[1].intersects(checkout[3]))
	for housing in [6, 11]:
		assert(checkout[5].intersects(checkout[housing]))
		var screen := checkout[housing+1]
		assert(checkout[housing].intersects(screen))
		for row in range(housing+2,housing+5):
			assert(screen.intersects(checkout[row]))
	for i in 78:
		var bounds := batch.get_instance_transform(i) * batch.mesh.get_aabb()
		assert(bounds.position.x > floor_box.position.x + .18)
		assert(bounds.end.z < floor_box.end.z - .16)
		if is_equal_approx(bounds.size.y, .06):
			boards.append(bounds)
		elif is_equal_approx(bounds.size.z, .205):
			boxes.append(bounds)
		elif is_equal_approx(bounds.size.y, 2.0):
			posts.append(bounds)
		elif is_equal_approx(bounds.size.z, .58):
			bases.append(bounds)
			assert(is_equal_approx(bounds.position.y, floor_box.end.y))
	assert(boards.size() == 8 and boxes.size() == 56 and posts.size() == 4 and bases.size() == 2)
	for post in posts:
		assert(bases.any(func(base): return base.grow(.0001).intersects(post)))
	for board in boards:
		assert(posts.filter(func(post): return post.intersects(board)).size() == 2)
	for carton in boxes:
		assert(is_equal_approx(carton.size.x, carton.size.z))
		assert(boards.all(func(board): return not board.intersects(carton.grow(-.0001))))
		var foot := carton.get_center()
		foot.y = carton.position.y - .0001
		assert(boards.any(func(board): return board.has_point(foot) and absf(board.end.y - foot.y) < .0002))

func _check_nozzles(game: Node3D) -> void:
	var groups := game.find_children("Nozzle fine fittings", "Node3D", true, false)
	assert(groups.size() == 24)
	var shared: MultiMesh = groups[0].get_node("Mounting bolts").multimesh
	var profiles := {}
	var finishes := {}
	var rack_uses := {}
	for fittings: Node3D in groups:
		var parts := fittings.find_children("*", "MeshInstance3D", true, false)
		assert(parts.size() == 16)
		for part: MeshInstance3D in parts:
			assert(part.visibility_range_end == 13.0 and part.visibility_range_end_margin == 1.0)
		var holder := fittings.get_parent() as Node3D
		var face := holder.get_parent() as Node3D
		var pump := face.get_parent()
		var rack := pump.get_node("Recess backing") as MeshInstance3D
		var hardware := pump.get_node("Fixed nozzle rack")
		assert(hardware.get_child_count() == 11)
		var slot := groups.find(fittings) % 6
		var pose := face.transform * holder.transform
		var mount: MultiMesh = hardware.get_node("Holster mounting flange").multimesh
		var backing := Transform3D(Basis.IDENTITY, Vector3(.307,1.163,-.14)) * mount.mesh.get_aabb()
		var flange: AABB = pose * backing
		if DisplayServer.get_name() != "headless":
			flange = mount.get_instance_transform(slot) * mount.mesh.get_aabb()
			assert(flange.is_equal_approx(pose * backing))
		var panel := rack.transform * rack.get_aabb()
		var contact := panel.intersection(flange)
		assert(is_equal_approx(contact.size.x, flange.size.x))
		assert(is_equal_approx(contact.size.y, flange.size.y) and absf(contact.size.z - .001) < .00001)
		var bolts := fittings.get_node("Mounting bolts") as MultiMeshInstance3D
		assert(bolts.visibility_range_end == 13.0 and bolts.visibility_range_end_margin == 1.0)
		assert(bolts.multimesh == shared and shared.instance_count == 6)
		assert(shared.mesh.get_faces().size() == 32 * 3 and bolts.material_override.metallic > .8)
		if DisplayServer.get_name() != "headless":
			var plate: MultiMesh = hardware.get_node("Hose outlet plate").multimesh
			var outlet := (pose.affine_inverse() * plate.get_instance_transform(slot)) * plate.mesh.get_aabb()
			var occupied: Array[AABB] = []
			for i in shared.instance_count:
				var head := shared.get_instance_transform(i) * shared.mesh.get_aabb()
				var seat := backing if i < 4 else outlet
				assert(absf(seat.end.x - head.position.x - .001) < .0001)
				assert(head.position.y > seat.position.y and head.end.y < seat.end.y)
				assert(head.position.z > seat.position.z and head.end.z < seat.end.z)
				for other in occupied:
					assert(not other.intersects(head))
				occupied.append(head)
		var walls: MultiMesh = hardware.get_node("Holster cast side wall").multimesh
		assert(walls.instance_count == 12 and walls.mesh.get_aabb().size.is_equal_approx(Vector3(.082,.356,.023)))
		for piece: MeshInstance3D in holder.find_children("*", "MeshInstance3D", false, false):
			assert(piece.visibility_range_end == 0.0)
		var hood := holder.get_node("Fuel nozzle molded grip") as MeshInstance3D
		var guard: MultiMesh = hardware.get_node("Rounded fuel nozzle trigger guard").multimesh
		if DisplayServer.get_name() != "headless":
			assert(guard.get_instance_transform(slot).is_equal_approx(pose))
			for side in 2:
				var wall := walls.get_instance_transform(slot * 2 + side) * walls.mesh.get_aabb()
				assert(flange.intersects(wall))
		if slot == 0:
			for batch: MultiMeshInstance3D in hardware.get_children():
				assert(batch.visible and batch.visibility_range_end == 0.0)
				assert(batch.multimesh.instance_count == (12 if batch.multimesh == walls else 6))
				assert(batch.material_override is StandardMaterial3D)
				rack_uses[batch.multimesh] = rack_uses.get(batch.multimesh, 0) + 1
		profiles[guard.mesh] = profiles.get(guard.mesh, 0) + 1
		var swivel := fittings.get_node("Nozzle swivel hex coupling") as MeshInstance3D
		var sleeve := fittings.get_node("Nozzle ribbed sleeve") as MeshInstance3D
		assert(sleeve.mesh.get_faces().size() == 160 * 3)
		assert(sleeve.basis.is_equal_approx(swivel.basis))
		assert(sleeve.position.is_equal_approx(swivel.position + swivel.basis.y*.0505))
		# Axial positions in tenths of a millimetre, outer radii in millimetres.
		var ends := {}
		for point: Vector3 in sleeve.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var height := roundi(point.y*10000)
			ends[height] = maxi(ends.get(height, 0), roundi(Vector2(point.x,point.z).length()*1000))
		for rib in 4:
			for height in [-275, -145]:
				assert(ends[height+140*rib] == 30-rib)
		var grip := hood.material_override as StandardMaterial3D
		assert(grip.normal_enabled and grip.normal_texture and grip.roughness_texture)
		if not profiles.has(hood.mesh):
			var shell := hood.mesh.surface_get_arrays(0)
			assert(shell[Mesh.ARRAY_TANGENT] != null)
			# The two shoulders lean away from each other along the grip axis.
			var axis := Vector3(.45,1.01,-.10).direction_to(Vector3(.395,1.23,-.16))
			var normals: PackedVector3Array = shell[Mesh.ARRAY_NORMAL]
			assert(normals[7*17].dot(axis) < -.45 and normals[8*17].dot(axis) > .6)
		var rings := parts.filter(func(part): return part.mesh is TorusMesh)
		assert(rings.size() == 1)
		for piece: MeshInstance3D in [hood, swivel, sleeve, rings[0]]:
			profiles[piece.mesh] = profiles.get(piece.mesh, 0) + 1
		finishes[hood.material_override] = finishes.get(hood.material_override, 0) + 1
	assert(rack_uses.size() == 11)
	for uses in rack_uses.values(): assert(uses == 4)
	assert(profiles.size() == 5 and finishes.size() == 3)
	for uses in profiles.values(): assert(uses == 24)
	for uses in finishes.values(): assert(uses == 8)

func _check_keypads(game: Node3D) -> void:
	var readers := game.find_children("Payment keys", "MeshInstance3D", true, false)
	assert(readers.size() == 8)
	var keys: Mesh = readers[0].mesh
	assert(keys.get_surface_count() == 1 and keys.get_faces().size() == 360 * 3)
	assert(keys.surface_get_material(0).albedo_texture == preload("res://environment/pump_keys.svg"))
	var display := readers[0].get_parent().get_node("Reader screen").mesh as QuadMesh
	assert(display.size.is_equal_approx(Vector2(.17,.044)))
	assert(display.material.albedo_texture == preload("res://environment/pump_card.svg"))
	assert(display.material.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)
	for reader: MeshInstance3D in readers:
		var screen := reader.get_parent().get_node("Reader screen") as MeshInstance3D
		var seal := reader.get_parent().get_node("Reader screen gasket") as MeshInstance3D
		assert(screen.mesh == display and screen.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(screen.basis.z.is_equal_approx(Vector3.FORWARD))
		var frame := seal.transform * seal.get_aabb()
		var panel := screen.transform * screen.get_aabb()
		assert(is_equal_approx(frame.position.z - panel.position.z, .0005))
		assert(frame.encloses(AABB(panel.position + Vector3.BACK * .001, panel.size)))
		assert(reader.mesh == keys)
		var hardware := reader.get_parent().get_node("Dispenser fine fittings")
		assert(hardware.get_child_count() == 11)
		for fitting: MeshInstance3D in hardware.get_children():
			assert(fitting.visibility_range_end == 13.0 and fitting.visibility_range_end_margin == 1.0)
		assert(screen.visibility_range_end == 0.0 and reader.visibility_range_end == 0.0)
		assert(reader.get_parent().get_node("Card opening").visibility_range_end == 0.0)
		var membrane := reader.get_parent().get_node("Payment keypad membrane") as MeshInstance3D
		var backing := membrane.transform * membrane.get_aabb()
		var pad := reader.transform * keys.get_aabb()
		assert(backing.intersects(pad) and pad.position.z < backing.position.z)
		assert(backing.position.x < pad.position.x and backing.end.x > pad.end.x)
		assert(backing.position.y < pad.position.y and backing.end.y > pad.end.y)
	var arrays := keys.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var coords: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var faces := {}
	for i in vertices.size():
		if normals[i].z > -.99 or vertices[i].z > 0.0:
			continue
		var point := vertices[i]
		var uv := coords[i]
		assert(absf((.5 - uv.x) * .18 - point.x) < .0001)
		assert(absf((.5 - uv.y) * .16 - point.y) < .0001)
		var cell := Vector2i(uv * Vector2(4, 4))
		faces[cell] = faces.get(cell, 0) + 1
	for row in 4:
		for column in 4:
			assert(faces[Vector2i(column, row)] == 8)
	# The locator belongs on 5 in the second row, 1.5 mm above the key.
	var tip := Vector3(.0115, .02, -.0075)
	assert(vertices.has(tip) and is_equal_approx(keys.get_aabb().position.z, tip.z))
	var sheet: Image = keys.surface_get_material(0).albedo_texture.get_image()
	assert(sheet.has_mipmaps())
	var cancel := sheet.get_pixel(576, 48)
	var correct := sheet.get_pixel(576, 208)
	var info := sheet.get_pixel(576, 368)
	var confirm := sheet.get_pixel(576, 528)
	assert(cancel.r > cancel.g and correct.g > correct.b and correct.r > correct.g)
	assert(info.b > info.r and confirm.g > confirm.r)
	# Decode the actual two-triangle LOD and check all four printed corners.
	var lods: Array = RenderingServer.mesh_get_surface(keys.get_rid(), 0).lods
	assert(lods.size() == 1)
	var indices: PackedByteArray = lods[0].index_data
	assert(indices.size() == 12 and vertices.size() < 65536)
	var corners := [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]
	for i in 6:
		var vertex := indices.decode_u16(i * 2)
		assert(coords[vertex].is_equal_approx(corners[i]))
		assert(is_equal_approx(vertices[vertex].z, .003))
