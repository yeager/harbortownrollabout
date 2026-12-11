extends SceneTree
## Isolated mechanical check; complete truck/job integration is tested separately.
const Yard := preload("res://environment/work_vehicle_yard.gd")
const Jobs := preload("res://environment/container_jobs.gd")

class Finishes extends Node3D:
	func _material(tint: Color, roughness := .7, _emissive := false, _finish := "") -> StandardMaterial3D:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = roughness
		return material

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var yard := Yard.new()
	var finishes := Finishes.new()
	root.add_child(finishes)
	root.add_child(yard)
	yard.city = finishes
	var truck := Node3D.new()
	root.add_child(truck)
	var frame := yard._pivot(truck, "Hooklift rear hinge", Vector3(0, 1.17, 3.78))
	yard._build_container_hydraulics(truck, frame)
	for side in [-1, 1]:
		yard._pivot(truck, "Transport lock pivot %s" % side, Vector3(side * .735, 1.235, 2.08))
	for degrees in range(-5, 71):
		frame.rotation.x = deg_to_rad(degrees)
		Yard.pose_container_hydraulics(truck)
		for side in [-1, 1]:
			var cylinder: Node3D = truck.get_node("Hooklift cylinder %s" % side)
			var pin: Node3D = frame.get_node("Hooklift rod pin %s" % side)
			var rod: MeshInstance3D = cylinder.get_node("Telescoping rod")
			assert(rod.scale.y > 0.0, "Hydraulic ram inverted at %s degrees" % degrees)
			var tip := rod.to_global(Vector3.UP * .5)
			assert(tip.distance_to(pin.global_position) < .0001,
				"Hydraulic rod detached from its clevis at %s degrees" % degrees)
	for closure in [0.0, .5, 1.0]:
		Yard.pose_container_locks(truck, closure)
		for side in [-1, 1]:
			var lock: Node3D = truck.get_node("Transport lock pivot %s" % side)
			assert(is_equal_approx(lock.rotation.y, side * (1.0 - closure) * PI * .5))
	var cargo: Node3D = yard.build_rolloff_container(finishes, Color("#28769c"))
	for side in [-1, 1]:
		var runner: MeshInstance3D = cargo.get_node("Container runner %s" % side)
		assert(is_equal_approx(runner.position.y - runner.get_aabb().size.y * .5,
			Yard.CONTAINER_RUNNER_BOTTOM))
		assert(cargo.has_node("Transport lock keeper %s" % side))
		assert(cargo.has_node("Container landing roller %s" % side))
	var builder := preload("res://environment/container_truck_model.gd").new()
	builder.city = finishes
	var complete := Node3D.new()
	root.add_child(complete)
	builder.build_container_truck(complete)
	assert(complete.find_children("Wheel", "Node3D", true, false).size() == 6)
	assert(complete.has_node("Container instrument panel"))
	builder.free()
	assert(Jobs.new().checkpoint_stage().is_empty())
	print("Container components: both rams retain clevis contact through 76 poses; locks and runners verified.")
	quit()
