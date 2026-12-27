extends RefCounted
## End-on Lotten approaches. Static jetties stay behind the vessel's swept hull.
## Moving ramp support is queried separately and is never registered as static pier.
const LANDINGS := [-72.0, -12.0]
const SIGNS := [-1.0, 1.0]
const SHORE_X := 64.75
const SHORE_WIDTH := 1.40
const BOAT_X := 68.0
const JETTY_INNER := 7.0
const JETTY_OUTER := 9.0
const JETTY_TOP := -.28
const RAMP_WIDTH := 1.68
const SHIP_RAMP_Z := 6.32
const SHIP_RAMP_Y := .76
const RAMP_JETTY_Z := 7.08
const GATE_RATE := 2.2
var built := false
var gates: Array[Node3D] = []
var ramps: Array[MeshInstance3D] = []
var opening := PackedFloat32Array([0.0, 0.0])
var forced_closing := PackedByteArray([0, 0])
var last_trip := NAN
var active_ramp_bounds := Rect2()
var ramp_planes: Array[Dictionary] = [{}, {}]
var fixed_bounds: Array[AABB] = []
var railing_finish: Material

func build(game) -> void:
	if built: return
	built = true
	var timber: Material = game._deck_material(Color("#9d8469"), true)
	for landing in LANDINGS.size():
		var sign_z: float = SIGNS[landing]
		var base_z: float = LANDINGS[landing]
		# Six shallow treads join the existing side landing to the end-on jetty.
		for step in 6:
			var top := lerpf(-.66, JETTY_TOP, float(step + 1) / 6.0)
			_add_deck(game, "Lotten end approach %d tread %d" % [landing, step],
				Vector3(SHORE_WIDTH, .16, 3.25 / 6.0), Vector3(SHORE_X, top - .08, base_z + sign_z * (3.75 + (step + .5) * 3.25 / 6.0)), timber)
		_add_deck(game, "Lotten end jetty %d" % landing, Vector3(4.95, .18, 2.0),
			Vector3(66.525, JETTY_TOP - .09, base_z + sign_z * 8.0), timber)
		# Rail colliders use the same roadside registry as existing quay furniture.
		_add_rail(game, "Lotten shore outer rail %d" % landing, Vector3(.06, 1.1, 5.25),
			Vector3(64.05, .02, base_z + sign_z * 6.375))
		_add_rail(game, "Lotten shore inner rail %d" % landing, Vector3(.06, 1.1, 3.25),
			Vector3(65.45, .02, base_z + sign_z * 5.375))
		_add_rail(game, "Lotten jetty back rail %d" % landing, Vector3(4.95, 1.1, .06),
			Vector3(66.525, JETTY_TOP + .55, base_z + sign_z * JETTY_OUTER))
		_add_rail(game, "Lotten jetty outer rail %d" % landing, Vector3(.06, 1.1, 2.0),
			Vector3(69.0, JETTY_TOP + .55, base_z + sign_z * 8.0))
		_add_rail(game, "Lotten jetty inner rail %d" % landing, Vector3(1.50, 1.1, .06),
			Vector3(66.20, JETTY_TOP + .55, base_z + sign_z * JETTY_INNER))
		var pivot_name := "Bow gate pivot" if landing == 0 else "Stern gate pivot"
		gates.append(game.ferry.find_child(pivot_name, true, false) as Node3D)
		var ramp := MeshInstance3D.new()
		ramp.name = "Lotten retractable boarding ramp %d" % landing
		var box := BoxMesh.new()
		box.size = Vector3(RAMP_WIDTH, .06, 1)
		box.material = timber
		ramp.mesh = box
		ramp.hide()
		game.add_child(ramp)
		ramps.append(ramp)

func _add_deck(game, label: String, size: Vector3, center: Vector3, finish: Material) -> void:
	game._pier_section(label, size, center, Color("#9d8469"), finish)
	fixed_bounds.append(AABB(center - size * .5, size))

