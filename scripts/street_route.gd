extends RefCounted
const HeavyRecovery := preload("res://environment/heavy_recovery.gd")
const FleetParking := preload("res://environment/fleet_parking.gd")
# Centrelines of the connected streets, including both canal bridges.
const ROWS := [[-82,102,162],[-48,-510,-420,-330,-260,-240,-150,-55,0,48,102,162],[0,-510,-420,-330,-240,-150,-55,0,48,102,162],[35,-510,-420,-330,-240,-150,-75.5,-55,0,48],[60,102,162]]
const COLUMNS := [[-260,-78,-48],[-75.5,35,79],[-510,-48,0,35],[-420,-48,0,35],[-330,-48,0,35],[-240,-48,0,35],[-150,-48,0,35],[-55,-48,0,35],[0,-48,0,35],[48,-48,0,35],[102,-82,-48,0,60],[162,-82,-48,0,60]]
const TRAM_LANE_OFFSET := 6.0
var graph := AStar2D.new()
var edges: Array[Vector2i] = []

func _init() -> void:
	var ids := {}
	for lines in [ROWS,COLUMNS]:
		for line in lines:
			var previous := -1
			for index in range(1,line.size()):
				var point := Vector2(line[index],line[0]) if lines==ROWS else Vector2(line[0],line[index])
				if not ids.has(point):
					ids[point]=graph.get_available_point_id()
					graph.add_point(ids[point],point)
				var id := int(ids[point])
				if previous>=0:
					graph.connect_points(previous,id)
					edges.append(Vector2i(previous,id))
				previous=id

func is_private_access_edge(from: Vector2, to: Vector2) -> bool:
	if not is_equal_approx(from.x, to.x):
		return false
	if is_equal_approx(from.x, HeavyRecovery.HOME.x):
		return maxf(from.y, to.y) <= -48.0
	if is_equal_approx(from.x, FleetParking.AISLE.get_center().x):
		return minf(from.y, to.y) >= 35.0
	return false

func _nearest(point: Vector2, heading := Vector2.ZERO) -> Vector2i:
	# Bays use the parking aisle even when the avenue is closer across a kerb.
	if HeavyRecovery.SITE.has_point(point):
		for edge in edges:
			if is_equal_approx(graph.get_point_position(edge.x).x,HeavyRecovery.HOME.x) and is_equal_approx(graph.get_point_position(edge.y).x,HeavyRecovery.HOME.x): return edge
	if FleetParking.SITE.has_point(point):
		for edge in edges:
			if (is_equal_approx(graph.get_point_position(edge.x).x,FleetParking.AISLE.get_center().x)
					and is_equal_approx(graph.get_point_position(edge.y).x,FleetParking.AISLE.get_center().x)):
				return edge
	var best := INF
	var best_alignment := 0.0
	var result := edges[0]
	for edge in edges:
		var snap := Geometry2D.get_closest_point_to_segment(point,graph.get_point_position(edge.x),graph.get_point_position(edge.y))
		var cost := snap.distance_squared_to(point)
		var alignment := 0.0
		if not heading.is_zero_approx():
			# Inside a junction the crossing centreline can be closer than our own lane.
			var axis := graph.get_point_position(edge.x).direction_to(graph.get_point_position(edge.y))
			alignment = absf(axis.dot(heading))
			cost += TRAM_LANE_OFFSET * TRAM_LANE_OFFSET * (1.0 - alignment)
		if cost < best or (cost == best and alignment > best_alignment):
			best = cost
			best_alignment = alignment
			result=edge
	return result

func closest_street_point(point: Vector2) -> Vector2:
	var edge := _nearest(point)
	return Geometry2D.get_closest_point_to_segment(point, graph.get_point_position(edge.x), graph.get_point_position(edge.y))

func street_at(point: Vector2, heading: Vector2) -> String:
	var edge := _nearest(point, heading)
	var first := graph.get_point_position(edge.x)
	var last := graph.get_point_position(edge.y)
	var centre := Geometry2D.get_closest_point_to_segment(point, first, last)
	if point.distance_squared_to(centre) > 8.0 * 8.0:
		return ""
	return street_name(centre, is_equal_approx(first.y, last.y))

