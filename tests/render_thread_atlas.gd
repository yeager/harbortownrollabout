extends SceneTree
## Graphical font-atlas stress test. Use -- --expect-separate with --render-thread separate.
## Change many glyphs after each draw to exercise queued texture uploads.

var renderer_id := 0

func _initialize() -> void:
	_run.call_deferred()

func _observe_thread() -> void:
	renderer_id = OS.get_thread_caller_id()

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required.")
		quit(2)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(960, 600)
	RenderingServer.call_on_render_thread(_observe_thread)
	for frame in 4:
		await process_frame
	var separate := renderer_id != OS.get_main_thread_id()
	if renderer_id == 0 or separate != OS.get_cmdline_user_args().has("--expect-separate"):
		printerr("Unexpected rendering thread.")
		quit(2)
		return
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var labels: Array[Label] = []
	for row in 8:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 26 + row * 2)
		column.add_child(label)
		labels.append(label)
	var start := Engine.get_frames_drawn()
	for step in 300:
		var block := 0x370 + (step * 29) % 0x400
		for row in labels.size():
			var value := ""
			for ch in 80:
				value += char(block + row * 13 + ch)
			labels[row].text = value
		await process_frame
		await RenderingServer.frame_post_draw
		if step % 50 == 0:
			print("Atlas step ", step, " frames ", Engine.get_frames_drawn() - start)
	var drawn := Engine.get_frames_drawn() - start
	if drawn < 300:
		printerr("Too few rendered frames: ", drawn)
		quit(1)
		return
	print("Atlas complete | separate ", separate, " frames ", drawn)
	quit()
