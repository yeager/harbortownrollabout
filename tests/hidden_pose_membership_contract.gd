extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var game := Node3D.new()
	root.add_child(game)
	var pose = preload("res://tools/experiments/lazy_driving_pose.gd").new()
	pose.configure(func(target):
		for index in 2:
			var mesh := MeshInstance3D.new()
			mesh.mesh = BoxMesh.new()
			mesh.position = Vector3(index, 2, 3)
			target.add_child(mesh)
	)
	game.add_child(pose)
	var control = preload("res://tools/experiments/hidden_pose_membership.gd").new()
	control.prepare(game)
	assert(pose.realized and not pose.visible and control.mesh_count() == 2)
	var ids := pose.get_children().map(func(child): return child.get_instance_id())
	for cycle in 4:
		control.set_detached(true)
		assert(pose.get_child_count() == 0)
		assert(control.mesh_count() == 2)
		control.set_detached(true)
		control.restore()
		assert(pose.get_children().map(func(child): return child.get_instance_id()) == ids)
	game.free()
	print("PASS: hidden pose membership preserves allocations, local transforms, identity and child order")
	quit()
