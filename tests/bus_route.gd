extends SceneTree
## Run from the imported project with godot --headless --script res://tests/bus_route.gd

func _initialize() -> void:
	call_deferred("check_route")

func check_seat_meshes() -> void:
	# Two cushion and shell variants retain their distinct normals and tangents.
	var car := preload("res://vehicles/city_bus.glb").instantiate()
	var expected := {"Seat cushion": 2, "Seat back shell": 2, "Seat back upholstery": 1, "Seat pedestal": 1}
	for family: String in expected:
		var parts := car.find_children(family + "*", "MeshInstance3D", true, false)
		var unique := {}
		for part: MeshInstance3D in parts:
			unique[part.mesh] = true
		assert(parts.size() == 8 and unique.size() == expected[family])
	car.free()

func check_seat_finishes(model: Node3D) -> void:
	var cloth := model.find_child("Seat cushion*", true, false).get_active_material(0) as StandardMaterial3D
	assert(cloth.detail_enabled and cloth.uv2_triplanar and cloth.detail_normal)
	assert(cloth.detail_albedo.get_size() == Vector2(160, 160))
	if DisplayServer.get_name() != "headless":
		assert(cloth.detail_albedo.get_image().has_mipmaps())
	for pattern in ["Seat cushion*", "Seat back upholstery*", "Rear bench cushion*", "Rear bench back upholstery*"]:
		for panel: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			assert(panel.get_active_material(0) == cloth)
	for pattern in ["Seat back shell*", "Rear bench back shell*"]:
		for back: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			var finish := back.get_active_material(0) as StandardMaterial3D
			assert(finish.detail_normal and finish.roughness_texture and finish.metallic == 0.0)

func check_rear_bench(model: Node3D) -> void:
	var plinth := model.find_child("Rear bench plinth", true, false) as MeshInstance3D
	var support := plinth.transform * plinth.get_aabb()
	assert(is_equal_approx(support.position.y, .56))
	for family in ["Rear bench cushion*", "Rear bench back shell*", "Rear bench back upholstery*"]:
		var sections := model.find_children(family, "MeshInstance3D", true, false)
		assert(sections.size() == 4)
		var occupied: Array[AABB] = []
		for part: MeshInstance3D in sections:
			var bounds := part.transform * part.get_aabb()
			assert(bounds.position.z > -4.70 and bounds.end.z < -3.95)
			assert(bounds.position.x >= support.position.x and bounds.end.x <= support.end.x)
			if family == "Rear bench cushion*":
				assert(support.intersects(bounds))
			for other in occupied:
				assert(not other.grow(.01).intersects(bounds))
			occupied.append(bounds)

func check_aisle_grips(model: Node3D) -> void:
	var backs := model.find_children("Seat back shell*", "MeshInstance3D", true, false)
	assert(backs.size() == 10)
	var shared: Mesh
	for back: MeshInstance3D in backs:
		var grip := back.get_parent().get_node("Aisle grip_" + String(back.name)) as MeshInstance3D
		if not shared:
			shared = grip.mesh
		assert(grip.mesh == shared)
		var local := back.transform.affine_inverse() * grip.transform
		var bounds := local * grip.get_aabb()
		var shell := back.get_aabb()
		assert(bounds.get_center().x * back.position.x < 0)
		assert(bounds.position.x > shell.position.x and bounds.end.x < shell.end.x)
		assert(bounds.position.z > shell.position.z and bounds.end.z < shell.end.z)
		var feet := [false, false]
		for vertex: Vector3 in grip.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var height := (local * vertex).y - shell.end.y
			if absf(vertex.x) <= .057:
				assert(height > .075)
			if height < -.01:
				feet[int(vertex.x > 0)] = true
		assert(feet[0] and feet[1])

