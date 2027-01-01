extends SceneTree

const Scaling = preload("res://scripts/graphics_scaling.gd")
const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var original := Quality.new()
	original.capture(root, RenderingServer.get_current_rendering_method())
	assert(Scaling.metal_choices("vulkan", true, true).is_empty())
	assert(Scaling.metal_choices("metal", false, false).is_empty())
	assert(Scaling.metal_choices("metal", true, false) == ["metalfx_spatial"])
	assert(Scaling.metal_choices("metal", true, true) == ["metalfx_spatial", "metalfx_temporal"])
	assert(Scaling.validated_bounds(0.0, 1.0) == Vector2.ZERO)
	assert(Scaling.validated_bounds(.75, .5) == Vector2.ZERO)
	var bounds := Scaling.validated_bounds(.333333, .666667)
	assert(float(bounds.x) >= .333333 and float(bounds.y) <= .666667)
	for mode in ["gl_compatibility", "mobile", "forward_plus", "fsr1", "fsr2", "metalfx_spatial", "metalfx_temporal", "dlss"]:
		assert((Scaling.icon_index(mode) + 1) * 32 <= 160)
	# Vendor SDK scalers: present only when the engine build defines them.
	assert(Scaling.offer_vendor(true, false, false) and Scaling.offer_vendor(true, true, true))
	assert(not Scaling.offer_vendor(true, false, true) and not Scaling.offer_vendor(false, false, false))
	assert(not Scaling.is_named("unknown") and Scaling.vendor_value("fsr2") == -1)
	for mode in Scaling.VENDOR_MODES:
		assert((Scaling.icon_index(mode) + 1) * 32 <= 160)
		var compiled: bool = ClassDB.class_has_integer_constant("Viewport", Scaling.VENDOR_MODES[mode][0])
		assert(Scaling.is_named(mode) == compiled and (Scaling.vendor_value(mode) >= 0) == compiled)
		assert(compiled or not Scaling.vendor_supported(mode))
		assert(Scaling.runtime_available(mode) == Scaling.vendor_supported(mode))
		assert(compiled or not Scaling.vendor_compiled(mode))
		if RenderingServer.get_current_rendering_method() != "forward_plus":
			assert(Scaling.available_vendor_choices().has(mode) == Scaling.vendor_compiled(mode))
		var request := ConfigFile.new()
		request.set_value("rendering", "rendering_device/driver", "d3d12")
		Scaling.request(request, mode)
		assert(request.get_value("harbortown", "upscaler") == mode)
		assert(request.get_value("rendering", "renderer/rendering_method") == "forward_plus")
		# A transferred profile keeps its own default driver outside Windows.
		assert(request.get_value("rendering", "rendering_device/driver") == "d3d12")
		assert(request.get_value("rendering", "rendering_device/driver.windows") == "vulkan")
		assert(request.get_value("rendering", "scaling_3d/mode") == Viewport.SCALING_3D_MODE_BILINEAR)
		assert(not Scaling.apply(root, mode, false))
		assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR and is_equal_approx(root.scaling_3d_scale, 1.0))
		if compiled:
			# Exercise the viewport state even though no device supports the scaler here.
			var before := [root.msaa_3d, root.use_taa, root.screen_space_aa]
			assert(Scaling.apply(root, mode, true))
			assert(root.scaling_3d_mode == Scaling.vendor_value(mode) and Scaling.is_vendor_value(root.scaling_3d_mode))
			assert(is_equal_approx(root.scaling_3d_scale, 2.0 / 3.0))
			assert(root.msaa_3d == Viewport.MSAA_DISABLED and not root.use_taa)
			var temporal := Quality.new()
			temporal.capture(root, "forward_plus")
			assert(temporal.temporal_scaler and not temporal.dlss_scaler)
			assert(not Scaling.apply(root, mode, false))
			root.msaa_3d = before[0]; root.use_taa = before[1]; root.screen_space_aa = before[2]
		# A saved request for a scaler this engine or device lacks leaves ordinary scaling.
		var saved := ConfigFile.new()
		saved.set_value("harbortown", "upscaler", mode)
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		root.scaling_3d_scale = 1.0
		Scaling.restore_saved(root, saved)
		if not Scaling.vendor_supported(mode):
			assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR and is_equal_approx(root.scaling_3d_scale, 1.0))
	assert(not Scaling.is_vendor_value(Viewport.SCALING_3D_MODE_FSR2) and not Scaling.is_vendor_value(Viewport.SCALING_3D_MODE_BILINEAR))
	for mode in Scaling.MODES:
		var config := ConfigFile.new()
		config.set_value("rendering", "rendering_device/driver", "vulkan")
		config.set_value("graphics", "render_scale", 85)
		Scaling.request(config, mode)
		assert(config.get_value("harbortown", "upscaler") == mode)
		assert(config.get_value("rendering", "renderer/rendering_method") == "forward_plus")
		assert(config.get_value("rendering", "rendering_device/driver") == "vulkan")
		assert(config.get_value("rendering", "scaling_3d/mode") == Viewport.SCALING_3D_MODE_BILINEAR)
		assert(config.get_value("graphics", "render_scale") == 85)
		if mode.begins_with("metalfx_"):
			assert(config.get_value("rendering", "rendering_device/driver.macos") == "metal")
		assert(config.save("user://scaling-test.cfg") == OK)
		var loaded := ConfigFile.new()
		assert(loaded.load("user://scaling-test.cfg") == OK)
		assert(not Scaling.apply(root, mode, false))
		assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR and is_equal_approx(root.scaling_3d_scale, 1.0))
		assert(loaded.get_value("harbortown", "upscaler") == mode)
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		assert(Scaling.apply(root, "fsr1", true))
		assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR)
		assert(Scaling.apply(root, "fsr2", true))
		assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 and not root.use_taa and root.msaa_3d == Viewport.MSAA_DISABLED)
	var quality := Quality.new()
	quality.capture(root, RenderingServer.get_current_rendering_method())
	quality.startup.scale_bounds = Vector2(.67, 1.0)
	quality.select("render_scale", 50)
	quality.apply_viewport(root)
	assert(is_equal_approx(root.scaling_3d_scale, .67) and quality.values.render_scale == 50)
	quality.select("adaptive_resolution", 1)
	for frame in 2000:
		quality.update_adaptive_resolution(root, .1, true, 220.0)
		assert(root.scaling_3d_scale >= .67 - .00001)
	quality.select("adaptive_resolution", 0)
	quality.startup.scale_bounds = Vector2(.01, 2.0)
	original.apply_viewport(root)
	if "--render-fixture" in OS.get_cmdline_user_args():
		await check_render_fixture()
	if "--game" in OS.get_cmdline_user_args():
		print("Graphics scaling settings checks passed; loading full city")
		await check_game()
	DirAccess.remove_absolute("user://scaling-test.cfg")
	print("Graphics scaling: named requests, portable drivers, hardware filtering, vendor scaler gating, float32 bounds and adaptive limits passed")
	quit()

