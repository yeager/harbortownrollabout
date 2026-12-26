extends Node
## Capture the viewport at a bounded rate. Only the worker encodes and writes files.

signal finished(result: Dictionary)

const Writer := preload("res://scripts/clip_avi_writer.gd")
const FPS := 15
const MAX_SECONDS := 30
const MAX_QUEUED_IMAGES := 2

var recording := false
var stopping := false
var viewport: Viewport
var source_size := Vector2i.ZERO
var output_size := Vector2i.ZERO
var destination := ""
var started_usec := 0
var sample_rate := 48000
var scheduled := 0
var pending_draw := false
var audio_capture: AudioEffectCapture
var pending_audio := PackedVector2Array()
var audio_buffer := PackedVector2Array()
var audio_worker := Thread.new()
var audio_mutex := Mutex.new()
var audio_running := false
var audio_samples_read := 0
var worker := Thread.new()
var mutex := Mutex.new()
var wake := Semaphore.new()
var queue: Array[Dictionary] = []
var worker_error := ""

static func clips_folder() -> String:
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pictures.is_empty() or not pictures.is_absolute_path():
		pictures = OS.get_user_data_dir()
	return pictures.path_join("Harbortown Rollabout").path_join("Clips")

func start(view: Viewport, folder := "") -> Dictionary:
	if recording or stopping or worker.is_started():
		return {"ok": false, "error": "A clip is already recording."}
	if DisplayServer.get_name() == "headless" or not is_instance_valid(view):
		return {"ok": false, "error": "The game view is unavailable."}
	var directory := folder if not folder.is_empty() else clips_folder()
	if not directory.is_absolute_path() or DirAccess.make_dir_recursive_absolute(directory) != OK:
		return {"ok": false, "error": "The clip folder could not be created."}
	source_size = Vector2i(view.get_visible_rect().size)
	if source_size.x < 2 or source_size.y < 2:
		return {"ok": false, "error": "The game view is unavailable."}
	var scale := minf(1.0, minf(960.0 / source_size.x, 540.0 / source_size.y))
	output_size = Vector2i(maxi(2, int(source_size.x * scale) / 2 * 2),
		maxi(2, int(source_size.y * scale) / 2 * 2))
	viewport = view
	sample_rate = roundi(AudioServer.get_mix_rate())
	audio_capture = AudioEffectCapture.new()
	audio_capture.buffer_length = 2.0
	AudioServer.add_bus_effect(0, audio_capture)
	audio_buffer.clear()
	audio_samples_read = 0
	audio_running = true
	audio_worker = Thread.new()
	if audio_worker.start(_read_audio) != OK:
		audio_running = false
		_remove_audio_capture()
		return {"ok": false, "error": "The clip audio reader could not start."}
	destination = directory.path_join("harbortown-%d-%d.avi" % [
		Time.get_unix_time_from_system(), Time.get_ticks_usec() % 1000000])
	scheduled = 0
	pending_audio.clear()
	queue.clear()
	worker_error = ""
	worker = Thread.new()
	wake = Semaphore.new()
	if worker.start(_encode) != OK:
		_stop_audio_reader()
		_remove_audio_capture()
		return {"ok": false, "error": "The clip encoder could not start."}
	started_usec = Time.get_ticks_usec()
	recording = true
	stopping = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	return {"ok": true}

func _remove_audio_capture() -> void:
	if audio_capture == null: return
	for index in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, index) == audio_capture:
			AudioServer.remove_bus_effect(0, index)
			break
	audio_capture = null

func _drain_audio() -> void:
	audio_mutex.lock()
	pending_audio.append_array(audio_buffer)
	audio_buffer = PackedVector2Array()
	audio_mutex.unlock()

func _read_audio() -> void:
	# AudioEffectCapture uses a single-consumer ring buffer. Drain it independently
	# of rendering so a slow frame cannot overflow the audio buffer.
	while true:
		audio_mutex.lock()
		var running := audio_running
		audio_mutex.unlock()
		if not running: return
		var available := audio_capture.get_frames_available()
		if available > 0:
			var data := audio_capture.get_buffer(available)
			var keep := mini(data.size(), sample_rate * MAX_SECONDS - audio_samples_read)
			audio_mutex.lock()
			if keep > 0:
				audio_buffer.append_array(data.slice(0, keep))
				audio_samples_read += keep
			audio_mutex.unlock()
		OS.delay_msec(10)

