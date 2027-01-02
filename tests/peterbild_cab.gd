extends SceneTree

func _initialize() -> void:
	create_timer(110).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for index in [game.PETERBILD]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		await game._start_game()
		game.set_process(false)
		for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
			var hitch := model.find_child("Trailer articulation", true, false)
			var banks := hitch.find_children("Trailer seam bank*", "MultiMeshInstance3D", false, false)
			assert(banks.size() == 2)
			for bank: MultiMeshInstance3D in banks:
				assert(bank.multimesh.instance_count == 29)
				assert(bank.multimesh in game._trailer_seams)
			for seam: MeshInstance3D in hitch.find_children("Pressed side seam*", "MeshInstance3D", false, false):
				assert(not seam.visible)
		var panel: MeshInstance3D
		if game.local_bodies.selected.get(index, "") == "sleeper":
			assert(game.local_bodies.shell and game.local_bodies.shell.is_visible_in_tree())
			panel = game.local_bodies.shell.find_child("Sleeper tractor", true, false) as MeshInstance3D
			assert(panel and panel.is_visible_in_tree() and panel.layers and panel.mesh.get_surface_count() == 3)
			assert(not game.vehicle_model.find_child("Driver cab", true, false).visible)
			assert(game.keyboard_hint_grid.is_visible_in_tree() and not game.driving_hints.visible)
			game.opening_driving_hint_seconds = .025
			game._process(.016)
			assert(game.keyboard_hint_grid.visible and game.opening_driving_hint_seconds < .025)
			game._process(.016)
			assert(not game.keyboard_hint_grid.visible and game.opening_driving_hint_seconds == 0.)
			check_exterior_uv(panel.mesh)
			check_sleeper_clearance(game, panel)
			check_sleeper_lamps(game)
			var bay: Node3D = game.parked_cars[index]
			assert(not bay.has_node("Parked exterior"))
			game._set_parked_pose(index, bay.transform)
			var idle := bay.get_node("Parked exterior").find_child("Sleeper tractor", true, false) as MeshInstance3D
			assert(idle and idle.mesh == panel.mesh)
			check_sleeper_dials(game, panel, idle)
			var transform: Transform3D = game.ambulance.global_transform.affine_inverse() * panel.global_transform
			assert(transform.is_equal_approx(bay.global_transform.affine_inverse() * idle.global_transform))
			var finish := idle.get_active_material(0) as ShaderMaterial
			assert(finish != game.local_bodies.finish and finish.get_shader_parameter("front_beam") == 0.0)
			print("PASS Sleeper first exit retains cab orientation and shares mesh")
		for alma in [false, true]:
			game._select_player_profile(alma, false)
			var cushion = game.vehicle_model.find_child("Peterbild seat cushion", true, false)
			var inverse = game.road_driver_mount.global_transform.affine_inverse()
			var seat_box: AABB = (inverse * cushion.global_transform) * cushion.get_aabb()
			var hip: Vector3 = game.road_driver.position + Vector3.UP * .66 * game.road_driver.scale.y
			assert(absf(hip.y - (seat_box.end.y - .008)) < .001)
			assert(absf(hip.x - seat_box.get_center().x) < .001)
			assert(hip.x < -.4, "Driver must sit on the left-hand driving side")
			var legs = game.road_driver.get_node("Peterbild Alma legs" if alma else "Peterbild Axel legs")
			assert(legs.is_visible_in_tree())
			var floor_anchor = game.vehicle_model.find_child("Peterbild footwell anchor", true, false)
			var floor_y: float = (inverse * floor_anchor.global_position).y
			for boot in legs.get_children():
				if not String(boot.name).ends_with("boot"): continue
				var bounds: AABB = (inverse * boot.global_transform) * boot.get_aabb()
				assert(absf(bounds.position.y - floor_y) < .012, "Boot/floor height mismatch")
				var hood = game.vehicle_model.find_child("Long hood", true, false)
				var hood_box: AABB = (inverse * hood.global_transform) * hood.get_aabb()
				assert(not hood_box.intersects(bounds), "Hood intrudes into the driver footwell")
			var roof = game.vehicle_model.find_child("Cab crowned roof", true, false)
			var roof_box: AABB = (inverse * roof.global_transform) * roof.get_aabb()
			var actor_top := -INF
			for part in game.road_driver.find_children("*", "MeshInstance3D", true, false):
				if part.is_visible_in_tree():
					var bounds: AABB = (inverse * part.global_transform) * part.get_aabb()
					actor_top = maxf(actor_top, bounds.end.y)
			assert(roof_box.position.y - actor_top > .10, "Insufficient headroom")
			var body = game.vehicle_model.find_child("Driver cab", true, false)
			assert(body.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			assert(game.vehicle_model.find_children("Sleeper side window*", "MeshInstance3D", true, false).size() == 2)
			for pattern in ["Two-piece windscreen*", "Cab window*", "Sleeper side window*"]:
				for pane in game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false):
					var finish = pane.get_active_material(0)
					print("CAB_GLASS ", pane.name, " mode=", finish.transparency, " alpha=", finish.albedo_color.a)
					assert(finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and finish.albedo_color.a < .5)
			assert(game.cabin_wheel != null)
			print("CAB_WHEEL ", game.road_driver_mount.to_local(game.cabin_wheel.global_position), " DRIVER ", game.road_driver.position)
			for arm in game.road_driver.get_meta("arms"):
				var hand = arm.get_node("Hand")
				var palm: Vector3 = hand.to_global(game.PALM_GRIP)
				var local: Vector3 = game.cabin_wheel.to_local(palm)
				assert(absf(local.length() - game.grip_radius) < .035, "Hand misses steering rim")
			if panel:
				check_sleeper_driver(game, panel)
				check_sleeper_view(game, panel)
			print("PASS Peterbild seating ", index, " Alma=", alma, " hip=", hip, " headroom=", roof_box.position.y-actor_top)
		var doors = game.vehicle_model.find_children("Peterbild pressed door*", "MeshInstance3D", true, false)
		assert(doors.size() == 2)
		var inverse = game.road_driver_mount.global_transform.affine_inverse()
		for door in doors:
			assert(door.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			var door_box: AABB = (inverse * door.global_transform) * door.get_aabb()
			for sill in game.vehicle_model.find_children("Cab rolled lower sill*", "MeshInstance3D", true, false):
				var sill_box: AABB = (inverse * sill.global_transform) * sill.get_aabb()
				assert(door_box.position.y - sill_box.end.y > .025, "Door overlaps the lower sill")
		print("PASS two opaque door panels and lower sill clearance")
		var rim = game.vehicle_model.find_child("Steering wheel rim", true, false)
		var upper := Vector3.ZERO
		var lower := Vector3.ZERO
		upper.y = -INF
		lower.y = INF
		for surface in rim.mesh.get_surface_count():
			var vertices: PackedVector3Array = rim.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for vertex in vertices:
				var point: Vector3 = game.road_driver_mount.to_local(rim.to_global(vertex))
				if point.y > upper.y: upper = point
				if point.y < lower.y: lower = point
		assert(upper.z < lower.z, "Upper steering rim must lean towards the windscreen")
	game._finish_quit(false)

func check_exterior_uv(mesh: Mesh) -> void:
	# Only the exterior samples the finish atlas. Dial UVs are generated in the shader.
	var surface := mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = surface[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
	assert(not uv.is_empty() and not indices.is_empty())
	for i in range(0, indices.size(), 3):
		var origin := uv[indices[i]]
		var edge := uv[indices[i + 1]] - origin
		assert(absf(edge.cross(uv[indices[i + 2]] - origin)) > 1e-12, "Collapsed cab UV at index %d" % i)
	print("Verified %d textured sleeper triangles." % (indices.size() / 3))


func check_sleeper_driver(game, panel: MeshInstance3D) -> void:
	var glass := panel.get_active_material(1) as StandardMaterial3D
	assert(glass and glass.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and glass.albedo_color.a < .5)
	var shell := TriangleMesh.new()
	assert(shell.create_from_faces(panel.mesh.get_faces()))
	var first: int = panel.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3
	var limit: int = first + panel.mesh.surface_get_arrays(1)[Mesh.ARRAY_INDEX].size() / 3
	var face := game.road_driver.get_node("Face") as Node3D
	var eye := panel.to_local(face.to_global(Vector3(0, .0139, -.1073)))
	for direction: Vector3 in [Vector3.FORWARD, Vector3.LEFT]:
		var hit := shell.intersect_ray(eye, direction)
		assert(not hit.is_empty() and hit.face_index >= first and hit.face_index < limit,
			"Eye ray misses the fitted glass at %s toward %s" % [eye, direction])
	var hair := game.road_driver.get_node("Hair") as MeshInstance3D
	var head := panel.global_transform.affine_inverse() * hair.global_transform * hair.get_aabb()
	var ceiling := shell.intersect_ray(head.get_center(), Vector3.UP)
	assert(not ceiling.is_empty() and ceiling.position.y > head.end.y + .10)
	var wheel: Node3D = game.cabin_wheel
	var rim := wheel.find_child("Steering wheel rim", true, false) as MeshInstance3D
	assert(rim and rim.is_visible_in_tree() and rim.layers and game.front_knuckles.size() == 2)
	var arms: Array = game.road_driver.get_meta("arms")
	assert(arms.size() == 2)
	for direction in [-1, 1]:
		var action := "ui_left" if direction < 0 else "ui_right"
		Input.action_press(action)
		for frame in 32:
			game._drive(1.0 / 60.0)
		Input.action_release(action)
		assert(is_equal_approx(game.steering, direction))
		for joint: Node3D in game.front_knuckles:
			assert(is_equal_approx(joint.rotation.y, -direction * deg_to_rad(33)))
		var turn: Basis = game.cabin_wheel_rest_basis.inverse() * wheel.basis
		assert(turn.is_equal_approx(Basis(game.cabin_wheel_axis, -direction * 1.2)))
		for i in 2:
			var grip := wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if i == 0 else 1))
			var hand := arms[i].get_node("Hand") as Node3D
			assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .005)
		for frame in 32:
			game._drive(1.0 / 60.0)
		assert(is_zero_approx(game.steering))