func check_route() -> void:
	check_seat_meshes()
	if "--fare-checkpoint" in OS.get_cmdline_user_args():
		check_fare_checkpoint.call_deferred()
		return
	if FileAccess.file_exists("user://preferences.cfg"):
		printerr("Run this test with a fresh XDG_DATA_HOME")
		quit(1)
		return
	var config := ConfigFile.new()
	config.set_value("gallery", "favorites", PackedStringArray(["City bus"]))
	if config.save("user://preferences.cfg") != OK:
		printerr("Could not prepare the legacy bus favorite")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.category_tabs.get_child(-1).pressed.emit()
	var bus := game.vehicle_selector.get_child(game.BUS) as Button
	if not bus.is_visible_in_tree() or bus.text != "City bus 74" or not bus.get_node("Favorite").button_pressed:
		printerr("The legacy City bus favorite did not display City bus 74")
		quit(1)
		return
	bus.pressed.emit()
	# This route exercises automatic service after stopping.
	game.gentle_driving = true
	game.start_button.pressed.emit()
	if game.vehicle_index != game.BUS:
		printerr("Starting from the legacy favorite did not select the bus")
		quit(1)
		return
	if not check_driver(game):
		quit(1)
		return
	if game.player_wheels.size() != 4:
		printerr("Expected four rolling bus hubs")
		quit(1)
		return
	if not check_tyres(game, game.vehicle_model) or not check_side_indicators(game.vehicle_model):
		quit(1)
		return
	for wheel: Node3D in game.player_wheels:
		var group := wheel.get_node_or_null("Static detail instances 0") as MultiMeshInstance3D
		if not group or not group.is_visible_in_tree() or not check_bus_group(group, 10, "Wheel lug nut"):
			printerr("Expected ten fasteners to follow each rolling bus hub")
			quit(1)
			return
	var parked: Node3D = game.parked_cars[game.BUS]
	check_seat_finishes(parked)
	check_seat_finishes(game.vehicle_model)
	check_rear_bench(parked)
	check_rear_bench(game.vehicle_model)
	check_aisle_grips(parked)
	check_aisle_grips(game.vehicle_model)
	var expected := {"Wheel lug nut": 40, "Passenger door cross rail": 18,
		"Passenger door lower panel": 6, "Skirt mounting trim": 8,
		"Seat cushion": 10, "Seat back upholstery": 10, "Aisle grip": 10, "Seat back shell": 10}
	for group: MultiMeshInstance3D in parked.find_children("Static detail instances *", "MultiMeshInstance3D", true, false):
		var sources: Array = group.get_meta("static_detail_sources", [])
		if sources.is_empty():
			continue
		var family := String(sources[0].name).get_slice("_", 0)
		if not expected.has(family):
			continue
		if not group.visible or not check_bus_group(group, sources.size(), family):
			printerr("Incorrect parked bus group ", family)
			quit(1)
			return
		expected[family] -= sources.size()
	for family in expected:
		if expected[family] != 0:
			printerr("Unexpected parked bus instance count for ", family, ". Reimport city_bus.glb.")
			quit(1)
			return
	var mounts: Array[Vector3] = []
	for side in [-1, 1]:
		for z in [-2.18, -.56, 1.32]:
			mounts.append(Vector3(side * .50, 2.55, z))
	for grip: MeshInstance3D in game.vehicle_model.find_children("Suspended handgrip*", "MeshInstance3D", true, false):
		var center: Vector3 = game.vehicle_model.to_local(grip.global_position)
		var matches := mounts.filter(func(point: Vector3): return point.distance_to(center) < .001)
		if matches.size() != 1 or grip.mesh.get_surface_count() != 2 or absf(grip.get_aabb().position.y + .209) > .005:
			printerr("Unexpected bus handgrip mount, finish or drop")
			quit(1)
			return
		mounts.erase(matches[0])
	if not mounts.is_empty():
		printerr("Missing overhead bus handgrips")
		quit(1)
		return
	var outlets := game.vehicle_model.find_children("Twin air outlet", "MeshInstance3D", true, false) as Array[Node]
	if outlets.size() != 8:
		printerr("The saloon must have eight twin air outlets")
		quit(1)
		return
	for outlet: MeshInstance3D in outlets:
		var pose: Transform3D = game.vehicle_model.global_transform.affine_inverse() * outlet.global_transform
		var bounds := pose * outlet.get_aabb()
		if absf(bounds.end.y - 2.858) > .001 or absf(bounds.position.y - 2.8275) > .001 \
				or absf(absf(bounds.get_center().x) - .87) > .001:
			printerr("The air outlets must face down from the side liners")
			quit(1)
			return
	var floor_panel := game.vehicle_model.find_child("Passenger saloon floor",true,false) as MeshInstance3D
	if not check_door_floor(game.vehicle_model) or not check_enamel(game.vehicle_model):
		quit(1)
		return
	var driver: Node3D = game.road_driver
	var cushion := game.vehicle_model.find_child("Driver seat cushion",true,false) as MeshInstance3D
	var hips := driver.to_global(Vector3.UP*.64)
	var seat_contact := cushion.to_local(hips)
	if absf(seat_contact.y-cushion.get_aabb().end.y) > .035 or absf(seat_contact.x) > .12:
		printerr("The bus driver is detached from the seat cushion")
		quit(1)
		return
	var mount := game.vehicle_model.find_child("Driver seat suspension",true,false) as MeshInstance3D
	var platform := game.vehicle_model.find_child("Driver platform",true,false) as MeshInstance3D
	var rail := game.vehicle_model.find_child("Driver seat slide rail",true,false) as MeshInstance3D
	var base := game.vehicle_model.find_child("Driver seat mounting plate",true,false) as MeshInstance3D
	if not mount or not platform or not rail or not base \
			or platform.position.y + platform.get_aabb().end.y < base.position.y + base.get_aabb().position.y \
			or base.position.y + base.get_aabb().end.y < mount.position.y + mount.get_aabb().position.y \
			or mount.position.y + mount.get_aabb().end.y < rail.position.y + rail.get_aabb().position.y \
			or rail.position.y + rail.get_aabb().end.y < cushion.position.y + cushion.get_aabb().position.y:
		printerr("The driver seat needs a mount connecting it to the platform")
		quit(1)
		return
	var platform_bounds := platform.transform * platform.get_aabb()
	var floor_bounds := floor_panel.transform * floor_panel.get_aabb()
	var platform_centre := platform_bounds.get_center()
	if absf(platform_bounds.position.y - floor_bounds.end.y) > .005 \
			or platform_centre.x < floor_bounds.position.x or platform_centre.x > floor_bounds.end.x \
			or platform_centre.z < floor_bounds.position.z or platform_centre.z > floor_bounds.end.z:
		printerr("The driver platform does not meet the bus floor: ", platform_bounds, " / ", floor_bounds)
		quit(1)
		return
	var pedestals: Array[Node] = game.vehicle_model.find_children("Seat pedestal*", "MeshInstance3D", true, false)
	if pedestals.is_empty():
		printerr("No passenger seat pedestals were found")
		quit(1)
		return
	var cushions: Array[Node] = game.vehicle_model.find_children("Seat cushion*", "MeshInstance3D", true, false)
	var aisle_half_width := INF
	var saloon_space := floor_panel.global_transform.affine_inverse()
	for seat: MeshInstance3D in cushions:
		var bounds := (saloon_space * seat.global_transform) * seat.get_aabb()
		aisle_half_width = minf(aisle_half_width,maxf(bounds.position.x,-bounds.end.x))
	if aisle_half_width < .23:
		printerr("Passenger cushions narrow the central aisle to ", aisle_half_width * 2.0, " metres")
		quit(1)
		return
	for pedestal: MeshInstance3D in pedestals:
		var bounds: AABB = (floor_panel.global_transform.affine_inverse() * pedestal.global_transform) * pedestal.get_aabb()
		if absf(bounds.position.y - floor_panel.get_aabb().end.y) > .005:
			printerr("A passenger seat pedestal does not reach the saloon floor: ", pedestal.name)
			quit(1)
			return
		var joined := false
		for seat: MeshInstance3D in cushions:
			var seat_bounds: AABB = (floor_panel.global_transform.affine_inverse() * seat.global_transform) * seat.get_aabb()
			if bounds.grow(.005).intersects(seat_bounds):
				joined = true
				break
		if not joined:
			printerr("A passenger seat pedestal is detached from its cushion: ", pedestal.name)
			quit(1)
			return
	var route_cushions: Array[Node] = game.vehicle_model.find_children("Seat cushion*route row","MeshInstance3D",true,false)
	if route_cushions.size() != 2:
		printerr("The bus must have two seats for the route passengers")
		quit(1)
		return
	for seat: MeshInstance3D in route_cushions:
		var original := game.vehicle_model.find_child(String(seat.name).trim_suffix(" route row"),true,false) as MeshInstance3D
		if not original or seat.mesh != original.mesh:
			printerr("The route passengers should sit in the same seats as the rest of the saloon")
			quit(1)
			return
	for rider: Node3D in game.seated_bus_riders.get_children():
		var shoes := 0
		for part: MeshInstance3D in rider.get_node("Bus passenger legs").get_children():
			if part.mesh != preload("res://characters/Trainer.obj"):
				continue
			shoes += 1
			var sole := part.get_aabb().get_center()
			sole.y = part.get_aabb().position.y
			if absf(game.vehicle_model.to_local(part.to_global(sole)).y - game.BUS_SALOON_FLOOR_Y) > .005:
				printerr("A route passenger's shoe misses the lowered saloon floor")
				quit(1)
				return
		if shoes != 2:
			printerr("A route passenger must have two shoes")
			quit(1)
			return
	var headlamps: Array[Node] = game.vehicle_model.find_children("Bus headlight lens*","MeshInstance3D",true,false)
	if headlamps.size() != 4 or game.headlights.size() != 2:
		printerr("The bus must have four lenses and two headlight beams")
		quit(1)
		return
	for beam: SpotLight3D in game.headlights:
		var aligned := false
		for lamp: MeshInstance3D in headlamps:
			aligned = aligned or lamp.to_global(lamp.get_aabb().get_center()).distance_to(beam.global_position) < .05
		if not aligned:
			printerr("A bus headlight beam is detached from its lens")
			quit(1)
			return
	if game.side_bus_board.text != game.BUS_DESTINATION:
		printerr("The side display must show the bus line and destination")
		quit(1)
		return
	if not check_glazing(game, game.vehicle_model) or not check_door_apertures(game.vehicle_model) \
		or not check_registration(game.vehicle_model) \
			or not check_front_tow_cover(game.vehicle_model):
		quit(1)
		return
	var original_time: int = game.time_mode
	if game.reverse_lens == null:
		printerr("The bus is missing its reversing light material")
		quit(1)
		return
	game.speed = -1.0
	game.mouse_brake = true
	game._drive(.016)
	game.mouse_brake = false
	if game.reverse_lens.emission_energy_multiplier <= 0.0:
		printerr("Bus reversing lights did not turn on")
		quit(1)
		return
	var centre_brake: StandardMaterial3D = game.player_brake_lens.get_meta("centre_lamp", null)
	if centre_brake == null or centre_brake.emission_enabled:
		printerr("The bus centre brake light should be present and initially off")
		quit(1)
		return
	game.speed = 3.0
	game.mouse_brake = true
	game._drive(.016)
	game.mouse_brake = false
	if game.reverse_lens.emission_energy_multiplier > 0.0:
		printerr("Bus reversing lights stayed on after forward travel")
		quit(1)
		return
	if not centre_brake.emission_enabled:
		printerr("The bus centre brake light did not turn on under braking")
		quit(1)
		return
	for lighting in [1, 0]:
		game.time_mode = lighting
		game._update_daylight(0.0)
		if not centre_brake.emission_enabled or not is_equal_approx(game.player_brake_lens.emission_energy_multiplier, 2.4):
			printerr("Changing the time of day interrupted an active bus brake light")
			quit(1)
			return
	game.time_mode = 1
	game._update_daylight(0.0)
	game.speed = 0.0
	game._drive(.016)
	if centre_brake.emission_enabled or not is_equal_approx(game.player_brake_lens.emission_energy_multiplier, .75):
		printerr("The bus centre brake light stayed on after releasing the brake")
		quit(1)
		return
	var rear_markers: Array[Node] = game.vehicle_model.find_children("Bus rear upper marker lens*", "MeshInstance3D", true, false)
	if rear_markers.size() != 2:
		printerr("The city bus needs two upper rear position lights")
		quit(1)
		return
	var plate_beams: Array[Node] = game.vehicle_model.find_children("Bus plate spotlight*", "SpotLight3D", true, false)
	if plate_beams.size() != 2:
		printerr("The bus needs two spotlights for its rear plate")
		quit(1)
		return
	for beam: SpotLight3D in plate_beams:
		var direction := -beam.basis.z
		var reach := (.013+beam.position.z)/-direction.z
		var hit := beam.position+direction*reach
		if reach <= 0.0 or reach > beam.spot_range or absf(hit.x) >= .23 or absf(hit.y) >= .0525:
			printerr("A bus plate spotlight misses the plate")
			quit(1)
			return
	for night in [false,true,false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0.0)
		if (float(game.bus_glazing.get_shader_parameter("night")) > .5) != night:
			printerr("Bus window reflections did not follow daylight")
			quit(1)
			return
		if not rear_markers.all(func(lens: MeshInstance3D): return (lens.material_override.emission_energy_multiplier > 0.0) == night):
			printerr("Upper rear position lights did not follow the time of day")
			quit(1)
			return
		if (game.bus_plate_finish.emission_energy_multiplier > 0) != night or (game.bus_plate_lamp_finish.emission_energy_multiplier > 0) != night:
			printerr("The rear registration plate lights did not follow the time of day")
			quit(1)
			return
		if not plate_beams.all(func(beam: SpotLight3D) -> bool: return (beam.light_energy > 0.0) == night):
			printerr("The bus plate spotlights did not follow daylight")
			quit(1)
			return
		if game.projector_finish == null or (game.projector_finish.emission_energy_multiplier > 0.0) != night:
			printerr("The bus headlight lenses did not follow the time of day")
			quit(1)
			return
		for beam: SpotLight3D in game.headlights:
			if beam.visible != night or (beam.light_energy > 0.0) != night:
				printerr("The bus headlight beams did not follow the time of day")
				quit(1)
				return
		if (game.bus_dashboard_backlight.emission_energy_multiplier > 0.0) != night:
			printerr("The bus dashboard backlight did not follow the time of day")
			quit(1)
			return
		if game.bus_ceiling_lights.size() != 3:
			printerr("The bus must have three saloon lights")
			quit(1)
			return
		for lamp: SpotLight3D in game.bus_ceiling_lights:
			if lamp.visible != night or (lamp.light_energy > 0.0) != night:
				printerr("The bus saloon lights did not follow the time of day")
				quit(1)
				return
	var original_phase: float = game.day_phase
	game.time_mode = 2
	var levels := PackedFloat32Array()
	for phase: float in [0.0, .25, .5, .75, 0.0]:
		game.day_phase = phase
		game._update_daylight(0.0)
		levels.append(game.projector_finish.emission_energy_multiplier)
		for beam: SpotLight3D in game.headlights:
			if beam.visible != (levels[-1] > 0) or not is_equal_approx(beam.light_energy, levels[-1] * 1.5):
				printerr("Bus road lighting disagreed with its lenses at day phase ", phase)
				quit(1)
				return
			var direction := -beam.basis.z.normalized()
			var ground_distance := -beam.position.y / minf(direction.y, -.001)
			if direction.dot(Vector3.FORWARD) < .95 or ground_distance <= 0.0 or ground_distance >= beam.spot_range:
				printerr("A bus headlight is not aimed at the road within its range")
				quit(1)
				return
	if levels[0] != 0 or levels[4] != 0 or not (0 < levels[1] and levels[1] < levels[2] and is_equal_approx(levels[1], levels[3])):
		printerr("Bus headlight brightness did not follow dusk, midnight and dawn: ", levels)
		quit(1)
		return
	game.day_phase = original_phase
	game.time_mode = original_time
	game._update_daylight(0.0)
	if game.driver_bus_stop_board.visible:
		printerr("The dashboard stop display should be off in free drive")
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	if not game.free_drive or not game.phone.take_job.is_visible_in_tree():
		printerr("The vehicle must start in free exploration and offer a job in the phone")
		quit(1)
		return
	game.phone.take_job.pressed.emit()
	TranslationServer.set_locale("sv")
	check_route_stops.call_deferred(game)

