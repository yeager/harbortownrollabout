extends RefCounted

static func create(source: AudioStreamWAV) -> AudioStreamWAV:
	var stream := source.duplicate() as AudioStreamWAV
	stream.loop_begin = 0
	stream.loop_end = roundi(source.get_length() * source.mix_rate)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	# Godot NG can mix the inclusive boundary before wrapping. Keep one
	# complete frame outside the loop, preserving both channels in stereo.
	if stream.format == AudioStreamWAV.FORMAT_16_BITS:
		var pcm := source.data
		pcm.append_array(pcm.slice(0, 4 if stream.stereo else 2))
		stream.data = pcm
	return stream
