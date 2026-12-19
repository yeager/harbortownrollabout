extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.SANDCAT) as Button
	var icon := preload("res://vehicles/sandcat_thumbnail.png")
	# The former fixed POLIS letters occupied this side-panel rectangle.
	var image := icon.get_image()
	for y in range(137, 150):
		for x in range(285, 306):
			var pixel := image.get_pixel(x, y)
			if minf(pixel.r, minf(pixel.g, pixel.b)) > .39:
				printerr("Baked bright lettering returned to the SandCat icon")
				quit(1)
				return
	if tile.icon != icon:
		printerr("SandCat gallery icon does not use the inspected neutral image")
		quit(1)
		return
	for locale in ["sv", "en", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if tile.icon != icon or tile.accessibility_name != game.tr(tile.text) or tile.tooltip_text != tile.accessibility_name:
			printerr("SandCat gallery icon or accessible label changed incorrectly in ", locale)
			quit(1)
			return
	print("Neutral SandCat gallery icon and translated labels remained paired across seven locales")
	game._finish_quit(false)
