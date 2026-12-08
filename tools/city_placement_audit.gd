extends SceneTree
## Report bounding-box intersections for review in the running town.

const MIN_DEPTH := .05

func _initialize() -> void:
	audit.call_deferred()

func overlap(a: AABB, b: AABB) -> AABB:
	var shared := a.intersection(b)
	if minf(shared.size.x, minf(shared.size.y, shared.size.z)) < MIN_DEPTH:
		return AABB()
	return shared

func horizontal_at(footprint: AABB, elevation: AABB) -> AABB:
	return AABB(Vector3(footprint.position.x, elevation.position.y, footprint.position.z),
		Vector3(footprint.size.x, elevation.size.y, footprint.size.z))

func describe(bounds: AABB) -> Dictionary:
	return {
		"origin": [bounds.position.x, bounds.position.y, bounds.position.z],
		"size": [bounds.size.x, bounds.size.y, bounds.size.z],
	}

func add_candidate(records: Array[Dictionary], first: String, second: String, shared: AABB) -> void:
	if shared.has_volume():
		records.append({"first": first, "second": second, "overlap": describe(shared)})

func record_mesh_path(paths: Dictionary, bounds: AABB, path: String) -> void:
	if paths.has(bounds) and not paths[bounds].has(path):
		paths[bounds].append(path)

func add_collision_paths(records: Array[Dictionary], paths: Dictionary) -> void:
	for record in records:
		for endpoint: String in ["first", "second"]:
			var label: String = record[endpoint]
			if paths.has(label):
				record[endpoint + "_meshes"] = paths[label]


