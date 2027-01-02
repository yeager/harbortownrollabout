extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.mode = "menu"
	game._on_vehicle_selected(game.DOCTOR_CAR)
	await game._start_game()
	game.set_process(false)
	check_closed_glazing(game.vehicle_model)
	var trim_count := 0
	var brake_trim := 0
	var discs := 0
	for part: MeshInstance3D in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
		if part.name.begins_with("Rotor mounting bell") or part.name == "Static_Rough_cast_brake_caliper":
			assert(part.visibility_range_end == 18.0)
			brake_trim += 1
		if part.name.begins_with("Static_Satin_brake_steel"):
			assert(part.visibility_range_end == 0.0)
			discs += 1
		if part.visibility_range_end == 18.0:
			assert(part.visibility_range_end_margin == 2.0)
			trim_count += 1
		if part.name.begins_with("Static_Soft_charcoal_dashboard") or part.name.begins_with("Front sculpted"):
			assert(part.visibility_range_end == 0.0)
	assert(trim_count == 19 and brake_trim == 5 and discs == 4)
	var driver: Node3D = game.road_driver
	var car: Node3D = game.ambulance
	var wheel: Node3D = game.cabin_wheel
	var rest := wheel.basis
	assert(wheel.get_child_count() >= 3)
	var stream: FileAccess
	if "--clearance" in OS.get_cmdline_user_args():
		stream = FileAccess.open("user://doctor.bin", FileAccess.WRITE)
		assert(stream != null)
	var visual := "--visual" in OS.get_cmdline_user_args()
	if visual:
		for layer in game.find_children("*", "CanvasLayer", true, false):
			layer.hide()
		for part in wheel.find_children("*","MeshInstance3D",true,false) + driver.find_children("*","MeshInstance3D",true,false) + game.vehicle_model.find_children("Front sculpted*","MeshInstance3D",true,false):
			part.layers = 1 << 18
		game.camera.cull_mask = 1 << 18
		game.camera.global_position = car.to_global(Vector3(-1.65,1.35,-.65))
		game.camera.look_at(car.to_global(Vector3(-.43,1.25,-.10)))
		game.camera.fov = 46
	for alma in [false,true,false]:
		game._select_player_profile(alma, false)
		var who := "Alma" if alma else "Axel"
		var selected := driver.get_node(who + " doctor legs") as Node3D
		assert(selected.is_visible_in_tree())
		for child in driver.get_children():
			if child is Node3D and "legs" in str(child.name).to_lower():
				assert(child.visible == (child == selected))
		assert(selected.find_children("*boot","MeshInstance3D",false,false).size() == 2)
		var portrait := driver.get_node("LocalPortrait") as MeshInstance3D
		assert(portrait.visible and portrait.mesh and portrait.mesh == game.local_portraits.meshes[who])
		for legacy in ["Face", "Hair", "AxelPortrait", "AlmaPortrait"]:
			assert(not driver.get_node(legacy).visible)
		assert(driver.get_meta("arms").size() == 2)
		for shoe in selected.find_children("*boot","MeshInstance3D",false,false):
			var bounds: AABB = (car.global_transform.affine_inverse() * shoe.global_transform) * shoe.get_aabb()
			print(who, " shoe ", bounds)
			assert(absf(bounds.position.y - .878) < .001)
		for turn in [1.0, .75, .5, .25, -1.0, -.75, -.5, -.25, 0.0]:
			game.steering = turn
			game._drive(0.0)
			if stream:
				stream.store_pascal_string(who + " " + str(turn))
				capture_meshes(stream, car, driver, "driver")
				capture_meshes(stream, car, game.vehicle_model, "car")
			var centre := car.to_local(wheel.global_position)
			assert(centre.distance_to(Vector3(-.45,1.204,-.464)) < .001)
			assert(is_equal_approx(wheel.basis.get_rotation_quaternion().angle_to(rest.get_rotation_quaternion()), absf(turn) * deg_to_rad(33)))
			for arm in driver.get_meta("arms"):
				var grip := wheel.to_local(arm.get_node("Hand").to_global(game.PALM_GRIP))
				var side := signf(arm.position.x)
				var target := Vector3(-side * .169 * cos(deg_to_rad(25)), .167 * sin(deg_to_rad(25)), .042 * sin(deg_to_rad(25)))
				assert(grip.distance_to(target) < .001)
				var upper: Vector3 = -arm.get_child(0).basis.y
				var lower: Vector3 = -arm.get_node("Forearm").basis.y
				var bend := rad_to_deg(upper.angle_to(lower))
				assert(bend > 20.0 and bend < 80.0, str(bend))
			if visual and absf(turn) == 1:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://" + who + str(turn) + ".png")
		print(who, " face ",car.to_local(driver.get_node("Face").global_position))
		if visual:
			for i in 6:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://" + who + ".png")
	if stream:
		stream.close()
	game._finish_quit(false)

# Export only triangle positions in car space for the offline Blender overlap test.
var geometry: Dictionary = {}
func capture_meshes(stream: FileAccess, car: Node3D, group: Node3D, label: String) -> void:
	for part: MeshInstance3D in group.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or not part.mesh:
			continue
		var local := car.global_transform.affine_inverse() * part.global_transform
		var key := [part.mesh.get_instance_id(), local]
		if not geometry.has(key):
			var points := local * part.mesh.get_faces()
			if points.is_empty():
				continue
			geometry[key] = geometry.size()
			stream.store_pascal_string("geometry")
			stream.store_32(points.size())
			stream.store_buffer(points.to_byte_array())
		stream.store_pascal_string(label)
		stream.store_pascal_string(str(group.get_path_to(part)))
		stream.store_32(geometry[key])

func check_closed_glazing(model: Node3D) -> void:
	var count := 0
	for pane: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var finish := pane.get_active_material(0) as StandardMaterial3D
		if not finish or not finish.resource_name.begins_with("Smoked blue glazing"):
			continue
		count += 1
		assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
		assert(is_equal_approx(finish.albedo_color.a, .38))
		var axis := Vector3.RIGHT if pane.name.begins_with("Front door") else Vector3.BACK
		var centre := pane.get_aabb().get_center() - axis + Vector3(.012,.008,.003)
		var faces := pane.mesh.get_faces()
		var hits := 0
		for i in range(0, faces.size(), 3):
			var hit = Geometry3D.ray_intersects_triangle(centre, axis, faces[i], faces[i+1], faces[i+2])
			if hit != null:
				hits += 1
		assert(hits == 2)
	assert(count == 4)