func _add_rail(game, label: String, size: Vector3, center: Vector3) -> void:
	# Keep one conservative walking collider, with an open tubular visual rail.
	var along := Vector3.RIGHT if size.x > size.z else Vector3.BACK
	var length := maxf(size.x, size.z)
	var count := maxi(1, ceili(length / 1.05))
	var feet: Array[Vector3] = []
	var lowest := INF
	var highest := -INF
	for index in count + 1:
		var point := center + along * (length * float(index) / count - length * .5)
		var floor := -INF
		for offset in [Vector2.ZERO, Vector2(.04,0), Vector2(-.04,0), Vector2(0,.04), Vector2(0,-.04)]:
			var height: float = game._pier_height(point.x + offset.x, point.z + offset.y)
			if is_finite(height): floor = maxf(floor, height)
		assert(is_finite(floor), "Lotten railing post has no supported jetty footing")
		point.y = floor
		feet.append(point)
		lowest = minf(lowest, floor)
		highest = maxf(highest, floor + 1.05)
	var collision_size := Vector3(maxf(.09, size.x), highest - lowest + .04, maxf(.09, size.z))
	var collision_center := Vector3(center.x, (lowest + highest) * .5, center.z)
	var collider: MeshInstance3D = game._make_roadside_solid(label, collision_size, collision_center, Color.WHITE)
	collider.hide()
	fixed_bounds.append(collider.global_transform * collider.get_aabb())
	if railing_finish == null: railing_finish = game._material(Color("#d0d5ce"), .38, false, "paint")
	var pipe := CylinderMesh.new()
	pipe.top_radius = .023
	pipe.bottom_radius = .023
	pipe.height = 1.0
	pipe.radial_segments = 8
	pipe.rings = 0
	var plate := BoxMesh.new()
	plate.size = Vector3(.09,.025,.09)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in feet.size():
		var foot := feet[index]
		_append_rail_tube(surface, pipe, foot, foot + Vector3.UP * 1.05)
		surface.append_from(plate, 0, Transform3D(Basis.IDENTITY, foot + Vector3.UP * .0125))
		if index > 0:
			for height in [.50,1.05]:
				_append_rail_tube(surface, pipe, feet[index - 1] + Vector3.UP * height, foot + Vector3.UP * height)
	var mesh := surface.commit()
	mesh.surface_set_material(0, railing_finish)
	var visual := MeshInstance3D.new()
	visual.name = label + " tubular railing"
	visual.mesh = mesh
	game.add_child(visual)
	fixed_bounds.append(visual.global_transform * mesh.get_aabb())

func _append_rail_tube(surface: SurfaceTool, mesh: Mesh, start: Vector3, finish: Vector3) -> void:
	var axis := finish - start
	var basis := Basis(Quaternion(Vector3.UP, axis.normalized())).scaled_local(Vector3(1, axis.length(), 1))
	surface.append_from(mesh, 0, Transform3D(basis, (start + finish) * .5))

func docked_at(game) -> int:
	var stop: int = game._ferry_stop()
	if stop < 0 or stop >= LANDINGS.size(): return -1
	if absf(game.ferry.position.x - BOAT_X) > .10 or absf(game.ferry.position.z - LANDINGS[stop]) > .10: return -1
	if absf(game.ferry_velocity_z) > .10: return -1
	return stop

func advance(game, delta: float) -> void:
	if not built: return
	var trip: float = game._ferry_clock()
	if is_finite(last_trip) and (trip < last_trip or floori(trip / 29.0) != floori(last_trip / 29.0)):
		forced_closing.fill(0)
	last_trip = trip
	active_ramp_bounds = Rect2()
	var docked := docked_at(game)
	for landing in LANDINGS.size():
		if docked != landing: forced_closing[landing] = 0
		var occupied := docked == landing and _occupies_transfer_zone(game, landing)
		if occupied: forced_closing[landing] = 0
		var boarding_phase := fposmod(game._ferry_clock(), 29.0) < 4.4
		var keep_open := docked == landing and (occupied or (boarding_phase and forced_closing[landing] == 0))
		var next := move_toward(opening[landing], 1.0 if keep_open else 0.0, maxf(delta, 0.0) * GATE_RATE)
		if docked != landing or not _gate_sweep_occupied(game, landing, next):
			opening[landing] = next
		if is_instance_valid(gates[landing]): gates[landing].rotation.y = SIGNS[landing] * PI * .5 * opening[landing]
		# Support exists only once the opening is wide enough for a child capsule.
		if docked == landing and opening[landing] >= .98:
			_update_ramp(game, landing)
		else:
			ramps[landing].hide()
			ramp_planes[landing] = {}

