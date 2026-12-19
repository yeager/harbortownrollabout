extends SceneTree
## Exercise Godot's imported streams and the same loop points used in traffic.
const Game = preload("res://scripts/main.gd")

func _initialize() -> void:
	var audio := preload("res://scripts/vehicle_audio.gd").new()
	for path in [Game.AMBULANCE_SIREN, Game.FIRE_SIREN, Game.POLICE_SIREN]:
		var stream := audio.loop(path)
		var frames := stream.loop_end
		assert(stream.format == AudioStreamWAV.FORMAT_16_BITS and not stream.stereo)
		assert(stream.mix_rate == 24000 and frames >= 4 * stream.mix_rate)
		var pcm := stream.data
		assert(pcm.size() == (frames + 1) * 2 and stream.loop_begin == 0)
		var playback := stream.instantiate_playback()
		# Mix at source rate to isolate import and looping from output resampling.
		playback.start()
		var mixed := playback.mix_audio(AudioServer.get_mix_rate() / float(stream.mix_rate), frames * 2 + 32)
		playback.stop()
		assert(mixed.size() == frames * 2 + 32)
		var start := 0
		while start < 32 and mixed[start] == Vector2.ZERO:
			start += 1
		assert(start < 32)
		for i in frames:
			var sample := mixed[start + i]
			assert(sample == mixed[start + frames + i])
			assert(sample.x == sample.y and absf(sample.x - pcm.decode_s16(2 * i) / 32768.0) < .00004)
		print("PASS: ", path, " plays two matching cycles of ", frames, " frames")
	quit()
