extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var site = game.get_node("ConstructionSite")
	site.set_process(false)
	var approach: Vector3 = site.MAP_STOP
	if not game._on_foot_clear(approach) or not game._on_foot_clear(approach + Vector3.FORWARD * 3.0):
		printerr("Construction site approach is blocked")
		quit(1)
		return
	if site.find_children("House foundation *", "MeshInstance3D", false, false).size() != 3:
		printerr("Expected three house plots")
		quit(1)
		return
	if site.mixer.wheels.size() != 6 or site.mixer.reversing_lenses.size() != 2:
		printerr("Mixer wheel or rear light geometry is missing")
		quit(1)
		return
	site.cycle_time = 0.0
	site._update_delivery(0.0)
	var initial_wheel: Basis = site.mixer.wheels[0].basis
	for time in [0.0, 4.0, 9.0, 15.0, 22.0, 34.0]:
		site.cycle_time = time
		site._update_delivery(.5)
		var pouring: bool = time == 15.0
		if site.mixer.stream.visible != pouring or site.mixer.falling_concrete.visible != pouring:
			printerr("Concrete flow outside discharge phase")
			quit(1)
			return
		if pouring:
			var falling: MeshInstance3D = site.mixer.falling_concrete
			var stream_box: AABB = falling.global_transform * falling.get_aabb()
			var concrete: MeshInstance3D = site.wet_slab
			var slab_box: AABB = concrete.global_transform * concrete.get_aabb()
			var outlet: Vector3 = site.mixer.chute.to_global(Vector3(0,.065,site.mixer.CHUTE_END))
			if not is_equal_approx(stream_box.end.y, outlet.y) or not is_equal_approx(stream_box.position.y, slab_box.end.y):
				printerr("Concrete fall does not connect chute and slab")
				quit(1)
				return
			if not slab_box.grow(.001).has_point(Vector3(outlet.x, slab_box.end.y, outlet.z)):
				printerr("Concrete is falling outside the poured slab")
				quit(1)
				return
		var expected_z: float = {0.0: -6.0, 4.0: -.5, 34.0: -6.0}.get(time, 5.0)
		for lens: MeshInstance3D in site.mixer.reversing_lenses:
			if site.mixer.to_local(lens.global_position).z < 4.0 or (lens.material_override != null) != (time in [4.0, 9.0]):
				printerr("Mixer reversing lights did not follow direction")
				quit(1)
				return
		if time == 4.0 and site.mixer.wheels[0].basis.is_equal_approx(initial_wheel):
			printerr("Mixer wheels stayed still while backing")
			quit(1)
			return
		if not is_equal_approx(site.mixer.position.z, expected_z) or game._on_foot_clear(site.mixer.global_position):
			printerr("Mixer position or physical footprint did not follow the delivery cycle")
			quit(1)
			return
	site.cycle_time = 3.0
	site._update_delivery(0.0)
	game.walker.show()
	game.walker.global_position = site.to_global(Vector3(-18,-.02,3.7))
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 3.0):
		printerr("Mixer backed into the player")
		quit(1)
		return
	game.walker.global_position = approach
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 4.0):
		printerr("Mixer did not resume after the player moved")
		quit(1)
		return
	game.walker.hide()
	game.ambulance.show()
	game.ambulance.global_position = site.to_global(Vector3(-18,-.02,4.7))
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 4.0):
		printerr("Mixer backed into the player vehicle")
		quit(1)
		return
	game.ambulance.global_position = approach
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 5.0):
		printerr("Mixer did not resume after the player vehicle moved")
		quit(1)
		return
	site.cycle_time = 8.0
	site._update_delivery(0.0)
	game.walker.show()
	game.walker.global_position = site.to_global(Vector3(-18,.20,10.7))
	site._process(2.0)
	if not is_equal_approx(site.cycle_time, 8.0) or site.mixer.stream.visible:
		printerr("Mixer opened its chute over the player")
		quit(1)
		return
	game.walker.global_position = approach
	game.paused = true
	site._process(2.0)
	if not is_equal_approx(site.cycle_time, 8.0):
		printerr("Mixer continued while the game was paused")
		quit(1)
		return
	game.paused = false
	site._process(2.0)
	if not is_equal_approx(site.cycle_time, 10.0) or not site.mixer.stream.visible:
		printerr("Mixer did not start pouring once clear")
		quit(1)
		return
	print("Construction approach, 3 plots, mixer delivery cycle and player clearance passed")
	quit()
