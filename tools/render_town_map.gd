extends SceneTree
## Run with a graphical Godot process. Pass an output path after -- to override the game asset.

const MAP := preload("res://scripts/town_map.gd")

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The aerial map needs a graphical rendering driver.")
		quit(1)
		return
	var game := preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.time_mode = 0
	game._update_daylight(0.0)
	var bounds: Rect2 = MAP.MAP_BOUNDS
	var viewport := SubViewport.new()
	viewport.size = Vector2i(bounds.size * 3.0)
	viewport.world_3d = root.world_3d
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var aerial := Camera3D.new()
	aerial.projection = Camera3D.PROJECTION_ORTHOGONAL
	aerial.keep_aspect = Camera3D.KEEP_WIDTH
	aerial.size = bounds.size.x
	aerial.far = 750.0
	viewport.add_child(aerial)
	var center := bounds.get_center()
	aerial.position = Vector3(center.x, 330, center.y)
	aerial.look_at(Vector3(center.x, 0, center.y), Vector3.FORWARD)
	aerial.make_current()
	# The top-down view needs tree meshes instead of their edge-on distance cards.
	for visual: GeometryInstance3D in game.find_children("*", "GeometryInstance3D", true, false):
		if visual.visibility_range_begin >= 25.0:
			visual.hide()
		elif visual.visibility_range_end > 0.0:
			visual.visibility_range_end = 0.0
	await process_frame
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var arguments := OS.get_cmdline_user_args()
	var output := ProjectSettings.globalize_path(MAP.AERIAL_IMAGE) if arguments.is_empty() else arguments[0]
	var image := viewport.get_texture().get_image()
	var result := image.save_jpg(output, .92) if image and not image.is_empty() else ERR_CANT_CREATE
	viewport.queue_free()
	if result != OK:
		printerr("The aerial image could not be saved to ", output, " (", result, ").")
		game.queue_free()
		await process_frame
		quit(1)
		return
	print("Orthographic map ", image.get_size(), " saved to ", output)
	game._finish_quit(false)
