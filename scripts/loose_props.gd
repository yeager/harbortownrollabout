extends RefCounted
## Only explicitly registered loose items move. Fixed street furniture stays solid.

# Vertical motion only. The obstacle sweep still sets the safe horizontal endpoint.
const GRAVITY := 9.81
const REBOUND := .49

var props: Array[Node3D] = []
var flights: Dictionary[Node3D, Dictionary] = {}


func register(prop: Node3D) -> void:
	props.append(prop)


func hit(game, motion: Vector3, people: Array) -> void:
	motion.y = 0.0
	if motion.is_zero_approx():
		return
	var car: Node3D = game.ambulance
	var reach := maxf(game.front_reach, game.rear_reach) + float(game.player_half_size.x) + motion.length() + 1.0
	for prop in props:
		if prop.position.distance_squared_to(car.position) > reach * reach or flights.has(prop) or not prop.visible:
			continue
		var bin := prop.has_meta("waste_stream")
		if bin and game.vehicle_index == game.REFUSE:
			continue
		var radius := .36 if bin else .22
		var size := Vector3(radius, .65, radius)
		if not is_finite(game._road_body_contact(AABB(prop.position - size, size * 2.0), motion)):
			continue
		var side := car.basis.x
		if side.dot(prop.position - car.position) < 0:
			side = -side
		var distance := clampf(1.7 + absf(game.speed) * .17, 1.7, 3.2)
		var displacement := _clear_throw(game, prop, motion.normalized(), side, distance, radius)
		if displacement.is_zero_approx():
			continue
		flights[prop] = {
			"start": prop.transform, "travel": displacement, "time": 0.0,
			"duration": .42 + .12 * displacement.length(), "people": people,
		}


func _clear_throw(game, prop: Node3D, forward: Vector3, side: Vector3, distance: float, radius: float) -> Vector3:
	var start := prop.position
	var area := Rect2(Vector2(start.x, start.z), Vector2.ZERO).grow(distance + 1.0)
	# Reuse the full local sweep including parked cars, pedestrians, trees and water.
	var obstacles: Array[AABB] = game._dumper_obstacles(area, game.tram.rail_bounds())
	for other in props:
		if other != prop and other.visible:
			var size := Vector3(.36, 1, .36)
			obstacles.append(AABB(other.position - size, size * 2))
	# An adjacent row of bins can force the throw straight ahead.
	var best := Vector3.ZERO
	for direction: Vector3 in [(forward + side).normalized(), forward, side]:
		var travel := direction * distance
		for bounds in obstacles:
			var contact = bounds.grow(radius + .06).intersects_segment(start, start + travel)
			if contact != null:
				travel = travel.limit_length(maxf(0, start.distance_to(contact) - .03))
		if travel.length_squared() > best.length_squared():
			best = travel
		if best.length() >= distance - .01:
			break
	return best


func update(game, delta: float) -> void:
	if flights.is_empty():
		return
	for prop: Node3D in flights.keys():
		var flight := flights[prop]
		var start: Transform3D = flight.start
		var travel: Vector3 = flight.travel
		flight.time += delta
		var t := minf(1.0, flight.time / flight.duration)
		var point := start.origin + travel * (1.0 - (1.0 - t) ** 2)
		# A person can step into a previously clear path while the item is airborne.
		for person: Node3D in flight.people:
			if person.is_visible_in_tree() and person.global_position.distance_squared_to(point) < 1.0:
				point = prop.position
				t = 1.0
				break
		point.y = game._foot_height(point.x, point.z)
		if t >= 1.0:
			prop.transform = Transform3D(start.basis, point)
			flights.erase(prop)
			continue
		var lift := bounce_height(flight.time, flight.duration)
		point.y += lift
		var axis := Vector3.UP.cross(travel).normalized()
		prop.transform = Transform3D(start.basis.rotated(axis, 1.35 * lift), point)


static func bounce_height(elapsed: float, duration: float) -> float:
	# Two parabolas under the same gravity. Rebound speed sets the second flight time.
	var first := duration / (1.0 + REBOUND)
	if elapsed <= first:
		return .5 * GRAVITY * elapsed * (first - elapsed)
	return .5 * GRAVITY * (elapsed - first) * (duration - elapsed)
