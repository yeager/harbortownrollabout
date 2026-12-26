extends SceneTree
## Validate the AVI container, timing and bounded frame count without a display.

const Writer := preload("res://scripts/clip_avi_writer.gd")

func _initialize() -> void:
	var directory := OS.get_user_data_dir()
	assert(DirAccess.make_dir_recursive_absolute(directory) == OK)
	var path := directory.path_join("harbortown-clip-test.avi")
	var writer := Writer.new()
	assert(writer.begin(path, Vector2i(160, 90), 15, 48000))
	for frame in 30:
		var image := Image.create(160, 90, false, Image.FORMAT_RGB8)
		image.fill(Color.from_hsv(float(frame) / 30.0, .8, .8))
		var audio := PackedVector2Array()
		audio.resize(3200)
		for sample in audio.size():
			var value := sin(TAU * 440.0 * (frame * 3200 + sample) / 48000.0) * .2
			audio[sample] = Vector2(value, value)
		assert(writer.append(image, 1, audio))
	assert(not writer.append(Image.create(2, 2, false, Image.FORMAT_RGB8), 421, PackedVector2Array()))
	writer.error = ""
	assert(writer.finish())
	assert(writer.frames == 30 and writer.audio_frames == 96000)
	assert(FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".part"))
	var file := FileAccess.open(path, FileAccess.READ)
	assert(file.get_buffer(4).get_string_from_ascii() == "RIFF")
	assert(file.get_32() == file.get_length() - 8)
	assert(file.get_buffer(4).get_string_from_ascii() == "AVI ")
	file.close()
	print("GAMEPLAY_CLIP_AVI_PASS ", path)
	quit()
