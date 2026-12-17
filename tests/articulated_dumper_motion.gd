extends SceneTree
const Motion = preload("res://scripts/articulated_dumper_motion.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	# Preview poses must agree exactly with full wheel integration.
	var rng := RandomNumberGenerator.new()
	rng.seed = 74
	for i in 2000:
		var rear := Vector2(rng.randf_range(-150,150),rng.randf_range(-150,150))
		var yaw := rng.randf_range(-PI,PI)
		var joint := rng.randf_range(-Motion.LIMIT,Motion.LIMIT) if i % 2 else 0.0
		var target := rng.randf_range(-Motion.LIMIT,Motion.LIMIT) if i % 2 else 0.0
		var speed := rng.randf_range(-16,16)
		var dt := rng.randf_range(0,.25)
		var full := Motion.predict(rear,yaw,joint,speed,target,dt)
		var preview := Motion.predict(rear,yaw,joint,speed,target,dt,true)
		for field in ["rear","yaw","articulation","hinge"]:
			if full[field] != preview[field]:
				printerr("Prediction mismatch ", i, " ", field)
				quit(1)
				return
	print("Matched 2000 prediction pairs")
	# Independent rigid-body velocity constraint, including steering while stopped.
	var cases := 0
	var max_residual := 0.0
	for speed in [-12.0, -2.0, 0.0, 2.0, 12.0]:
		for degrees in range(-45, 46, 5):
			for slew in [-.5, 0.0, .5]:
				var angle := deg_to_rad(float(degrees))
				var rate := Motion.rates(speed, angle, slew)
				var rear_forward := Motion.forward(.73)
				var front_forward := Motion.forward(.73 + angle)
				var front_left := Motion.left(.73 + angle)
				var actual_velocity: Vector2 = rear_forward * speed + Motion.left(.73) * (4.321 * rate.x) + front_left * (1.277 * (rate.x + slew))
				max_residual = maxf(max_residual, absf(actual_velocity.dot(front_left)))
				assert(absf(actual_velocity.dot(front_left)) < .000003)
				assert(absf(actual_velocity.dot(front_forward) - rate.y) < .000003)
				cases += 1
	var straight := Motion.predict(Vector2(12,-7), .0, .0, 5.0, .0, .2)
	assert(straight.rear.distance_to(Vector2(12,-6)) < .00001)
	for path in straight.wheel_paths: assert(absf(path - 1.0) < .000001)
	var zero := Motion.predict(Vector2(12,-7), .2, .3, 5.0, -.3, 0.0)
	assert(zero.rear == Vector2(12,-7) and zero.yaw == .2 and zero.articulation == .3)
	for path in zero.wheel_paths: assert(path == 0.0)
	# Analytic constant-angle circle after 10s; then reverse retraces it.
	var point := Vector2.ZERO
	var yaw := 0.0
	var angle := deg_to_rad(30.0)
	var curvature := sin(angle) / (4.321 * cos(angle) + 1.277)
	for i in 600:
		var next := Motion.predict(point, yaw, angle, 4.0, angle, 1.0/60.0)
		point = next.rear; yaw = next.yaw
	var expected := Vector2((1.0-cos(40.0*curvature))/curvature, sin(40.0*curvature)/curvature)
	assert(point.distance_to(expected) < .002 and absf(yaw-40.0*curvature) < .00001)
	var circle_error := point.distance_to(expected)
	for i in 600:
		var next := Motion.predict(point, yaw, angle, -4.0, angle, 1.0/60.0)
		point = next.rear; yaw = next.yaw
	assert(point.length() < .002 and absf(yaw) < .00001)
	var turning := Motion.predict(Vector2.ZERO, 0.0, angle, 4.0, angle, .1)
	for axle in 3: assert(turning.wheel_paths[axle*2] < turning.wheel_paths[axle*2+1])
	assert(turning.maximum_tandem_lateral_speed > 0.0)
	# Steering slew contributes even at zero rear speed. Predicting may be discarded.
	var start := Vector2(8,9)
	var stationary := Motion.predict(start, .0, .0, .0, 2.0, .1)
	assert(stationary.rear == start and stationary.yaw < 0 and stationary.articulation > 0)
	assert(absf(stationary.articulation - Motion.MAX_STEER_RATE*.1) < .000001)
	assert(absf(stationary.front_axle.distance_to(stationary.hinge) - 1.277) < .000001)
	var mirror := Motion.predict(Vector2.ZERO, .0, -angle, 4.0, -angle, .1)
	assert(absf(mirror.rear.x + turning.rear.x) < .000001)
	assert(absf(mirror.rear.y - turning.rear.y) < .000001)
	# Hydraulic target clamp and timestep convergence with changing articulation.
	var ends: Array[Dictionary] = []
	for dt in [.1, 1.0/120.0]:
		var position := Vector2.ZERO
		var heading := .0
		var joint := .0
		for i in int(round(3.0/dt)):
			var next := Motion.predict(position, heading, joint, 3.0, 5.0, dt)
			position = next.rear; heading = next.yaw; joint = next.articulation
		assert(absf(joint - PI/4.0) < .000001)
		ends.append({"position": position, "heading": heading})
	var timestep_error: float = ends[0].position.distance_to(ends[1].position)
	assert(timestep_error < .001)
	assert(absf(float(ends[0].heading) - float(ends[1].heading)) < .00001)
	print("AX40_MOTION ",JSON.stringify({"pass":true,"velocity_constraints":cases,"max_lateral_residual_mps":max_residual,"circle_error_m":circle_error,"timestep_error_m":timestep_error,"reverse_return_error_m":point.length(),"scope":"planar kinematics only; no gameplay, collision, terrain or tyre-force proof"}))
	quit()
