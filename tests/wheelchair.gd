extends SceneTree
const Geometry = preload("res://tests/support/render_geometry.gd")

func _initialize() -> void:
	check.call_deferred()

func check_spokes(game: Node, wheel: Node3D, side: float) -> bool:
	var spokes := wheel.get_node("Spokes") as MeshInstance3D
	if spokes.material_override.emission_enabled or spokes.material_override.metallic < .5:
		return false
	if spokes.mesh.get_surface_count() != 1:
		return false
	var actual := Geometry.triangles(spokes.mesh)
	var reference := Node3D.new()
	for k in 20:
		var ray := Vector3.UP.rotated(Vector3.RIGHT, TAU*k/20)
		game._tube_between(reference, Vector3.RIGHT*(.024 if k%2 else -.024), ray*.272, .0026, spokes.material_override, 6)
		if k%4 == 0:
			var start := ray*.265
			game._tube_between(reference, start, start + Vector3.RIGHT*side*.049, .005, spokes.material_override, 6)
	var expected := PackedVector3Array()
	for tube: MeshInstance3D in reference.get_children():
		expected.append_array(tube.transform * Geometry.triangles(tube.mesh))
	reference.free()
	if actual.size() != expected.size() or actual.size() != 25 * 24 * 3:
		return false
	var deviation := 0.0
	for i in actual.size():
		deviation = maxf(deviation, actual[i].distance_to(expected[i]))
	print("Spoke corners ", actual.size(), " maximum deviation (m) ", deviation)
	return deviation < .000001

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var rider: Dictionary = game.walker_data.filter(func(item): return item.has("chair")).front()
	var actor: Node3D = rider.actor
	var start := actor.position
	var rail: Array[AABB] = game.tram.rail_bounds()
	for i in 60:
		game._update_pedestrians(1.0/60, rail)
	print("Travel ", actor.position.distance_to(start), " wheel ", rider.chair.wheels[0].rotation)
	if "--capture" in OS.get_cmdline_user_args():
		var cam := Camera3D.new()
		game.add_child(cam)
		cam.make_current()
		cam.fov = 45
		for layer in root.find_children("*","CanvasLayer",true,false):
			layer.visible = false
		for i in 2:
			cam.position = actor.to_global([Vector3(1.76,1.08,-1.89),Vector3(2.6,.79,0)][i])
			cam.look_at(actor.to_global(Vector3(0,.79,-.08)))
			for frame in 5: await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://axchair%d.png" % i)
	var travel := actor.position.distance_to(start)
	var ok := absf(travel - 1.12) < .001
	for wheel in rider.chair.wheels:
		ok = ok and wheel.basis.is_equal_approx(Basis(Vector3.RIGHT, -travel / wheel.position.y))
	var previous: float = rider.direction
	var turns := 0
	var swivel := 0.0
	for index in [0, 2]:
		ok = check_spokes(game, rider.chair.wheels[index], float(index-1)) and ok
	for frame in 1100:
		game._update_pedestrians(.05, rail)
		if not rider.chair.valid_state(rider.chair.checkpoint(rider), rider.stretch):
			print("Invalid checkpoint at frame ", frame, " ", rider.chair.checkpoint(rider))
			ok = false
			break
		for fork: Node3D in rider.chair.forks:
			swivel = maxf(swivel, absf(fork.rotation.y))
			var caster: Node3D = fork.get_child(0)
			var axle: Vector3 = fork.transform * caster.position
			for sign_x in [-1, 1]:
				var edge: Vector3 = axle + fork.basis.z * (.078 * sign_x)
				if not rider.chair.BODY_BOUNDS.has_point(edge):
					ok = false
			if absf(caster.global_position.y - actor.position.y - .078) > .001:
				ok = false
		if rider.direction != previous:
			turns += 1
			previous = rider.direction
		if not actor.position.is_finite() or absf(actor.position.y - start.y) > .12:
			ok = false
	print("Maximum swivel ", swivel)
	ok = ok and swivel > 1.0
	for fork: Node3D in rider.chair.forks:
		ok = ok and absf(fork.rotation.y) < .01
	print("Turns ", turns, " finish ", actor.position, " wheel check ", ok)
	game._finish_quit(false, 0 if ok and turns >= 2 else 1)