func check_sleeper_clearance(game, panel: MeshInstance3D) -> void:
	var hitch: Node3D = game.semitrailer.hitch
	var saved := hitch.rotation.y
	var pivot := panel.to_local(hitch.global_position)
	assert(pivot.distance_to(Vector3(0, 0, 2.93)) < .001)
	var cargo := hitch.find_child("Riveted cargo box", true, false) as MeshInstance3D
	assert(cargo and cargo.is_visible_in_tree() and cargo.layers)
	var vertices := PackedVector3Array()
	for surface in panel.mesh.get_surface_count():
		vertices.append_array(panel.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX])
	var parts := hitch.find_children("*", "MeshInstance3D", true, false)
	for angle in [-35, 0, 35]:
		game.semitrailer.reset(deg_to_rad(angle))
		assert(panel.to_local(hitch.global_position).distance_to(pivot) < .001)
		# A plane normal to the turn bisector must separate the actual cab
		# from the trailer, including the front edge rails and service plugs.
		var local := panel.global_transform.affine_inverse()
		var axis := (Vector3.BACK - (local * hitch.global_transform).basis.z).normalized()
		var rear := -INF
		for point in vertices:
			rear = maxf(rear, axis.dot(point))
		for part: MeshInstance3D in parts:
			if not part.visible or not part.layers:
				continue
			var pose := local * part.global_transform
			var box := part.get_aabb()
			for i in 8:
				assert(axis.dot(pose * box.get_endpoint(i)) > rear + .005,
					"Cab clearance at %d degrees fails for %s" % [angle, part.name])
	game.semitrailer.reset(saved)


