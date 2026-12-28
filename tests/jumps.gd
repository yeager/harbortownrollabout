extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	for group in ["north_bridge_deck", "south_bridge_deck"]:
		var decks := get_nodes_in_group(group)
		if decks.is_empty():
			printerr("Missing bridge deck: ", group)
			quit(1)
			return
		for deck: MeshInstance3D in decks:
			var bounds := deck.get_aabb()
			for fraction in [.25, .5, .75]:
				var top := deck.to_global(Vector3(lerpf(bounds.position.x,bounds.end.x,fraction),bounds.end.y,0))
				if absf(top.y - game._surface_height(top.x,top.z)) > .006:
					printerr("Visible bridge deck differs from the wheel-contact surface at ", top)
					quit(1)
					return
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	game._change_seat()
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.walker.position = Vector3(28, game._foot_height(28, 0), 0)
		game.weather.snow = 1.0 if alma else 0.0
		var initial_prints: int = game.sole_marks.visible_instance_count
		game.footstep.stop()
		game.sound_on = alma  # Vehicle engine toggle must not gate shoe sounds.
		game._unhandled_key_input(key)
		assert(game.footstep.playing and game.footstep.volume_db == -13.0)
		assert(game.footstep.pitch_scale > 1.1)
		assert(game.footstep.stream in (game.SNOW_STEPS if alma else game.DRY_STEPS))
		var peak := 0.0
		var impacts := 0
		game.footstep.stop()
		var takeoff: Vector3 = game.walker.position
		Input.action_press("ui_up")
		for frame in 60:
			if frame == 22:
				Input.action_release("ui_up")
			game._walk(1.0/60)
			var travel: Vector3 = game.walker.position - takeoff
			if frame == 20 and Vector2(travel.x, travel.z).length() < .2:
				printerr("The moving jump check needs horizontal movement")
				Input.action_release("ui_up")
				quit(1)
				return
			if game.footstep.playing:
				assert(game.walk_jump_left == 0)
				assert(game.footstep.stream in (game.SNOW_STEPS if alma else game.DRY_STEPS))
				if not is_equal_approx(game.footstep.volume_db, -10.0) or game.footstep.pitch_scale < .79 or game.footstep.pitch_scale > .87:
					printerr("Landing must have a stronger, lower-pitched impact than a walking step")
					Input.action_release("ui_up")
					quit(1)
					return
				impacts += 1
				game.footstep.stop()
			if game.walk_jump_left > 0:
				assert(game.sole_marks.visible_instance_count == initial_prints)
			if frame == 18:
				var gait = game.walker.get_meta("gait")
				for knee in gait.knees:
					assert(knee.get_bone_pose_rotation(1).get_angle() > .8)
			if frame == 12: game._unhandled_key_input(key)
			peak = maxf(peak, game.walker.position.y - game._foot_height(game.walker.position.x, game.walker.position.z))
			if frame == 39: assert(game.walk_jump_left == 0)
		assert(absf(peak-.5)<.01 and impacts == 1)
		assert(game.sole_marks.visible_instance_count == initial_prints + (2 if alma else 0))
	for building_name in ["Brandstationen", "AviationMuseum"]:
		var building: Node3D = game.get_node(building_name)
		var point := building.to_global(Vector3(0, 0, 4))
		point.y = game._foot_height(point.x, point.z)
		game.walker.global_position = point
		var footprints: int = game.sole_marks.visible_instance_count
		game.footstep.stop()
		game._unhandled_key_input(key)
		for frame in 60:
			game._walk(1.0 / 60.0)
		if not game.footstep.playing or game.footstep.stream not in game.DRY_STEPS or game.sole_marks.visible_instance_count != footprints:
			printerr("Landing must sound dry and leave no snow prints in ", building_name)
			quit(1)
			return
	var museum: Node3D = game.get_node("AviationMuseum")
	var threshold := museum.to_global(Vector3(0, 0, -8.7))
	threshold.y = game._foot_height(threshold.x, threshold.z)
	game.walker.global_position = threshold
	game.walker.rotation.y = PI / 2.0
	var threshold_prints: int = game.sole_marks.visible_instance_count
	game.footstep.stop()
	game._unhandled_key_input(key)
	for frame in 60:
		game._walk(1.0 / 60.0)
	if not game.footstep.playing or game.footstep.stream not in game.SNOW_STEPS or game.sole_marks.visible_instance_count != threshold_prints + 1:
		printerr("Landing across the hangar threshold should sound snowy and leave exactly one outdoor print")
		quit(1)
		return
	game._start_game()
	game.gentle_driving = false
	for direction: float in [-1, 1]:
		for approach_speed: float in [5, 18]:
			var crest: float = game.HIGH_BRIDGE_X[1 if direction > 0 else 2]
			var x := crest-direction*.2
			game.ambulance.position = Vector3(x, game._surface_height(x,-48), -48)
			game.ambulance.rotation.y = -direction*PI/2
			game.speed = approach_speed
			var peak := 0.0
			var impacts := 0
			for frame in 45:
				game._drive(1.0/60)
				var sound: AudioStreamPlayer = game.vehicle_audio.suspension
				if sound and sound.playing:
					assert(game.bridge_jump_left == 0 and peak > .15)
					impacts += 1
					sound.stop()
				var pos: Vector3 = game.ambulance.position
				peak = maxf(peak, pos.y-game._surface_height(pos.x,pos.z))
			assert(game.bridge_jump_left == 0)
			assert(impacts == (1 if approach_speed == 18 else 0))
			assert(peak < .001 if approach_speed == 5 else peak > .15 and peak < .4)
	var audio = game.vehicle_audio
	audio.touchdown(game, .2)
	assert(not audio.suspension.playing)
	audio.touchdown(game, 1.0)
	var soft: float = audio.suspension.volume_db
	audio.touchdown(game, 4.0)
	assert(audio.suspension.volume_db > soft)
	var original: int = game.vehicle_index
	game.vehicle_index = game.PUCH_DAKOTA
	audio.touchdown(game, 2.0)
	var small_gain: float = audio.suspension.volume_db
	var small_pitch: float = audio.suspension.pitch_scale
	game.vehicle_index = game.MONSTER_TRUCK
	audio.touchdown(game, 2.0)
	assert(audio.suspension.volume_db > small_gain and audio.suspension.pitch_scale < small_pitch)
	game.vehicle_index = original
	game.paused = true
	audio.update(game, .01)
	assert(not audio.suspension.playing)
	game.paused = false
	game.vehicle_index = game.POLICE_MOTORCYCLE
	game._load_vehicle_model()
	var shade: MeshInstance3D = game.motorcycle_contact
	assert(shade and shade.get_parent() == game.vehicle_model)
	assert(shade.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var fasteners := shade.get_parent().find_children("Windscreen mounting screw*", "MeshInstance3D", true, false)
	assert(fasteners.size() == 4)
	for screw: MeshInstance3D in fasteners:
		assert(screw.visible and screw.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	for wheel in game.player_wheels:
		var tyre := wheel.find_child("Road tire*", false, false) as MeshInstance3D
		assert(tyre and tyre.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	for direction: float in [-1, 1]:
		var crest: float = game.HIGH_BRIDGE_X[1 if direction > 0 else 2]
		var x := crest - direction * 2.0
		game.ambulance.position = Vector3(x, game._surface_height(x,-48), -48)
		game.ambulance.rotation.y = -direction * PI / 2
		game.speed = 18.0
		var airborne := false
		for frame in 50:
			game._drive(1.0 / 60)
			assert(shade.visible == (game.bridge_jump_left <= 0))
			if not shade.visible:
				airborne = true
				continue
			for wheel in game.player_wheels:
				var hub := shade.to_local(wheel.global_position)
				assert(absf(absf(hub.z) - .78) < .001 and absf(hub.x) < .001)
				var spot := shade.to_global(Vector3(0,0,hub.z))
				assert(absf(spot.y - game._surface_height(spot.x, spot.z)) < .012)
		assert(airborne and shade.visible)
	if not check_bridge_contact(game, 2) or not check_bridge_contact(game, game.QUATTRO) or not check_bridge_contact(game, 0):
		quit(1)
		return
	if not check_bridge_camera(game):
		quit(1)
		return
	assert(game.motorcycle_contact == null)
	print("Walking jumps, fast/slow bridge approaches, wheel contact and road camera clearance passed.")
	game._finish_quit()

func check_bridge_contact(game, vehicle_index: int) -> bool:
	game.vehicle_index = vehicle_index
	game._load_vehicle_model()
	if game.player_wheels.size() != 4:
		printerr("Bridge contact requires all four wheels for ", game.VEHICLE_NAMES_ALL[vehicle_index])
		return false
	var actor: Node3D = game.ambulance
	for bridge_z in [0.0, -48.0]:
		for direction in [-1.0, 1.0]:
			var lane_z: float = bridge_z + direction * 2.35
			actor.rotation.y = -direction * PI / 2.0
			for step in range(121):
				var x := lerpf(game.HIGH_BRIDGE_X.front(), game.HIGH_BRIDGE_X.back(), step / 120.0)
				actor.position = Vector3(x, game._surface_height(x, lane_z), lane_z)
				game._align_model_to_bridge(actor, game.vehicle_model, game.VEHICLE_WHEELBASES[vehicle_index], game.player_wheels)
				for wheel: Node3D in game.player_wheels:
					var center := wheel.global_position
					var grade: float = (game._bridge_rise(center.x + .01, lane_z) - game._bridge_rise(center.x - .01, lane_z)) / .02
					var contact := center - Vector3(-grade, 1.0, 0.0).normalized() * float(wheel.get_meta("radius"))
					var deviation := absf(contact.y - game._surface_height(contact.x, contact.z))
					if deviation > .025:
						printerr(game.VEHICLE_NAMES_ALL[vehicle_index], " wheel misses bridge pavement at ", contact, " by ", deviation, " m")
						return false
	return true

func check_bridge_camera(game) -> bool:
	var actor: Node3D = game.ambulance
	game.orbit_height = -1.8
	for vehicle in [0, game.PUCH_DAKOTA, game.MOWER]:
		game.vehicle_index = vehicle
		game._load_vehicle_model()
		for bridge_z in [0.0, -48.0]:
			for direction in [-1.0, 1.0]:
				actor.rotation.y = -direction * PI / 2.0
				for orbit in [0.0, PI, PI / 2.0, -PI / 2.0]:
					game.orbit_angle = orbit
					for step in range(241):
						var x := lerpf(45.0, 105.0, step / 240.0 if direction > 0 else 1.0 - step / 240.0)
						var lane_z: float = bridge_z + direction * 2.35
						actor.position = Vector3(x, game._surface_height(x, lane_z), lane_z)
						game._update_camera(1.0 / 60.0, step == 0)
						var eye: Vector3 = game.camera.global_position
						if eye.y < game._surface_height(eye.x, eye.z) + game.camera.near:
							printerr("Camera below road clearance for ", game.VEHICLE_NAMES_ALL[vehicle], " at ", eye)
							return false
	return true
