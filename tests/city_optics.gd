extends SceneTree

const Finish := preload("res://art/surfaces/model_finish.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for name in ["brushed", "paint", "mineral", "rubber", "wood"]:
		var mat := StandardMaterial3D.new()
		mat.metallic = .88 if name == "brushed" else 0.0
		Finish.apply(mat, name)
		assert(mat.detail_enabled and mat.detail_normal and mat.roughness_texture)
		assert(mat.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
		if name == "brushed":
			assert(mat.metallic_texture == mat.roughness_texture)
			assert(mat.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
		else:
			assert(not mat.metallic_texture)
	var authored := StandardMaterial3D.new()
	var source := GradientTexture2D.new()
	authored.roughness_texture = source
	authored.normal_texture = source
	authored.metallic_texture = source
	Finish.apply(authored, "brushed")
	assert(authored.roughness_texture == source and authored.normal_texture == source)
	assert(authored.metallic_texture == source and not authored.detail_normal)

	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var q = game.graphics_quality
	var optics = q.optics
	var cam: Camera3D = game.camera
	var env: Environment = game.city_env
	assert(not optics.mirror and not env.volumetric_fog_enabled and not env.fog_enabled)
	for key in ["sun_shadows", "haze", "sun_shafts", "planar_water", "portrait_focus"]:
		q.select(key, 1)
	q.apply_lighting(game.city_sun, env, 0.0)
	assert(env.fog_enabled and env.fog_depth_begin > 0.0)
	assert(env.volumetric_fog_enabled == q.supports("sun_shafts"))
	var day := env.fog_light_color
	q.apply_lighting(game.city_sun, env, 1.0)
	assert(not env.volumetric_fog_enabled and day != env.fog_light_color)
	assert(optics.CANAL == game.CANAL_BOUNDS)
	assert(optics.BASIN.merge(optics.CANAL) == optics.SHORE)
	assert(optics.BASIN.merge(optics.CANAL.intersection(game.SOUTH_BASIN)) == game.SOUTH_BASIN)
	# Facing inland from the west bank must not allocate a reflection camera.
	cam.look_at_from_position(Vector3(54, 3, 0), Vector3(46, -3, 0))
	optics.update(game, .1)
	assert(not optics.reflecting and not optics.mirror)
	# The same angle further south looks over the narrow basin extension.
	cam.look_at_from_position(Vector3(54, 3, 93), Vector3(46, -3, 93))
	optics.update(game, .1)
	assert(optics.reflecting)
	cam.look_at_from_position(Vector3(61, 2.7, 66), Vector3(88, 1, 87))
	optics.update(game, .1)
	assert(optics.reflecting and optics.reflected.get_viewport() == optics.mirror)
	assert(optics.mirror.size.x <= 480)
	assert(is_equal_approx(optics.reflected.global_position.y, 2 * optics.LEVEL - cam.global_position.y))
	assert(not optics.reflected.get_cull_mask_value(optics.WATER_LAYER))
	assert(game.water_finish.get_shader_parameter("use_planar"))
	cam.look_at_from_position(Vector3(40, 4, 66), Vector3(20, 2, 66))
	optics.update(game, .1)
	assert(not optics.reflecting and not game.water_finish.get_shader_parameter("use_planar"))
	game._change_seat()
	for alma in [true, false]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var face: Node3D = game.walker.get_node("Face")
		var eyes := face.to_global(optics.PUPILS)
		var front := -face.global_basis.z.normalized()
		cam.look_at_from_position(eyes + front, eyes)
		optics.update(game, .1)
		if q.supports("portrait_focus"):
			assert(cam.attributes == optics.focus and optics.focus.dof_blur_far_enabled)
			assert(is_equal_approx(optics.focus.dof_blur_far_distance, 1.16))
		cam.look_at_from_position(eyes - front, eyes)
		optics.update(game, .1)
		assert(cam.attributes == null)
	print("City optics passed on ", q.renderer)
	game._finish_quit(false)
