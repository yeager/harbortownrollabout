extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	var pump: AudioStreamPlayer3D = game.loader_hydraulics
	game.set_process(false)
	game.set_physics_process(false)
	game.allow_red_lights = true
	game.speed = 2.0
	game._help_at_target()
	var adapter = game.dumper_vehicle
	assert(not adapter.tipping)
	game.speed = 0.0
	var audio = game.vehicle_audio
	audio.update(game, .05)
	adapter.rig.pose(.3, 0)
	audio.update(game, .05)
	var steering: AudioStreamPlayer3D = audio.steering_pump
	assert(steering.playing and not pump.playing)
	var quiet := steering.volume_db
	adapter.rig.pose(1.8, 0)
	audio.update(game, .05)
	assert(steering.volume_db > quiet)
	audio.update(game, .05)
	assert(not steering.playing)
	adapter.rig.pose(.3, 0)
	audio.update(game, .05)
	assert(steering.playing)
	game.paused = true
	audio.update(game, .05)
	assert(not steering.playing)
	adapter.rig.pose(0, 0)
	game.paused = false
	audio.update(game, .05)
	assert(not steering.playing)
	game._refresh_dispatch()
	assert(game.phone.town_activity.visible and not game.phone.town_activity.disabled)
	var rest: Transform3D = adapter.rig.roles.tip.transform
	var pivot: Transform3D = adapter.rig.roles.tip.global_transform
	var overhead := pivot * AABB(Vector3(-.2, 3.5, 3.1), Vector3(.4,.1,.2))
	var rear := pivot * AABB(Vector3(-.1,-.95,-.75), Vector3(.2,.2,.2))
	var beside := pivot * AABB(Vector3(2.2,1.0,1.0), Vector3(.1,5.0,.1))
	for obstacle in [overhead, rear]:
		game.building_bounds.append(obstacle)
		assert(game._dumper_bed_clear(0,0))
		game._help_at_target()
		assert(not adapter.tipping and adapter.rig.roles.tip.transform.is_equal_approx(rest))
		assert(not pump.playing)
		game.building_bounds.pop_back()
	game.building_bounds.append(beside)
	assert(game._dumper_bed_clear(0,69))
	game.building_bounds.pop_back()
	for cycle in 2:
		if cycle == 0: game._help_at_target()
		else: game.phone.town_activity.pressed.emit()
		assert(adapter.tipping)
		if cycle == 0:
			game.building_bounds.append(overhead)
			game._advance_dumper_tip(6.0)
			assert(adapter.tip_time == 0 and adapter.tipping)
			game.building_bounds.pop_back()
		var low := 0.0
		for i in 120:
			if cycle == 0 and i == 15:
				game.building_bounds.append(overhead)
				for frame in 40: game._process(.05)
				var held: float = adapter.tip_time
				assert(held >= .75 and held < 2.75)
				var stopped: Transform3D = adapter.rig.roles.tip.transform
				game._process(.05)
				assert(not pump.playing)
				assert(adapter.tip_time == held and stopped.is_equal_approx(adapter.rig.roles.tip.transform))
				game.building_bounds.pop_back()
			if cycle == 0 and (i+1)*.05 <= adapter.tip_time + .00001: continue
			game._process(.05)
			if i == 2:
				low = pump.global_position.y
			if i == 27:
				assert(pump.global_position.y > low + .2)
				assert(absf(game.vehicle_model.to_local(pump.global_position).x) < .05)
				assert(pump.playing and pump.pitch_scale > .95)
			if i in [57, 59, 62]:
				assert(not pump.playing, "Pump must stop while the bed holds at the top")
			if i == 91:
				assert(pump.playing and pump.pitch_scale <= .81)
			if i == 59:
				game.building_bounds.append(overhead)
				game._advance_dumper_tip(3.0)
				assert(is_equal_approx(adapter.tip_time, 3.0))
				game.building_bounds.pop_back()
				assert(adapter.rig.tip_degrees == 69.0)
				assert(not adapter.rig.roles.tip.transform.is_equal_approx(rest))
				if cycle == 0 and "--capture" in OS.get_cmdline_user_args():
					game.camera.global_position = game.ambulance.to_global(Vector3(15,6,6))
					game.camera.look_at(game.ambulance.position + Vector3.UP*4)
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("ax40-tip.png"))
		assert(not adapter.tipping and adapter.rig.roles.tip.transform.is_equal_approx(rest))
		assert(not pump.playing)
	print("AX40_TIP PASS")
	game._finish_quit(false)