# The gate sweeps inward past the transfer zone. Pause it before the leaf
# can push a passenger sideways into the saloon as the ferry arrives.
func _gate_sweep_occupied(game, landing: int, next: float) -> bool:
	var current := float(opening[landing])
	if current == next or not is_instance_valid(game.walker) or not game.walker.visible:
		return false
	var local: Vector3 = game.ferry.to_local(game.walker.global_position)
	if absf(local.y-.68) > .85: return false
	var point := Vector2(local.x+.84, 6.06-local.z*SIGNS[landing])
	var angle := clampf(point.angle(), minf(current,next)*PI*.5, maxf(current,next)*PI*.5)
	var tip := Vector2.from_angle(angle)*1.612
	var closest := Geometry2D.get_closest_point_to_segment(point, Vector2.ZERO, tip)
	# Body radius .18, gate tube .026 and capsule collision margin .005.
	return point.distance_squared_to(closest) < .216*.216

func _update_ramp(game, landing: int) -> void:
	var ship: Vector3 = game.ferry.to_global(Vector3(0, SHIP_RAMP_Y, SIGNS[landing] * SHIP_RAMP_Z))
	var jetty := Vector3(BOAT_X, JETTY_TOP, LANDINGS[landing] + SIGNS[landing] * RAMP_JETTY_Z)
	var along := ship.direction_to(jetty)
	var across := Vector3.UP.cross(along).normalized()
	var normal := along.cross(across).normalized()
	var length := ship.distance_to(jetty)
	var center := (ship + jetty) * .5
	var ramp: MeshInstance3D = ramps[landing]
	ramp.transform = Transform3D(Basis(across, normal, along).scaled_local(Vector3(1, 1, length + .12)), center - normal * .03)
	ramp.show()
	# Only one landing can be docked. Include lateral reach and both end lips.
	active_ramp_bounds = Rect2(Vector2(ship.x, ship.z), Vector2.ZERO).expand(
		Vector2(jetty.x, jetty.z)).grow(RAMP_WIDTH * .5 + .07)
	ramp_planes[landing] = {"ship": ship, "jetty": jetty, "along": along, "across": across, "normal": normal, "length": length}

func height(game, x: float, z: float) -> float:
	var landing := docked_at(game)
	if landing < 0 or opening[landing] < .98 or ramp_planes[landing].is_empty(): return NAN
	var plane: Dictionary = ramp_planes[landing]
	var normal: Vector3 = plane.normal
	var origin: Vector3 = plane.ship
	if normal.y < .8: return NAN
	var y := origin.y - (normal.x * (x - origin.x) + normal.z * (z - origin.z)) / normal.y
	var offset := Vector3(x, y, z) - origin
	if absf(offset.dot(plane.across)) > RAMP_WIDTH * .5: return NAN
	var distance := offset.dot(plane.along)
	return y if distance >= -.06 and distance <= float(plane.length) + .06 else NAN