func check_sleeper_dials(game, panel: MeshInstance3D, parked: MeshInstance3D) -> void:
	var fleet = game.local_bodies
	var dials := panel.get_surface_override_material(2) as ShaderMaterial
	assert(dials and dials == fleet.sleeper_dials)
	var idle := parked.get_surface_override_material(2) as ShaderMaterial
	assert(idle and idle != dials)
	var scales := dials.get_shader_parameter("scales") as Texture2D
	assert(scales and scales.get_size() == Vector2(768, 384))
	assert(idle.get_shader_parameter("scales") == scales)
	var actor = game.speedometer_actor
	var speed: float = game.measured_speed
	var load_before: float = game.road_engine_load
	game.speedometer_actor = game.ambulance
	for sample in [Vector3(0, 0, 0), Vector3(60, .25, .5), Vector3(-30, 0, .25), Vector3(140, 1, 1)]:
		game.measured_speed = sample.x / 3.6
		game.road_engine_load = sample.y
		fleet.update(game)
		assert(idle.get_shader_parameter("dial_turn") == Vector2.ZERO)
		var turn: Vector2 = dials.get_shader_parameter("dial_turn")
		assert(turn.is_equal_approx(Vector2(sample.y, sample.z) * deg_to_rad(248.)))
	game.speedometer_actor = actor
	game.measured_speed = speed
	game.road_engine_load = load_before
	fleet.update(game)
	print("PASS Sleeper load and road speed, reverse and parked isolation")


