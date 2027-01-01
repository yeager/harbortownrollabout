extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var rims := {
		1: "Steering wheel rim", 2: "Crew cab steering rim", 3: "Steering wheel rim",
		4: "Steering wheel rim", game.RECOVERY: "Crew cab steering rim",
		game.SPORT_SEDAN: "Steering rim", game.CLASSIC_ESTATE: "Steering rim",
		game.CLASSIC_FASTBACK: "Saav steering rim", game.ELECTRIC_SEDAN: "Teslo steering rim",
		game.BUS: "Bus steering wheel", game.PORSCHE: "Steering wheel rim",
		game.MINI_CABRIO: "Three spoke steering wheel", game.MONSTER_TRUCK: "Steering wheel",
		game.A_TRACTOR: "Cab steering rim", game.CLASSIC_CRUISER: "Cruiser steering rim",
		game.WHEEL_LOADER: "Steering wheel", game.FOOD_TRUCK: "Steering rim",
		game.MOWER: "Steering wheel", game.QUATTRO: "Steering wheel rim",
		game.MULTUM: "Cabin steering rim", game.VOVLO_434: "Cabin steering wheel rim",
		game.FAMILY_ESTATE: "Steering wheel rim", game.GULLWING: "Steering wheel rim",
		game.PAVER: "Paver steering wheel rim", game.SNOW_BLOWER: "Steering wheel rim",
		game.SWEEPER: "Steering wheel",
		game.CHEVRAY_G20: "Steering wheel rim", game.SYBERTRAK: "Steering wheel rim",
	}
	for index in [game.ROAD_MARKER, game.VACUUM_TRUCK, game.TIMBER_TRUCK, game.PUMP_TRUCK, game.BUCKET_TRUCK, game.CONTAINER_TRUCK]:
		rims[index] = "Work truck steering wheel"
	for index: int in rims:
		game._on_vehicle_selected(index)
		for vehicle: Node3D in [game.ambulance, game.parked_cars[index]]:
			var wheel := vehicle.find_child(rims[index], true, false) as Node3D
			if wheel == null:
				printerr("Missing steering wheel on ", game.VEHICLE_NAMES_ALL[index])
				quit(1)
				return
			var rim := wheel as MeshInstance3D
			if index == game.ELECTRIC_SEDAN:
				check_electric_spokes(vehicle, rim)
			if rims[index] == "Work truck steering wheel":
				rim = wheel.get_node("Work truck steering rim") as MeshInstance3D
				assert(rim.mesh is TorusMesh and is_equal_approx(rim.mesh.outer_radius, .181))
				assert(rim.mesh.get_faces().size() <= 800 * 3)
				var hub := wheel.get_node("Steering spoke") as MeshInstance3D
				assert(hub.mesh == preload("res://environment/work_vehicle_yard.gd")._work_steering_hub())
				assert(is_equal_approx(hub.get_aabb().position.y, -.10))
				var column := wheel.get_parent().get_node("Steering column") as MeshInstance3D
				var joint := column.position - column.basis.y * column.get_aabb().size.y * .5
				assert(joint.distance_to(wheel.position - wheel.basis.y * .10) < .001)
				assert(is_equal_approx(rim.mesh.inner_radius, .150))
				assert(rim.mesh == preload("res://environment/work_vehicle_yard.gd")._work_steering_rim())
			elif not rim:
				for child in wheel.get_children():
					if child is MeshInstance3D and child.mesh is TorusMesh:
						rim = child
						break
			if not rim or not faces_driver(vehicle, rim):
				printerr("Steering wheel rake is reversed or flat on ", game.VEHICLE_NAMES_ALL[index])
				quit(1)
				return
	for machine: Node3D in [game.paving.large, game.paving.small]:
		var rim := machine.find_child("*steering*rim", true, false) as MeshInstance3D
		if not rim or not faces_driver(machine, rim, 1.0):
			printerr("Incorrect steering wheel rake on a paving roller")
			quit(1)
			return
	var forklift: Node3D = game.warehouse.loader
	if not faces_driver(forklift, game.warehouse.fork_steering_wheel):
		printerr("Incorrect steering wheel rake on the warehouse forklift")
		quit(1)
		return
	var imported_rims := {
		"police_suv": "Patrol steering rim",
		"foord_t": "Steering wheel rim",
		"willis_jip": "Steering wheel rim",
		"sprintera_kebab": "Cab three spoke steering rim",
		"traffic_suv_blue": "Steering wheel rim",
		"traffic_suv_silver": "Steering wheel rim",
		"trionn_530": "Cab steering wheel rim",
		"road_roller": "Road roller steering rim",
		"police_minibus": "Cab steering wheel rim",
	}
	for id: String in imported_rims:
		var vehicle := (load("res://vehicles/%s.glb" % id) as PackedScene).instantiate() as Node3D
		root.add_child(vehicle)
		var rim := vehicle.find_child(imported_rims[id], true, false) as MeshInstance3D
		if not rim or not faces_driver(vehicle, rim, 1.0):
			printerr("Incorrect steering wheel rake on ", id)
			quit(1)
			return
		if id in ["foord_t", "willis_jip"]:
			var wheels := vehicle.find_children("Rolling wheel*", "Node3D", true, false)
			assert(wheels.size() == 4)
			for wheel: Node3D in wheels:
				var start := wheel.rotation.x
				wheel.rotate_object_local(Vector3.RIGHT, .45)
				assert(is_equal_approx(wheel.rotation.x, start + .45))
				wheel.rotate_object_local(Vector3.RIGHT, -.90)
				assert(is_equal_approx(wheel.rotation.x, start - .45))
				wheel.rotate_object_local(Vector3.RIGHT, .45)
		vehicle.free()
	var support := game.work_vehicle_yard.mill_truck as Node3D
	var support_rim := support.find_child("Driver steering wheel", true, false).get_child(0) as MeshInstance3D
	assert(support_rim.mesh.get_faces().size() == 800 * 3)
	var support_wheel := support_rim.get_parent() as Node3D
	var cab := support_wheel.get_parent() as Node3D
	var driver := cab.get_node("Driver") as Node3D
	var cushion := cab.get_node("Driver seat cushion") as MeshInstance3D
	var pad := cushion.transform * cushion.get_aabb()
	var shell := cab.find_child("Cab pressed lower shell", true, false) as MeshInstance3D
	for boot: MeshInstance3D in driver.get_node("Seated legs").find_children("*boot", "MeshInstance3D", true, false):
		var bounds := cab.global_transform.affine_inverse() * boot.global_transform * boot.get_aabb()
		assert(not boot.visible and (shell.transform * shell.get_aabb()).encloses(bounds))
	assert(is_equal_approx(pad.position.y, (shell.transform * shell.get_aabb()).end.y))
	var hips := driver.get_node("TrouserSeat") as MeshInstance3D
	assert(absf((driver.transform * hips.transform * hips.get_aabb()).position.y - pad.end.y) < .002)
	var jacket := driver.get_node("Jacket") as MeshInstance3D
	var torso := driver.transform * jacket.transform * jacket.get_aabb()
	var fitted := 0
	for back: MeshInstance3D in cab.find_children("Cab seat back*", "MeshInstance3D", true, false):
		var bounds := back.transform * back.get_aabb()
		if absf(bounds.get_center().x - torso.get_center().x) > .02:
			continue
		assert(absf(torso.position.z - bounds.end.z) < .01)
		assert(bounds.position.y <= pad.end.y and bounds.end.y >= torso.end.y)
		fitted += 1
	assert(fitted == 1)
	var roof := cab.find_child("Cab roof fairing", true, false) as MeshInstance3D
	var hair := driver.get_node("Hair") as MeshInstance3D
	assert((roof.transform * roof.get_aabb()).position.y - (driver.transform * hair.transform * hair.get_aabb()).end.y > .05)
	var shaft := support_wheel.get_parent().get_node("Steering column") as MeshInstance3D
	var joint := shaft.position - shaft.basis.y * shaft.get_aabb().size.y * .5
	assert(joint.distance_to(support_wheel.position - support_wheel.basis.y * .10) < .001)
	for arm: Node3D in support_wheel.get_parent().get_node("Driver").get_meta("arms"):
		var palm := support_wheel.to_local(arm.get_node("Hand").to_global(game.PALM_GRIP))
		assert(absf(palm.length() - .16) < .003 and absf(palm.y) < .003)
		var wrist := support_wheel.to_local(arm.get_node("Hand").to_global(Vector3.UP * .060))
		assert(wrist.y > .055, "Milling truck cuff overlaps the steering grip")
	var handler := game.construction_site.get_node("ParkedMerlooP256") as Node3D
	var handler_rim := handler.find_child("Cab steering wheel rim", true, false) as MeshInstance3D
	for check in [[support, support_rim,-1.0], [handler,handler_rim,1.0],
			[game.launch,game.launch_helm,-1.0], [game.police_boat,game.police_helm,-1.0]]:
		if not faces_driver(check[0], check[1], check[2]):
			printerr("Incorrect steering wheel rake on ", check[0].name)
			quit(1)
			return
	for title in ["Passenger helm wheel", "Workboat helm wheel", "Helm wheel rim"]:
		var rims_at_quay: Array[Node] = game.find_children(title, "MeshInstance3D", true, false)
		assert(not rims_at_quay.is_empty())
		for rim: MeshInstance3D in rims_at_quay:
			var mount := rim.get_parent() as Node3D
			if title == "Helm wheel rim":
				var rim_to_mount := mount.global_transform.affine_inverse() * rim.global_transform
				var up_on_rim := rim_to_mount.basis * Vector3.RIGHT
				if up_on_rim.y <= 0.0 or up_on_rim.x >= 0.0:
					printerr("Incorrect steering wheel rake on a moored small boat")
					quit(1)
					return
			elif not faces_driver(mount,rim):
				printerr("Incorrect steering wheel rake on ", title)
				quit(1)
				return
	print("Steering wheel rake checked in both road instances for ", rims.size(), " vehicles, ", imported_rims.size(), " imported models, and the work vehicles and boat helms in the town.")
	game._finish_quit(false)

