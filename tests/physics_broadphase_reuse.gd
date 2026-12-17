extends SceneTree
## General rigid-body broadphase smoke: insertion, movement, removal and reuse.
## This does not exercise DynamicBVH, which the Godot Physics soft-body trees use.
func _initialize() -> void:
	create_timer(30,true,false,true).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var bodies: Array[StaticBody3D] = []
	for cycle in 4:
		for index in 64:
			var body := StaticBody3D.new()
			body.name = "Body%d" % index
			var collider := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(.5,.5,.5)
			collider.shape = shape
			body.add_child(collider)
			world.add_child(body)
			body.position = Vector3((index%8)*2,0,(index/8)*2)
			bodies.append(body)
		for phase in 3:
			for index in bodies.size():
				bodies[index].position.y = float(phase) if index%2 == 0 else -float(phase)
			await physics_frame
			await physics_frame
			var space := world.get_world_3d().direct_space_state
			for body in bodies:
				var query := PhysicsRayQueryParameters3D.create(body.position+Vector3.UP*5,body.position-Vector3.UP*5)
				var hit := space.intersect_ray(query)
				assert(hit.get("collider") == body,"Moved broadphase body must be found")
				query.from = body.position+Vector3(.8,5,0)
				query.to = body.position+Vector3(.8,-5,0)
				assert(space.intersect_ray(query).is_empty(),"Empty gap must not contain a body")
		for body in bodies: body.queue_free()
		bodies.clear()
		await process_frame
		await physics_frame
		await physics_frame
		var query := PhysicsRayQueryParameters3D.create(Vector3(0,5,0),Vector3(0,-5,0))
		assert(world.get_world_3d().direct_space_state.intersect_ray(query).is_empty(),"Removed body must disappear")
	print("PASS: four allocation cycles, 64 bodies, three movement states, 1536 positive/negative ray checks and four removal checks")
	world.free()
	quit()
