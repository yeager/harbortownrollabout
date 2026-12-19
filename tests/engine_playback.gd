extends SceneTree
const Game = preload("res://scripts/main.gd")
func _initialize() -> void:
	var audio := preload("res://scripts/vehicle_audio.gd").new()
	var checked := {}
	for i in Game.VEHICLE_SCENES_ALL.size():
		var profile := audio.profile(Game.VEHICLE_SCENES_ALL[i], i)
		var path: String = profile.engine
		if checked.has(path): continue
		checked[path] = true
		var stream := audio.loop(path)
		var frames := stream.loop_end
		assert(stream.format == AudioStreamWAV.FORMAT_16_BITS and not stream.stereo)
		var source := load(path) as AudioStreamWAV
		var pcm := source.data
		assert(frames * 2 == pcm.size() and stream.loop_begin == 0)
		var playback := stream.instantiate_playback()
		playback.start()
		var mixed := playback.mix_audio(AudioServer.get_mix_rate() / float(stream.mix_rate), frames * 2 + 32)
		playback.stop()
		assert(mixed.size() == frames * 2 + 32)
		# Account for the mixer's startup delay, including engines starting at zero.
		var offset := 0
		while offset < 32 and mixed[offset] == Vector2.ZERO:
			offset += 1
		var first := 0
		while first < frames and pcm.decode_s16(first * 2) == 0:
			first += 1
		offset -= first
		assert(offset >= 0 and offset < 32, path)
		for j in frames:
			var sample := mixed[offset + j]
			assert(sample == mixed[offset + j + frames], path)
			assert(absf(sample.x - pcm.decode_s16(j * 2) / 32767.0) < .00004, path)
	print("PASS: two complete source-matched loops for ", checked.size(), " road engine sounds")
	quit()