func faces_driver(vehicle: Node3D, rim: MeshInstance3D, forward_z := -1.0) -> bool:
	var rim_to_vehicle := vehicle.global_transform.affine_inverse() * rim.global_transform
	var centre := rim.get_aabb().get_center()
	var cross := 0.0
	var spread := 0.0
	for surface in rim.mesh.get_surface_count():
		var vertices: PackedVector3Array = rim.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		for vertex in vertices:
			var offset := rim_to_vehicle.basis * (vertex - centre)
			cross += offset.y * offset.z
			spread += offset.y * offset.y + offset.z * offset.z
	# Road vehicles move along -Z. A higher point on the rim must sit farther forward.
	return cross * forward_z > .04 * spread


func check_electric_spokes(vehicle: Node3D, rim: MeshInstance3D) -> void:
	var hub := vehicle.find_child("Teslo steering wheel hub", true, false) as MeshInstance3D
	var spokes := vehicle.find_children("Teslo steering spoke*", "MeshInstance3D", true, false)
	assert(spokes.size() == 3)
	assert(absf(hub.global_basis.z.dot(rim.global_basis.y)) > .999)
	for spoke: MeshInstance3D in spokes:
		# Cast inward from the middle of the bar to both joining surfaces.
		for joint: MeshInstance3D in [hub, rim]:
			var surface := TriangleMesh.new()
			assert(surface.create_from_faces(joint.mesh.get_faces()))
			var origin := joint.to_local(spoke.global_position)
			var direction := joint.global_basis.inverse() * spoke.global_basis.y
			var hit := surface.intersect_ray(origin, -direction if joint == hub else direction)
			assert(not hit.is_empty())
			assert(origin.distance_to(hit.position) < spoke.get_aabb().size.y * .5 - .003)