func path(start: Vector2, goal: Vector2, heading := Vector2.ZERO, wide_turns := false, arrival_heading := Vector2.ZERO,
		left_turn_radius := 3.5) -> PackedVector2Array:
	var driving := not heading.is_zero_approx()
	var first := _nearest(start + heading * 1.5, heading) if driving else _nearest(start)
	var axis := graph.get_point_position(first.x).direction_to(graph.get_point_position(first.y))
	var forward_id := first.y if axis.dot(heading) >= 0 else first.x
	# A bay faces across the aisle, not along its graph edge. Choose the gate
	# for departures instead of sending a sideways-facing truck to the dead end.
	if (driving and FleetParking.SITE.has_point(start) and is_zero_approx(axis.x)
			and is_equal_approx(graph.get_point_position(first.x).x,FleetParking.AISLE.get_center().x)):
		forward_id = first.y if FleetParking.SITE.has_point(goal) and goal.y > start.y else first.x
	var forward := axis if forward_id == first.y else -axis
	var last := _nearest(goal, arrival_heading)
	var directed_arrival := driving and not arrival_heading.is_zero_approx()
	var arrival_axis := graph.get_point_position(last.x).direction_to(graph.get_point_position(last.y))
	var arrival_from := last.x if arrival_axis.dot(arrival_heading) >= 0.0 else last.y
	var temporary: Array[int]=[]
	for pair in [[start,first],[goal,last]]:
		var edge: Vector2i=pair[1]
		var snap := Geometry2D.get_closest_point_to_segment(pair[0],graph.get_point_position(edge.x),graph.get_point_position(edge.y))
		var id := graph.get_available_point_id()
		graph.add_point(id,snap)
		if driving and temporary.is_empty():
			graph.connect_points(id,forward_id,false)
		elif directed_arrival and not temporary.is_empty():
			graph.connect_points(arrival_from,id,false)
		else:
			graph.connect_points(id,edge.x)
			graph.connect_points(id,edge.y)
		temporary.append(id)
	var can_arrive_directly := not directed_arrival or forward.dot(arrival_heading) > .5
	if can_arrive_directly and first==last and (not driving or (goal-start).dot(forward)>=0):
		graph.connect_points(temporary[0],temporary[1])
	# Long vehicles need more turning room than the gap between opposing lanes.
	# Route around the block if the shortest route doubles back at the junction.
	var points := graph.get_point_path(temporary[0],temporary[1])
	if wide_turns and driving and points.size() >= 3 and (points[2]-points[1]).dot(forward) < -.01:
		graph.disconnect_points(first.x,first.y)
		if first == last and graph.are_points_connected(forward_id,temporary[1],false):
			graph.disconnect_points(forward_id,temporary[1],not directed_arrival)
		var detour := graph.get_point_path(temporary[0],temporary[1])
		graph.connect_points(first.x,first.y)
		if not detour.is_empty(): points = detour
	for id in temporary:
		graph.remove_point(id)
	if driving:
		points = _lane_path(points, left_turn_radius)
		if wide_turns and points.size() >= 2:
			var corner := points[-1]
			var approach := points[-2].direction_to(corner)
			var departure := corner.direction_to(goal)
			if absf(approach.dot(departure)) < .01 and corner.distance_to(goal) > 6:
				var radius := minf(3.5, points[-2].distance_to(corner)*.5)
				var entry := corner - approach*radius
				var exit := corner + departure*radius
				points[-1] = entry
				for part in range(1, 6):
					points.append(entry.bezier_interpolate(entry.lerp(corner, 2.0/3.0), exit.lerp(corner, 2.0/3.0), exit, part/5.0))
	if points.is_empty() or not points[-1].is_equal_approx(goal):
		points.append(goal)
	return points

func _lane_path(centres: PackedVector2Array, left_turn_radius: float) -> PackedVector2Array:
	var lane := PackedVector2Array()
	var previous := Vector2.ZERO
	for i in range(1, centres.size()):
		var a := centres[i-1]
		var b := centres[i]
		if a.is_equal_approx(b): continue
		var direction := a.direction_to(b)
		var right := Vector2(-direction.y, direction.x)
		var middle := (a+b)*.5
		var along_tracks := (middle.y in [-48.0,35.0] and middle.x > -420 and middle.x < -150) or (middle.x in [-420.0,-150.0] and middle.y > -48 and middle.y < 35)
		var offset := right * (TRAM_LANE_OFFSET if along_tracks else 2.35)
		if previous.dot(direction) < -.99:
			# Arc across the junction from the incoming lane to the returning lane.
			var incoming := lane[-1] - a
			for part in range(1, 8):
				var angle := PI*part/8.0
				lane.append(a + incoming*cos(angle) + previous*incoming.length()*sin(angle))
		if not previous.is_zero_approx() and absf(previous.dot(direction)) < .01:
			# Intersect the two lane lines, then round their corner with a tangent arc.
			var corner := lane[-1] + previous * offset.dot(previous)
			var approach := (corner - lane[-2]).dot(previous)
			var exit_length := (b + offset - corner).dot(direction)
			# Start a long vehicle's left turn sooner, before the front swings toward the far curb.
			var turn_radius := left_turn_radius if previous.cross(direction) < 0.0 else 3.5
			var radius := clampf(minf(approach, exit_length) * .5, 0.0, turn_radius)
			if approach >= 0 and exit_length >= 0:
				var entry := corner - previous * radius
				var exit := corner + direction * radius
				lane[-1] = entry
				for part in range(1, 6):
					lane.append(entry.bezier_interpolate(entry.lerp(corner, 2.0/3.0), exit.lerp(corner, 2.0/3.0), exit, part/5.0))
			else:
				lane.append(a + offset)
		elif lane.is_empty() or not lane[-1].is_equal_approx(a + offset):
			lane.append(a + offset)
		lane.append(b + offset)
		previous = direction
	return lane

