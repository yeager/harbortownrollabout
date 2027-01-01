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
	if DisplayServer.get_name() != "headless":
		# Let the sky finish its first render before inspecting and freeing the city.
		await RenderingServer.frame_post_draw
	check_geometry(game)

func check_geometry(game) -> void:
	var station_north_edge: float = game.STATION_AVENUE_Z - game.ROAD_HALF
	var station_junction := Rect2(-game.ROAD_HALF, station_north_edge - 7.0, game.ROAD_HALF * 2.0, game.ROAD_HALF * 2.0 + 7.0)
	for index in game.parked_cars.size():
		var occupied: AABB = game._parked_bounds(index)
		var footprint := Rect2(occupied.position.x, occupied.position.z, occupied.size.x, occupied.size.z)
		if station_junction.intersects(footprint):
			fail("A parked vehicle occupies the Stationsallén intersection")
			return
	var marks_checked := 0
	for batch: MultiMeshInstance3D in game.find_children("Central road paint*", "MultiMeshInstance3D", false, false):
		for index in batch.multimesh.instance_count:
			var paint := batch.global_transform * batch.multimesh.get_instance_transform(index) * batch.multimesh.mesh.get_aabb()
			if paint.get_center().z > 7.5 and paint.end.z > station_north_edge + .001:
				fail("Cross Street paint extends into the Stationsallén intersection")
				return
			marks_checked += 1
	for batch: MultiMeshInstance3D in game.find_children("Stationsallén road markings*", "MultiMeshInstance3D", false, false):
		for index in batch.multimesh.instance_count:
			var paint := batch.global_transform * batch.multimesh.get_instance_transform(index) * batch.multimesh.mesh.get_aabb()
			if absf(paint.get_center().z - (station_north_edge + .18)) < .001:
				for opening: Vector2 in [Vector2(-game.ROAD_HALF, game.ROAD_HALF),
						Vector2(game.StreetParking.PARKED_DISPLAY_WEST, game.StreetParking.STATION_BAY_END)]:
					if minf(paint.end.x, opening.y) - maxf(paint.position.x, opening.x) > .001:
						fail("Stationsallén edge paint crosses a junction or parking opening")
						return
			marks_checked += 1
	if marks_checked == 0:
		fail("Expected road paint at Stationsallén")
		return
	if not check_central_kerbs(game):
		return
	# The dummy renderer does not retain MultiMesh instance transforms.
	if DisplayServer.get_name() != "headless" and (not check_crossing_surfaces(game) or not check_zebra_heights(game)):
		return
	var route = preload("res://scripts/street_route.gd").new()
	var asphalt: Array[Rect2] = []
	var bridge_sections: Array[Rect2] = []
	var private_driveways: Array[Rect2] = []
	for child in game.get_children():
		if child is MeshInstance3D and child.material_override == game.road_finish:
			if child.is_in_group("practice_yard_asphalt"): continue # The separate training course has no street connection.
			var bounds: AABB = child.transform * child.get_aabb()
			asphalt.append(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z))
			if child.name in ["Heavy recovery driveway", "Fleet parking driveway"]:
				private_driveways.append(asphalt.back())
			if child.is_in_group("north_bridge_deck") or child.is_in_group("south_bridge_deck"):
				bridge_sections.append(asphalt.back())
	# Check both sides of each transverse seam across both wheel tracks.
	for street_x in [102.0, 162.0]:
		for seam_z in [-78.3, -52.8, -43.2, -4.8, 4.8, 56.3]:
			for offset_x in [-3.5, 0.0, 3.5]:
				for offset_z in [-.10, .10]:
					var sample := Vector2(street_x + offset_x, seam_z + offset_z)
					if absf(game._surface_height(sample.x, sample.y) + .02) > .005:
						fail("Gap or height step in eastern street paving at " + str(sample))
						return
	# The South Quay pavement joins the cross street and housing entrance.
	for sample in [Vector2(107.4, 53.8), Vector2(107.4, 54.0), Vector2(115, 55),
			Vector2(136, 53.7), Vector2(136, 54.1), Vector2(157, 56.25)]:
		if absf(game._surface_height(sample.x, sample.y) - .08) > .005:
			fail("A South Quay pavement seam or entrance approach is missing at " + str(sample))
			return
	for sample in [Vector2(107.4, -77.2), Vector2(107.4, -77.6),
			Vector2(114, -77.825), Vector2(128, -77.825), Vector2(150, -77.825)]:
		var height: float = game._surface_height(sample.x, sample.y)
		if absf(height - .08) > .005 or not game._on_foot_clear(Vector3(sample.x, height, sample.y)):
			fail("The pavement behind the hospital is missing or obstructed at " + str(sample))
			return
	# Parkgatan meets three streets. Each side of each seam needs one level surface.
	for seam_z in [-43.2, -4.8, 4.8, 30.2]:
		for sample_x in [45.1, 48.0, 50.9]:
			for offset_z in [-.10, .10]:
				var sample := Vector2(sample_x, seam_z + offset_z)
				var layers := asphalt.filter(func(rect: Rect2): return rect.has_point(sample)).size()
				if layers != 1 or absf(game._surface_height(sample.x, sample.y) + .02) > .005:
					fail("Gap, overlap or height step at a Parkgatan seam: " + str(sample))
					return
	var school_entrance: Rect2 = game.SCHOOL_ENTRANCE_PAVEMENT
	var school_center := school_entrance.get_center()
	for seam in [Vector2(school_center.x,school_entrance.position.y), Vector2(school_center.x,school_entrance.end.y),
			Vector2(school_entrance.position.x,school_center.y), Vector2(school_entrance.end.x,school_center.y)]:
		var direction := school_center.direction_to(seam)
		for offset in [-.10, .10]:
			var sample: Vector2 = seam + direction * offset
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y) < .005 and Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).has_point(sample):
					layers += 1
			if layers != 1 or absf(game._surface_height(sample.x,sample.y)) > .005:
				fail("Gap, step or overlap at a driving school seam: " + str(sample))
				return
	# All station crossings must join the forecourt to an actual public street.
	var yard_mesh: MeshInstance3D = game.get_node("Station forecourt")
	var yard_box := yard_mesh.transform * yard_mesh.get_aabb()
	var yard := Rect2(yard_box.position.x,yard_box.position.z,yard_box.size.x,yard_box.size.z)
	asphalt.erase(yard)
	var station_driveways: Array[Rect2] = []
	for mesh: MeshInstance3D in get_nodes_in_group("station_driveways"):
		var bounds := mesh.global_transform * mesh.get_aabb()
		var rect := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
		station_driveways.append(rect)
		asphalt.erase(rect)
	if station_driveways.size() != 3:
		fail("Expected pump, unloading and north-exit station crossings")
		return
	for driveway in station_driveways:
		var low := Vector2(driveway.get_center().x,driveway.position.y)
		var high := Vector2(low.x,driveway.end.y)
		var low_street := asphalt.any(func(rect: Rect2): return rect.grow(.001).has_point(low))
		var high_street := asphalt.any(func(rect: Rect2): return rect.grow(.001).has_point(high))
		if not ((low_street and yard.grow(.001).has_point(high)) or (high_street and yard.grow(.001).has_point(low))):
			fail("Station driveway does not connect the street and forecourt: " + str(driveway))
			return
		for point: Vector2 in [low,high]:
			for offset in [-.01,.01]:
				if absf(game._surface_height(point.x,point.y+offset))>.04:
					fail("Raised paving or a height gap at station crossing " + str(point))
					return
	# The private wash lane crosses one sidewalk at each end. It is not a public shortcut.
	var deck := game.get_node("Wash apron") as MeshInstance3D
	var deck_bounds := deck.global_transform * deck.get_aabb()
	var wash_lot := Rect2(deck_bounds.position.x,deck_bounds.position.z,deck_bounds.size.x,deck_bounds.size.z)
	asphalt.erase(wash_lot)
	var ends := {}
	for crossing: MeshInstance3D in get_nodes_in_group("wash_crossings"):
		var bounds := crossing.global_transform * crossing.get_aabb()
		var rect := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
		asphalt.erase(rect)
		var side := signf(rect.get_center().y-wash_lot.get_center().y)
		var outer := rect.get_center()+Vector2.DOWN*side*1.4
		var inner := rect.get_center()-Vector2.DOWN*side*1.4
		if not wash_lot.grow(.001).has_point(inner) or not asphalt.any(func(section: Rect2): return section.grow(.001).has_point(outer)):
			fail("Disconnected wash crossing at "+str(outer))
			return
		ends[side] = true
	if not ends.has(-1.0) or not ends.has(1.0):
		fail("The wash needs two independent street connections")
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
	var apron := game.warehouse.get_node("Warehouse apron") as MeshInstance3D
	var apron_bounds := apron.global_transform * apron.get_aabb()
	var street_edge: float = 35.0 + game.ROAD_HALF
	if not is_equal_approx(apron_bounds.position.z, street_edge):
		fail("The warehouse apron overlaps the avenue or leaves a gap")
		return
	for junction: float in [game.tram.WEST, game.tram.EAST]:
		for side in [-1, 1]:
			var x: float = junction + side * 9.8
			var meets_tram_avenue: bool = x > game.tram.WEST and x < game.tram.EAST
			for corner in [Vector2(-48, 1), Vector2(0, -1), Vector2(0, 1), Vector2(35, -1)]:
				# street_tram.gd probes the four curved inner corners and their straight joins.
				if meets_tram_avenue and corner.x != 0:
					continue
				var seam: float = corner.x + corner.y * 7.6
				var carriageway_x: float = junction + side * 6.6
				var carriageway_z: float = corner.x + corner.y * 6.2
				if game._surface_height(carriageway_x, carriageway_z) >= .06:
					fail("Raised pavement covers a tram cross street at " + str(Vector2(carriageway_x, carriageway_z)))
					return
				for delta in [-.10, .10]:
					if not is_equal_approx(game._surface_height(x, seam + delta), .065):
						fail("Gap or height step at a west-side pavement corner: " + str(Vector2(x, seam)))
						return
	var work_yard := preload("res://environment/work_vehicle_yard.gd")
	for gate: Vector2 in [
		Vector2(work_yard.SAWMILL_DRIVEWAY_X, work_yard.SAWMILL_DRIVEWAY_WIDTH),
		Vector2(work_yard.CITY_VACUUM_ACCESS.x, work_yard.CITY_VACUUM_ACCESS_WIDTH),
	]:
		for z in [43.5, 44.8, 46.1]:
			var sides := [-1] if is_equal_approx(gate.x, work_yard.SAWMILL_DRIVEWAY_X) else [-1, 1]
			for side in sides:
				var inner: float = gate.x + side * (gate.y * .5 - .20)
				var outer: float = gate.x + side * (gate.y * .5 + .20)
				if absf(game._surface_height(inner, z)) > .04 or not is_equal_approx(game._surface_height(outer, z), .065):
					fail("Vehicle access and sidewalk do not meet at %s. Heights: %s %s" % [Vector2(gate.x, z), game._surface_height(inner, z), game._surface_height(outer, z)])
					return
	var ids: PackedInt64Array = route.graph.get_point_ids()
	for id in ids:
		var connections: PackedInt64Array = route.graph.get_point_connections(id)
		var point: Vector2 = route.graph.get_point_position(id)
		var private_endpoint: bool = connections.size() == 1 and route.is_private_access_edge(point, route.graph.get_point_position(connections[0]))
		if (connections.size() < 2 and not private_endpoint) or route.graph.get_id_path(ids[0], id).is_empty():
			fail("Isolated junction or public dead end at " + str(point))
			return
	var private_aprons: Array[Rect2] = []
	for label in ["Heavy recovery apron", "Fleet parking asphalt"]:
		var mesh := game.find_child(label, true, false) as MeshInstance3D
		if mesh == null:
			fail("Missing private access surface " + label)
			return
		var bounds := mesh.global_transform * mesh.get_aabb()
		private_aprons.append(Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z))
	for edge in route.edges:
		var start: Vector2 = route.graph.get_point_position(edge.x)
		var end: Vector2 = route.graph.get_point_position(edge.y)
		var coverage := asphalt + private_aprons if route.is_private_access_edge(start, end) else asphalt
		var samples := ceili(start.distance_to(end) * 4)
		for i in range(samples + 1):
			var sample := start.lerp(end, float(i) / samples)
			if not coverage.any(func(rect: Rect2): return rect.grow(.001).has_point(sample)):
				fail("Gap in street surface at " + str(sample))
				return
	# Also check actual asphalt for street ends missing from the navigation graph.
	for rect in asphalt:
		if rect in private_driveways:
			continue
		var axis := Vector2.RIGHT if rect.size.x >= rect.size.y else Vector2.DOWN
		if rect in bridge_sections: axis = Vector2.RIGHT
		for sign_value in [-1, 1]:
			var tip := rect.get_center() + rect.size * axis * .5 * float(sign_value)
			var nearest: Vector2i = route._nearest(tip)
			var start: Vector2 = route.graph.get_point_position(nearest.x)
			var end: Vector2 = route.graph.get_point_position(nearest.y)
			var projection := Geometry2D.get_closest_point_to_segment(tip, start, end)
			var half: float = game.ROAD_HALF + .01
			# Square junction paving can extend diagonally farther than the lane half-width.
			var junction_size := Vector2(half, half)
			var inside_junction := Rect2(start-junction_size, junction_size*2).has_point(tip) \
				or Rect2(end-junction_size, junction_size*2).has_point(tip)
			if not inside_junction and tip.distance_to(projection) > half:
				fail("Unconnected asphalt extension at " + str(tip))
				return
	var wall := game.get_node("CityPerimeter") as Node3D
	if wall.find_children("*", "StaticBody3D", false, false).size() != 8:
		fail("Missing perimeter collision")
		return
	for meshes in [wall.find_children("Coping bedding*", "MeshInstance3D", false, false), get_nodes_in_group("city_perimeter_masonry")]:
		var runs: Array[AABB] = []
		for mesh: MeshInstance3D in meshes:
			runs.append(mesh.global_transform * mesh.get_aabb())
		if runs.size() != 8:
			fail("Missing a masonry or coping run")
			return
		var practice: Rect2 = game.PRACTICE_YARD
		for run in runs:
			var footprint := Rect2(run.position.x,run.position.z,run.size.x,run.size.z)
			if footprint.intersects(practice.grow(2.5)):
				fail("The perimeter wall is too close to the practice course")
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
	print("Verified ", ids.size(), " junctions, ", route.edges.size(), " road segments, ", asphalt.size(), " asphalt meshes and eight perimeter wall runs including corner collisions.")
	game._finish_quit(false)


