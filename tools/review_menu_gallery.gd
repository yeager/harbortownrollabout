extends SceneTree

func _initialize() -> void:
	review.call_deferred()

func review() -> void:
	assert(DisplayServer.get_name() != "headless")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for frame in 120:
		await process_frame
		if game.vehicle_selector.get_child_count() == 69 and game.mode == "menu":
			break
	assert(game.vehicle_selector.get_child_count() == 69)
	for frame in 12:
		await RenderingServer.frame_post_draw
	var out := OS.get_environment("MENU_REVIEW_OUT")
	assert(not out.is_empty())
	assert(root.get_texture().get_image().save_png(out) == OK)
	print("Captured menu gallery: ", out)
	quit()
