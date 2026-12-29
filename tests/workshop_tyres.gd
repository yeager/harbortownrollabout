extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func check() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.QUATTRO)
	game.start_button.pressed.emit()
	game.set_process(false)
	if not rack_supported(game):
		fail("Each spare tyre must touch both rails")
		return
	game.weather.season_setting = 4
	game.weather.weather_setting = 3
	game.weather.tick(160)
	game.traffic_data.clear()
	game.gentle_driving = false
	game.allow_red_lights = true
	game.ambulance.position = game.STATION_DROP
	game.speed = 3
	game._refresh_status()
	if game.tyre_service_button.visible:
		fail("Tyre service available while moving")
		return
	game.speed = 0
	game._refresh_status()
	var snowy_surface: float = game.weather.snow
	var wet_surface: float = game.weather.wet
	var summer := measure_grip(game)
	var summer_launch := measure_launch(game)
	game.weather.snow = 0.0
	game.weather.wet = 0.0
	var dry_summer := measure_grip(game)
	game.practice_active = false
	game.speed = 0
	game._refresh_status()
	game.tyre_service_button.pressed.emit()
	assert(not game.vehicle_audio.service_tool)
	if game.tyre_service_button.visible or not game.winter_tyre_models.is_empty():
		fail("Tyres could be changed away from the workshop")
		return
	game.weather.snow = snowy_surface
	game.weather.wet = wet_surface
	game.practice_active = false
	game.ambulance.position = game.STATION_DROP
	game.speed = 0
	game._refresh_status()
	if not game.tyre_service_button.visible or game.tyre_service_button.text != "Fit winter tyres":
		fail("Stopped car at the workshop could not select winter tyres")
		return
	if not check_fitted_tyres_label(game, "Summer tyres fitted."):
		return
	game.phone.toggle()
	game._refresh_status()
	game.tyre_service_button.pressed.emit()
	assert(not game.vehicle_audio.service_tool)
	if game.tyre_service_button.visible or not game.winter_tyre_models.is_empty():
		fail("The workshop changed tyres while the phone was open")
		return
	game.phone.toggle()
	game._refresh_status()
	if not game.tyre_service_button.visible:
		fail("The tyre service did not return after closing the phone")
		return
	game.tyre_service_button.pressed.emit()
	assert(game.vehicle_audio.service_tool.playing)
	assert(game.vehicle_audio.service_tool.global_position.is_equal_approx(game.player_wheels[0].global_position))
	assert(game.vehicle_audio.service_tool.stream.resource_path == "res://audio/impact_wrench.wav")
	if game.tyre_service_button.text != "Fit summer tyres":
		fail("Workshop did not install winter tyres")
		return
	if not check_fitted_tyres_label(game, "Winter tyres fitted."):
		return
	var winter := measure_grip(game)
	var winter_launch := measure_launch(game)
	if winter_launch <= summer_launch * 1.2:
		fail("Winter tyres did not improve assisted starts: summer %s, winter %s" % [summer_launch, winter_launch])
		return
	print("Gentle driving launch speed after half a second: ", [summer_launch, winter_launch], " m/s.")
	game.weather.snow = 0.0
	game.weather.wet = 0.0
	var dry_winter := measure_grip(game)
	if dry_summer.x > .01 or dry_winter.distance_to(dry_summer) > .01 or dry_winter.y >= winter.y:
		fail("Dry-road grip regressed: summer %s, winter %s" % [dry_summer,dry_winter])
		return
	game.weather.snow = snowy_surface
	game.weather.wet = wet_surface
	print("Dry-road braking is stronger than on snow and neither tyre slides on dry asphalt.")
	if winter.x <= .01 or winter.x >= .65*summer.x or winter.y >= summer.y-.04:
		fail("Winter tyres did not substantially improve cornering and braking: summer %s, winter %s" % [summer,winter])
		return
	game.practice_active = false
	game.ambulance.position = game.STATION_DROP
	game.speed = 0
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	var resume := game.find_child("ResumeCheckpoint",true,false) as Button
	if resume == null:
		fail("Missing saved workshop visit")
		return
	resume.pressed.emit()
	if game.vehicle_index != game.QUATTRO or not game.tyre_service_button.visible or game.tyre_service_button.text != "Fit summer tyres":
		fail("Fitted tyres were lost when resuming")
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.DAM_PICKUP)
	game.start_button.pressed.emit()
	game.ambulance.position = game.STATION_DROP
	game.speed = 0
	game._refresh_status()
	if game.tyre_service_button.text != "Fit winter tyres":
		fail("Quattro's tyre choice leaked onto the pickup")
		return
	game.traffic_data.clear()
	game.weather.snow = snowy_surface
	game.weather.wet = wet_surface
	var pickup_summer_snow := measure_launch(game)
	var stop_summer_snow := measure_stopping_distance(game)
	var pickup_summer_reverse := measure_launch(game, true)
	game.weather.snow = 0.0
	game.weather.wet = 0.0
	var pickup_summer_dry := measure_launch(game)
	var stop_summer_dry := measure_stopping_distance(game)
	game.practice_active = false
	game.ambulance.position = game.STATION_DROP
	game.speed = 0
	game.tyre_service_button.pressed.emit()
	var pickup_winter_dry := measure_launch(game)
	var stop_winter_dry := measure_stopping_distance(game)
	game.weather.snow = snowy_surface
	game.weather.wet = wet_surface
	var pickup_winter_snow := measure_launch(game)
	var stop_winter_snow := measure_stopping_distance(game)
	var pickup_winter_reverse := measure_launch(game, true)
	if not is_equal_approx(pickup_summer_dry, pickup_winter_dry) or pickup_winter_snow <= pickup_summer_snow * 1.2:
		fail("Unexpected pickup start speeds on dry asphalt and snow: %s, %s, %s, %s" % [pickup_summer_dry, pickup_winter_dry, pickup_summer_snow, pickup_winter_snow])
		return
	if pickup_summer_reverse >= -.01 or pickup_winter_reverse >= pickup_summer_reverse * 1.2:
		fail("Pickup did not gain traction while reversing on snow: %s, %s" % [pickup_summer_reverse, pickup_winter_reverse])
		return
	if stop_summer_snow <= 0.0 or stop_winter_snow <= 0.0 or stop_summer_dry <= 0.0 or not is_equal_approx(stop_summer_dry, stop_winter_dry) or stop_winter_snow >= stop_summer_snow * .85:
		fail("Unexpected pickup stopping distances on dry asphalt and snow: %s" % [[stop_summer_dry, stop_winter_dry, stop_summer_snow, stop_winter_snow]])
		return
	print("Pickup stopping distance from 43 km/h: dry %.2f m, snow %.2f m on summer tyres and %.2f m on winter tyres." % [stop_summer_dry, stop_summer_snow, stop_winter_snow])
	print("Pickup also reverses with stronger traction on winter tyres.")
	print("Pickup starts faster with winter tyres on snow and equally fast with either tyre on dry asphalt.")
	game.practice_active = false
	game.mode = "menu"
	game._on_vehicle_selected(game.QUATTRO)
	game.start_button.pressed.emit()
	game.ambulance.position = game.STATION_DROP
	game.speed = 0
	game.tyre_service_button.pressed.emit()
	if game.VEHICLE_SCENES_ALL[game.QUATTRO] in game.winter_tyre_models:
		fail("Could not change back to summer tyres")
		return
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	resume = game.find_child("ResumeCheckpoint",true,false) as Button
	if resume == null:
		fail("Missing workshop checkpoint after switching to summer tyres")
		return
	resume.pressed.emit()
	if game.vehicle_index != game.QUATTRO or not game.tyre_service_button.visible or game.tyre_service_button.text != "Fit winter tyres":
		fail("The return to summer tyres was lost on restart")
		return
	if game.VEHICLE_SCENES_ALL[game.DAM_PICKUP] not in game.winter_tyre_models:
		fail("Fitting summer tyres to the Quattro changed the saved pickup tyres")
		return
	print("Workshop swaps both ways and retains individual tyre choices on restart. Summer %s, winter %s (slide metres, speed after braking)." % [summer,winter])
	game._finish_quit()

