extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func fail(message: String) -> void:
	printerr(message)
	quit(1)

func check_route_ends(game) -> void:
	var road := Curve3D.new()
	road.add_point(Vector3.ZERO)
	road.add_point(Vector3.RIGHT * 10)
	road.add_point(Vector3(10,0,10))
	road.add_point(Vector3.BACK * 10)
	var axis := Vector3.RIGHT
	assert(game._traffic_turn_intent(road, 0, 1, axis, 6) == 1)
	assert(game._traffic_turn_intent(road, 0, 1, axis, 26) == -1)
	assert(game._traffic_turn_intent(road, 25, 1, axis, 6) == 0)
	assert(game._traffic_turn_intent(road, 5, -1, Vector3.BACK, 6) == 0)
	road.add_point(Vector3.ZERO)
	var length := road.get_baked_length()
	assert(game._traffic_turn_intent(road, length - 5, 1, axis, 6) == 1)
	assert(game._traffic_turn_intent(road, 5, -1, Vector3.BACK, 6) == 1)
	assert(game._traffic_turn_intent(road, length - 6, 1, axis, 6) == 1)
	# Editing the same route must immediately restore clamping.
	road.set_point_position(4, Vector3(0,0,1))
	assert(game._traffic_turn_intent(road, length - 5, 1, axis, 6) == 0)

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	check_route_ends(game)
	if "--grip-surfaces" in OS.get_cmdline_user_args():
		await verify_grip_surfaces(game)
		return
	for traffic: Dictionary in game.traffic_data:
		if traffic.turn_signals.left.size() < 2 or traffic.turn_signals.right.size() < 2:
			fail("Traffic vehicle is missing front or rear indicators on either side")
			return
	if not verify_city_wheels(game):
		return
	game.traffic_data.clear()
	game.ambulance.hide()
	game.calm_mode = false
	game.steady_player_lights = false
	var silver: Node3D = game._spawn_traffic("res://vehicles/traffic_suv_silver.glb", -103, 2.35, 1, 0.0)
	var silver_signals: RefCounted = game.traffic_data.back().turn_signals
	for side in [silver_signals.left, silver_signals.right]:
		if not side.any(func(lamp): return lamp.get_parent().name.begins_with("Mirror indicator optic")):
			fail("The silver SUV needs a modeled repeater on both mirrors.")
			return
	for direction in [-1, 1]:
		silver_signals.advance(direction, .04, false)
		if not selected_side_is_lit(silver_signals, direction, 3):
			fail("A silver SUV mirror repeater did not light on the selected side.")
			return
		silver_signals.advance(direction, .4, false)
		if not both_sides_are_dark(silver_signals):
			fail("The silver SUV's indicators did not enter the dark phase.")
			return
	var roadside_mirrors: Array[Node] = game.casualty.find_children("Mirror indicator optic*", "MeshInstance3D", true, false)
	if roadside_mirrors.size() != 2 or not roadside_mirrors.all(func(lens): return lens in game.hazard_lenses):
		fail("The silver SUV's mirror repeaters must also work as hazards at a breakdown.")
		return
	game.traffic_data.clear()
	silver.free()
	var actor: Node3D = game._spawn_traffic("res://vehicles/traffic_suv_blue.glb", -103, 2.35, 1, 0.0)
	var item: Dictionary = game.traffic_data.back()
	for lamps in [item.turn_signals.left, item.turn_signals.right]:
		for lens_name in ["Front amber indicator", "Rear indicator lens", "Mirror indicator optic"]:
			if not lamps.any(func(lamp): return lamp.get_parent().name.begins_with(lens_name)):
				fail("The BWM Y5 N70i must use its modeled indicator lens: " + lens_name)
				return
	for direction in [-1, 1]:
		var route := Curve3D.new()
		route.add_point(Vector3(-103, 0, 2.35))
		route.add_point(Vector3(-99, 0, 2.35))
		route.add_point(Vector3(-99, 0, 2.35 + 25 * direction))
		item.route = route
		item.distance = 0.0
		game._place_traffic(item)
		game._update_traffic(.04)
		if not selected_side_is_lit(item.turn_signals, direction):
			fail("A waiting car did not indicate its planned turn at %s" % actor.position)
			return
		game._update_traffic(.4)
		if not both_sides_are_dark(item.turn_signals):
			fail("The turning car's indicator did not blink off")
			return
		game.calm_mode = true
		game._update_traffic(0.0)
		if not selected_side_is_lit(item.turn_signals, direction):
			fail("Turning on calm mode must light the selected side during an off phase")
			return
		game.calm_mode = false
		game._update_traffic(0.0)
		if not both_sides_are_dark(item.turn_signals):
			fail("Turning off calm mode must restore the current blink phase")
			return
		item.distance = 13.0
		game._place_traffic(item)
		game._update_traffic(.04)
		if item.turn_signals.direction != 0 or not both_sides_are_dark(item.turn_signals):
			fail("The car did not cancel its indicator after the turn")
			return
	if not verify_successive_turns(game, item):
		return
	if "--city-only" in OS.get_cmdline_user_args():
		game._finish_quit(false)
		return
	var tram = game.tram
	var users: Array[AABB] = []
	if not verify_boulevard_wheels(tram, users, game._visible_parked_bounds()):
		return
	var car: Dictionary = tram.road_cars.front()
	var west_south_start := Vector3(tram.WEST + tram.RADIUS, .04, tram.SOUTH)
	var west_south_end := Vector3(tram.WEST, .04, tram.SOUTH - tram.RADIUS)
	for direction in [-1, 1]:
		var point := west_south_start if direction > 0 else west_south_end
		car.offset = tram.street_axis.get_closest_offset(point) - 3.0 * direction
		car.direction = direction
		car.actor.transform = tram._carriageway_pose(car.offset, direction)
		tram._advance_road_cars(.04, users, game._visible_parked_bounds())
		if not selected_side_is_lit(car.turn_signals, direction):
			fail("A boulevard car did not indicate the bend in direction %d" % direction)
			return
	var corner: float = tram.track.get_closest_offset(west_south_start)
	tram.distance = corner - 3.0
	tram.place_sections()
	tram.advance(.04, true, 0.0, 1.0)
	for signals in tram.cab_indicators:
		if not selected_side_is_lit(signals, 1, 1):
			fail("The tram's front and rear must indicate on the same side")
			return
	tram.distance = corner + 35.0
	tram.place_sections()
	tram.advance(.04, true, 0.0, 1.0)
	for signals in tram.cab_indicators:
		if signals.direction != 0 or not both_sides_are_dark(signals):
			fail("The tram did not cancel both cab indicators after the bend")
			return
	print("Road cars indicated left and right and cancelled after the turn. Both tram ends indicated the same side around the bend.")
	game._finish_quit(false)