func check_bus_group(group: MultiMeshInstance3D, count: int, family: String) -> bool:
	var sources: Array = group.get_meta("static_detail_sources", [])
	if sources.size() != count or group.multimesh.instance_count != count:
		return false
	for i in count:
		var part: MeshInstance3D = sources[i]
		if not part.name.begins_with(family) or part.visible or part.get_parent() != group.get_parent() \
				or part.mesh != group.multimesh.mesh or part.get_active_material(0) != group.material_override \
				or not group.multimesh.custom_aabb.grow(.00001).encloses(part.transform * part.get_aabb()) \
				or (DisplayServer.get_name() != "headless" and not part.transform.is_equal_approx(group.multimesh.get_instance_transform(i))):
			return false
	return true

func check_route_stops(game) -> void:
	await process_frame
	var stops := ["TORGET", "SJÖSTADSSKOLAN", "SMÅBÅTSHAMNEN", "VÅRDCENTRALEN", "VÄSTRA TORGET", "SICKLA UDDE"]
	var clear_road_pose := Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(-35, 0, 0))
	var starting_balance: int = game.wallet
	for leg in range(stops.size() + 1):
		if leg == 1:
			var curb: Vector3 = game._mission_destination()
			game.ambulance.position = curb + Vector3.RIGHT * 30
			game._update_bus_stop_request(.5)
			if game.bus_stop_request.visible:
				printerr("Passengers requested a stop before approaching the curb")
				quit(1)
				return
			game.ambulance.position = curb + Vector3.RIGHT * 15
			game._update_bus_stop_request(.5)
			game.ambulance.position = curb + Vector3.RIGHT * 30
			game._toggle_camera_view()
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game.cockpit_look = Vector2(.9, .3)
			var resume = game.find_child("ResumeCheckpoint", true, false)
			if not resume or not resume.is_visible_in_tree():
				printerr("Missing resume button on the main menu")
				quit(1)
				return
			Input.action_press("ui_up")
			resume.pressed.emit()
			var resumed_pose: Transform3D = game.ambulance.transform
			game.ambulance.transform = clear_road_pose
			game._drive(.1)
			Input.action_release("ui_up")
			if not is_zero_approx(game.speed):
				printerr("The bus accelerated using a key held while resuming")
				quit(1)
				return
			game._drive(.01)
			Input.action_press("ui_up")
			game._drive(.1)
			Input.action_release("ui_up")
			if game.speed <= 0.0:
				printerr("The resumed bus did not respond to a fresh accelerator press")
				quit(1)
				return
			game.ambulance.transform = resumed_pose
			game.speed = 0.0
			if not game.cockpit_view or game.road_driver.visible or not game.cockpit_look.is_zero_approx():
				printerr("The saved bus did not resume in driver view")
				quit(1)
				return
			TranslationServer.set_locale("sv")
			await process_frame
		for locale in ["en","de","es","fi","fr","nb","sv"]:
			TranslationServer.set_locale(locale)
			await process_frame
			var stop_name: String = game.BUS_STOP_NAMES[game.BUS_STOPS[leg % stops.size()]]
			var expected: String = game.tr("Next stop: %s") % game.tr(stop_name)
			var driver_expected: String = game.tr("Stop requested") if leg == 1 else expected
			if game.next_bus_stop_board.text != expected or game.driver_bus_stop_board.text != driver_expected or game.bus_leg != leg:
				printerr("Interior display lost stop ", leg, " after switching to ", locale)
				quit(1)
				return
			for board: Label3D in [game.next_bus_stop_board, game.driver_bus_stop_board]:
				var limit := 1.61 if board == game.next_bus_stop_board else .31
				var width := ThemeDB.fallback_font.get_string_size(board.text, HORIZONTAL_ALIGNMENT_LEFT, -1, board.font_size).x * board.pixel_size
				if width > limit + .001:
					printerr("Interior display text overflows at stop ", leg, " in ", locale)
					quit(1)
					return
			for sign: Label3D in get_nodes_in_group("bus_stop_labels"):
				for line in sign.text.split("\n"):
					var width := ThemeDB.fallback_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.font_size).x
					if (width + 2 * sign.outline_size) * sign.pixel_size > 1.40:
						printerr("Stop text overlaps the bus symbol or edge in ", locale, ": ", line)
						quit(1)
						return
				if sign.text != game.BUS_DESTINATION + "\n" + game.tr(sign.get_meta("stop_name")):
					printerr("Stale stop sign after switching to ", locale)
					quit(1)
					return
		var row: HBoxContainer = game.phone.action_rows.get_child(0)
		var picture: AtlasTexture = row.get_child(0).texture
		var action: int = game.phone.Action.BOARD if leg % 2 == 0 else game.phone.Action.ALIGHT
		if picture.region.position.x != action * 48 or row.get_child(1).text != game.phone.current_job:
			printerr("Passenger action picture did not follow the next stop")
			quit(1)
			return
		if game.seated_bus_riders.get_child_count() != 2 or game.seated_bus_riders.is_visible_in_tree() != (leg % 2 == 1):
			printerr("Wrong passenger count or visibility at stop ", leg)
			quit(1)
			return
		var stop_button: MeshInstance3D = game.vehicle_model.find_child("Stop button", true, false)
		var housing := stop_button.get_parent() as MeshInstance3D
		var pole: Node3D = game.vehicle_model.find_child("Passenger handrail", true, false)
		var offset := housing.to_local(pole.global_position)
		if absf(offset.x) > .001 or absf(offset.z - .05) > .001 or housing.material_override != null:
			printerr("The request switch must wrap the passenger rail and light only its lens")
			quit(1)
			return
		if absf(stop_button.get_aabb().position.z + .031) > .001:
			printerr("The stop button moved out of reach")
			quit(1)
			return
		var button_finish := stop_button.material_override as StandardMaterial3D
		if (button_finish.emission_energy_multiplier > 0.0) != (leg == 1):
			printerr("The stop button did not follow the saved or cleared request")
			quit(1)
			return
		if game.bus_stop_request.visible != (leg == 1) or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
			printerr("A stop request carried over to leg ", leg)
			quit(1)
			return
		if game._vehicle_payload() != (450.0 if leg % 2 else 0.0):
			printerr("Incorrect passenger payload")
			quit(1)
			return
		var nearest_sign: Label3D
		var nearest_distance := INF
		for sign: Label3D in get_nodes_in_group("bus_stop_labels"):
			var distance := sign.global_position.distance_to(game._mission_destination())
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_sign = sign
		var stop_index := leg % stops.size()
		if not nearest_sign or nearest_distance > 12 or nearest_sign.text != "74  SICKLA UDDE\n" + stops[stop_index]:
			printerr("The route marker should lead to the stop sign for ", stops[stop_index])
			quit(1)
			return
		if game.phone.current_job != game.BUS_MESSAGES[stop_index] or game.mission_marker.get_node("MissionLabel").text != game.tr(game.phone.current_job).to_upper():
			printerr("Phone instruction and route marker disagree at ", stops[stop_index])
			quit(1)
			return
		if not game.next_bus_stop_board.is_visible_in_tree() or game.next_bus_stop_board.text != "Nästa hållplats: " + stops[stop_index]:
			printerr("Interior display disagrees with the stop sign at ", stops[stop_index])
			quit(1)
			return
		var destination := "74  SICKLA UDDE"
		if game.bus_board.text != destination or game.rear_bus_board.text != destination:
			printerr("Expected both destination displays to show ", destination)
			quit(1)
			return
		var expected_fares := floori(leg / 2.0)
		if game.wallet != starting_balance + expected_fares * 15 \
				or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != expected_fares:
			printerr("Incorrect bus fare payout or receipt count after stop ", leg)
			quit(1)
			return
		if leg == stops.size():
			print("All six stops verified with three fare receipts. Checking the saved route.")
		if leg < stops.size():
			if leg % 2 == 1 and leg != 1:
				var curb: Vector3 = game._mission_destination()
				game.ambulance.position = curb
				game.walker.position = curb
				game.walker.show()
				game._update_bus_stop_request(.5)
				game._update_arrival(game.HELP_DURATION)
				game._help_at_target()
				if game.bus_stop_request.visible or game.bus_leg != leg or game.wallet != starting_balance + expected_fares * 15:
					printerr("Passengers requested or completed a stop while the driver was outside")
					quit(1)
					return
				game.walker.hide()
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or not is_zero_approx(game.bus_press_time):
					printerr("Passengers requested a stop before approaching the curb")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 15
				game._update_bus_stop_request(.2)
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
					printerr("A partial stop request continued after leaving the stop area")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 15
				game._update_bus_stop_request(.2)
				game.walker.show()
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or button_finish.emission_energy_multiplier > 0.0:
					printerr("A partially pressed stop button activated after the driver stepped out")
					quit(1)
					return
				game.walker.hide()
				# Finish the press in short frames on one leg and a single long frame on the other.
				var frames := 18 if leg == 3 else 1
				for frame in frames:
					game._update_bus_stop_request(.3 / frames)
				assert(game.vehicle_audio.bus_bell.playing)
				game.vehicle_audio.bus_bell.stop()
				game._update_bus_stop_request(.01)
				assert(not game.vehicle_audio.bus_bell.playing)
				if not game.bus_stop_request.is_visible_in_tree() or game.bus_request_arm.rotation.x < 1.0 or button_finish.emission_energy_multiplier <= 0.0:
					printerr("Passengers did not signal the upcoming stop")
					quit(1)
					return
				var hand := game.bus_request_arm.get_child(1) as MeshInstance3D
				var closest := INF
				for point: Vector3 in hand.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
					var local := stop_button.to_local(hand.to_global(point))
					if Vector2(local.x, local.y).length() < .022:
						closest = minf(closest, stop_button.get_aabb().position.z - local.z)
				if absf(closest) > .003:
					printerr("The fingertip missed the stop button face by ", closest, " m")
					quit(1)
					return
				if game.driver_bus_stop_board.text != game.tr("Stop requested") or game.driver_bus_stop_board.modulate != game.bus_stop_request.modulate:
					printerr("The dashboard did not show the passenger stop request")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(1.0)
				if not game.bus_stop_request.visible or button_finish.emission_energy_multiplier <= 0.0 or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
					printerr("An active stop request was lost after the bus passed the stop")
					quit(1)
					return
			game.ambulance.position = game._mission_destination()
			var pavement: Vector3 = game._stop_pavement(game.BUS_STOPS[leg])
			if leg % 2 == 1:
				# Face the opposite way so the usual right-hand doors point away from the stop.
				var toward_pavement: Vector3 = (pavement - game.ambulance.position).slide(Vector3.UP).normalized()
				game.ambulance.basis = Basis.looking_at(toward_pavement.cross(Vector3.UP))
			game._update_arrival(game.HELP_DURATION)
			if leg % 2 == 1:
				var arrival: Node3D = game.arriving_passenger
				var companion: Node3D = game.bus_companions[1]
				if not arrival.visible or not companion.visible \
						or not Vector2(arrival.position.x, arrival.position.z).is_equal_approx(Vector2(pavement.x, pavement.z)) \
						or (companion.position - game.ambulance.position).dot(pavement - game.ambulance.position) <= 0:
					printerr("Passengers did not appear on the pavement after arriving from the opposite heading at ", stops[leg])
					quit(1)
					return
				# Check the timed reward before the next stop's seven locale-rendering frames.
				var badge: Button = game.reward_badge
				var icon := badge.icon as AtlasTexture
				if not badge.is_visible_in_tree() or icon == null \
						or icon.region.position.x != game.phone.Action.ALIGHT * 48 or not badge.text.contains("15 mynt"):
					printerr("Bus drop-off reward differs at stop ", leg, ": visible=", badge.is_visible_in_tree(),
						", icon=", icon.region.position.x if icon else -1, ", text=", badge.text)
					quit(1)
					return
	# Checkpoint after the six leaves start moving but before they reach the open angle.
	assert(is_equal_approx(game.road_checkpoint.bus_door_time, game.BUS_DOOR_CYCLE))
	game.bus_door_time = game.road_checkpoint.bus_door_time
	game._process(.25)
	assert(game.vehicle_audio.bus_doors.size() == 3)
	var sills_at_stop: Array[Node] = game.vehicle_model.find_children("Passenger door sill*", "MeshInstance3D", true, false)
	assert(sills_at_stop.size() == 3)
	for i in sills_at_stop.size():
		var door: AudioStreamPlayer3D = game.vehicle_audio.bus_doors[i]
		assert(door.playing and door.stream.resource_path == "res://audio/bus_door_open.wav")
		var offset: Vector3 = game.vehicle_model.global_basis.inverse() * (door.global_position - sills_at_stop[i].global_position)
		assert(offset.distance_to(Vector3.UP * 2.385) < .005)
	var opening_time: float = game.bus_door_time
	var opening_angle: float = absf(game.bus_door_hinges[0].rotation.y)
	if opening_angle <= .05 or opening_angle >= deg_to_rad(78.0) or not check_door_angles(game, opening_angle):
		printerr("The six doors did not reach a matching intermediate angle before saving")
		quit(1)
		return
	game._save_checkpoint()
	check_finished_route.call_deferred(game, starting_balance, stops.size(), opening_time, opening_angle)

