extends SceneTree
## Exercise each road vehicle through the menu and the normal driving routine.

func _initialize() -> void:
	call_deferred("check_gallery")

func check_left_indicator_cycle(game) -> bool:
	var signals = game.driven_turn_signals
	var prior_steady: bool = game.steady_player_lights
	var prior_calm: bool = game.calm_mode
	game.steady_player_lights = false
	game.calm_mode = false
	var prior_steering: float = game.steering
	game.steering = -.65
	game._update_traffic(0.0)
	var only_left_lit: bool = signals.direction == -1 \
		and signals.left.all(func(lamp: MeshInstance3D): return lamp.visible) \
		and not signals.right.any(func(lamp: MeshInstance3D): return lamp.visible)
	game._update_traffic(.41)
	var blinked_off: bool = signals.direction == -1 \
		and not (signals.left + signals.right).any(func(lamp: MeshInstance3D): return lamp.visible)
	game.steering = 0.0
	game._update_traffic(0.0)
	var cancelled: bool = signals.direction == 0 \
		and not (signals.left + signals.right).any(func(lamp: MeshInstance3D): return lamp.visible)
	game.steering = prior_steering
	game.steady_player_lights = prior_steady
	game.calm_mode = prior_calm
	return only_left_lit and blinked_off and cancelled

