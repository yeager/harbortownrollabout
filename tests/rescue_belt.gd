extends SceneTree
## The dummy renderer does not retain MultiMesh data. Run with Compatibility.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Track buffer readback requires a graphical renderer")
		quit(1)
		return
	var belt := preload("res://vehicles/rescue_belt.gd").new()
	root.add_child(belt)
	var reference := MultiMesh.new()
	reference.transform_format = MultiMesh.TRANSFORM_3D
	reference.mesh = belt.multimesh.mesh
	reference.instance_count = 2*belt.COUNT
	for left in belt.STEPS:
		for right in belt.STEPS:
			belt.travel = Vector2(left,right)*belt.perimeter/belt.poses.size()
			belt.advance(0,0)
			for side in 2:
				var phase: int = left if side == 0 else right
				for j in belt.COUNT:
					var pose: Transform3D = belt.poses[j*belt.STEPS+phase]
					pose.origin.x = -.625 if side == 0 else .625
					reference.set_instance_transform(side*belt.COUNT+j,pose)
			if reference.buffer.is_empty() or reference.buffer != belt.multimesh.buffer:
				printerr("Track buffer mismatch at ",left,", ",right)
				quit(1)
				return
	print("All 1024 track phase pairs match individual transforms.")
	quit()
