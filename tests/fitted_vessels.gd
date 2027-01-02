extends SceneTree
## Exercise the same external GLBs as the shipped game. Run with the fitted fleet enabled.


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var ferry: Node3D = game.ferry
	var fitted := {}
	for panel: MeshInstance3D in ferry.find_children("*", "MeshInstance3D", true, false):
		if not panel.has_meta("fitted_panel"):
			continue
		var key: String = panel.get_meta("fitted_panel")
		assert(not fitted.has(key) and panel.visible and panel.mesh is ArrayMesh, key)
		assert(panel.global_transform.is_equal_approx(ferry.global_transform), key)
		var paint := panel.get_active_material(0) as StandardMaterial3D
		assert(paint.albedo_color.is_equal_approx(Color.WHITE) and not paint.albedo_texture)
		fitted[key] = panel.get_aabb()
	assert(fitted.size() == 5)
	assert(fitted.Hull.size.distance_to(Vector3(4, 1.185, 12.8)) < .002)
	assert(fitted.Saloon.size.distance_to(Vector3(3.804, 1.03, 8.55)) < .002)
	assert(absf(fitted.Shelter.end.y - 2.785) < .001)
	assert(absf(fitted.Bridge.position.y - 2.77) < .001)
	assert(absf(fitted.Cap.end.y - 4.82) < .001)
	var boat: Node3D = game.police_boat
	var fitted_boat: Node3D = boat.get_node("Fitted patrol exterior")
	var shell := fitted_boat.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var bounds := fitted_boat.transform * shell.get_aabb()
	assert(bounds.end.x < game.POLICE_BOAT_PIER.position.x - game.POLICE_BOAT_BERTH.x)
	assert(absf(bounds.position.z - game.POLICE_HULL_BOW_Z) < .001)
	assert(absf(bounds.end.z - game.POLICE_HULL_STERN_Z) < .001)
	assert(bounds.position.y < -.5 and bounds.end.y > 3.)
	assert(fitted_boat.visible and not boat.get_node("Patrol hull").visible)
	game._select_police_boat(true)
	game.boating = true
	assert(game.launch.is_ancestor_of(fitted_boat))
	var footprint: Rect2 = game._launch_footprint(Vector3.ZERO, 0)
	assert(footprint.encloses(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)))
	game.police_boat_lights_on = true
	game.steady_player_lights = true
	game._update_emergency_lights()
	var modules := boat.find_children("Flash*PatrolModule", "MeshInstance3D", true, false)
	assert(modules.size() == 8)
	for lamp: MeshInstance3D in modules:
		assert(lamp.is_visible_in_tree() and lamp.material_override.emission_enabled)
	for inside in [true, false]:
		game.boat_cab_view = inside
		game._update_camera(.016, true)
		assert(fitted_boat.visible != inside)
		assert(game.police_helm.is_visible_in_tree() == inside)
	game._select_police_boat(false)
	assert(boat.get_parent() == game and fitted_boat.is_visible_in_tree())
	print("Lotten has five fitted white panels. Patrol berth, lamps, helm and return passed.")
	quit()
