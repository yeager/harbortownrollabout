extends SceneTree
## Open the district from the menu, check both presets and return without starting a game.

func _initialize() -> void:
	run.call_deferred()

func capture(label: String) -> void:
	for i in 6:
		await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var path := OS.get_environment("XDG_DATA_HOME")
		if path.is_absolute_path():
			root.get_texture().get_image().save_png(path.path_join(label + ".png"))

func click_at(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.pressed = down
		root.push_input(click, true)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	var live_mask: int = game.camera.cull_mask
	assert(live_mask != 0)
	game.show_menu_city()
	assert(game.menu_city.visible and game.camera.cull_mask == 0)
	var settings: Window = game.get_node("GameSettings")
	game.find_child("SettingsButton", true, false).pressed.emit()
	assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	var tabs: TabContainer = settings.get_node("SettingsTabs")
	check_settings_backgrounds(game, tabs, live_mask)
	settings.hide()
	game.find_child("SettingsButton", true, false).pressed.emit()
	assert(game.menu_city.visible and game.camera.cull_mask == 0)
	tabs.current_tab = 0
	assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	settings.hide()
	await capture("menu")
	var original_mode = game.process_mode
	var disabled := root.disable_3d
	var button: Button
	for control in game.menu_footer.get_children():
		if control is Button and control.text == "Sickla Udde":
			button = control
	assert(button and button.is_visible_in_tree())
	# Closing the carrier first used to leave physics active with no walker.
	button.pressed.emit()
	await capture("carrier_first")
	var first = game.get_node("DistrictView").get_child(0).get_child(0).get_child(0)
	first.show_carrier()
	await physics_frame
	assert(not first.cart and not first.walker)
	assert(first.carrier_drive.drive(1,0,1.0/60))
	assert(first.carrier_drive.motor.playing)
	first._request_close()
	assert(not first.is_physics_processing() and not first.carrier_drive.motor.playing)
	await capture("carrier_closed")
	assert(not game.has_node("DistrictView") and game.ui.visible)
	for cycle in 2:
		if cycle == 0:
			button.pressed.emit()
		else:
			click_at(button.get_global_rect().get_center())
		await capture("district")
		assert(not game.ui.visible and not button.is_visible_in_tree())
		var layer = game.get_node("DistrictView")
		var model = layer.get_child(0).get_child(0).get_child(0)
		assert(model.get_world_3d() != game.get_world_3d())
		var blocks = model.get_node("District").find_children("Block *", "MeshInstance3D", true, false)
		assert(blocks.size() == 20)
		var simplified := 0
		for block: MeshInstance3D in blocks:
			match block.name:
				"Block silhouettes":
					assert(block.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
				"Block 43024387":
					assert(block.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
				_:
					assert(block.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
					simplified += 1
		assert(simplified == 18)
		assert(model.camera.position.y > 200)
		var event := InputEventKey.new()
		event.keycode = KEY_2
		event.pressed = true
		root.push_input(event)
		await capture("entrance")
		assert(model.camera.position.y < 5)
		event = InputEventKey.new()
		event.keycode = KEY_3
		event.pressed = true
		root.push_input(event)
		await capture("foot")
		assert(model.is_physics_processing() and is_equal_approx(model.camera.position.y, 1.6))
		var start: Vector3 = model.camera.position
		model._rotate_camera(Vector2(50, -20), false)
		model._zoom(.85)
		await physics_frame
		assert(model.camera.position.is_equal_approx(start))
		event = InputEventKey.new()
		event.keycode = KEY_4
		event.pressed = true
		root.push_input(event)
		await capture("cart")
		assert(model.cart.visible and model.cart.speed == 0)
		var throttle := InputEventKey.new()
		throttle.keycode = KEY_W
		throttle.pressed = true
		Input.parse_input_event(throttle)
		for frame in 8:
			await physics_frame
		throttle = InputEventKey.new()
		throttle.keycode = KEY_W
		Input.parse_input_event(throttle)
		assert(model.cart.speed > 0)
		assert(model.collector == null)
		event = InputEventKey.new()
		event.keycode = KEY_5
		event.pressed = true
		root.push_input(event)
		await capture("collection")
		var truck = model.collector
		assert(truck and truck.visible and not model.cart.visible)
		check_collection_meshes(truck)
		assert(not model.is_physics_processing())
		var wheels := 0
		for wheel in get_nodes_in_group("yard_wheels"):
			if truck.is_ancestor_of(wheel):
				wheels += 1
				assert(is_equal_approx(truck.to_local(wheel.global_position).y, .5))
		assert(wheels == 8)
		var intake := truck.get_node("Waste suction boom/Telescoping intake") as Node3D
		var socket := truck.get_node("Street coupling") as Node3D
		truck.dock()
		assert(is_equal_approx(truck.to_local(intake.global_position).y, 1.18))
		truck.stroke.custom_step(2.5)
		assert(intake.global_position.distance_to(socket.to_global(Vector3.UP*.1)) < .0001)
		model.show_overview()
		assert(not truck.visible)
		model.show_collection()
		assert(model.collector == truck and truck.visible)
		assert(model.carrier == null)
		event = InputEventKey.new()
		event.keycode = KEY_6
		event.pressed = true
		root.push_input(event)
		await capture("carrier")
		var rescue = model.carrier
		assert(rescue.visible and not truck.visible and model.is_physics_processing())
		rescue.turn.kill()
		for section in ["Tractor", "PassengerCabinPivot"]:
			var shell = rescue.get_node(section + "/Shell")
			assert(absf(shell.get_aabb().position.y-.010) < .001)
			var belt = rescue.get_node(section + "/Belts")
			var low := INF
			assert(belt.multimesh.instance_count == 96)
			# The dummy renderer returns identity for MultiMesh transforms.
			for j in belt.COUNT:
				var tread: Transform3D = belt.poses[j*belt.STEPS + belt.phases[0]]
				low = minf(low,(tread*belt.multimesh.mesh.get_aabb()).position.y)
			assert(absf(low) < .001)
			assert(shell.mesh.has_meta("fixed_vehicle_lods"))
			var panes := 0
			var mapped := 0
			for surface in shell.mesh.get_surface_count():
				var finish := shell.get_active_material(surface) as StandardMaterial3D
				if finish.albedo_color in [rescue.PAINT, rescue.STEEL, rescue.RUBBER]:
					assert(finish.uv1_triplanar and finish.normal_enabled and finish.normal_texture)
					assert(finish.roughness_texture)
					assert((finish.metallic_texture != null) == (finish.albedo_color == rescue.STEEL))
					mapped += 1
				if finish.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
					assert(finish.albedo_color.a > 0 and finish.albedo_color.a < 1)
					panes += int(shell.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size() / 6)
			assert(mapped == 3)
			assert(panes == 10)
		for angle in [-18,0,18]:
			rescue._steer(deg_to_rad(angle))
			for i in 2:
				var sleeve = rescue.rams[i*2]
				var rod = rescue.rams[i*2+1]
				assert((sleeve.transform*(Vector3.UP*.5)).distance_to(rod.transform*(Vector3.DOWN*.5)) < .001)
				assert(rod.basis.y.length() > .2)
		model.show_carrier()
		rescue.turn.kill()
		var drive = model.carrier_drive
		var track = rescue.get_node("Tractor/Belts")
		var trailer = rescue.get_node("PassengerCabinPivot/Belts")
		var carrier_start: Vector3 = rescue.position
		var tick := 1.0/60
		for i in 90:
			assert(drive.drive(1,0,tick))
		assert(carrier_start.distance_to(rescue.position) > 2.8)
		assert(track.travel.x == track.travel.y and track.travel == trailer.travel)
		for i in 45:
			assert(drive.drive(1,1,tick))
		assert(drive.bend > .3 and track.travel.x != track.travel.y)
		assert(track.travel != trailer.travel)
		var blocked := false
		for i in 240:
			var before: Vector2 = track.travel
			if not drive.drive(1,0,tick):
				blocked = true
				assert(before == track.travel and drive.speed == 0)
				break
		assert(blocked)
		var stop: Vector3 = rescue.position
		for i in 90:
			drive.drive(-1,0,tick)
		assert(drive.speed < 0 and stop.distance_to(rescue.position) > 1)
		model.show_collection()
		assert(not drive.motor.playing and drive.speed == 0)
		assert(not rescue.visible and truck.visible)
		model.show_carrier()
		assert(model.carrier == rescue and not truck.visible)
		model.show_overview()
		assert(not rescue.visible)
		event = InputEventKey.new()
		event.keycode = KEY_ESCAPE
		event.pressed = true
		if cycle == 0:
			root.push_input(event)
		else:
			click_at(Vector2(root.get_visible_rect().size.x - 38, 38))
		await capture("returned")
		assert(not game.has_node("DistrictView"))
		assert(game.mode == "menu" and game.process_mode == original_mode)
		assert(game.ui.visible and button.is_visible_in_tree())
		assert(root.disable_3d == disabled and button.has_focus())
		assert(game.menu_city.visible and game.camera.cull_mask == 0)
	game._start_game()
	assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	game.find_child("SettingsButton", true, false).pressed.emit()
	for tab in tabs.get_tab_count():
		tabs.current_tab = tab
		assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	settings.hide()
	game._toggle_pause()
	assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	game.find_child("SettingsButton", true, false).pressed.emit()
	check_settings_backgrounds(game, tabs, live_mask)
	tabs.current_tab = game.SETTINGS_TABS.find("Sound")
	assert(game.menu_city.visible)
	settings.hide()
	assert(not game.menu_city.visible and game.camera.cull_mask == live_mask)
	game._toggle_pause()
	assert(not game.paused and game.camera.cull_mask == live_mask)
	print("Sickla Udde menu round trip passed twice.")
	game._finish_quit(false)

func check_settings_backgrounds(game, tabs: TabContainer, live_mask: int) -> void:
	for tab in tabs.get_tab_count():
		tabs.current_tab = tab
		var preview: bool = game.SETTINGS_TABS[tab] in ["Graphics", "World"]
		assert(game.menu_city.visible == (not preview))
		assert(game.camera.cull_mask == (live_mask if preview else 0))

func check_collection_meshes(truck: Node3D) -> void:
	var body := truck.get_node("Mobile waste body") as MeshInstance3D
	var shoe := truck.get_node("Waste suction boom/Telescoping intake/Docking shoe") as MeshInstance3D
	assert(body.mesh.get_surface_count() == 6 and body.mesh.get_faces().size() <= 2212 * 3)
	assert(shoe.mesh.get_faces().size() <= 720 * 3)
	var sides := {}
	var finishes := 0
	for i in body.mesh.get_surface_count():
		var mat := body.get_active_material(i) as StandardMaterial3D
		if mat.roughness_texture and mat.normal_enabled and mat.normal_texture:
			finishes += 1
		if mat.albedo_texture == preload("res://vehicles/mobile_waste_wrap.svg"):
			assert(mat.albedo_texture.get_image().has_mipmaps())
			var arrays := body.mesh.surface_get_arrays(i)
			assert(arrays[Mesh.ARRAY_INDEX].size() == 12)
			for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
				assert(absf(vertex.x) > 1.2075)
				sides[signf(vertex.x)] = true
	assert(sides.size() == 2 and finishes == 3)
