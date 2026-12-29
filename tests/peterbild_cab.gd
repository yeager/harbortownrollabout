extends SceneTree

func _initialize() -> void:
	create_timer(110).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for index in [game.PETERBILD]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		await game._start_game()
		game.set_process(false)
		for model: Node3D in [game.vehicle_model, game.parked_cars[index]]:
			var hitch := model.find_child("Trailer articulation", true, false)
			var banks := hitch.find_children("Trailer seam bank*", "MultiMeshInstance3D", false, false)
			assert(banks.size() == 2)
			for bank: MultiMeshInstance3D in banks:
				assert(bank.multimesh.instance_count == 29)
				assert(bank.multimesh in game._trailer_seams)
			for seam: MeshInstance3D in hitch.find_children("Pressed side seam*", "MeshInstance3D", false, false):
				assert(not seam.visible)
		for alma in [false, true]:
			game._select_player_profile(alma, false)
			var cushion = game.vehicle_model.find_child("Peterbild seat cushion", true, false)
			var inverse = game.road_driver_mount.global_transform.affine_inverse()
			var seat_box: AABB = (inverse * cushion.global_transform) * cushion.get_aabb()
			var hip: Vector3 = game.road_driver.position + Vector3.UP * .66 * game.road_driver.scale.y
			assert(absf(hip.y - (seat_box.end.y - .008)) < .001)
			assert(absf(hip.x - seat_box.get_center().x) < .001)
			assert(hip.x < -.4, "Driver must sit on the left-hand driving side")
			var legs = game.road_driver.get_node("Peterbild Alma legs" if alma else "Peterbild Axel legs")
			assert(legs.is_visible_in_tree())
			var floor_anchor = game.vehicle_model.find_child("Peterbild footwell anchor", true, false)
			var floor_y: float = (inverse * floor_anchor.global_position).y
			for boot in legs.get_children():
				if not String(boot.name).ends_with("boot"): continue
				var bounds: AABB = (inverse * boot.global_transform) * boot.get_aabb()
				assert(absf(bounds.position.y - floor_y) < .012, "Boot/floor height mismatch")
				var hood = game.vehicle_model.find_child("Long hood", true, false)
				var hood_box: AABB = (inverse * hood.global_transform) * hood.get_aabb()
				assert(not hood_box.intersects(bounds), "Hood intrudes into the driver footwell")
			var roof = game.vehicle_model.find_child("Cab crowned roof", true, false)
			var roof_box: AABB = (inverse * roof.global_transform) * roof.get_aabb()
			var actor_top := -INF
			for part in game.road_driver.find_children("*", "MeshInstance3D", true, false):
				if part.is_visible_in_tree():
					var bounds: AABB = (inverse * part.global_transform) * part.get_aabb()
					actor_top = maxf(actor_top, bounds.end.y)
			assert(roof_box.position.y - actor_top > .10, "Insufficient headroom")
			var body = game.vehicle_model.find_child("Driver cab", true, false)
			assert(body.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			assert(game.vehicle_model.find_children("Sleeper side window*", "MeshInstance3D", true, false).size() == 2)
			for pattern in ["Two-piece windscreen*", "Cab window*", "Sleeper side window*"]:
				for pane in game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false):
					var finish = pane.get_active_material(0)
					print("CAB_GLASS ", pane.name, " mode=", finish.transparency, " alpha=", finish.albedo_color.a)
					assert(finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and finish.albedo_color.a < .5)
			assert(game.cabin_wheel != null)
			print("CAB_WHEEL ", game.road_driver_mount.to_local(game.cabin_wheel.global_position), " DRIVER ", game.road_driver.position)
			for arm in game.road_driver.get_meta("arms"):
				var hand = arm.get_node("Hand")
				var palm: Vector3 = hand.to_global(game.PALM_GRIP)
				var local: Vector3 = game.cabin_wheel.to_local(palm)
				assert(absf(local.length() - game.grip_radius) < .035, "Hand misses steering rim")
			print("PASS Peterbild seating ", index, " Alma=", alma, " hip=", hip, " headroom=", roof_box.position.y-actor_top)
		var doors = game.vehicle_model.find_children("Peterbild pressed door*", "MeshInstance3D", true, false)
		assert(doors.size() == 2)
		var inverse = game.road_driver_mount.global_transform.affine_inverse()
		for door in doors:
			assert(door.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
			var door_box: AABB = (inverse * door.global_transform) * door.get_aabb()
			for sill in game.vehicle_model.find_children("Cab rolled lower sill*", "MeshInstance3D", true, false):
				var sill_box: AABB = (inverse * sill.global_transform) * sill.get_aabb()
				assert(door_box.position.y - sill_box.end.y > .025, "Door overlaps the lower sill")
		print("PASS two opaque door panels and lower sill clearance")
		var rim = game.vehicle_model.find_child("Steering wheel rim", true, false)
		var upper := Vector3.ZERO
		var lower := Vector3.ZERO
		upper.y = -INF
		lower.y = INF
		for surface in rim.mesh.get_surface_count():
			var vertices: PackedVector3Array = rim.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for vertex in vertices:
				var point: Vector3 = game.road_driver_mount.to_local(rim.to_global(vertex))
				if point.y > upper.y: upper = point
				if point.y < lower.y: lower = point
		assert(upper.z < lower.z, "Upper steering rim must lean towards the windscreen")
	game._finish_quit(false)
