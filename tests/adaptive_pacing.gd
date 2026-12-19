extends SceneTree

const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	run.call_deferred()

# Exactly one second, including two 62.5 ms frames at opposite ends.
func uneven(q: Quality) -> void:
	q.update_adaptive_resolution(root, .0625, true, 130)
	for i in 112:
		q.update_adaptive_resolution(root, 1.0 / 128, true, 130)
	q.update_adaptive_resolution(root, .0625, true, 130)

func run() -> void:
	Engine.max_fps = 60
	var q := Quality.new()
	q.capture(root, "gl_compatibility")
	q.load_preferences(ConfigFile.new(), true)
	q.select("render_scale", 85)
	for frame in 3 * 40:
		q.update_adaptive_resolution(root, .025, true, 130)
	if not is_equal_approx(q.adaptive_scale, .75):
		printerr("Failed to set initial reduced resolution")
		quit(1)
		return
	for second in 12:
		uneven(q)
	if not is_equal_approx(q.adaptive_scale, .75) or q.high_windows != 0:
		printerr("Restored resolution during repeated hitches at 114 FPS")
		quit(1)
		return
	# One interruption followed by smooth frames should still permit recovery.
	for second in 12:
		q.update_adaptive_resolution(root, .0625, true, 130)
		for frame in 120:
			q.update_adaptive_resolution(root, 1.0 / 128, true, 130)
	assert(is_equal_approx(q.adaptive_scale, .85))
	# Two uneven windows followed by smooth play must not undo the trial.
	for second in 2:
		uneven(q)
	for frame in 3 * 64:
		q.update_adaptive_resolution(root, 1.0 / 64, true, 130)
	assert(q.trial_windows_left == 1 and is_equal_approx(q.adaptive_scale, .85))
	# A run that starts in the last trial window still gets three samples.
	for second in 3:
		uneven(q)
	if not is_equal_approx(q.adaptive_scale, .75) or q.recovery_windows != 24:
		printerr("Repeated hitches did not undo the recent quality increase")
		quit(1)
		return
	for second in 6:
		uneven(q)
	assert(is_equal_approx(q.adaptive_scale, .75))
	for frame in 23 * 64:
		q.update_adaptive_resolution(root, 1.0 / 64, true, 130)
	assert(is_equal_approx(q.adaptive_scale, .75))
	for frame in 64:
		q.update_adaptive_resolution(root, 1.0 / 64, true, 130)
	assert(is_equal_approx(q.adaptive_scale, .85))
	for second in 2:
		uneven(q)
	q.update_adaptive_resolution(root, 0, false)
	uneven(q)
	assert(is_equal_approx(q.adaptive_scale, .85))
	q.select("render_scale", 85)
	q.update_adaptive_resolution(root, .125, true, 130)
	q.update_adaptive_resolution(root, 0, false)
	q.update_adaptive_resolution(root, .125, true, 130)
	for frame in 112:
		q.update_adaptive_resolution(root, 1.0 / 128, true, 130)
	assert(q.high_windows == 1)
	# A handful of ordinary frames between multi-second stalls must not
	# make every interruption look isolated. Test with a fixed shadow choice.
	q.select("sun_shadows", 0)
	q.select("model_detail", 4)
	q.select("render_scale", 85)
	for burst in 4:
		q.update_adaptive_resolution(root, 1.1, true)
		for frame in 8:
			q.update_adaptive_resolution(root, 1.0 / 64, true)
	if not is_equal_approx(q.adaptive_scale, .75):
		printerr("Repeated stalls separated by short bursts of smooth frames went undetected")
		quit(1)
		return
	# A complete but slow second between stalls is still sustained load.
	for rate in [16, 32]:
		q.select("render_scale", 85)
		q.update_adaptive_resolution(root, 1.1, true)
		for frame in rate:
			q.update_adaptive_resolution(root, 1.0 / rate, true)
		q.update_adaptive_resolution(root, 1.1, true)
		assert(q.adaptive_scale == 0.0)
		for frame in rate:
			q.update_adaptive_resolution(root, 1.0 / rate, true)
		if not is_equal_approx(q.adaptive_scale, .75):
			printerr("Missed sustained low FPS between stalls at ", rate)
			quit(1)
			return
	q.select("render_scale", 85)
	for burst in 5:
		q.update_adaptive_resolution(root, 1.1, true)
		for frame in 64:
			q.update_adaptive_resolution(root, 1.0 / 64, true)
		assert(q.low_windows == 0 and q.adaptive_scale == 0.0)
	for burst in 5:
		q.update_adaptive_resolution(root, 1.1, true)
		assert(q.low_windows == 0)
		q.update_adaptive_resolution(root, 0, false)
	Engine.max_fps = 30
	q.select("frame_limit", 30)
	uneven(q)
	assert(q.high_windows == 1)
	# Night already clamps default shadows to 12 m. A hidden upgrade
	# cannot be evaluated until the sun returns.
	var evening := Quality.new()
	evening.capture(root, "gl_compatibility")
	evening.load_preferences(ConfigFile.new(), true)
	for frame in 3 * 8:
		evening.update_adaptive_resolution(root, .125, true)
	assert(evening.adaptive_shadow_step == 1)
	for frame in 20 * 32:
		evening.update_adaptive_resolution(root, .03125, true, 0.0, 1.0)
	if evening.adaptive_change_count != 1 or evening.trial_windows_left != 0:
		printerr("Night triggered a shadow upgrade with no visible effect")
		quit(1)
		return
	for frame in 11 * 32:
		evening.update_adaptive_resolution(root, .03125, true)
	assert(evening.adaptive_shadow_step == 1)
	for frame in 32:
		evening.update_adaptive_resolution(root, .03125, true)
	assert(evening.adaptive_shadow_step == 0 and evening.trial_windows_left == 6)
	print("Repeated hitches, isolated interruption, pause reset and lower target passed")
	quit()
