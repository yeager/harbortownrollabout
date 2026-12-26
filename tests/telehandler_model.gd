extends SceneTree

const Model := preload("res://environment/telehandler_model.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var machine := Node3D.new()
	game.add_child(machine)
	var parts := Model.new().build(machine, game.work_vehicle_yard)
	if parts.steering_knuckles.size() != 4 or not machine.get_node_or_null("Rounded engine cover") is MeshInstance3D:
		printerr("Telehandler wheels or Bob engine cover missing")
		quit(1)
		return
	for joint: Node3D in parts.steering_knuckles:
		joint.rotation.y = .3 if joint.position.z < 0 else -.3
		if absf(joint.rotation.y) < .29:
			printerr("Telehandler steering joint did not turn")
			quit(1)
			return
	var boom: Node3D = parts.boom
	var forks: Node3D = parts.forks
	var before := forks.global_position
	boom.rotation.x = .55
	if forks.global_position.y <= before.y + 1.0:
		printerr("Telehandler forks did not lift with the boom")
		quit(1)
		return
	var extension: Node3D = parts.extension
	before = forks.global_position
	extension.position.z -= .5
	if forks.global_position.distance_to(before) < .49:
		printerr("Telehandler fork carriage did not follow extension")
		quit(1)
		return
	print("Telehandler imported hood, four steering joints, boom and fork extension verified")
	game.queue_free()
	await process_frame
	quit()