func check_finished_route(game, starting_balance: int, stop_count: int, opening_time: float, opening_angle: float) -> void:
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.bus_leg != stop_count or game.wallet != starting_balance + 45 \
			or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != 3:
		printerr("The completed bus leg, total fares and three receipts did not restore together")
		quit(1)
		return
	if not game.bus_departure_pending or not is_equal_approx(game.bus_merge_time, game.BUS_MERGE_SECONDS):
		printerr("A waiting bus departure was lost on resume")
		quit(1)
		return
	if not is_equal_approx(game.bus_door_time, opening_time) or not check_door_angles(game, opening_angle):
		printerr("The checkpoint did not restore the door cycle and all six hinge angles")
		quit(1)
		return
	game._process(.15)
	assert(absf(game.bus_door_hinges[0].rotation.y) > opening_angle)
	var doors: Array[AudioStreamPlayer3D] = game.vehicle_audio.bus_doors
	assert(doors.size() == 3 and doors.all(func(d): return d.playing))
	game.vehicle_audio.ring_bus_bell(game)
	assert(game.vehicle_audio.bus_bell.playing)
	var held_time: float = game.bus_door_time
	game._toggle_pause()
	assert(not doors.any(func(d): return d.playing) and not game.vehicle_audio.bus_bell.playing)
	game._toggle_pause()
	assert(game.bus_door_time == held_time and not game.vehicle_audio.bus_bell.playing)
	assert(doors.all(func(d): return d.playing and d.stream == preload("res://audio/bus_door_open.wav")))
	game._process(.5)
	assert(not doors.any(func(d): return d.playing))
	var ramp := game.vehicle_model.get_node("Bus boarding ramp") as Node3D
	var sound: AudioStreamPlayer3D = game.vehicle_audio.bus_ramp
	assert(ramp.visible and sound.playing and sound.stream == preload("res://audio/bus_ramp_land.wav"))
	assert(sound.global_position.distance_to(ramp.get_node("Ramp approach lip").global_position) < .005)
	game._toggle_pause()
	assert(not sound.playing)
	game._toggle_pause()
	assert(not sound.playing and ramp.visible)
	game.vehicle_audio.update(game, .016)
	assert(not sound.playing)
	assert(game.bus_leg % 2 == 0)
	for step in 3:
		game._process(.1 if step == 0 else .4)
		var shoe: AudioStreamPlayer3D = game.vehicle_audio.passenger_step
		assert(shoe.playing and shoe.stream == game.vehicle_audio.BUS_STEPS[2 - step])
		assert(is_equal_approx(absf(ramp.to_local(shoe.global_position).x), [.12, .66, 1.39][step]))
		game._toggle_pause()
		assert(not shoe.playing)
		game._toggle_pause()
		assert(not shoe.playing and not sound.playing)
		game.vehicle_audio.update(game, .016)
		assert(not shoe.playing)
	game._process(.5)
	assert(not ramp.visible and sound.playing and sound.stream == preload("res://audio/bus_ramp_lock.wav"))
	assert(sound.global_position.is_equal_approx(ramp.global_position))
	assert(doors.all(func(d): return d.playing and d.stream.resource_path == "res://audio/bus_door_close.wav"))
	game._toggle_pause()
	assert(not sound.playing and not doors.any(func(d): return d.playing))
	game._toggle_pause()
	assert(not sound.playing and doors.all(func(d): return d.playing and d.stream == preload("res://audio/bus_door_close.wav")))
	var stop_pose: Transform3D = game.ambulance.transform
	game.mouse_gas = true
	game._drive(.02)
	game.mouse_gas = false
	assert(is_zero_approx(game.bus_door_time))
	game.vehicle_audio.update(game, .016)
	assert(not doors.any(func(d): return d.playing))
	for hinge: Node3D in game.bus_door_hinges:
		assert(is_zero_approx(hinge.rotation.y))
	game.ambulance.transform = stop_pose
	game.speed = 0.0
	if not check_departure_indicator(game):
		quit(1)
		return
	TranslationServer.set_locale("en")
	await process_frame
	if game.bus_board.text != "74  SICKLA UDDE" or game.rear_bus_board.text != game.bus_board.text:
		printerr("Changing language did not update the bus displays")
		quit(1)
		return
	var posts := get_nodes_in_group("bus_stop_posts")
	if posts.size() != 6:
		printerr("Expected one signpost at each of six stops")
		quit(1)
		return
	for post: Node3D in posts:
		var stop_id: int = game.BUS_STOP_NAMES.find(post.get_node("StopNameFront").get_meta("stop_name"))
		var waiting: Vector3 = game._stop_pavement(stop_id)
		var gap := Vector2(post.position.x - waiting.x, post.position.z - waiting.z).length()
		var pole := AABB(game._stop_flag_position(stop_id) - Vector3(.04, 2.005, .04), Vector3(.08, 4.65, .08))
		if gap < .8 or gap > 2.0 or not pole in game.roadside_solids or not pole.has_point(post.position):
			printerr("Stop pole must clear the waiting passenger and match its obstacle at ", post.position)
			quit(1)
			return
		if stop_id == 0:
			# Check the last six metres of the approach from the west.
			var curb: Vector3 = game._stop_curb(stop_id)
			var sign_position := Vector2(post.position.x, post.position.z)
			for offset in [0, 3, 6]:
				var eye := Vector2(curb.x - offset, curb.z)
				for tree: Vector3 in game.trunks:
					var centre := Vector2(tree.x, tree.z)
					var near := Geometry2D.get_closest_point_to_segment(centre, eye, sign_position)
					if centre.distance_to(near) < tree.y + 1.0:
						printerr("Tree in the square stop sightline at ", centre)
						quit(1)
						return
		var flag := post.find_child("Bus stop flag", true, false) as MeshInstance3D
		var ground: float = game._foot_height(post.position.x, post.position.z)
		if not flag or absf((flag.global_transform * flag.get_aabb()).position.y - ground) > .001:
			printerr("Bus stop post does not meet the pavement at ", post.position)
			quit(1)
			return
		for side in [-1, 1]:
			var face := post.get_node("StopNameFront" if side == 1 else "StopNameBack") as Label3D
			if face.position.z * side <= .03 or face.position.x * side < .17 or face.basis.z.z * side < .99:
				printerr("Bus stop lettering must face out and clear the symbol at ", post.position)
				quit(1)
				return
	var labels := get_nodes_in_group("bus_stop_labels")
	for label in labels:
		if label.text != "74  SICKLA UDDE\n" + str(label.get_meta("stop_name")):
			printerr("Changing language did not update the stop sign")
			quit(1)
			return
	if labels.size() != 12:
		printerr("Expected two signs at each of six stops")
		quit(1)
		return
	game._save_checkpoint()
	write_incomplete_checkpoint(game)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if game.find_child("ResumeCheckpoint", true, false) or game.wallet != starting_balance + 45:
		printerr("Incomplete checkpoint affected the menu or wallet")
		quit(1)
		return
	game.start_button.pressed.emit()
	if game.mode != "playing":
		printerr("Fresh start unavailable after incomplete checkpoint")
		quit(1)
		return
	if not check_traffic_lights(game) or not check_opposing_bus(game):
		quit(1)
		return
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Both bus displays followed the six stops and three completed journeys paid once each.")
	quit()

