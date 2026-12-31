extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.SANDCAT) as Button
	var icon := tile.icon as AtlasTexture
	var atlas := preload("res://vehicles/menu_gallery_atlas.png")
	var expected_region := Rect2(game.SANDCAT % 6 * 256, game.SANDCAT / 6 * 128, 256, 128)
	if not icon or icon.atlas != atlas or icon.region != expected_region or not icon.filter_clip:
		printerr("SandCat gallery tile does not select its clipped atlas region")
		quit(1)
		return
	if icon.get_size() != Vector2(256, 128) or not tile.expand_icon \
			or tile.icon_alignment != HORIZONTAL_ALIGNMENT_CENTER \
			or tile.vertical_icon_alignment != VERTICAL_ALIGNMENT_TOP:
		printerr("SandCat gallery tile lost its centered picture layout")
		quit(1)
		return
	var image := atlas.get_image()
	if image.get_size() != Vector2i(1536, 1536):
		printerr("The menu atlas no longer has the 69-tile grid dimensions")
		quit(1)
		return
	var origin := Vector2i(expected_region.position)
	var verge := image.get_pixelv(origin + Vector2i(230, 35))
	var vehicle := image.get_pixelv(origin + Vector2i(130, 69))
	var road := image.get_pixelv(origin + Vector2i(17, 108))
	if verge.a < .99 or verge.g <= verge.b or verge.g < .5 or vehicle.a < .99 or vehicle.get_luminance() > .27 \
			or road.a < .99 or absf(road.r - road.g) > .04 or road.r < .25:
		printerr("The SandCat atlas region no longer shows the vehicle on a road")
		quit(1)
		return
	for locale in ["sv", "en", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if tile.icon != icon or tile.accessibility_name != game.tr(tile.text) \
				or tile.tooltip_text != tile.accessibility_name:
			printerr("SandCat gallery tile or accessible label changed incorrectly in ", locale)
			quit(1)
			return
	print("SandCat road atlas tile and translated labels remained paired across seven locales")
	game._finish_quit(false)