func _stop_audio_reader() -> void:
	audio_mutex.lock()
	audio_running = false
	audio_mutex.unlock()
	if audio_worker.is_started(): audio_worker.wait_to_finish()
	# The reader has stopped, so the main thread can consume the remaining frames.
	_drain_audio()
	if audio_capture != null:
		var available := audio_capture.get_frames_available()
		if available > 0:
			var data := audio_capture.get_buffer(available)
			pending_audio.append_array(data.slice(0, maxi(0, sample_rate * MAX_SECONDS - audio_samples_read)))

func _process(_delta: float) -> void:
	if recording:
		_drain_audio()
		if audio_capture != null and audio_capture.get_discarded_frames() > 0:
			_stop_with_error("Audio was lost while recording the clip.")
			return
		if not worker.is_alive() or get_tree().paused or not is_instance_valid(viewport):
			stop()
			return
		var elapsed := (Time.get_ticks_usec() - started_usec) / 1000000.0
		if elapsed >= MAX_SECONDS:
			stop()
			return
		var desired := mini(FPS * MAX_SECONDS, floori(elapsed * FPS) + 1)
		if desired > scheduled and not pending_draw:
			mutex.lock()
			var room := queue.size() < MAX_QUEUED_IMAGES
			mutex.unlock()
			if room:
				pending_draw = true
				_capture_after_draw.call_deferred()
	elif stopping and not worker.is_alive():
		var result: Dictionary = worker.wait_to_finish()
		stopping = false
		set_process(false)
		finished.emit(result)

func _capture_after_draw() -> void:
	await RenderingServer.frame_post_draw
	pending_draw = false
	if not recording or not is_instance_valid(viewport): return
	var elapsed := (Time.get_ticks_usec() - started_usec) / 1000000.0
	var desired := mini(FPS * MAX_SECONDS, floori(elapsed * FPS) + 1)
	if desired <= scheduled: return
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		_stop_with_error("The clip frame was empty.")
		return
	_drain_audio()
	mutex.lock()
	queue.append({"image": image, "repeat": desired - scheduled, "audio": pending_audio})
	mutex.unlock()
	pending_audio = PackedVector2Array()
	scheduled = desired
	wake.post()

func _stop_with_error(detail: String) -> void:
	mutex.lock()
	worker_error = detail
	mutex.unlock()
	stop()

func stop() -> void:
	if not recording: return
	recording = false
	stopping = true
	_stop_audio_reader()
	if audio_capture != null and audio_capture.get_discarded_frames() > 0:
		mutex.lock()
		if worker_error.is_empty(): worker_error = "Audio was lost while recording the clip."
		mutex.unlock()
	_remove_audio_capture()
	var elapsed := (Time.get_ticks_usec() - started_usec) / 1000000.0
	var target := mini(FPS * MAX_SECONDS, maxi(scheduled, floori(elapsed * FPS)))
	mutex.lock()
	queue.append({"finish": true, "repeat": target - scheduled, "audio": pending_audio})
	mutex.unlock()
	pending_audio = PackedVector2Array()
	wake.post()

func _encode() -> Dictionary:
	var writer := Writer.new()
	if not writer.begin(destination, output_size, FPS, sample_rate):
		mutex.lock()
		worker_error = writer.error
		mutex.unlock()
		return {"ok": false, "error": writer.error}
	while true:
		wake.wait()
		mutex.lock()
		var job: Dictionary = queue.pop_front()
		var interrupted := worker_error
		mutex.unlock()
		if not interrupted.is_empty():
			writer.error = interrupted
			writer.finish()
			return {"ok": false, "error": interrupted}
		if job.get("finish", false):
			if writer.frames > 0:
				if not writer.repeat_last(job.repeat, job.audio):
					writer.error = "The clip could not be written."
			else:
				writer.error = "No clip frames were captured."
			var ok := writer.finish()
			return {"ok": ok, "path": destination, "error": writer.error, "frames": writer.frames}
		if not writer.append(job.image, job.repeat, job.audio):
			mutex.lock()
			worker_error = writer.error if not writer.error.is_empty() else "The clip could not be written."
			mutex.unlock()
			writer.error = worker_error
			writer.finish()
			return {"ok": false, "error": worker_error}
	return {"ok": false, "error": "The clip encoder stopped unexpectedly."}

func _exit_tree() -> void:
	if recording: stop()
	if worker.is_started():
		wake.post()
		worker.wait_to_finish()
	_remove_audio_capture()