func check_game() -> void:
	assert("--menu-only" in OS.get_cmdline_user_args() or RenderingServer.get_current_rendering_method() == "forward_plus")
	root.size = Vector2i(1280, 720)
	root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	root.scaling_3d_scale = 1.0
	var before := ConfigFile.new()
	before.set_value("other", "removed", "must stay removed")
	assert(before.save("user://graphics.cfg") == OK)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	var menu: GridContainer = game.find_child("RendererChoice", true, false)
	var fsr1: Button = menu.get_node("Renderer_fsr1")
	assert(is_instance_valid(fsr1))
	for tile: Button in menu.get_children():
		var icon: AtlasTexture = tile.icon
		assert(icon.region.end.x <= icon.atlas.get_width())
	for mode in Scaling.VENDOR_MODES:
		var vendor: Button = menu.get_node_or_null("Renderer_" + mode)
		assert((vendor != null) == Scaling.available_vendor_choices().has(mode))
		if vendor == null: continue
		vendor.button_pressed = true
		vendor.pressed.emit()
		var chosen := ConfigFile.new()
		assert(chosen.load("user://graphics.cfg") == OK)
		assert(chosen.get_value("harbortown", "upscaler") == mode)
		assert(chosen.get_value("rendering", "renderer/rendering_method") == "forward_plus")
		for locale in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
			TranslationServer.set_locale(locale)
			await process_frame
			assert(vendor.tooltip_text == game.tr(Scaling.VENDOR_CAPTIONS[mode][1]))
		TranslationServer.set_locale("en")
		print("Vendor tile verified: ", mode)
	if "--menu-only" in OS.get_cmdline_user_args():
		game.free()
		return
	var current := ConfigFile.new()
	current.load("user://graphics.cfg")
	current.erase_section_key("other", "removed")
	current.set_value("graphics", "view_range", 220)
	current.set_value("other", "keep", "later preference")
	assert(current.save("user://graphics.cfg") == OK)
	fsr1.button_pressed = true
	fsr1.pressed.emit()
	assert(current.load("user://graphics.cfg") == OK)
	assert(current.get_value("harbortown", "upscaler") == "fsr1")
	assert(not current.has_section_key("other", "removed"))
	assert(current.get_value("graphics", "view_range") == 220 and current.get_value("other", "keep") == "later preference")
	game.graphics_quality.startup.scale_bounds = Vector2(.67, 1.0)
	for locale in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		assert(fsr1.text == "Forward+ · AMD FSR 1.0")
		assert(game._graphics_option_caption("render_scale", 50, "50%") == game.tr("%d%% (limited to %d%%)") % [50, 67])
	game.graphics_quality.startup.scale_bounds = Vector2(.01, 2.0)
	TranslationServer.set_locale("sv")
	game.free_drive = true
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	for mode in ["native", "fsr1", "fsr2"]:
		if mode == "native":
			root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			root.scaling_3d_scale = 1.0
		else:
			assert(Scaling.apply(root, mode, Scaling.runtime_available(mode)))
		for frame in 24:
			await process_frame
			if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw
		if not output.is_empty() and DisplayServer.get_name() != "headless":
			assert(DirAccess.make_dir_recursive_absolute(output) == OK)
			assert(root.get_texture().get_image().save_png(output.path_join(mode + ".png")) == OK)
	print("Graphics scaling game menu, seven locales, preference preservation and native/FSR1/FSR2 city states passed")

