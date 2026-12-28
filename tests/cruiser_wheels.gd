extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var model = load("res://vehicles/raggarbil.glb").instantiate()
	root.add_child(model)
	var wheels: Array[Node3D] = game._rig_wheels(model)
	assert(wheels.size() == 4)
	for pivot in wheels:
		var tyre := pivot.find_child("Däck*", false, false) as MeshInstance3D
		var rim := pivot.find_child("Alloy wheel*", false, false) as MeshInstance3D
		assert(tyre and rim)
		assert(tyre.mesh.get_surface_count() == 2)
		var band := false
		for surface in 2:
			var finish := tyre.mesh.surface_get_material(surface) as StandardMaterial3D
			if finish.resource_name == "Warm white sidewall":
				band = true
				assert(finish.metallic < .01 and finish.roughness > .6)
				assert(tyre.mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size() == 48 * 6)
		assert(band)
		var relative := tyre.global_transform.affine_inverse() * rim.global_transform
		var before := tyre.global_basis
		var single: Array[Node3D] = [pivot]
		game._roll_wheels(single, .35 * PI / 2)
		assert(absf(before.get_rotation_quaternion().angle_to(tyre.global_basis.get_rotation_quaternion()) - PI / 2) < .01)
		assert(relative.is_equal_approx(tyre.global_transform.affine_inverse() * rim.global_transform))
	model.free()
	print("All four whitewalls and rims roll together.")
	quit()