func check_crossing_surfaces(game) -> bool:
	var paving := game.get_node_or_null("Central tactile paving") as MultiMeshInstance3D
	if not paving or paving.multimesh.instance_count != 8 or paving.material_override not in game.ground_finishes:
		fail("Missing weather-responsive crossing surfaces")
		return false
	var panel := paving.multimesh.mesh as PlaneMesh
	if not panel or not panel.size.is_equal_approx(Vector2(2.1, .7)):
		fail("Expected six by two 350 mm slabs per landing")
		return false
	var remaining: Array[Vector3] = []
	for direction: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		for side: float in [-1, 1]:
			remaining.append(direction * (12.0 if direction.x else 6.35) + direction.cross(Vector3.UP) * side * 5.22 + Vector3.DOWN * .016)
	for i in paving.multimesh.instance_count:
		var pose := paving.global_transform * paving.multimesh.get_instance_transform(i)
		var slot := remaining.find_custom(func(p: Vector3) -> bool: return p.is_equal_approx(pose.origin))
		if slot < 0 or not pose.basis.y.is_equal_approx(Vector3.UP) or absf(pose.basis.x.x) != (1.0 if absf(pose.origin.x) > 10 else 0.0):
			fail("Misaligned tactile paving at " + str(pose.origin))
			return false
		var path := (pose * panel.get_aabb()).grow(.05)
		for obstacle: AABB in game.roadside_solids:
			if path.intersects(obstacle):
				fail("Blocked crossing at " + str(pose.origin) + " by " + str(obstacle))
				return false
		remaining.remove_at(slot)
	var strokes := 0
	for label in ["Central road paint", "West avenue edge paint", "Depot and park road paint", "Stationsallén road markings", "Zebra crossing paint"]:
		var groups: Array = game.find_children(label + "*", "MultiMeshInstance3D", false, false)
		if groups.is_empty():
			fail("Missing paint group " + label)
			return false
		for batch: MultiMeshInstance3D in groups:
			var film := batch.multimesh.mesh as PlaneMesh
			if not film or film.material != game.marking_finish or film.get_faces().size() != 6 \
					or film.orientation != PlaneMesh.FACE_Y or film.size != Vector2.ONE or film.center_offset != Vector3.UP * .5:
				fail("Paint no longer follows the original top face at " + label)
				return false
			strokes += batch.multimesh.instance_count
	print("Checked eight landings and ", strokes, " two-triangle paint strokes.")
	return true

