extends SceneTree

func _initialize() -> void:
	create_timer(110).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for index in [game.TIPPER, game.HOOKLIFT_TRUCK, game.HEAVY_RECOVERY]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		await game._start_game()
		game.set_process(false)
		for alma in [false, true]:
			game._select_player_profile(alma, false)
			var cushion = game.vehicle_model.find_child("Construction truck seat cushion", true, false)
			var inverse = game.road_driver_mount.global_transform.affine_inverse()
			var seat_box: AABB = (inverse * cushion.global_transform) * cushion.get_aabb()
			var hip: Vector3 = game.road_driver.position + Vector3.UP * .66 * game.road_driver.scale.y
			assert(absf(hip.y - (seat_box.end.y - .008)) < .001)
			assert(absf(hip.x - seat_box.get_center().x) < .001)
			var legs = game.road_driver.get_node("Tipper Alma legs" if alma else "Tipper Axel legs")
			assert(legs.is_visible_in_tree())
			assert(not game.road_driver.get_node("CarLegs").visible)
			assert(hip.x < -.4)
			var mat = game.vehicle_model.find_child("Construction truck footwell mat", true, false)
			var mat_box: AABB = (inverse * mat.global_transform) * mat.get_aabb()
			for boot in legs.get_children():
				if not String(boot.name).ends_with("boot"): continue
				var bounds: AABB = (inverse * boot.global_transform) * boot.get_aabb()
				assert(absf(bounds.position.y - mat_box.end.y) < .012, "Boot/floor height mismatch")
				assert(bounds.position.z >= mat_box.position.z-.05 and bounds.end.z <= mat_box.end.z+.05, "Boot misses floor mat")
			var roof = game.vehicle_model.find_children("Cab roof fairing*", "MeshInstance3D", true, false)[0]
			var roof_box: AABB = (inverse * roof.global_transform) * roof.get_aabb()
			var actor_top := -INF
			for part in game.road_driver.find_children("*", "MeshInstance3D", true, false):
				if part.is_visible_in_tree():
					var bounds: AABB = (inverse * part.global_transform) * part.get_aabb()
					actor_top = maxf(actor_top, bounds.end.y)
			assert(roof_box.position.y - actor_top > .10, "Insufficient headroom")
			for pattern in ["Door window surround*", "Door window bonded seal*"]:
				for part in game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false):
					assert(part.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			assert(game.cabin_wheel != null)
			var upper: Vector3 = inverse * game.cabin_wheel.to_global(Vector3(0,0,-.181))
			var lower: Vector3 = inverse * game.cabin_wheel.to_global(Vector3(0,0,.181))
			assert(upper.y > lower.y and upper.z < lower.z, "Upper steering rim must lean toward windscreen")
			for arm in game.road_driver.get_meta("arms"):
				var hand = arm.get_node("Hand")
				var palm: Vector3 = hand.to_global(game.PALM_GRIP)
				var local: Vector3 = game.cabin_wheel.to_local(palm)
				assert(absf(local.length() - game.grip_radius) < .035, "Hand misses steering rim")
			print("PASS seating ", index, " Alma=", alma, " hip=", hip, " headroom=", roof_box.position.y-actor_top)
	game._finish_quit(false)
