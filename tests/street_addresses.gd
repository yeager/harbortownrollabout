extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	for z in [-42.8, -24.0, -5.0, 5.0, 17.0, 29.8]:
		if not is_equal_approx(game._surface_height(-55.0, z), -.02) \
				or game._surface_height(-59.2, z) < .06 \
				or game._surface_height(-50.15, z) < -.021:
			fail("Depågatan should have level asphalt and continuous sidewalks on both sides at z=%s" % z)
			return
	for x in [-55.1, -52.5, -50.1, -49.9]:
		if not is_equal_approx(game._surface_height(x, 0), -.02):
			fail("The depot entrance should meet Main street without a step at x=%s" % x)
			return
	for x in [-59.7, -55.0, -50.3]:
		if game._surface_height(x, -54.0) < -.021:
			fail("The pavement across the head of the depot T-junction has a gap at x=%s" % x)
			return
	for entrance_point: Vector2 in [Vector2(-48.6, -18), Vector2(-48.3, -18), Vector2(-47, -18),
			Vector2(-45.55, -18), Vector2(-45.55, -13), Vector2(-45.55, -9), Vector2(-45.55, -7)]:
		var height: float = game._surface_height(entrance_point.x, entrance_point.y)
		if height < -.021 or not game._on_foot_clear(Vector3(entrance_point.x, height, entrance_point.y)):
			fail("A garden entrance has a gap or obstruction at %s" % entrance_point)
			return
	for offset in game.WORKSHOP_SHUTTER_X:
		var door_x: float = game.WORKSHOP_PLOT.x + offset
		for z in [-44.0, -43.2, -42.0, -40.75, -39.0, -37.2]:
			if not is_equal_approx(game._surface_height(door_x, z), -.02):
				fail("The workshop driveway has a step or gap at %s" % Vector2(door_x, z))
				return
		for kerb: MeshInstance3D in get_nodes_in_group("workshop_street_kerbs"):
			var bounds := kerb.global_transform * kerb.get_aabb()
			var opening := AABB(Vector3(door_x - 2.9, -.05, -43.21), Vector3(5.8, .10, .25))
			if bounds.intersects(opening):
				fail("The raised kerb crosses the workshop driveway at x=%s" % door_x)
				return
	var graph: AStar2D = game.navigator.graph
	var corners := {}
	var names := {}
	var street_labels: Array[Label3D] = []
	var station_junctions := {}
	var paved_areas: Array[Rect2] = []
	for mesh: MeshInstance3D in get_nodes_in_group("sign_clearance_surface"):
		var bounds := mesh.global_transform * mesh.get_aabb()
		paved_areas.append(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z))
	if paved_areas.is_empty():
		fail("The paved surfaces for the sign clearance check are missing")
		return
	for post: Node3D in get_nodes_in_group("town_street_corners"):
		var at: Vector2 = post.get_meta("junction")
		var quadrant: Vector2 = post.get_meta("quadrant")
		if at == Vector2.ZERO and quadrant == Vector2(-1, 1):
			var ground: Vector3 = post.global_position
			if not Rect2(-7.70, 7.25, .45, 2.85).has_point(Vector2(ground.x, ground.z)) or ground.y >= -.08:
				fail("The fire station corner sign belongs on the grass beside the apron")
				return
		if at == Vector2(48, -48) and quadrant == Vector2(-1, 1):
			var ground: Vector3 = post.global_position
			if not Rect2(41.2, -40.73, 1.8, 1.1).has_point(Vector2(ground.x, ground.z)) or ground.y >= -.08:
				fail("The workshop corner sign belongs on the grass outside the driveways")
				return
		var key := Vector4(at.x, at.y, quadrant.x, quadrant.y)
		if corners.has(key):
			fail("Duplicate sign at " + str(key))
			return
		corners[key] = true
		var shaft := post.get_child(0) as MeshInstance3D
		if shaft.mesh != game.address_signs.street_post or post.get_child_count() != 3:
			fail("Expected one shared post and two blades at " + str(key))
			return
		var steel: PackedVector3Array = shaft.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var bounds := shaft.global_transform * shaft.get_aabb()
		var footprint := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
		for area in paved_areas:
			if area.intersects(footprint):
				fail("A street signpost overlaps a road or pavement at " + str(key))
				return
		var blade_directions: Array[Vector2] = []
		for blade: Node3D in post.get_children():
			if not blade.has_meta("street"):
				continue
			var along_street := Vector2(quadrant.x, 0) if is_zero_approx(blade.rotation.y) else Vector2(0, quadrant.y)
			var blade_offset := Vector2(blade.position.x, blade.position.z)
			if not blade_offset.normalized().is_equal_approx(along_street):
				fail("A street name blade points into the intersection at " + str(key))
				return
			blade_directions.append(along_street)
			var panels := blade.find_children("*", "MeshInstance3D", false, false)
			if panels.size() != 1 or panels[0].mesh != game.address_signs.street_panel:
				fail("Street names should share a single enamel panel at " + str(key))
				return
			for panel: MeshInstance3D in panels:
				var world_bounds := panel.global_transform * panel.get_aabb()
				if at == Vector2(game.tram.WEST, 0) and quadrant == Vector2.ONE:
					# Sample the bakery lettering from the west sidewalk at eye level.
					for x in [-413, -409, -407]:
						for target in [-401, -400, -399]:
							if world_bounds.intersects_segment(Vector3(x,1.65,6.75), Vector3(target,5.935,10.96)) != null:
								fail("Street blade hides the bakery name from x=" + str(x))
								return
				for building: AABB in game.building_bounds:
					if world_bounds.intersects(building):
						fail("A name panel intersects a building at " + str(key))
						return
				var panel_bounds := (blade.transform * panel.transform) * panel.get_aabb()
				var near_edge := Vector2(
					panel_bounds.position.x if along_street.x > 0 else panel_bounds.end.x,
					panel_bounds.position.z if along_street.y > 0 else panel_bounds.end.z)
				var upper := false
				var lower := false
				for vertex in steel:
					if panel_bounds.has_point(shaft.transform * vertex):
						upper = upper or vertex.y > blade.position.y + .05
						lower = lower or vertex.y < blade.position.y - .05
				if not upper or not lower:
					fail("Both retaining bands must reach the blade at " + str(key))
					return
				if near_edge.dot(along_street) <= 0.0:
					fail("A name panel extends past its post toward the intersection at " + str(key))
					return
			var street: String = blade.get_meta("street")
			var expected_street: String = game.navigator.street_name(at + along_street * 2.0, along_street.x != 0.0)
			if street != expected_street:
				fail("Wrong street name at %s toward %s: %s, expected %s" % [at, along_street, street, expected_street])
				return
			var labels := blade.find_children("*", "Label3D", false, false)
			if labels.size() != 2 or labels[0].text != street or labels[1].text != street:
				fail("Corner needs two readable faces for " + street)
				return
			for label: Label3D in labels:
				var side := signf(label.position.z)
				if label.double_sided or side == 0.0 \
						or not label.basis.z.is_equal_approx(Vector3.BACK * side) \
						or not label.basis.x.is_equal_approx(Vector3.RIGHT * side) \
						or not label.basis.y.is_equal_approx(Vector3.UP):
					fail("A street name face is mirrored, upside down or faces into its panel at " + str(key))
					return
			if signf(labels[0].position.z) == signf(labels[1].position.z):
				fail("Both street name labels are on the same side at " + str(key))
				return
			if is_equal_approx(at.y, 35.0) and is_zero_approx(blade.rotation.y):
				if street != "Station Avenue":
					fail("Station Avenue changes name at " + str(at))
					return
				station_junctions[at.x] = true
			names[street] = true
			street_labels.append_array(labels)
		if blade_directions.size() != 2 or not blade_directions.has(Vector2(quadrant.x, 0)) \
				or not blade_directions.has(Vector2(0, quadrant.y)):
			fail("A corner needs one name blade along each outgoing street at " + str(key))
			return
	if not corners.has(Vector4(48, -48, -1, 1)):
		fail("The workshop corner sign is missing")
		return
	if station_junctions.size() < 3:
		fail("The Station Avenue check needs at least three signed junctions")
		return
	print("Station Avenue signs agreed at ", station_junctions.size(), " junctions.")
	var expected := 0
	var t_junctions := 0
	for id in graph.get_point_ids():
		var at := graph.get_point_position(id)
		var directions := []
		for neighbour in graph.get_point_connections(id):
			var destination := graph.get_point_position(neighbour)
			if not game.navigator.is_private_access_edge(at, destination):
				directions.append((destination - at).sign())
		if directions.size() == 3:
			t_junctions += 1
		for dx in [-1, 1]:
			for dz in [-1, 1]:
				if Vector2(dx,0) in directions and Vector2(0,dz) in directions:
					expected += 1
					if not corners.has(Vector4(at.x,at.y,dx,dz)):
						fail("Missing sign at " + str(at))
						return
	if t_junctions == 0:
		fail("The street name check must include T-junctions")
		return
	print("Street names and outgoing directions checked at ", t_junctions, " T-junctions.")
	if corners.size() != expected:
		fail("Unexpected corner count")
		return
	for street: String in game.navigator.AVENUE_NAMES.values() + game.navigator.CROSS_STREET_NAMES.values() + ["East Avenue","Quay Street","Market Square Extension"]:
		if not names.has(street):
			fail("Street missing from sign network: " + street)
			return
	var addresses := {}
	var plates := get_nodes_in_group("town_addresses")
	for plate: Node3D in plates:
		var street: String = plate.get_meta("street")
		var number: int = plate.get_meta("number")
		var key := "%s %d" % [street, number]
		var label: Label3D
		for child in plate.get_children():
			if child is Label3D:
				label = child
		if not names.has(street) or number < 1 or addresses.has(key) or not label:
			fail("Missing, duplicated or translated address: " + key)
			return
		addresses[key] = label
	for number in [12,14,16,18]:
		if not addresses.has("Workshop Street %d" % number):
			fail("Villa numbering must remain consistent")
			return
	if addresses.size() != game.address_signs.entries.size() or addresses.size() < 60:
		fail("Registered properties do not all have physical address signs")
		return
	var library := game.get_node("Biblioteket") as Node3D
	var library_frontage := Vector2(library.position.x, 0)
	var library_plate: Node3D
	for plate: Node3D in plates:
		if plate.get_meta("frontage") == library_frontage and plate.position.z > 0:
			library_plate = plate
			break
	if not library_plate:
		fail("The library address plaque is missing")
		return
	var backing := library_plate.get_child(0) as MeshInstance3D
	var plaque_bounds := backing.global_transform * backing.get_aabb()
	var chute := library.find_child("Book return mounting plate", true, false) as MeshInstance3D
	var steel_count := 0
	for index in chute.mesh.get_surface_count():
		var base := chute.mesh.surface_get_material(index)
		var finish := chute.get_surface_override_material(index) as ShaderMaterial
		if base.resource_name != "Patinated brass":
			if chute.get_surface_override_material(index) != null:
				fail("Keep the return slot, brass trim and enamel book unchanged")
				return
			continue
		if not finish or finish.shader != preload("res://environment/return_steel.gdshader"):
			fail("The return hood and mounting plate need their steel finish")
			return
		if finish.get_shader_parameter("brushing") != preload("res://art/surfaces/brushed.png") \
				or finish.get_shader_parameter("machining") != preload("res://art/surfaces/return_nrm.png"):
			fail("Expected brush grain and packed normal, roughness and metallic maps")
			return
		steel_count += 1
	if steel_count != 1:
		fail("Expected one shared steel surface for the library return")
		return
	var brick := library.find_child("Brick library", true, false) as MeshInstance3D
	var local := library.global_transform.affine_inverse()
	var chute_bounds := local * chute.global_transform * chute.get_aabb()
	var wall_bounds := local * brick.global_transform * brick.get_aabb()
	if absf(chute_bounds.position.z - wall_bounds.end.z) > .001 or chute_bounds.intersects(local * plaque_bounds):
		fail("The library return must meet the wall and clear the address plaque")
		return
	var book := library.find_child("Library blade sign", true, false) as MeshInstance3D
	if not book:
		fail("The main library is missing its projecting book sign")
		return
	var book_bounds := local * book.global_transform * book.get_aabb()
	if absf(book_bounds.position.z - wall_bounds.end.z) > .001 or book_bounds.position.y < 3.0 \
			or book_bounds.end.z < wall_bounds.end.z + 1.0 or book_bounds.intersects(local * plaque_bounds):
		fail("The book sign must meet the wall and project above the sidewalk clear of the address")
		return
	for sill: MeshInstance3D in library.find_children("Granite sill*", "MeshInstance3D", true, false):
		var sill_bounds := sill.global_transform * sill.get_aabb()
		var below_sill := plaque_bounds.end.y <= sill_bounds.position.y - .06
		var horizontally_aligned := plaque_bounds.position.x < sill_bounds.end.x \
			and plaque_bounds.end.x > sill_bounds.position.x
		if horizontally_aligned and not below_sill:
			fail("A projecting library sill can obscure the address plaque")
			return
	var school := game.find_child("Sjöstadsskolan", true, false) as Node3D
	var school_frontage := Vector2(school.global_position.x, 0)
	var school_plate: Node3D
	for plate: Node3D in plates:
		if plate.get_meta("frontage") == school_frontage:
			school_plate = plate
			break
	if not school_plate:
		fail("The school address plaque is missing")
		return
	var school_backing := school_plate.get_child(0) as MeshInstance3D
	var school_bounds := school_backing.global_transform * school_backing.get_aabb()
	# Clear the entrance surround and the nearest window sill, including their trim.
	if school_bounds.position.x < school.global_position.x + 1.08 \
			or school_bounds.end.x > school.global_position.x + 2.10 \
			or school_bounds.end.z > school.global_position.z - 3.50 \
			or school_bounds.end.z < school.global_position.z - 3.55:
		fail("The school address plaque must fit on the plaster pier beside the entrance")
		return
	var construction := game.get_node("ConstructionSite") as Node3D
	var foundation_address := 0
	for plot_x in [-18.0, 0.0, 18.0]:
		var plate_position := construction.to_global(Vector3(plot_x + 2.5, 1.36, 8.2))
		var plot_plate: Node3D
		for plate: Node3D in plates:
			if plate.global_position.is_equal_approx(plate_position):
				plot_plate = plate
				break
		if plot_plate == null or plot_plate.get_meta("street") != "Station Avenue":
			fail("The construction plot has no Station Avenue address sign: " + str(plot_x))
			return
		if plot_x == -18.0:
			foundation_address = plot_plate.get_meta("number")
		if plot_x == 18.0 and plot_plate.get_meta("number") != 11:
			fail("The timber-frame plot must retain Station Avenue 11")
			return
	check_map_and_locales.call_deferred(game, names, street_labels, plates, addresses, corners.size(), foundation_address)