func audit() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var structures: Array[AABB] = game.building_bounds
	var props: Array[AABB] = game.roadside_solids
	var surfaces: Array[AABB] = game.driving_surfaces
	var parked: Array[AABB] = []
	for vehicle: Node3D in game.parked_cars:
		parked.append(vehicle.global_transform * game._model_bounds(vehicle, vehicle))
	var vehicle_candidates: Array[Dictionary] = []
	for index in parked.size():
		var label: String = game.VEHICLE_NAMES_ALL[index]
		for second in range(index + 1, parked.size()):
			add_candidate(vehicle_candidates, label, game.VEHICLE_NAMES_ALL[second], overlap(parked[index], parked[second]))
		for second in structures.size():
			add_candidate(vehicle_candidates, label, "structure %d" % second, overlap(parked[index], structures[second]))
		for second in props.size():
			add_candidate(vehicle_candidates, label, "roadside solid %d" % second, overlap(parked[index], props[second]))

	var sidewalk_candidates: Array[Dictionary] = []
	var road_pavement: Array[MeshInstance3D] = []
	var sidewalk_pavement: Array[MeshInstance3D] = []
	var surface_paths: Dictionary = {}
	var structure_paths: Dictionary = {}
	var prop_paths: Dictionary = {}
	for bounds in structures:
		if bounds.has_volume():
			structure_paths[bounds] = []
	for bounds in props:
		if bounds.has_volume():
			prop_paths[bounds] = []
	for bounds in surfaces:
		surface_paths[bounds] = []
	for mesh: MeshInstance3D in game.find_children("*", "MeshInstance3D", true, false):
		var bounds := mesh.global_transform * mesh.get_aabb()
		var path := str(mesh.get_path())
		record_mesh_path(surface_paths, bounds, path)
		record_mesh_path(structure_paths, bounds, path)
		record_mesh_path(structure_paths, bounds.expand(Vector3(bounds.position.x, -1.0, bounds.position.z)), path)
		record_mesh_path(prop_paths, bounds, path)
		record_mesh_path(prop_paths, bounds.expand(bounds.position + Vector3.DOWN * 2.0), path)
		if mesh.material_override == game.road_finish:
			road_pavement.append(mesh)
		elif mesh.material_override == game.sidewalk_finish:
			sidewalk_pavement.append(mesh)
	for mesh in sidewalk_pavement:
		var paving := mesh.global_transform * mesh.get_aabb()
		for index in parked.size():
			var shared := paving.intersection(horizontal_at(parked[index], paving))
			if shared.size.x > .10 and shared.size.z > .10:
				add_candidate(sidewalk_candidates, game.VEHICLE_NAMES_ALL[index], str(mesh.get_path()), shared)

	var curb_candidates: Array[Dictionary] = []
	for walk in sidewalk_pavement:
		var paving := walk.global_transform * walk.get_aabb()
		for road in road_pavement:
			var carriageway := road.global_transform * road.get_aabb()
			if paving.end.y - carriageway.end.y < .03:
				continue
			var shared := paving.intersection(horizontal_at(carriageway, paving))
			if shared.size.x > .20 and shared.size.z > .20:
				add_candidate(curb_candidates, str(walk.get_path()), str(road.get_path()), shared)

	var structure_candidates: Array[Dictionary] = []
	var same_exhibit_candidates: Array[Dictionary] = []
	var exhibit_owners: Dictionary = game.get_node("AviationMuseum").exhibit_bounds_owners
	for index in structures.size():
		for second in range(index + 1, structures.size()):
			var shared := overlap(structures[index], structures[second])
			if exhibit_owners.has(index) and exhibit_owners[index] == exhibit_owners.get(second):
				add_candidate(same_exhibit_candidates, str(exhibit_owners[index]), "parts %d and %d" % [index, second], shared)
			else:
				add_candidate(structure_candidates, "structure %d" % index, "structure %d" % second, shared)
		for second in props.size():
			add_candidate(structure_candidates, "structure %d" % index, "roadside solid %d" % second, overlap(structures[index], props[second]))

	var roadside_candidates: Array[Dictionary] = []
	for index in props.size():
		for second in range(index + 1, props.size()):
			add_candidate(roadside_candidates, "roadside solid %d" % index,
				"roadside solid %d" % second, overlap(props[index], props[second]))

	var surface_candidates: Array[Dictionary] = []
	# Shared foundations and deliberate layers are common. Flag large, almost
	# coplanar contacts for visual review rather than treating them as failures.
	for index in surfaces.size():
		for second in range(index + 1, surfaces.size()):
			var a := surfaces[index]
			var b := surfaces[second]
			if absf(a.end.y - b.end.y) > .005:
				continue
			var shared := a.intersection(b)
			if shared.has_volume() and shared.size.x > .10 and shared.size.z > .10:
				add_candidate(surface_candidates, "surface %d" % index, "surface %d" % second, shared)
				var candidate := surface_candidates.back() as Dictionary
				candidate["first_meshes"] = surface_paths[a]
				candidate["second_meshes"] = surface_paths[b]
				candidate["top_height_difference"] = absf(a.end.y - b.end.y)

	var collision_paths: Dictionary = {}
	for index in structures.size():
		collision_paths["structure %d" % index] = structure_paths.get(structures[index], [])
	for index in props.size():
		collision_paths["roadside solid %d" % index] = prop_paths.get(props[index], [])
	add_collision_paths(vehicle_candidates, collision_paths)
	add_collision_paths(structure_candidates, collision_paths)
	add_collision_paths(roadside_candidates, collision_paths)

	var report := {
		"counts": {"parked_vehicles": parked.size(), "structural_bounds": structures.size(), "roadside_bounds": props.size(), "driving_surfaces": surfaces.filter(func(bounds: AABB) -> bool: return bounds.has_volume()).size()},
		"vehicle_candidates": vehicle_candidates,
		"sidewalk_candidates": sidewalk_candidates,
		"curb_candidates": curb_candidates,
		"structure_candidates": structure_candidates,
		"same_exhibit_candidates": same_exhibit_candidates,
		"roadside_candidates": roadside_candidates,
		"surface_candidates": surface_candidates,
	}
	print(JSON.stringify(report))
	game._finish_quit(false)
