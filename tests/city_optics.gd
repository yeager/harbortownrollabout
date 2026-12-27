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
	check_water_visibility(optics, cam)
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
	# Simulate a completed draw. The next frame is inside the 20 Hz interval.
	optics.mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	optics.update(game, .001)
	assert(optics.mirror.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	var eye := Vector3(45, 6, 0)
	cam.look_at_from_position(eye, eye + Vector3(1, -.5, 0).rotated(Vector3.UP, deg_to_rad(155)))
	optics.update(game, .001)
	assert(not optics.reflecting and not game.water_finish.get_shader_parameter("use_planar"))
	assert(optics.mirror.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	# Re-entry must refresh the reflection immediately, even at high frame rates.
	cam.look_at_from_position(Vector3(63, 3.2, 65), Vector3(88, 1, 87))
	optics.update(game, .001)
	assert(optics.reflecting and game.water_finish.get_shader_parameter("use_planar"))
	assert(optics.mirror.render_target_update_mode == SubViewport.UPDATE_ONCE)
	assert(optics.reflected.global_position.is_equal_approx(Vector3(63, 2 * optics.LEVEL - 3.2, 65)))
	check_bridge_visibility(game, optics, cam)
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

func check_bridge_visibility(game, optics, cam: Camera3D) -> void:
	assert(game.flat_bridge_decks.size() == 2)
	var fov := cam.fov
	var near := cam.near
	cam.fov = 45
	cam.near = .05
	for deck: MeshInstance3D in game.flat_bridge_decks:
		var top := deck.global_position + Vector3.UP * deck.get_aabb().end.y
		var eye := top + Vector3.UP * .75
		cam.look_at_from_position(eye, eye + Vector3(-10, -2, 0))
		assert(optics._water_in_view(cam))
		assert(not optics._water_in_view(cam, game.flat_bridge_decks))
		cam.near = .8
		assert(optics._water_in_view(cam, game.flat_bridge_decks))
		cam.near = .05
		# A boat under the deck and a look over the railing both need water.
		for point in [top - Vector3.UP * 1.5, eye + Vector3.BACK * 5.7]:
			# Move from hidden water to a clear view inside one refresh interval.
			cam.look_at_from_position(eye, eye + Vector3(-10, -2, 0))
			optics.mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
			optics.update(game, .001)
			assert(not optics.reflecting and not game.water_finish.get_shader_parameter("use_planar"))
			assert(optics.mirror.render_target_update_mode == SubViewport.UPDATE_DISABLED)
			cam.look_at_from_position(point, point + Vector3(0, -1, 10))
			optics.update(game, .001)
			assert(optics.reflecting and game.water_finish.get_shader_parameter("use_planar"))
			assert(optics.mirror.render_target_update_mode == SubViewport.UPDATE_ONCE)
			var reflected := Vector3(point.x, 2 * optics.LEVEL - point.y, point.z)
			assert(optics.reflected.global_position.is_equal_approx(reflected))
	cam.near = near
	cam.fov = fov

func check_water_visibility(optics, cam: Camera3D) -> void:
	var fov := cam.fov
	var far := cam.far
	cam.fov = 74
	cam.far = 130
	# Each side plane can admit a different end of the canal when facing inland.
	for sample in [Vector2(45, 155), Vector2(93, 25)]:
		var eye := Vector3(sample.x, 6, 0)
		cam.look_at_from_position(eye, eye + Vector3(1, -.5, 0).rotated(Vector3.UP, deg_to_rad(sample.y)))
		assert(not optics._water_in_view(cam))
	# A visible point on either surface must keep the reflection active.
	var hits := 0
	for x in [45, 54, 93]:
		for z in [-80, 0, 88]:
			var eye := Vector3(x, 6, z)
			for angle in range(0, 360, 5):
				cam.look_at_from_position(eye, eye + Vector3(1, -.5, 0).rotated(Vector3.UP, deg_to_rad(angle)))
				for bounds: Rect2 in [optics.CANAL, optics.BASIN]:
					var visible: bool = optics._surface_in_view(cam.get_frustum(), bounds)
					for u in [0.0, .5, 1.0]:
						for v in [0.0, .25, .5, .75, 1.0]:
							var point := bounds.position + bounds.size * Vector2(u, v)
							if cam.is_position_in_frustum(Vector3(point.x, optics.LEVEL, point.y)):
								assert(visible, "Visible water was culled")
								hits += 1
	assert(hits > 0)
	print("Visible water points retained ", hits)
	cam.fov = fov
	cam.far = far