func verify_successive_turns(game: Node, item: Dictionary) -> bool:
	var start := Vector3(89.0, 0, 2.35)
	var right_turn := Vector3(99.65, 0, 2.35)
	var left_turn := Vector3(99.65, 0, 62.35)
	var route := Curve3D.new()
	for point in [start, right_turn, left_turn, Vector3(135, 0, 62.35)]:
		route.add_point(point)
	var first_corner := start.distance_to(right_turn)
	var second_corner := first_corner + right_turn.distance_to(left_turn)
	var actor: Node3D = item.actor
	item.route = route
	item.distance = 0.0
	item.speed = 4.0
	item.cruise = 4.0
	game.street_signals.phase = 0
	game._place_traffic(item)
	var turns_seen := Vector2i.ZERO
	var cancelled_between := false
	var crossed_both := false
	for tick in 1600:
		game._update_traffic(.05)
		var distance: float = item.distance
		var selected_side: int = item.turn_signals.direction
		if distance > first_corner - 5.0 and distance < first_corner - .3:
			if selected_side != 1:
				fail("The right indicator dropped out before the first crossing")
				return false
			turns_seen.x += 1
		elif distance > first_corner + 2.0 and distance < second_corner - 12.0:
			cancelled_between = true
			if selected_side != 0 or (-actor.basis.z).dot(Vector3.BACK) < .999:
				fail("Between crossings at %s: indicator=%s, heading=%s" % [actor.position, selected_side, -actor.basis.z])
				return false
		elif distance > second_corner - 5.0 and distance < second_corner - .3:
			if selected_side != -1:
				fail("The left indicator dropped out before the second crossing")
				return false
			turns_seen.y += 1
		elif distance > second_corner + 2.0:
			crossed_both = true
			if selected_side != 0 or (-actor.basis.z).dot(Vector3.RIGHT) < .999:
				fail("The car retained an indicator after taking the second turn")
				return false
			break
	if not crossed_both or not cancelled_between or turns_seen.x < 5 or turns_seen.y < 5:
		fail("The traffic car did not drive through both crossings and show both turns")
		return false
	print("The SUV blinked right at the first crossing and left at the second, cancelling after each turn.")
	return true

