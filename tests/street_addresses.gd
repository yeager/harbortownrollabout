extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var graph: AStar2D = game.navigator.graph
	var corners := {}
	var names := {}
	var street_labels: Array[Label3D] = []
	for post: Node3D in get_nodes_in_group("town_street_corners"):
		var at: Vector2 = post.get_meta("junction")
		var quadrant: Vector2 = post.get_meta("quadrant")
		var key := Vector4(at.x, at.y, quadrant.x, quadrant.y)
		if corners.has(key):
			fail("Duplicate sign at " + str(key))
			return
		corners[key] = true
		for blade in post.get_children():
			if not blade.has_meta("street"):
				continue
			var street: String = blade.get_meta("street")
			var labels := blade.find_children("*", "Label3D", false, false)
			if labels.size() != 2 or labels[0].text != street or labels[1].text != street:
				fail("Corner needs two readable faces for " + street)
				return
			names[street] = true
			street_labels.append_array(labels)
	var expected := 0
	for id in graph.get_point_ids():
		var at := graph.get_point_position(id)
		var directions := []
		for neighbour in graph.get_point_connections(id):
			directions.append((graph.get_point_position(neighbour)-at).sign())
		for dx in [-1, 1]:
			for dz in [-1, 1]:
				if Vector2(dx,0) in directions and Vector2(0,dz) in directions:
					expected += 1
					if not corners.has(Vector4(at.x,at.y,dx,dz)):
						fail("Missing sign at " + str(at))
						return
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
	var turn_points := PackedVector2Array([Vector2(0,-10),Vector2.ZERO,Vector2(10,0)])
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var local_names := {}
		for key: String in names:
			var caption := String(TranslationServer.translate(key))
			if (locale != "en" and caption == key) or local_names.has(caption):
				fail("Missing or ambiguous street translation in " + locale + ": " + key)
				return
			local_names[caption] = true
		for label in street_labels:
			var expected_name := String(TranslationServer.translate(label.text))
			if label.atr(label.text) != expected_name or not fits(label, expected_name):
				fail("Corner translation does not fit in " + locale + ": " + expected_name)
				return
		for plate: Node3D in plates:
			var local_street := String(TranslationServer.translate(plate.get_meta("street")))
			var number := str(plate.get_meta("number"))
			var expected_address := number + " " + local_street if locale == "en" else number + ", " + local_street if locale == "fr" else local_street + " " + number
			var label: Label3D = addresses["%s %s" % [plate.get_meta("street"), number]]
			if label.text != expected_address or not fits(label, expected_address):
				fail("Address translation does not match or fit in " + locale + ": " + expected_address)
				return
		var turn: String = game.navigator.turn_preview(turn_points, Vector2.DOWN, true)
		if not turn.ends_with(TranslationServer.translate("Main Street")):
			fail("Turn hint does not use the street catalog in " + locale)
			return
	game.traffic_data.clear()
	for address in game.address_signs.entries:
		var walk: Vector3 = game._address_route_target(address, true)
		var drive: Vector3 = game._address_route_target(address, false)
		if not game._on_foot_clear(walk) or not game._feet_supported(drive) or not game._play_bounds().has_point(Vector2(drive.x,drive.z)):
			fail("Invalid address waypoint: %s %d" % [address.street,address.number])
			return
	game.free_drive = true
	TranslationServer.set_locale("sv")
	game.map_button.pressed.emit()
	await process_frame
	var map: AcceptDialog = game.get_node("TownMap")
	var picker := map.find_child("MapAddressPicker", true, false)
	var street: OptionButton = picker.get_node("AddressStreet")
	var number: OptionButton = picker.get_node("AddressNumber")
	var go: Button = picker.get_node("AddressRoute")
	var street_index := -1
	for i in range(1, street.item_count):
		if street.get_item_text(i) == "Verkstadsgatan":
			street_index = i
			break
	if not map.visible or not picker.visible or street_index < 0 or not go.disabled:
		fail("The map address picker did not open with a localized street list")
		return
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
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.map_goal.is_equal_approx(target) or game.map_goal_heading != Vector2.LEFT:
		fail("The selected address did not survive resuming the trip")
		return
	TranslationServer.set_locale("en")
	game.map_button.pressed.emit()
	await process_frame
	map = game.get_node("TownMap")
	picker = map.find_child("MapAddressPicker", true, false)
	street = picker.get_node("AddressStreet")
	number = picker.get_node("AddressNumber")
	var chart := map.find_child("TownMapChart", true, false)
	if street.selected <= 0 or street.get_item_metadata(street.selected) != game.map_goal_address.street or street.text != TranslationServer.translate(game.map_goal_address.street) or number.text != "12" or chart.address_goal != road_goal:
		fail("The map did not restore the localized active address and its marker")
		return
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
	print(corners.size(), " corners, ", names.size(), " street names, ", addresses.size(), " unique property addresses.")
	game._finish_quit(false)

func fits(label: Label3D, text: String) -> bool:
	var font := label.font if label.font else ThemeDB.fallback_font
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
	return width * label.pixel_size <= float(label.get_meta("available_width")) + .005

func fail(message: String) -> void:
	printerr(message)
	quit(1)
