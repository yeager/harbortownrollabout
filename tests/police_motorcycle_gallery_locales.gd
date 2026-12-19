extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.POLICE_MOTORCYCLE) as Button
	var icon := preload("res://vehicles/police_motorcycle_thumbnail.png")
	if tile.icon != icon:
		printerr("Police motorcycle gallery icon is not the inspected image")
		quit(1)
		return
	# The original POLIS mesh occupied this windscreen region in the fixed render.
	var image := icon.get_image()
	for y in range(32, 36):
		for x in range(167, 175):
			var pixel := image.get_pixel(x, y)
			if minf(pixel.r, minf(pixel.g, pixel.b)) > .90:
				printerr("Baked bright lettering returned to the police motorcycle icon")
				quit(1)
				return
	for locale in ["sv", "en", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if tile.icon != icon or tile.accessibility_name != game.tr(tile.text) or tile.tooltip_text != tile.accessibility_name:
			printerr("Police motorcycle gallery icon or accessible label changed incorrectly in ", locale)
			quit(1)
			return
	print("Neutral police motorcycle gallery icon and translated labels remained paired across seven locales")
	game._finish_quit(false)
