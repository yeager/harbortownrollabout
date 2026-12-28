extends SceneTree

const Model := preload("res://environment/forestry_harvester_model.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	var machine := Node3D.new()
	game.add_child(machine)
	var parts: Dictionary = Model.new().build(machine, game.work_vehicle_yard)
	if parts.wheels.size() != 8 or parts.bogies.size() != 4:
		printerr("Missing wheel or bogie")
		quit(1)
		return
	for i in 4:
		var first: Node3D = parts.wheels[i * 2]
		var second: Node3D = parts.wheels[i * 2 + 1]
		assert(first.global_position.distance_to(second.global_position) > 1.22)
		parts.bogies[i].rotation.x = .18
		first.rotate_object_local(Vector3.RIGHT, .4)
	var front: Node3D = parts.front
	var cab: Node3D = parts.cab
	var before := cab.global_position
	front.rotation.y = .3
	assert(cab.global_position.distance_to(before) > .2)
	var boom: Node3D = parts.boom
	var head: Node3D = parts.head
	var rollers: Model.FeedRollers = head.get_node("Feed roller teeth").multimesh
	assert(rollers == parts.rollers and rollers.instance_count == 2)
	var cheeks := head.find_children("Head cheek*", "MeshInstance3D", false, false)
	assert(cheeks.size() == 2)
	for index in 2:
		var pose := rollers.poses[index]
		assert(is_equal_approx(pose.origin.x, -.35 if index == 0 else .35))
		var bounds := pose * rollers.mesh.get_aabb()
		assert(absf(bounds.size.y - .35) < .001)
		assert(bounds.size.x > .33 and bounds.size.z > .32)
		for cheek: MeshInstance3D in cheeks:
			assert(not bounds.intersects(cheek.transform * cheek.get_aabb()))
	before = head.global_position
	boom.rotation.x = .2
	assert(head.global_position.distance_to(before) > .4)
	var stick: Node3D = parts.stick
	before = head.global_position
	stick.rotation.x = -.3
	assert(head.global_position.distance_to(before) > .2)
	assert(machine.find_child("Rounded engine enclosure", true, false) is MeshInstance3D)
	print("FORESTRY_HARVESTER_MODEL_PASS eight wheels bogies articulation crane head Bob enclosure")
	game._finish_quit(false)
