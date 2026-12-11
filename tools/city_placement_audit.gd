extends SceneTree
## Report bounding-box intersections for review in the running town.
## Pass -- --require-clear-curbs to fail if the audit finds roadway and sidewalk overlap.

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

func pavement_polygons(mesh: MeshInstance3D, bounds: AABB) -> Array[PackedVector2Array]:
	if not String(mesh.name).begins_with("Curved "):
		return [PackedVector2Array([Vector2(bounds.position.x, bounds.position.z),
			Vector2(bounds.end.x, bounds.position.z), Vector2(bounds.end.x, bounds.end.z),
			Vector2(bounds.position.x, bounds.end.z)])]
	var polygons: Array[PackedVector2Array] = []
	var faces := mesh.mesh.get_faces()
	for face in range(0, faces.size(), 3):
		var triangle := PackedVector2Array()
		for offset in 3:
			var vertex := mesh.to_global(faces[face + offset])
			triangle.append(Vector2(vertex.x, vertex.z))
		if absf((triangle[1] - triangle[0]).cross(triangle[2] - triangle[0])) > .00001:
			polygons.append(triangle)
	return polygons


func curved_asphalt_overlap(road: MeshInstance3D, walk: MeshInstance3D, bounds: AABB) -> float:
	var road_polygons := pavement_polygons(road, bounds)
	var walk_polygons := pavement_polygons(walk, bounds)
	var origin := Vector2(bounds.position.x, bounds.position.z)
	var area := 0.0
	for asphalt in road_polygons:
		for sidewalk in walk_polygons:
			for polygon in Geometry2D.intersect_polygons(asphalt, sidewalk):
				var twice_area := 0.0
				for i in polygon.size():
					var start: Vector2 = polygon[i] - origin
					var finish: Vector2 = polygon[(i + 1) % polygon.size()] - origin
					twice_area += start.cross(finish)
				area += absf(twice_area) * .5
	return area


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

func add_collision_paths(records: Array[Dictionary], mesh_paths: Dictionary, collider_paths: Dictionary) -> void:
	for record in records:
		for endpoint: String in ["first", "second"]:
			var label: String = record[endpoint]
			if mesh_paths.has(label):
				record[endpoint + "_meshes"] = mesh_paths[label]
			if collider_paths.has(label):
				record[endpoint + "_colliders"] = collider_paths[label]

func match_box_colliders(game: Node3D, collision_bounds: Dictionary) -> Dictionary:
	var matches := {}
	for shape: CollisionShape3D in game.find_children("*", "CollisionShape3D", true, false):
		var box := shape.shape as BoxShape3D
		if shape.disabled or not box or not shape.get_parent() is StaticBody3D:
			continue
		var collider := shape.global_transform * AABB(-box.size * .5, box.size)
		for label: String in collision_bounds:
			var bounds: AABB = collision_bounds[label]
			# Some gameplay bounds extend below the floor or above the body.
			if absf(bounds.end.y - collider.end.y) > .075 or collider.position.y < bounds.position.y - .005:
				continue
			if Vector2(bounds.position.x, bounds.position.z).distance_to(Vector2(collider.position.x, collider.position.z)) > .002:
				continue
			if Vector2(bounds.end.x, bounds.end.z).distance_to(Vector2(collider.end.x, collider.end.z)) > .002:
				continue
			if not matches.has(label):
				matches[label] = []
			matches[label].append(str(shape.get_path()))
	return matches

