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
	for alma in [false, true, false]:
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
		if outfit:
			var rig: Skeleton3D = game.local_portraits.rig
			var knee := rig.find_bone("LKnee")
			var start := rig.get_bone_global_pose(knee)
			for i in 10:
				game._animate_steps(actor, .042, 1.0 / 60.0)
				game.local_portraits.pose(actor)
				assert(rig.get_bone_global_pose(knee).is_finite())
			assert(not start.is_equal_approx(rig.get_bone_global_pose(knee)))
		print(who, " local head ", head, " walking rig ", outfit)
	game._finish_quit(false)