func verify_bicycle_indicators(item: Dictionary) -> bool:
	var model: Node3D = item.model
	var mount := model.get_node_or_null("Bicycle indicators") as Node3D
	if not mount or mount.get_child_count() != 6:
		fail("Both bars and four bicycle lenses must follow the bicycle")
		return false
	var original := model.transform
	var was_visible := model.visible
	model.show()
	for pitch in [0.0, .23, -.15]:
		model.transform = original * Transform3D(Basis(Vector3.RIGHT, pitch), Vector3.ZERO)
		for front in [true, false]:
			var bar := mount.get_node("Front turn signal bar" if front else "Rear turn signal bar") as Node3D
			var target := Vector3(0,1.08,.68) if front else Vector3(0,1.09,-.41)
			if model.to_local(bar.global_position).distance_to(target) > .0001:
				fail("A turn signal bar separated from the bicycle")
				return false
	for lamp in item.turn_signals.left + item.turn_signals.right:
		if not mount.is_ancestor_of(lamp):
			fail("A bicycle flasher does not follow its mount")
			return false
	model.hide()
	if mount.is_visible_in_tree():
		fail("Bicycle indicators remained visible without their bicycle")
		return false
	model.visible = was_visible
	model.transform = original
	return true

func verify_pedal_motion(item: Dictionary) -> bool:
	var pedals = item.pedals
	if not pedals or pedals.legs.size() != 2:
		fail("Each cyclist needs two moving legs")
		return false
	var samples: int = 2 * pedals.CYCLE_SAMPLES
	var step: float = pedals.METRES_PER_TURN / samples
	var head: Vector3 = pedals._point(pedals._bone("Head"))
	var shoulder: int = pedals._bone("LeftArm")
	var neutral: Vector3 = pedals._point(shoulder)
	for frame in 2 * (samples + 1):
		var travel := 0.0 if frame == 0 or frame == samples + 1 else (step if frame <= samples else -step)
		pedals.advance(travel)
		var phase := TAU * (frame if frame <= samples else 2*samples + 1 - frame) / samples
		if head.distance_to(pedals._point(pedals._bone("Head"))) > .0001:
			fail("The rider moved away from the helmet")
			return false
		var sway: float = pedals._point(shoulder).y - neutral.y
		if absf(sway) > .012 or (absf(sin(phase)) > .99 and absf(sway) < .008):
			fail("Shoulder motion lost its pedal rhythm")
			return false
		for leg in pedals.legs:
			var axle := Vector3(leg.side * .12, .46, -.02)
			var foot: Vector3 = axle + Vector3(0,cos(phase),sin(phase)) * pedals.RADIUS * leg.side
			var ankle: Vector3 = pedals._point(leg.shoe)
			if leg.pedal.position.distance_to(foot) > .0001 or ankle.distance_to(foot + Vector3(0,.14,-.095)) > .001:
				fail("The commuter's shoe left the pedal at frame %d" % frame)
				return false
			var crank: MeshInstance3D = leg.crank
			if crank.transform.translated_local(Vector3.UP * .5 * pedals.RADIUS).origin.distance_to(foot) > .0001:
				fail("The crank no longer meets the pedal")
				return false
			for pair in [[leg.thigh,leg.shin],[leg.shin,leg.shoe]]:
				var length: float = pedals._point(pair[0]).distance_to(pedals._point(pair[1]))
				var rest: float = pedals.rest[pair[0]].origin.distance_to(pedals.rest[pair[1]].origin)
				if absf(length - rest * pedals.HEIGHT) > .0001:
					fail("Cycling stretched a leg bone")
					return false
			var side := "Left" if leg.side > 0 else "Right"
			var grip: AABB = pedals.grips[leg.side]
			var center := grip.get_center()
			var radius := grip.size.y * .5
			for digit in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
				var key: String = side + "Hand" + digit
				var tip: Vector3 = pedals._point(pedals._bone(key + "4")) - center
				var bend: Vector3 = pedals._point(pedals._bone(key + "2")) - center
				if absf(tip.x) > grip.size.x * .5 or tip.y >= 0 or Vector2(tip.y,tip.z).length() > radius + .012:
					fail("The %s fingertip missed the underside of the grip" % key)
					return false
				if (bend.z >= -radius if digit == "Thumb" else bend.z <= 0):
					fail("The thumb must oppose the fingers on the handlebar")
					return false
			var knuckle: Vector3 = pedals._point(pedals._bone(side+"HandMiddle1")) - center
			if knuckle.distance_to(Vector3(0,radius + (.013 if leg.side > 0 else .011),.020)) > .0001:
				fail("The commuter lost the handlebar grip")
				return false
	return true