# Keep the chosen junction while the vehicle follows a bend or U-turn.
var remaining_lane := PackedVector2Array()
var lane_goal := Vector2.INF
var cached_wide_turns := false
var cached_left_turn_radius := 3.5
var cached_arrival_heading := Vector2.ZERO

func driving_path(start: Vector2, goal: Vector2, heading: Vector2, wide_turns := false, arrival_heading := Vector2.ZERO,
		left_turn_radius := 3.5) -> PackedVector2Array:
	if goal.is_equal_approx(lane_goal) and wide_turns == cached_wide_turns and arrival_heading == cached_arrival_heading \
			and left_turn_radius == cached_left_turn_radius:
		var distance_ahead := 0.0
		var best_gap := 4.0
		var best_segment := -1
		var nearest := start
		for i in range(1, remaining_lane.size()):
			var a := remaining_lane[i-1]
			var b := remaining_lane[i]
			if a.is_equal_approx(b): continue
			var snap := Geometry2D.get_closest_point_to_segment(start, a, b)
			var gap := snap.distance_to(start)
			if gap < best_gap and a.direction_to(b).dot(heading) > 0.0:
				best_segment = i
				best_gap = gap
				nearest = snap
			distance_ahead += a.distance_to(b)
			if distance_ahead > 30.0: break
		if best_segment >= 0:
			remaining_lane = remaining_lane.slice(best_segment-1)
			remaining_lane[0] = nearest
			return remaining_lane
	lane_goal = goal
	cached_wide_turns = wide_turns
	cached_left_turn_radius = left_turn_radius
	cached_arrival_heading = arrival_heading
	remaining_lane = path(start, goal, heading, wide_turns, arrival_heading, left_turn_radius)
	return remaining_lane

# Use the English catalog key for the street nearest the centreline,
# since the driving path runs beside it in the vehicle's lane.
const AVENUE_NAMES := {-82:"North Quay Street",-48:"Workshop Street",0:"Main Street",35:"Station Avenue",60:"South Quay Street"}
const CROSS_STREET_NAMES := {-510:"Terminus Road",-420:"Linden Street",-330:"Tram Shed Street",-240:"Track Street",-150:"Filling Station Road",-55:"Depot Street",0:"Market Square Street",48:"Park Street",102:"Quayside Lane",162:"Waterfront Street"}

func street_name(point: Vector2, horizontal: bool) -> String:
	if not horizontal and point.y > FleetParking.SITE.position.y and is_equal_approx(point.x,FleetParking.AISLE.get_center().x):
		return "Vehicle depot"
	var names := AVENUE_NAMES if horizontal else CROSS_STREET_NAMES
	var axis := point.y if horizontal else point.x
	var nearest: int = names.keys()[0]
	for coordinate: int in names:
		if absf(axis-coordinate) < absf(axis-nearest): nearest = coordinate
	if horizontal and nearest == -48 and point.x >= 102: return "East Avenue"
	if horizontal and nearest == 0 and point.x >= 48: return "Quay Street"
	if not horizontal and nearest == 0 and point.y > 24: return "Market Square Extension"
	return names[nearest]

# Read the straight approaches on either side of the sampled junction curves.
func turn_preview(points: PackedVector2Array, heading: Vector2, show_street := false) -> String:
	var incoming := heading.normalized()
	var distance := 0.0
	var turns := PackedStringArray()
	var first_distance := 0.0
	var first_street := ""
	for i in range(1, points.size()):
		var segment := points[i] - points[i-1]
		var length := segment.length()
		if distance > 75: break
		if length >= 3 and minf(absf(segment.x),absf(segment.y)) < .02:
			var outgoing := segment / length
			var angle := incoming.angle_to(outgoing)
			if absf(angle) > PI*.32:
				if turns.is_empty():
					first_distance = distance
					if show_street:
						first_street = street_name((points[i]+points[i-1])*.5,absf(outgoing.x)>.5)
				turns.append("↶" if absf(angle) > PI*.78 else ("↱" if angle > 0 else "↰"))
				if turns.size() == 2: break
			incoming = outgoing
		distance += length
	if turns.is_empty() or first_distance > 35: return ""
	if show_street: return turns[0]+"  "+TranslationServer.translate(first_street)
	if turns.size() == 1:
		turns.insert(0, "↑")
	return "   ›   ".join(turns)