func check_sleeper_lamps(game) -> void:
	var fleet = game.local_bodies
	assert(game.headlights.size() == 2 and fleet.lens_finishes.size() == 2)
	for i in 2:
		var origin := Vector3([-.92, .944][i], 1.14, -3.4)
		assert(game.headlights[i].position.is_equal_approx(origin))
	var original: int = game.driven_turn_signals.visible_direction
	var high: bool = game.player_high_beams.visible
	for direction in [-1, 0, 1]:
		game.driven_turn_signals.visible_direction = direction
		game.player_high_beams.visible = direction != 0
		fleet.update(game)
		var beam: float = fleet.finish.get_shader_parameter("front_beam")
		assert(beam == (5.0 if direction else 3.0 * maxf(0.0, game.last_night)))
		var sides := []
		for lens in fleet.lens_finishes:
			sides.append(lens.get_shader_parameter("side"))
			var lamps: Vector4 = lens.get_shader_parameter("lamps")
			assert(lamps.z == direction and lamps == fleet.finish.get_shader_parameter("lamps"))
		assert(-1.0 in sides and 1.0 in sides)
	game.driven_turn_signals.visible_direction = original
	game.player_high_beams.visible = high
	fleet.update(game)
	print("PASS Sleeper beam origins, high beams and both trailer indicators")


func check_sleeper_view(game, panel: MeshInstance3D) -> void:
	game._toggle_camera_view()
	var camera: Camera3D = game.camera
	var face := game.road_driver.get_node("Face") as Node3D
	assert(game.cockpit_view and camera.global_position.distance_to(face.to_global(Vector3(0, .0139, -.1073))) < .005)
	var size := camera.get_viewport().get_visible_rect().size
	var horizon := camera.unproject_position(camera.global_position - game.ambulance.global_basis.z * 20.) / size
	assert(horizon.y > .25 and horizon.y < .5, "Leave room above the road for traffic signals")
	for x in [-.618, -.410]:
		var bottom := camera.unproject_position(panel.to_global(Vector3(x, 2.199, -1.1375))) / size
		assert(bottom.y < .98 and bottom.y > horizon.y, "Cropped instrument at %s" % bottom)
	game._toggle_camera_view()
