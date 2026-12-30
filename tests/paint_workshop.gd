extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for model in game.REPAINTABLE:
		var path := "res://vehicles/%s.glb" % model
		var index: int = game.VEHICLE_SCENES_ALL.find(path)
		if index < 0:
			continue
		game._on_vehicle_selected(index)
		assert(not game.paint_surfaces.is_empty(), "Missing paint surfaces for " + model)
	assert(game.VEHICLE_SCENES_ALL[7].ends_with("classic_estate.glb"))
	game._on_vehicle_selected(7)
	game.start_button.pressed.emit()
	drive_into_paint_bay(game)
	var original: Color = game.paint_surfaces[0].paint.albedo_color
	game.paint_button.pressed.emit()
	assert(game.paint_menu.visible and game.paint_choices.get_child_count() == 8)
	var parked_position: Vector3 = game.ambulance.position
	for direction in ["ui_up", "ui_down"]:
		Input.action_press(direction)
		for frame in 6:
			game._process(.05)
		Input.action_release(direction)
		assert(game.ambulance.position.is_equal_approx(parked_position))
		assert(game.paint_menu.visible)
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	game._input(cancel)
	assert(not game.paint_menu.visible and game.paint_button.has_focus())
	assert(not game.vehicle_audio.service_tool)
	game.paint_button.pressed.emit()
	game.paint_choices.get_child(4).pressed.emit()
	assert(game.vehicle_audio.service_tool.playing)
	assert(game.vehicle_audio.service_tool.global_position.is_equal_approx(game.ambulance.to_global(Vector3(0, 1, 0))))
	assert(game.vehicle_audio.service_tool.stream.resource_path == "res://audio/paint_gun.wav")
	game.vehicle_audio.service_tool.stop()
	game._choose_workshop_paint(4)
	assert(not game.vehicle_audio.service_tool.playing)
	assert(not game.paint_menu.visible)
	var blue: Color = game.WORKSHOP_PALETTE["Blue"]
	assert(game.paint_surfaces[0].paint.albedo_color == blue)
	assert(game.parked_paint_surfaces["classic_estate"][0].paint.albedo_color == blue)
	game._show_mud(true)
	assert(game.paint_surfaces[0].coat.albedo_color == blue)
	game.speed = .5
	game._choose_workshop_paint(2)
	assert(not game.vehicle_audio.service_tool.playing)
	game._choose_workshop_paint(2)
	assert(game.paint_surfaces[0].paint.albedo_color == blue)
	assert(game.parked_paint_surfaces["classic_estate"][0].paint.albedo_color == blue)
	game.speed = 0
	game.mode = "menu"
	game._on_vehicle_selected(game.CONTINENTALE)
	game.start_button.pressed.emit()
	game.ambulance.position = game.PAINT_BAY
	game.speed = 0.0
	game._refresh_status()
	assert(game.paint_button.visible)
	game.paint_button.pressed.emit()
	game.paint_choices.get_child(1).pressed.emit()
	var red: Color = game.WORKSHOP_PALETTE["Red"]
	assert(game.paint_surfaces[0].paint.albedo_color == red)
	assert(game.parked_paint_surfaces["bentli_continentale"][0].paint.albedo_color == red)
	assert(game.parked_paint_surfaces["classic_estate"][0].paint.albedo_color == blue)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(7)
	game.start_button.pressed.emit()
	assert(game.paint_surfaces[0].paint.albedo_color == blue)
	assert(game.parked_paint_surfaces["classic_estate"][0].paint.albedo_color == blue)
	game.ambulance.position = game.PAINT_BAY
	game.speed = 0.0
	assert(game.parked_paint_surfaces["bentli_continentale"][0].paint.albedo_color == red)
	game._choose_workshop_paint(0)
	assert(game.paint_surfaces[0].paint.albedo_color == original)
	for index: int in [3, game.DAM_PICKUP, game.AVENTARO, game.TURBO_86, game.CLASSIC_CRUISER, game.SPORT_SEDAN, game.QUATTRO, game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN, game.A_TRACTOR]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		game.start_button.pressed.emit()
		drive_into_paint_bay(game)
		var model: String = game._paint_model_name()
		var paint: StandardMaterial3D = game.paint_surfaces[0].paint
		var factory: Color = paint.albedo_color
		if model == "luxury_suv":
			for finish: StandardMaterial3D in [paint, game.paint_surfaces[0].coat, game.parked_paint_surfaces[model][0].paint]:
				assert(finish.albedo_color == factory and finish.metallic == 0.0)
				assert(is_equal_approx(finish.roughness, .26) and is_equal_approx(finish.metallic_specular, .32))
		if index in [game.TURBO_86, game.SPORT_SEDAN, game.QUATTRO, game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN, game.A_TRACTOR]:
			for finish: StandardMaterial3D in [paint, game.paint_surfaces[0].coat, game.parked_paint_surfaces[model][0].paint]:
				assert(finish.metallic == 0.0 and not finish.detail_enabled)
				if index not in [game.QUATTRO, game.A_TRACTOR]:
					assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
				assert(finish.albedo_color == factory)
				if index == game.A_TRACTOR:
					assert(is_equal_approx(finish.roughness, .42) and finish.albedo_color == Color("#9d9f9c"))
					assert(is_equal_approx(finish.metallic_specular, .32))
					assert(not finish.normal_enabled and not finish.roughness_texture)
				elif index == game.QUATTRO:
					assert(is_equal_approx(finish.roughness, .255) and is_equal_approx(finish.metallic_specular, .48))
				elif index in [game.TURBO_86, game.SPORT_SEDAN, game.CLASSIC_ESTATE]:
					assert(is_equal_approx(finish.roughness, .255) and is_equal_approx(finish.normal_scale, .52))
		var roughness := paint.roughness
		var metallic := paint.metallic
		game.paint_button.pressed.emit()
		game.paint_choices.get_child(4).pressed.emit()
		assert(paint.albedo_color == blue and paint.roughness == roughness and paint.metallic == metallic)
		assert(game.parked_paint_surfaces[model][0].paint.albedo_color == blue)
		if index == game.CLASSIC_FASTBACK:
			for car: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var shell := car.find_child("Painted bodyshell", true, false) as MeshInstance3D
				assert(shell.mesh.get_surface_count() == 2)
				assert(shell.get_active_material(0).albedo_color == blue)
				var lining := shell.get_active_material(1) as StandardMaterial3D
				assert(lining.resource_name == "Saav charcoal carpet" and lining.albedo_color != blue)
				assert(lining.next_pass == null)
		if index == game.A_TRACTOR:
			assert(game.paint_surfaces[0].coat.albedo_color == blue)
			var tractors: Array = game.traffic_data.filter(func(item): return item.get("tractor", false))
			assert(not tractors.is_empty())
			for item in tractors:
				var cab := item.model.find_child("Painted cab", true, false) as MeshInstance3D
				assert(cab.get_active_material(0).albedo_color == factory)
		if index == game.DAM_PICKUP:
			for finish: StandardMaterial3D in [paint, game.paint_surfaces[0].coat, game.parked_paint_surfaces[model][0].paint]:
				assert(finish.clearcoat_enabled and finish.normal_enabled)
				assert(finish.normal_texture and finish.roughness_texture)
			for car: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var grille := car.find_child("Honeycomb grille", true, false) as MeshInstance3D
				var polymer := grille.get_active_material(0) as StandardMaterial3D
				assert(polymer.metallic == 0.0 and polymer.albedo_color != blue)
				assert(car.find_children("Scoop marker*", "MeshInstance3D", true, false).size() == 3)
		if index == game.CLASSIC_CRUISER:
			for car: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var dash := car.find_child("Padded dashboard", true, false) as MeshInstance3D
				var trim := car.find_child("Cruiser door pleated insert", true, false) as MeshInstance3D
				assert(dash.get_active_material(0) == trim.get_active_material(0))
				assert(dash.get_active_material(0).resource_name == "Saddle door vinyl")
				var dial := car.find_child("Horizontal speedometer", true, false) as MeshInstance3D
				var marks := car.find_child("Printed speedometer scale", true, false) as MeshInstance3D
				assert(marks.mesh.get_faces().size() == 13 * 6)
				assert(marks.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
				var gap := (dial.transform * dial.get_aabb()).position.z - (marks.transform * marks.get_aabb()).end.z
				assert(gap > 0 and gap < .0005)
		if index == game.QUATTRO:
			for car: Node3D in [game.vehicle_model, game.parked_cars[index]]:
				var ticks := car.find_children("Gauge ticks *", "MultiMeshInstance3D", true, false)
				assert(ticks.size() == 2)
				assert(car.find_children("Gauge tick*", "MeshInstance3D", true, false).is_empty())
				for batch: MultiMeshInstance3D in ticks:
					var length_um := roundi(batch.multimesh.mesh.get_aabb().size.z * 1000000.0)
					assert(length_um in [3900, 6000])
					assert(batch.multimesh.instance_count == (26 if length_um == 6000 else 39))
					if car == game.vehicle_model:
						assert(batch.material_override == game.quattro_gauge_marks)
					else:
						assert(batch.material_override.resource_name == "Cream gauge markings")
				var buckles := car.find_children("Rear seat buckle release*", "MeshInstance3D", true, false)
				assert(buckles.size() == 2)
				var needles := car.find_children("Gauge needle*", "MeshInstance3D", true, false)
				assert(needles.size() == 5)
				for control: MeshInstance3D in buckles + needles:
					var red_part := control.get_active_material(0) as StandardMaterial3D
					if car == game.vehicle_model and control in needles:
						assert(red_part == game.quattro_gauge_needle)
					else:
						assert(red_part.resource_name == "Cabin control red")
					assert(red_part.next_pass == null)
					assert(red_part.albedo_color.r > red_part.albedo_color.b)
		game.paint_button.pressed.emit()
		game.paint_choices.get_child(0).pressed.emit()
		assert(paint.albedo_color == factory and not game.saved_vehicle_paint.has(model))
		assert(game.parked_paint_surfaces["bentli_continentale"][0].paint.albedo_color == red)
		print(game.VEHICLE_NAMES_ALL[index], " drove into the booth, repainted and restored its factory finish.")
	game.mode = "menu"
	game._on_vehicle_selected(game.CONTINENTALE)
	game.start_button.pressed.emit()
	assert(game.paint_surfaces[0].paint.albedo_color == red)
	game.ambulance.position = game.PAINT_BAY + Vector3(0, 0, -6.7)
	game.speed = 0.0
	game._refresh_status()
	assert(not game.paint_button.visible)
	game._choose_workshop_paint(4)
	assert(game.paint_surfaces[0].paint.albedo_color == red)
	if not verify_saved_factory_finishes(game, red):
		quit(1)
		return
	if not drive_into_brick_workshop(game, red):
		quit(1)
		return
	print("Both paint locations, automatic shutters, selected car, dirt overlay, and save restoration verified.")
	game._finish_quit(false)

func drive_into_brick_workshop(game: Node, red: Color) -> bool:
	var bay: Vector3 = game.BRICK_PAINT_BAY
	var gate: Node3D = game.workshop_shutters[1]
	game.traffic_data.clear()
	var chart := game.find_child("TownMapChart", true, false)
	var stop: int = chart.stops.find(bay)
	if stop < 0 or game.MAP_NAMES[stop] != game.BRICK_PAINT_MAP_NAME:
		printerr("The brick workshop needs its own town-map destination")
		return false
	game.ambulance.position = Vector3(24, -.02, -45.65)
	game.ambulance.rotation.y = -PI * .5
	game.map_button.pressed.emit()
	chart.get_child(stop).pressed.emit()
	if game.map_goal != bay:
		printerr("The workshop map pin must select the paint bay")
		return false
	game.map_button.pressed.emit()
	var preview: PackedVector2Array = chart.route_preview
	game.get_node("TownMap").hide()
	if preview.size() < 3 or not preview[-1].is_equal_approx(Vector2(bay.x, bay.z)) \
			or not is_equal_approx(preview[-2].x, bay.x) or preview[-2].y < -43.2:
		printerr("The map preview must approach the workshop through its driveway: ", preview)
		return false
	game.ambulance.position = Vector3(bay.x, 0, -43.1)
	game.ambulance.rotation.y = PI
	game.speed = 0.0
	game._update_route_arrows()
	if not game.route_arrows[0].visible or not is_equal_approx(game.route_arrows[0].position.x, bay.x):
		printerr("The route arrows must point through the driveway and into the bay")
		return false
	game._refresh_status()
	if game.paint_button.visible or gate.scale.y < .95:
		printerr("The paint controls must be inside the brick workshop and the empty shutter must be closed")
		return false
	Input.action_press("ui_up", .4)
	for step in 155:
		game._process(.05)
		if game.ambulance.position.z >= bay.z - .4:
			break
	Input.action_release("ui_up")
	game.speed = 0.0
	game._refresh_status()
	if absf(game.ambulance.position.z - bay.z) > .7 or gate.scale.y > .05 or not game.paint_button.visible \
			or game.map_goal.is_finite():
		printerr("The car must be able to enter the brick workshop through the raised shutter")
		return false
	game.paint_button.pressed.emit()
	game.paint_choices.get_child(5).pressed.emit()
	if game.paint_surfaces[0].paint.albedo_color != game.WORKSHOP_PALETTE["Purple"]:
		printerr("The brick workshop must repaint the current car")
		return false
	game._choose_workshop_paint(1)
	if game.paint_surfaces[0].paint.albedo_color != red:
		printerr("The original workshop and brick paint bay must share saved vehicle colours")
		return false
	Input.action_press("ui_down")
	for step in 200:
		game._process(.05)
		if game.ambulance.position.z <= -45.0:
			break
	Input.action_release("ui_down")
	game.speed = 0.0
	game._advance_workshop_shutters(1.0)
	if game.ambulance.position.z > -45.0 or gate.scale.y < .95:
		printerr("The raised shutter must let the car back out and then close")
		return false
	game.ambulance.position = Vector3(bay.x, -.02, gate.position.z)
	game._advance_workshop_shutters(.1)
	var drive := gate.get_node("RollerDrive") as AudioStreamPlayer3D
	assert(drive.playing and drive.pitch_scale > 1.0)
	game._advance_workshop_shutters(1.0)
	assert(not drive.playing)
	game._change_seat()
	if not game.walker.visible:
		printerr("The driver must be able to step out of a car at the raised shutter")
		return false
	game.walker.position = Vector3(bay.x, -.02, -47.5)
	game._advance_workshop_shutters(1.0)
	if gate.scale.y > .05:
		printerr("The shutter must stay open while the parked car spans its opening")
		return false
	var parked: Node3D = game.parked_cars[game.vehicle_index]
	parked.position.z = -46.0
	game._advance_workshop_shutters(.1)
	assert(drive.playing and drive.pitch_scale < 1.0)
	gate.scale.y = .999999
	game._advance_workshop_shutters(.016)
	assert(not drive.playing)
	gate.scale.y = .5
	game._advance_workshop_shutters(.1)
	assert(drive.playing)
	game.paused = true
	assert(not drive.playing)
	game.paused = false
	game._advance_workshop_shutters(1.0)
	assert(not drive.playing)
	if gate.scale.y < .95:
		printerr("The shutter must close when both the parked car and driver are clear")
		return false
	return true

func verify_saved_factory_finishes(game: Node, red: Color) -> bool:
	var settings := ConfigFile.new()
	if settings.load(game.SETTINGS_PATH) != OK:
		printerr("The workshop did not write the paint choices to disk")
		return false
	var paint: Dictionary = settings.get_value(game._profile_section(), "vehicle_paint", {})
	if paint.has("classic_estate") or paint.has("aventaro") or paint.has("porsje_911_turbo86") \
			or paint.get("bentli_continentale") != red:
		printerr("Restoring a factory finish must remove only that car's saved tint")
		return false
	return true

func drive_into_paint_bay(game: Node) -> void:
	game.ambulance.position = game.PAINT_BAY + Vector3(0,0,-6.7)
	game.ambulance.rotation.y = PI
	Input.action_press("ui_up", .4)
	for step in 160:
		game._process(.05)
		if game.ambulance.position.z >= game.PAINT_BAY.z-.4:
			break
	Input.action_release("ui_up")
	assert(absf(game.ambulance.position.z - game.PAINT_BAY.z) < .7, "The car must be able to drive into the booth")
	game.speed = 0.0
	game._refresh_status()
	assert(game.paint_button.visible)
