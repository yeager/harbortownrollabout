extends SceneTree

const VRS = preload("res://scripts/graphics_vrs.gd")
const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	for renderer in ["gl_compatibility", "forward_plus", "mobile"]:
		for attachment in [false, true]:
			for rasterization_map in [false, true]:
				assert(VRS.offer_choice(renderer, attachment, rasterization_map) ==
					(renderer != "gl_compatibility" and (attachment or rasterization_map)))
	var coarse := []
	for level in [1, 2]:
		var map := VRS.density_image(level)
		assert(map.get_size() == Vector2i(128, 72) and not map.has_mipmaps() and not map.is_compressed())
		var reduced := 0
		for y in map.get_height():
			for x in map.get_width():
				var color := map.get_pixel(x, y)
				assert(color == Color.BLACK or color == Color8(85, 85, 0))
				if color != Color.BLACK: reduced += 1
		assert(map.get_pixel(64, 36) == Color.BLACK)
		assert(map.get_pixel(0, 0) == Color8(85, 85, 0))
		coarse.append(reduced)
	assert(coarse[1] > coarse[0] and coarse[0] > 0)
	var saved := VRS.capture(root)
	var helper := VRS.new()
	# Injection exercises viewport lifecycle only, not hardware VRS execution.
	helper.apply(root, 1, saved, true)
	var first := root.vrs_texture
	assert(root.vrs_mode == Viewport.VRS_TEXTURE and first != null)
	root.vrs_update_mode = Viewport.VRS_UPDATE_DISABLED
	helper.apply(root, 1, saved, true)
	assert(root.vrs_texture == first and root.vrs_update_mode == Viewport.VRS_UPDATE_DISABLED)
	helper.apply(root, 2, saved, true)
	assert(root.vrs_texture != first and root.vrs_update_mode == Viewport.VRS_UPDATE_ONCE)
	helper.apply(root, 1, saved, false)
	assert(root.vrs_mode == Viewport.VRS_DISABLED and root.vrs_texture == null)
	helper.apply(root, 1, saved, true)
	assert(root.vrs_texture == first)
	helper.apply(root, 0, saved, true)
	assert(root.vrs_mode == Viewport.VRS_DISABLED)
	helper.apply(root, -1, saved, false)
	assert(VRS.capture(root) == saved)
	var quality := Quality.new()
	quality.capture(root, RenderingServer.get_current_rendering_method())
	quality.load_preferences(ConfigFile.new(), false)
	assert(quality.values.vrs == quality.DEFAULT)
	quality.select("vrs", 2)
	var config := ConfigFile.new()
	quality.save_preferences(config)
	assert(config.save("user://vrs-test.cfg") == OK)
	var loaded := ConfigFile.new()
	assert(loaded.load("user://vrs-test.cfg") == OK)
	quality.load_preferences(loaded)
	assert(quality.values.vrs == 2)
	quality.apply_viewport(root)
	if not quality.supports("vrs"):
		assert(root.vrs_mode == Viewport.VRS_DISABLED and quality.values.vrs == 2)
	quality.select("vrs", 999)
	quality.apply_viewport(root)
	assert(quality.values.vrs == quality.DEFAULT and VRS.capture(root) == saved)
	helper.apply(root, 1, saved, true)
	quality.dlss_scaler = true
	assert(preload("res://scripts/graphics_dlss.gd").recover_if_unavailable(root, quality, false))
	assert(quality.startup.vrs == saved and VRS.capture(root) == saved)
	if "--game" in OS.get_cmdline_user_args():
		await check_game()
	DirAccess.remove_absolute("user://vrs-test.cfg")
	print("VRS settings: capability gating, center detail, immutable cached maps, restore and saved fallback passed")
	quit()

func check_game() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	var grid: GridContainer = game.find_child("GraphicsQuality", true, false)
	assert(is_instance_valid(grid))
	var available: bool = game.graphics_quality.supports("vrs")
	assert(grid.has_node("vrs") == available)
	for locale in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		for caption in ["Variable rate shading (VRS)", "Balanced", "Performance"]:
			assert(not tr(caption).is_empty())
			if locale != "en": assert(tr(caption) != caption)
		if available:
			var choice: OptionButton = grid.get_node("vrs")
			assert(choice.accessibility_name == tr("Variable rate shading (VRS)"))
			assert(choice.get_item_text(choice.get_item_index(1)) == tr("Balanced"))
			assert(choice.get_item_text(choice.get_item_index(2)) == tr("Performance"))
	game.queue_free()
	await process_frame
	print("VRS game menu: actual capability filtering and seven locales passed")
