extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	var quality = game.graphics_quality
	var grid: GridContainer = game.find_child("GraphicsQuality", true, false)
	assert(is_instance_valid(grid) and grid.get_node_or_null("msaa") != null)
	set_choice(grid, "render_scale", 75)
	set_choice(grid, "msaa", Viewport.MSAA_2X)
	set_choice(grid, "anisotropy", Viewport.ANISOTROPY_8X)
	set_choice(grid, "frame_limit", 45)
	set_choice(grid, "sun_shadows", 0)
	set_choice(grid, "glow", 0)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	assert(root.msaa_3d == Viewport.MSAA_2X)
	assert(root.anisotropic_filtering_level == Viewport.ANISOTROPY_8X)
	assert(Engine.max_fps == 45 and not game.city_sun.shadow_enabled and not game.city_env.glow_enabled)
	if quality.renderer == "gl_compatibility":
		assert(grid.get_node_or_null("post_aa") == null and grid.get_node_or_null("ssao") == null)
	elif quality.renderer == "forward_plus":
		set_choice(grid, "post_aa", 2)
		set_choice(grid, "ssao", 1)
		assert(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_SMAA and game.city_env.ssao_enabled)
		set_choice(grid, "post_aa", 3)
		assert(root.use_taa and root.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED)
	var config := ConfigFile.new()
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "render_scale") == 75)
	assert(config.get_value("graphics", "frame_limit") == 45)
	config.set_value("graphics", "frame_limit", -500)
	quality.load_preferences(config)
	quality.apply_viewport(root)
	assert(Engine.max_fps == quality.startup.frame_limit)
	var reset: Button = game.find_child("ResetGraphicsQuality", true, false)
	reset.pressed.emit()
	assert(is_equal_approx(root.scaling_3d_scale, quality.startup.render_scale))
	assert(root.msaa_3d == quality.startup.msaa and Engine.max_fps == quality.startup.frame_limit)
	assert(game.city_sun.shadow_enabled and game.city_env.glow_enabled and not game.city_env.ssao_enabled)
	for choice: Node in grid.get_children():
		if choice is OptionButton:
			assert(choice.selected == 0)
	var temporal = preload("res://scripts/graphics_quality.gd").new()
	if quality.renderer == "forward_plus":
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		temporal.capture(root, "forward_plus")
		assert(not temporal.supports("msaa") and temporal.choices("post_aa").size() == 4)
	print("Graphics options, renderer filtering, persistence and reset verified on ", quality.renderer)
	game._finish_quit(false)

func set_choice(grid: GridContainer, key: String, value: int) -> void:
	var control := grid.get_node(key) as OptionButton
	var index := control.get_item_index(value)
	assert(index >= 0)
	control.select(index)
	control.item_selected.emit(index)
