extends SceneTree

class WeatherMenuGame extends "res://scripts/main.gd":
	# Dummy rendering cannot read back MultiMesh transforms. Capture the submitted school assemblies.
	var dial_marks: Array = []
	var soffit_bounds: Array[AABB] = []
	var canopy_batches := 0

	func _add_tower_facade_batch(tower: Node3D, title: String, mesh: Mesh, transforms: Array) -> MultiMeshInstance3D:
		if title == "Clock dial marks":
			dial_marks = transforms.duplicate()
		elif title == "School soffit fittings":
			canopy_batches += 1
			for pose: Transform3D in transforms:
				assert(pose.basis == Basis.IDENTITY)
				soffit_bounds.append(pose * mesh.get_aabb())
		return super._add_tower_facade_batch(tower, title, mesh, transforms)

	# Menu selections in this test must leave the player's preferences untouched.
	func _save_preferences(_source: String = "other") -> void:
		pass

func _initialize() -> void:
	call_deferred("check_transition")

func check_transition() -> void:
	if "--resume-after-thaw" in OS.get_cmdline_user_args():
		await check_resume_after_thaw()
		return
	var weather := preload("res://scripts/city_weather.gd").new()
	root.add_child(weather)
	weather.season_setting = 4
	weather.weather_setting = 3
	for second in range(5):
		weather.tick(1.0)
	if weather.cloud_cover <= 0 or weather.intensity.y > 0:
		printerr("Clouds should gather before the first flakes")
		quit(1)
		return
	for second in range(100):
		weather.tick(1.0)
	if not is_equal_approx(weather.intensity.y, 1.0):
		printerr("The requested snowfall never reached full strength")
		quit(1)
		return
	weather.weather_setting = 0
	weather.tick(1.0)
	if weather.forecast != 3 or not is_equal_approx(weather.intensity.y, 1.0):
		printerr("Automatic weather lost the ongoing snowfall")
		quit(1)
		return
	weather.weather_setting = 4
	for second in range(160):
		weather.tick(1.0)
	if not Vector2(weather.wet, weather.snow).is_equal_approx(Vector2(.65, .55)):
		printerr("Slush should leave both moisture and snow on the ground")
		quit(1)
		return
	if not weather.rain_particles.emitting or not weather.snow_particles.emitting:
		printerr("Slush needs both particle emitters")
		quit(1)
		return
	weather.weather_setting = 1
	for second in range(150):
		weather.tick(1.0)
	if weather.rain_particles.emitting or weather.snow_particles.emitting:
		printerr("Clear weather should stop both particle emitters")
		quit(1)
		return
	weather.season_setting = 4
	weather.weather_setting = 3
	for second in range(160): weather.tick(1.0)
	weather.season_setting = 2
	if weather.snow > 0 or weather.snow_particles.emitting or weather.weather_setting != 0 or weather.forecast != 1:
		printerr("Summer retained winter snowfall")
		quit(1)
		return
	weather.season_setting = 4
	weather.weather_setting = 3
	weather.tick(160)
	weather.season_setting = 0
	weather.season_age = 1799.0
	weather.tick(1.0)
	if weather.season != 1 or weather.snow > 0.0 or weather.snow_particles.emitting:
		printerr("The automatic change from winter to spring retained snow")
		quit(1)
		return
	var game := WeatherMenuGame.new()
	root.add_child(game)
	assert(game.canopy_batches == 10 and game.soffit_bounds.size() == 26)
	var school := game.school_hour_hand.get_parent().get_parent()
	var lenses := 0
	for part in school.get_children():
		if part is MeshInstance3D and part.material_override == game.entrance_diffuser:
			var lens: AABB = part.transform * part.get_aabb()
			for fitting in game.soffit_bounds:
				assert(not fitting.intersects(lens))
			lenses += 1
	assert(lenses == 2)
	assert(game.road_finish != game.sidewalk_finish and game.road_finish.shader == game.sidewalk_finish.shader)
	assert(game.road_finish.get_shader_parameter("dark_color") != game.sidewalk_finish.get_shader_parameter("dark_color"))
	var seasons := game.find_child("SeasonChoices", true, false)
	var conditions := game.find_child("WeatherChoices", true, false)
	if not seasons or not conditions:
		printerr("Weather settings buttons missing")
		quit(1)
		return
	seasons.get_child(4).pressed.emit()
	conditions.get_child(4).pressed.emit()
	game.weather.tick(160)
	game._process(0)
	var courtyard := game.get_node("School courtyard") as MeshInstance3D
	var apron := game.harvest_landmark.find_child("Grain receiving paving slab 0", false, false) as MeshInstance3D
	var ground := [game.road_finish, game.marking_finish, game.sidewalk_finish,
		game.soil_finish, game.quay_finish, courtyard.material_override, apron.material_override]
	for finish: ShaderMaterial in game.ground_finishes:
		if not ground.has(finish):
			ground.append(finish)
	for surface in ground:
		if surface.get_shader_parameter("snow_cover") <= 0:
			printerr("Winter slush failed to reach the ground material")
			quit(1)
			return
	game.walker.visible = true
	game.walker.position = Vector3(-24, 0, 28)
	var snow_samples := {}
	for i in 24:
		game._animate_steps(game.walker, .08, .033)
		if game.footstep.stream in game.SNOW_STEPS:
			snow_samples[game.footstep.stream] = true
	if snow_samples.size() < 2 or game.footstep.stream not in game.SNOW_STEPS or game.sole_marks.visible_instance_count == 0:
		printerr("Winter steps should vary, crunch and leave footprints")
		quit(1)
		return
	var outdoor_position: Vector3 = game.walker.position
	for building_name in ["Brandstationen", "AviationMuseum"]:
		var building: Node3D = game.get_node(building_name)
		game.walker.position = building.global_position
		var footprints: int = game.sole_marks.visible_instance_count
		for step in 24:
			game._animate_steps(game.walker, .08, .033)
		if game.footstep.stream not in game.DRY_STEPS or game.sole_marks.visible_instance_count != footprints:
			printerr("Snow footsteps or footprints appeared indoors at ", building_name)
			quit(1)
			return
	game.walker.position = outdoor_position
	var ploughed_position := game.walker.position
	if game.ploughs.is_empty() or not game.ploughs.all(func(blade: Node3D): return blade.visible):
		printerr("The tractor plough should be fitted in winter")
		quit(1)
		return
	var marks_before_plough := game.sole_marks.visible_instance_count
	var strip := Transform3D(Basis.IDENTITY, game.walker.position + Vector3.FORWARD)
	game.ground_work.sweep(strip, strip.translated(Vector3.BACK*2), Vector3.LEFT, Vector3.RIGHT, false)
	for i in 24:
		game._animate_steps(game.walker, .08, .033)
	if game.footstep.stream not in game.DRY_STEPS or game.sole_marks.visible_instance_count != marks_before_plough:
		printerr("Walking on ploughed ground should sound dry and leave no new prints")
		quit(1)
		return
	game.walker.position.x += 3
	for i in 24:
		game._animate_steps(game.walker, .08, .033)
	if game.footstep.stream not in game.SNOW_STEPS or game.sole_marks.visible_instance_count <= marks_before_plough:
		printerr("Stepping off the ploughed strip should restore crunch and footprints")
		quit(1)
		return
	game.snow_marks.visible_instance_count = 1
	game.snow_cursor = 1
	seasons.get_child(2).pressed.emit()
	game._process(0)
	for surface in ground:
		if surface.get_shader_parameter("snow_cover") != 0.0:
			printerr("Summer retained visible ground snow")
			quit(1)
			return
	if game.snow_marks.visible_instance_count != 0 or game.snow_cursor != 0 or game.snow_track_finish.get_shader_parameter("snow_opacity") > 0:
		printerr("Summer retained snow tracks")
		quit(1)
		return
	if game.ploughs.any(func(blade: Node3D): return blade.visible):
		printerr("Summer retained the tractor plough")
		quit(1)
		return
	if game.weather.snow_particles.emitting or not game.weather.rain_particles.emitting:
		printerr("Winter slush did not change to summer rain")
		quit(1)
		return
	for i in 24:
		game._animate_steps(game.walker, .08, .033)
	if game.footstep.stream not in game.WET_STEPS or game.sole_marks.visible_instance_count != 0 or game.sole_cursor != 0:
		printerr("Summer rain needs wet steps without snow prints")
		quit(1)
		return
	seasons.get_child(4).pressed.emit()
	conditions.get_child(3).pressed.emit()
	game.weather.tick(160)
	game._process(0)
	if game.ground_work.cleared_at(ploughed_position) or not game.ploughs.all(func(blade: Node3D): return blade.visible):
		printerr("A new winter retained the cleared strip or failed to restore the plough")
		quit(1)
		return
	if game.sole_marks.visible_instance_count != 0:
		printerr("Old footprints reappeared after fresh snowfall")
		quit(1)
		return
	for i in 24:
		game._animate_steps(game.walker, .08, .033)
	if game.footstep.stream not in game.SNOW_STEPS or game.sole_marks.visible_instance_count == 0:
		printerr("Fresh snowfall should restore snow footsteps")
		quit(1)
		return
	for season in [1, 3, 2]:
		seasons.get_child(season).pressed.emit()
		game._process(0)
		if game.weather.snow > 0.0 or game.weather.snow_particles.emitting \
				or game.sole_marks.visible_instance_count != 0:
			printerr("Winter snow survived switching to season ", season)
			quit(1)
			return
		for surface in ground:
			if surface.get_shader_parameter("snow_cover") != 0.0:
				printerr("Ground material retained snow in season ", season)
				quit(1)
				return
		for finish: ShaderMaterial in game.quay_railing_finishes:
			assert(is_zero_approx(finish.get_shader_parameter("snow_cover")),
				"Quay posts and pipes should lose their snow outside winter.")
		assert(game.quay_railing_snow.size() == 12)
		assert(game.quay_railing_snow.all(func(cap: MeshInstance3D): return not cap.visible),
			"Every modeled snow cap should clear outside winter.")
		for condition in [3, 4]:
			conditions.get_child(condition).pressed.emit()
			game.weather.tick(160)
			game._process(0)
			if game.weather.snow > 0.0 or game.weather.snow_particles.emitting:
				printerr("Non-winter weather recreated snow in season ", season)
				quit(1)
				return
		seasons.get_child(4).pressed.emit()
		conditions.get_child(3).pressed.emit()
		game.weather.tick(160)
		game._process(0)
		if game.weather.snow <= 0.0 or not game.weather.snow_particles.emitting:
			printerr("Fresh snow did not return in winter after season ", season)
			quit(1)
			return
		for finish: ShaderMaterial in game.quay_railing_finishes:
			assert(is_equal_approx(finish.get_shader_parameter("snow_cover"), game.weather.snow),
				"Quay posts and pipes should pick up fresh snow when winter returns.")
		assert(game.quay_railing_snow.all(func(cap: MeshInstance3D): return cap.visible and cap.scale.y > .9),
			"Fresh snowfall should restore all modeled snow caps.")
	if not check_quay_passage(game, seasons, conditions):
		return
	print("Winter snow clears in spring, summer and autumn and returns in winter.")
	if not check_rapid_season_changes(game, seasons, conditions, ground):
		return
	var spruce := game.christmas_spruce
	game.time_mode = 0
	game._update_daylight(0)
	for lamp: Light3D in game.street_lights:
		if lamp.visible != false or not is_equal_approx(lamp.light_energy, 0.0):
			printerr("Street lights did not match the current time of day")
			quit(1)
			return
	if not spruce.visible or spruce.glow.visible:
		printerr("Snowy square should have a tree with unlit daytime bulbs")
		quit(1)
		return
	game.time_mode = 1
	game._update_daylight(0)
	for lamp: Light3D in game.street_lights:
		if lamp.visible != true or not is_equal_approx(lamp.light_energy, 3.2):
			printerr("Street lights did not match the current time of day")
			quit(1)
			return
	if not spruce.glow.visible or spruce.bulbs.size() < 4 or spruce.bulbs[0].emission_energy_multiplier < 1:
		printerr("Missing illuminated Christmas bulbs at night")
		quit(1)
		return
	var bulb_colors := {}
	for bulb in spruce.bulbs:
		bulb_colors[bulb.emission] = true
	if bulb_colors.size() < 4:
		printerr("Christmas lights should have at least four distinct colours")
		quit(1)
		return
	var winter_cover := game.weather.snow
	game.weather.snow = 0.0
	game._update_daylight(0)
	game._update_pedestrians(0)
	if spruce.visible or game.roadside_solids.has(spruce.obstacle) or game.santa.visible or game.midsummer_pole.visible:
		printerr("Snow-free winter should leave the square clear of seasonal decorations")
		quit(1)
		return
	game.weather.snow = winter_cover
	game._update_daylight(0)
	game._update_pedestrians(0)
	if not spruce.visible or game.roadside_solids.count(spruce.obstacle) != 1 or not game.santa.visible:
		printerr("Returning winter snow should restore the tree and Santa once")
		quit(1)
		return
	print("Snow-free winter clears the tree and Santa; snowfall restores both and four or more light colours.")
	game._apply_calm_mode(false)
	game._update_daylight(.75)
	if game.chimney_beacon.emission_enabled or not game.shops.candy_blade_glow.emission_enabled:
		printerr("The candy sign should stay lit between chimney flashes")
		quit(1)
		return
	game._apply_calm_mode(true)
	game._update_daylight(2.75)
	if not game.chimney_beacon.emission_enabled:
		printerr("The chimney beacon should stay lit in calm mode")
		quit(1)
		return
	game._apply_calm_mode(false)
	game._update_daylight(.25)
	if not game.chimney_beacon.emission_enabled:
		printerr("The chimney beacon should resume with a lit pulse")
		quit(1)
		return
	game.time_mode = 2
	var boulevard_rear: StandardMaterial3D = game.tram.road_cars[0].brake_lens
	var boulevard_braking: StandardMaterial3D = game.tram.road_cars[1].brake_lens
	game._set_rear_lights(boulevard_rear, false)
	game._set_rear_lights(boulevard_braking, true)
	var evening_levels: Array[float] = []
	var sun_rays := PackedVector3Array()
	for phase: float in [.0, .24, .5, .76, .0]:
		game.day_phase = phase
		game._update_daylight(0)
		var expected_night := smoothstep(-.4, .4, -cos(phase * TAU))
		var running_lens := boulevard_rear.get_meta("position_lamp", boulevard_rear) as StandardMaterial3D
		if not is_equal_approx(running_lens.emission_energy_multiplier, lerpf(.18, .75, expected_night)) \
				or not is_equal_approx(boulevard_braking.emission_energy_multiplier, 2.4):
			printerr("Boulevard vehicles must update their running lamps and preserve braking during day/night changes")
			quit(1)
			return
		var sign_glow := smoothstep(.10, .78, expected_night)
		assert(not game.shopping_center.sign_wash_lights.is_empty())
		for light: SpotLight3D in game.shopping_center.sign_wash_lights:
			assert(light.visible == (sign_glow > 0.0))
			assert(is_equal_approx(light.light_energy, sign_glow * 1.35))
		for lamp: Light3D in game.street_lights:
			if lamp.visible != (expected_night > .05) or not is_equal_approx(lamp.light_energy, expected_night * 3.2):
				printerr("Street lights did not follow the automatic day cycle at phase ", phase)
				quit(1)
				return
		if not is_equal_approx(game.lamp_glass.emission_energy_multiplier, .1 + expected_night * 3.0):
			printerr("Street lamp glass emission did not follow the automatic day cycle at phase ", phase)
			quit(1)
			return
		for path in game.distant_tree_meshes:
			var tree_material: StandardMaterial3D = game.distant_tree_meshes[path].material
			var day_tint := Color(.82, .76, .73) if path == game.TREE_SCENES[1] else Color(.71, .67, .69)
			if not tree_material.albedo_color.is_equal_approx(day_tint.lerp(Color("#394451"), expected_night * .92)):
				printerr("Distant trees did not match the automatic day cycle at phase ", phase)
				quit(1)
				return
		var clock_hours := 12.0 + phase * 24.0
		var hour_direction := Vector2.UP.rotated(-clock_hours * TAU / 12)
		var minute_direction := Vector2.UP.rotated(-fmod(clock_hours, 1.0) * TAU)
		assert(is_equal_approx(game.school_glass.get_shader_parameter("night"), expected_night))
		var dial := game.school_hour_hand.get_parent().get_node("Clock dial marks") as MultiMeshInstance3D
		assert(dial.multimesh.instance_count == 60)
		for minute in 60:
			var tick: Transform3D = game.dial_marks[minute] if DisplayServer.get_name() == "headless" else dial.multimesh.get_instance_transform(minute)
			var width := .072 if minute % 15 == 0 else (.050 if minute % 5 == 0 else .021)
			assert(is_equal_approx(tick.basis.x.length(), width))
			var direction := Vector3(sin(minute * TAU / 60), cos(minute * TAU / 60), 0)
			assert(tick.basis.y.normalized().is_equal_approx(direction))
		if not Vector2.UP.rotated(game.school_hour_hand.rotation.z).is_equal_approx(hour_direction) or not Vector2.UP.rotated(game.school_minute_hand.rotation.z).is_equal_approx(minute_direction):
			printerr("School clock hands did not follow the day cycle at phase ", phase)
			quit(1)
			return
		for station: Node3D in game.tram.stations:
			var hands := station.find_child("Station clock hands", true, false) as MultiMeshInstance3D
			if not hands or hands.multimesh != game.tram.station_hands or hands.multimesh.instance_count != 4:
				printerr("Missing double-sided tram clock")
				quit(1)
				return
			# The dummy renderer returns identity for every MultiMesh transform.
			if DisplayServer.get_name() == "headless":
				continue
			for i in 4:
				var hand := hands.multimesh.get_instance_transform(i)
				var local := Basis(Vector3.UP, PI if i >= 2 else 0.0) * hand.origin
				var expected := -hour_direction if i % 2 == 0 else -minute_direction
				if local.z <= .079 or Vector2(local.x, local.y).normalized().distance_to(expected) > .001:
					printerr("Incorrect tram clock hand ", i, " at phase ", phase)
					quit(1)
					return
		sun_rays.append(-game.city_sun.global_basis.z)
		evening_levels.append(spruce.star_finish.emission_energy_multiplier)
		for bulb in spruce.bulbs:
			if (bulb.emission_energy_multiplier > 0) != spruce.glow.visible:
				printerr("Tree bulbs disagree with square lighting at phase ", phase)
				quit(1)
				return
	if not game.city_sun.shadow_enabled or sun_rays[1].x * sun_rays[3].x >= 0 or sun_rays[0].y >= maxf(sun_rays[1].y, sun_rays[3].y) or not sun_rays[0].is_equal_approx(sun_rays[4]):
		printerr("Shadow-casting sunlight did not sweep from morning to evening: ", sun_rays)
		quit(1)
		return
	if evening_levels[0] != 0 or evening_levels[4] != 0 or not (0 < evening_levels[1] and evening_levels[1] < evening_levels[2] and is_equal_approx(evening_levels[3], evening_levels[1])):
		printerr("Unexpected star brightness from noon through dawn: ", evening_levels)
		quit(1)
		return
	if game.chimney_beacon.emission_enabled or game.shops.candy_blade_glow.emission_enabled:
		printerr("Night lighting remained on after the cycle reached noon")
		quit(1)
		return
	var original_cloud: float = game.weather.cloud_cover
	var shadow_levels := PackedFloat32Array()
	var sunlight_levels := PackedFloat32Array()
	for coverage in [0.0, 0.5, 1.0, 0.0]:
		game.weather.cloud_cover = coverage
		game._update_daylight(0)
		shadow_levels.append(game.city_sun.shadow_opacity)
		sunlight_levels.append(game.city_sun.light_energy)
	if not (shadow_levels[0] > shadow_levels[1] and shadow_levels[1] > shadow_levels[2] and shadow_levels[0] == shadow_levels[3]
			and sunlight_levels[0] > sunlight_levels[1] and sunlight_levels[1] > sunlight_levels[2] and sunlight_levels[0] == sunlight_levels[3]):
		printerr("Clouds did not gradually soften the sun and its shadows")
		quit(1)
		return
	game.weather.cloud_cover = original_cloud
	game._update_daylight(0)
	game.walker.position = game.santa.position
	game.bubble_time = 0
	game.santa_encounters.clear()
	game._update_pedestrians(0)
	if not game.santa.visible or game.greeting.get_parent() != game.santa or game.speech_key != "Ho ho ho" or game.greeting_voice.stream == null:
		printerr("Santa should greet a nearby walker in snowy winter")
		quit(1)
		return
	game.bubble_time = 0.0
	game._update_santa_encounters()
	if game.bubble_time > 0.0 or not game.santa_encounters.has(game.walker):
		printerr("Santa repeated his greeting during the same encounter")
		quit(1)
		return
	game.walker.position = game.santa.position + Vector3.RIGHT * 6.0
	game._update_santa_encounters()
	game.walker.position = game.santa.position
	game._update_santa_encounters()
	if game.bubble_time <= 0.0 or not game.santa_encounters.has(game.walker):
		printerr("Santa did not greet the returning walker")
		quit(1)
		return
	seasons.get_child(2).pressed.emit()
	game._update_daylight(0)
	game._update_pedestrians(0)
	if game.santa.visible or not game.santa_encounters.is_empty() or (game.greeting.get_parent() == game.santa and (game.greeting.visible or game.greeting_voice.playing)):
		printerr("Santa or his greeting remained after switching to summer")
		quit(1)
		return
	if spruce.visible or game.roadside_solids.has(spruce.obstacle):
		printerr("Seasonal tree remained on summer square")
		quit(1)
		return
	var pole := game.midsummer_pole
	var fountain := game.field_fountain
	var opening_speeds := PackedFloat32Array()
	for season in [2, 3, 4, 1, 2]:
		seasons.get_child(season).pressed.emit()
		game._process(0)
		var summer: bool = season == 2
		for step in 12:
			var path_point: Vector3 = game.FOUNTAIN_APPROACH + Vector3.FORWARD * step * .25
			path_point.y = game._foot_height(path_point.x, path_point.z)
			if not game._on_foot_clear(path_point):
				printerr("Fountain approach is blocked at ", path_point, " in season ", season)
				quit(1)
				return
		if pole.visible != summer or game.roadside_solids.count(pole.obstacle) != int(summer):
			printerr("Midsummer pole visibility or collision is wrong in season ", season)
			quit(1)
			return
		var snowy_winter: bool = season == 4 and game.weather.snow > .02
		if spruce.visible != snowy_winter or game.roadside_solids.count(spruce.obstacle) != int(snowy_winter):
			printerr("The square retained the wrong tree or collision in season ", season)
			quit(1)
			return
		if summer:
			var anchors := PackedVector3Array()
			for wreath in pole.wreaths:
				anchors.append(wreath.position)
			pole.move_wreaths(0.0, 0.4)
			var first_pose: Vector3 = pole.wreaths[0].rotation
			pole.move_wreaths(0.9, 0.4)
			if anchors.size() != 2 or pole.wreaths[0].rotation.is_equal_approx(first_pose) or pole.wreaths[0].position != anchors[0] or pole.wreaths[1].position != anchors[1]:
				printerr("Summer wreaths did not sway around fixed hanging points")
				quit(1)
				return
		if fountain.jets.size() != 16 or fountain.covers.get_child_count() != 16 or fountain.covers.visible != (season == 4):
			printerr("Fountain nozzles or winter covers are missing")
			quit(1)
			return
		if fountain.nozzle_lights.get_child_count() != 16 or fountain.nozzle_lights.visible != (summer or season == 4):
			printerr("Fountain nozzle lighting is wrong in season ", season)
			quit(1)
			return
		for jet in fountain.jets:
			if jet.emitting != summer or jet.visible != summer:
				printerr("Fountain spray is wrong in season ", season)
				quit(1)
				return
		if fountain.is_processing() != summer or fountain.spray_audio.playing != (summer and game.mode == "playing" and not game.paused):
			printerr("Fountain animation or positional sound did not follow the summer schedule")
			quit(1)
			return
		if summer:
			var speeds := PackedFloat32Array()
			for jet in fountain.jets:
				speeds.append(jet.initial_velocity_max)
			if opening_speeds.is_empty():
				opening_speeds = speeds
			elif speeds != opening_speeds:
				printerr("New summer did not restart every nozzle at its opening velocity")
				quit(1)
				return
			var speed := fountain.jets[0].initial_velocity_max
			fountain._process(.5)
			if is_equal_approx(fountain.jets[0].initial_velocity_max, speed):
				printerr("Fountain spray height did not change")
				quit(1)
				return
	print("Fountain restarts its animated spray each summer.")
	seasons.get_child(4).pressed.emit()
	conditions.get_child(3).pressed.emit()
	game.weather.tick(160)
	game.mode = "menu"
	game._on_vehicle_selected(game.FARM_TRACTOR)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	game.ambulance.position = Vector3(-285, 0, 2.35)
	game.ambulance.rotation.y = PI * .5
	game._process(0)
	var blade_midpoint := game.vehicle_model.to_global((game.blade_left + game.blade_right) * .5)
	var ahead := blade_midpoint + Vector3.LEFT
	var outside_blade := ahead + Vector3.BACK * 3.0
	game.mouse_gas = true
	for frame in 100:
		game._drive(1.0 / 60.0)
	game.mouse_gas = false
	if not game.ground_work.cleared_at(ahead) or game.ground_work.cleared_at(outside_blade):
		printerr("Driving the tractor did not clear only the strip swept by the blade")
		quit(1)
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.MULTUM)
	var cloud_cover := game.weather.cloud_cover
	if cloud_cover <= 0.0 or not game.multum_glazing or not is_equal_approx(game.multum_glazing.get_shader_parameter("overcast"), cloud_cover):
		printerr("Newly loaded glazing did not inherit the current cloud cover")
		quit(1)
		return
	var sky: ShaderMaterial = game.city_env.sky.sky_material
	var sky_updates := 0
	var previous_cover := -1.0
	for frame in 60:
		game.weather.cloud_cover = .4 + float(frame) / 1920.0
		game._process(0.0)
		var sky_cover: float = sky.get_shader_parameter("overcast")
		assert(absf(sky_cover - game.weather.cloud_cover) <= .00501)
		assert(is_equal_approx(game.multum_glazing.get_shader_parameter("overcast"), game.weather.cloud_cover))
		if not is_equal_approx(previous_cover, sky_cover):
			sky_updates += 1
		previous_cover = sky_cover
	assert(sky_updates == 4)
	game.weather.cloud_cover = cloud_cover
	game._process(0.0)
	print("Sky cloud cover used four uniform values over 60 gradually changing frames.")
	for snowy in [false, true]:
		var samples: Array = game.SNOW_STEPS if snowy else game.DRY_STEPS
		var previous: AudioStream = null
		for step in 12:
			game._play_footstep(snowy, 0.0)
			var current: AudioStream = game.footstep.stream
			if current == previous or current not in samples:
				printerr("Consecutive footsteps must use distinct recordings from the current surface")
				quit(1)
				return
			previous = current
	var wardrobe = preload("res://characters/weather_clothing.gd").new()
	var passenger := Node3D.new()
	var driver := Node3D.new()
	var passenger_torso := MeshInstance3D.new()
	var driver_torso := MeshInstance3D.new()
	passenger.add_child(passenger_torso)
	driver.add_child(driver_torso)
	wardrobe.add_person(passenger_torso, Color.SADDLE_BROWN)
	wardrobe.add_person(driver_torso, Color.ROYAL_BLUE)
	passenger.free()
	wardrobe.update(4, Vector2.ZERO)
	var driver_layers: Node3D = wardrobe.garments.back()
	var winter_ok: bool = wardrobe.garments.size() == 1 and driver_layers.get_node("Knit cap").visible
	var scarf := driver_layers.get_node("Scarf") as MeshInstance3D
	var fabric := scarf.material_override as StandardMaterial3D
	var cap_fabric := driver_layers.get_node("Knit cap").material_override as StandardMaterial3D
	if not scarf.visible or fabric.albedo_texture != wardrobe.SCARF_TILE or fabric == cap_fabric \
			or scarf.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV].is_empty():
		printerr("Winter scarves must have a separate, UV-mapped striped textile")
		quit(1)
		return
	wardrobe.update(2, Vector2(.5, 0))
	var rain_ok: bool = driver_layers.get_node("Rain hat").visible and not driver_layers.get_node("Knit cap").visible
	driver.free()
	if not winter_ok or not rain_ok:
		printerr("Changing weather must remove former passengers and dress the current driver")
		quit(1)
		return
	seasons.get_child(2).pressed.emit()
	for condition in [2, 1]:
		conditions.get_child(condition).pressed.emit()
		game.weather.tick(300)
		game._process(0)
		assert(game.quay_railing_finishes.size() == 3)
		var expected_wet := 1.0 if condition == 2 else 0.0
		for finish: ShaderMaterial in game.quay_railing_finishes:
			assert(is_equal_approx(finish.get_shader_parameter("wet"), expected_wet),
				"Quay posts and pipes should get wet in rain and dry in clear weather.")
		assert(is_equal_approx(game.work_vehicle_yard.drain_iron_finish.get_shader_parameter("wet"), expected_wet),
			"The drain cast iron should get wet in rain and dry in clear weather.")
		assert(is_equal_approx(game.quay_windsock_finish.get_shader_parameter("wet"), expected_wet),
			"The windsock fabric should return to its dry finish after rain.")
	if DisplayServer.get_name() != "headless":
		for frame in 10:
			await RenderingServer.frame_post_draw
	weather.free()
	print("Weather transitions verified on surfaces, tracks, footprints, footsteps and emitters.")
	game._finish_quit(false)

