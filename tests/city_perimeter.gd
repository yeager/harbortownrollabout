extends SceneTree

func _initialize() -> void:
	call_deferred("verify_city")

func fail(message: String) -> void:
	printerr(message)
	quit(1)

func verify_city() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	await physics_frame
	await physics_frame
	check_geometry(game)

func check_geometry(game) -> void:
	var route = preload("res://scripts/street_route.gd").new()
	var asphalt: Array[Rect2] = []
	var bridge_sections: Array[Rect2] = []
	for child in game.get_children():
		if child is MeshInstance3D and child.material_override == game.road_finish:
			if child.name == "Practice asphalt": continue # The separate training course has no street connection.
			var bounds: AABB = child.transform * child.get_aabb()
			asphalt.append(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z))
			if child.is_in_group("north_bridge_deck") or child.is_in_group("south_bridge_deck"):
				bridge_sections.append(asphalt.back())
	# The station entrance crosses the pavement into a yard, outside the street graph.
	var driveway_mesh: MeshInstance3D = game.get_node("Station driveway")
	var yard_mesh: MeshInstance3D = game.get_node("Station forecourt")
	var drive_box := driveway_mesh.transform * driveway_mesh.get_aabb()
	var yard_box := yard_mesh.transform * yard_mesh.get_aabb()
	var driveway := Rect2(drive_box.position.x, drive_box.position.z, drive_box.size.x, drive_box.size.z)
	var yard := Rect2(yard_box.position.x, yard_box.position.z, yard_box.size.x, yard_box.size.z)
	asphalt.erase(driveway)
	asphalt.erase(yard)
	var entry := Vector2(game.STATION_DROP.x, driveway.position.y)
	var exit := Vector2(entry.x, driveway.end.y)
	if not asphalt.any(func(rect: Rect2): return rect.grow(.001).has_point(entry)) or not yard.grow(.001).has_point(exit):
		fail("Station driveway does not connect the street and forecourt")
		return
	# Parking bays leave the street graph but must still join the carriageway.
	var bay_mesh := game.get_node("Motorboat parking bay") as MeshInstance3D
	var bay_bounds := bay_mesh.transform * bay_mesh.get_aabb()
	var bay := Rect2(bay_bounds.position.x, bay_bounds.position.z, bay_bounds.size.x, bay_bounds.size.z)
	asphalt.erase(bay)
	var bay_entry := Vector2(bay.end.x, bay.get_center().y)
	if not asphalt.any(func(rect: Rect2): return rect.grow(.001).has_point(bay_entry)):
		fail("Motorboat parking bay does not connect to the street")
		return
	var ids: PackedInt64Array = route.graph.get_point_ids()
	for id in ids:
		if route.graph.get_point_connections(id).size() < 2 or route.graph.get_id_path(ids[0], id).is_empty():
			fail("Isolated junction or dead end at " + str(route.graph.get_point_position(id)))
			return
	for edge in route.edges:
		var start: Vector2 = route.graph.get_point_position(edge.x)
		var end: Vector2 = route.graph.get_point_position(edge.y)
		var samples := ceili(start.distance_to(end) * 4)
		for i in range(samples + 1):
			var sample := start.lerp(end, float(i) / samples)
			if not asphalt.any(func(rect: Rect2): return rect.grow(.001).has_point(sample)):
				fail("Gap in street surface at " + str(sample))
				return
	# Also check actual asphalt for street ends missing from the navigation graph.
	for rect in asphalt:
		var axis := Vector2.RIGHT if rect.size.x >= rect.size.y else Vector2.DOWN
		if rect in bridge_sections: axis = Vector2.RIGHT
		for sign_value in [-1, 1]:
			var tip := rect.get_center() + rect.size * axis * .5 * float(sign_value)
			var nearest: Vector2i = route._nearest(tip)
			var projection := Geometry2D.get_closest_point_to_segment(tip, route.graph.get_point_position(nearest.x), route.graph.get_point_position(nearest.y))
			if tip.distance_to(projection) > game.ROAD_HALF + .01:
				fail("Unconnected asphalt extension at " + str(tip))
				return
	var wall := game.get_node("CityPerimeter") as Node3D
	if wall.find_children("*", "StaticBody3D", false, false).size() != 4:
		fail("Missing perimeter collision")
		return
	for meshes in [wall.find_children("Coping bedding*", "MeshInstance3D", false, false), get_nodes_in_group("city_perimeter_masonry")]:
		var runs: Array[AABB] = []
		for mesh: MeshInstance3D in meshes:
			runs.append(mesh.global_transform * mesh.get_aabb())
		if runs.size() != 4:
			fail("Missing a masonry or coping run")
			return
		for first in runs.size():
			for second in range(first + 1, runs.size()):
				var overlap := runs[first].intersection(runs[second])
				if overlap.size.x > .001 and overlap.size.z > .001:
					fail("Perimeter runs overlap at a corner: " + str(meshes[first].name))
					return
	var area: Rect2 = game.CITY_INTERIOR
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for x in [area.position.x, area.end.x]:
		for z in [area.position.y, area.end.y]:
			var corner := Vector2(x, z)
			var outward := (corner - area.get_center()).sign()
			for height in [-.8, 1.6]:
				var origin := Vector3(corner.x - outward.x, height, corner.y - outward.y)
				var target := Vector3(corner.x + outward.x, height, corner.y + outward.y)
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, target))
				if hit.is_empty() or not wall.is_ancestor_of(hit.collider):
					fail("Open perimeter corner at " + str(corner) + " height " + str(height))
					return
	for normal in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var side: Vector2 = area.get_center() + area.size * normal * .5
		# Use the open stretch of the horizontal walls, west of the town proper.
		if normal.x == 0:
			side.x = -560
		var outside: Vector2 = side + normal
		if game._on_foot_clear(Vector3(outside.x, 0, outside.y)):
			fail("Walking through wall at " + str(side))
			return
		var start: Vector2 = side - normal * 5
		game.ambulance.position = Vector3(start.x, 0, start.y)
		game.ambulance.rotation.y = atan2(-normal.x, -normal.y)
		game.speed = 85
		game._drive(.2)
		var extent: Vector2 = game._player_extent()
		var center := Vector2(game.ambulance.position.x, game.ambulance.position.z)
		if (side-center).dot(normal) + .001 < extent.dot(normal.abs()) or not is_zero_approx(game.speed):
			fail("Vehicle penetrated perimeter or failed to stop at " + str(side))
			return
		game.ambulance.position = Vector3(start.x, 0, start.y)
		game.ambulance.rotation.y = atan2(-normal.x, -normal.y) + .35
		game.speed = 85
		game._drive(.2)
		extent = game._player_extent()
		center = Vector2(game.ambulance.position.x, game.ambulance.position.z)
		var along_edge := (center - start).dot(Vector2(-normal.y, normal.x))
		if (side-center).dot(normal) + .001 < extent.dot(normal.abs()) or absf(along_edge) < .1 or game.speed <= 0.0:
			fail("Vehicle could not keep moving along the perimeter at " + str(side))
			return
	var east_avenue := Vector3(126, 0, -45.65)
	game.ambulance.position = east_avenue + Vector3(0, 0, 5)
	if not game._recover_road_vehicle() or game.ambulance.position.distance_to(east_avenue) > .25:
		fail("Road recovery should use the nearest clear road in the eastern district")
		return
	game.roadside_solids.append(AABB(east_avenue - Vector3(2, 1, 2), Vector3(4, 3, 4)))
	game.ambulance.position = east_avenue + Vector3(0, 0, 5)
	if not game._recover_road_vehicle() or absf(game.ambulance.position.x - 151) > .25:
		fail("Road recovery should skip a blocked site")
		return
	game.roadside_solids.pop_back()
	var western_lane := Vector3(-375, 0, -42)
	game.ambulance.position = western_lane + Vector3(0, 0, -5)
	if not game._recover_road_vehicle() or game.ambulance.position.distance_to(western_lane) > .25:
		fail("Road recovery should use the western traffic lane outside the tram tracks")
		return
	var tram_lane_car: Node3D = game.tram.road_cars.front().actor
	var original_car_position := tram_lane_car.position
	tram_lane_car.position = western_lane
	game.ambulance.position = western_lane + Vector3(0, 0, -5)
	var recovered: bool = game._recover_road_vehicle()
	tram_lane_car.position = original_car_position
	if not recovered or game.ambulance.position.distance_to(western_lane) < 5.0:
		fail("Road recovery should skip a site occupied by traffic along the tram line")
		return
	game.ambulance.rotation.y = .7
	var blocked_pose: Transform3D = game.ambulance.transform
	game.roadside_solids.append(AABB(Vector3(-500, -1, -150), Vector3(750, 4, 300)))
	game.snow_slip_angle = .1
	game.speed = 2.0
	game._recover_position()
	game.roadside_solids.pop_back()
	if game.message != "No clear spot yet. Try again in a moment." \
			or not game.ambulance.transform.is_equal_approx(blocked_pose) \
			or not is_equal_approx(game.snow_slip_angle, .1) or not is_equal_approx(game.speed, 2.0):
		fail("Road recovery should preserve the vehicle pose and motion when every site is blocked")
		return
	print("Verified ", ids.size(), " junctions, ", route.edges.size(), " road segments, ", asphalt.size(), " asphalt meshes and four perimeter walls including corner collisions.")
	game._finish_quit()
