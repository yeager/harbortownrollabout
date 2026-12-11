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
	var rig := preload("res://vehicles/hooklift_motion.gd").new(truck)
	container.reparent(root, true)
	var meshes := container.find_children("*", "MeshInstance3D", true, false)
	var truck_axle := truck.find_child("Rear underrun beam", true, false) as MeshInstance3D
	var bumper_box := truck_axle.global_transform * truck_axle.get_aabb()
	var max_error := 0.0
	for i in range(240, -1, -1):
		rig.pose(container, bar, i / 240.0)
		max_error = maxf(max_error, hook.global_position.distance_to(bar.global_position))
		for mesh: MeshInstance3D in meshes:
			var bounds := mesh.global_transform * mesh.get_aabb()
			var under_ground := false
			if bounds.position.y < -.005:
				for vertex in mesh.mesh.get_faces():
					if mesh.to_global(vertex).y < -.005:
						under_ground = true
						break
			if under_ground or (bounds.intersects(bumper_box) and hits_bumper(mesh, bounds.intersection(bumper_box))):
				push_error("Container penetrates the ground or bumper at step %d: %s %s" % [i, mesh.name, bounds])
				quit(1)
				return
	if max_error > .005 or container.global_position.distance_to(rig.ground_pose().origin) > .001:
		push_error("Hook contact error %.3f m" % max_error)
		quit(1)
		return
	for i in range(241):
		rig.pose(container, bar, i / 240.0)
	if container.global_position.distance_to(deck.global_position) > .001:
		quit(1)
		return
	print("Hook stayed on the bar with maximum error %.4f m. Ground, rear bumper and both end positions verified." % max_error)
	quit()


func hits_bumper(mesh: MeshInstance3D, area: AABB) -> bool:
	var faces := mesh.mesh.get_faces()
	for x in [.12, .5, .88]:
		for z in [.12, .5, .88]:
			var point := area.position + Vector3(area.size.x * x, area.size.y + .05, area.size.z * z)
			var local := mesh.to_local(point)
			var down := mesh.global_basis.inverse() * Vector3.DOWN
			for i in range(0, faces.size(), 3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(local, down, faces[i], faces[i + 1], faces[i + 2])
				if hit != null and mesh.to_global(hit).y >= area.position.y:
					return true
	return false


func load_asset(asset_name: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://vehicles/" + asset_name + ".glb", state) != OK:
		return null
	return doc.generate_scene(state) as Node3D