func verify_city_wheels(game: Node3D) -> bool:
	var moved := {}
	var cyclists := 0
	var riders: Array[Node3D] = [game.courier]
	for item: Dictionary in game.traffic_data:
		var packed_path: String = item.model.scene_file_path
		var expected := 2 if item.has("scooter") or packed_path.ends_with("cyklist.glb") or packed_path.ends_with("classic_moped.glb") else 4
		if item.wheels.size() != expected:
			fail("%s has %d animated wheel pivots, expected %d" % [packed_path, item.wheels.size(), expected])
			return false
		if not verify_reverse_roll(game, item.actor, item.wheels, packed_path):
			return false
		if packed_path.ends_with("cyklist.glb"):
			cyclists += 1
			riders.append(item.model)
			if not verify_pedal_motion(item) or not verify_bicycle_indicators(item):
				return false
			var first: Node3D = item.wheels[0]
			var second: Node3D = item.wheels[1]
			var spacing := first.global_position.distance_to(second.global_position)
			var gap := spacing - float(first.get_meta("radius")) - float(second.get_meta("radius"))
			if absf(spacing - 1.0656) > .005 or gap < .34:
				fail("Traffic bicycle has %.3f m wheelbase and %.3f m tyre clearance" % [spacing, gap])
				return false
			var front_lens := item.model.find_child("Cycle front lens", true, false) as MeshInstance3D
			var rear_lens := item.model.find_child("Cycle rear lens", true, false) as MeshInstance3D
			if not front_lens or not rear_lens:
				fail("The bicycle needs both modeled light lenses")
				return false
			var previous_time: int = game.time_mode
			for night in [false, true]:
				game.time_mode = int(night)
				game._update_daylight(0.0)
				for lens in [front_lens, rear_lens]:
					var finish := lens.material_override as StandardMaterial3D
					if not finish or (finish.emission_energy_multiplier > 0) != night:
						fail("Bicycle lenses must follow the day/night setting")
						return false
			game.time_mode = previous_time
			game._update_daylight(0.0)
			for pivot: Node3D in item.wheels:
				if pivot.find_children("Bicycle rim*", "MeshInstance3D", false, false).size() != 1:
					fail("Each bicycle wheel must turn with exactly one rim")
					return false
				if not pivot.find_children("Brake pad*", "MeshInstance3D", true, false).is_empty():
					fail("The brake pads must remain on the bicycle frame")
					return false
	if cyclists < 2:
		fail("Expected both city cyclists during the wheel check")
		return false
	var outfits := {}
	for rider in riders:
		var bodies := rider.find_children("Commuter", "MeshInstance3D", true, false)
		if bodies.size() != 1:
			fail("Expected one skinned commuter per bicycle")
			return false
		var body: MeshInstance3D = bodies[0]
		var original := body.mesh.surface_get_material(0) as StandardMaterial3D
		var knit := body.material_override as ShaderMaterial
		if knit and (knit.get_shader_parameter("fabric") != original.albedo_texture
				or knit.get_shader_parameter("normal_map") != original.normal_texture
				or knit.get_shader_parameter("surface") != original.roughness_texture):
			fail("Cycling clothes must reuse the commuter's original surface maps")
			return false
		outfits[knit.get_shader_parameter("dye") if knit else original.albedo_color] = true
	if outfits.size() < 3:
		fail("The courier and two commuters need distinct pullovers")
		return false
	for step in 90:
		var offsets: Array[float] = []
		var poses: Array = []
		for item: Dictionary in game.traffic_data:
			offsets.append(item.distance)
			poses.append(item.wheels.map(func(wheel: Node3D) -> Basis: return wheel.basis))
		# Advance the avenue and trains too; wheel checks must not freeze a blocking tram.
		game.tram.advance(.1, false, 0.0, 0.0)
		game._update_traffic(.1)
		for index in game.traffic_data.size():
			var item: Dictionary = game.traffic_data[index]
			var travel := fposmod(item.distance - offsets[index], item.route.get_baked_length())
			if travel > .001:
				moved[index] = true
			for i in item.wheels.size():
				var wheel: Node3D = item.wheels[i]
				var edge_motion := wheel.global_basis.x.normalized().cross(Vector3.DOWN).dot(-item.actor.global_basis.z.normalized())
				var expected_basis: Basis = poses[index][i] * Basis(Vector3.RIGHT, -signf(edge_motion) * travel / float(wheel.get_meta("radius")))
				if not wheel.basis.is_equal_approx(expected_basis):
					fail("%s wheel %d did not follow traffic movement" % [item.model.scene_file_path, i])
					return false
	if moved.size() != game.traffic_data.size():
		for index in game.traffic_data.size():
			if not moved.has(index):
				var stopped: Dictionary = game.traffic_data[index]
				printerr("Unmoved traffic: %s at %s route=%s distance=%s" % [stopped.model.scene_file_path, stopped.actor.position, stopped.route.get_baked_length(), stopped.distance])
		fail("Only %d of %d traffic vehicles moved during the wheel check" % [moved.size(), game.traffic_data.size()])
		return false
	print("All wheel pivots followed forward and negative travel on %d city traffic vehicles." % moved.size())
	return true

