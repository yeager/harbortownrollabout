extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var truck := load_asset("hooklift_truck")
	var container := load_asset("hooklift_container")
	if truck == null or container == null:
		quit(1)
		return
	root.add_child(truck)
	var deck := truck.find_child("Container transport seat", true, false) as Node3D
	var hook := truck.find_child("Hook bar contact", true, false) as Node3D
	var tilt := truck.find_child("Hooklift tilt axle", true, false) as Node3D
	var slide := truck.find_child("Hooklift telescoping slide", true, false) as Node3D
	if deck == null or hook == null or tilt == null or slide == null:
		container.free()
		quit(1)
		return
	deck.add_child(container)
	var bar := container.find_child("Hook pickup bar", true, false) as Node3D
	var wheels := truck.find_children("Wheel *", "Node3D", true, false).filter(func(node: Node) -> bool: return not node is MeshInstance3D)
	if bar == null or bar.global_position.distance_to(hook.global_position) > .001 or wheels.size() != 6:
		push_error("Transport contact or wheel rig does not align " + str(wheels.size()))
		quit(1)
		return
	var bed := truck.find_child("Roller bed guide", true, false) as MeshInstance3D
	var runner := container.find_child("Floor runner", true, false) as MeshInstance3D
	if bed == null or runner == null:
		quit(1)
		return
	if absf((bed.global_transform * bed.get_aabb()).end.y - (runner.global_transform * runner.get_aabb()).position.y) > .001:
		quit(1)
		return
	var rear_cab := truck.find_child("Cab rear steel panel", true, false) as MeshInstance3D
	var bulkhead := container.find_child("Front bulkhead", true, false) as MeshInstance3D
	if rear_cab == null or bulkhead == null:
		quit(1)
		return
	var cab_gap := (rear_cab.global_transform * rear_cab.get_aabb()).position.z \
		- (bulkhead.global_transform * bulkhead.get_aabb()).end.z
	if cab_gap < .12:
		push_error("Container front wall is too close to the cab: %.3f m" % cab_gap)
		quit(1)
		return
	print("Cab to front wall: %.3f m" % cab_gap)
	for wheel: Node3D in wheels:
		var bottom := INF
		for part: MeshInstance3D in wheel.find_children("*", "MeshInstance3D", true, false):
			bottom = minf(bottom, (part.global_transform * part.get_aabb()).position.y)
		if absf(bottom) > .02:
			push_error("Wheel ground clearance " + str(bottom))
			quit(1)
			return
	var start := hook.global_position
	tilt.rotation.x = deg_to_rad(-20)
	if hook.global_position.y - start.y < 1:
		quit(1)
		return
	var raised := hook.global_position
	slide.position.z += .5
	if absf(raised.distance_to(hook.global_position) - .5) > .001:
		quit(1)
		return
	slide.position.z -= .5
	tilt.rotation.x = 0
	print("Six grounded wheels, transport bar alignment, deck runner support and independent pivots verified.")
	quit()


func load_asset(asset_name: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://vehicles/" + asset_name + ".glb", state) != OK:
		return null
	return doc.generate_scene(state) as Node3D
