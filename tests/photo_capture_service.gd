extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var service := preload("res://scripts/photo_capture.gd").new()
	var actor := Node3D.new()
	var camera := Camera3D.new()
	root.add_child(actor)
	root.add_child(camera)
	actor.global_position = Vector3(3, 0, 4)
	var pose: Transform3D = service.photo_pose(actor, camera)
	assert(pose.origin.y > actor.global_position.y)
	assert((-pose.basis.z).dot((actor.global_position + Vector3.UP * 1.4 - pose.origin).normalized()) > .99)
	assert(service.picture_folder().is_absolute_path())
	var distances := {}
	for name in ["ambulance", "city_bus", "brandbil"]:
		var vehicle := Node3D.new()
		root.add_child(vehicle)
		var model := load("res://vehicles/%s.glb" % name).instantiate() as Node3D
		vehicle.add_child(model)
		model.rotation.y = PI
		distances[name] = service.photo_pose(vehicle, camera).origin.distance_to(vehicle.global_position)
		vehicle.queue_free()
	assert(distances.city_bus > distances.ambulance)
	assert(distances.brandbil > distances.ambulance)
	var invalid: Dictionary = await service.capture(null, camera, actor)
	assert(not invalid.ok and not service.busy)
	service.busy = true
	var duplicate: Dictionary = await service.capture(root, camera, actor)
	assert(not duplicate.ok and service.busy)
	service.busy = false
	print("PASS screenshot folder and elevated front three-quarter pose")
	quit()