func verify_reverse_roll(game: Node3D, actor: Node3D, wheels: Array[Node3D], label: String) -> bool:
	var heading := -actor.global_basis.z.normalized()
	var before: Array = wheels.map(func(wheel: Node3D) -> Basis: return wheel.basis)
	game._roll_wheels(wheels, -.20, heading)
	for index in wheels.size():
		var wheel := wheels[index]
		var edge_motion := wheel.global_basis.x.normalized().cross(Vector3.DOWN).dot(heading)
		var reverse_spin := signf(edge_motion) * .20 / float(wheel.get_meta("radius"))
		var expected_basis: Basis = before[index] * Basis(Vector3.RIGHT, reverse_spin)
		if absf(edge_motion) < .99 or not wheel.basis.is_equal_approx(expected_basis):
			fail("%s wheel %d did not roll correctly for negative travel" % [label, index])
			return false
		wheel.basis = before[index]
	return true

func verify_boulevard_wheels(tram: Node3D, users: Array[AABB], parked: Array[AABB]) -> bool:
	var moved := {}
	for car: Dictionary in tram.road_cars:
		if car.wheels.size() != 4:
			fail("A boulevard car is missing a wheel pivot")
			return false
		if not verify_reverse_roll(tram.get_parent(), car.actor, car.wheels, String(car.actor.name)):
			return false
	for step in 90:
		var positions: Array[Vector3] = []
		var poses: Array = []
		for car: Dictionary in tram.road_cars:
			positions.append(car.actor.position)
			poses.append(car.wheels.map(func(wheel: Node3D) -> Basis: return wheel.basis))
		tram._advance_road_cars(.1, users, parked)
		for index in tram.road_cars.size():
			var car: Dictionary = tram.road_cars[index]
			var travel: float = car.actor.position.distance_to(positions[index])
			if travel > .001:
				moved[index] = true
			for i in car.wheels.size():
				var wheel: Node3D = car.wheels[i]
				var edge_motion := wheel.global_basis.x.normalized().cross(Vector3.DOWN).dot(-car.actor.global_basis.z.normalized())
				var expected_basis: Basis = poses[index][i] * Basis(Vector3.RIGHT, -signf(edge_motion) * travel / float(wheel.get_meta("radius")))
				if not wheel.basis.is_equal_approx(expected_basis):
					fail("Boulevard car %d wheel %d did not follow its movement" % [index, i])
					return false
	if moved.size() != tram.road_cars.size():
		fail("Only %d of %d boulevard cars moved during the wheel check" % [moved.size(), tram.road_cars.size()])
		return false
	print("All four wheels followed forward and negative travel on %d boulevard cars." % moved.size())
	return true

