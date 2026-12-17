extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var fire: Dictionary
	var car: Dictionary
	for item in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = item
		elif item.model.scene_file_path == "res://vehicles/police_suv.glb":
			car = item
	if fire.is_empty() or car.is_empty():
		printerr("Missing traffic models")
		quit(1)
		return
	var start: Transform3D = game.ambulance.transform
	var failures := 0
	for item in [fire,car]:
		game.traffic_data.clear()
		game.traffic_data.append(item)
		for side in [-1,1]:
			for steps in [1,5,15]:
				for reverse in [false,true]:
					game.ambulance.transform = start
					game.dumper_vehicle.synchronize_from_actor()
					game.dumper_vehicle.follow_road(game)
					var footprint: Rect2 = game.dumper_vehicle.actor_footprint()
					var route := Curve3D.new()
					for x in [-25,25]:
						route.add_point(start * Vector3(x*side,0,footprint.end.y+item.width+.45))
					item.route = route
					item.cruise = 16.0
					item.distance = 25.0 - item.length - footprint.end.x - .45
					item.speed = 16.0
					item.yield_offset = 0.0
					game._place_traffic(item)
					game.speed = -5.0 if reverse else 0.0
					game.mouse_brake = reverse
					var before := float(item.distance)
					for tick in steps:
						game._process(.25 / steps)
						var local: Vector3 = game.ambulance.to_local(item.actor.global_position)
						var lateral: float = absf(local.x) - item.length - footprint.end.x
						var rear: float = local.z - item.width - footprint.end.y
						if lateral < -.001 and rear < -.001:
							var truck = game.dumper_vehicle
							var obstacle: AABB = game._traffic_bounds(item)
							for part in truck.collider.compound:
								var mount: Node3D = truck.rig.roles.front if part.frame == "front" else truck.model
								var frame := mount.global_transform
								if part.has("wheel_index"):
									frame.origin += truck.rig.roles[truck.rig.WHEEL_ROLES[part.wheel_index]].global_position - frame * Vector3(part.center)
								if truck.collider.overlaps_3d(part,frame,obstacle,0.0):
									printerr("Contact ",part.kind," ",part.center)
									failures += 1
									break
					var step: float = (start.affine_inverse() * game.ambulance.position).z
					var travel := float(item.distance) - before
					print(item.model.scene_file_path," steps ",steps," side ",side," reverse ",reverse," step ",step," travel ",travel)
					if reverse:
						if steps == 1 and (step < .5 or travel > .45): failures += 1
						if maxf(step,travel) < .5: failures += 1
						game.mouse_brake = false
						game.speed = 0.0
						var stopped := float(item.distance)
						for tick in 40:
							game._process(.05)
							if item.distance >= stopped + 1.0: break
						if steps > 1 and item.distance < stopped + 1.0:
							printerr("Stalled alongside ", item.model.scene_file_path, " ", item.distance - stopped)
							failures += 1
					elif absf(step) > .001 or travel < 3.5:
						failures += 1
	if failures:
		printerr("Reverse crossing failures ",failures)
		quit(1)
		return
	game._finish_quit(false)
