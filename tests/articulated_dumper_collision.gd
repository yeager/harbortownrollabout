extends SceneTree
const Motion = preload("res://scripts/articulated_dumper_motion.gd")
const Sweep = preload("res://scripts/articulated_dumper_collision.gd")
var tests := 0
var maximum_queries := 0
var volumes: Array[Dictionary] = [
	{"frame":"front", "center":Vector3(0,1.8,2.0), "half":Vector3(1.7,1.8,2.36)},
	{"frame":"rear", "center":Vector3(0,1.9,-3.3), "half":Vector3(1.8,1.9,3.6)}]

func _initialize() -> void: verify.call_deferred()

func probe(start: Dictionary, speed: float, target: float, duration: float, obstacles: Array[AABB]) -> Dictionary:
	var initial := start.duplicate(true)
	var sweep := Sweep.new()
	var result := sweep.clip(start, speed, target, duration, volumes, obstacles)
	assert(start == initial, "Prediction must not mutate committed state")
	assert(not result.initial_overlap)
	for volume in volumes:
		for obstacle in obstacles:
			assert(not Sweep.overlaps(volume, result.state, obstacle, .0), "Returned pose must remain clear")
	maximum_queries = maxi(maximum_queries, result.queries)
	tests += 1
	return result

func check_repeated_half_steps() -> void:
	var sweep := Sweep.new()
	sweep.road_pose = func(pose: Dictionary) -> Dictionary:
		var frame := Transform3D(Basis.IDENTITY, Vector3(pose.hinge.x, 0, pose.hinge.y))
		return {"front": frame, "rear": frame}
	for speed in [-.01, .01]:
		var start := {"rear": Vector2(0, 100), "yaw": 0.0, "articulation": 0.0, "hinge": Vector2(0, 100 + Motion.REAR_OFFSET)}
		var wall := AABB(Vector3(1.801, 0, 90), Vector3(.1, 4, 30))
		var detailed: Array[Dictionary] = volumes.duplicate(true)
		for volume in detailed: volume["kind"] = "body"
		var result := sweep.clip(start, speed, 0.0, 1.0 / 60.0, detailed, [wall])
		assert(not result.blocked and result.accepted_seconds == 1.0 / 60.0)
		assert(absf(result.state.rear.y - 100.0 - speed / 60.0) < .00001)
		assert(result.queries < 40)
		for path in result.state.wheel_paths:
			assert(is_equal_approx(path, speed / 60.0))

func verify() -> void:
	check_repeated_half_steps()
	var start := {"rear":Vector2(0,-4.321), "yaw":0.0, "articulation":0.0}
	var clear := probe(start, 12.0, .0, .25, [])
	assert(not clear.blocked and clear.accepted_seconds == .25)
	for distance in clear.state.wheel_paths: assert(absf(distance-3.0) < .000001)
	# Pole narrower than a single normal frame's travel: reject tunnelling.
	var pole := AABB(Vector3(-.025,.1,5.0),Vector3(.05,3,.05))
	var hit := probe(start, 12.0, .0, .25, [pole])
	assert(hit.blocked and hit.accepted_seconds > .0 and hit.accepted_seconds < .25)
	assert(hit.volume == 0)
	for path in hit.state.wheel_paths: assert(absf(path-12.0*hit.accepted_seconds) < .00001)
	var parallel_wall := AABB(Vector3(1.81,.1,-20),Vector3(.1,4,50))
	var parallel := probe(start,12.0,0.0,.25,[parallel_wall])
	assert(not parallel.blocked and parallel.queries == 4)
	var away := probe(start,-2.0,0.0,.25,[pole])
	assert(not away.blocked)
	# Same XZ footprint above or below the vehicle cannot block it.
	for y in [4.1,-3.0]:
		var raised := pole; raised.position.y = y; raised.size.y = .1
		assert(not probe(start, 12.0, .0, .25, [raised]).blocked)
	var rear_pole := AABB(Vector3(-.025,.1,-7.2),Vector3(.05,3,.05))
	var backwards := probe(start, -12.0, .0, .25, [rear_pole])
	assert(backwards.blocked and backwards.volume == 1)
	for path in backwards.state.wheel_paths: assert(path < 0)
	# Swept rotation: tiny pole at the front corner's intermediate trajectory.
	# Endpoints are disjoint, but one middle pose intersects it.
	var rotational: Dictionary = {}
	var rotation_obstacle := AABB()
	var endpoint := Motion.predict(start.rear,start.yaw,start.articulation,0.0,PI/4.0,.25)
	for x_step in range(165, 211):
		for z_step in range(421, 446):
			var obstacle := AABB(Vector3(float(x_step)/100,.2,float(z_step)/100),Vector3(.008,2,.008))
			if Sweep.overlaps(volumes[0],start,obstacle,0.0) or Sweep.overlaps(volumes[0],endpoint,obstacle,0.0): continue
			var middle := Motion.predict(start.rear,start.yaw,start.articulation,0.0,PI/4.0,.125)
			if Sweep.overlaps(volumes[0],middle,obstacle,0.0):
				rotation_obstacle = obstacle
				rotational = probe(start,0.0,PI/4.0,.25,[obstacle])
				break
		if not rotational.is_empty(): break
	assert(not rotational.is_empty(), "Fixture must find an actual intermediate-only collision")
	assert(rotational.blocked and rotational.accepted_seconds < .125)
	assert(absf(rotational.state.yaw) > 0 and rotational.state.articulation > 0)
	assert(rotational.state.maximum_tandem_lateral_speed > 0)
	# Invalid spawn is explicit, never silently accepted or moved deeper.
	var invalid := Sweep.new().clip(start,2.0,.0,.1,volumes,[AABB(Vector3(-1,1,1),Vector3(2,1,1))])
	assert(invalid.initial_overlap and invalid.blocked and invalid.accepted_seconds == 0)
	print("AX40_COLLISION ",JSON.stringify({"pass":true,"cases":tests,"maximum_sat_queries":maximum_queries,"pole_stop_seconds":hit.accepted_seconds,"rotating_stop_seconds":rotational.accepted_seconds,"rotation_obstacle":str(rotation_obstacle),"scope":"synthetic supplied OBBs vs static AABBs; no model fit, dynamic obstacle or normal gameplay proof"}))
	quit()