func check_door_angles(game: Node3D, angle: float) -> bool:
	if game.bus_door_hinges.size() != 6:
		return false
	for index in game.bus_door_hinges.size():
		var hinge: Node3D = game.bus_door_hinges[index]
		if hinge.get_child_count() < 7 or not is_equal_approx(hinge.rotation.y, -angle if index % 2 == 0 else angle):
			return false
	return true

func check_fare_checkpoint() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.BUS)
	game.gentle_driving = true
	game.start_button.pressed.emit()
	game.set_process(false)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var balance: int = game.wallet
	var original_locale := TranslationServer.get_locale()
	for locale in ["en", "de", "es", "fi", "fr", "nb", "sv"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var stop_name: String = game.BUS_STOP_NAMES[game.BUS_STOPS[0]]
		var expected: String = game.tr("Next stop: %s") % game.tr(stop_name)
		if game.next_bus_stop_board.text != expected or game.bus_leg != 0:
			printerr("The first stop did not survive the language switch to ", locale)
			quit(1)
			return
	TranslationServer.set_locale(original_locale)
	await process_frame
	for stop in game.BUS_STOPS.size():
		game.ambulance.position = game._mission_destination()
		game._update_arrival(game.HELP_DURATION)
		var fares := floori((stop + 1) / 2.0)
		if game.bus_leg != stop + 1 or game.wallet != balance + fares * 15 \
				or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != fares:
			printerr("Incorrect bus leg, fare or receipt at stop ", stop + 1)
			quit(1)
			return
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.bus_leg != game.BUS_STOPS.size() or game.wallet != balance + 45 \
			or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != 3:
		printerr("The saved bus route did not restore all three fares and receipts")
		quit(1)
		return
	print("The first stop survived seven language switches. All six stops, three fares and three saved receipts verified.")
	game._finish_quit(false)

func check_glazing(game: Node, body: Node3D) -> bool:
	var mounts := body.find_children("Windscreen wiper mounting cap*", "MeshInstance3D", true, false)
	if mounts.size() != 2:
		printerr("The bus must have one washer nozzle at each windscreen wiper")
		return false
	for mount: MeshInstance3D in mounts:
		var nozzle := mount.get_node_or_null("Windscreen washer nozzle") as MeshInstance3D
		var outlet := mount.get_node_or_null("Windscreen washer outlet") as MeshInstance3D
		if nozzle == null or outlet == null or outlet.position.z <= nozzle.position.z:
			printerr("The windscreen washer outlet is missing or recessed behind its housing")
			return false
	var doors := body.find_children("Passenger door tinted glazing*", "MeshInstance3D", true, false)
	var cabin := body.find_child("Cabin", true, false) as MeshInstance3D
	var cabin_uses_glazing := false
	if cabin:
		for surface in cabin.mesh.get_surface_count():
			if cabin.get_surface_override_material(surface) == game.bus_glazing:
				cabin_uses_glazing = true
				break
	if not cabin_uses_glazing or doors.size() != 6 or not doors.all(func(pane: MeshInstance3D): return pane.material_override == game.bus_glazing):
		printerr("Unexpected bus glazing on ", body.name, " (", doors.size(), " panes, cabin override ", cabin_uses_glazing, ")")
		return false
	return true

func check_door_apertures(body: Node3D) -> bool:
	var cabin := body.find_child("Cabin", true, false) as MeshInstance3D
	var shell := body.find_child("Painted bodyshell", true, false) as MeshInstance3D
	for sill: MeshInstance3D in body.find_children("Passenger door sill*", "MeshInstance3D", true, false):
		var center := body.to_local(sill.global_position)
		for fixed_part: MeshInstance3D in [shell, cabin]:
			var faces := fixed_part.mesh.get_faces()
			for height in [.65, .99, 1.33, 1.65, 2.30]:
				for offset in [-.30, 0.0, .30]:
					var start := body.to_global(Vector3(center.x - .20, height, center.z + offset))
					var end := body.to_global(Vector3(center.x + .50, height, center.z + offset))
					var a := fixed_part.to_local(start)
					var b := fixed_part.to_local(end)
					for i in range(0, faces.size(), 3):
						if Geometry3D.segment_intersects_triangle(a, b, faces[i], faces[i + 1], faces[i + 2]) != null:
							printerr("Bus doorway at ", center.z, " is blocked by fixed ", fixed_part.name)
							return false
	return true

func check_departure_indicator(game: Node) -> bool:
	var calm: bool = game.calm_mode
	var steady: bool = game.steady_player_lights
	game.calm_mode = false
	game.steady_player_lights = false
	game.speed = 0.0
	game.steering = 0.0
	game.driven_turn_signals.advance(0.0, 0.0, false)
	for tick in 20:
		game._update_traffic(.4)
	game._update_traffic(.1)
	var lamps: Array[MeshInstance3D] = game.bus_departure_lamps
	var right_lamps: Array[MeshInstance3D] = game.driven_turn_signals.right
	if not check_bus_indicator_mounts(game.vehicle_model, lamps, 1.0) \
			or not check_bus_indicator_mounts(game.vehicle_model, right_lamps, -1.0):
		return false
	var arrow: Label3D = game.vehicle_model.find_child("Dashboard left indicator", true, false)
	var right_arrow: Label3D = game.vehicle_model.find_child("Dashboard right indicator", true, false)
	if not arrow.visible or right_arrow.visible:
		printerr("Dashboard did not indicate the left turn")
		return false
	if not game.bus_departure_pending or lamps.size() != 3 or not lamps.all(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure indicators expired before the bus could move: ", game.bus_departure_pending,
			", ", lamps.size(), " lamps, phase ", game.driven_turn_signals.phase)
		return false
	game._update_traffic(.4)
	if arrow.visible or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure lights did not blink together while waiting")
		return false
	var departure_time: float = game.bus_merge_time
	game.speed = -1.0
	game._update_traffic(.1)
	if not game.bus_departure_pending or game.bus_merge_time != departure_time or game.driven_turn_signals.direction != 0:
		printerr("Reversing started or cancelled the bus departure")
		return false
	game.speed = 0.0
	game._update_traffic(.1)
	if game.driven_turn_signals.direction != -1 or not arrow.visible:
		printerr("The departure signal did not resume after reversing")
		return false
	game.speed = 2.0
	for tick in 60:
		game._update_traffic(.1)
	game._update_traffic(.1)
	game.speed = 0.0
	game.calm_mode = calm
	game.steady_player_lights = steady
	if game.bus_departure_pending or game.bus_merge_time != 0 or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure indicators stayed on after leaving the stop")
		return false
	game.driven_turn_signals.advance(1.0, .1, false)
	if arrow.visible or not right_arrow.visible:
		printerr("Dashboard did not indicate the right turn")
		return false
	if not right_lamps.all(func(lamp: MeshInstance3D): return lamp.visible) \
			or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("The right turn did not light just the three right-side indicators")
		return false
	game.driven_turn_signals.advance(0.0, 0.0, false)
	print("All three departure indicators blinked through the wait and switched off after moving.")
	return true

func check_bus_indicator_mounts(body: Node3D, lamps: Array[MeshInstance3D], expected_side: float) -> bool:
	var front_lens: MeshInstance3D
	var rear_attached := false
	var side_attached := false
	for lamp in lamps:
		var lens := lamp.get_parent() as MeshInstance3D
		if lens == null or signf(body.to_local(lens.global_position).x) != expected_side:
			printerr("A bus turn indicator is on the wrong side")
			return false
		if lamp.mesh != lens.mesh:
			continue
		if lens.name.begins_with("Bus front indicator lens"):
			front_lens = lens
		rear_attached = rear_attached or lens.name.begins_with("Amber lens")
		side_attached = side_attached or lens.name.begins_with("Bus side indicator amber lens")
	if lamps.size() != 3 or not (front_lens and rear_attached and side_attached):
		printerr("Expected three bus indicators using their lens meshes")
		return false
	var model_inverse := body.global_transform.affine_inverse()
	var indicator := (model_inverse * front_lens.global_transform) * front_lens.get_aabb()
	for housing: MeshInstance3D in body.find_children("Bus running light housing*", "MeshInstance3D", true, false):
		var running_light := (model_inverse * housing.global_transform) * housing.get_aabb()
		if signf(running_light.get_center().x) != expected_side:
			continue
		var gap := indicator.position.x-running_light.end.x if expected_side > 0 else running_light.position.x-indicator.end.x
		if gap < .005:
			printerr("Bus front indicator clearance is less than 5 mm: ", gap)
			return false
		return true
	printerr("The bus front indicator has no adjacent running light housing")
	return false

func check_registration(body: Node3D) -> bool:
	var front := body.find_child("Bus front registration", true, false) as Label3D
	var rear := body.find_child("Bus rear registration", true, false) as Label3D
	var imported := body.find_child("Bus fleet registration", true, false) as MeshInstance3D
	if not front or not rear or not imported or imported.visible or front.text != "HBR 074" or rear.text != front.text:
		printerr("The front and rear registrations do not match on ", body.name)
		return false
	return true

func check_front_tow_cover(body: Node3D) -> bool:
	var bumper := body.find_child("Bumper", true, false) as MeshInstance3D
	var seam := body.find_child("Front towing eye cover seam", true, false) as MeshInstance3D
	var cover := body.find_child("Front towing eye cover", true, false) as MeshInstance3D
	var notch := body.find_child("Front towing eye cover release notch", true, false) as MeshInstance3D
	if not bumper or not seam or not cover or not notch:
		printerr("A bus variant is missing its front towing eye cover or fitting")
		return false
	var seam_center := bumper.to_local(seam.global_position)
	var bumper_bounds := bumper.get_aabb()
	if absf(seam_center.z - bumper_bounds.end.z) > .005 \
			or absf(seam_center.x) + seam.get_aabb().size.x * .5 > bumper_bounds.size.x * .5:
		printerr("A bus towing eye cover is not attached to its front bumper")
		return false
	return true

func check_door_floor(body: Node3D) -> bool:
	var floor_panel := body.find_child("Passenger saloon floor", true, false) as MeshInstance3D
	var sills := body.find_children("Passenger door sill*", "MeshInstance3D", true, false)
	if floor_panel == null or sills.size() != 3:
		printerr("The bus must have a saloon floor and three passenger door sills")
		return false
	var body_space := body.global_transform.affine_inverse()
	var floor_y := ((body_space * floor_panel.global_transform) * floor_panel.get_aabb()).end.y
	for sill: MeshInstance3D in sills:
		var sill_y := ((body_space * sill.global_transform) * sill.get_aabb()).end.y
		if floor_y < sill_y or floor_y - sill_y > .15:
			printerr("The bus aisle must start no more than 15 cm above ", sill.get_path())
			return false
	return true

func check_side_indicators(model: Node3D) -> bool:
	var shell := model.find_child("Painted bodyshell", true, false) as MeshInstance3D
	var housings := model.find_children("Bus side indicator housing*", "MeshInstance3D", true, false)
	if housings.size() != 2 or not shell:
		printerr("Missing bus side indicator housing or body")
		return false
	var faces := shell.mesh.get_faces()
	for housing: MeshInstance3D in housings:
		var local := shell.global_transform.affine_inverse() * housing.global_transform
		var bounds := local * housing.get_aabb()
		for y in [bounds.position.y, bounds.end.y]:
			for z in [bounds.position.z, bounds.end.z]:
				var start := Vector3(bounds.position.x, y, z)
				var end := Vector3(bounds.end.x, y, z)
				var seated := false
				for i in range(0, faces.size(), 3):
					if Geometry3D.segment_intersects_triangle(start, end, faces[i], faces[i+1], faces[i+2]) != null:
						seated = true
						break
				if not seated:
					printerr("Bus indicator corner is off the fixed panel at ", start)
					return false
	return true

func check_enamel(model: Node3D) -> bool:
	for label in ["Painted bodyshell", "Sculpted red front apron", "Engine access hatch"]:
		var panel := model.find_child(label, true, false) as MeshInstance3D
		if not panel:
			printerr("Missing city bus panel ", label)
			return false
		var paint := panel.get_active_material(0) as StandardMaterial3D
		if not paint or paint.metallic != 0.0 or paint.detail_enabled or not paint.normal_enabled \
				or not paint.normal_texture or not paint.roughness_texture:
			printerr("Expected solid enamel on ", label, " in ", model.name)
			return false
	return true

func check_tyres(game: Node, model: Node3D) -> bool:
	var casings := model.find_children("Däck*", "MeshInstance3D", true, false)
	if casings.size() != 4:
		printerr("Expected four city bus tyres")
		return false
	for casing: MeshInstance3D in casings:
		if casing.mesh != game.bus_tyre_mesh or casing.lod_bias != .25 \
				or not casing.get_aabb().size.is_equal_approx(Vector3(.92,.21,.92)):
			printerr("Bus tyre lost its shared mesh or original rolling dimensions")
			return false
	# Check the actual imported shoulder on both faces of the shared tyre.
	var vertices: PackedVector3Array = game.bus_tyre_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for side in [-1, 1]:
		var recess := false
		var guard := false
		for point in vertices:
			var profile := Vector2(Vector2(point.x, point.z).length(), point.y * side)
			recess = recess or profile.distance_to(Vector2(.389, .099)) < .0001
			guard = guard or profile.distance_to(Vector2(.399, .104)) < .0001
		if not recess or not guard:
			printerr("Missing the raised kerb guard on bus tyre side ", side)
			return false
	var rubber := game.bus_tyre_mesh.surface_get_material(0) as StandardMaterial3D
	if not rubber or rubber.metallic != 0.0 or not rubber.uv2_triplanar or not rubber.detail_normal or not rubber.roughness_texture:
		printerr("Bus sidewalls need nonmetallic textured rubber")
		return false
	return true

func check_traffic_lights(game: Node) -> bool:
	var bus: Node3D = game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.BUS], -480, 56, 1, 5.0, .8)
	var traffic_bus: Dictionary = game.traffic_data.back()
	var route := Curve3D.new()
	route.add_point(Vector3(-480,0,65))
	route.add_point(Vector3(-480,0,10))
	traffic_bus.route = route
	traffic_bus.distance = 9.0
	game._place_traffic(traffic_bus)
	var mount: Node3D = traffic_bus.model.get_node("Traffic headlights")
	var beams := mount.find_children("*", "SpotLight3D", false, false)
	var lenses := bus.find_children("Bus headlight lens*", "MeshInstance3D", true, false)
	if not check_glazing(game, bus) or not check_glazing(game, game.parked_cars[game.BUS]):
		return false
	for body: Node3D in [bus, game.parked_cars[game.BUS]]:
		if not check_tyres(game, body) or not check_enamel(body) or not check_side_indicators(body):
			return false
		if not check_registration(body) or not check_front_tow_cover(body) or not check_door_floor(body):
			return false
		var markers := body.find_children("Bus rear upper marker lens*", "MeshInstance3D", true, false)
		if markers.size() != 2 or not markers.all(func(lens: MeshInstance3D): return lens.material_override == game.bus_rear_marker_finish):
			printerr("A bus variant did not use the shared rear position lights")
			return false
		var plate := body.find_child("Bus rear number plate", true, false) as MeshInstance3D
		var rear_badge := body.find_child("Bus rear badge", true, false) as Label3D
		assert(rear_badge != null and rear_badge.text == "City bus", "Rear badge must use the generic description")
		var badge := body.find_child("Bus front badge", true, false) as Label3D
		if badge == null or badge.text != "City bus" or badge.position.z <= 5.25:
			printerr("A bus variant is missing its front badge")
			return false
		if body.find_children("Bus mirror housing*", "MeshInstance3D", true, false).size() != 2 or body.find_children("Bus mirror glass*", "MeshInstance3D", true, false).size() != 4:
			printerr("A bus variant is missing its side mirror assemblies")
			return false
		for shell: MeshInstance3D in body.find_children("Mirror*", "MeshInstance3D", true, false):
			if shell.visible:
				printerr("An imported mirror shell is visible below its replacement")
				return false
		if plate == null or plate.material_override != game.bus_plate_finish:
			printerr("A bus variant did not use the day-controlled registration plate")
			return false
		var lamps := 0
		for part in plate.get_children():
			if part is MeshInstance3D and part.material_override == game.bus_plate_lamp_finish:
				lamps += 1
		if lamps != 2:
			printerr("A bus variant did not have two day-controlled plate lamps")
			return false
	if beams.size() != 2 or lenses.size() != 4:
		printerr("The traffic bus should have two beams and four lenses")
		return false
	for beam: SpotLight3D in beams:
		if not lenses.any(func(lens: MeshInstance3D): return lens.to_global(lens.get_aabb().get_center()).distance_to(beam.global_position) < .05):
			printerr("A traffic bus beam is detached from its lens")
			return false
	for night in [true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		if not beams.all(func(beam: SpotLight3D): return beam.visible == night) or not lenses.all(func(lens: MeshInstance3D): return (lens.get_active_material(0).emission_energy_multiplier > 0) == night):
			printerr("Traffic bus beams or lenses did not follow the day cycle")
			return false
	var centre: StandardMaterial3D = traffic_bus.brake_lens.get_meta("centre_lamp", null)
	if centre == null or centre.emission_enabled:
		printerr("The traffic bus centre brake lamp should start off")
		return false
	traffic_bus.speed = 4.0
	traffic_bus.cruise = 0.0
	game._update_traffic(.016)
	if not centre.emission_enabled:
		printerr("Traffic braking did not activate the bus centre lamp")
		return false
	traffic_bus.cruise = 5.0
	traffic_bus.speed = 0.0
	game._update_traffic(.016)
	if centre.emission_enabled:
		printerr("Traffic acceleration did not release the bus centre lamp")
		return false
	return true

func check_opposing_bus(game: Node3D) -> bool:
	game.mode = "menu"
	game._on_vehicle_selected(game.BUS)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	var stop: Vector3 = game._stop_curb(4)
	var player: Node3D = game.ambulance
	player.global_position = stop - Vector3.RIGHT * 12.0
	player.global_basis = Basis.looking_at(Vector3.RIGHT)
	var opposite_lane := -2.35
	var traffic: Node3D = game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.BUS], stop.x + 14.0, opposite_lane, -1.0, 4.0, 1.0)
	var item: Dictionary = game.traffic_data.back()
	var route := Curve3D.new()
	route.add_point(Vector3(stop.x + 14.0, 0, opposite_lane))
	route.add_point(Vector3(stop.x - 26.0, 0, opposite_lane))
	item.route = route
	item.distance = 0.0
	game._place_traffic(item)
	var player_shape: AABB = game._model_bounds(player, game.vehicle_model)
	var traffic_shape: AABB = game._model_bounds(traffic, item.model)
	var player_start := player.position.x
	var traffic_start := traffic.position.x
	var minimum_gap := INF
	var crossed := false
	var traffic_wheels: Array[Node3D] = item.wheels
	if traffic_wheels.size() != 4:
		printerr("The traffic bus must have four rolling wheel assemblies")
		return false
	var initial_angles: Array[float] = []
	for wheel in traffic_wheels:
		initial_angles.append(wheel.rotation.x)
	game.mouse_gas = true
	for frame in 420:
		game._drive(1.0 / 60.0)
		game._update_traffic(1.0 / 60.0)
		var player_bounds := player.global_transform * player_shape
		var traffic_bounds := traffic.global_transform * traffic_shape
		if player_bounds.end.x >= traffic_bounds.position.x and traffic_bounds.end.x >= player_bounds.position.x:
			minimum_gap = minf(minimum_gap, player_bounds.position.z - traffic_bounds.end.z)
		if player.position.x > traffic.position.x + 5.0:
			crossed = true
			break
	game.mouse_gas = false
	if not crossed or player.position.x - player_start < 5.0 or traffic_start - traffic.position.x < 5.0 \
			or not is_finite(minimum_gap) or minimum_gap <= 0.0:
		printerr("The two buses did not meet with body clearance: ", minimum_gap, " m")
		return false
	print("Opposing buses passed Västra torget with %.2f m of model clearance." % minimum_gap)
	var traffic_travel := traffic_start - traffic.position.x
	for index in traffic_wheels.size():
		var wheel := traffic_wheels[index]
		var expected := traffic_travel / float(wheel.get_meta("radius"))
		if absf(angle_difference(initial_angles[index] + expected, wheel.rotation.x)) > .015:
			printerr("A traffic bus wheel did not follow the measured travel: ", wheel.name)
			return false
	player.global_position = stop - Vector3.RIGHT * 12.0
	game.speed = 0.0
	var prior_crash_setting: bool = game.allow_crashes
	game.allow_crashes = false
	traffic.global_position = player.global_position + Vector3.RIGHT * 16.0
	var obstacle := traffic.global_transform * traffic_shape
	game.mouse_gas = true
	for frame in 420:
		game._drive(1.0 / 60.0)
		if (player.global_transform * player_shape).intersects(obstacle):
			game.mouse_gas = false
			printerr("The player bus overlapped stopped traffic")
			return false
	game.mouse_gas = false
	var gap := obstacle.position.x - (player.global_transform * player_shape).end.x
	if absf(game.speed) > .05 or gap > 1.5 or player.position.x - player_start < 1.0:
		printerr("The player bus did not approach and stop behind traffic: gap ", gap)
		return false
	var stopped_x := player.position.x
	traffic.global_position += Vector3.FORWARD * 5.0
	game.mouse_gas = true
	for frame in 180:
		game._drive(1.0 / 60.0)
		if player.position.x > stopped_x + 2.0:
			break
	game.mouse_gas = false
	if player.position.x <= stopped_x + 2.0:
		printerr("The player bus did not resume when its lane cleared")
		return false
	game.allow_crashes = true
	player.global_position = stop - Vector3.RIGHT * 12.0
	traffic.global_basis = player.global_basis
	var clearance: float = game._player_extent().x + item.length
	traffic.global_position = player.global_position + Vector3.RIGHT * (clearance + .8)
	item.speed = 0.0
	game.speed = 7.0
	game.mouse_gas = true
	var transferred := false
	for frame in 40:
		game._drive(1.0 / 60.0)
		if item.speed > 0.0:
			var contact_gap := traffic.position.x - player.position.x - clearance
			transferred = contact_gap >= -.002 and game.speed < 7.0
			break
	game.mouse_gas = false
	game.allow_crashes = prior_crash_setting
	if not transferred:
		printerr("The bus did not transfer speed at bumper contact")
		return false
	return true

