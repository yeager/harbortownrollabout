extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var model = load("res://vehicles/aventaro.glb").instantiate()
	root.add_child(model)
	var wheels: Array[Node3D] = game._rig_wheels(model)
	assert(wheels.size() == 4)
	var radii := []
	for pivot in wheels:
		var tyre := pivot.find_child("Low profile tire*", false, false) as MeshInstance3D
		var rim := pivot.find_child("Forged rim*", false, false) as MeshInstance3D
		assert(tyre and rim)
		assert(rim.mesh.get_surface_count() == 1)
		var radius := float(pivot.get_meta("radius"))
		radii.append(roundi(radius * 1000))
		assert(absf((tyre.global_transform * tyre.get_aabb()).position.y) < .001)
		var relative := tyre.global_transform.affine_inverse() * rim.global_transform
		var before := rim.global_basis.get_rotation_quaternion()
		var single: Array[Node3D] = [pivot]
		game._roll_wheels(single, radius * PI / 2)
		assert(absf(before.angle_to(rim.global_basis.get_rotation_quaternion()) - PI / 2) < .01)
		assert(relative.is_equal_approx(tyre.global_transform.affine_inverse() * rim.global_transform))
	radii.sort()
	assert(radii == [335, 335, 353, 353])
	print("All four supercar rims follow their tyres at the correct radius.")
	quit()
