extends RefCounted
## Write a bounded Motion JPEG and stereo PCM AVI. Owned by the recording thread.

var file: FileAccess
var destination := ""
var temporary := ""
var width := 0
var height := 0
var fps := 15
var rate := 48000
var frames := 0
var audio_frames := 0
var index: Array[Dictionary] = []
var pending_audio := PackedVector2Array()
var riff_size_at := 0
var movi_size_at := 0
var movi_start := 0
var frame_count_at := 0
var video_length_at := 0
var audio_length_at := 0
var error := ""
var last_jpeg := PackedByteArray()

func fourcc(value: String) -> void:
	file.store_buffer(value.to_ascii_buffer())

func begin(path: String, size: Vector2i, frame_rate: int, sample_rate: int) -> bool:
	destination = path
	temporary = path + ".part"
	width = size.x
	height = size.y
	fps = frame_rate
	rate = sample_rate
	if width < 2 or height < 2 or width > 1920 or height > 1080 or fps < 1 or rate < 8000:
		error = "Invalid clip format."
		return false
	file = FileAccess.open(temporary, FileAccess.WRITE)
	if not file:
		error = "The clip file could not be opened."
		return false
	fourcc("RIFF")
	riff_size_at = file.get_position()
	file.store_32(0)
	fourcc("AVI ")
	fourcc("LIST")
	var hdrl_size := file.get_position()
	file.store_32(0)
	fourcc("hdrl")
	fourcc("avih")
	file.store_32(56)
	file.store_32(roundi(1000000.0 / fps))
	file.store_32(0)
	file.store_32(0)
	file.store_32(0x10)
	frame_count_at = file.get_position()
	file.store_32(0)
	file.store_32(0)
	file.store_32(2)
	file.store_32(width * height * 3)
	file.store_32(width)
	file.store_32(height)
	for i in 4: file.store_32(0)
	fourcc("LIST")
	var video_list := file.get_position()
	file.store_32(0)
	fourcc("strl")
	fourcc("strh")
	file.store_32(56)
	fourcc("vids")
	fourcc("MJPG")
	file.store_32(0)
	file.store_16(0)
	file.store_16(0)
	file.store_32(0)
	file.store_32(1)
	file.store_32(fps)
	file.store_32(0)
	video_length_at = file.get_position()
	file.store_32(0)
	file.store_32(width * height * 3)
	file.store_32(0xffffffff)
	file.store_32(0)
	file.store_16(0)
	file.store_16(0)
	file.store_16(width)
	file.store_16(height)
	fourcc("strf")
	file.store_32(40)
	file.store_32(40)
	file.store_32(width)
	file.store_32(height)
	file.store_16(1)
	file.store_16(24)
	fourcc("MJPG")
	file.store_32(width * height * 3)
	for i in 4: file.store_32(0)
	patch_size(video_list)
	fourcc("LIST")
	var audio_list := file.get_position()
	file.store_32(0)
	fourcc("strl")
	fourcc("strh")
	file.store_32(56)
	fourcc("auds")
	file.store_32(0)
	file.store_32(0)
	file.store_16(0)
	file.store_16(0)
	file.store_32(0)
	file.store_32(4)
	file.store_32(rate * 4)
	file.store_32(0)
	audio_length_at = file.get_position()
	file.store_32(0)
	file.store_32(rate * 4 / fps)
	file.store_32(0xffffffff)
	file.store_32(4)
	for i in 4: file.store_16(0)
	fourcc("strf")
	file.store_32(16)
	file.store_16(1)
	file.store_16(2)
	file.store_32(rate)
	file.store_32(rate * 4)
	file.store_16(4)
	file.store_16(16)
	patch_size(audio_list)
	patch_size(hdrl_size)
	fourcc("LIST")
	movi_size_at = file.get_position()
	file.store_32(0)
	movi_start = file.get_position()
	fourcc("movi")
	return true

func patch_size(offset: int) -> void:
	var end := file.get_position()
	file.seek(offset)
	file.store_32(end - offset - 4)
	file.seek(end)

func chunk(kind: String, data: PackedByteArray, flags: int) -> void:
	var offset := file.get_position() - movi_start
	fourcc(kind)
	file.store_32(data.size())
	file.store_buffer(data)
	if data.size() % 2: file.store_8(0)
	index.append({"kind":kind, "flags":flags, "offset":offset, "size":data.size()})

func append(image: Image, repeat: int, audio: PackedVector2Array) -> bool:
	if not file or repeat <= 0 or frames + repeat > fps * 30:
		error = "Invalid clip frame count."
		return false
	if image.is_empty():
		error = "The clip frame was empty."
		return false
	if image.get_size() != Vector2i(width, height):
		image.resize(width, height, Image.INTERPOLATE_BILINEAR)
	var jpeg := image.save_jpg_to_buffer(.78)
	if jpeg.is_empty():
		error = "The clip frame could not be encoded."
		return false
	last_jpeg = jpeg
	return repeat_last(repeat, audio)

func write_audio(count: int) -> void:
	if count <= 0: return
	var bytes := PackedByteArray()
	bytes.resize(count * 4)
	for i in count:
		var sample := pending_audio[i].clamp(Vector2(-1, -1), Vector2.ONE)
		bytes.encode_s16(i * 4, roundi(sample.x * 32767))
		bytes.encode_s16(i * 4 + 2, roundi(sample.y * 32767))
	chunk("01wb", bytes, 0)
	audio_frames += count
	pending_audio = pending_audio.slice(count)

func finish() -> bool:
	if not file: return false
	if frames == 0:
		error = "No clip frames were captured."
	else:
		var missing := floori(float(frames) * rate / fps) - audio_frames
		if missing > 0:
			pending_audio.resize(missing)
			write_audio(missing)
		patch_size(movi_size_at)
		fourcc("idx1")
		file.store_32(index.size() * 16)
		for entry: Dictionary in index:
			fourcc(entry.kind)
			file.store_32(entry.flags)
			file.store_32(entry.offset)
			file.store_32(entry.size)
		var end := file.get_position()
		for entry: Array in [[riff_size_at, end - 8], [frame_count_at, frames],
				[video_length_at, frames], [audio_length_at, audio_frames]]:
			file.seek(entry[0])
			file.store_32(entry[1])
		file.flush()
		if file.get_error() != OK: error = "The clip could not be written."
	file.close()
	file = null
	if error.is_empty() and DirAccess.rename_absolute(temporary, destination) == OK:
		return true
	if error.is_empty(): error = "The clip could not be moved into place."
	DirAccess.remove_absolute(temporary)
	return false

func repeat_last(count: int, audio: PackedVector2Array) -> bool:
	pending_audio.append_array(audio)
	if count == 0: return true
	if last_jpeg.is_empty() or count < 0 or frames + count > fps * 30:
		error = "Invalid repeated clip frames."
		return false
	for i in count:
		chunk("00dc", last_jpeg, 0x10)
		frames += 1
		var required := floori(float(frames) * rate / fps) - audio_frames
		write_audio(mini(required, pending_audio.size()))
	return file.get_error() == OK
