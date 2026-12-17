extends RefCounted
## Inputs: metres, seconds, radians; signed speed at rear tandem midpoint in m/s.
## Planar low-speed articulated kinematics. Prediction only: caller must collision-test
## both assemblies before applying the returned pose, rig angle and wheel paths.
## Rear tandem midpoint is the equivalent no-slip axle; actual tandem tyres scrub
## laterally in a turn. This is not a suspension, terrain or tyre-force simulation.
const FRONT_OFFSET := 1.277
const REAR_OFFSET := 4.321
const HALF_TRACK := 1.318
const TANDEM_HALF := .970
const LIMIT := PI / 4.0
const MAX_STEER_RATE := PI / 6.0 # provisional gameplay hydraulic slew, rad/s
const MAX_STEP := 1.0 / 120.0


static func forward(yaw: float) -> Vector2:
	return Vector2(sin(yaw), cos(yaw)) # world X/Z; +X is driver's left


static func left(yaw: float) -> Vector2:
	return Vector2(cos(yaw), -sin(yaw))


static func rates(speed: float, articulation: float, slew: float) -> Vector2:
	# Front lateral velocity = -v*sin(d) + b*w*cos(d) + a*(w+d_dot).
	var rear_yaw_rate := (speed * sin(articulation) - FRONT_OFFSET * slew) / (REAR_OFFSET * cos(articulation) + FRONT_OFFSET)
	var front_speed := speed * cos(articulation) + REAR_OFFSET * rear_yaw_rate * sin(articulation)
	return Vector2(rear_yaw_rate, front_speed)


static func predict(rear: Vector2, yaw: float, articulation: float, speed: float,
		target: float, delta: float, pose_only := false) -> Dictionary:
	assert(rear.is_finite() and is_finite(yaw) and is_finite(articulation))
	assert(is_finite(speed) and is_finite(target) and is_finite(delta))
	assert(delta >= 0.0 and delta <= .25, "Bound physics timestep before prediction")
	assert(absf(articulation) <= LIMIT + 0.000001)
	target = clampf(target, -LIMIT, LIMIT)
	var paths := PackedFloat64Array() if pose_only else PackedFloat64Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	var max_scrub := 0.0
	var count := maxi(1, ceili(delta / MAX_STEP))
	var step := delta / float(count)
	# Keep float32 substep rounding identical to a committed move.
	if pose_only and articulation == 0.0 and target == 0.0:
		var stride := forward(yaw) * (speed * step)
		for iteration in count: rear += stride
		count = 0
	for iteration in count:
		var end_angle := move_toward(articulation, target, MAX_STEER_RATE * step)
		var slew := (end_angle - articulation) / step if step > 0 else 0.0
		var midpoint := (articulation + end_angle) * .5
		var velocity := rates(speed, midpoint, slew)
		var omega := float(velocity.x)
		var angle := omega * step
		# Exact circular arc for the substep's constant midpoint curvature.
		var half_angle := angle * .5
		var sinc := sin(half_angle) / half_angle if absf(half_angle) > .000001 else 1.0 - half_angle * half_angle / 6.0
		rear += forward(yaw + half_angle) * (speed * step * sinc)
		yaw += angle
		articulation = end_angle
		if pose_only: continue
		for axle in 3:
			for side in 2:
				var x := HALF_TRACK if side == 0 else -HALF_TRACK
				var longitudinal := float(velocity.y) - (omega + slew) * x if axle == 0 else speed - omega * x
				paths[axle * 2 + side] += longitudinal * step
		max_scrub = maxf(max_scrub, absf(omega) * TANDEM_HALF)
	var hinge := rear + forward(yaw) * REAR_OFFSET
	if pose_only:
		return {"rear":rear, "yaw":yaw, "articulation":articulation, "hinge":hinge}
	return {"rear": rear, "yaw": yaw, "articulation": articulation,
		"hinge": hinge, "front_axle": hinge + forward(yaw + articulation) * FRONT_OFFSET,
		"wheel_paths": paths, "maximum_tandem_lateral_speed": max_scrub}
