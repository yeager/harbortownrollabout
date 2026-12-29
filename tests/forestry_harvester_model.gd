extends SceneTree

const Model := preload("res://environment/forestry_harvester_model.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	_check_stack(game.work_vehicle_yard)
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

func _check_stack(yard: Node3D) -> void:
	var fixture := Node3D.new()
	yard._exhaust(fixture, .075, .90, Vector3.ZERO, Color.BLACK)
	var stack := fixture.get_node("Exhaust") as MeshInstance3D
	var faces := stack.mesh.get_faces()
	var rim := false
	var bore := false
	for i in range(0, faces.size(), 3):
		var a := faces[i]
		var b := faces[i+1]
		var c := faces[i+2]
		assert((c-a).cross(b-a).length_squared() > 1e-12)
		assert(Geometry3D.segment_intersects_triangle(Vector3(0,.5,0), Vector3(0,.3,0), a,b,c) == null)
		if Geometry3D.segment_intersects_triangle(Vector3(.071,1.0,.002), Vector3(.071,.20,.002), a,b,c) != null:
			rim = true
		if Geometry3D.segment_intersects_triangle(Vector3(0,.36,.002), Vector3(.070,.36,.002), a,b,c) != null:
			bore = true
	assert(rim, "Missing exhaust lip")
	assert(bore, "Missing exhaust inner wall")
	fixture.free()