func check_zebra_heights(game: Node3D) -> bool:
	var checked := 0
	for batch: MultiMeshInstance3D in game.find_children("Zebra crossing paint*", "MultiMeshInstance3D", false, false):
		var size := batch.multimesh.mesh.get_aabb().size
		for index in batch.multimesh.instance_count:
			var pose := batch.global_transform * batch.multimesh.get_instance_transform(index)
			for x in [-.48, 0.0, .48]:
				for z in [-.48, 0.0, .48]:
					var point := pose * (batch.multimesh.mesh.get_aabb().get_center() + Vector3(x, 0.0, z) * size)
					var surface: float = game._surface_height(point.x, point.z)
					if absf(point.y - surface) > .025:
						fail("Zebra stripe does not follow the road surface at " + str(point))
						return false
					checked += 1
	if checked == 0:
		fail("No grouped zebra stripes found")
		return false
	print("Zebra paint follows the surface at ", checked, " samples")
	return true

func check_central_kerbs(game: Node3D) -> bool:
	var body := game.get_node("Central kerb collisions") as StaticBody3D
	var spans: Array[AABB] = []
	for shape: CollisionShape3D in body.get_children():
		var size := (shape.shape as BoxShape3D).size
		spans.append(shape.global_transform * AABB(-size * .5, size))
	if spans.size() != 12:
		fail("Expected twelve raised central kerb sections")
		return false
	if DisplayServer.get_name() != "headless":
		var unmatched := spans.duplicate()
		for batch: MultiMeshInstance3D in game.find_children("Central kerb*", "MultiMeshInstance3D", false, false):
			for i in batch.multimesh.instance_count:
				var pose := batch.global_transform * batch.multimesh.get_instance_transform(i)
				var bounds := pose * batch.multimesh.mesh.get_aabb()
				var match_index := unmatched.find_custom(func(span: AABB): return span.is_equal_approx(bounds))
				if match_index == -1:
					fail("Kerb mesh lacks matching collision at " + str(bounds))
					return false
				unmatched.remove_at(match_index)
		if not unmatched.is_empty():
			fail("Invisible kerb collision at " + str(unmatched.front()))
			return false
	var space := game.get_world_3d().direct_space_state
	for direction: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var crossing := 12.0 if direction.x != 0.0 else 6.35
		for side: float in [-1, 1]:
			var center := direction * crossing + direction.cross(Vector3.UP) * side * 4.91
			for offset: float in [-1.25, 0, 1.25, 2.0]:
				var point := center + direction * offset
				var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * .12, point)
				var hit := space.intersect_ray(ray)
				if offset == 2.0:
					if hit.get("collider") != body:
						fail("Missing raised kerb beyond the crossing at " + str(point))
						return false
				elif not hit.is_empty():
					fail("Raised obstacle across zebra approach at " + str(point))
					return false
	print("Verified eight level zebra approaches and their adjacent raised kerbs.")
	return true
