extends SceneTree
const Seats = preload("res://scripts/tram_seat_instances.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var car := Node3D.new()
	root.add_child(car)
	var cushion := BoxMesh.new()
	var support := BoxMesh.new()
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color.BLUE
	var gray := StandardMaterial3D.new()
	gray.albedo_color = Color.GRAY
	var chairs: Array[MeshInstance3D] = []
	for i in 2:
		var chair := MeshInstance3D.new()
		chair.name = "Moquette seat %d" % i
		chair.mesh = cushion
		chair.material_override = blue.duplicate()
		if i == 1: chair.material_override.albedo_color = Color.RED
		car.add_child(chair)
		chair.position = Vector3(i * 2, 0, i)
		chair.rotation.y = i * .4
		chairs.append(chair)
		var pedestal := MeshInstance3D.new()
		pedestal.name = "Seat pedestal"
		pedestal.mesh = support
		pedestal.material_override = gray.duplicate()
		chair.add_child(pedestal)
		pedestal.position.y = .3
	assert(Seats.build(car) == Vector2i(2, 1))
	assert(chairs.all(func(chair: MeshInstance3D) -> bool: return chair.layers == 1), "Different private upholstery colors must remain separate")
	assert(chairs[0].material_override.albedo_color == Color.BLUE and chairs[1].material_override.albedo_color == Color.RED)
	var view := car.get_node("Static seat instances 0") as MultiMeshInstance3D
	var sources: Array = view.get_meta(Seats.SOURCES_META)
	for source: MeshInstance3D in sources:
		assert(source.layers == 0 and source.is_visible_in_tree())
		assert(view.material_override != source.get_active_material(0), "Original private resources must remain independent")
		assert(view.multimesh.custom_aabb.grow(.00001).encloses(Seats.local_pose(car,source) * source.get_aabb()))
	car.position = Vector3(30, 2, -18)
	car.rotation.y = .7
	assert(view.global_transform.is_equal_approx(car.global_transform))
	assert(Seats.build(car) == Vector2i.ZERO)
	print("Tram seat instances: distinct private upholstery, retained child visibility, bounds, original material ownership, car motion and idempotence passed")
	car.queue_free()
	quit()
