extends SceneTree
## Run with a fresh profile, optionally containing the fitted models under user://portraits.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	var actor: Node3D = game.walker
	var bodies := {}
	for alma in [false, true, false, true]:
		var who := "Alma" if alma else "Axel"
		var head := FileAccess.file_exists("user://portraits/%s-lod.glb" % who)
		var outfit := head and FileAccess.file_exists("user://portraits/%s-outfit.glb" % who)
		game.play_as_alma = alma
		game._apply_player_appearance()
		for figure in [actor, game.skipper, game.road_driver, game.harvest_landmark.operator, game.hockey_rink.operator]:
			assert(figure.get_node("Face").visible != head)
			assert(figure.get_node(who + "Portrait").visible != head)
			if head:
				var portrait: MeshInstance3D = figure.get_node("LocalPortrait")
				assert(portrait.visible and portrait.mesh == game.local_portraits.meshes[who])
		assert(is_instance_valid(game.local_portraits.rig) == outfit)
		assert((actor.get_node("Jacket").layers == 0) == outfit)
		var fill: MeshInstance3D = game.local_portraits.collar_fill
		assert((fill != null and fill.visible) == (outfit and not alma))
		if outfit:
			var rig: Skeleton3D = game.local_portraits.rig
			if bodies.has(who):
				assert(bodies[who] == game.local_portraits.clothing)
			bodies[who] = game.local_portraits.clothing
			var knee := rig.find_bone("LKnee")
			var start := rig.get_bone_global_pose(knee)
			for i in 10:
				game._animate_steps(actor, .042, 1.0 / 60.0)
				game.local_portraits.pose(actor)
				assert(rig.get_bone_global_pose(knee).is_finite())
			assert(not start.is_equal_approx(rig.get_bone_global_pose(knee)))
		var item: String = game.shops.MENUS[5][0]
		game.purchases[item] = 1
		game.boutique_jacket = item
		game._apply_player_appearance()
		assert(actor.get_node("Jacket/BoutiqueLapels").visible != outfit)
		var masked := FileAccess.file_exists("user://portraits/%s-jacket.png" % who)
		var surface: MeshInstance3D
		if outfit:
			surface = bodies[who].find_children("*", "MeshInstance3D", true, false)[0]
			assert((surface.material_override is ShaderMaterial) == masked)
		game.boutique_jacket = ""
		game.jacket_palette = 1
		game._apply_player_appearance()
		if outfit and masked:
			var dye: Vector3 = surface.material_override.get_shader_parameter("dye")
			var chosen: Color = game.BENCH_COLOURS[1]
			assert(dye.is_equal_approx(Vector3(chosen.r, chosen.g, chosen.b)))
		game.jacket_palette = -1
		game._apply_player_appearance()
		if outfit:
			assert(surface.material_override == null)
		for name in bodies:
			var body: Node3D = bodies[name]
			assert(body.visible == (name == who))
			assert((body.process_mode == Node.PROCESS_MODE_DISABLED) == (name != who))
		print(who, " local head ", head, " walking rig ", outfit)
	# Exercise late portrait attachment and refitting even with an empty profile.
	game._animate_steps(actor, 0.0, 1.0 / 60.0)
	var gait = actor.get_meta("gait")
	var count: int = gait.upper_body.size()
	var portrait := Node3D.new()
	actor.add_child(portrait)
	for height in [1.50, 1.62, 1.50]:
		var rest := Vector3(0, height, -.009)
		portrait.position = rest
		gait.register_body_part(portrait)
		assert(gait.upper_body.size() == count + 1)
		gait.hip_hinge(.24)
		assert(not portrait.position.is_equal_approx(rest))
		gait.hip_hinge(0.0)
		assert(portrait.position.is_equal_approx(rest))
	print("Repeated portrait fits preserved a single attachment and the latest rest pose.")
	game._finish_quit(false)
