extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var pet := preload("res://characters/komodo.gd").new()
	root.add_child(pet)
	pet.hand = Node3D.new()
	pet.add_child(pet.hand)
	pet.hand.position = Vector3(-.44,.78,.1)
	var band := pet.get_node("ChestBand") as MeshInstance3D
	var eye := pet.get_node("LeadEye") as MeshInstance3D
	var strap_bounds := band.transform * band.get_aabb()
	var eye_bounds := eye.transform * eye.get_aabb()
	assert(strap_bounds.intersects(eye_bounds))
	assert(eye_bounds.has_point(pet.collar_ring.position))
	assert(pet.feet.size() == 4)
	var contacts := 0
	for frame in 129:
		pet.advance(0.0 if frame == 0 else TAU / (128 * 7.4))
		var planted := 0
		for foot in pet.feet:
			var toes := foot.get_node("ClawedToes") as MeshInstance3D
			var points: PackedVector3Array = toes.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			var low := INF
			for point in points:
				low = minf(low, toes.to_global(point).y)
			assert(low >= 0.0 and low < .046)
			if low < .001:
				planted += 1
		assert(planted >= 2)
		if frame == 0:
			assert(planted == 4)
		contacts += planted
		for link in pet.lead:
			assert((link.transform * (Vector3.UP * .5)).y >= pet.collar_ring.position.y - .00001)
		var first := pet.lead.front() as MeshInstance3D
		assert((first.transform * (Vector3.DOWN * .5)).is_equal_approx(pet.hand.position))
		var last := pet.lead.back() as MeshInstance3D
		assert((last.transform * (Vector3.UP * .5)).is_equal_approx(pet.collar_ring.position))
	print("Checked 129 poses, ", contacts, " planted feet and lead attachment.")
	pet.free()
	quit()