func check_map_and_locales(game: Node, names: Dictionary, street_labels: Array[Label3D], plates: Array[Node],
		addresses: Dictionary, corner_count: int, foundation_address: int) -> void:
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if not check_address_locale(game, locale, names, street_labels, plates, addresses):
			return
	game.traffic_data.clear()
	if not check_address_waypoints(game):
		return
	game.free_drive = true
	TranslationServer.set_locale("sv")
	game.map_button.pressed.emit()
	await process_frame
	var map: AcceptDialog = game.get_node("TownMap")
	var picker := map.find_child("MapAddressPicker", true, false)
	if game._uses_tablet_controls() and picker.get_index() != 0:
		fail("Tablet address search must be above the map and destination list")
		return
	var street: OptionButton = picker.get_node("AddressStreet")
	var number: OptionButton = picker.get_node("AddressNumber")
	var go: Button = picker.get_node("AddressRoute")
	var default_font_size := street.get_theme_font_size("font_size")
	game.large_text = true
	game._apply_reading_size()
	if street.get_theme_font_size("font_size") <= default_font_size or street.get_popup().get_theme_font_size("font_size") != street.get_theme_font_size("font_size"):
		fail("Large text must enlarge the address picker and its street suggestions")
		return
	var street_index := -1
	for i in range(1, street.item_count):
		if street.get_item_text(i) == "Verkstadsgatan":
			street_index = i
			break
	if not map.visible or not picker.visible or street_index < 0 or not go.disabled:
		fail("The map address picker did not open with a localized street list")
		return
	if not check_picker_addresses(picker, street, number, addresses):
		return
	var search := picker.get_node("AddressSearch") as LineEdit
	for query in ["Statoinsallén", "Stationsalln", "Sstationsallén", "Stationsallön"]:
		search.text = query
		search.text_changed.emit(query)
		if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue" \
				or street.selected != 1 or number.item_count < 2 or number.selected != 0 or not go.disabled:
			fail("Expected the only street suggestion to offer house numbers without automatic routing for " + query)
			return
	var station_number: int = picker.streets["Station Avenue"][0].number
	for query in ["Statoinsallén %d" % station_number, "%d Stationsalln" % station_number,
			"Statoinsalle\u0301n %d" % station_number,
			"\u00a0Statoinsallén\u202f%d\u00a0" % station_number]:
		search.text = query
		search.text_changed.emit(query)
		if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue" \
				or street.selected != 1 or number.get_item_text(number.selected) != str(station_number) or go.disabled:
			fail("Expected the mistyped full address to preselect the exact house number: " + query)
			return
	var unknown_number := "Statoinsallén 99999"
	search.text = unknown_number
	search.text_changed.emit(unknown_number)
	if street.item_count != 1 or not go.disabled:
		fail("Address suggestions must never replace a mistyped or unknown house number")
		return
	for query in ["Stationsallé", "stationsalle", "  Stationsallén  ", "\u202fStationsallén\u00a0"]:
		search.text = query
		search.text_changed.emit(query)
		if street.item_count != 2 or street.get_item_text(1) != "Stationsallén":
			fail("Address search did not find the same localized street for " + query)
			return
		street.select(1)
		street.item_selected.emit(1)
		if number.item_count < 3 or number.get_item_text(1) == number.get_item_text(2) or not go.disabled:
			fail("Street search must offer house numbers without silently routing")
			return
	TranslationServer.set_locale("fi")
	search.text = "Station Avenue"
	search.text_changed.emit(search.text)
	if street.item_count != 1 or not go.disabled:
		fail("The Finnish picker must filter by localized street names")
		return
	for query in ["Aseman puistoktu", "Aseman puisotkatu"]:
		search.text = query
		search.text_changed.emit(query)
		if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue" \
				or street.selected != 1 or number.selected != 0 or not go.disabled:
			fail("Expected a Finnish street suggestion without automatic routing for " + query)
			return
	var finnish_address := "Aseman puistoktu\u202f%d" % station_number
	search.text = finnish_address
	search.text_changed.emit(finnish_address)
	if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue" \
			or number.get_item_text(number.selected) != str(station_number) or go.disabled:
		fail("Expected the Finnish typo to preserve the house number")
		return
	TranslationServer.set_locale("nb")
	for query in ["Stasjonsalléen", "STASJONSALLÉEN", "stasjonsalléen"]:
		search.text = query
		search.text_changed.emit(query)
		if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue":
			fail("Norwegian address search must ignore case: " + query)
			return
	TranslationServer.set_locale("sv")
	await process_frame
	search.text = "Stationsallén"
	search.text_changed.emit(search.text)
	if street.item_count != 2:
		fail("Expected visible Swedish suggestions before the language change")
		return
	TranslationServer.set_locale("fi")
	await process_frame
	var localized_suggestions := 0
	for index in range(1, street.item_count):
		var key: String = street.get_item_metadata(index)
		if street.get_item_text(index) == TranslationServer.translate(key):
			localized_suggestions += 1
	if not map.visible or not search.text.is_empty() or localized_suggestions != picker.streets.size():
		fail("Changing language with the map open must update the suggestions immediately")
		return
	var previous_address: Dictionary = game.map_goal_address.duplicate()
	for locale in ["de", "en", "es", "fi", "fr", "nb", "sv"]:
		TranslationServer.set_locale(locale)
		var translated_street := TranslationServer.translate("Station Avenue")
		var address_caption := TranslationServer.translate("{number} {street}").format({
			"street": translated_street, "number": foundation_address,
		})
		for query in [address_caption, address_caption.replace(" ", "").replace(",", ""),
				"  " + address_caption.replace(" ", "   ") + "  ",
				"\u00a0" + address_caption.replace(" ", "\u202f") + "\u00a0"]:
			search.text = query
			search.text_changed.emit(query)
			if street.item_count != 2 or street.get_item_metadata(1) != "Station Avenue" or number.selected <= 0 or number.get_item_text(number.selected) != str(foundation_address) or go.disabled:
				fail("A complete localized address must select its house number: " + query)
				return
			if game.map_goal_address != previous_address:
				fail("A complete address must still require confirmation before routing")
				return
	var plot_number := -1
	for index in range(1, number.item_count):
		if number.get_item_text(index) == str(foundation_address):
			plot_number = index
			break
	if plot_number < 0 or not game.free_drive:
		fail("The foundation plot must be listed during free exploration")
		return
	number.select(plot_number)
	number.item_selected.emit(plot_number)
	go.pressed.emit()
	if game.map_goal_address.get("street") != "Station Avenue" or game.map_goal_address.get("number") != foundation_address or not game.free_drive:
		fail("The map did not route to the foundation plot without a job")
		return
	game.map_button.pressed.emit()
	await process_frame
	var confirmed_goal: Vector3 = game.map_goal
	var confirmed_address: Dictionary = game.map_goal_address.duplicate()
	search.text = "Stationsallén"
	search.text_changed.emit(search.text)
	search.clear()
	search.text_changed.emit(search.text)
	if street.item_count != picker.streets.size() + 1 or game.map_goal != confirmed_goal or game.map_goal_address != confirmed_address:
		fail("Clearing the search must restore the street list and keep the confirmed destination")
		return
	picker.refresh({})
	street.select(street_index)
	street.item_selected.emit(street_index)
	var house_index := -1
	for i in range(1, number.item_count):
		if number.get_item_text(i) == "12":
			house_index = i
			break
	if house_index < 0 or not go.disabled:
		fail("The address picker needs a house number before routing")
		return
	number.select(house_index)
	number.item_selected.emit(house_index)
	if go.disabled:
		fail("Selecting an address did not enable navigation")
		return
	var zoom_chart := map.find_child("TownMapChart", true, false)
	var zoom_in := map.find_child("MapZoomIn", true, false) as Button
	var unzoomed_width: float = zoom_chart._aerial_rect().size.x
	zoom_in.pressed.emit()
	zoom_in.pressed.emit()
	assert(zoom_chart.zoom_level == 2 and zoom_in.disabled)
	assert(is_equal_approx(zoom_chart._aerial_rect().size.x, unzoomed_width * 2.0))
	var map_before_drag: Vector2 = zoom_chart.plot(Vector2.ZERO)
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(220, 0)
	zoom_chart._gui_input(drag)
	assert(not zoom_chart.plot(Vector2.ZERO).is_equal_approx(map_before_drag))
	go.pressed.emit()
	var villa_x: float = game.suburban_villas.LOTS[0]
	var target := Vector3(villa_x, game._surface_height(villa_x,-54.0), -54.0)
	if map.visible or not game.map_goal.is_equal_approx(target) or game.map_goal_heading != Vector2.LEFT:
		fail("The map did not set a route to Verkstadsgatan 12")
		return
	var road_goal := Vector2(target.x,target.z)
	for wide in [false, true]:
		for heading: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
			var origin := road_goal - heading * 12.0
			if heading == Vector2.RIGHT:
				origin.y += 12.0
			var lane: PackedVector2Array = game.navigator.path(origin,road_goal,heading,wide,game.map_goal_heading)
			if lane.size() < 2 or lane[-1] != road_goal or lane[-2].direction_to(lane[-1]).dot(Vector2.LEFT) < .98:
				fail("The villa route did not arrive from the correct lane")
				return
	game._save_checkpoint()
	if game.road_checkpoint.get("map_goal_street") != "Workshop Street" or game.road_checkpoint.get("map_goal_number") != 12:
		fail("The Swedish address was not saved with its language-independent property key")
		return
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.map_goal.is_equal_approx(target) or game.map_goal_heading != Vector2.LEFT:
		fail("The selected address did not survive resuming the trip")
		return
	map = game.get_node("TownMap")
	picker = map.find_child("MapAddressPicker", true, false)
	street = picker.get_node("AddressStreet")
	number = picker.get_node("AddressNumber")
	var chart := map.find_child("TownMapChart", true, false)
	game.map_button.pressed.emit()
	await process_frame
	assert(chart.zoom_level == 2 and game.town_map_zoom == 2)
	var zoom_out := map.find_child("MapZoomOut", true, false) as Button
	zoom_out.pressed.emit()
	zoom_out.pressed.emit()
	assert(chart.zoom_level == 0 and zoom_out.disabled)
	map.hide()
	var bounds: Rect2 = chart.MAP_BOUNDS
	if chart.aerial_texture == null:
		fail("The town map must load the aerial image")
		return
	var image_size: Vector2 = chart.aerial_texture.get_size()
	var top_left: Vector2 = chart.plot(bounds.position)
	var bottom_right: Vector2 = chart.plot(bounds.end)
	var drawn_size := bottom_right - top_left
	if not is_equal_approx(image_size.aspect(), drawn_size.aspect()) \
			or not chart.plot(bounds.get_center()).is_equal_approx(chart.size * 0.5) \
			or drawn_size.x <= 0.0 or drawn_size.y <= 0.0:
		fail("The aerial image and map markers must share a centered north-up projection")
		return
	game.ambulance.position = Vector3(-2.35, game._surface_height(-2.35, 2.35), 2.35)
	var central_signs := {}
	for post: Node3D in get_nodes_in_group("town_street_corners"):
		if post.get_meta("junction") != Vector2.ZERO:
			continue
		for blade in post.get_children():
			if blade.has_meta("street"):
				central_signs[blade.get_meta("street")] = blade.find_children("*", "Label3D", false, false).front()
	if central_signs.size() < 2:
		fail("The central junction must show both street names")
		return
	for locale in ["de", "es", "fi", "fr", "nb", "sv", "en"]:
		TranslationServer.set_locale(locale)
		game.map_button.pressed.emit()
		await process_frame
		if street.selected <= 0 or street.get_item_metadata(street.selected) != "Workshop Street" \
				or street.text != TranslationServer.translate("Workshop Street") or number.text != "12" \
				or chart.address_goal != road_goal or not game.map_goal.is_equal_approx(target):
			fail("The restored address or marker changed after switching to " + locale)
			return
		if locale == "fr":
			var hyphenated_faces := 0
			for post: Node3D in get_nodes_in_group("town_street_corners"):
				if not game.is_ancestor_of(post):
					continue
				for blade in post.get_children():
					if blade.get_meta("street", "") != "Filling Station Road":
						continue
					for label: Label3D in blade.find_children("*", "Label3D", false, false):
						if label.atr(label.text) != "Route de la Station-service":
							fail("The hyphenated French street name differs from the catalogue on a sign face")
							return
						hyphenated_faces += 1
			if hyphenated_faces < 2:
				fail("Expected both faces of a hyphenated French street sign")
				return
		var compared := 0
		for index in range(1, street.item_count):
			var key: String = street.get_item_metadata(index)
			if not central_signs.has(key):
				continue
			var label: Label3D = central_signs[key]
			if street.get_item_text(index) != label.atr(label.text):
				fail("Map and central junction disagree for %s in %s" % [key, locale])
				return
			compared += 1
		if compared == 0:
			fail("No addressable street at the central junction was checked")
			return
		if locale != "en":
			map.hide()
	if "--screenshot" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		map.get_texture().get_image().save_png("/tmp/harbor-active-address.png")
	map.hide()
	var walk_target: Vector3 = game._address_route_target(game.map_goal_address, true)
	game.walker.position = game.ambulance.position
	game.walker.show()
	game._update_route_arrows()
	if not game.map_goal.is_equal_approx(walk_target) or game.map_goal_heading != Vector2.ZERO:
		fail("Leaving the vehicle did not switch the address route to the sidewalk")
		return
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.walker.visible or not game.map_goal.is_equal_approx(walk_target):
		fail("The walking address route did not survive resuming the trip")
		return
	game.walker.hide()
	game._update_route_arrows()
	if not game.map_goal.is_equal_approx(target) or game.map_goal_heading != Vector2.LEFT:
		fail("Returning to the vehicle did not restore the correct arrival lane")
		return
	game.map_goal = Vector3(-35,game._surface_height(-35,-2.35),-2.35)
	game.map_goal_heading = Vector2.LEFT
	game.ambulance.position = Vector3(-35,game._surface_height(-35,2.35),2.35)
	game._update_route_arrows()
	if not game.map_goal.is_finite():
		fail("The address route ended while the car was across the street")
		return
	game.ambulance.position = game.map_goal
	game._update_route_arrows()
	if game.map_goal.is_finite() or game.map_goal_heading != Vector2.ZERO:
		fail("The route was not cleared on arrival in the correct lane")
		return
	TranslationServer.set_locale("sv")
	game.ambulance.position = Vector3(-35,game._surface_height(-35,2.35),2.35)
	game.map_button.pressed.emit()
	await process_frame
	map = game.get_node("TownMap")
	picker = map.find_child("MapAddressPicker", true, false)
	var cancel := map.find_child("CancelRoute", true, false) as Button
	if cancel.visible:
		fail("The map offered to cancel a completed address route")
		return
	picker.chosen.emit(game.address_signs.entries[0])
	game.map_button.pressed.emit()
	await process_frame
	if not cancel.visible or cancel.atr(cancel.text) != "Avbryt vägvisning":
		fail("The active address route did not offer localized cancellation")
		return
	cancel.pressed.emit()
	if map.visible or game.map_goal.is_finite() or not game.map_goal_address.is_empty() or game.road_checkpoint.has("map_goal"):
		fail("Cancelling did not clear and save the address route")
		return
	var west: Dictionary = {}
	var east: Dictionary = {}
	for entry: Dictionary in game.address_signs.entries:
		if west.is_empty() and entry.frontage.x < 50 and entry.street == "Main Street":
			west = entry
		if east.is_empty() and entry.frontage.x > 90 and entry.street == "Quay Street":
			east = entry
	if west.is_empty() or east.is_empty():
		fail("Expected street addresses on both banks of the canal")
		return
	game.map_button.pressed.emit()
	await process_frame
	picker.chosen.emit(west)
	game.map_button.pressed.emit()
	await process_frame
	picker.chosen.emit(east)
	game.map_button.pressed.emit()
	await process_frame
	chart = map.find_child("TownMapChart", true, false)
	var quay_target: Vector3 = game._address_route_target(east, false)
	var crossed_bridge := false
	for index in range(1, chart.route_preview.size()):
		var start: Vector2 = chart.route_preview[index - 1]
		var end: Vector2 = chart.route_preview[index]
		if start.x <= 71.0 and end.x > 71.0:
			var bridge_z := lerpf(start.y, end.y, inverse_lerp(start.x, end.x, 71.0))
			crossed_bridge = minf(absf(bridge_z), absf(bridge_z + 48.0)) < 5.0
			break
	if game.map_goal_address.get("street") != east.street or game.map_goal_address.get("number") != east.number or not game.map_goal.is_equal_approx(quay_target) or not crossed_bridge:
		fail("Replacing the west-bank address must point across a bridge to the east-bank street")
		return
	if chart.route_preview.is_empty() or not chart.route_preview[-1].is_equal_approx(Vector2(quay_target.x, quay_target.z)):
		fail("The map route did not end at the selected quay address")
		return
	street = picker.find_child("AddressStreet", true, false)
	number = picker.find_child("AddressNumber", true, false)
	var selected_street: int = street.selected
	var selected_number: int = number.selected
	var selected_route: Dictionary = game.map_goal_address.duplicate()
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_MIDDLE
	mouse.pressed = true
	Input.parse_input_event(mouse)
	mouse = mouse.duplicate()
	mouse.pressed = false
	Input.parse_input_event(mouse)
	Input.flush_buffered_events()
	await process_frame
	street.grab_focus()
	var pad := InputEventJoypadButton.new()
	pad.device = 1
	pad.button_index = JOY_BUTTON_DPAD_RIGHT
	pad.pressed = true
	map.push_input(pad)
	pad = pad.duplicate()
	pad.pressed = false
	map.push_input(pad)
	await process_frame
	if map.gui_get_focus_owner() == street:
		fail("The map did not handle controller navigation")
		return
	if not map.visible or street.selected != selected_street or number.selected != selected_number or game.map_goal_address != selected_route or not game.map_goal.is_equal_approx(quay_target):
		fail("Switching input while the map is open must preserve the selected address and route")
		return
	map.hide()
	# Place the car away from the road before using the in-game recovery control.
	game.ambulance.global_position = Vector3(-34, 0, 13)
	game.speed = 0
	game.map_button.pressed.emit()
	await process_frame
	var stranded_position: Vector2 = chart.player
	map.hide()
	game.phone.recovery_button.pressed.emit()
	if game.phone.handset.is_visible_in_tree():
		game.phone.toggle_with_focus()
	var recovered: Vector3 = game.ambulance.global_position
	game.map_button.pressed.emit()
	await process_frame
	var recovered_position := Vector2(recovered.x, recovered.z)
	if not map.visible or game.message != "Back in a safe place." or recovered_position.distance_to(stranded_position) < 5.0:
		fail("The recovery control did not return the stranded car to the road")
		return
	if not chart.player.is_equal_approx(recovered_position) or game.map_goal_address != selected_route:
		fail("Reopening the map after recovery must show the new car position and keep the destination")
		return
	if chart.route_preview.is_empty() or not chart.route_preview[-1].is_equal_approx(Vector2(quay_target.x, quay_target.z)):
		fail("The destination route must still be available after recovery")
		return
	search = picker.get_node("AddressSearch") as LineEdit
	search.grab_focus()
	search.edit()
	var paused_in_map: bool = game.paused
	for keycode in [KEY_P, KEY_1]:
		var key := InputEventKey.new()
		key.keycode = keycode
		key.unicode = "p".unicode_at(0) if keycode == KEY_P else "1".unicode_at(0)
		key.pressed = true
		map.window_input.emit(key)
		if not map.visible:
			fail("An address character triggered a map shortcut")
			return
		map.push_input(key)
	if search.text != "p1" or game.paused != paused_in_map:
		fail("Typing p1 in the address field must leave the map and pause state intact")
		return
	search.select_all()
	if search.get_selected_text() != "p1":
		fail("The address text must be selected before closing the map")
		return
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	map.window_input.emit(escape)
	if not map.visible:
		fail("The first Escape must leave the map open while editing")
		return
	map.push_input(escape)
	if search.is_editing():
		fail("The first Escape must end text editing")
		return
	map.window_input.emit(escape)
	if map.visible or game.paused:
		fail("The second Escape must close the map and resume driving")
		return
	var open_map := InputEventKey.new()
	open_map.keycode = game.map_key
	open_map.pressed = true
	await process_frame
	root.push_input(open_map)
	await process_frame
	if not map.visible or not search.text.is_empty() or search.has_selection() or search.is_editing():
		fail("Reopening the map by keyboard must reset the address search: visible=%s, text=%s, selection=%s, editing=%s" % [
			map.visible, search.text, search.has_selection(), search.is_editing()
		])
		return
	if map.gui_get_focus_owner() != street or game.map_goal_address != selected_route:
		fail("Reopening the map must focus the street picker and keep the confirmed address")
		return
	map.hide()
	var struck := false
	for entry in game.street_signals.breakable_furniture:
		if entry.mast.is_in_group("town_street_corners"):
			var impact_point: Vector3 = entry.mast.global_position
			var approach := Transform3D(Basis.IDENTITY, impact_point + Vector3.BACK * 3)
			game.street_signals.strike_masts(approach, impact_point, .24, .4, .45)
			struck = entry.get("broken", false) and not game.roadside_solids.has(entry.bounds)
			break
	if not struck:
		fail("A struck street corner must release its roadside obstacle")
		return
	print(corner_count, " corners, ", names.size(), " street names, ", addresses.size(), " unique property addresses.")
	game._finish_quit(false)