func check_quay_passage(game, seasons: Node, conditions: Node) -> bool:
	var feet := 0
	var brackets := 0
	for batch: MultiMeshInstance3D in game.find_children("Quay railing *", "MultiMeshInstance3D", false, false):
		var foot := batch.name.begins_with("Quay railing feet")
		if not foot and not batch.name.begins_with("Quay railing bracket"):
			continue
		var mesh := batch.multimesh.mesh
		assert(mesh.get_surface_count() == 3)
		var indices := 0
		for surface in mesh.get_surface_count():
			indices += mesh.surface_get_array_index_len(surface)
		assert(indices > 0 and indices <= 3 * (448 if foot else 1268))
		var distant := batch.get_node(batch.visibility_parent) as MultiMeshInstance3D
		assert(distant != null and distant.transform == batch.transform)
		assert(distant.visibility_range_begin == 38.0 and distant.visibility_range_begin_margin == 3.0)
		var reduced := distant.multimesh
		assert(reduced.instance_count == batch.multimesh.instance_count)
		assert(reduced.mesh.get_surface_count() == 1)
		assert(reduced.mesh.get_aabb().is_equal_approx(mesh.get_aabb()))
		assert(reduced.mesh.surface_get_material(0) == mesh.surface_get_material(0))
		var count: int = reduced.mesh.surface_get_array_index_len(0)
		assert(count > 0 and count <= 3 * (80 if foot else 144))
		if DisplayServer.get_name() != "headless":
			for i in reduced.instance_count:
				assert(reduced.get_instance_transform(i) == batch.multimesh.get_instance_transform(i))
		if foot:
			feet += batch.multimesh.instance_count
		else:
			brackets += batch.multimesh.instance_count
	assert(feet == 69 and brackets == feet)
	assert(game.quay_railing_snow.size() == 12)
	for crest: MeshInstance3D in game.quay_railing_snow:
		var rail := crest.get_parent() as MeshInstance3D
		var length := crest.mesh.get_aabb().size.z
		for end_z in [rail.position.z, rail.position.z + length]:
			for edge in [-90., -54., -42., -6., 6., 102.]:
				assert(absf(end_z - edge) >= .092)
		var sections := maxi(1, floori(ceilf(length / 2.7) / 2.0))
		assert(rail.mesh.get_surface_count() == 2)
		assert(rail.mesh.surface_get_array_index_len(0) == sections * 40 * 3)
		assert(rail.mesh.surface_get_array_index_len(1) == (360 + (sections - 1) * 80) * 3)
		assert(absf(rail.mesh.get_aabb().size.z - length - .108) < .0001)
	for season in [2, 4]:
		seasons.get_child(season).pressed.emit()
		if season == 4:
			conditions.get_child(3).pressed.emit()
			game.weather.tick(160)
		game._process(0)
		for z in [12.0, 27.0, 55.0]:
			var point := Vector3(89.0, game._foot_height(89.0, z), z)
			if not game._on_foot_clear(point) or not game._feet_supported(point):
				printerr("The quay walkway must stay open beside the railing in season ", season, " at ", point)
				quit(1)
				return false
	return true

