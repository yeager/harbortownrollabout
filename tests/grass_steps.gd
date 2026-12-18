extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var audio = game.vehicle_audio
	var original: Transform3D = game.ambulance.transform
	game.road_contact_speed = 8.0
	game.ambulance.position = Vector3(-30, 0, 2)
	game.ambulance.rotation.y = PI*.5
	audio.update(game, .15)
	assert(audio.terrain_share == Vector2.ZERO)
	var grass_at := Vector3.ZERO
	var grass := false
	var mixed := false
	var gravel := false
	var gravel_spot := Vector3.INF
	for x in range(-48, 48, 2):
		for z in range(8, 70):
			game.ambulance.position = Vector3(x, -.2, z)
			audio.update(game, .15)
			if audio.terrain_share.x > 0.0:
				assert(audio.grass_roll.playing)
				if audio.terrain_share.x == 1.0:
					grass = true
					grass_at = game.ambulance.position
				mixed = mixed or audio.terrain_share.x < 1.0
			if grass and mixed:
				break
		if grass and mixed:
			break
	for area: AABB in game.gravel_surfaces:
		game.ambulance.position = area.get_center()
		audio.update(game, .15)
		if audio.terrain_share.y > 0.0:
			gravel = audio.gravel_roll.playing
			gravel_spot = area.get_center()
			gravel_spot.y = game._foot_height(gravel_spot.x, gravel_spot.z)
			if not game._gravel_at_surface(gravel_spot):
				gravel = false
				continue
			break
	print("Tyre contacts: grass ", grass, " partial ", mixed, " gravel ", gravel)
	assert(grass and mixed and gravel)
	game.road_contact_snow = 1.0
	audio.update(game, .15)
	assert(not audio.gravel_roll.playing and not audio.grass_roll.playing)
	game.road_contact_snow = 0.0
	if "--save-preview" in OS.get_cmdline_user_args():
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 7.0
		var slot := AudioServer.get_bus_effect_count(0)
		AudioServer.add_bus_effect(0, capture)
		game.weather.wet = 0.0
		var gravel_at: Vector3 = game.ambulance.position
		for point in [Vector3(-30, 0, 2), grass_at, gravel_at]:
			game.ambulance.position = point
			audio._update_road_roll(game, 12.0, .5)
			print("Grass and gravel fractions ", audio.terrain_share)
			await create_timer(1.7).timeout
		var frames := capture.get_buffer(capture.get_frames_available())
		assert(capture.get_discarded_frames() == 0)
		assert(preload("res://tests/audio_preview.gd").save(frames, "user://terrain.wav") == OK)
		AudioServer.remove_bus_effect(0, slot)
	game.road_contact_speed = 0.0
	audio.update(game, .15)
	assert(not audio.grass_roll.playing and not audio.gravel_roll.playing)
	game.ambulance.transform = original
	game._change_seat()
	game.weather.snow = 0.0
	var valid := true
	var spot := Vector3.INF
	for x in range(-48, 48, 2):
		for z in range(8, 70, 2):
			if game._grass_underfoot(Vector3(x, -.2, z)) and game._grass_underfoot(Vector3(x, -.2, z+1)):
				spot = Vector3(x, -.2, z+.5)
				break
		if spot.is_finite():
			break
	if not spot.is_finite():
		printerr("No grass found")
		game._finish_quit(false, 1)
		return
	print("Grass at ", spot)
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.walker.position = spot
		game.walker.rotation.y = 0
		var contacts := 0
		for frame in 150:
			var before: AudioStream = game.footstep.stream
			game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
			if game.footstep.stream != before:
				contacts += 1
				valid = valid and game.footstep.stream in game.GRASS_STEPS
		print("Grass contacts ", contacts, " Alma ", alma)
		game.walker.position = gravel_spot
		var gravel_contacts := 0
		for frame in 150:
			var previous: AudioStream = game.footstep.stream
			game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
			if game.footstep.stream != previous:
				gravel_contacts += 1
				valid = valid and game.footstep.stream in game.GRAVEL_STEPS
		print("Gravel contacts ", gravel_contacts, " Alma ", alma)
		valid = valid and gravel_contacts >= 3
		valid = valid and contacts >= 3
	game._play_footstep(false, 1.0, true, gravel_spot)
	valid = valid and game.footstep.stream in game.GRAVEL_STEPS
	game._play_footstep(true, .5, false, gravel_spot)
	valid = valid and game.footstep.stream in game.SNOW_STEPS
	game._play_footstep(true, .5, false, spot)
	valid = valid and game.footstep.stream in game.SNOW_STEPS
	game._play_footstep(false, 1.0, true, spot)
	valid = valid and game.footstep.stream in game.GRASS_STEPS
	game._play_footstep(false, .5, false, Vector3(28, game._foot_height(28, 0), 0))
	valid = valid and game.footstep.stream in game.DRY_STEPS
	print("Grass step checks ", valid)
	game._finish_quit(false, int(not valid))