func landing_at(point: Vector3) -> int:
	for landing in LANDINGS.size():
		var distance: float = (point.z - LANDINGS[landing]) * SIGNS[landing]
		var on_shore_leg := absf(point.x - SHORE_X) <= SHORE_WIDTH * .5 and distance >= 3.75 and distance <= 7.0
		var on_jetty := point.x >= 64.05 and point.x <= 69.0 and distance >= 7.0 and distance <= 9.0
		var on_old_landing := absf(point.x - 64.9) <= 1.0 and absf(point.z - LANDINGS[landing]) <= 3.75
		if on_shore_leg or on_jetty or on_old_landing:
			# The north jetty is beneath the bridge; its road is not a landing.
			var top := JETTY_TOP if on_jetty else -.66
			if on_shore_leg:
				var step := clampi(floori((distance - 3.75) / (3.25 / 6.0)), 0, 5)
				top = lerpf(-.66, JETTY_TOP, float(step + 1) / 6.0)
			if absf(point.y - top) <= .45: return landing
	return -1

func near_boarding(point: Vector3) -> int:
	for landing in LANDINGS.size():
		var distance: float = (point.z - LANDINGS[landing]) * SIGNS[landing]
		if absf(point.x - BOAT_X) <= 1.05 and distance >= 5.8 and distance <= 8.4 and point.y >= -1.0 and point.y <= .8:
			return landing
	return -1

func should_hold_departure(game, previous_trip: float, next_trip: float) -> bool:
	# Check the currently occupied landing before the trip clock crosses departure.
	if not is_finite(previous_trip) or not is_finite(next_trip) or next_trip < previous_trip: return false
	var phase := fposmod(previous_trip, 58.0)
	if fposmod(previous_trip, 29.0) >= 5.0: return false
	var stop := 0 if phase < 29.0 else 1
	if absf(game.ferry.position.x - BOAT_X) > .10 or absf(game.ferry.position.z - LANDINGS[stop]) > .10: return false
	var departure := floorf(previous_trip / 29.0) * 29.0 + 5.0
	if previous_trip > departure or next_trip < departure: return false
	if _occupies_transfer_zone(game, stop) or _gate_sweep_occupied(game, stop, 0.0): return true
	# A large simulation step can include closing before departure. Do not
	# freeze an early dwell just because its gate is currently open.
	var time_to_close := float(opening[stop]) / GATE_RATE
	var available := maxf(0.0, departure - previous_trip)
	if available + .000001 >= time_to_close: return false
	# A genuinely late close holds the vessel, but must keep closing even
	# when the caller freezes its trip clock rather than advancing to 4.999.
	forced_closing[stop] = 1
	return opening[stop] > .01

func _occupies_transfer_zone(game, landing: int) -> bool:
	if not is_instance_valid(game.walker) or not game.walker.visible: return false
	var point: Vector3 = game.walker.global_position
	var distance: float = (point.z - LANDINGS[landing]) * SIGNS[landing]
	return absf(point.x - BOAT_X) <= 1.15 and distance >= 5.5 and distance <= 7.8 and absf(point.y - JETTY_TOP) <= 1.0

func can_board(game, from: Vector3, to: Vector3) -> bool:
	return _transfer_allowed(game, from, to, true)

func can_disembark(game, from: Vector3, to: Vector3) -> bool:
	return _transfer_allowed(game, from, to, false)

func _transfer_allowed(game, from: Vector3, to: Vector3, boarding: bool) -> bool:
	var landing := docked_at(game)
	if landing < 0 or opening[landing] < .98 or ramp_planes[landing].is_empty(): return false
	if not from.is_finite() or not to.is_finite() or from.distance_to(to) > .35: return false
	for point in [from, to]:
		var support := height(game, point.x, point.z)
		if not is_finite(support) or absf(point.y - support) > .20: return false
		if absf(point.x - BOAT_X) > RAMP_WIDTH * .5 - .18: return false
		var distance: float = (point.z - LANDINGS[landing]) * SIGNS[landing]
		if distance < SHIP_RAMP_Z - .20 or distance > RAMP_JETTY_Z + .20: return false
	var previous_distance: float = (from.z - LANDINGS[landing]) * SIGNS[landing]
	var next_distance: float = (to.z - LANDINGS[landing]) * SIGNS[landing]
	if boarding:
		return previous_distance > 6.50 and next_distance <= 6.50
	return previous_distance <= 6.50 and next_distance > 6.50
