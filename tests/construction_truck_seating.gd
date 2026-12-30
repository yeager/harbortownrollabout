extends SceneTree

func _initialize() -> void:
	create_timer(110).timeout.connect(func(): quit(1))
	run.call_deferred()

func check_panes(truck: Node3D) -> void:
	for label in ["Wide windscreen", "Door window", "Door window_001"]:
		var pane := truck.find_child(label, true, false) as MeshInstance3D
		var glass := pane.get_active_material(0) as StandardMaterial3D
		assert(glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
		assert(glass.cull_mode == BaseMaterial3D.CULL_BACK)
		# A ray through the closed pane must meet outward faces on both sides.
		var bounds := pane.transform * pane.get_aabb()
		var axis := Vector3.BACK if label == "Wide windscreen" else Vector3.RIGHT
		var centre := bounds.get_center() + Vector3(.012,.017,.013)
		var faces := pane.transform * pane.mesh.get_faces()
		for direction: Vector3 in [axis, -axis]:
			var start := centre - direction
			var distance := INF
			var facing := false
			for i in range(0, faces.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(start, direction, faces[i], faces[i+1], faces[i+2])
				if hit != null and start.distance_to(hit) < distance:
					distance = start.distance_to(hit)
					facing = Plane(faces[i], faces[i+1], faces[i+2]).normal.dot(direction) < 0
			assert(facing, label + " is missing its near face")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	check_panes(game.work_vehicle_yard.mill_truck)
	for index in [game.TIPPER, game.HOOKLIFT_TRUCK, game.HEAVY_RECOVERY]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		await game._start_game()
		game.set_process(false)
		check_panes(game.vehicle_model)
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
			if index == game.HEAVY_RECOVERY:
				game._refresh_ui()
				assert(game.camera_button.visible and not game.cockpit_view)
				game.camera_button.pressed.emit()
				var eye: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0,.0139,-.1073))
				assert(game.cockpit_view and game.camera.global_position.distance_to(eye) < .005)
				assert(game.camera.is_position_in_frustum(game.dash_speed.global_position))
				game.camera_button.pressed.emit()
				assert(not game.cockpit_view and game.camera.global_position.distance_to(eye) > 1.0)
			print("PASS seating ", index, " Alma=", alma, " hip=", hip, " headroom=", roof_box.position.y-actor_top)
	game._finish_quit(false)