func check_resume_after_thaw() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.find_child("SeasonChoices", true, false).get_child(4).pressed.emit()
	game.find_child("WeatherChoices", true, false).get_child(3).pressed.emit()
	await game._start_game()
	game.weather.tick(160.0)
	game._process(0.0)
	assert(game.road_finish.get_shader_parameter("snow_cover") > .9)
	assert(game.quay_railing_snow.any(func(cap: MeshInstance3D): return cap.visible))
	var parked: Vector3 = game.ambulance.position
	game._save_checkpoint()
	game.queue_free()
	await process_frame

	game = scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	var seasons := game.find_child("SeasonChoices", true, false)
	var conditions := game.find_child("WeatherChoices", true, false)
	assert(game.weather.season == 4 and game.weather.weather_setting == 3)
	seasons.get_child(2).pressed.emit()
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null and resume.visible)
	resume.pressed.emit()
	game._process(0.0)
	assert(game.mode == "playing" and game.ambulance.position.is_equal_approx(parked))
	assert(game.weather.season == 2 and is_zero_approx(game.weather.snow))
	assert(not game.weather.snow_particles.emitting)
	assert(game.road_finish.get_shader_parameter("snow_cover") == 0.0)
	assert(not game.quay_railing_snow.any(func(cap: MeshInstance3D): return cap.visible))
	assert(game.snow_marks.visible_instance_count == 0 and game.sole_marks.visible_instance_count == 0)
	seasons.get_child(4).pressed.emit()
	conditions.get_child(3).pressed.emit()
	game.weather.tick(160.0)
	game._process(0.0)
	assert(game.road_finish.get_shader_parameter("snow_cover") > .9)
	assert(game.weather.snow_particles.emitting)
	print("A snowy checkpoint resumed in summer without snow, and new snow returned after selecting winter.")
	game._finish_quit(false)


