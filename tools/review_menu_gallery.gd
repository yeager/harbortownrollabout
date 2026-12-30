extends SceneTree

func _initialize() -> void:
	review.call_deferred()

func review() -> void:
	assert(DisplayServer.get_name() != "headless")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var expected: int = game.VEHICLE_NAMES_ALL.size() + game.EXTRA_GALLERY_NAMES.size() + game.WorkplaceActivities.ENTRIES.size()
	for frame in 120:
		await process_frame
		if game.vehicle_selector.get_child_count() == expected and game.mode == "menu":
			break
	assert(game.vehicle_selector.get_child_count() == expected)
	var category := OS.get_environment("MENU_REVIEW_CATEGORY")
	if not category.is_empty():
		var index: int = game.GALLERY_GROUPS.keys().find(category)
		assert(index >= 0)
		var tab := game.category_tabs.get_child(index) as Button
		tab.button_pressed = true
		tab.pressed.emit()
		assert(game.gallery_category == category)
	for frame in 12:
		await RenderingServer.frame_post_draw
	var out := OS.get_environment("MENU_REVIEW_OUT")
	assert(not out.is_empty())
	assert(root.get_texture().get_image().save_png(out) == OK)
	print("Captured menu gallery: ", out)
	quit()
