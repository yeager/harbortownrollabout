extends SceneTree

func _initialize() -> void:
	for name in ["street_rain", "roof_rain", "fountain_water", "medical_helicopter_rotor",
			"police_helicopter_rotor", "grit_spreader", "excavator_hydraulics", "outboard", "police_boat_outboards",
			"police_boat_wash", "motorboat_wash", "hull_wave", "ferry_marine_diesel",
			"ferry_propeller_wash", "tram_rolling", "tram_crossing_warning"]:
		var source := load("res://audio/%s.wav" % name) as AudioStreamWAV
		var pcm := source.data
		var loop := preload("res://scripts/audio_loop.gd").create(source)
		var frames := loop.loop_end
		var stride := 4 if loop.stereo else 2
		assert(loop.format == AudioStreamWAV.FORMAT_16_BITS and frames * stride == pcm.size(), name)
		var player := loop.instantiate_playback()
		player.start()
		var mixed := player.mix_audio(AudioServer.get_mix_rate() / float(loop.mix_rate), frames + 128)
		player.stop()
		assert(mixed.size() == frames + 128, name)
		# Find the mixer's delay before the first nonzero source frame.
		var offset := 0
		while offset < 32 and mixed[offset] == Vector2.ZERO:
			offset += 1
		var first := 0
		while first < frames and _frame(pcm, first, stride) == Vector2.ZERO:
			first += 1
		offset -= first
		assert(offset >= 0 and offset < 32, name)
		for j in range(-64, 64):
			var expected := _frame(pcm, posmod(j, frames), stride)
			assert(mixed[frames + offset + j].distance_to(expected) < .00006, name)
		print("PASS: ", name, " wraps at frame ", frames)
	quit()

func _frame(pcm: PackedByteArray, index: int, stride: int) -> Vector2:
	var left := pcm.decode_s16(index * stride)
	return Vector2(left, pcm.decode_s16(index * stride + 2) if stride == 4 else left) / 32767.0
