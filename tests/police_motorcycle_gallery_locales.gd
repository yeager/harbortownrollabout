extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.POLICE_MOTORCYCLE) as Button
	var icon := tile.icon as AtlasTexture
	var atlas := preload("res://vehicles/menu_gallery_atlas.png")
	var region := Rect2(game.POLICE_MOTORCYCLE % 6 * 256, game.POLICE_MOTORCYCLE / 6 * 128, 256, 128)
	if not icon or icon.atlas != atlas or icon.region != region or not icon.filter_clip:
		printerr("Police motorcycle gallery icon is not its clipped atlas tile")
		quit(1)
		return
	var image := atlas.get_image()
	if image.get_size() != Vector2i(1536, 1536):
		printerr("Police motorcycle gallery atlas has the wrong dimensions")
		quit(1)
		return
	var origin := Vector2i(region.position)
	var motorcycle := image.get_pixelv(origin + Vector2i(148, 74))
	var road := image.get_pixelv(origin + Vector2i(20, 110))
	if motorcycle.a < .99 or motorcycle.b <= motorcycle.r + .4 or road.a < .99 or absf(road.r - road.g) > .04:
		printerr("Police motorcycle gallery tile no longer shows the motorcycle on a road")
		quit(1)
		return
	# Check the live marking as well as the fixed menu image.
	var bike := preload("res://vehicles/police_motorcycle.glb").instantiate()
	root.add_child(bike)
	game._localize_road_markings(bike, game.POLICE_MOTORCYCLE)
	var screen := bike.find_child("Raked windscreen", true, false) as MeshInstance3D
	var native := bike.find_child("Windscreen POLIS marking", true, false) as MeshInstance3D
	var translated := bike.find_child("Translated marking", true, false) as MeshInstance3D
	for locale in ["sv", "en", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var word: String = game.tr("Police").to_upper()
		assert(native.visible == (word == "POLIS") and translated.visible != native.visible)
		if translated.visible:
			assert((translated.mesh as TextMesh).text == word)
		var ink := native if native.visible else translated
		var to_screen := screen.global_transform.affine_inverse() * ink.global_transform
		var lettering := to_screen * ink.get_aabb()
		# Stay between the screw heads and just above the tilted blue panel.
		assert(lettering.position.x > -.115 and lettering.end.x < .115)
		assert(lettering.position.y > -.14 and lettering.end.y < -.019)
		assert(lettering.position.z > .020 and lettering.end.z < .026)
		if tile.icon != icon or tile.accessibility_name != game.tr(tile.text) or tile.tooltip_text != tile.accessibility_name:
			printerr("Police motorcycle gallery icon or accessible label changed incorrectly in ", locale)
			quit(1)
			return
	bike.free()
	print("Police motorcycle road atlas tile and translated labels remained paired across seven locales")
	game._finish_quit(false)
