extends RefCounted

static func save(samples: PackedVector2Array, path: String) -> Error:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = roundi(AudioServer.get_mix_rate())
	wav.stereo = true
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 4)
	for i in samples.size():
		pcm.encode_s16(i*4, roundi(samples[i].x*32767))
		pcm.encode_s16(i*4+2, roundi(samples[i].y*32767))
	wav.data = pcm
	return wav.save_to_wav(path)