func check_y5_wheels(game) -> bool:
	for scene in [
		preload("res://vehicles/luxury_suv.glb"),
		preload("res://vehicles/traffic_suv_blue.glb"),
		preload("res://vehicles/traffic_suv_silver.glb"),
	]:
		var model := scene.instantiate() as Node3D
		root.add_child(model)
		var front := 0
		var rear := 0
		for mesh in model.find_children("*", "MeshInstance3D", true, false):
			if not (mesh.name.begins_with("Performance tire") or mesh.get_parent().name.begins_with("Performance tire")):
				continue
			var bounds: AABB = (model.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
			var axle := bounds.get_center().z
			if absf(bounds.size.y - bounds.size.z) > .001 or absf(absf(axle) - 1.4875) > .001 or absf(bounds.position.y) > .001:
				printerr("Y5 tire is out of round, off its axle, or above the road in ", scene.resource_path)
				model.free()
				return false
			if axle < 0.0:
				front += 1
			else:
				rear += 1
		if front != 2 or rear != 2:
			printerr("Expected two Y5 tires per axle in ", scene.resource_path)
			model.free()
			return false
		var pivots: Array[Node3D] = game._rig_wheels(model)
		if pivots.size() != 4:
			printerr("Expected four rolling Y5 wheels in ", scene.resource_path)
			model.free()
			return false
		for pivot in pivots:
			var valves := pivot.find_children("Tire valve*", "MeshInstance3D", false, false)
			var caliper := pivot.get_parent().find_child("Red brake caliper*", false, false)
			if valves.size() != 3 or not caliper:
				printerr("Y5 wheel valves must roll with the rim and calipers must stay on the knuckle in ", scene.resource_path)
				model.free()
				return false
		model.free()
	return true

func check_wipers(game, spindle_pattern: String) -> bool:
	var spindles: Array[Node] = game.vehicle_model.find_children(spindle_pattern, "MeshInstance3D", true, false)
	var pivots: Array[Node3D] = game.wiper_pivots
	var expected_count := 2
	if game.vehicle_index in [game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
		spindles.append_array(game.vehicle_model.find_children("Rear wiper spindle", "MeshInstance3D", true, false))
		expected_count = 3
	if game.vehicle_index == game.QUATTRO:
		spindles.append_array(game.vehicle_model.find_children("Rear wiper spindle cap", "MeshInstance3D", true, false))
		expected_count = 3
	if spindles.size() != expected_count or pivots.size() != expected_count:
		return false
	for i in pivots.size():
		var spindle := spindles[i] as MeshInstance3D
		if not pivots[i].global_position.is_equal_approx(spindle.to_global(spindle.get_aabb().get_center())):
			return false
	game.weather.intensity = Vector2.RIGHT
	if game.vehicle_index in [game.QUATTRO, game.FAMILY_ESTATE]:
		var window_name := "Hatch glass" if game.vehicle_index == game.QUATTRO else "Tailgate glass"
		if not check_rear_wiper_clearance(game, window_name):
			return false
	elif game.vehicle_index == game.A_TRACTOR:
		if not check_tractor_wiper_clearance(game):
			return false
	else:
		game._advance_wipers(PI / 5.4)
	var swept := pivots.all(func(pivot: Node3D): return not pivot.basis.is_equal_approx(Basis.IDENTITY))
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(TAU)
	return swept and pivots.all(func(pivot: Node3D): return pivot.basis.is_equal_approx(Basis.IDENTITY))

func check_tractor_wiper_clearance(game) -> bool:
	var model: Node3D = game.vehicle_model
	var screen := model.find_child("Raked wraparound windscreen", true, false) as MeshInstance3D
	var blades := model.find_children("Windscreen wiper rubber edge*", "MeshInstance3D", true, false)
	if not screen or blades.size() != 2:
		return false
	var screen_to_model := model.global_transform.affine_inverse() * screen.global_transform
	var vertices := screen.mesh.get_faces()
	var plane := Plane(screen_to_model * vertices[0], screen_to_model * vertices[1], screen_to_model * vertices[2])
	var outline := PackedVector2Array()
	for vertex in vertices:
		var point := screen_to_model * vertex
		outline.append(Vector2(point.x, point.y))
	outline = Geometry2D.convex_hull(outline)
	for sample in range(17):
		if sample:
			game._advance_wipers(PI / (16.0 * 5.4))
		for blade: MeshInstance3D in blades:
			var blade_to_model := model.global_transform.affine_inverse() * blade.global_transform
			for vertex in blade.mesh.get_faces():
				var point := blade_to_model * vertex
				var gap := plane.distance_to(point)
				if gap < -.0005 or gap > .01 or not Geometry2D.is_point_in_polygon(Vector2(point.x, point.y), outline):
					printerr("A-tractor wiper misses the windscreen at sweep sample ", sample, ", gap=", gap)
					return false
	return true

func check_rear_wiper_clearance(game, window_name: String) -> bool:
	var car: Node3D = game.vehicle_model
	var window := car.find_child(window_name, true, false) as MeshInstance3D
	var blade := car.find_child("Rear wiper rubber edge", true, false) as MeshInstance3D
	if not window or not blade:
		return false
	var glass_to_car := car.global_transform.affine_inverse() * window.global_transform
	var glass_vertices := window.mesh.get_faces()
	var glass_triangles: Array[PackedVector2Array] = []
	for i in range(0, glass_vertices.size(), 3):
		var triangle := PackedVector2Array()
		for vertex in glass_vertices.slice(i, i + 3):
			var point := glass_to_car * vertex
			triangle.append(Vector2(point.x, point.z))
		glass_triangles.append(triangle)
	for sample in range(9):
		if sample > 0:
			game._advance_wipers(PI / (8.0 * 5.4))
		var blade_to_car := car.global_transform.affine_inverse() * blade.global_transform
		for vertex in blade.mesh.get_faces():
			var point := blade_to_car * vertex
			var projected := Vector2(point.x, point.z)
			if not glass_triangles.any(func(triangle: PackedVector2Array): return Geometry2D.is_point_in_polygon(projected, triangle)):
				printerr("The rear wiper blade left ", window_name, " at sweep sample ", sample)
				return false
	return true

func check_family_estate_identity(car: Node3D) -> bool:
	var shell := car.find_child("White estate body", true, false) as MeshInstance3D
	if not shell:
		return false
	var enamel := shell.get_active_material(0) as StandardMaterial3D
	if not enamel:
		return false
	var paint := enamel.albedo_color
	if minf(paint.r, minf(paint.g, paint.b)) < .85 or maxf(paint.r, maxf(paint.g, paint.b)) - minf(paint.r, minf(paint.g, paint.b)) > .035:
		return false
	var lettering := car.find_children("ARASH lettering*", "MeshInstance3D", true, false)
	if lettering.size() != 2:
		return false
	for plate_name in ["Front registration plate", "Rear registration plate"]:
		var plate := car.find_child(plate_name, true, false) as MeshInstance3D
		if not plate:
			return false
		var plate_center := car.to_local(plate.to_global(plate.get_aabb().get_center()))
		var centered_text := false
		for part: MeshInstance3D in lettering:
			var text_center := car.to_local(part.to_global(part.get_aabb().get_center()))
			var delta := text_center - plate_center
			if absf(delta.x) < .04 and absf(delta.y) < .04 and delta.z * signf(plate_center.z) > 0 and absf(delta.z) < .03:
				centered_text = true
				break
		if not centered_text:
			return false
	return true

func check_gallery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if not check_y5_wheels(game):
		quit(1)
		return
	for item: Dictionary in game.traffic_data + game.tram.road_cars:
		var model: Node3D = item.model
		var driver := model.get_node_or_null("TrafficOccupants/Driver") as Node3D
		if item.pedals != null:
			driver = model.find_child("Cyclist head*", true, false) as Node3D
		elif item.has("rider"):
			driver = item.rider
		if driver == null or not driver.is_visible_in_tree():
			printerr("Missing driver in automatic traffic for ", model.scene_file_path)
			quit(1)
			return
	var passenger_counts := {}
	var random: RandomNumberGenerator = game.traffic_occupant_random
	var saved_state := random.state
	random.seed = 4518
	const TRAFFIC_SUV := preload("res://vehicles/traffic_suv_blue.glb")
	for sample in 20:
		var suv := TRAFFIC_SUV.instantiate() as Node3D
		game.add_child(suv)
		game._add_traffic_occupants(suv, TRAFFIC_SUV.resource_path)
		var occupants := suv.get_node("TrafficOccupants")
		if not occupants.get_node("Driver").is_visible_in_tree() or occupants.get_child_count() > 4:
			printerr("The traffic SUV needs one driver and at most three passengers")
			quit(1)
			return
		var occupied_seats: Array[Vector3] = []
		for person: Node3D in occupants.get_children():
			if not person.is_visible_in_tree() or occupied_seats.has(person.position):
				printerr("Traffic SUV occupants must be visible and use separate seats")
				quit(1)
				return
			occupied_seats.append(person.position)
		passenger_counts[occupants.get_child_count() - 1] = true
		suv.free()
	random.state = saved_state
	if not passenger_counts.has(0) or passenger_counts.size() < 3:
		printerr("Traffic SUVs need varied passenger counts, including driver-only trips")
		quit(1)
		return
	game.steady_player_lights = true
	var expected_tiles: int = game.VEHICLE_NAMES_ALL.size() + game.EXTRA_GALLERY_NAMES.size()
	if game.vehicle_selector.get_child_count() != expected_tiles:
		printerr("Missing vehicle picture buttons")
		quit(1)
		return
	var fictional_names := {
		3: "BWM Y5 N70i",
		game.MULTUM: "Fait Multum",
		game.VOVLO_434: "Vovlo 434",
		game.FAMILY_ESTATE: "Voksmark Passaro",
	}
	for index in fictional_names:
		var tile: Button = game.vehicle_selector.get_child(index)
		if tile.text != fictional_names[index]:
			printerr("Unexpected model name in the vehicle menu: ", tile.text)
			quit(1)
			return
	var thumbnails := {}
	var atlas_image := preload("res://vehicles/menu_thumbnails.png").get_image()
	for tile: Button in game.vehicle_selector.get_children():
		if tile.get_index() == game.TIPPER:
			if tile.icon != preload("res://vehicles/tipper_thumbnail.png") or not tile.icon.get_image().get_used_rect().has_area():
				printerr("Missing standalone tipper picture")
				quit(1)
				return
			continue
		var picture := tile.icon as AtlasTexture
		if not picture or picture.atlas != preload("res://vehicles/menu_thumbnails.png") or thumbnails.has(picture.region):
			printerr("Missing or reused picture on ", tile.text)
			quit(1)
			return
		var image := atlas_image.get_region(Rect2i(picture.region))
		if image.get_used_rect().has_area() == false:
			printerr("Empty vehicle picture on ", tile.text)
			quit(1)
			return
		thumbnails[picture.region] = true
	for index in game.VEHICLE_NAMES_ALL.size():
		game.mode = "menu"
		var tile: Button = game.vehicle_selector.get_child(index)
		tile.pressed.emit()
		game.start_button.pressed.emit()
		var start: Transform3D = game.ambulance.transform
		Input.action_press("ui_up")
		Input.action_press("ui_right", .35)
		var before_last_frame: Vector3
		for frame in 60:
			before_last_frame = game.ambulance.global_position
			game._drive(1.0/60.0)
		Input.action_release("ui_up")
		Input.action_release("ui_right")
		var travel: float = start.origin.distance_to(game.ambulance.position)
		var turn: float = start.basis.z.angle_to(game.ambulance.basis.z)
		if game.vehicle_index != index or travel < .3 or turn < .005:
			printerr("Menu driving failed for ",tile.text," distance=",travel," turn=",turn)
			quit(1)
			return
		if not game.road_driver.is_visible_in_tree():
			printerr("Missing driver in exterior driving view for ", tile.text)
			quit(1)
			return
		if index in [game.REFUSE, game.ICE_CREAM]:
			var pane_pattern := "Panoramic windshield*" if index == game.REFUSE else "Swept windscreen*"
			for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var panes: Array[Node] = model.find_children(pane_pattern, "MeshInstance3D", true, false)
				var expected_panes := 1 if index == game.REFUSE else 2
				if panes.size() != expected_panes:
					printerr("Missing front windscreen panes for ", model.name)
					quit(1)
					return
				for pane: MeshInstance3D in panes:
					var glass := pane.get_active_material(0) as BaseMaterial3D
					if glass == null or glass.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED or not is_equal_approx(glass.albedo_color.a, .33):
						printerr("Incorrect front windscreen transparency for ", model.name, ": ", pane.get_active_material(0), " mode=", glass.transparency if glass else -1, " alpha=", glass.albedo_color.a if glass else -1.0)
						quit(1)
						return
		if index == game.A_TRACTOR:
			if game.player_wheels.size() != 4:
				printerr("The A-tractor needs four rolling wheels")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				var valves := wheel.find_children("Tire valve*", "MeshInstance3D", false, false)
				var spokes := wheel.find_children("Alloy wheel spoke*", "MeshInstance3D", false, false)
				if valves.size() != 3 or spokes.size() != 10 or is_zero_approx(wheel.rotation.x):
					printerr("Each A-tractor wheel must roll with ten spokes and all three valve parts")
					quit(1)
					return
				if not wheel.find_child("Brake disc*", false, false) or not wheel.get_parent().find_child("A-tractor brake caliper*", false, false):
					printerr("A-tractor discs must roll while calipers stay on the knuckles")
					quit(1)
					return
		if index == game.FAMILY_ESTATE:
			if tile.get_meta("vehicle_name") != "Voksmark Passaro" or not check_family_estate_identity(game.vehicle_model) or not check_family_estate_identity(game.parked_cars[index]):
				printerr("Passaro must retain its white enamel and centered ARASH plates in both game models")
				quit(1)
				return
		if index in [0, 3, game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.QUATTRO, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE, game.A_TRACTOR]:
			var spindle_pattern: String = {
				0: "Windscreen wiper spindle*",
				3: "Windscreen wiper spindle cap*",
				game.ELECTRIC_SEDAN: "Windscreen wiper spindle*",
				game.MINI_CABRIO: "Windscreen wiper spindle*",
				game.QUATTRO: "Wiper spindle shroud*",
				game.MULTUM: "Windscreen wiper spindle*",
				game.VOVLO_434: "Wiper pivot*",
				game.FAMILY_ESTATE: "Windscreen wiper spindle*",
				game.A_TRACTOR: "Windscreen wiper spindle*",
			}[index]
			if not check_wipers(game, spindle_pattern):
				printerr("Wipers must swing around their modeled spindles and park after rain on ", tile.text)
				quit(1)
				return
		game._update_traffic(0.0)
		var signals = game.driven_turn_signals
		if signals.left.size() < 2 or signals.right.size() < 2 or signals.direction != 1:
			printerr("Missing paired turn indicators or right turn intent on ", tile.text)
			quit(1)
			return
		if not signals.right.all(func(lamp: MeshInstance3D): return lamp.visible) or signals.left.any(func(lamp: MeshInstance3D): return lamp.visible):
			printerr("Turning right did not light only the right side of ", tile.text)
			quit(1)
			return
		if not check_left_indicator_cycle(game):
			printerr("Left indicator failed to flash or cancel on ", tile.text)
			quit(1)
			return
		if tile.text in ["Saav 97", "BWM M3 E33"] or index in [0, game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MONSTER_TRUCK, game.SHOPPER, game.A_TRACTOR, game.ICE_CREAM, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
			var prefixes := ["Front amber indicator", "Rear indicator lens"]
			if index in [game.A_TRACTOR, game.VOVLO_434, game.FAMILY_ESTATE]:
				prefixes.append("Side indicator lens")
			for lamps in [signals.left, signals.right]:
				var names: Array = lamps.map(func(lamp: MeshInstance3D): return String(lamp.get_parent().name))
				for prefix in prefixes:
					if not names.any(func(lens_name: String): return lens_name.begins_with(prefix)):
						printerr("An indicator is missing its modeled lens on ", tile.text)
						quit(1)
						return
		if index == 0:
			for wheel: Node3D in game.player_wheels:
				if not wheel.find_child("Brake disc*", false, false) or wheel.get_parent().find_children("Ambulance brake caliper*", "MeshInstance3D", false, false).size() != 2:
					printerr("Ambulance brake discs must roll while their calipers stay on the knuckles")
					quit(1)
					return
		if index == game.FAMILY_ESTATE:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 2:
				printerr("Passaro must have four rolling wheels, two steering knuckles and two rear contacts")
				quit(1)
				return
			for knuckle: Node3D in game.front_knuckles:
				if is_zero_approx(knuckle.rotation.y):
					printerr("Both Passaro front wheels must respond to steering")
					quit(1)
					return
			for wheel: Node3D in game.player_wheels:
				var cap := wheel.find_child("Wheel hub centre cap*", false, false) as MeshInstance3D
				var badge := wheel.find_child("Wheel hub monogram*", false, false) as MeshInstance3D
				if not cap or not badge or is_zero_approx(wheel.rotation.x):
					printerr("Each Passaro hub cap and monogram must turn with its wheel")
					quit(1)
					return
				if wheel.find_children("Tire valve*", "MeshInstance3D", false, false).size() != 3 or not wheel.find_child("Brake disc*", false, false) or not wheel.get_parent().find_child("Estate brake caliper*", false, false):
					printerr("Passaro valves and discs must roll with the wheel while calipers stay on the knuckles")
					quit(1)
					return
		if index == game.ELECTRIC_SEDAN:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Teslo must have four rolling wheels and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				if is_zero_approx(wheel.rotation.x) or wheel.find_children("Alloy wheel swept spoke*", "MeshInstance3D", false, false).size() != 5 or wheel.find_children("Tire valve*", "MeshInstance3D", false, false).size() != 1:
					printerr("Teslo spokes and valves must roll with each wheel")
					quit(1)
					return
				if not wheel.get_parent().find_child("Red brake caliper*", false, false):
					printerr("Teslo brake calipers must stay on the steering knuckles")
					quit(1)
					return
		if index == game.MULTUM:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Multum must have four wheel pivots and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				if is_zero_approx(wheel.rotation.x) or wheel.find_children("Alloy wheel rim lip*", "MeshInstance3D", true, false).size() != 1 or wheel.find_children("Alloy wheel swept spoke*", "MeshInstance3D", true, false).size() != 7:
					printerr("Each Multum wheel must roll with its rim lip and seven spokes")
					quit(1)
					return
		if index == game.VOVLO_434:
			if game.cabin_wheel == null or game.cabin_wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis):
				printerr("The Vovlo 434 cabin wheel must turn while steering")
				quit(1)
				return
			var shell := game.vehicle_model.find_child("Pressed steel body", true, false) as MeshInstance3D
			var cabin := game.vehicle_model.find_child("Painted hatchback cabin", true, false) as MeshInstance3D
			var paint := shell.get_active_material(0) as BaseMaterial3D if shell != null else null
			if paint == null or cabin == null or cabin.get_active_material(0) != paint \
					or paint.albedo_color.r <= paint.albedo_color.g or paint.albedo_color.g <= paint.albedo_color.b:
				printerr("Vovlo 434 must share its orange paint across the body and cabin")
				quit(1)
				return
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2:
				printerr("Vovlo 434 must have four rolling wheels and two steering knuckles")
				quit(1)
				return
			for wheel: Node3D in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("A Vovlo 434 wheel did not roll")
					quit(1)
					return
				for pattern in ["Pressed steel wheel rim*", "Wheel hub cap*", "Tire valve stem*", "Tire valve cap*"]:
					if wheel.find_children(pattern, "MeshInstance3D", true, false).size() != 1:
						printerr("A Vovlo 434 wheel did not carry its ", pattern)
						quit(1)
						return
		if index == game.DAM_PICKUP:
			if game.player_wheels.size() != 4 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 2:
				printerr("DAM pickup axle layout is incomplete")
				quit(1)
				return
			for wheel in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("DAM pickup wheel did not roll")
					quit(1)
					return
		if index == game.QUATTRO:
			if tile.text != "Audo Sport Kvattro" or not game.vehicle_model.find_child("Kvattro badge", true, false):
				printerr("The Sport Kvattro needs its fictional name in the gallery and on the car")
				quit(1)
				return
			var rings: Array = game.vehicle_model.find_children("Polished grille ring*","MeshInstance3D",true,false)
			if rings.size() != 5 or game.cabin_wheel == null or not game.road_driver.visible:
				printerr("Quattro grille or driver layout is incomplete")
				quit(1)
				return
			if game.ambulance.to_local(game.cabin_wheel.global_position).x >= 0.0 or game.road_driver.position.x >= 0.0:
				printerr("Quattro driver or wheel moved off the left seat")
				quit(1)
				return
			for lamps in [signals.left, signals.right]:
				if not lamps.any(func(lamp: MeshInstance3D): return String(lamp.get_parent().name).begins_with("Rear indicator lens")):
					printerr("Quattro rear turn signal is detached from the taillight")
					quit(1)
					return
			var wheel_axis: Vector3 = game.cabin_wheel_axis
			var expected_axis := Vector3(0.0, sin(deg_to_rad(17.0)), cos(deg_to_rad(17.0)))
			var rest_basis: Basis = game.cabin_wheel_rest_basis
			var turned_basis: Basis = rest_basis.inverse() * game.cabin_wheel.basis
			if not wheel_axis.is_equal_approx(expected_axis) or turned_basis.is_equal_approx(Basis.IDENTITY) or not (turned_basis * wheel_axis).is_equal_approx(wheel_axis):
				printerr("Quattro steering wheel must lean toward the dash and turn around its tilted axis")
				quit(1)
				return
		if index in [2, game.PUCH_DAKOTA, game.QUATTRO]:
			var displacement: Vector3 = game.ambulance.global_position - before_last_frame
			var actual_kmh := Vector2(displacement.x, displacement.z).length() * 216.0
			var actual_angle: float
			var expected_angle: float
			match index:
				2:
					actual_angle = game.driven_fire_locker.speed_needle.rotation.z
					expected_angle = deg_to_rad(-135.0 + 270.0 * clampf(actual_kmh / 120.0, 0.0, 1.0))
				game.PUCH_DAKOTA:
					actual_angle = game.moped_speed_needle.rotation.y
					expected_angle = deg_to_rad(-252.0) * clampf(actual_kmh / 40.0, 0.0, 1.0)
				game.QUATTRO:
					actual_angle = game.quattro_speed_needle.rotation.z
					expected_angle = deg_to_rad(-252.0) * clampf(actual_kmh / 240.0, 0.0, 1.0)
			if not is_equal_approx(actual_angle, expected_angle):
				printerr("The speedometer did not follow actual motion on ", tile.text)
				quit(1)
				return
		if index in [2, game.ELECTRIC_SEDAN, game.SHOPPER, game.REFUSE, game.QUATTRO, game.A_TRACTOR, game.MINI_CABRIO, game.MONSTER_TRUCK, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
			var lens_pattern: String = {2: "Swept transparent headlamp cover*", game.MINI_CABRIO: "Projector lens*", game.MULTUM: "Lower headlight lens*"}.get(index, "Headlight lens*")
			var lenses: Array = game.vehicle_model.find_children(lens_pattern, "MeshInstance3D", true, false)
			if lenses.size() != (1 if index == game.SHOPPER else 2) or lenses.size() != game.headlights.size():
				printerr("Headlight count differs from vehicle body")
				quit(1)
				return
			for i in lenses.size():
				var center: Vector3 = lenses[i].to_global(lenses[i].get_aabb().get_center())
				if center.distance_to(game.headlights[i].global_position) > .05:
					printerr("Headlight beam offset from lens")
					quit(1)
					return
		if index in [game.ELECTRIC_SEDAN, game.SHOPPER, game.MINI_CABRIO, game.MONSTER_TRUCK, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
			for night in [true,false]:
				game.time_mode = 1 if night else 0
				game._update_daylight(0)
				if not game.headlights.all(func(beam: SpotLight3D): return beam.visible == night and (beam.light_energy > 0) == night) or (game.projector_finish.emission_energy_multiplier > 0) != night:
					printerr("Beams and lenses did not follow the day/night setting on ", tile.text)
					quit(1)
					return
		if index == game.FAMILY_ESTATE:
			var inner: Array[Node] = game.vehicle_model.find_children("Inner projector lens*", "MeshInstance3D", true, false)
			if inner.size() != 2 or not inner.all(func(part: MeshInstance3D): return part.get_active_material(0) == game.projector_finish):
				printerr("Both inner Passaro projectors must follow the headlight setting")
				quit(1)
				return
		if index in [game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE]:
			var cars: Array[Node3D] = [game.vehicle_model]
			if index == game.FAMILY_ESTATE:
				cars.append(game.parked_cars[index])
			for car in cars:
				var plate := car.find_child("Rear registration plate", true, false) as MeshInstance3D
				var diffusers := car.find_children("Rear plate lamp diffuser*", "MeshInstance3D", true, false)
				for night in [true,false]:
					game.time_mode = 1 if night else 0
					game._update_daylight(0)
					if not plate or not plate.material_override or (plate.material_override.emission_energy_multiplier > 0) != night or plate.material_override.albedo_color != plate.mesh.surface_get_material(0).albedo_color:
						printerr("Registration plate must retain its colour and follow the day/night setting on ", tile.text)
						quit(1)
						return
					if index == game.FAMILY_ESTATE:
						var spotlights := car.find_children("Rear plate spotlight*", "SpotLight3D", true, false)
						if spotlights.size() != 2 or not spotlights.all(func(light: SpotLight3D): return (light.light_energy > 0.0) == night):
							printerr("Both Passaro plate spotlights must follow the day/night setting")
							quit(1)
							return
					if diffusers.size() != 2 or not diffusers.all(func(lens: MeshInstance3D): return lens.material_override and (lens.material_override.emission_energy_multiplier > 0) == night):
						printerr("Both registration lamps must follow the day/night setting on ", tile.text)
						quit(1)
						return
				if index in [game.MINI_CABRIO, game.FAMILY_ESTATE] and diffusers.any(func(lens: MeshInstance3D): return lens.get_surface_override_material(0) == game.reverse_lens):
					printerr("A plate lamp was also registered as a reversing lamp on ", tile.text)
					quit(1)
					return
		if index == game.SHOPPER:
			if tile.text != "Norrsjö Shoppa" or not game.vehicle_model.find_child("Norrsjö Shoppa rear badge", true, false):
				printerr("The shopping trike needs its fictional name in the gallery and on the body")
				quit(1)
				return
			var mat := game.vehicle_model.find_child("Rubber foot mat*",true,false) as MeshInstance3D
			if mat == null:
				printerr("Shopping trike has no foot mat")
				quit(1)
				return
			var vehicle_frame: Transform3D = game.ambulance.global_transform.affine_inverse()
			var floor_bounds: AABB = (vehicle_frame*mat.global_transform)*mat.get_aabb()
			var mat_outline := Rect2(floor_bounds.position.x,floor_bounds.position.z,floor_bounds.size.x,floor_bounds.size.z)
			for alma in [false,true]:
				game.play_as_alma = alma
				game._refresh_ui()
				var pose = game.road_driver.get_node("AlmaShopperLegs" if alma else "AxelShopperLegs")
				for boot_index in [2,5]:
					var boot: MeshInstance3D = pose.get_child(boot_index)
					var bounds: AABB = (vehicle_frame*boot.global_transform)*boot.get_aabb()
					var sole := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
					if not pose.visible or absf(bounds.position.y-floor_bounds.end.y) > .025 or not mat_outline.encloses(sole):
						printerr("Shopping trike boot outside footwell: ",bounds)
						quit(1)
						return
			if game.player_wheels.size() != 3 or game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 1:
				printerr("Shopping trike axle layout changed")
				quit(1)
				return
			for joint in game.front_knuckles:
				var inside: bool = game.ambulance.to_local(joint.global_position).x > 0
				if (absf(joint.rotation.y) > game.steering * deg_to_rad(33.0)) != inside:
					printerr("Shopping trike inner and outer steering angles disagree")
					quit(1)
					return
			for wheel in game.player_wheels:
				if is_zero_approx(wheel.rotation.x):
					printerr("Stationary shopping trike wheel while driving")
					quit(1)
					return
		Input.action_press("ui_down")
		for frame in 90:
			game._drive(1.0/60.0)
		Input.action_release("ui_down")
		if not is_zero_approx(game.speed):
			printerr("Holding the brake did not stop ", tile.text, " speed=", game.speed)
			quit(1)
			return
		if index in [game.DAM_PICKUP, game.ELECTRIC_SEDAN, game.MULTUM, game.FAMILY_ESTATE]:
			var brake: StandardMaterial3D = game.player_brake_lens
			var reverse: StandardMaterial3D = game.reverse_lens
			if brake == null or reverse == null or not brake.has_meta("centre_lamp") or not brake.get_meta("centre_lamp").emission_enabled or brake.emission_energy_multiplier < 2.39 or reverse.emission_energy_multiplier > 0:
				printerr("Braking did not light the red lenses only on ", tile.text)
				quit(1)
				return
		if index == game.QUATTRO:
			if game.player_brake_lens == null or game.reverse_lens == null or game.player_brake_lens.emission_energy_multiplier < 2.39 or game.reverse_lens.emission_energy_multiplier > 0:
				printerr("Quattro brake lights did not work independently of the reverse lights")
				quit(1)
				return
		if index == game.SHOPPER:
			var lens := game.vehicle_model.find_child("Tail lamp fluted lens", true, false) as MeshInstance3D
			if not lens or not game.player_brake_lens or lens.get_active_material(0) != game.player_brake_lens or game.player_brake_lens.emission_energy_multiplier < 2.39:
				printerr("The Shoppa's molded rear lens must light when braking")
				quit(1)
				return
		if index == game.MOWER:
			var tail_lenses: Array = game.vehicle_model.find_children("Mower rear lamp lens*", "MeshInstance3D", true, false)
			if tail_lenses.size() != 2 or not game.player_brake_lens or game.player_brake_lens.emission_energy_multiplier < 2.39 or not tail_lenses.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == game.player_brake_lens):
				printerr("Both mower rear lenses must light when braking")
				quit(1)
				return
		if index in [game.VOVLO_434, game.FAMILY_ESTATE]:
			var brake: StandardMaterial3D = game.player_brake_lens
			var positions: Array[Node] = game.vehicle_model.find_children("Tail lamp position lens*", "MeshInstance3D", true, false)
			var stops: Array[Node] = game.vehicle_model.find_children("Tail lamp brake lens*", "MeshInstance3D", true, false)
			var expected_lenses: int = 4 if index == game.FAMILY_ESTATE else 2
			if not brake or not brake.has_meta("position_lamp") or positions.size() != expected_lenses or stops.size() != expected_lenses:
				printerr("Missing separate position and brake lenses on ", tile.text)
				quit(1)
				return
			var running: StandardMaterial3D = brake.get_meta("position_lamp")
			if brake.emission_energy_multiplier < 2.39 or running.emission_energy_multiplier >= 1.0 or not positions.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == running) or not stops.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == brake):
				printerr("Only the brake lenses should brighten while braking on ", tile.text)
				quit(1)
				return
		if index == game.FAMILY_ESTATE:
			var strip := game.vehicle_model.find_child("Centre brake lamp", true, false) as MeshInstance3D
			var glow: StandardMaterial3D = game.player_brake_lens.get_meta("centre_lamp")
			if not strip or strip.get_active_material(0) != glow or glow.emission_energy_multiplier < 2.39:
				printerr("Passaro's spoiler strip must use the active centre brake material")
				quit(1)
				return
		var has_paired_reverse_lenses: bool = index in [game.ELECTRIC_SEDAN, game.MINI_CABRIO, game.MONSTER_TRUCK, game.REFUSE, game.MOWER, game.A_TRACTOR, game.FOOD_TRUCK, game.ICE_CREAM, game.MULTUM, game.VOVLO_434, game.FAMILY_ESTATE] or tile.text == "Saav 97"
		if has_paired_reverse_lenses:
			var lenses: Array = game.vehicle_model.find_children("Reversing lens*", "MeshInstance3D", true, false)
			if lenses.size() != 2 or not game.reverse_lens or game.reverse_lens.emission_energy_multiplier > 0.0 or not lenses.all(func(lens: MeshInstance3D): return lens.get_active_material(0) == game.reverse_lens):
				printerr("Expected two inactive reverse lenses when braking ", tile.text)
				quit(1)
				return
		game._drive(1.0/60.0)
		var stopped: Transform3D = game.ambulance.transform
		Input.action_press("ui_down")
		for frame in 60:
			game._drive(1.0/60.0)
		Input.action_release("ui_down")
		var reverse_travel: float = (game.ambulance.position - stopped.origin).dot(stopped.basis.z)
		if reverse_travel < .3 or game.speed >= 0:
			printerr("Reverse failed for ", tile.text, " distance=", reverse_travel)
			quit(1)
			return
		if has_paired_reverse_lenses and game.reverse_lens.emission_energy_multiplier < 1.99:
			printerr("Reverse lenses did not light on ", tile.text)
			quit(1)
			return
		if index in [game.DAM_PICKUP, game.ELECTRIC_SEDAN, game.MULTUM, game.FAMILY_ESTATE]:
			if game.reverse_lens.emission_energy_multiplier < 1.99 or game.player_brake_lens.get_meta("centre_lamp").emission_enabled:
				printerr("Reversing did not light the white lenses independently on ", tile.text)
				quit(1)
				return
		if index == game.QUATTRO:
			if game.reverse_lens.emission_energy_multiplier < 1.99 or game.player_brake_lens.emission_energy_multiplier >= 2.39:
				printerr("Quattro reverse lights did not activate independently")
				quit(1)
				return
		Input.action_press("ui_left")
		for frame in 20:
			game._drive(1.0 / 60.0)
		Input.action_release("ui_left")
		game._update_traffic(0.0)
		if signals.direction != -1 or not signals.left.all(func(lamp: MeshInstance3D): return lamp.visible) or signals.right.any(func(lamp: MeshInstance3D): return lamp.visible):
			printerr("Turning left did not light only the left side of ", tile.text)
			quit(1)
			return
		for frame in 45:
			game._drive(1.0 / 60.0)
		game._update_traffic(0.0)
		if signals.direction != 0:
			printerr("Indicators did not cancel after straightening ", tile.text)
			quit(1)
			return
	print("All ",game.VEHICLE_NAMES_ALL.size()," road vehicles started, moved, steered, braked and reversed from the picture menu.")
	for extra in game.EXTRA_GALLERY_NAMES.size():
		game.mode = "menu"
		var tile: Button = game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size() + extra)
		Input.action_press("ui_up")
		tile.pressed.emit()
		game.start_button.pressed.emit()
		var pedal_armed: bool = game._keyboard_pedals_available()
		Input.action_release("ui_up")
		game._keyboard_pedals_available()
		if pedal_armed:
			printerr("The special vehicle accepted a pedal already held on entry")
			quit(1)
			return
		if not tile.button_pressed or game.mode != "playing" or game.operating_excavator != (extra == 0) or (game.tram_mode == 2) != (extra == 1) or game.boating != (extra == 2):
			printerr("Wrong activity after selecting ", tile.text)
			quit(1)
			return
		var operator: Node3D
		match extra:
			0: operator = game.excavator_operator.get_node_or_null("Driver")
			1:
				var cab: Node = game.tram.find_child("TramDriver", true, false)
				if cab != null:
					operator = cab.get_node_or_null("Driver")
			2: operator = game.skipper
		if operator == null or not operator.is_visible_in_tree():
			printerr("Missing operator in exterior view for ", tile.text)
			quit(1)
			return
		if extra == 0:
			game._toggle_pause()
			if game.vehicle_selector.is_visible_in_tree():
				printerr("Road vehicle shortcuts must be hidden while the excavator is paused")
				quit(1)
				return
			game._toggle_pause()
			var look_setting := game.find_child("LookAroundF12", true, false) as CheckButton
			if look_setting == null:
				printerr("The driving settings are missing the alternate look key")
				quit(1)
				return
			var original_look_setting := look_setting.button_pressed
			for look_key in [KEY_F12, KEY_V]:
				look_setting.button_pressed = look_key == KEY_F12
				if game.look_key != look_key:
					printerr("The look key did not follow its setting")
					quit(1)
					return
				var saved_settings := ConfigFile.new()
				if saved_settings.load(game.SETTINGS_PATH) != OK or saved_settings.get_value("keyboard", "look_f12", null) != (look_key == KEY_F12):
					printerr("The look key was not saved by the driving settings")
					quit(1)
					return
				var expected_hint: String = game.tr("Hold %s and move the mouse to look around") % OS.get_keycode_string(look_key)
				if not game.driving_hints.text.contains(expected_hint):
					printerr("The excavator did not display its configured camera control")
					quit(1)
					return
			look_setting.button_pressed = original_look_setting
			var parked_pose: Transform3D = game.excavator.transform
			game.phone.toggle()
			Input.action_press("ui_up")
			Input.action_press("ui_left")
			game._drive_excavator(.1)
			Input.action_release("ui_left")
			game.phone.toggle()
			game._drive_excavator(.1)
			Input.action_release("ui_up")
			if not game.excavator.transform.is_equal_approx(parked_pose):
				printerr("Excavator moved behind the phone or before the accelerator was released")
				quit(1)
				return
			game._drive_excavator(.01)
			var origin: Vector3 = game.excavator.position
			Input.action_press("ui_up")
			for frame in 240:
				game._drive_excavator(1.0 / 240.0)
			Input.action_release("ui_up")
			var released: Vector3 = game.excavator.position
			for frame in 240:
				game._drive_excavator(1.0 / 240.0)
			if origin.distance_to(released) < 1.5 or released.distance_to(game.excavator.position) < .45 or game.crawler_speed != 0:
				printerr("Excavator did not accelerate and coast to rest")
				quit(1)
				return
			Input.action_press("ui_left")
			game._drive_excavator(.1)
			Input.action_release("ui_left")
			if game.excavator_turn_signals.direction != -1 or not game.excavator_turn_signals.left[0].visible:
				printerr("The tracked excavator did not signal left while turning")
				quit(1)
				return
	print("All three special vehicle pictures launched their driving activities.")
	game._finish_quit()
