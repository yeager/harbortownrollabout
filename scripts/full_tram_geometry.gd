extends RefCounted
## Track and GLB coordinate conventions for the 30.8 m articulated tram.

const TARGET_LENGTH := 30.8
const INNER_BOGIE_SPACING := 5.70
const HINGE_OFFSET := 5.35
const HINGE_TO_OUTER_BOGIE := 4.25
const BOGIE_HALF_WHEELBASE := .90
const FULL_WHEEL_RADIUS := .315
const FULL_BODY_WIDTH := 2.65
const END_BODY_REACH := TARGET_LENGTH*.5-HINGE_OFFSET
const FULL_BODY_LENGTHS := [HINGE_OFFSET*2,END_BODY_REACH,END_BODY_REACH]

static func at_platform_stop(route: Curve3D, at: float, stop_offset: float, speed: float) -> bool:
	var length := route.get_baked_length()
	return is_zero_approx(speed) and absf(wrapf(at - stop_offset, -length * .5, length * .5)) <= .01

static func full_train_pose(route: Curve3D, offset: float, span: float) -> Dictionary:
	var half_arc := inner_bogie_half_arc(route,offset,span)
	var front := sample_track(route,offset+half_arc,span)
	var rear := sample_track(route,offset-half_arc,span)
	var center := (front+rear)*.5
	var forward := rear.direction_to(front)
	var bogie_centers: Array[Vector3] = [rear,front]
	var body_axes: Array[Vector3] = [forward,forward]
	var footprints: Array[Transform3D] = [Transform3D(Basis.looking_at(forward),center)]
	for side: float in [-1.0,1.0]:
		var hinge := center+forward*(side*HINGE_OFFSET)
		var bogie := outer_bogie_point(route,offset,span,hinge,side)
		var outward := hinge.direction_to(bogie)
		footprints.append(Transform3D(Basis.looking_at(outward),hinge+outward*END_BODY_REACH*.5))
		bogie_centers.append(bogie)
		body_axes.append(outward*side)
	return {"footprints":footprints,"bogie_centers":bogie_centers,"body_axes":body_axes}

## Return the signed rear and front rail offsets relative to the centre car.
## Project both ends of each outer body edge to account for curve overhang.
static func route_envelope(route: Curve3D, at: float, span: float) -> Vector2:
	var pose := full_train_pose(route, at, span)
	var footprints: Array[Transform3D] = pose.footprints
	var envelope := Vector2(INF, -INF)
	for body in range(1, footprints.size()):
		var end := footprints[body]
		for side in [-1.0, 0.0, 1.0]:
			var nose := end * Vector3(side * FULL_BODY_WIDTH * .5, 0, -END_BODY_REACH * .5)
			var offset := wrapf(route.get_closest_offset(nose) - at, -span * .5, span * .5)
			envelope.x = minf(envelope.x, offset)
			envelope.y = maxf(envelope.y, offset)
	return envelope

static func bogie_pose(route: Curve3D, center: Vector3, span: float) -> Transform3D:
	var offset := route.get_closest_offset(center)
	return track_chord_pose(route, offset, BOGIE_HALF_WHEELBASE, span)

static func track_chord_pose(route: Curve3D, offset: float, half_wheelbase: float, span: float) -> Transform3D:
	var first := sample_track(route, offset - half_wheelbase, span)
	var last := sample_track(route, offset + half_wheelbase, span)
	return Transform3D(Basis.looking_at(first.direction_to(last)), (first + last) * .5)

static func sample_track(route: Curve3D, offset: float, span: float) -> Vector3:
	return route.sample_baked(fposmod(offset,span))

# Arc distance is longer than the fixed bogie spacing on a bend.
static func inner_bogie_half_arc(route: Curve3D, offset: float, span: float) -> float:
	# Keep the original 16-bit bisection cells while narrowing the interval
	# with the measured chord length on each side.
	const CELLS := 65536
	const LOWER := INNER_BOGIE_SPACING * .5
	const WIDTH := HINGE_OFFSET - LOWER
	var low := 0
	var high := CELLS
	var low_distance := sample_track(route, offset + LOWER, span).distance_to(sample_track(route, offset - LOWER, span))
	var high_distance := sample_track(route, offset + HINGE_OFFSET, span).distance_to(sample_track(route, offset - HINGE_OFFSET, span))
	for iteration in 24:
		if high - low <= 1: break
		var cell := (low + high) >> 1
		if iteration < 6 and high_distance > low_distance:
			var fraction := clampf((INNER_BOGIE_SPACING - low_distance) / (high_distance - low_distance), 0.0, 1.0)
			cell = clampi(low + roundi((high - low) * fraction), low + 1, high - 1)
		var step := LOWER + WIDTH * cell / CELLS
		var distance := sample_track(route, offset + step, span).distance_to(sample_track(route, offset - step, span))
		if distance < INNER_BOGIE_SPACING:
			low = cell
			low_distance = distance
		else:
			high = cell
			high_distance = distance
	return LOWER + WIDTH * (low + high) * .5 / CELLS

# The end body shares the hinge with the middle body. Place its bogie
# on the rail at the model's fixed hinge-to-bogie distance.
static func outer_bogie_point(route: Curve3D, offset: float, span: float,
		hinge: Vector3, direction: float) -> Vector3:
	const CELLS := 65536
	const WIDTH := 15.0 - HINGE_OFFSET
	var low := 0
	var high := CELLS
	var low_distance := sample_track(route, offset + direction * HINGE_OFFSET, span).distance_to(hinge)
	var high_distance := sample_track(route, offset + direction * 15.0, span).distance_to(hinge)
	for iteration in 24:
		if high - low <= 1: break
		var cell := (low + high) >> 1
		if iteration < 6 and high_distance > low_distance:
			var fraction := clampf((HINGE_TO_OUTER_BOGIE - low_distance) / (high_distance - low_distance), 0.0, 1.0)
			cell = clampi(low + roundi((high - low) * fraction), low + 1, high - 1)
		var step := HINGE_OFFSET + WIDTH * cell / CELLS
		var distance := sample_track(route, offset + direction * step, span).distance_to(hinge)
		if distance < HINGE_TO_OUTER_BOGIE:
			low = cell
			low_distance = distance
		else:
			high = cell
			high_distance = distance
	return sample_track(route, offset + direction * (HINGE_OFFSET + WIDTH * (low + high) * .5 / CELLS), span)


static func exported_shell_pose(footprint: Transform3D, body: int) -> Transform3D:
	if body > 0:
		var outward := -footprint.basis.z
		# The Blender shell origin is 5.10 m outboard of the hinge.
		footprint.origin += outward*(5.10-END_BODY_REACH*.5)
		if body == 1:
			footprint.basis = Basis.looking_at(-outward)
	return footprint
