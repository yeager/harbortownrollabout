extends SceneTree
const Wheels = preload("res://scripts/estate_wheel_geometry.gd")
func _initialize() -> void: verify.call_deferred()
func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	var model = preload("res://vehicles/family_estate.glb").instantiate()
	root.add_child(model)
	_check_finishes(model)
	var brake: StandardMaterial3D = game._brake_lens(model)
	assert(brake != null and brake.has_meta("position_lamp"))
	game._set_rear_lights(brake, true)
	var housings := model.find_children("Wrapped tail lamp housing*", "MeshInstance3D", true, false)
	assert(housings.size() == 4)
	var surround: StandardMaterial3D = housings[0].get_active_material(0)
	assert(surround.resource_name == "Ruby rear lamp surround" and not surround.emission_enabled)
	assert(surround.albedo_color.to_html(false) == "70101e" and surround.metallic == 0.0)
	for housing in housings:
		assert(housing.get_active_material(0) == surround)
	assert(brake.emission_energy_multiplier > 2.0)
	game._set_rear_lights(brake, false)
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
		if String(part.name).begins_with("Däck") or String(part.name).begins_with("Estate brake caliper"):
			assert(part.layers == entry[5])
		if String(part.name).begins_with("Estate brake caliper"):
			assert(not wheels.has(part.get_parent()))
	for wheel in wheels:
		var combined := wheel.get_node("Batched park geometry") as MeshInstance3D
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
	game._on_vehicle_selected(game.FAMILY_ESTATE)
	game._start_game()
	game.set_process(false)
	assert(game.player_wheels.size() == 4)
	for wheel in game.player_wheels:
		assert(wheel.has_node("Batched park geometry"))
	var dirty_tyres := 0
	game._show_mud(true)
	for entry in game.muddy_parts:
		var part: MeshInstance3D = entry.part
		if String(part.name).begins_with("Däck"):
			assert(part.layers == 1 and part.get_active_material(entry.surface).next_pass == game.mud_finish)
			dirty_tyres += 1
	assert(dirty_tyres == 4)
	game._show_mud(false)
	assert(game.parked_cars[game.FAMILY_ESTATE].find_children("Batched park geometry", "MeshInstance3D", true, false).size() == 4)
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
	# Distance culling must restore masked source nodes as masked, not double them.
	var parked: Node3D = game.parked_cars[game.FAMILY_ESTATE]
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
	print("PASS Passaro per-wheel trim ", reduced, "; native LOD levels=", levels, "; pivots, calipers, forward/reverse rotation and tyre dirt retained.")
	game._finish_quit(false)

func _check_finishes(model: Node3D) -> void:
	var tyres := 0
	var liners := 0
	var panels := 0
	var lenses := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var finish := part.mesh.surface_get_material(index) as StandardMaterial3D
			if not finish:
				continue
			match finish.resource_name:
				"Tire rubber":
					if part.name.begins_with("Däck"):
						assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
						tyres += 1
					elif part.name.begins_with("Fixed wheelhouse liner"):
						assert(finish.cull_mode == BaseMaterial3D.CULL_DISABLED)
						liners += 1
				"Glacier white enamel":
					assert(finish.albedo_color.to_html(false) == "bec1c2")
					panels += 1
				"Tail lamp":
					assert(finish.albedo_color.to_html(false) == "9e101b")
					lenses += 1
	assert(tyres == 4 and liners == 4 and panels > 10 and lenses == 9)