func remove_separated_mesh_pairs(records: Array[Dictionary], mesh_bounds: Dictionary) -> Array[Dictionary]:
	var separated: Array[Dictionary] = []
	for index in range(records.size() - 1, -1, -1):
		var record := records[index]
		var first: Array = record.get("first_meshes", [])
		var second: Array = record.get("second_meshes", [])
		if first.is_empty() or second.is_empty():
			continue
		var greatest_vertical_overlap := -INF
		for first_path: String in first:
			var a: AABB = mesh_bounds[first_path]
			for second_path: String in second:
				var b: AABB = mesh_bounds[second_path]
				var height := minf(a.end.y, b.end.y) - maxf(a.position.y, b.position.y)
				greatest_vertical_overlap = maxf(greatest_vertical_overlap, height)
		# Collision bounds extend below the ground. Keep real mesh intersections
		# for review and report contacts within one millimetre separately.
		if greatest_vertical_overlap <= .001:
			record["mesh_vertical_overlap"] = greatest_vertical_overlap
			separated.push_back(record)
			records.remove_at(index)
	separated.reverse()
	return separated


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
	var mesh_bounds: Dictionary = {}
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
		mesh_bounds[path] = bounds
		record_mesh_path(surface_paths, bounds, path)
		record_mesh_path(structure_paths, bounds, path)
		record_mesh_path(structure_paths, bounds.expand(Vector3(bounds.position.x, -1.0, bounds.position.z)), path)
		record_mesh_path(prop_paths, bounds, path)
		record_mesh_path(prop_paths, bounds.expand(bounds.position + Vector3.DOWN * 2.0), path)
		if mesh.material_override == game.road_finish:
			road_pavement.append(mesh)
		elif mesh.material_override == game.sidewalk_finish or mesh.is_in_group("public_quay_pavement"):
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
		var min_overlap := .025 if walk.is_in_group("public_quay_pavement") else .20
		for road in road_pavement:
			var carriageway := road.global_transform * road.get_aabb()
			if paving.end.y - carriageway.end.y < .03:
				continue
			var shared := paving.intersection(horizontal_at(carriageway, paving))
			if shared.size.x > min_overlap and shared.size.z > min_overlap:
				if String(road.name).begins_with("Curved ") or String(walk.name).begins_with("Curved "):
					var visible_area := curved_asphalt_overlap(road, walk, shared)
					if visible_area > .04:
						add_candidate(curb_candidates, str(walk.get_path()), str(road.get_path()), shared)
						curb_candidates.back()["asphalt_overlap_area"] = visible_area
					continue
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
	var collision_bounds: Dictionary = {}
	for index in structures.size():
		var label := "structure %d" % index
		collision_paths[label] = structure_paths.get(structures[index], [])
		collision_bounds[label] = structures[index]
	for index in props.size():
		var label := "roadside solid %d" % index
		collision_paths[label] = prop_paths.get(props[index], [])
		collision_bounds[label] = props[index]
	var collider_paths := match_box_colliders(game, collision_bounds)
	add_collision_paths(vehicle_candidates, collision_paths, collider_paths)
	add_collision_paths(structure_candidates, collision_paths, collider_paths)
	add_collision_paths(roadside_candidates, collision_paths, collider_paths)
	var separated_roadside_mesh_pairs := remove_separated_mesh_pairs(roadside_candidates, mesh_bounds)

	var report := {
		"counts": {"parked_vehicles": parked.size(), "structural_bounds": structures.size(), "roadside_bounds": props.size(), "driving_surfaces": surfaces.filter(func(bounds: AABB) -> bool: return bounds.has_volume()).size()},
		"vehicle_candidates": vehicle_candidates,
		"sidewalk_candidates": sidewalk_candidates,
		"checked_quay_pavement": get_nodes_in_group("public_quay_pavement").size(),
		"curb_candidates": curb_candidates,
		"structure_candidates": structure_candidates,
		"same_exhibit_candidates": same_exhibit_candidates,
		"roadside_candidates": roadside_candidates,
		"roadside_mesh_contacts_or_gaps": separated_roadside_mesh_pairs,
		"surface_candidates": surface_candidates,
	}
	print(JSON.stringify(report))
	var exit_code := 0
	if "--require-clear-curbs" in OS.get_cmdline_user_args():
		if road_pavement.is_empty() or sidewalk_pavement.is_empty():
			printerr("No roadway or sidewalk geometry was found for the curb audit.")
			exit_code = 1
		elif not curb_candidates.is_empty():
			printerr("Roadway and sidewalk overlap candidates: ", curb_candidates.size())
			exit_code = 1
	game._finish_quit(false, exit_code)