func check_address_waypoints(game: Node) -> bool:
	for address in game.address_signs.entries:
		var walk: Vector3 = game._address_route_target(address, true)
		var drive: Vector3 = game._address_route_target(address, false)
		if not game._on_foot_clear(walk) or not game._feet_supported(drive) or not game._play_bounds().has_point(Vector2(drive.x,drive.z)):
			fail("Invalid address waypoint: %s %d" % [address.street,address.number])
			return false
	return true

func check_picker_addresses(picker: Node, street: OptionButton, number: OptionButton, addresses: Dictionary) -> bool:
	var listed_addresses := {}
	var has_mixed_width_numbers := false
	for index in range(1, street.item_count):
		street.select(index)
		street.item_selected.emit(index)
		var street_key: String = street.get_item_metadata(index)
		var previous_number := 0
		for house in range(1, number.item_count):
			var label := number.get_item_text(house)
			var key := "%s %s" % [street_key, label]
			var entry: Dictionary = picker.visible_addresses[house - 1]
			if not addresses.has(key) or listed_addresses.has(key) or not label.is_valid_int() or label.to_int() <= previous_number or entry.street != street_key or str(entry.number) != label:
				fail("Incorrect, duplicate or unsorted address in the map picker: " + key)
				return false
			has_mixed_width_numbers = has_mixed_width_numbers or (previous_number in range(1, 10) and label.to_int() >= 10)
			previous_number = label.to_int()
			listed_addresses[key] = true
	if listed_addresses.size() != addresses.size():
		fail("The map address picker is missing signed properties")
		return false
	if not has_mixed_width_numbers:
		fail("Address ordering must be exercised on a street with one- and two-digit numbers")
		return false
	return true