func write_incomplete_checkpoint(game: Node) -> void:
	var damaged: Dictionary = game.road_checkpoint.duplicate(true)
	damaged["tram"] = {"mode": 1}
	var config := ConfigFile.new()
	config.load(game.SETTINGS_PATH)
	config.set_value("player", "road_checkpoint", damaged)
	config.save(game.SETTINGS_PATH)


func check_driver(game: Node) -> bool:
	var wheel: Node3D = game.cabin_wheel
	var driver: Node3D = game.road_driver
	var bus: Node3D = game.ambulance
	if not wheel or bus.to_local(wheel.global_position).x >= 0.0:
		printerr("Bus steering wheel is missing or is on the wrong side")
		return false
	var door_sills: Array[Node] = game.vehicle_model.find_children("Passenger door sill*","MeshInstance3D",true,false)
	var tyres: Array[Node] = game.vehicle_model.find_children("Däck*","MeshInstance3D",true,false)
	if door_sills.size() != 3 or tyres.size() != 4:
		printerr("Bus door or wheel geometry is missing: ",door_sills.size()," sills, ",tyres.size()," tyres")
		return false
	var cushion := game.vehicle_model.find_child("Driver seat cushion",true,false) as MeshInstance3D
	var cushion_bounds := cushion.get_aabb()
	for alma in [true,false]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		if not driver.is_visible_in_tree() or absf(bus.to_local(driver.global_position).x-bus.to_local(wheel.global_position).x) > .03:
			printerr("Bus driver is not seated behind the wheel")
			return false
		var jacket := driver.get_node("Jacket") as MeshInstance3D
		var fabric := jacket.material_override as StandardMaterial3D
		var insignia := jacket.get_node_or_null("Bus uniform insignia") as Node3D
		if fabric == null or not fabric.albedo_color.is_equal_approx(Color("#223751")) or insignia == null:
			printerr("The bus driver must wear the navy uniform")
			return false
		for arm: Node3D in driver.get_meta("arms"):
			var upper := arm.get_child(0) as MeshInstance3D
			var forearm := arm.get_node("Forearm") as MeshInstance3D
			if upper.material_override != fabric or forearm.material_override != fabric:
				printerr("The bus driver's sleeves must match the uniform jacket")
				return false
		for detail in ["Name badge","Uniform tie"]:
			var accessory := insignia.get_node_or_null(detail) as MeshInstance3D
			if accessory == null or not accessory.is_visible_in_tree():
				printerr("The bus driver's uniform is missing ", detail)
				return false
		for turn in [-1.0,1.0,0.0]:
			game.mouse_steering = turn
			game.steering = turn
			game._drive(1.0/60.0)
			var contact := cushion.to_local(driver.to_global(Vector3.UP * .64))
			if absf(contact.y - cushion_bounds.end.y) > .035 \
					or contact.x < cushion_bounds.position.x or contact.x > cushion_bounds.end.x \
					or contact.z < cushion_bounds.position.z or contact.z > cushion_bounds.end.z:
				printerr("The bus driver lost seat contact while steering: ", contact)
				return false
			if game.front_knuckles.size() != 2:
				printerr("Both front wheels must steer")
				return false
			for joint: Node3D in game.front_knuckles:
				if not is_equal_approx(joint.rotation.y,-turn*deg_to_rad(33.0)):
					printerr("Front wheel did not reach the tested steering angle")
					return false
			var bus_inverse := bus.global_transform.affine_inverse()
			for sill: MeshInstance3D in door_sills:
				var door_bounds: AABB = (bus_inverse*sill.global_transform)*sill.get_aabb()
				for tyre: MeshInstance3D in tyres:
					var tyre_bounds: AABB = (bus_inverse*tyre.global_transform)*tyre.get_aabb()
					var longitudinal_gap := maxf(door_bounds.position.z-tyre_bounds.end.z,tyre_bounds.position.z-door_bounds.end.z)
					if longitudinal_gap < .06:
						printerr("A bus door is too close to a wheel: ",longitudinal_gap)
						return false
			var arms: Array = driver.get_meta("arms")
			for index in arms.size():
				var hand: Node3D = arms[index].get_node("Hand")
				var grip: Vector3 = wheel.to_global(Vector3.RIGHT*game.grip_radius*(-1 if index == 0 else 1))
				if hand.to_global(game.PALM_GRIP).distance_to(grip) > .01:
					printerr("Bus driver lost their grip while steering")
					return false
	var blades: Array[Node] = game.vehicle_model.find_children("Windscreen wiper blade*","MeshInstance3D",true,false)
	if blades.size() != 2 or game.wiper_pivots.size() != 2:
		printerr("Both bus wipers must have a working pivot")
		return false
	var parked_heights: Array[float] = []
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(TAU)
	for blade: MeshInstance3D in blades:
		parked_heights.append(blade.to_global(blade.get_aabb().get_center()).y)
	for precipitation in [Vector2.RIGHT,Vector2.DOWN]:
		game.weather.intensity = precipitation
		game._advance_wipers(PI/5.4)
		for index in blades.size():
			var blade := blades[index] as MeshInstance3D
			if blade.to_global(blade.get_aabb().get_center()).y <= parked_heights[index]+.1:
				printerr("Precipitation did not lift both bus wipers")
				return false
		game.weather.intensity = Vector2.ZERO
		game._advance_wipers(TAU)
		for index in blades.size():
			var blade := blades[index] as MeshInstance3D
			if not is_equal_approx(blade.to_global(blade.get_aabb().get_center()).y,parked_heights[index]):
				printerr("A bus wiper did not return to its parked position")
				return false
	game.camera_f6 = true
	var view_key := InputEventKey.new()
	view_key.pressed = true
	game.phone.open_button.pressed.emit()
	for key in [KEY_C, KEY_F6]:
		view_key.keycode = key
		game._unhandled_key_input(view_key)
		if game.cockpit_view:
			printerr("A camera shortcut changed the view while the phone was open")
			return false
	game.phone.toggle()
	game._unhandled_key_input(view_key)
	if not game.cockpit_view or driver.visible:
		printerr("Bus driver obstructed the cockpit camera")
		return false
	var previous_locale := TranslationServer.get_locale()
	for locale in ["en","de","es","fi","fr","nb","sv"]:
		TranslationServer.set_locale(locale)
		for speed_mps in [0.0,5.0,-2.0]:
			# Simulate a frame in which steering or contact limited the actual travel.
			game.speedometer_actor = game.ambulance
			game.measured_speed = absf(speed_mps)
			game.speed = -12.0 if speed_mps < 0.0 else 12.0
			game._refresh_status()
			var expected := game.tr("%d km/h") % roundi(absf(speed_mps)*3.6)
			if game.dash_speed.text != expected or game.speedometer.text != expected:
				printerr("Bus dashboard did not report the current speed")
				return false
			var direction := "Reversing" if speed_mps < 0.0 else "Forward" if speed_mps > 0.0 else "Stopped"
			if game.dash_direction.text != direction:
				printerr("Bus dashboard did not indicate the actual movement state")
				return false
			for label: Label3D in [game.dash_speed,game.dash_direction]:
				var width := ThemeDB.fallback_font.get_string_size(label.atr(label.text),HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
				if width*label.pixel_size > .311:
					printerr("Bus dashboard text is wider than its screen in ",locale)
					return false
	TranslationServer.set_locale(previous_locale)
	game.speed = 0.0
	game.mode = "complete"
	view_key.keycode = KEY_ENTER
	game._unhandled_key_input(view_key)
	if game.cockpit_view or not driver.visible:
		printerr("A new bus trip inherited the previous driver's camera")
		return false
	return true
