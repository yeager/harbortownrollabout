extends SceneTree

class DockedHull extends Node3D:
	var writes := 0

	func _notification(what: int) -> void:
		if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
			writes += 1


func check_berthed_pose(game: Node) -> void:
	var hull := DockedHull.new()
	root.add_child(hull)
	hull.position = Vector3(12, -.94, 31)
	hull.rotation.y = .72
	hull.set_notify_local_transform(true)
	for wake in [0.0, .0000002, .073, -.024, 0.0]:
		var position := Vector3(12, -.94 + wake, 31)
		var rotation := Vector3(-wake, .72, wake * .4)
		var expected := hull.writes + int(position != hull.position) + int(rotation != hull.rotation)
		for repeat in 2:
			game._set_berthed_boat_pose(hull, -.94 + wake, -wake, wake * .4)
			assert(hull.position == position and hull.rotation == rotation)
			assert(hull.writes == expected)
	hull.free()


func check_deck_fittings(game: Node) -> void:
	assert(game.moorings.size() == 7)
	for index: int in game.moorings.size():
		var berth: Dictionary = game.moorings[index]
		var boat: Node3D = berth.boat
		var deck := boat.get_node("Fixed deck fittings") as MeshInstance3D
		var open_boat := index % 3 == 2
		assert(deck.transform == Transform3D.IDENTITY and deck.layers == 1)
		assert(deck.get_meta("fixed_source_meshes") == (46 if open_boat else 26))
		assert(deck.mesh.get_surface_count() == (5 if open_boat else 3))
		# Each box retains twelve triangles. The twelve straight ten-sided
		# tubes on a covered boat need forty each, including both caps.
		assert(deck.mesh.get_faces().size() == 3 * (552 if open_boat else 648))
		for surface in deck.mesh.get_surface_count():
			var paint := deck.get_active_material(surface) as StandardMaterial3D
			assert(paint.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		var pane := boat.get_node("Vindruta") as MeshInstance3D
		assert(pane.layers != 0 and pane.get_active_material(0) == game.moored_windscreen)
		var expected := Vector3(5.594, 1.336597, 2.04) if open_boat else Vector3(5.35, 1.6, 2.04)
		var hull: AABB = berth.hull_bounds
		assert(hull.position.distance_to(Vector3(-2.8, -.18, -1.02)) < .0001)
		assert(hull.size.distance_to(expected) < .0001)


func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	check_surface_bounds()
	check_stern_limits()
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	check_berthed_pose(game)
	check_deck_fittings(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	if "--quay-fittings-candidate" in OS.get_cmdline_user_args():
		for berth:Dictionary in game.south_moored_vessels:
			assert(preload("res://scripts/quay_fixed_fittings.gd").fit(berth.boat)>20)
		print("QUAY_FIXED_CANDIDATE enabled only for this scenario")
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
	var direction := Vector2.UP
	wakes.update(.01, Vector2.ZERO, .29, Vector2.ZERO, 0.0, direction)
	wakes.update(3.0, Vector2.ZERO, 0.0, Vector2.ZERO, 0.0)
	var crest_x := .355 * 4.0 + 1.2 * 3.0
	var crest := Vector3(crest_x, 0, 4)
	var crest_height: float = wakes.surface(crest).y
	assert(crest_height > .07 and is_equal_approx(crest_height, wakes.surface(Vector3(-crest_x, 0, 4)).y))
	assert(wakes.surface(Vector3(crest_x, 0, -4)).is_zero_approx())
	assert(wakes.surface(Vector3(0, 0, 4)).is_zero_approx())
	var wing := crest + Vector3.RIGHT * .16
	var gradient: Vector3 = wakes.surface(wing)
	var wing_slope_x: float = (wakes.surface(wing + Vector3.RIGHT * .001).y - wakes.surface(wing - Vector3.RIGHT * .001).y) / .002
	var wing_slope_z: float = (wakes.surface(wing + Vector3.BACK * .001).y - wakes.surface(wing - Vector3.BACK * .001).y) / .002
	assert(Vector2(gradient.x, gradient.z).distance_to(Vector2(wing_slope_x, wing_slope_z)) < .001)
	wakes.update(.7, Vector2.ZERO, .29, Vector2.ZERO, 0.0, Vector2.LEFT)
	assert(wakes.courses[0] == direction and wakes.courses[1] == Vector2.LEFT)
	wakes.clear()
	var launch_speeds := [0.0, 2.0, 8.0, -1.6]
	for police in [false, true]:
		game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
		game._select_police_boat(police)
		game.launch.position = Vector3(66,-.94,88)
		game.launch.rotation.y = 0.0
		game._refresh_ui()
		assert(game.camera_button.visible and game.skipper.visible)
		game.camera_button.pressed.emit()
		assert(game.boat_cab_view and not game.skipper.visible and game.camera.fov == 70.0)
		var saved_weather: Vector2 = game.weather.intensity
		game.weather.intensity = Vector2.RIGHT
		game.vehicle_audio.update(game, .3)
		game._update_weather_audio(2.0, false, false)
		assert(is_equal_approx(game.vehicle_audio.street_loss_db, 8.0 if police else 0.0))
		assert((is_instance_valid(game.weather.roof_audio) and game.weather.roof_audio.playing) == police)
		if police:
			game.idle_camera_active = true
			game.vehicle_audio.update(game, .3)
			game._update_weather_audio(2.0, false, false)
			assert(is_zero_approx(game.vehicle_audio.street_loss_db) and not game.weather.roof_audio.playing)
			game.idle_camera_active = false
		var ear: Vector3 = game.listener.global_position
		var heading: Vector3 = -game.camera.global_basis.z
		assert(heading.dot(-game.launch.global_basis.z) > .98)
		game._look_around(Vector2(50, 0))
		game._update_camera(0.0, true)
		assert((-game.camera.global_basis.z).dot(heading) < .99)
		assert(game.listener.global_position.is_equal_approx(ear))
		assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
		game.camera_button.pressed.emit()
		assert(not game.boat_cab_view and game.skipper.visible and game.camera.fov == 58.0)
		game._update_weather_audio(2.0, false, false)
		assert(is_equal_approx(game.weather.rain_audio.volume_db, game.weather.RAIN_OUTDOOR_DB))
		game.weather.intensity = saved_weather
		if police:
			var model_bounds: AABB = game._model_bounds(game.police_boat, game.launch)
			for angle in [0.0, PI * .25, PI * .5, PI]:
				var boat_pose := Transform3D(Basis(Vector3.UP, angle), game.launch.position)
				var bounds := boat_pose * model_bounds
				var projection := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
				var footprint: Rect2 = game._launch_footprint(game.launch.position, angle)
				assert(footprint.grow(.001).encloses(projection))
		game.wake_slap.stop()
		game._sound_incoming_wake(Vector3.ZERO)
		game._sound_incoming_wake(Vector3(.12, .05, 0))
		assert(game.wake_slap.playing and game.launch.to_local(game.wake_slap.global_position).x > .9)
		game.wake_slap.stop()
		game._sound_incoming_wake(Vector3(.08, .04, 0))
		assert(not game.wake_slap.playing)
		game._sound_incoming_wake(Vector3.ZERO)
		game._sound_incoming_wake(Vector3(-.12, .05, 0))
		assert(game.wake_slap.playing and game.launch.to_local(game.wake_slap.global_position).x < -.9)
		game.wake_slap.stop()
		var original: Vector3 = game.launch.position
		game.launch.position = Vector3(58.5, -.94, 88)
		for approach in [2.0, -1.5]:
			var half_length: float = game.POLICE_BOAT_HALF_LENGTH if police else 2.7
			var z := 88.0 - signf(approach) * (half_length + .505)
			game.bridge_pier_footprints.append(Rect2(58, z - .5, 1, 1))
			game.launch_speed = approach
			game._drive_launch(1.0 / 60)
			assert(game.launch_speed == 0 and game.hull_contact.playing)
			assert(game.launch.to_local(game.hull_contact.global_position).z * approach < 0)
			game.hull_contact.stop()
			game.launch_speed = .55 * signf(approach)
			game._drive_launch(1.0 / 60)
			assert(game.launch_speed == 0 and not game.hull_contact.playing)
			game.bridge_pier_footprints.pop_back()
		game.launch.position = original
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
		game.wave_time = 0.0
		game.launch.position = Vector3(58.5, -.94, 88)
		game.launch_speed = 0.0
		game.mouse_gas = true
		for frame in 120:
			game._drive_launch(1.0 / 60.0)
			game._update_moorings(1.0 / 60.0)
		assert(game.launch_speed > 2.0 and wakes.courses.has(Vector2.UP))
		game.mouse_gas = false
		game.mouse_brake = true
		for frame in 120:
			game._drive_launch(1.0 / 60.0)
			game._update_moorings(1.0 / 60.0)
		game.mouse_brake = false
		assert(game.launch_speed < -1.0)
		assert(wakes.courses.has(Vector2.UP) and wakes.courses.has(Vector2.DOWN),
			"Reversing should leave the old crests in their original direction")
		assert(game.water_finish.get_shader_parameter("wake_courses") == wakes.courses)
		# A crest can replace one that expired without changing the packet count.
		var count: int = wakes.packets.size()
		wakes.courses[0] = Vector2.RIGHT
		assert(game.rendered_wake_courses[0] != Vector2.RIGHT)
		game._update_moorings(0.0)
		assert(game.water_finish.get_shader_parameter("wake_packet_count") == count)
		assert(game.water_finish.get_shader_parameter("wake_courses") == wakes.courses)
	wakes.clear()
	var parked: Node3D = game.parked_launch
	var parked_rest := parked.position
	wakes.packets = PackedVector4Array([Vector4(parked_rest.x - 6, parked_rest.z, 1.9, -.29)])
	game._update_moorings(0.0)
	assert(parked.position.y > parked_rest.y + .025)
	assert(Vector2(parked.position.x, parked.position.z) == Vector2(parked_rest.x, parked_rest.z))
	assert(game.launch_mooring_lines[0].visible)
	var cleats := game.get_node("Motorboat landing cleats") as MultiMeshInstance3D
	assert(cleats.multimesh.instance_count == 2 and game.launch_mooring_lines.size() == 2)
	var casting := cleats.multimesh.mesh
	var aboard := parked.get_node("Cleat group/Launch cleats") as MultiMeshInstance3D
	# Independently check against the bow casting and the starboard gunwale in boat space.
	assert(game.launch_line_starts[0].distance_to(Vector3(.1133, .541, -1.6781)) < .002)
	assert(game.launch_line_starts[1].distance_to(Vector3(.9792, .5614, 1.8218)) < .002)
	assert(aboard.multimesh.mesh == casting and aboard.multimesh.instance_count == 3)
	var hull := parked.find_child("Open V hull", true, false) as MeshInstance3D
	var hull_faces := hull.mesh.get_faces()
	var to_hull := hull.global_transform.affine_inverse() * parked.global_transform
	for side in [1, -1]:
		var pose: Transform3D = game._stern_cleat_pose(side)
		if DisplayServer.get_name() != "headless":
			assert(pose.is_equal_approx(aboard.multimesh.get_instance_transform(1 if side == 1 else 2)))
		for x in [-.075, .075]:
			for z in [-.027, .027]:
				var sample: Vector3 = to_hull * (pose * Vector3(x, 0, z))
				var seated := false
				for j in range(0, hull_faces.size(), 3):
					if Geometry3D.segment_intersects_triangle(sample + Vector3.UP * .001, sample - Vector3.UP * .001,
							hull_faces[j], hull_faces[j + 1], hull_faces[j + 2]) != null:
						seated = true
						break
				assert(seated)
	assert(game.launch_eyes.get_parent() == parked)
	assert(aboard.get_node(aboard.visibility_parent).multimesh.mesh.get_faces().size() == 36 * 3)
	for eyes: MultiMeshInstance3D in [game.launch_eyes, game.landing_eyes]:
		assert(eyes.visible and eyes.multimesh.instance_count == 2)
		var vertices: PackedVector3Array = eyes.multimesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var polygon := PackedVector2Array()
		for ring in range(0, vertices.size(), 9):
			var center := (vertices[ring] + vertices[ring + 4]) * .5
			polygon.append(Vector2(center.x, center.z))
		assert(polygon[0].is_equal_approx(polygon[-1]))
		for x in [-.049, .049]:
			assert(Geometry2D.is_point_in_polygon(Vector2(x, 0), polygon))
	for index in 2:
		var fitting: Transform3D = game._landing_cleat_pose(game.LAUNCH_CLEATS[index])
		# The dummy renderer returns identity for all instance transforms.
		if RenderingServer.get_rendering_device() != null or DisplayServer.get_name() != "headless":
			assert(fitting.is_equal_approx(cleats.global_transform * cleats.multimesh.get_instance_transform(index)))
		var extent := fitting * casting.get_aabb()
		assert(absf(extent.position.y) < .001 and extent.size.z > .34)
		var rope_node: MeshInstance3D = game.launch_mooring_lines[index]
		assert(rope_node.to_global(Vector3.DOWN * .5).distance_to(parked.to_global(game.launch_line_starts[index])) < .001)
		var end := rope_node.to_global(Vector3.UP * .5)
		assert(end.distance_to(game.launch_line_ends[index]) < .001)
		assert(end.x < game.LAUNCH_PIER.position.x and end.y > game.LAUNCH_LINE_RADIUS)
		if DisplayServer.get_name() != "headless":
			var deck: Transform3D = game.launch_eyes.multimesh.get_instance_transform(index)
			var shore: Transform3D = game.landing_eyes.multimesh.get_instance_transform(index)
			assert(deck.is_equal_approx(game._launch_eye_pose(aboard.multimesh.get_instance_transform(index), false)))
			assert(shore.is_equal_approx(game._launch_eye_pose(fitting, index == 0)))
			assert(game._launch_eye_tip(deck).distance_to(game.launch_line_starts[index]) < .001)
			assert(game._launch_eye_tip(shore).distance_to(end) < .001)
	# Drive each playable boat past the passenger ship at the same clock instant.
	var moored: Node3D = game.south_moored_vessels[1].boat
	var quay_eyes := game.find_children("Mooring rope eye", "MeshInstance3D", true, false) as Array[Node]
	assert(quay_eyes.size() == 4)
	var matched := {}
	var line_count := 0
	for eye: MeshInstance3D in quay_eyes:
		assert(eye.mesh == game.quay_eye_mesh and eye.get_parent().mesh == game.quay_bollard_mesh)
		# The loop must enclose the neck on the back and both sides, below the head.
		var loop := TriangleMesh.new()
		assert(loop.create_from_faces(eye.mesh.get_faces()))
		for radial in [Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
			var inner := loop.intersect_ray(Vector3.ZERO, radial)
			assert(not inner.is_empty())
			var radius: float = inner.position.length()
			assert(radius > .077 and radius < .088, "The loaded eye must clear the iron and stay close to it")
		var extents := eye.mesh.get_aabb()
		var nose := loop.intersect_ray(Vector3.RIGHT, Vector3.LEFT)
		assert(not nose.is_empty() and absf(nose.position.x - .287) < .001)
		assert(eye.position.y + extents.end.y < .218 and eye.position.y + extents.position.y > .116)
		assert(eye.material_override.get_shader_parameter("use_laid_out_braid"))
	for berth: Dictionary in game.south_moored_vessels:
		for rope: Dictionary in berth.lines:
			var line: MeshInstance3D = rope.node
			line_count += 1
			assert(line.mesh is ArrayMesh)
			var profile := line.mesh.get_aabb().size
			assert(profile.x > .085 and is_equal_approx(profile.y, float(rope.length)))
			var shore: Vector3 = rope.shore
			for eye: MeshInstance3D in quay_eyes:
				var tip := eye.to_global(Vector3.RIGHT * .255)
				if tip.distance_to(shore) < .0001:
					assert(not matched.has(eye))
					matched[eye] = true
					var end := line.to_global(Vector3.UP * profile.y * .5)
					assert(eye.to_local(end).distance_to(Vector3.RIGHT * .255) < .020)
					assert(eye.to_local(line.global_position).x > .255)
					break
	assert(line_count == 4 and matched.size() == 4, "Each line must meet its own splice facing the vessel")
	for police in [false, true]:
		game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
		game._select_police_boat(police)
		game.wave_time = 0.0
		wakes.clear()
		game.launch_speed = 0.0
		game.launch.position = Vector3(58.5,-.94,98)
		game._update_moorings(0.0)
		assert(game.launch_eyes.visible == police and game.landing_eyes.visible == police)
		for line in game.launch_mooring_lines:
			assert(line.visible == police)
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
		# The boat must pass the berth before either trailing crest can reach it.
		for frame in 7 * 60:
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

	# Compare the same clock instant, so wind-driven idle motion cannot pass this check.
	game.wave_time = 19.0
	game.ferry_delay = 0.0
	game._select_police_boat(false)
	game.boating = false
	game.launch_speed = 0.0
	game.launch.position = game.LAUNCH_BERTH
	wakes.clear()
	game._update_moorings(.01)
	assert(game.launch_eyes.get_parent() == game.launch)
	assert(game.launch_eyes.visible and game.landing_eyes.visible)
	for line in game.launch_mooring_lines:
		assert(line.visible)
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
	for floater: Node3D in floaters:
		var baseline_up := floater.basis.y
		var point := floater.position
		var strength := .29 if floater == game.launch else -.29
		for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			var center_at := Vector2(point.x, point.z) - axis * 5.0
			wakes.packets = PackedVector4Array([Vector4(center_at.x, center_at.y, 1.9, strength)])
			var wave: Vector3 = wakes.surface(point)
			game._update_moorings(0.0)
			var tilt := floater.basis.y - baseline_up
			assert(tilt.dot(Vector3(wave.x, 0, wave.z)) < -.001,
				"%s must tilt toward the higher side of the water on axis %s" % [floater.name, axis])
			wakes.clear()
			game._update_moorings(0.0)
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

	# Keep Lotten docked while a launch wave reaches either side.
	var saved_ear: Vector3 = game.listener.global_position
	game.wave_time = 0.0
	game._update_moorings(0.0)
	var dock: Vector3 = game.ferry.position
	# Put the listener just beyond the engine radius until the passing crest
	# lifts the ferry. Use a fixed clock to isolate the wake from normal heave.
	game.listener.global_position = dock + Vector3.UP * (game.ferry_engine.max_distance + .01)
	game._update_moorings(0.0)
	assert(not game.ferry_engine.playing)
	wakes.packets = PackedVector4Array([Vector4(dock.x - 5.55, dock.z, 1.9, -.29)])
	game._update_moorings(0.0)
	assert(game.ferry.position.y > dock.y + .01 and game.ferry_engine.playing)
	assert(game.water_finish.get_shader_parameter("ferry_center") == game.ferry.position)
	wakes.clear()
	game._update_moorings(0.0)
	assert(game.ferry.position == dock and not game.ferry_engine.playing)
	for distance in [80.0, 2.0]:
		game.listener.global_position = dock + Vector3.UP * distance
		for side in [-1, 1]:
			wakes.clear()
			game._update_moorings(.01)
			wakes.packets = PackedVector4Array([Vector4(dock.x - side * 5.55, dock.z, 1.9, -.29)])
			game._update_moorings(.01)
			assert(game.ferry_slap.playing == (distance == 2.0))
			assert(game.ferry_slap.position.x * side > 0)
			game.ferry_slap.stop()
			game._update_moorings(.01)
			assert(not game.ferry_slap.playing)
	wakes.clear()
	game._update_moorings(.01)
	wakes.packets = PackedVector4Array([Vector4(dock.x - 5.55, dock.z, 1.9, .29)])
	game._update_moorings(.01)
	assert(not game.ferry_slap.playing)
	game.listener.global_position = saved_ear
	# Let the ferry emit its own wakes on both legs with the motorboat alongside.
	game.boating = true
	var ferry_probe := Vector2(79.0, -42.0)
	for departure in [0.0, 29.0]:
		game.wave_time = departure
		game.ferry_delay = 0.0
		game.launch.position = Vector3(ferry_probe.x, -.94, ferry_probe.y)
		wakes.clear()
		game.wake_slap.stop()
		var first_slap := -1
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
			if first_slap < 0 and game.wake_slap.playing:
				first_slap = frame
				assert(heave >= .018 and first_arrival >= 0)
			peak_heave = maxf(peak_heave, heave)
			assert(Vector2(game.launch.position.x, game.launch.position.z) == ferry_probe)
		assert(first_slap >= 0 and first_slap >= first_arrival)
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
	game.free_drive = true
	game.police_patrol_stage = 0
	game.active_gamepad = -1
	OS.unset_environment("SteamDeck")
	var original_locale := TranslationServer.get_locale()
	if game.paused:
		game._toggle_pause()
	var steering_message := "Hold left to speed up or right to slow down and reverse. Move the mouse sideways to steer, or use {left}/{right} or the arrow keys."
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		var translated := TranslationServer.translate(steering_message)
		assert(locale == "en" or translated != steering_message, "Untranslated boat steering help for " + locale)
		assert(translated.contains("{left}") and translated.contains("{right}"), "Missing steering keys for " + locale)
		for police in [false, true]:
			game._select_police_boat(police)
			for numbered in [false, true]:
				game.number_movement = numbered
				game._toggle_pause()
				var keys := {"left": "4", "right": "6"} if numbered else {"left": "A", "right": "D"}
				var expected := translated.format(keys)
				var subtitle: String = game.subtitle_label.text
				assert(subtitle == expected and not subtitle.contains("{"),
					"The boat pause overlay did not show the selected steering keys for %s: %s" % [locale, subtitle])
				if locale == "sv" and police and numbered and "--capture-steering" in OS.get_cmdline_user_args():
					await RenderingServer.frame_post_draw
					assert(root.get_texture().get_image().save_jpg("res://.cache/boat-pause-steering.jpg", .92) == OK)
				game._toggle_pause()
				var hint: String = game.driving_hints.text
				assert(hint.contains(expected) and not hint.contains("{"),
					"The boat driving hints must show the selected steering keys for " + locale)
	TranslationServer.set_locale(original_locale)
	game.number_movement = false
	var before_pause: float = game.wave_time
	var packets_before_pause: PackedVector4Array = wakes.packets.duplicate()
	var ferry_before_pause: Transform3D = game.ferry.transform
	var launch_before_pause: Transform3D = game.launch.transform
	assert(is_equal_approx(game.water_finish.get_shader_parameter("water_clock"), before_pause))
	game._toggle_pause()
	game._process(2.0)
	assert(game.wave_time == before_pause and wakes.packets == packets_before_pause)
	assert(game.ferry.transform.is_equal_approx(ferry_before_pause) and game.launch.transform.is_equal_approx(launch_before_pause))
	assert(is_equal_approx(game.water_finish.get_shader_parameter("water_clock"), before_pause))
	if game.launch_foam != null:
		assert(not game.launch_foam.can_process() and not game.ferry_foam.can_process())
	game._toggle_pause()
	game._process(.05)
	assert(is_equal_approx(game.wave_time, before_pause + .05))
	assert(is_equal_approx(game.water_finish.get_shader_parameter("water_clock"), game.wave_time))
	if game.launch_foam != null:
		assert(game.launch_foam.can_process() and game.ferry_foam.can_process())
	print("Boat wakes scale with speed, travel after the boat stops, and lift ferries, moored boats and buoys.")
	game._finish_quit(false)

func check_surface_bounds() -> void:
	var waves := preload("res://scripts/boat_wakes.gd").new()
	assert(not waves.surface_bounds().has_area())
	var hits := 0
	var skipped := 0
	for course: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.LEFT, Vector2(.3, .4), Vector2(-.8, .6)]:
		for age: float in [0.0, .7, 3.2, 7.99]:
			waves.packets = PackedVector4Array([Vector4(68, 72, age, -.29)])
			waves.courses = PackedVector2Array([course])
			var bounds := waves.surface_bounds()
			for x in range(-65, 66):
				for z in range(-65, 66):
					var point := Vector3(68 + x, 0, 72 + z)
					var expected := waves.surface(point)
					assert(waves.bounded_surface(point, bounds) == expected)
					hits += int(expected != Vector3.ZERO)
					skipped += int(not bounds.has_point(Vector2(point.x, point.z)))
	assert(hits > 0 and skipped > 0)
	print("Wake bounds matched 343220 surface samples, nonzero ", hits, ", skipped ", skipped)

func check_stern_limits() -> void:
	var waves := preload("res://scripts/boat_wakes.gd").new()
	var origin := Vector2(68, -54)
	for course: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		waves.packets = PackedVector4Array([Vector4(origin.x, origin.y, 7.99, .24)])
		waves.courses = PackedVector2Array([course])
		var bounds := waves.surface_bounds()
		assert(not bounds.has_point(origin + course * .1))
		assert(bounds.has_point(origin - course * 23.5))
	# Both wings remain inside the combined bounds after a turn. Include
	# non-unit courses and sample just inside the shader's outer cutoff.
	waves.clear()
	var points: Array[Vector3] = []
	for i in 12:
		var age := .7 * i
		var course := Vector2.RIGHT.rotated(.57 * i) * (.5 if i % 2 else 1.0)
		var side := course.orthogonal()
		var stern := origin + Vector2(i, -i)
		waves.packets.append(Vector4(stern.x, stern.y, age, .24))
		waves.courses.append(course)
		var aft := (2.0 + 2.7 * age) * .99
		var edge := .355 * aft + 1.2 * age + 4.99 * (.20 + age * .065)
		var single := preload("res://scripts/boat_wakes.gd").new()
		single.packets.append(waves.packets[i])
		single.courses.append(course)
		for sign_value: float in [-1.0, 1.0]:
			var p := stern + (side * (edge * sign_value) - course * aft) / course.length_squared()
			var point := Vector3(p.x, 0, p.y)
			assert(single.surface(point) != Vector3.ZERO)
			assert(single.surface_bounds().has_point(p))
			points.append(point)
	var combined := waves.surface_bounds()
	for point in points:
		assert(waves.bounded_surface(point, combined) == waves.surface(point))