func check_render_fixture() -> void:
	assert(DisplayServer.get_name() != "headless")
	assert(RenderingServer.get_current_rendering_method() == "forward_plus")
	root.size = Vector2i(640, 480)
	root.msaa_3d = Viewport.MSAA_DISABLED
	root.use_taa = false
	var world := Node3D.new()
	root.add_child(world)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("#172532")
	world.add_child(environment)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(4, 3, 7)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	for index in 12:
		var object := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(.13, 1.5 + float(index % 3) * .2, .4)
		object.mesh = mesh
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color("#e8c15c") if index % 2 == 0 else Color("#78b6db")
		object.material_override = material
		object.position = Vector3(float(index % 6) * .5 - 1.25, 0, float(index / 6) - .5)
		object.rotation.y = float(index) * .09
		world.add_child(object)
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	var images: Array[PackedByteArray] = []
	for mode in ["native", "fsr1", "fsr2"]:
		if mode == "native":
			root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			root.scaling_3d_scale = 1.0
		else:
			assert(Scaling.apply(root, mode, Scaling.runtime_available(mode)))
		for frame in 24:
			await process_frame
			await RenderingServer.frame_post_draw
		var capture := root.get_texture().get_image()
		assert(capture.get_size() == Vector2i(640, 480) and not capture.is_empty())
		images.append(capture.get_data())
		if not output.is_empty():
			assert(DirAccess.make_dir_recursive_absolute(output) == OK)
			assert(capture.save_png(output.path_join("fixture-" + mode + ".png")) == OK)
	assert(images[0] != images[1] and images[0] != images[2])
	world.free()
	print("Graphics scaling GPU fixture: native, FSR1 and FSR2 produced distinct images")
