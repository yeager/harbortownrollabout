extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.SYBERTRAK)
	game._start_game()
	game.set_process(false)
	var tractor_found := false
	for entry: Dictionary in game.traffic_data:
		if not entry.get("tractor", false):
			continue
		tractor_found = true
		check_tractor_rings(game, entry)
		for prefix: String in ["Gauge graduations", "Bed rib", "Antenna mast ", "Scuttle ventilation slot"]:
			var details: Array = entry.model.find_children(prefix + "*", "MeshInstance3D", true, false)
			assert(not details.is_empty())
			var limit := 75.0 if prefix == "Scuttle ventilation slot" else 35.0
			for detail: MeshInstance3D in details:
				assert(detail.visibility_range_end == limit and detail.visibility_range_end_margin == 5.0)
		var grille := entry.model.find_child("Recessed grille vane*", true, false) as MeshInstance3D
		assert(grille.visibility_range_end == 0.0)
	assert(tractor_found)
	var cruiser_found := false
	for entry: Dictionary in game.traffic_data:
		if entry.model.scene_file_path != game.VEHICLE_SCENES_ALL[game.CLASSIC_CRUISER]:
			continue
		cruiser_found = true
		for pattern in ["Printed speedometer scale", "Upholstery pleat*"]:
			var trim: Array = entry.model.find_children(pattern, "MeshInstance3D", true, false)
			assert(trim.size() == (1 if pattern == "Printed speedometer scale" else 24))
			for part: MeshInstance3D in trim:
				assert(part.visibility_range_end == 35.0 and part.visibility_range_end_margin == 5.0)
		for pattern in ["Bench seat backrest*", "Ruby tail lens*", "Alloy wheel*"]:
			var part := entry.model.find_child(pattern, true, false) as MeshInstance3D
			assert(part and part.visibility_range_end == 0.0)
	assert(cruiser_found)
	# A stopped commuter may return on the next camera change with no
	# subsequent travel to refresh the rider or cranks.
	var cyclists := 0
	for entry: Dictionary in game.traffic_data:
		if not entry.get("pedals"):
			continue
		cyclists += 1
		var pedal = entry.pedals
		var trim_count := 0
		for part: MeshInstance3D in entry.model.find_children("*", "MeshInstance3D", true, false):
			if part.visibility_range_end == 25.0:
				assert(part.visibility_range_end_margin == 3.0)
				assert(not pedal.rider.is_ancestor_of(part))
				assert(not part.name.begins_with("Bicycle") and not part.name.begins_with("Textured handlebar"))
				trim_count += 1
		assert(trim_count == 33)
		var target: Vector3 = entry.model.global_position
		var tread: Node3D = pedal.legs[0].pedal
		var start := tread.position
		var previous: float = pedal.angle
		game.camera.look_at_from_position(target + Vector3(0,0,500),target)
		game.camera.far = 130
		game._update_traffic_render_distance()
		assert(not entry.model.visible and pedal.culled)
		pedal.advance(.61)
		pedal.advance(-.42)
		assert(tread.position == start)
		assert(is_equal_approx(pedal.angle, fposmod(previous + .19 * TAU / pedal.METRES_PER_TURN, TAU)))
		game.camera.look_at_from_position(target + Vector3(0,0,5),target)
		game._update_traffic_render_distance()
		assert(entry.model.visible and not pedal.culled)
		var resumed := tread.position
		assert(resumed.distance_to(start) > .01)
		var ankle: Vector3 = pedal._point(pedal.legs[0].shoe)
		assert(ankle.distance_to(resumed + Vector3(0,.14,-.095)) < .001)
		pedal.advance(-.19)
		assert(tread.position.distance_to(start) < .0001)
	assert(cyclists >= 2)
	var item: Dictionary = game.traffic_data[0]
	var model: Node3D = item.model
	var actor: Node3D = item.actor
	game.time_mode = 1
	game._update_daylight(0)
	var dipped := model.get_node("Traffic headlights/Dipped beam") as SpotLight3D
	var relative := model.global_transform.affine_inverse() * dipped.global_transform
	var original_pose := actor.transform
	actor.rotation.y = -PI * .5
	actor.position = Vector3(58, game._surface_height(58,2.35), 2.35)
	game._align_model_to_bridge(actor, model, item.length * 1.25, item.wheels)
	assert(model.has_meta("level_basis"))
	assert((model.global_transform.affine_inverse() * dipped.global_transform).is_equal_approx(relative))
	actor.position = Vector3.ZERO
	game._align_model_to_bridge(actor, model, item.length * 1.25, item.wheels)
	assert(not model.has_meta("level_basis"))
	actor.transform = original_pose
	game.city_sun.shadow_enabled = false
	game.camera.global_transform = Transform3D.IDENTITY
	game.camera.far = 130
	game.camera.fov = 110
	# Compare the inline main view with the shared mirror test across both
	# hysteresis thresholds, including the near and far clipping planes.
	var planes: Array[Plane] = game.camera.get_frustum()
	for plane in planes:
		for was_visible in [true, false]:
			for offset in [-.05, .05]:
				actor.global_position = Vector3(0, 0, -50 if was_visible else 200)
				game._update_traffic_render_distance()
				assert(model.visible == was_visible)
				var limit: float = item.render_radius + (45.0 if was_visible else 35.0)
				var point: Vector3 = plane.project(Vector3(0, 0, -50)) + plane.normal * (limit + offset)
				actor.global_position = point
				game._update_traffic_render_distance()
				assert(model.visible == game._traffic_in_view(planes, actor.global_position, limit))
	actor.global_position = Vector3(0, 0, 110)
	game._update_traffic_render_distance()
	assert(not model.visible and actor.visible)
	assert(dipped.visible and not dipped.is_visible_in_tree())
	var corner := Vector3(114, 110, -125)
	assert(game.camera.is_position_in_frustum(corner))
	actor.global_position = corner
	game._update_traffic_render_distance()
	assert(model.visible)
	actor.global_position = Vector3(0, 0, 76)
	game._update_traffic_render_distance()
	assert(not model.visible)
	game._toggle_camera_view()
	assert(game.cockpit_view and game.reverse_feed)
	game.camera.global_position = game.ambulance.global_position + Vector3(0, 0, -200)
	actor.global_position = game.ambulance.to_global(Vector3(0, 0, 10))
	game._update_traffic_render_distance()
	assert(not model.visible)
	game.speed = -1.0
	game._refresh_status()
	game._update_traffic_render_distance()
	assert(game.reverse_monitor.visible and model.visible)
	assert(dipped.is_visible_in_tree())
	# Keep the dashboard mounted but freeze its feed outside the main view.
	game._sync_reverse_rendering(false)
	game._update_traffic_render_distance()
	assert(not dipped.is_visible_in_tree())
	if model.visible or not actor.visible or not game.reverse_monitor.visible:
		printerr("Frozen dashboard kept rear-only traffic rendering or hid the actor")
		game._finish_quit(false, 1)
		return
	game._refresh_status()
	game._update_traffic_render_distance()
	assert(model.visible and actor.visible)
	game.speed = 0.0
	game._refresh_status()
	game._update_traffic_render_distance()
	assert(not game.reverse_monitor.visible and not model.visible)
	game._request_quit()
	game._cancel_quit()
	assert(game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	game.camera.global_transform = Transform3D.IDENTITY
	actor.global_position = Vector3(0, 0, -20)
	game._update_traffic_render_distance()
	assert(model.visible)
	model.hide()
	actor.global_position = Vector3(0, 0, -20)
	game._update_traffic_render_distance()
	assert(not model.visible)
	model.show()
	actor.global_position = game.ambulance.to_global(Vector3(0, 0, 10))
	game.speed = -1.0
	game._refresh_status()
	var rendered := DisplayServer.get_name() != "headless"
	var held: Image
	var rear_pose: Transform3D = game.reverse_camera.global_transform
	if rendered:
		await RenderingServer.frame_post_draw
		held = game.reverse_feed.get_texture().get_image()
		assert(held.get_size() == Vector2i(320,108))
	game._request_quit()
	if not paused or not game.reverse_monitor.visible or game.reverse_feed.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		printerr("Quit dialog must freeze the displayed reverse feed")
		quit(1)
		return
	if rendered:
		game.reverse_camera.look_at(game.reverse_camera.global_position + Vector3.UP, Vector3.FORWARD)
		await RenderingServer.frame_post_draw
		assert(game.reverse_feed.get_texture().get_image().get_data() == held.get_data())
	game._cancel_quit()
	assert(not paused and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
	if rendered:
		await RenderingServer.frame_post_draw
		var resumed: Image = game.reverse_feed.get_texture().get_image()
		assert(resumed.get_data() != held.get_data())
		held.save_png("user://reverse-held.png")
		resumed.save_png("user://reverse-resumed.png")
		game.reverse_camera.global_transform = rear_pose
	game._toggle_pause()
	assert(not game.reverse_monitor.visible and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	game._toggle_pause()
	assert(game.reverse_monitor.visible and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
	# Turn away from the dashboard, then look back while still reversing.
	game.camera.fov = 58
	game.cockpit_look = Vector2(1.4, .52)
	game._update_camera(0, true)
	game._refresh_status()
	if game.reverse_feed.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		printerr("Dashboard camera still rendering outside the driver's view")
		game._finish_quit(false, 1)
		return
	assert(game.reverse_monitor.visible)
	var frozen: Image
	if rendered:
		frozen = game.reverse_feed.get_texture().get_image()
		game.reverse_camera.global_transform = rear_pose
		for i in 3:
			await RenderingServer.frame_post_draw
		assert(game.reverse_feed.get_texture().get_image().get_data() == frozen.get_data())
		root.get_texture().get_image().save_png("user://reverse-away.png")
	game._request_quit()
	game._cancel_quit()
	assert(game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	game.cockpit_look = Vector2.ZERO
	game._update_camera(0, true)
	game._refresh_status()
	assert(game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
	if rendered:
		await RenderingServer.frame_post_draw
		assert(game.reverse_camera.global_transform.is_equal_approx(rear_pose))
		assert(game.reverse_feed.get_texture().get_image().get_data() != frozen.get_data())
		game.reverse_feed.get_texture().get_image().save_png("user://reverse-live.png")
		root.get_texture().get_image().save_png("user://reverse-back.png")
		check_rear_occlusion(game)
		print("Reverse camera draw calls ", game.reverse_feed.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	game.speed = 0.0
	game._refresh_status()
	assert(not game.reverse_monitor.visible and game.reverse_feed.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	await check_pickup_layout(game)
	print("Traffic camera range passed")
	game._finish_quit(false)

func check_tractor_rings(game, entry: Dictionary) -> void:
	var source := preload("res://vehicles/a_traktor.glb").instantiate() as Node3D
	entry.actor.add_child(source)
	source.transform = entry.model.transform
	var wheels: Array[Node3D] = game._rig_wheels(source)
	assert(wheels.size() == 4 and entry.wheels.size() == 4)
	for i in wheels.size():
		var wheel: Node3D = entry.wheels[i]
		for prefix in ["Wheel bolt recess", "Wheel lug nut"]:
			var parts := wheels[i].find_children(prefix + "*", "MeshInstance3D", false, false)
			assert(parts.size() == 5 and wheel.find_children(prefix + "*", "MeshInstance3D", false, false).is_empty())
			var ring := wheel.get_node(prefix + " circle") as MultiMeshInstance3D
			assert(ring.visibility_range_end == 35.0 and ring.visibility_range_end_margin == 5.0)
			assert(ring.transform == Transform3D.IDENTITY and ring.multimesh.instance_count == 5)
			var geometry := ring.multimesh.mesh.surface_get_arrays(0)
			for j in parts.size():
				var part: MeshInstance3D = parts[j]
				assert(part.mesh.surface_get_arrays(0) == geometry)
				assert(part.get_active_material(0) == ring.material_override)
				# The dummy renderer returns identity for every MultiMesh transform.
				if DisplayServer.get_name() != "headless":
					assert(part.transform.is_equal_approx(ring.multimesh.get_instance_transform(j)))
	source.free()

func check_rear_occlusion(game) -> void:
	var quality = game.graphics_quality
	var saved: int = quality.values.get("building_occlusion", quality.DEFAULT)
	var parked: Vector3 = game.ambulance.global_position
	for choice in [1, 0, 1]:
		quality.select("building_occlusion", choice)
		game._apply_building_occlusion()
		assert(game.reverse_feed.use_occlusion_culling == game.building_occlusion_requested)
	var guard = game.solid_core_camera_guard
	if is_instance_valid(guard) and not guard.cores.is_empty():
		var core: Node3D = guard.cores[0]
		game.ambulance.global_position += core.global_position - game.reverse_camera.global_position
		game._refresh_status()
		assert(not game.reverse_feed.use_occlusion_culling)
		assert(root.use_occlusion_culling)
		game.ambulance.global_position = parked
		game._refresh_status()
		assert(game.reverse_feed.use_occlusion_culling)
	quality.select("building_occlusion", saved)
	game._apply_building_occlusion()

func check_pickup_layout(game) -> void:
	var monitor: Sprite3D = game.reverse_monitor
	var actions: Array[Button] = [game.flash_button, game.horn_button, game.seat_button]
	for window in [Vector2i(960, 600), Vector2i(1280, 720), Vector2i(800, 600), Vector2i(1600, 720), Vector2i(1920, 600)]:
		root.size = window
		for large in [false, true]:
			game.large_text = large
			game._apply_reading_size()
			game._refresh_ui()
			game._update_camera(0, true)
			for i in 6:
				await process_frame
			var guide: Rect2 = game.driving_footer_margin.get_global_rect()
			var parked := actions.map(func(button: Button): return button.get_global_rect())
			game.speed = -1.0
			game._refresh_status()
			assert(monitor.visible)
			var screen := PackedVector2Array()
			for corner in [Vector2(-1,-1), Vector2(1,-1), Vector2(1,1), Vector2(-1,1)]:
				var point: Vector2 = corner * Vector2(game.reverse_feed.size) * monitor.pixel_size * .5
				screen.append(game.camera.unproject_position(monitor.to_global(Vector3(point.x, point.y, 0))))
			assert(game.keyboard_hint_grid.visible and guide == game.driving_footer_margin.get_global_rect())
			assert(guide.position.x >= 142 and root.get_visible_rect().encloses(guide))
			for point in screen:
				assert(guide.end.x + 8 <= point.x, "Key guide covers the reversing display")
			var previous := 0.0
			for i in actions.size():
				var rect := actions[i].get_global_rect()
				if game.song_card.visible:
					assert(not rect.intersects(game.song_card.get_global_rect()))
				assert(actions[i].visible and parked[i] == rect)
				assert(rect.position.y >= previous and root.get_visible_rect().encloses(rect))
				assert(rect.end.y <= root.get_visible_rect().size.y - game.driving_controls.PEDAL_OFFSET.y)
				assert(not rect.intersects(game.driving_footer_margin.get_global_rect()))
				var box := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
					rect.end, Vector2(rect.position.x, rect.end.y)])
				assert(Geometry2D.intersect_polygons(screen, box).is_empty())
				previous = rect.end.y
			game.speed = 0.0
			game._refresh_status()
	var cab_rect: Rect2 = game.flash_button.get_global_rect()
	game._toggle_camera_view()
	assert(not game.cockpit_view and not game.pickup_dashboard_layout)
	var exterior: Rect2 = game.flash_button.get_global_rect()
	assert(exterior != cab_rect)
	game._toggle_camera_view()
	assert(game.flash_button.get_global_rect() == cab_rect)
	game._toggle_camera_view()
	assert(game.flash_button.get_global_rect() == exterior)
	print("Pickup monitor clear at five sizes with normal and large text")
