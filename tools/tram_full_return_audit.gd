extends SceneTree
## Exercise the imported train in normal live return traffic.

func _initialize() -> void:
	run.call_deferred()

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var tram = game.tram
	if tram.full_return == null or tram.return_axles.size() != 8:
		fail("Full-length return tram did not load.")
		return
	var forward_beams: Array[SpotLight3D] = []
	for train in [tram.full_main, tram.full_return]:
		for cab_index in [2, 1]:
			var end: Node3D = train.cars[cab_index]
			var beams := end.find_children("A35 forward beam*", "SpotLight3D", false, false)
			var lenses := end.find_children("Round cab lens*", "MeshInstance3D", false, false)
			lenses.append_array(end.find_children("Upper cab marker*", "MeshInstance3D", false, false))
			if beams.size() != (2 if cab_index == 2 else 0) or lenses.size() != 5:
				fail("Incorrect lights at an A35 cab.")
				return
			for lens: MeshInstance3D in lenses:
				var is_headlamp := lens.name.begins_with("Upper cab marker") or absf(lens.position.x) > .71
				var finish := lens.material_override as StandardMaterial3D
				if finish == null or finish.emission_enabled != (is_headlamp == (cab_index == 2)):
					fail("Incorrect lamp emission at an A35 cab.")
					return
			for beam: SpotLight3D in beams:
				forward_beams.append(beam)
	var saloon_lamps: Array[SpotLight3D] = []
	for train in [tram.full_main, tram.full_return]:
		for car: Node3D in train.cars:
			var lamps := car.find_children("Saloon downlight*", "SpotLight3D", false, false)
			if lamps.size() != 3:
				fail("Missing saloon lights in an A35 section.")
				return
			for lamp: SpotLight3D in lamps:
				if not (-lamp.basis.z).is_equal_approx(Vector3.DOWN):
					fail("An A35 saloon spotlight is not facing the aisle.")
					return
				saloon_lamps.append(lamp)
	if tram._saloon_fill.size() < 3:
		fail("Missing bounced light on the A35 floor, lining or seat shells.")
		return
	var original_time_mode: int = game.time_mode
	for time_mode in [0, 1]:
		game.time_mode = time_mode
		game._update_daylight(0.0)
		for beam in forward_beams:
			if beam.visible != (time_mode == 1) or not is_equal_approx(beam.light_energy, 2.8 * time_mode):
				fail("The A35 headlight beams do not follow the day/night setting.")
				return
		for lamp in saloon_lamps:
			if not is_equal_approx(lamp.light_energy, .65 if time_mode == 0 else 3.2):
				fail("The A35 saloon did not adjust to the day/night setting.")
				return
		var expected_fill := .07 if time_mode == 0 else .28
		if not is_equal_approx(tram._saloon_fabric.get_shader_parameter("bounced_light"), expected_fill):
			fail("The A35 seat fabric did not follow the interior lighting.")
			return
		for finish: StandardMaterial3D in tram._saloon_fill.values():
			if not finish.emission_enabled or not is_equal_approx(finish.emission_energy_multiplier, expected_fill):
				fail("An A35 panel did not follow the interior lighting.")
				return
	print("Verified all 18 A35 saloon lights in both daylight and darkness.")
	game.time_mode = original_time_mode
	game._update_daylight(0.0)
	print("Verified directional running lights and night beams on both A35 trains.")
	for train in [tram.full_main, tram.full_return]:
		var upholstered_surfaces := 0
		for car: Node3D in train.cars:
			for pad: MeshInstance3D in car.find_children("Upholstered *", "MeshInstance3D", true, false):
				var fabric := pad.material_override as ShaderMaterial
				if fabric == null or fabric.shader != preload("res://environment/tram_seat_fabric.gdshader"):
					fail("Missing patterned material on an A35 seat.")
					return
				upholstered_surfaces += 1
		if upholstered_surfaces != 84:
			fail("Expected a patterned cushion and backrest on each of 42 A35 seats.")
			return
	print("Verified patterned fabric on all 84 seat surfaces per A35 train.")
	var cab := tram.return_sections[0].get_node_or_null("Full-length driver cab") as Node3D
	var driver := cab.get_node_or_null("TramDriver/Driver") as Node3D if cab != null else null
	var screen := tram.return_sections[0].find_child("Clear cab windscreen*", false, false) as MeshInstance3D
	if driver == null or screen == null:
		fail("Missing driver or transparent windscreen in the A35 cab.")
		return
	var driver_seat := cab.get_node("Tram driver seat cushion") as MeshInstance3D
	var driver_hips := driver_seat.to_local(driver.to_global(Vector3(0, .64, 0)))
	if absf(driver_hips.y - driver_seat.get_aabb().end.y) > .02:
		fail("The A35 driver misses the seat.")
		return
	var board := cab.get_node("Tram cab footboard") as MeshInstance3D
	for boot_name in ["Left boot", "Right boot"]:
		var boot := driver.get_node("Tram driver legs/" + boot_name) as MeshInstance3D
		var sole := boot.get_aabb().get_center()
		sole.y = boot.get_aabb().position.y
		var supported := board.to_local(boot.to_global(sole))
		if absf(supported.y - board.get_aabb().end.y) > .005 or not board.get_aabb().grow(.01).has_point(supported):
			fail("The A35 driver's feet miss the cab footboard.")
			return
	print("A35 driver's seat and footboard verified.")
	var seat_count := 0
	for car: Node3D in tram.return_sections:
		var seats := car.find_children("Passenger seat*", "Node3D", false, false)
		seat_count += seats.size()
		var riders := car.get_node_or_null("SeatedPassengers")
		if riders == null or riders.get_child_count() == 0:
			fail("A full-length saloon has no seated passengers.")
			return
		for rider: Node3D in riders.get_children():
			var found := false
			for seat: Node3D in seats:
				if Vector2(rider.position.x, rider.position.z).distance_to(Vector2(seat.position.x, seat.position.z)) > .002:
					continue
				found = true
				var cushion := seat.find_child("Upholstered cushion*", false, false) as MeshInstance3D
				var hips := cushion.to_local(rider.to_global(Vector3(0, .64, 0)))
				if absf(hips.y - cushion.get_aabb().end.y) > .02:
					fail("A return tram passenger is detached from the seat cushion.")
					return
				for boot_name in ["Left boot", "Right boot"]:
					var boot := rider.get_node("Tram passenger legs/" + boot_name) as MeshInstance3D
					var sole := boot.get_aabb().get_center()
					sole.y = boot.get_aabb().position.y
					if absf(car.to_local(boot.to_global(sole)).y - seat.position.y) > .007:
						fail("A return tram passenger's foot misses the saloon floor.")
						return
				break
			if not found:
				fail("A return tram passenger has no matching seat.")
				return
	if seat_count != 42:
		fail("Expected 42 fitted saloon seats.")
		return
	print("Verified 42 seat positions and seated riders in all three A35 saloons.")
	var leaves: Dictionary[Node3D, Vector3] = {}
	for car: Node3D in tram.return_sections:
		for leaf: Node3D in car.find_children("Passenger sliding door leaf*", "Node3D", false, false):
			leaves[leaf] = leaf.position
	var verified_stops: Dictionary[int, bool] = {}
	var motion := 0.0
	for tick in 2400:
		var before: float = tram.return_distance
		tram.advance(.25, false, 0.0, 0.0)
		var span: float = tram.return_track.get_baked_length()
		var step := fposmod(tram.return_distance - before, span)
		motion += step
		for leaf: Node3D in leaves:
			if leaf.position.is_equal_approx(leaves[leaf]):
				continue
			var station_index: int = tram.MEETING_STATIONS[tram.return_stop]
			var deck: MeshInstance3D = tram.stations[station_index].get_node("Island platform")
			var car := leaf.get_parent() as Node3D
			if step > .001 or not tram.return_waiting or signf(car.to_local(deck.global_position).x) != signf(leaf.position.x):
				fail("Return tram opened off-platform or while moving.")
				return
			if not verified_stops.has(station_index):
				var station: Node3D = tram.stations[station_index]
				var chevrons := station.find_children("Return door chevron*", "MeshInstance3D", false, false)
				if chevrons.size() != 6:
					fail("Expected six return-platform markings.")
					return
				for section: Node3D in tram.return_sections:
					var sum := Vector3.ZERO
					var count := 0
					for entry: Node3D in leaves:
						if entry.get_parent() == section and signf(entry.position.x) == signf(section.to_local(deck.global_position).x):
							count += 1
							sum += leaves[entry]
					var door_z := station.to_local(section.to_global(sum / maxf(count, 1))).z
					var matched := 0
					for chevron: Node3D in chevrons:
						if absf(absf(chevron.position.z - door_z) - .13) < .02:
							matched += 1
					if count != 2 or matched != 2:
						fail("A return doorway did not line up with its platform markings.")
						return
			verified_stops[station_index] = true
		if motion >= span and verified_stops.size() == 2:
			break
	if motion < tram.return_track.get_baked_length() or verified_stops.size() != 2:
		fail("Return tram did not complete its loop and open at both stations: %.2f m, %s" % [motion, verified_stops.keys()])
		return
	var span: float = tram.return_track.get_baked_length()
	var front := tram.return_sections[0] as Node3D
	var nose: Vector3 = tram.to_local(front.to_global(Vector3(0, .7, -4.85)))
	var obstacle := AABB(nose - Vector3(.3, .7, .3), Vector3(.6, 1.4, .6))
	var users: Array[AABB] = [obstacle]
	if tram._safe_full_return_step(.5, users, span) > 0.0:
		fail("Full-length return tram did not stop for an obstacle at the nose.")
		return
	var before: float = tram.return_distance
	var axle_poses := PackedFloat32Array()
	var angles := PackedFloat32Array()
	for axle: Node3D in tram.return_axles:
		axle_poses.append(tram.return_track.get_closest_offset(tram.to_local(axle.global_position)))
		angles.append(Vector3.UP.signed_angle_to(axle.basis.y, Vector3.RIGHT))
	tram.return_distance = fposmod(before + .6, span)
	tram._place_full_return(span)
	for index in tram.return_axles.size():
		var axle: Node3D = tram.return_axles[index]
		var current: float = tram.return_track.get_closest_offset(tram.to_local(axle.global_position))
		var movement := wrapf(current - axle_poses[index], -span * .5, span * .5)
		var turn := Vector3.UP.signed_angle_to(axle.basis.y, Vector3.RIGHT)
		if absf(wrapf(turn - angles[index] + movement / .315, -PI, PI)) > .002:
			fail("A full-length return axle did not rotate with its own rail distance.")
			return
	print("Nose obstacle protection and all eight rolling axle poses verified.")
	print("Full-length return tram covered %.1f m and opened only platform-side doors at both stops." % motion)
	game._finish_quit(false)