func selected_side_is_lit(signals: RefCounted, direction: int, minimum_lamps := 2) -> bool:
	var selected: Array[MeshInstance3D] = signals.right if direction > 0 else signals.left
	var other: Array[MeshInstance3D] = signals.left if direction > 0 else signals.right
	return signals.direction == direction and selected.size() >= minimum_lamps \
		and selected.all(func(lamp: MeshInstance3D): return lamp.visible) \
		and not other.any(func(lamp: MeshInstance3D): return lamp.visible)

func both_sides_are_dark(signals: RefCounted) -> bool:
	return not (signals.left + signals.right).any(func(lamp: MeshInstance3D): return lamp.visible)

# Use --grip-surfaces in a graphical session to check deformed skin, including
# between baked pedal poses. A bone-only test cannot see skin inside the grip.
func verify_grip_surfaces(game: Node3D) -> void:
	if DisplayServer.get_name() == "headless":
		fail("Grip surface checks require a graphical renderer")
		return
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.disable_3d = true
	var bikes := 0
	for actor in game.traffic_data:
		if not actor.get("pedals"):
			continue
		var pedals = actor.pedals
		pedals.set_culled(false)
		var body := pedals.rig.get_node("Commuter") as MeshInstance3D
		var mount := pedals.rider.get_parent() as Node3D
		var local := mount.global_transform.affine_inverse() * body.global_transform
		var peak := Vector2.ZERO
		for phase in 16:
			pedals.advance(pedals.METRES_PER_TURN * (0.5 / pedals.CYCLE_SAMPLES if phase == 0 else 1.0 / 16.0))
			await process_frame
			await process_frame
			var skin := body.bake_mesh_from_current_skeleton_pose()
			var points: PackedVector3Array = skin.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for side in [-1, 1]:
				var grip: AABB = pedals.grips[side]
				var sectors := 0
				for point in points:
					var offset := local * point - grip.get_center()
					if absf(offset.x) > grip.size.x * .5:
						continue
					var depth := grip.size.y * .5 - Vector2(offset.y, offset.z).length()
					if depth > -.002:
						sectors |= 1 << ((2 if offset.y > 0 else 0) + (1 if offset.z > 0 else 0))
						var index := 0 if side < 0 else 1
						peak[index] = maxf(peak[index], depth)
				if sectors != 15:
					fail("The fingers no longer surround the rubber at phase %d" % phase)
					return
		print("Peak grip penetration in model mm (right, left) ", peak * 1000)
		if peak.x > .0015 or peak.y > .0032:
			fail("A rider's fingers intersect the handlebar too deeply")
			return
		bikes += 1
	if bikes != 2:
		fail("Expected two traffic cyclists")
		return
	game._finish_quit(false)
