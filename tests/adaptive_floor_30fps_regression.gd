extends SceneTree

const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	run.call_deferred()

func moderate_second(q: Quality) -> void:
	for frame in 24:
		q.update_adaptive_resolution(root, .04, true, 130.0, 1.0)
	q.update_adaptive_resolution(root, .040001, true, 130.0, 1.0)

func run() -> void:
	Engine.max_fps = 30
	var q := Quality.new()
	q.capture(root, "gl_compatibility")
	q.load_preferences(ConfigFile.new(), true)
	q.select("render_scale", 50)
	q.select("view_range", 130)
	q.select("sun_shadows", 0)
	q.apply_viewport(root)
	for second in 11:
		moderate_second(q)
	if q.adaptive_change_count != 0:
		printerr("Moderate 25 FPS load reduced quality too early")
		quit(1)
		return
	moderate_second(q)
	if not q.adaptive_model_detail or q.effective_view_range(130) != 130:
		printerr("25 FPS at minimum scale did not lower detail after twelve windows")
		quit(1)
		return
	for second in 11:
		moderate_second(q)
	if q.effective_view_range(130) != 130:
		printerr("Moderate load shortened the view too early")
		quit(1)
		return
	moderate_second(q)
	if q.effective_view_range(130) != 100:
		printerr("Continued 25 FPS load did not shorten the view after detail")
		quit(1)
		return
	print("30 FPS floor: sustained 25 FPS lowers detail, then view distance")
	quit()
