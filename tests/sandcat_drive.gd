extends SceneTree
## Exercise the authored police vehicle through the normal selection and driving path.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	# Let newly created viewport textures complete one draw before the rapid
	# scripted vehicle and lighting transitions.
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	assert(game.VEHICLE_NAMES_ALL[game.SANDCAT] == "Armoured police vehicle")
	assert(game.SANDCAT == 62, "Append the new identity; do not shift existing save indices")
	game.mode = "menu"
	game._on_vehicle_selected(game.SANDCAT)
	game.free_drive = true
	await game._start_game()
	game.set_process(false)
	assert(game.player_wheels.size() == 4)
	_check_indicators(game)
	assert(game.front_knuckles.size() == 2)
	assert(not game.lights_on and not game.sound_on)
	assert(game._siren_path(game.SANDCAT) == game.POLICE_SIREN)
	assert(game._vehicle_tasks() == game.PATROL_TASKS)
	# Keep both authored front/upper lamps and the new side/rear warning modules.
	assert(game.blue_light_meshes.size() == 5 and game.red_light_meshes.size() == 5)
	for bank in [game.blue_light_meshes, game.red_light_meshes]:
		assert(bank.filter(func(lamp): return lamp.name.contains("SideModule")).size()==2)
		assert(bank.filter(func(lamp): return lamp.name.contains("RearModule")).size()==1)
		assert(bank.filter(func(lamp): return not lamp.has_meta(&"warning_module")).size()==2)
	assert(game._auxiliary_high_beam_lenses(game.vehicle_model).size() == 2)
	assert(game._high_beam_lenses(game.vehicle_model, game.SANDCAT).size() == 4)
	assert(game.headlights.size() == 2)
	game._flash_headlights()
	assert(game.player_high_beams.visible)
	assert(game.player_high_beams.get_child_count() == 4, "Both auxiliary lamps must be real high beams")
	game.headlight_flash.reset()
	game._update_player_high_beams()
	var motor: Dictionary = game.vehicle_audio.profile(game.VEHICLE_SCENES_ALL[game.SANDCAT], game.SANDCAT)
	assert(is_equal_approx(motor.mass, 6510.0) and is_equal_approx(motor.power_kw, 239.0))
	assert(ResourceLoader.exists(motor.engine) and ResourceLoader.exists(motor.horn))

	for alma in [false, true]:
		game.play_as_alma = alma
		game.cockpit_view = false
		game._refresh_ui()
		assert(game.road_driver.is_visible_in_tree())
		var cushion: Vector3 = game.vehicle_model.find_child("Driver_seat_anchor", true, false).global_position
		var hips: Vector3 = game.road_driver.to_global(Vector3.UP * .66)
		assert(hips.distance_to(cushion) < .015, "Seat the driver's hips on the cushion")
		assert(game.road_driver.get_node("Alma Sandcat legs" if alma else "Axel Sandcat legs").visible)
		assert(not game.road_driver.get_node("CarLegs").visible)
		assert(is_instance_valid(game.cabin_wheel), "Bind the authored steering control")
		var legs: Node3D = game.road_driver.get_node("Alma Sandcat legs" if alma else "Axel Sandcat legs")
		var floor_y: float = game.vehicle_model.find_child("Footwell_floor_anchor",true,false).global_position.y
		var boots: Array = legs.get_children().filter(func(child): return "boot" in String(child.name))
		assert(boots.size() == 2)
		for shoe: MeshInstance3D in boots:
			var bounds: AABB = shoe.global_transform * shoe.get_aabb()
			assert(absf(bounds.position.y - floor_y) < .003, "Keep both feet on the cab floor")
		for index in 2:
			var arm: Node3D = game.road_driver.get_meta("arms")[index]
			var hand: Node3D = arm.get_node("Hand")
			var side := -1.0 if index == 0 else 1.0
			var grip: Vector3 = game.cabin_wheel.to_global(Vector3.RIGHT * side * game.grip_radius)
			var center: Vector3 = game.cabin_wheel.global_position
			assert((grip - center).dot(game.ambulance.global_basis.x) * arm.position.x > 0, "Do not cross the driver's arms")
			assert(arm.global_position.distance_to(grip) < .65, "Driver should reach the wheel without overextended arms")
			assert(grip.y > hips.y + .15, "Do not target a steering anchor near the floor")
			assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .002, "Place the actual palm on the rim")

	await capture(game)
	var start: Vector3 = game.ambulance.position
	var before: Array[Vector3] = []
	for pivot in game.player_wheels: before.append(pivot.rotation)
	Input.action_press("ui_up")
	for frame in 360:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.distance_to(start) > 10.0: break
	Input.action_release("ui_up")
	assert(game.ambulance.position.distance_to(start) > 10.0, "Drive out of the bay with normal collision checks")
	for index in game.player_wheels.size():
		assert(not game.player_wheels[index].rotation.is_equal_approx(before[index]), "Every wheel must roll")
	game.vehicle_audio.update(game, 1.0 / 60.0)
	var motor_player: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	assert(motor_player.playing, "The driven Sandcat must actually play its engine")
	game._honk()
	assert(game.horn.playing, "The pickup-type horn must actually play")
	game.speed = 0
	game.lights_on = true
	game.light_phase = 0
	game._update_emergency_lights()
	assert(game.blue_light_meshes[0].visible and not game.red_light_meshes[0].visible)
	game.light_phase = .6
	game._update_emergency_lights()
	assert(not game.blue_light_meshes[0].visible and game.red_light_meshes[0].visible)
	game.lights_on = false
	game.speed = 0
	game._change_seat()
	assert(game.walker.visible, "Leave the vehicle through its normal interaction")
	assert(not motor_player.playing and not game.horn.playing, "Stop vehicle audio immediately when leaving")
	game._change_seat()
	assert(not game.walker.visible, "Re-enter from the normal landing point")
	print("Sandcat selection, seated Axel/Alma, normal drive, four rolling wheels and blue-light banks passed")
	game._finish_quit(false)

