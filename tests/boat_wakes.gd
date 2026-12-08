extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	game.boating = true
	game.wave_time = 0.0
	game.ferry_delay = 0.0
	# The rendered hull must straddle the water in the parked berth.
	var canal := game.get_node("Sjöstadskanalen") as MeshInstance3D
	var water_y := (canal.global_transform * canal.get_aabb()).end.y
	var police_shell := game.police_boat.get_node("Patrol hull") as MeshInstance3D
	var parked_hull := police_shell.global_transform * police_shell.get_aabb()
	assert(is_equal_approx(parked_hull.size.z, 12.50))
	assert(absf(water_y - parked_hull.position.y - .60) < .02)
	assert(parked_hull.end.y > water_y)
	var wakes = game.boat_wakes
	var launch_speeds := [0.0, 2.0, 8.0, -1.6]
	for police in [false, true]:
		game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
		game._select_police_boat(police)
		game.launch.position = Vector3(66,-.94,88)
		game.launch.rotation.y = 0.0
		if police:
			var model_bounds: AABB = game._model_bounds(game.police_boat, game.launch)
			for angle in [0.0, PI * .25, PI * .5, PI]:
				var boat_pose := Transform3D(Basis(Vector3.UP, angle), game.launch.position)
				var bounds := boat_pose * model_bounds
				var projection := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
				var footprint: Rect2 = game._launch_footprint(game.launch.position, angle)
				assert(footprint.grow(.001).encloses(projection))
		var strengths: Array[float] = []
		for speed: float in launch_speeds:
			wakes.clear()
			game.launch_speed = speed
			game._update_moorings(.015)
			strengths.append(absf(wakes.packets[0].w) if not wakes.packets.is_empty() else 0.0)
			if ClassDB.class_exists(&"Trail3D"):
				var trail: Node3D = game.launch_foam
				assert(trail != null and trail.is_class(&"Trail3D"))
				if speed == 0.0 or speed == 8.0:
					assert(bool(trail.get("emitting")) == (speed == 8.0))
				if speed == 8.0:
					var origin: Vector2 = game.water_finish.get_shader_parameter("wake_origin")
					assert(Vector2(trail.position.x, trail.position.z).is_equal_approx(origin))
			if speed != 0.0:
				var source: Vector4 = wakes.packets[0]
				var foam_origin: Vector2 = game.water_finish.get_shader_parameter("wake_origin")
				var foam_heading: Vector2 = game.water_finish.get_shader_parameter("wake_heading")
				assert(foam_heading.is_equal_approx(Vector2.UP * signf(speed)))
				assert(foam_heading.dot(foam_origin - Vector2(game.launch.position.x, game.launch.position.z)) < 0.0)
				assert(Vector2(source.x, source.y).is_equal_approx(foam_origin))
				assert(source.w < 0 and signf(source.y - game.launch.position.z) == signf(speed))
				if police:
					var local_z := police_shell.get_aabb().end.z if speed > 0 else police_shell.get_aabb().position.z
					var end := police_shell.to_global(Vector3(0,0,local_z))
					assert(foam_origin.is_equal_approx(Vector2(end.x,end.z)))
				assert(game.water_finish.get_shader_parameter("wake_packet_count") == wakes.packets.size())
		assert(strengths[0] == 0.0 and strengths[2] > strengths[1] and strengths[1] > 0.0 and strengths[3] > 0.0)
	wakes.clear()
	var parked: Node3D = game.parked_launch
	var parked_rest := parked.position
	wakes.packets = PackedVector4Array([Vector4(parked_rest.x - 6, parked_rest.z, 1.9, -.29)])
	game._update_moorings(0.0)
	assert(parked.position.y > parked_rest.y + .025)
	assert(Vector2(parked.position.x, parked.position.z) == Vector2(parked_rest.x, parked_rest.z))
	assert(game.launch_mooring_lines[0].visible)
	# Drive each playable boat past the passenger ship at the same clock instant.
	var moored: Node3D = game.south_moored_vessels[1].boat
	var quay_eyes := game.find_children("Mooring rope eye", "MeshInstance3D", true, false) as Array[Node]
	assert(quay_eyes.size() == 4)
	for berth: Dictionary in game.south_moored_vessels:
		for rope: Dictionary in berth.lines:
			var line: MeshInstance3D = rope.node
			assert(line.mesh is ArrayMesh)
			var profile := line.mesh.get_aabb().size
			assert(profile.x > .085 and is_equal_approx(profile.y, float(rope.length)))
			var shore: Vector3 = rope.shore
			var meets_eye := false
			for eye: MeshInstance3D in quay_eyes:
				var offset := eye.to_local(shore)
				var ring := eye.mesh as TorusMesh
				var radius := (ring.inner_radius + ring.outer_radius) * .5
				if is_zero_approx(offset.y) and is_equal_approx(Vector2(offset.x, offset.z).length(), radius):
					meets_eye = true
					break
			assert(meets_eye, "The shore end must meet the rope eye, clear of the bollard neck.")
	for police in [false, true]:
		game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
		game._select_police_boat(police)
		game.wave_time = 0.0
		wakes.clear()
		game.launch_speed = 0.0
		game.launch.position = Vector3(58.5,-.94,98)
		game._update_moorings(0.0)
		var rest := moored.position
		var measured_heave := 0.0
		game.mouse_gas = true
		for frame in 420:
			game._drive_launch(1.0 / 60.0)
			game._update_moorings(1.0 / 60.0)
			for berth: Dictionary in game.south_moored_vessels:
				var vessel: Node3D = berth.boat
				for rope: Dictionary in berth.lines:
					var line: MeshInstance3D = rope.node
					var half_length := float(rope.length) * .5
					# The cylinder caps overlap the fastenings slightly.
					assert(line.to_global(Vector3.DOWN * half_length).distance_to(vessel.to_global(rope.attachment)) < .02)
					assert(line.to_global(Vector3.UP * half_length).distance_to(rope.shore) < .02)
			if frame == 0:
				assert(is_equal_approx(moored.position.y, rest.y))
			measured_heave = maxf(measured_heave, absf(moored.position.y - rest.y))
		game.mouse_gas = false
		game.launch_speed = 0.0
		# Wakes travel outward after the boat passes the berth and stops.
		for frame in 360:
			game._update_moorings(1.0 / 60.0)
			measured_heave = maxf(measured_heave, absf(moored.position.y - rest.y))
		assert(game.launch.position.z < 80.0 and measured_heave > .025, "Launch %s, moored boat heave %.4f m" % [game.launch.position, measured_heave])
		assert(Vector2(moored.position.x, moored.position.z) == Vector2(rest.x, rest.z))
		print("Passenger ship heave from ", "police boat" if police else "motorboat", ": ", measured_heave, " m")
	wakes.clear()
	wakes.update(.2, Vector2.ZERO, 0.0, Vector2.ONE, .24)
	wakes.update(.05, Vector2.ZERO, .29, Vector2.ONE, .24)
	assert(wakes.packets.size() == 2 and wakes.packets[0].w > 0.0 and wakes.packets[1].w < 0.0)
	# At most 12 active crests per source fit the shader's 24-slot array.
	wakes.clear()
	var peak_packets := 0
	for frame in 1200:
		wakes.update(1.0 / 60.0, Vector2.ZERO, .29, Vector2.ONE, .24)
		peak_packets = maxi(peak_packets, wakes.packets.size())
	assert(peak_packets == 24)
	var center := Vector2(66,88)
	var probe := Vector3(72,-.94,88)
	wakes.clear()
	wakes.update(.01,center,.29,Vector2.ZERO,0)
	assert(wakes.surface(probe).is_zero_approx())
	wakes.update(1.9,center,0,Vector2.ZERO,0)
	assert(absf(wakes.surface(probe).y) > .04)
	assert(wakes.surface(probe,-1).is_zero_approx())
	for offset in [-2.7, -1.6, -.55, .55, 1.6, 2.7]:
		var radius: float = wakes.packets[0].z * wakes.PROPAGATION + offset
		var point := Vector3(center.x, probe.y, center.y) + Vector3(.6, 0, .8) * radius
		var response: Vector3 = wakes.surface(point)
		var slope_x: float = (wakes.surface(point + Vector3.RIGHT * .01).y - wakes.surface(point - Vector3.RIGHT * .01).y) / .02
		var slope_z: float = (wakes.surface(point + Vector3.BACK * .01).y - wakes.surface(point - Vector3.BACK * .01).y) / .02
		assert(Vector2(response.x, response.z).distance_to(Vector2(slope_x, slope_z)) < .001,
			"Boat tilt must follow the actual gradient across both sides of the wake.")
	wakes.update(wakes.LIFETIME,center,0,Vector2.ZERO,0)
	assert(wakes.packets.is_empty())

	# At the same radius only positions downstream of the stern should react.
	wakes.clear()
	wakes.update(.01, Vector2.ZERO, .29, Vector2.ZERO, 0.0, Vector2.UP)
	wakes.update(1.9, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
	var left := Vector3(-4.65, 0, 3.0)
	var right := Vector3(4.65, 0, 3.0)
	var left_wave: Vector3 = wakes.surface(left)
	var right_wave: Vector3 = wakes.surface(right)
	assert(absf(left_wave.y) > .001 and left_wave.is_equal_approx(Vector3(-right_wave.x, right_wave.y, right_wave.z)))
	assert(wakes.surface(Vector3(left.x, 0, -left.z)).is_zero_approx())
	assert(wakes.surface(Vector3(5.65, 0, .1)).is_zero_approx())
	var slope_across: float = (wakes.surface(left + Vector3.RIGHT * .01).y - wakes.surface(left - Vector3.RIGHT * .01).y) / .02
	var slope_aft: float = (wakes.surface(left + Vector3.BACK * .01).y - wakes.surface(left - Vector3.BACK * .01).y) / .02
	assert(Vector2(left_wave.x, left_wave.z).distance_to(Vector2(slope_across, slope_aft)) < .001)
	wakes.clear()
	wakes.update(.01, Vector2.ZERO, .29, Vector2.ZERO, 0.0, Vector2.DOWN)
	wakes.update(1.9, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
	assert(wakes.surface(left).is_zero_approx())
	assert(is_equal_approx(wakes.surface(Vector3(left.x, 0, -left.z)).y, left_wave.y))

	# Compare the same clock instant, so wind-driven idle motion cannot pass this check.
	game.wave_time = 19.0
	game.ferry_delay = 0.0
	game._select_police_boat(false)
	game.boating = false
	game.launch_speed = 0.0
	game.launch.position = game.LAUNCH_BERTH
	wakes.clear()
	game._update_moorings(.01)
	assert(wakes.packets.size() == 1 and wakes.packets[0].w > 0.0)
	wakes.clear()
	game._update_moorings(0.0)
	var floaters: Array[Node3D] = [game.launch, game.police_boat, game.ferry]
	for berth: Dictionary in game.moorings:
		floaters.append(berth.boat)
		floaters.append(berth.buoy)
	for berth: Dictionary in game.south_moored_vessels:
		floaters.append(berth.boat)
	game.police_patrol_stage = 1
	game.police_patrol_marker.position = game.POLICE_PATROL_STOPS[0] + Vector3.UP * .65
	game.police_patrol_marker.show()
	floaters.append(game.police_patrol_marker)
	for floater: Node3D in floaters:
		var baseline := floater.transform
		var point := floater.position
		var strength := .29 if floater == game.launch else -.29
		wakes.packets = PackedVector4Array([Vector4(point.x - 5, point.z, 1.9, strength * .5)])
		game._update_moorings(0.0)
		var lower_heave := absf(floater.position.y - baseline.origin.y)
		assert(lower_heave > .005, str(floater.name))
		wakes.packets = PackedVector4Array([Vector4(point.x - 5, point.z, 1.9, strength)])
		game._update_moorings(0.0)
		assert(absf(floater.position.y - baseline.origin.y) > lower_heave,
			"A stronger wake should move %s farther" % floater.name)
		assert(not floater.basis.is_equal_approx(baseline.basis), str(floater.name))
		assert(Vector2(floater.position.x, floater.position.z).is_equal_approx(Vector2(baseline.origin.x,baseline.origin.z)))
		wakes.clear()
		game._update_moorings(0.0)
		assert(floater.transform.is_equal_approx(baseline), str(floater.name))
	assert(game.water_finish.get_shader_parameter("wake_packet_count") == 0)
	var buoy: Node3D = game.moorings[0].buoy
	var buoy_height := buoy.position.y
	var buoy_point := Vector2(buoy.position.x, buoy.position.z)
	# Sample the trough so the buoy's crest immersion limit does not clip the sum.
	wakes.update(.01, buoy_point - Vector2(6.8, 0), .29, buoy_point + Vector2(0, 6.8), .24)
	wakes.update(1.9, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
	var from_launch: Vector3 = wakes.surface(buoy.position, 1)
	var from_ferry: Vector3 = wakes.surface(buoy.position, -1)
	assert(absf(from_launch.y) > .005 and absf(from_ferry.y) > .005)
	game._update_moorings(0.0)
	assert(is_equal_approx(buoy.position.y - buoy_height, from_launch.y + from_ferry.y),
		"A buoy must respond to both simultaneous wakes.")
	# Expire both wakes without advancing the ambient bobbing clock.
	wakes.update(wakes.LIFETIME, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
	game._update_moorings(0.0)
	assert(wakes.packets.is_empty() and game.water_finish.get_shader_parameter("wake_packet_count") == 0,
		"Expired wakes must disappear from the rendered water.")
	assert(is_equal_approx(buoy.position.y, buoy_height),
		"The buoy must return to its calm-water height after both wakes expire.")

	# Let the ferry emit its own wakes on both legs with the motorboat alongside.
	var ferry_probe := Vector2(75.5, -42.0)
	for departure in [0.0, 29.0]:
		game.wave_time = departure
		game.ferry_delay = 0.0
		game.launch.position = Vector3(ferry_probe.x, -.94, ferry_probe.y)
		wakes.clear()
		var first_emission := -1
		var first_arrival := -1
		var peak_heave := 0.0
		for frame in 29 * 60:
			game._update_moorings(1.0 / 60.0)
			if not wakes.packets.is_empty():
				if first_emission < 0:
					first_emission = frame
				for packet: Vector4 in wakes.packets:
					assert(packet.w > 0.0)
			var calm_height := -.94 + .026 * sin(float(game.wave_time) * 1.7)
			var heave := absf(game.launch.position.y - calm_height)
			if first_arrival < 0 and heave > .01:
				first_arrival = frame
			peak_heave = maxf(peak_heave, heave)
			assert(Vector2(game.launch.position.x, game.launch.position.z) == ferry_probe)
		assert(first_emission >= 5 * 60 and first_arrival > first_emission and peak_heave > .025,
			"Ferry leg starting at %s s emitted at frame %s, arrived at frame %s, peak heave %.4f m" % [
				departure, first_emission, first_arrival, peak_heave])
		print("Ferry leg starting at ", departure, " s lifted the motorboat by ", peak_heave, " m.")
	wakes.clear()
	# A stationary helm must show zero while a ferry wake lifts and rolls the hull.
	game.boating = true
	game.walker.hide()
	game.launch_speed = 0.0
	game.launch.position = game.LAUNCH_BERTH
	wakes.packets = PackedVector4Array([Vector4(game.launch.position.x - 6, game.launch.position.z, 1.9, .29)])
	var gauge_start: Vector3 = game.launch.position
	game._process(1.0 / 60.0)
	assert(absf(game.launch.position.y - gauge_start.y) > .01)
	assert(game.speedometer_face.visible and game.speedometer_kmh == 0)
	assert(is_zero_approx(game.speedometer_needle_fraction))
	game.mouse_gas = true
	for frame in 20:
		game._process(1.0 / 60.0)
	game.mouse_gas = false
	assert(game.speedometer_kmh > 0 and game.speedometer_needle_fraction > 0.0)
	print("Boat wakes scale with speed, travel after the boat stops, and lift ferries, moored boats and buoys.")
	game._finish_quit(false)
