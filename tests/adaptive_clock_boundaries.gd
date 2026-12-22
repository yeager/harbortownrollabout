extends SceneTree

const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var q := Quality.new()
	q.capture(root, "gl_compatibility")
	q.load_preferences(ConfigFile.new(), true)
	q.select("render_scale", 50)
	q.select("view_range", 130)
	q.select("frame_limit", 30)
	q.apply_viewport(root)
	Engine.max_fps = 30
	for fps in [20, 24, 27, 30, 60]:
		q.sample_adaptive_frame(root, false, 0)
		for frame in range(fps + 1):
			q.sample_adaptive_frame(root, true, roundi(frame * 1e6 / fps), 130, 1.0)
		if q.frame_count != 0 or q.low_windows != int(fps < 27) or q.detail_windows != int(fps < 24):
			printerr("Adaptive clock missed exact one-second boundary at ", fps, " FPS")
			quit(1)
			return
	q.sample_adaptive_frame(root, false, 0)
	q.sample_adaptive_frame(root, true, 0)
	q.sample_adaptive_frame(root, true, 500000)
	q.sample_adaptive_frame(root, true, 999999)
	if q.frame_count != 2 or q.low_windows != 0:
		printerr("Adaptive clock crossed 999999 microseconds early")
		quit(1)
		return
	q.sample_adaptive_frame(root, true, 1000000)
	if q.frame_count != 0 or q.low_windows != 1:
		printerr("Adaptive clock missed 1000000 microseconds")
		quit(1)
		return
	print("Adaptive clock boundaries passed at 20, 24, 27, 30 and 60 FPS")
	quit()