func measure_launch(game, reversing := false) -> float:
	game.practice_active = true
	game.gentle_driving = true
	game.ambulance.transform = Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(-118,0,109))
	game.speed = 0.0
	game.steering = 0.0
	game.snow_slip_angle = 0.0
	game.mouse_steering = 0.0
	game.brake_held = false
	game.mouse_gas = not reversing
	game.mouse_brake = reversing
	for frame in 30:
		game._drive(1.0/60.0)
	game.mouse_gas = false
	game.mouse_brake = false
	game.gentle_driving = false
	return game.speed

func measure_stopping_distance(game) -> float:
	var start := Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(-118, 0, 109))
	game.ambulance.transform = start
	game.speed = 12.0
	game.steering = 0.0
	game.snow_slip_angle = 0.0
	game.mouse_steering = 0.0
	game.mouse_brake = true
	for frame in 180:
		game._drive(1.0 / 60.0)
		if is_zero_approx(game.speed):
			break
	game.mouse_brake = false
	if not is_zero_approx(game.speed):
		return -1.0
	return game.ambulance.position.x - start.origin.x

func measure_grip(game) -> Vector2:
	game.practice_active = true
	var start := Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(-118,0,109))
	game.ambulance.transform = start
	game.speed = 12.0
	game.steering = 1.0
	game.mouse_gas = true
	game.mouse_brake = false
	game.mouse_steering = 1.0
	game.snow_slip_angle = 0.0
	var slide := 0.0
	for frame in 20:
		var before: Vector3 = game.ambulance.position
		game._drive(1.0/60.0)
		slide += absf((game.ambulance.position-before).dot(game.ambulance.global_basis.x))
	game.ambulance.transform = start
	game.speed = 12.0
	game.steering = 0
	game.snow_slip_angle = 0
	game.mouse_gas = false
	game.mouse_brake = true
	game.mouse_steering = 0
	for frame in 24:
		game._drive(1.0/60.0)
	game.mouse_brake = false
	return Vector2(slide,game.speed)

