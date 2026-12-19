extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.walker.show()
	game.listener.reparent(game.walker, false)
	game.listener.position = Vector3.UP * 1.5
	game.listener.make_current()
	game.sound_on = false  # Vehicle engine and siren controls must not mute walking jobs.
	game.boule_match_finished = true
	var owner: Node3D = game.boule_players[0]
	game.walker.global_position = owner.global_position
	game._update_thermos()
	assert(game.thermos_stage == game.FootQuest.SEARCHING and not game.flask_sound.playing)
	game.shepherd.hide()
	game.komodo.show()
	game.walker.global_position = game.komodo.get_parent_node_3d().global_position
	game._update_pet_jobs()
	assert(game.pet_stages[1] == game.FootQuest.SEARCHING and not game.mat_sound.playing)
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	await create_timer(.3).timeout
	var bus := AudioServer.get_bus_index("Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 3.0
	AudioServer.add_bus_effect(bus, tap)
	var samples := PackedVector2Array()
	var wallet: int = game.wallet
	for clip in ["flask_pickup", "flask_return", "picnic_mat", "rabbit_pickup", "rabbit_counter", "trainer_pickup", "trainer_return"]:
		var cue: AudioStreamPlayer3D = game.flask_sound
		if clip.begins_with("trainer_"):
			cue = game.trainer_sound
			game.shops.inside = -1
			var pickup: bool = clip == "trainer_pickup"
			if pickup:
				# The walk here normally outlasts the shopkeeper’s reply.
				while game.greeting_voice.playing:
					await process_frame
				await create_timer(.4).timeout
				tap.clear_buffer()
				game.shoe_quest = game.FootQuest.SEARCHING
				game.lost_shoe.show()
				game.walker.global_position = game.lost_shoe.global_position
			else:
				game.walker.global_position = game.shoe_owner.global_position + Vector3.RIGHT
			await physics_frame
			await physics_frame
			game._update_shoe_quest(0)
			assert(cue.global_position.is_equal_approx(game.walker.global_position if pickup else game.returned_trainer.global_position))
		elif clip.begins_with("rabbit_"):
			cue = game.rabbit_sound
			var pickup: bool = clip == "rabbit_pickup"
			if pickup:
				game.walker.global_position = game.lost_figurine.global_position
			else:
				game.shops.inside = 5
				game.walker.global_position = game.boutique_owner.global_position + Vector3.FORWARD * 1.6
			await physics_frame
			await physics_frame
			game._update_lost_figurine()
			assert(cue.get_parent() == game.lost_figurine)
			assert((game.walker if pickup else game.shops).is_ancestor_of(cue))
			assert(game.figurine_stage == (game.FootQuest.RETURNING if pickup else game.FootQuest.FINISHED))
		elif clip == "picnic_mat":
			cue = game.mat_sound
			game.walker.global_position = game.lizard_mat.global_position
			await physics_frame
			await physics_frame
			game._update_pet_jobs()
			assert(game.lizard_mat.visible and cue.get_parent() == game.lizard_mat)
		else:
			var pickup: bool = clip == "flask_pickup"
			game.walker.global_position = game.thermos.global_position if pickup else owner.global_position + Vector3.RIGHT
			await physics_frame
			await physics_frame
			game._update_thermos()
			assert(cue.get_parent() == game.thermos)
			assert((game.walker if pickup else owner).is_ancestor_of(cue))
		assert(cue.playing and cue.stream.resource_path.ends_with(clip + ".wav"))
		await create_timer(1.05).timeout
		var frames := tap.get_buffer(tap.get_frames_available())
		var peak := 0.0
		for frame in frames:
			peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		print(clip, " peak dBFS ", linear_to_db(peak))
		assert(peak > .001 and peak < 1 and not cue.playing)
		samples.append_array(frames)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	game._place_lost_figurine()
	game._update_lost_figurine()
	assert(not game.rabbit_sound.playing)
	game._place_thermos()
	game._update_thermos()
	game._update_pet_jobs()
	assert(game.wallet == wallet + 30 and not game.flask_sound.playing and not game.mat_sound.playing)
	if "--save-preview" in OS.get_cmdline_user_args():
		var result := preload("res://tests/audio_preview.gd").save(samples, "user://items.wav")
		assert(result == OK)
	game._finish_quit(false, 0)