func check_address_locale(game: Node, locale: String, names: Dictionary, street_labels: Array[Label3D],
		plates: Array[Node], addresses: Dictionary) -> bool:
	var local_names := {}
	for key: String in names:
		var caption := String(TranslationServer.translate(key))
		if caption.strip_edges().is_empty() or (locale != "en" and caption == key):
			fail("Missing street translation in " + locale + ": " + key)
			return false
		for other_caption: String in local_names:
			if caption.strip_edges().naturalnocasecmp_to(other_caption.strip_edges()) == 0:
				fail("Ambiguous street labels in %s: %s and %s (%s)" % [locale, key, local_names[other_caption], caption])
				return false
		local_names[caption] = key
	for label in street_labels:
		var expected_name := String(TranslationServer.translate(label.text))
		if label.atr(label.text) != expected_name or not fits(label, expected_name):
			fail("Corner translation does not fit in " + locale + ": " + expected_name)
			return false
	for plate: Node3D in plates:
		var local_street := String(TranslationServer.translate(plate.get_meta("street")))
		var number := str(plate.get_meta("number"))
		var expected_address := number + " " + local_street if locale == "en" else number + ", " + local_street if locale == "fr" else local_street + " " + number
		var label: Label3D = addresses["%s %s" % [plate.get_meta("street"), number]]
		if label.text != expected_address or not fits(label, expected_address):
			fail("Address translation does not match or fit in " + locale + ": " + expected_address)
			return false
	var turn_points := PackedVector2Array([Vector2(0,-10),Vector2.ZERO,Vector2(10,0)])
	var turn: String = game.navigator.turn_preview(turn_points, Vector2.DOWN, true)
	if not turn.ends_with(TranslationServer.translate("Main Street")):
		fail("Turn hint in %s was %s, expected %s" % [locale, turn, TranslationServer.translate("Main Street")])
		return false
	return true

func fits(label: Label3D, text: String) -> bool:
	var font := label.font if label.font else ThemeDB.fallback_font
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
	return width * label.pixel_size <= float(label.get_meta("available_width")) + .005

func fail(message: String) -> void:
	printerr(message)
	quit(1)
