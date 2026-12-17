extends SceneTree
## Inactive candidate exercised explicitly; ordinary game has no call site.
const Wheels = preload("res://tools/experiments/kvattro_wheel_geometry.gd")
func _initialize() -> void: verify.call_deferred()
func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	var model = preload("res://vehicles/rally_coupe.glb").instantiate()
	root.add_child(model)
	var wheels: Array[Node3D] = game._rig_wheels(model)
	assert(wheels.size() == 4)
	var original: Array = []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		original.append([part, part.transform, part.get_parent(), part.mesh, part.get_active_material(0), part.layers])
	var reduced := Wheels.fit(wheels)
	assert(reduced.x - reduced.y >= 70, str(reduced))
	assert(Wheels.fit(wheels) == Vector2i.ZERO)
	var levels := 0
	for entry in original:
		var part: MeshInstance3D = entry[0]
		assert([part.transform, part.get_parent(), part.mesh, part.get_active_material(0)] == entry.slice(1,5))
		if String(part.name).begins_with("Performance tire"):
			assert(part.layers == entry[5])
	for wheel in wheels:
		var combined := wheel.get_node("Kvattro grouped wheel trim") as MeshInstance3D
		for surface in combined.mesh.get_surface_count():
			levels += Wheels.Batcher._native_lods(combined.mesh,surface).size()
		var previous: float = wheel.rotation.x
		var radius: float = wheel.get_meta("radius")
		var one: Array[Node3D] = [wheel]
		game._roll_wheels(one, 1.25, Vector3.FORWARD)
		assert(absf(angle_difference(previous - 1.25 / radius, wheel.rotation.x)) < .0001)
		game._roll_wheels(one, -1.25, Vector3.FORWARD)
		assert(absf(angle_difference(previous, wheel.rotation.x)) < .0001)
	assert(levels > 0)
	model.free()
	game._on_vehicle_selected(game.QUATTRO)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var actual_reduced:=Wheels.fit(game.player_wheels)
	assert(actual_reduced==Vector2i(92,12))
	assert(game.player_wheels.size() == 4)
	for wheel in game.player_wheels:
		assert(wheel.has_node("Kvattro grouped wheel trim"))
	var dirty_tyres := 0
	game._show_mud(true)
	for entry in game.muddy_parts:
		var part: MeshInstance3D = entry.part
		if String(part.name).begins_with("Performance tire"):
			assert(part.layers == 1 and part.get_active_material(entry.surface).next_pass == game.mud_finish)
			dirty_tyres += 1
	assert(dirty_tyres == 4)
	game._show_mud(false)
	# Selected display car is normally hidden; restore its explicit parked role
	# before invoking the visibility-preserving batcher.
	game.parked_cars[game.QUATTRO].show()
	var parked_wheels:Array[Node3D]=game._rig_wheels(game.parked_cars[game.QUATTRO])
	assert(Wheels.fit(parked_wheels)==Vector2i(92,12))
	assert(game.parked_cars[game.QUATTRO].find_children("Kvattro grouped wheel trim", "MeshInstance3D", true, false).size() == 4)
	# Exercise the real pedal/drive path and its per-frame wheel travel.
	var forward: Vector3 = -game.ambulance.basis.z
	for command in ["ui_up", "ui_down"]:
		Input.action_press(command)
		if command == "ui_down":
			# Brake to a stop before measuring reverse travel; do not count
			# the forward stopping distance as a failed reverse movement.
			for frame in range(240):
				game._drive(1.0 / 60.0)
				if game.speed <= 0.0: break
			assert(game.speed <= 0.0)
			# Reverse is a fresh press after releasing the latched stop brake.
			Input.action_release(command)
			game._drive(1.0 / 60.0)
			Input.action_press(command)
		var start: Vector3 = game.ambulance.position
		for frame in range(120):
			var before: Vector3 = game.ambulance.position
			var angles: Array[float] = []
			for wheel in game.player_wheels: angles.append(wheel.rotation.x)
			game._drive(1.0 / 60.0)
			var travel: float = (game.ambulance.position - before).dot(forward)
			for index in game.player_wheels.size():
				var wheel: Node3D = game.player_wheels[index]
				var expected: float = angles[index] + game._wheel_spin_sign(wheel, forward) * travel / float(wheel.get_meta("radius"))
				assert(absf(angle_difference(expected, wheel.rotation.x)) < .0002)
		Input.action_release(command)
		var distance: float = (game.ambulance.position - start).dot(forward)
		assert(distance > .1 if command == "ui_up" else distance < -.1, str(command, " travel=", distance))
	# The same normal input path must turn the front knuckles, with grouped
	# children remaining rigid in each rolling wheel's local coordinates.
	var local_groups:Dictionary={}
	for wheel in game.player_wheels:local_groups[wheel]=wheel.get_node("Kvattro grouped wheel trim").transform
	Input.action_press("ui_left")
	for frame in 30:game._drive(1.0/60.0)
	Input.action_release("ui_left")
	assert(game.front_knuckles.size()==2)
	assert(game.front_knuckles.any(func(knuckle:Node3D)->bool:return absf(knuckle.rotation.y)>.01))
	for wheel in local_groups:assert(wheel.get_node("Kvattro grouped wheel trim").transform==local_groups[wheel])
	# Distance culling must restore masked source nodes as masked, not double them.
	var parked: Node3D = game.parked_cars[game.QUATTRO]
	parked.show() # Exercise its parked role after the driven-wheel checks.
	var layers: Dictionary = {}
	for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false): layers[part] = part.layers
	game.limit_parked_vehicle_view = true
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 100.0
	game._update_parked_render_distance()
	for part in layers: assert(part.layers == 0)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 10.0
	game._update_parked_render_distance()
	for part in layers: assert(part.layers == layers[part])
	print("PASS Kvattro per-wheel trim ", reduced, "; native LOD levels=", levels, "; pivots, steering, forward/reverse rotation and tyre dirt retained.")
	game._finish_quit(false)
