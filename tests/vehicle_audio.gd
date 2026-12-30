extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start_button.pressed.emit()
	var audio = game.vehicle_audio
	var new_drives := {
		game.GRAND_TOURER: "grand_tourer_v12",
		game.STAINLESS_COUPE: "stainless_coupe_v6",
		game.TUK_TUK: "tuk_tuk_single",
		game.PERFORMANCE_4X4: "performance_4x4_v8",
		game.MOTOCROSS: "motocross_single",
		game.TRAIL_BUGGY: "trail_buggy_twin",
		game.MUSCLE_COUPE: "muscle_coupe_v8",
		game.CLASSIC_PICKUP: "classic_pickup_v8",
		game.TRAIL_SUV: "trail_suv_v6",
	}
	var count := 0
	var road_horns: Dictionary[String, int] = {}
	for index in game.VEHICLE_SCENES_ALL.size():
		game.vehicle_index=index
		game._load_vehicle_model()
		if index in [0, game.HARLY, game.MINI_CABRIO, game.TUK_TUK, game.MOTOCROSS, game.TRAIL_BUGGY]:
			game.cockpit_view = true
			audio.update(game, .05)
			if index == 0:
				assert(audio.street_loss_db > 0.0 and audio.street_loss_db < 8.0)
			audio.update(game, .2)
			assert(is_equal_approx(audio.street_loss_db, 8.0 if index == 0 else 0.0))
			game.cockpit_view = false
			audio.update(game, .2)
			assert(is_zero_approx(audio.street_loss_db))
		game.speed=5
		game.sound_on=true
		audio.update(game,.1)
		var player: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
		assert(player.playing,"Missing player motor at index "+str(index))
		assert(player.bus==&"Engines")
		var expected_attenuation := AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE if index == game.PORSJE_917 else AudioStreamPlayer3D.ATTENUATION_DISABLED
		assert(player.attenuation_model == expected_attenuation)
		var profile = audio.profile(game.VEHICLE_SCENES_ALL[index],index)
		var preview: AudioStream = game._vehicle_preview_stream(index)
		var siren: String = game._siren_path(index)
		if siren.is_empty():
			assert(preview == audio.loop(profile.engine), "Preview must use the driving engine for " + profile.variant)
		else:
			assert(preview == audio.loop(siren) and preview != player.stream,
				"Emergency preview must play the siren separately from the engine")
		var horn_path: String = profile.horn
		if index == game.HARLY:
			assert(profile.engine == "res://audio/harly_twin.wav" and player.stream == audio.loop(profile.engine))
			assert(horn_path == "res://audio/horn_harly.wav")
		if new_drives.has(index):
			assert(profile.engine == "res://audio/%s.wav" % new_drives[index])
			assert(player.stream == audio.loop(profile.engine))
			assert(horn_path == "res://audio/horn_%s.wav" % profile.variant)
		if index == game.AIRSTRIM:
			assert(road_horns.get(horn_path, -1) == game.MATREX, "The same motorhome must keep its horn when towing")
		elif index == game.SANDCAT:
			assert(road_horns.get(horn_path, -1) == game.DAM_PICKUP,
				"The pickup-based armored vehicle keeps the pickup-type horn")
		else:
			assert(not road_horns.has(horn_path), "Unexpected shared horn on " + profile.variant)
			road_horns[horn_path] = index
		game._honk()
		assert(game.horn.playing and game.horn.stream.resource_path == profile.horn,
			"The vehicle horn command must play the assigned sound at index " + str(index))
		if not siren.is_empty():
			game.siren_player.pitch_scale = .78
			game._update_siren()
			assert(game.siren_player.playing and game.siren_player.bus == &"Traffic and radio", profile.variant)
			assert(game.siren_player.pitch_scale == 1.0 and game.siren_player.stream == preview)
			game.paused = true
			assert(not game.horn.playing and not game.siren_player.playing and not player.playing)
			game.paused = false
			game._update_siren()
			assert(game.siren_player.playing and not game.horn.playing)
		game.horn.stop()
		assert(player.stream.resource_path.is_empty() or player.stream is AudioStreamWAV)
		assert(player.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
		assert(profile.power_kw>0)
		assert(audio.MODEL_POWER_KW.has(profile.variant),"Vehicle still uses a generic power rating: " + profile.variant)
		count+=1
	assert(road_horns.size() == game.VEHICLE_SCENES_ALL.size() - 2)
	game.vehicle_index = game.SANDCAT
	game._update_siren()
	game._honk()
	assert(game.siren_player.playing and game.horn.playing)
	game.mode = "menu"
	assert(not game.siren_player.playing and not game.horn.playing)
	game.sound_on = false
	for index: int in [game.ELECTRIC_SEDAN, game.PORSJE_917, 0]:
		game.vehicle_index = index
		game._preview_sound()
		var preview_profile: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[index], index)
		var gain := -1.0 if index == 0 else -1.0 + float(preview_profile.engine_gain_db)
		assert(game.siren_player.playing and is_equal_approx(game.siren_player.volume_db, gain))
		assert(game.siren_player.stream == game._vehicle_preview_stream(index))
		assert(not game.sound_on)
		game._preview_sound()
		assert(not game.siren_player.playing and not game.sound_on)
	game._on_vehicle_selected(game.PORSJE_917)
	game._preview_sound()
	assert(game.siren_player.playing)
	game._on_vehicle_selected(game.ELECTRIC_SEDAN)
	assert(not game.siren_player.playing)
	game.sound_on = true
	game._preview_sound()
	assert(game.siren_player.playing)
	game.start_button.pressed.emit()
	assert(game.mode == "playing" and not game.siren_player.playing and game.sound_on)
	game.speed = 5.0
	var electric_engines: Array[String] = []
	for vehicle_id: int in [game.ELECTRIC_SEDAN, game.SYBERTRAK, game.SHOPPER]:
		game.vehicle_index = vehicle_id
		audio.update(game, .1)
		var data: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[vehicle_id], vehicle_id)
		var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
		assert(data.engine not in electric_engines and motor.stream == audio.loop(data.engine))
		electric_engines.append(data.engine)
	var work_variants: Array[String] = []
	for pair in [[37,27500.0],[38,13200.0],[39,16400.0],[40,8900.0],[41,14000.0],[42,31000.0],[52,6600.0]]:
		var data = audio.profile(game.VEHICLE_SCENES_ALL[pair[0]],pair[0])
		assert(data.mass==pair[1],"Wrong mass for shared-scene variant")
		assert(data.variant not in work_variants,"Shared scene lost vehicle identity")
		work_variants.append(data.variant)
	assert(audio.profile(game.VEHICLE_SCENES_ALL[37],37).horn!=audio.profile(game.VEHICLE_SCENES_ALL[38],38).horn,"Milling machine and marking truck need different horns")
	var container_profile: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.HOOKLIFT_TRUCK], game.HOOKLIFT_TRUCK)
	var recovery_profile: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.HEAVY_RECOVERY], game.HEAVY_RECOVERY)
	assert(container_profile.engine.ends_with("hooklift_truck_recorded_engine.wav"))
	assert(recovery_profile.engine.ends_with("heavy_recovery_recorded_engine.wav"))
	assert(container_profile.mass < recovery_profile.mass and container_profile.power_kw < recovery_profile.power_kw)
	assert(audio.pitch(recovery_profile, 8.0) < audio.pitch(container_profile, 8.0))
	assert(audio.pitch(container_profile, 8.0, game.hooklift_jobs.PAYLOAD) < audio.pitch(container_profile, 8.0))
	var converted_car: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.A_TRACTOR], game.A_TRACTOR)
	assert(converted_car.kind == "car" and converted_car.engine.ends_with("volvo_241_recorded_engine.wav"),
		"The converted road car should use a period passenger car engine")
	assert(converted_car.horn.ends_with("horn_a_traktor.wav"))
	var multum: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.MULTUM], game.MULTUM)
	var family_estate: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.FAMILY_ESTATE], game.FAMILY_ESTATE)
	assert(multum.engine.ends_with("kadett_recorded_engine.wav") and multum.horn.ends_with("horn_multum.wav"))
	assert(family_estate.engine.ends_with("mini_recorded_engine.wav") and family_estate.horn.ends_with("horn_family_estate.wav"))
	var maybar: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.MAYBAR], game.MAYBAR)
	assert(maybar.engine.ends_with("maybar_recorded_engine.wav") and maybar.horn.ends_with("horn_merseda_maybar.wav"))
	var gullwing: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.GULLWING], game.GULLWING)
	assert(gullwing.engine.ends_with("gullwing_recorded_engine.wav") and gullwing.horn.ends_with("horn_gullwing.wav"))
	var continentale: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.CONTINENTALE], game.CONTINENTALE)
	assert(continentale.engine == gullwing.engine and continentale.horn.ends_with("horn_luxury_car.wav"))
	assert(continentale.mass != gullwing.mass and continentale.power_kw != gullwing.power_kw)
	var willis: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.WILLIS_JIP], game.WILLIS_JIP)
	assert(willis.engine.ends_with("willis_jip_recorded_engine.wav") and willis.horn.ends_with("horn_classic_jeep.wav"))
	var rally: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.QUATTRO], game.QUATTRO)
	assert(rally.engine.ends_with("rally_coupe_recorded_engine.wav") and rally.horn.ends_with("horn_rally_coupe.wav"))
	var track: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.PORSCHE], game.PORSCHE)
	assert(track.engine.ends_with("track_coupe_recorded_engine.wav") and track.horn.ends_with("horn_track_coupe.wav"))
	var sport_sedan: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.SPORT_SEDAN], game.SPORT_SEDAN)
	assert(sport_sedan.engine.ends_with("sport_sedan_recorded_engine.wav") and sport_sedan.horn.ends_with("horn_sport_sedan.wav"))
	var aventaro: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.AVENTARO], game.AVENTARO)
	assert(aventaro.engine.ends_with("aventaro_recorded_engine.wav") and aventaro.horn.ends_with("horn_aventaro.wav"))
	var civilian_suv: Dictionary = audio.profile("luxury_suv")
	for variant in ["traffic_suv_blue", "traffic_suv_silver"]:
		var traffic_suv: Dictionary = audio.profile(variant)
		assert(traffic_suv.engine == civilian_suv.engine and traffic_suv.engine.ends_with("bwm_y5_recorded_engine.wav"))
		assert(traffic_suv.power_kw == 190.0)
	var pickup: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.DAM_PICKUP], game.DAM_PICKUP)
	var g20: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.CHEVRAY_G20], game.CHEVRAY_G20)
	assert(pickup.engine == g20.engine and pickup.engine.ends_with("chevray_g20_recorded_engine.wav"))
	assert(pickup.horn.ends_with("horn_pickup.wav") and pickup.horn != g20.horn)
	assert(pickup.mass != g20.mass and pickup.power_kw != g20.power_kw)
	var fire_profile: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[2], 2)
	var paver_profile: Dictionary = audio.profile("asphalt_paver")
	assert(fire_profile.engine == container_profile.engine and fire_profile.engine != paver_profile.engine,
		"Road trucks without a dedicated recording should use a recorded road diesel")
	var blower: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.SNOW_BLOWER], game.SNOW_BLOWER)
	var loader: Dictionary = audio.profile("wheel_loader")
	assert(blower.engine == loader.engine and blower.engine.ends_with("wheel_loader_recorded_engine.wav"))
	assert(blower.horn.ends_with("horn_snow_blower.wav") and blower.horn != loader.horn)
	var mill_profile: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.ROAD_MILL], game.ROAD_MILL)
	assert(paver_profile.engine.ends_with("crawler_excavator_diesel.wav") and mill_profile.engine == paver_profile.engine,
		"Tracked construction vehicles should use the recorded crawler diesel when a model recording is unavailable")
	for vehicle in [game.FOOD_TRUCK, game.MATREX, game.AIRSTRIM]:
		assert(audio.profile(game.VEHICLE_SCENES_ALL[vehicle], vehicle).engine.ends_with("sprintera_recorded_engine.wav"))
	assert(audio.profile("ambulance").engine.ends_with("service_van_diesel.wav"),
		"Vans without a dedicated recording should use the recorded van diesel")
	game.vehicle_index=0
	game.sound_on=false
	game._update_siren()
	audio.update(game,.1)
	assert(game.ambulance.get_meta("motor_player").playing,"Siren off must not silence ambulance engine")
	assert(not game.siren_player.playing)
	game.paused=true
	audio.update(game,.1)
	assert(not game.ambulance.get_meta("motor_player").playing)
	for item in game.traffic_data: assert(not item.has("motor_player") or not item.motor_player.playing)
	game.paused=false
	game.vehicle_index=3
	game.sound_on=false
	audio.update(game,.1)
	assert(not game.ambulance.get_meta("motor_player").playing,"Respect engine sound setting")
	game.sound_on = true
	game.speed = 0.0
	game.road_engine_load = 0.0
	audio.update(game, .1)
	var idle_motor := game.ambulance.get_meta("motor_player") as AudioStreamPlayer3D
	assert(idle_motor.playing)
	var running_loop := idle_motor.get_stream_playback()
	var ordinary_idle_gain := idle_motor.volume_db
	var ordinary_idle_pitch := idle_motor.pitch_scale
	game.speed = 6.0
	game.road_engine_load = .5
	audio.update(game, .5)
	assert(idle_motor.get_stream_playback() == running_loop and idle_motor.volume_db > ordinary_idle_gain and idle_motor.pitch_scale > ordinary_idle_pitch)
	game.speed = 0.0
	game.road_engine_load = 0.0
	audio.update(game, 1.0)
	assert(idle_motor.get_stream_playback() == running_loop and absf(ordinary_idle_gain - idle_motor.volume_db) < .02)
	game.vehicle_index = game.ELECTRIC_SEDAN
	audio.update(game, .1)
	assert(not idle_motor.playing, "Electric vehicles should be quiet at rest")
	game.vehicle_index = game.PORSJE_917
	audio.update(game, .1)
	var racing_motor := game.ambulance.get_meta("motor_player") as AudioStreamPlayer3D
	assert(racing_motor.playing and is_equal_approx(racing_motor.pitch_scale, .85))
	var idle_stream := racing_motor.stream
	var idle_gain := racing_motor.volume_db
	game.speed = 5.0
	audio.update(game, .1)
	assert(racing_motor.playing and racing_motor.stream == idle_stream)
	assert(racing_motor.pitch_scale > .85 and racing_motor.volume_db > idle_gain)
	for boundary in [80.0, 135.0, 190.0, 250.0]:
		game.speed = (boundary - 1.0) / 3.6
		audio.update(game, 1.0)
		var high_pitch := racing_motor.pitch_scale
		game.speed = (boundary + 1.0) / 3.6
		audio.update(game, 1.0)
		assert(audio.racing_shift.playing and racing_motor.pitch_scale < high_pitch)
		var up_pitch: float = audio.racing_shift.pitch_scale
		audio.racing_shift.stop()
		game.speed = (boundary - 2.0) / 3.6
		audio.update(game, 1.0)
		assert(not audio.racing_shift.playing and racing_motor.pitch_scale < high_pitch)
		game.speed = (boundary - 7.0) / 3.6
		audio.update(game, 1.0)
		assert(audio.racing_shift.playing and audio.racing_shift.pitch_scale < up_pitch)
		game.speed = (boundary + 2.0) / 3.6
		audio.update(game, .1)
	game.paused = true
	audio.update(game, .1)
	assert(not audio.racing_shift.playing)
	game.paused = false
	audio.update(game, .1)
	assert(not audio.racing_shift.playing and audio.racing_gear == 4)
	game.speed = 0.0
	audio.update(game, 1.0)
	assert(racing_motor.playing and absf(racing_motor.volume_db - idle_gain) < .01)
	game.sound_on = false
	audio.update(game, .1)
	assert(not racing_motor.playing, "The motor sound control must silence the idle")
	game.sound_on = true
	game.walker.show()
	audio.update(game, .1)
	assert(not racing_motor.playing, "The racing idle must stop when the player leaves the car")
	game.walker.hide()
	game.vehicle_index = 3
	var balanced: Array[String] = []
	var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	for path in game.VEHICLE_SCENES_ALL:
		var data = audio.profile(path)
		if data.engine in balanced: continue
		balanced.append(data.engine)
		audio._drive(motor,data,5.0,0.0,true,.1,false,1.0)
		var stream := motor.stream as AudioStreamWAV
		var source := FileAccess.get_file_as_bytes(data.engine)
		var cursor := 12
		var pcm := PackedByteArray()
		while cursor+8<=source.size():
			var size := source.decode_u32(cursor+4)
			if source.slice(cursor,cursor+4).get_string_from_ascii()=="data":
				pcm=source.slice(cursor+8,cursor+8+size)
				break
			cursor+=8+size+(size%2)
		assert(not pcm.is_empty())
		var sum := 0.0
		var samples := 0
		for offset in range(0,pcm.size()-1,34):
			var value := float(pcm.decode_s16(offset))/32768.0
			sum+=value*value
			samples+=1
		var level := linear_to_db(sqrt(sum/samples))+motor.volume_db
		var expected := -38.92 if data.kind=="electric" else -31.92
		# Both performance vehicles gain another 2 dB at full load.
		if data.variant=="porsje_917": expected=-24.92
		if data.variant=="monster_truck": expected+=2.0
		assert(absf(level-expected)<.6,"Unbalanced motor source: "+data.engine+" at "+str(level))
	var cyclists := 0
	var motorized := 0
	var traffic_origins: Array[Vector3] = []
	assert(game.tram.road_cars.size() == 4)
	var tested_traffic: Array[Dictionary] = game.traffic_data + game.tram.road_cars
	for item in tested_traffic:
		item.actor.show()
		traffic_origins.append(item.actor.global_position)
		item.actor.global_position = game.listener.global_position + Vector3.RIGHT * 10.0
		item.speed=4
	audio.update(game,.1)
	assert(game.listener.is_current() and game.listener.doppler_tracking == AudioListener3D.DOPPLER_TRACKING_IDLE_STEP)
	for item in tested_traffic:
		if item.motor_profile.motorized:
			assert(item.motor_player.playing)
			assert(item.motor_player.attenuation_model==AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE)
			assert(item.motor_player.doppler_tracking == AudioStreamPlayer3D.DOPPLER_TRACKING_IDLE_STEP)
			motorized+=1
		else:
			assert(not item.has("motor_player"), "Bicycle must not allocate an engine player")
			if item.get("pedals"):
				cyclists += 1
				var chain: AudioStreamPlayer3D = item.chain_sound
				assert(chain.playing and chain.get_parent() == item.actor)
				assert(is_equal_approx(chain.pitch_scale, 4.0 / item.pedals.METRES_PER_TURN))
				item.speed = 2.0
				audio.update(game, .1)
				assert(is_equal_approx(chain.pitch_scale, 2.0 / item.pedals.METRES_PER_TURN))
				var brake: AudioStreamPlayer3D = item.bike_brake
				assert(brake.playing and brake.get_parent() == item.actor)
				brake.stop()
				item.speed = .5
				audio.update(game, .1)
				assert(not brake.playing, "Only one chirp per slowdown")
				item.speed = 4.0
				audio.update(game, .1)
				item.speed = 3.9
				audio.update(game, .1)
				assert(not brake.playing)
				item.speed = 2.0
				audio.update(game, .1)
				assert(brake.playing)
				item.actor.global_position += Vector3.RIGHT * 18
				audio.update(game, .1)
				assert(not chain.playing and not brake.playing)
				item.actor.global_position -= Vector3.RIGHT * 18
				audio.update(game, .1)
				assert(chain.playing)
	assert(cyclists == 2)
	for item in game.tram.road_cars:
		assert(item.motor_player.stream == audio.loop(audio.profile(item.model.scene_file_path).engine))
	var boulevard_car: Dictionary = game.tram.road_cars[0]
	var saved_wet: float = game.weather.wet
	var saved_snow: float = game.weather.snow
	game.weather.wet = 1.0
	game.weather.snow = 0.0
	audio.update(game, .1)
	var spray: AudioStreamPlayer3D = boulevard_car.tyre_spray
	assert(spray.playing and spray.get_parent() == boulevard_car.actor)
	var slow_spray := spray.volume_db
	boulevard_car.speed = 9.0
	audio.update(game, .1)
	assert(spray.volume_db > slow_spray + 6.0)
	boulevard_car.speed = 4.0
	game.weather.snow = .5
	audio.update(game, .1)
	assert(not spray.playing)
	var crunch: AudioStreamPlayer3D = boulevard_car.tyre_snow
	assert(crunch.playing and crunch.stream == audio.loop("res://audio/tire_snow.wav"))
	var full_snow := crunch.volume_db
	var tyres: Array[Node3D] = boulevard_car.wheels
	var width := Vector3.RIGHT * .3
	for wheel in tyres:
		var pose := Transform3D(Basis.IDENTITY, wheel.global_position)
		game.ground_work.sweep(pose.translated(Vector3.FORWARD*.3), pose.translated(Vector3.BACK*.3), -width, width, false)
		audio.update(game, .1)
		if wheel == tyres.front():
			assert(crunch.playing and crunch.volume_db < full_snow and spray.playing)
	assert(not crunch.playing and spray.playing)
	game.weather.snow = 0.0
	game.weather.wet = 0.0
	audio.update(game, .1)
	assert(not spray.playing)
	game.weather.wet = .5
	audio.update(game, .1)
	assert(spray.playing and absf(spray.volume_db - slow_spray + 6.02) < .1)
	boulevard_car.actor.hide()
	audio.update(game, .1)
	assert(not spray.playing)
	assert(not boulevard_car.motor_player.playing, "Hidden traffic must stop its motor")
	boulevard_car.actor.show()
	audio.update(game, .1)
	assert(boulevard_car.motor_player.playing, "Traffic must resume when visible and nearby")
	audio.update(game, 1.0)
	var outside_db: float = boulevard_car.motor_player.volume_db
	var patrol: Node3D = game.street_sweeper.vehicle
	var patrol_origin := patrol.global_position
	var bristle: Node3D = game.street_sweeper.brushes[0]
	var bristle_pose := bristle.transform
	patrol.global_position = game.listener.global_position + Vector3.RIGHT * 5.0
	var horn_levels := {}
	for item in game.traffic_data:
		horn_levels[item.horn] = item.horn.volume_db
		item.horn.play()
	var shop_index: int = game.shops.inside
	game.shops.inside = 0
	bristle.rotate_y(.2)
	audio.update(game, .1)
	for horn in horn_levels:
		assert(horn.playing and is_equal_approx(horn.volume_db, horn_levels[horn] - 4.8))
	assert(is_equal_approx(audio.patrol_brush_audio.volume_db, -22.8))
	assert(boulevard_car.motor_player.volume_db < outside_db and boulevard_car.motor_player.volume_db > outside_db - 12.0)
	bristle.rotate_y(.2)
	patrol.global_position.x += 1.0
	audio.update(game, 1.0)
	var patrol_motor: AudioStreamPlayer3D = patrol.get_meta("special_motor_player")
	for horn in horn_levels:
		assert(is_equal_approx(horn.volume_db, horn_levels[horn] - 12.0))
		horn.stop()
	var inside_motor_db := patrol_motor.volume_db
	assert(audio.patrol_brush_audio.playing and is_equal_approx(audio.patrol_brush_audio.volume_db, -30.0))
	assert(absf(boulevard_car.motor_player.volume_db - outside_db + 12.0) < .1)
	game.shops.inside = shop_index
	bristle.rotate_y(.2)
	patrol.global_position.x += 1.0
	audio.update(game, 1.0)
	assert(absf(patrol_motor.volume_db - inside_motor_db - 12.0) < .1)
	assert(is_equal_approx(audio.patrol_brush_audio.volume_db, -18.0))
	bristle.transform = bristle_pose
	patrol.global_position = patrol_origin
	assert(absf(boulevard_car.motor_player.volume_db - outside_db) < .1)
	for horn in horn_levels:
		assert(absf(horn.volume_db - horn_levels[horn]) < .001)
	var fire_brakes := false
	for item in tested_traffic:
		item.speed = 4.0
	audio.update(game, .1)
	for item in tested_traffic:
		item.speed = 0.0
	audio.update(game, .1)
	for item in tested_traffic:
		if not item.motor_profile.motorized:
			assert(not item.has("stop_sound"))
			continue
		var stop_sound: AudioStreamPlayer3D = item.stop_sound
		assert(stop_sound.playing and stop_sound.get_parent() == item.actor)
		if item.motor_profile.variant == "brandbil":
			assert(stop_sound.stream.resource_path == "res://audio/air_brake_release.wav")
			fire_brakes = true
	assert(fire_brakes)
	assert(boulevard_car.stop_sound.stream.resource_path == "res://audio/traffic_stop.wav")
	var traffic_brake_levels := {}
	var bicycle_brakes := 0
	for item in tested_traffic:
		if item.has("stop_sound"):
			traffic_brake_levels[item.stop_sound] = item.stop_sound.volume_db
		elif item.has("bike_brake"):
			item.bike_brake.volume_db = -15.0
			item.bike_brake.play()
			traffic_brake_levels[item.bike_brake] = -15.0
			bicycle_brakes += 1
	assert(bicycle_brakes > 0)
	game.shops.inside = 0
	audio.update(game, .25)
	for source in traffic_brake_levels:
		assert(source.playing and is_equal_approx(source.volume_db, traffic_brake_levels[source] - 12.0))
	game.shops.inside = shop_index
	audio.update(game, .25)
	for source in traffic_brake_levels:
		assert(is_equal_approx(source.volume_db, traffic_brake_levels[source]))
	boulevard_car.actor.global_position += Vector3.RIGHT * 15.0
	audio.update(game, .1)
	assert(not boulevard_car.stop_sound.playing and boulevard_car.motor_player.playing)
	boulevard_car.speed = 4.0
	audio.update(game, .1)
	boulevard_car.actor.global_position -= Vector3.RIGHT * 15.0
	boulevard_car.speed = 0.0
	audio.update(game, .1)
	assert(not boulevard_car.stop_sound.playing, "A distant stop must not replay on approach")
	boulevard_car.speed = .8
	audio.update(game, .1)
	boulevard_car.speed = 0.0
	audio.update(game, .1)
	assert(not boulevard_car.stop_sound.playing, "Creeping in a queue must not retrigger brakes")
	game.paused = true
	audio.update(game, .1)
	for item in tested_traffic:
		assert(not item.has("motor_player") or not item.motor_player.playing, "Traffic motors must stop on pause")
		assert(not item.has("stop_sound") or not item.stop_sound.playing)
		assert(not item.has("chain_sound") or not item.chain_sound.playing)
		assert(not item.has("tyre_spray") or not item.tyre_spray.playing)
	game.paused = false
	audio.update(game, .1)
	assert(boulevard_car.motor_player.playing, "Boulevard traffic must resume after pause")
	for item in tested_traffic:
		item.speed = 0.0
	audio.update(game, 1.0)
	for item in tested_traffic:
		assert(not item.has("stop_sound") or not item.stop_sound.playing)
		assert(not item.has("chain_sound") or not item.chain_sound.playing)
		assert(not item.has("tyre_spray") or not item.tyre_spray.playing)
		var should_idle: bool = item.motor_profile.motorized and item.motor_profile.kind != "electric"
		assert((item.has("motor_player") and item.motor_player.playing) == should_idle,
			"Only combustion traffic should idle at rest")
		item.actor.global_position += Vector3.RIGHT * 100.0
	audio.update(game, .1)
	for index in tested_traffic.size():
		var item: Dictionary = tested_traffic[index]
		assert(not item.has("motor_player") or not item.motor_player.playing,
			"Traffic beyond the engine's audible range must stop playback")
		item.actor.global_position = traffic_origins[index]
	game.weather.wet = saved_wet
	game.weather.snow = saved_snow
	var light = audio.profile("res://vehicles/classic_fastback.glb")
	var heavy = audio.profile("res://vehicles/heavy_recovery.glb")
	assert(audio.pitch(heavy,5)<audio.pitch(light,5))
	assert(audio.pitch(heavy,5,12000)<audio.pitch(heavy,5,0))
	assert(audio.pitch(light,15)>audio.pitch(light,5))
	assert(audio.profile("res://vehicles/tipper.glb").horn!=audio.profile("res://vehicles/luxury_suv.glb").horn)
	assert(audio.profile("res://vehicles/wheel_loader.glb").horn!=audio.profile("res://vehicles/farm_tractor.glb").horn)
	var motorcycle: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.POLICE_MOTORCYCLE], game.POLICE_MOTORCYCLE)
	var moped: Dictionary = audio.profile(game.VEHICLE_SCENES_ALL[game.PUCH_DAKOTA], game.PUCH_DAKOTA)
	assert(motorcycle.engine != moped.engine and motorcycle.horn != moped.horn)
	game.vehicle_index = game.POLICE_MOTORCYCLE
	game.sound_on = false
	game.speed = 5.0
	audio.update(game, .1)
	assert(motor.playing and motor.stream == audio.loop(motorcycle.engine), "Muting the siren must keep the motorcycle's motor running")
	var approach: Vector2 = game._depot_bay(game.POLICE_MOTORCYCLE)
	game.mode = "menu"
	game._on_vehicle_selected(game.POLICE_MOTORCYCLE)
	game.start_button.pressed.emit()
	assert(Vector2(game.ambulance.position.x, game.ambulance.position.z).is_equal_approx(approach))
	game.speed = 22.0
	game.road_contact_speed = 0.0
	audio.update(game, .1)
	assert(not audio.rider_wind or not audio.rider_wind.playing)
	game.road_contact_speed = 8.0
	audio.update(game, .1)
	var wind: AudioStreamPlayer = audio.rider_wind
	assert(wind.playing and wind.stream.stereo and wind.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var breeze := wind.volume_db
	game.road_contact_speed = 22.0
	audio.update(game, 1.0)
	assert(wind.volume_db > breeze and wind.volume_db <= -18.0)
	game.paused = true
	audio.update(game, .1)
	assert(not wind.playing)
	game.paused = false
	audio.update(game, .1)
	assert(wind.playing)
	game.road_contact_speed = 0.0
	audio.update(game, .1)
	assert(not wind.playing)
	print("PASS: stereo rider wind follows measured travel, stops at rest and on pause")
	game.speed = 5.0
	Input.action_press("ui_down")
	game._drive(1.0 / 60.0)
	Input.action_release("ui_down")
	assert(audio.road_brake.playing and audio.road_brake.stream == audio.loop("res://audio/disc_brake.wav"))
	game._drive(1.0 / 60.0)
	assert(not audio.road_brake.playing)
	game.speed = 8.0
	game._draw_skid(game.ambulance.transform, 0.0)
	assert(game.tire_player.playing and game.tire_player.stream == audio.loop("res://audio/tire_narrow_scrub.wav"))
	_check_scrub_position(game)
	game._draw_skid(game.ambulance.transform, .6)
	assert(game.tire_player.stream == audio.loop("res://audio/tire_slush.wav"))
	game._end_skid()
	assert(not game.tire_player.playing)
	game.mode = "menu"
	game._on_vehicle_selected(game.BUS)
	game.start_button.pressed.emit()
	game.road_contact_speed = 22.0
	audio.update(game, .1)
	assert(not audio.rider_wind.playing)
	game.speed = 5.0
	Input.action_press("ui_down")
	game._drive(1.0 / 60.0)
	Input.action_release("ui_down")
	assert(audio.air_brake_armed and not audio.road_brake.playing)
	game._drive(1.0 / 60.0)
	assert(not audio.air_brake_armed and audio.road_brake.playing)
	assert(audio.road_brake.stream.resource_path == "res://audio/air_brake_release.wav")
	var bus_pose: Transform3D = game.ambulance.transform
	var brake_levels := PackedFloat32Array()
	for frequency: float in [30.0, 60.0, 120.0]:
		game.ambulance.transform = bus_pose
		game.speed = 12.0
		Input.action_press("ui_down")
		game._drive(1.0 / frequency)
		Input.action_release("ui_down")
		assert(audio.road_brake.playing and audio.road_brake.stream == audio.loop(audio.TRUCK_SERVICE_BRAKE))
		brake_levels.append(audio.road_brake.volume_db)
	assert(absf(brake_levels[0] - brake_levels[2]) < .25, "Brake volume must follow deceleration per second.")
	audio.road_brake_sound(game, true, 5.0, 1.8)
	assert(audio.air_brake_armed and not audio.road_brake.playing)
	audio.road_brake_sound(game, false, 4.9, 0.0)
	assert(audio.road_brake.playing and audio.road_brake.stream.resource_path == "res://audio/air_brake_release.wav")
	game.paused = true
	audio.update(game, .1)
	assert(not audio.road_brake.playing)
	game.paused = false
	game.speed = 10.0
	game._draw_skid(game.ambulance.transform, 0.0)
	assert(game.tire_player.stream == audio.loop("res://audio/tire_heavy_scrub.wav"))
	_check_scrub_position(game)
	game._draw_skid(game.ambulance.transform, .6)
	assert(game.tire_player.stream == audio.loop("res://audio/tire_slush.wav"))
	game._end_skid()
	assert(not game.tire_player.playing)
	game.mode = "menu"
	game._on_vehicle_selected(3)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	audio.update(game, .016)
	game.street_puddles.player.play()
	game.street_puddles.cooldown = .26
	game.vehicle_index = game.REFUSE
	audio.road_brake_sound(game, true, 5.0, 6.0)
	assert(not game.street_puddles.player.playing and game.street_puddles.cooldown == 0.0)
	audio.road_brake_sound(game, false, 4.9, 0.0)
	assert(audio.road_brake.playing and audio.road_brake.stream.resource_path == "res://audio/refuse_air_brake_release.wav")
	game.vehicle_index = 3
	var grade_positions: Array[Vector2] = [Vector2(-30, 2.35), Vector2(57.5, 2.35)]
	var levels: Array[float] = []
	for point in grade_positions:
		game.ambulance.position = Vector3(point.x, game._surface_height(point.x, point.y), point.y)
		game.ambulance.rotation.y = -PI / 2.0
		game.speed = 5.0
		game.sound_on = true
		audio.stop_driver_motor(game.ambulance)
		Input.action_press("ui_up", .5)
		game._drive(1.0 / 60.0)
		Input.action_release("ui_up")
		audio.update(game, .1)
		assert(motor.playing)
		levels.append(motor.volume_db)
	assert(game.road_engine_grade > .1 and levels[1] > levels[0] + .6, "Climbing under equal throttle must be audibly louder")
	Input.action_release("ui_up")
	game._drive(1.0 / 60.0)
	audio.update(game, .25)
	assert(is_zero_approx(game.road_engine_grade) and motor.volume_db < levels[0], "Coasting must ease off the engine even on the ramp")
	print("PASS: road engine responds to gas and road grade, uphill gain ", snappedf(levels[1] - levels[0], .01), " dB")
	game.ambulance.position = Vector3(-30.0, game._surface_height(-30.0, 2.35), 2.35)
	game.ambulance.rotation.y = -PI / 2.0
	game.weather.wet = 0.0
	game.weather.snow = 0.0
	game.speed = 4.0
	game._drive(1.0 / 60.0)
	audio.update(game, 1.0)
	assert(audio.road_roll.playing and not audio.road_spray.playing)
	var slow_gain: float = audio.road_roll.volume_db
	var rolling_playback: AudioStreamPlayback = audio.road_roll.get_stream_playback()
	game.weather.wet = .9
	game.speed = 12.0
	game._drive(1.0 / 60.0)
	audio.update(game, 1.0)
	assert(audio.road_roll.volume_db > slow_gain + 5.0 and audio.road_spray.playing)
	assert(audio.road_roll.get_stream_playback() == rolling_playback, "Wet roads should add spray without restarting the tyre loop")
	var wet_gain: float = audio.road_roll.volume_db
	game.paused = true
	audio.update(game, 0.0)
	assert(not audio.road_roll.playing and not audio.road_spray.playing)
	game.paused = false
	audio.update(game, .1)
	assert(audio.road_roll.playing and audio.road_spray.playing)
	game.weather.snow = 1.0
	game.speed = 12.0
	game._drive(1.0 / 60.0)
	audio.update(game, 1.0)
	assert(audio.road_roll.volume_db < wet_gain - 4.0 and not audio.road_spray.playing)
	assert(audio.road_snow.playing and audio.road_snow.stream == audio.loop("res://audio/tire_snow.wav"))
	var full_gain: float = audio.road_snow.volume_db
	var full_pitch: float = audio.road_snow.pitch_scale
	game.road_contact_snow = .25
	audio.update(game, 1.0)
	assert(audio.road_snow.volume_db < full_gain - 5 and audio.road_spray.playing)
	game.road_contact_speed = 2.0
	audio.update(game, 1.0)
	assert(audio.road_snow.pitch_scale < full_pitch)
	game.road_contact_snow = 0
	audio.update(game, .1)
	assert(not audio.road_snow.playing)
	game.road_contact_snow = 1
	audio.update(game, .1)
	assert(audio.road_snow.playing)
	game.speed = 0.0
	game._drive(1.0 / 60.0)
	audio.update(game, .1)
	assert(not audio.road_roll.playing and not audio.road_spray.playing)
	assert(not audio.road_snow.playing)
	print("PASS: tyre roll follows measured road speed, with spray in rain and muffling on snow")
	var road_vehicle: int = game.vehicle_index
	for index: int in [game.SNOWMOBILE, game.BULLDOZER, game.ROAD_MILL, game.PAVER]:
		game.vehicle_index = index
		game.road_contact_speed = 1.0
		audio.update(game, .1)
		assert(not audio.road_snow.playing)
		assert(audio.track_roll.playing)
		var track_path := "snowmobile_track_roll" if index == game.SNOWMOBILE else "crawler_track_roll"
		assert(audio.track_roll.stream == audio.loop("res://audio/" + track_path + ".wav"))
		var track_pitch: float = audio.track_roll.pitch_scale
		game.road_contact_speed = 8.0
		audio.update(game, .1)
		assert(not audio.road_roll.playing and not audio.road_spray.playing,
			"Tracked vehicles must not play road tyre sounds")
		assert(audio.track_roll.pitch_scale > track_pitch)
		game.paused = true
		audio.update(game, 0.0)
		assert(not audio.track_roll.playing)
		game.paused = false
	game.vehicle_index = road_vehicle
	game.road_contact_speed = 0.0
	var previous_sound: bool = game.sound_on
	game.sound_on = true
	for car in [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.GULLWING, game.WILLIS_JIP,
			game.QUATTRO, game.TURBO_86, game.PORSJE_917]:
		game.vehicle_index = car
		game.speed = -1.0
		game.road_contact_speed = 1.0
		audio.update(game, .1)
		var gear: AudioStreamPlayer = audio.reverse_gear
		assert(gear.playing and gear.bus == &"Engines", str(car))
		var low := gear.pitch_scale
		var quiet := gear.volume_db
		game.speed = -5.0
		game.road_contact_speed = 5.0
		audio.update(game, .25)
		assert(gear.pitch_scale > low and gear.volume_db > quiet)
		game.road_contact_speed = 0.0
		audio.update(game, .1)
		assert(not gear.playing)
		game.road_contact_speed = 2.0
		game.speed = 2.0
		audio.update(game, .1)
		assert(not gear.playing)
	game.speed = -2.0
	audio.update(game, .1)
	assert(audio.reverse_gear.playing)
	game.paused = true
	audio.update(game, 0)
	assert(not audio.reverse_gear.playing)
	game.paused = false
	game.sound_on = false
	audio.update(game, .1)
	assert(not audio.reverse_gear.playing)
	game.sound_on = true
	for other in [game.BUS, game.RECOVERY, game.HARLY, game.ELECTRIC_SEDAN]:
		game.vehicle_index = other
		audio.update(game, .1)
		assert(not audio.reverse_gear.playing)
	game.sound_on = previous_sound
	print("PASS: seven reverse gears follow measured motion and stay separate from warning tones")
	var forward_tones: Array[float] = []
	for vehicle: int in [game.ELECTRIC_SEDAN, game.SYBERTRAK]:
		game.vehicle_index = vehicle
		game.speed = 2.0
		game.road_contact_speed = 2.0
		audio.update(game, .1)
		var alert: AudioStreamPlayer3D = audio.electric_alert
		assert(alert.playing and alert.position.z < 0 and alert.stream == audio.loop("res://audio/electric_low_speed_alert.wav"))
		forward_tones.append(alert.pitch_scale)
		game.speed = -2.0
		audio.update(game, .1)
		assert(alert.playing and alert.position.z > 0 and alert.stream == audio.loop("res://audio/electric_reverse_alert.wav"))
		game.speed = 9.0
		game.road_contact_speed = 9.0
		audio.update(game, .1)
		assert(not alert.playing)
		game.speed = 0.0
		game.road_contact_speed = 0.0
		audio.update(game, .1)
		assert(not alert.playing)
	assert(forward_tones[1] < forward_tones[0])
	game.vehicle_index = game.SYBERTRAK
	game.speed = 1.0
	game.road_contact_speed = 1.0
	audio.update(game, .1)
	assert(audio.electric_alert.playing)
	game.paused = true
	audio.update(game, 0.0)
	assert(not audio.electric_alert.playing)
	print("PASS: separate low-speed electric sounds, direction, fadeout, stop and pause")
	game.paused = false
	game.calm_mode = false
	game.steady_player_lights = false
	game.steering = -1.0
	game._update_traffic(0.0)
	var relay: AudioStreamPlayer = audio.indicator_click
	assert(relay.playing and relay.stream.resource_path == "res://audio/indicator_relay_on.wav")
	game._update_traffic(.41)
	assert(relay.playing and relay.stream.resource_path == "res://audio/indicator_relay_off.wav")
	relay.stop()
	game._update_traffic(.1)
	assert(not relay.playing, "The relay should click only when the lamp changes phase")
	game.steady_player_lights = true
	game._update_traffic(0.0)
	assert(relay.playing and relay.stream.resource_path == "res://audio/indicator_relay_on.wav")
	relay.stop()
	game._update_traffic(.8)
	assert(not relay.playing, "Steady indicators should not produce repeated clicks")
	game.steering = 0.0
	game._update_traffic(0.0)
	assert(not relay.playing)
	print("PASS: relay clicks are synchronized with the driver's indicators and quiet in steady mode")
	print("PASS: motorcycle exhaust and horn, disc braking, air-brake release and surface-specific scrub")
	print("PASS: ",count," player engines/horns, ",motorized," traffic engines, siren separation, pause/mute/stationary and mass/power/load tuning")
	game._finish_quit(false)

func _check_scrub_position(game: Node3D) -> void:
	var center := Vector3.ZERO
	for wheel in game.rear_tire_contacts:
		center += game.ambulance.to_global(wheel)
	assert(game.tire_player is AudioStreamPlayer3D)
	assert(game.tire_player.global_position.is_equal_approx(center / game.rear_tire_contacts.size()))