func check_rapid_season_changes(game, seasons: Node, conditions: Node, ground: Array) -> bool:
	var meadow := Vector3(-24, 0, 54)
	var strip := Transform3D(Basis.IDENTITY, meadow)
	var finish := strip.translated(Vector3.BACK)
	if not game.ground_work.sweep(strip, finish, Vector3.LEFT, Vector3.RIGHT, true):
		printerr("Rapid season test could not mow the test strip")
		quit(1)
		return false
	# Mowing, then ploughing the same strip, must update the bindings even
	# when the texture region does not change between uploads.
	var winter_only := [game.quay_finish, game.road_finish, game.city_infill.salon_paving,
		game.asphalt_track_finish, game.snow_track_finish, game.sole_finish]
	game.ground_work.update(1.0, 0.0)
	var meadow_region: Rect2i = game.ground_work.uploaded_region
	assert(game.soil_finish.get_shader_parameter("work_map_active"))
	for surface in winter_only:
		assert(not surface.get_shader_parameter("work_map_active"))
	var saved_meadow: PackedByteArray = game.ground_work.save_meadow()
	game.ground_work.sweep(strip, finish, Vector3.LEFT, Vector3.RIGHT, false)
	game.ground_work.sweep(strip, finish, Vector3.LEFT, Vector3.RIGHT, false, true)
	if not game.ground_work.winter_coverage_at(meadow).is_equal_approx(Vector2.ONE):
		printerr("Rapid season test could not stamp snow clearance and grit")
		quit(1)
		return false
	game.ground_work.update(1.0, 1.0)
	assert(game.ground_work.uploaded_region == meadow_region)
	for surface in winter_only:
		assert(surface.get_shader_parameter("work_map_active"))
		assert(surface.get_shader_parameter("work_bounds") == game.soil_finish.get_shader_parameter("work_bounds"))
	game.paused = true
	for season in [2, 4, 3, 4, 1, 4, 2]:
		if game.weather.season == 4:
			game.snow_slip_angle = .20
		seasons.get_child(season).pressed.emit()
		if season == 4:
			conditions.get_child(3).pressed.emit()
		game._process(0)
		if game.weather.season != season or game.weather.snow > 0.0 or game.weather.snow_particles.emitting:
			printerr("Rapid paused season change resurrected old snow in season ", season)
			quit(1)
			return false
		if season != 4 and not is_zero_approx(game.snow_slip_angle):
			printerr("Season change preserved a winter slide on bare asphalt")
			quit(1)
			return false
		for surface in ground:
			if surface.get_shader_parameter("snow_cover") != 0.0:
				printerr("Rapid paused season change left snow on the ground")
				quit(1)
				return false
		if game.quay_railing_snow.any(func(cap: MeshInstance3D): return cap.visible):
			printerr("Rapid paused season change left snow on the railings")
			quit(1)
			return false
		if game.ground_work.winter_coverage_at(meadow) != Vector2.ZERO or game.ground_work.save_meadow() != saved_meadow:
			printerr("Season change must clear ploughing and grit and preserve mowing")
			quit(1)
			return false
	game.ground_work.update(1.0, 0.0)
	assert(game.soil_finish.get_shader_parameter("work_map_active"))
	for surface in winter_only:
		assert(not surface.get_shader_parameter("work_map_active"))
	game.paused = false
	seasons.get_child(4).pressed.emit()
	conditions.get_child(3).pressed.emit()
	game.weather.tick(160)
	game._process(0)
	if game.weather.snow <= 0.0 or not game.weather.snow_particles.emitting:
		printerr("New snow did not return after resuming from the rapid changes")
		quit(1)
		return false
	print("Rapid paused season changes clear snow and winter work while preserving mowing.")
	game.ground_work.sweep(strip, finish, Vector3.LEFT, Vector3.RIGHT, false)
	game.ground_work.sweep(strip, finish, Vector3.LEFT, Vector3.RIGHT, false, true)
	if not game.ground_work.winter_coverage_at(meadow).is_equal_approx(Vector2.ONE):
		printerr("Automatic season test could not stamp snow clearance and grit")
		quit(1)
		return false
	game.sole_marks.visible_instance_count = 1
	game.sole_cursor = 1
	game.snow_marks.visible_instance_count = 1
	game.snow_cursor = 1
	if not game.quay_railing_snow.any(func(cap: MeshInstance3D): return cap.visible):
		printerr("Automatic season test needs visible winter snow on the railings")
		quit(1)
		return false
	seasons.get_child(0).pressed.emit()
	game.weather.season_age = 1799.0
	game.weather.tick(1.0)
	game._process(0)
	if game.weather.season != 1 or game.weather.snow > 0.0 or game.weather.snow_particles.emitting \
			or game.ground_work.winter_coverage_at(meadow) != Vector2.ZERO \
			or game.ground_work.save_meadow() != saved_meadow \
			or ground.any(func(surface): return surface.get_shader_parameter("snow_cover") != 0.0):
		printerr("Automatic spring transition left winter conditions in the main scene")
		quit(1)
		return false
	if game.sole_marks.visible_instance_count != 0 or game.sole_cursor != 0 \
			or game.snow_marks.visible_instance_count != 0 or game.snow_cursor != 0 \
			or game.snow_track_finish.get_shader_parameter("snow_opacity") != 0.0 \
			or game.sole_finish.get_shader_parameter("snow_opacity") != 0.0 \
			or game.quay_railing_snow.any(func(cap: MeshInstance3D): return cap.visible) \
			or game.quay_railing_finishes.any(func(surface): return surface.get_shader_parameter("snow_cover") != 0.0):
		printerr("Automatic spring left snow marks or snow on the quay railings")
		quit(1)
		return false
	if not conditions.get_child(0).button_pressed or conditions.get_child(3).button_pressed:
		printerr("Automatic spring cleared snow but left the Snow setting selected")
		quit(1)
		return false
	print("Automatic spring clears winter effects in the main scene.")
	seasons.get_child(4).pressed.emit()
	conditions.get_child(3).pressed.emit()
	game.weather.tick(160)
	game._process(0)
	return true