func capture(game) -> void:
	if DisplayServer.get_name() == "headless": return
	var directory := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--images="): directory = argument.trim_prefix("--images=")
	if directory.is_empty(): return
	DirAccess.make_dir_recursive_absolute(directory)
	game.ui.hide()
	game.time_mode = 0
	game._update_daylight(0)
	game.camera.fov = 70
	game.camera.position = game.ambulance.to_global(Vector3(3.2, 3.4, -3.8))
	game.camera.look_at(game.ambulance.to_global(Vector3(0, 1.15, 0)))
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join("sandcat-city-front.png"))
	game.camera.position = game.ambulance.to_global(Vector3(.58, 1.92, -.48))
	game.camera.look_at(game.ambulance.to_global(Vector3(-.43, 1.45, -.40)))
	game.camera.fov = 74
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join("sandcat-driver.png"))
	game.cockpit_view = true
	game._refresh_ui()
	game.ui.hide()
	game._update_camera(0, true)
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join("sandcat-cockpit.png"))
	game.cockpit_view = false
	game._refresh_ui()
	game.camera.position = game.ambulance.to_global(Vector3(3.2, 3.4, -3.8))
	game.camera.look_at(game.ambulance.to_global(Vector3(0, 1.15, 0)))
	game.camera.fov = 70
	game.ui.hide()
	game.time_mode = 1
	game._update_daylight(0)
	game.lights_on = true
	game.light_phase = .4
	game._update_emergency_lights()
	assert(game.player_roof_spills.size() == 2)
	assert(game.player_roof_spills[0].is_visible_in_tree())
	assert(not game.player_roof_spills[1].is_visible_in_tree())
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join("sandcat-blue-lights-night.png"))
	game._flash_headlights()
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join("sandcat-high-beams-night.png"))
	game.headlight_flash.reset()
	game.lights_on = false
	game.time_mode = 0
	game._update_daylight(0)
	game._update_emergency_lights()

func _check_indicators(game) -> void:
	var signals = game.driven_turn_signals
	var model: Node3D = game.vehicle_model
	for side in [-1,1]:
		var lamps: Array = signals.left if side < 0 else signals.right
		assert(lamps.size() == 2)
		signals.advance(side,0,true)
		var ends := {}
		for lamp: MeshInstance3D in lamps:
			assert(lamp.visible and game.ambulance.to_local(lamp.global_position).x*side > 0)
			var at := model.to_local(lamp.global_position)
			var front := at.z > 0
			ends[front] = true
			var material := "Sandcat_amber_lens" if front else "Sandcat_red_lens"
			var distance := INF
			for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				if not part.mesh: continue
				for surface in part.mesh.get_surface_count():
					var finish := part.mesh.surface_get_material(surface)
					if not finish or finish.resource_name != material: continue
					var faces := part.mesh.get_faces()
					var local := part.to_local(lamp.global_position)
					for i in range(0,faces.size(),3):
						var ray := part.to_local(lamp.to_global(Vector3.BACK*.01)) - local
						var hit = Geometry3D.segment_intersects_triangle(local-ray,local+ray,faces[i],faces[i+1],faces[i+2])
						if hit != null: distance = minf(distance,hit.distance_to(local))
			assert(distance < .002,"Indicator must touch its imported cluster")
		assert(ends.size() == 2)
	signals.advance(0,0,false)