func check_fitted_tyres_label(game: Node, key: String) -> bool:
	var previous_locale := TranslationServer.get_locale()
	for locale in ["sv", "en", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		game._refresh_status()
		var fitted := game.tr(key)
		if game.tyre_service_button.tooltip_text != fitted or game.tyre_service_button.accessibility_description != fitted:
			TranslationServer.set_locale(previous_locale)
			fail("The installed tyre type was not available in " + locale)
			return false
	TranslationServer.set_locale(previous_locale)
	game._refresh_status()
	return true

func rack_supported(game: Node) -> bool:
	var tyres := game.find_child("Tyre casings", true, false) as MultiMeshInstance3D
	var frame := game.find_child("Tyre rack frame", true, false) as MultiMeshInstance3D
	if not tyres or not frame or tyres.multimesh.instance_count != 12 or frame.multimesh.instance_count != 8:
		return false
	var vertices := tyres.multimesh.mesh.get_faces()
	if vertices.size() != 720 * 3:
		return false
	# Dummy rendering returns identity for every MultiMesh transform.
	if DisplayServer.get_name() == "headless":
		return true
	for i in 12:
		var pose := tyres.global_transform * tyres.multimesh.get_instance_transform(i)
		var contacts := 0
		for j in 8:
			var beam := frame.global_transform * frame.multimesh.get_instance_transform(j)
			var bounds := beam * frame.multimesh.mesh.get_aabb()
			if bounds.size.x < 1.0:
				continue
			var touching := false
			for vertex in vertices:
				var point := pose * vertex
				if bounds.grow(-.0001).has_point(point):
					return false
				if bounds.grow(.0001).has_point(point):
					touching = true
			if touching:
				contacts += 1
		if contacts != 2:
			return false
	return true
