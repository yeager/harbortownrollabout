extends RefCounted
## Move the vacancy along the surveyed western row, then back again.
const Wheels = preload("res://scripts/fleet_wheel_motion.gd")
const Driver = preload("res://scripts/fleet_driver.gd")
const Route = preload("res://scripts/fleet_apron_route.gd")

var delay := 45.0
var active := -1
var returning := false
var _driver: Driver
var _rig: Wheels
var _leg := -1
var _elapsed := 0.0
var _retry := 0.0
var _blocked := 0.0

func wheels(game, id: int) -> Wheels:
	var car: Node3D = game.parked_cars[id]
	if not car.has_meta("apron_wheels"):
		car.set_meta("apron_wheels", game._rig_wheels(car))
	return Wheels.new(car, car.get_meta("apron_wheels"))

func stop(game) -> void:
	if active >= 0:
		_driver.detach(game)
		_rig.plan_arc(0.0)
		_rig.steer(PI)
		_driver = null
		_rig = null
	active = -1
	game.fleet_apron_route = null
	delay = 45.0
	_elapsed = 0.0
	_retry = 0.0
	_blocked = 0.0
	_leg = -1

func _begin(game, id: int, inbound: bool, resume: bool) -> bool:
	var car: Node3D = game.parked_cars[id]
	if id == game.vehicle_index or not car.visible:
		return false
	var rig := wheels(game, id)
	var route: Route = game._fleet_apron_plan(id, rig, inbound, resume)
	if route == null:
		return false
	if not resume:
		var target := {"id": id, "key": route.key, "pose": route.sample(route.count)}
		if not game._restore_fleet_parked([target], false, true):
			return false
	active = id
	returning = inbound
	_rig = rig
	_driver = Driver.new(game, car, id)
	game.fleet_apron_route = route
	return true

func restore(game) -> void:
	var saved: Variant = game.road_checkpoint.get("fleet_apron_v1")
	if not saved is Dictionary or not saved.get("returning") is bool or not saved.get("key") is String:
		return
	var keys: PackedStringArray = game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)
	var id := keys.find(saved.key)
	if id in [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN]:
		_begin(game, id, saved.returning, true)

func _schedule(game) -> void:
	delay = 10.0
	var player: Vector3 = game.walker.position if game.walker.visible else game.ambulance.position
	var distance := player.distance_squared_to(Vector3(-298, 0, -65))
	if distance > 100.0 * 100.0 or distance < 10.0 * 10.0:
		return
	var ids := [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN]
	for inbound: bool in [returning, not returning]:
		for i in ids.size():
			var id: int = ids[2 - i if inbound else i]
			if _begin(game, id, inbound, false):
				return

func tick(game, delta: float) -> void:
	if game.mode != "playing" or game.paused:
		return
	if active < 0:
		delay -= delta
		if delay <= 0.0 and game.fleet_apron_route == null and game.pending_fleet_restore.is_empty():
			_schedule(game)
		return
	var car: Node3D = game.parked_cars[active]
	var route: Route = game.fleet_apron_route
	if not car.visible or game.vehicle_index == active or not route or not car.transform.is_equal_approx(route.sample(route.cursor)):
		stop(game)
		return
	if game.walker.visible and game.walker.position.distance_squared_to(car.position) < 16.0:
		return
	if _retry > 0.0:
		_blocked += delta
		_retry -= delta
		return
	_elapsed = minf(_elapsed + delta, .1)
	if _elapsed < Route.STEP:
		return
	_elapsed -= Route.STEP
	# On the way back use the curvature of the segment just traversed.
	var direction := -1 if route.retracing else 1
	var next := route.cursor + direction
	var leg := route.leg_at(maxi(route.cursor, next))
	if leg != _leg:
		_rig.plan_arc(route.legs[leg].y)
		var ready := _rig.steer(1.6 * Route.STEP)
		var sum := 0.0
		for i in _rig.wheels.size():
			if _rig.points[i].z < 0:
				sum += _rig.wheels[i].get_parent().rotation.y
		_driver.pose(game, sum * .5)
		if not ready:
			return
		_leg = leg
	var pose := route.sample(next)
	if next == route.count or next == 0:
		pose = _bay(game, returning if next == route.count else not returning)
	if not game._restore_fleet_parked([{"id": active, "key": route.key, "pose": pose}]):
		_retry = .25
		if _blocked >= 5.0 and not route.retracing:
			_blocked = 0.0
			if route.cursor == 0:
				stop(game)
			else:
				var origin := {"id": active, "key": route.key, "pose": _bay(game, not returning)}
				# Never reserve or teleport into the old space. Check every
				# intermediate placement again, including the final bay.
				if game._restore_fleet_parked([origin], false, true):
					route.retracing = true
		return
	_blocked = 0.0
	_rig.roll(direction * route.travel(leg))
	route.cursor = next
	if next == 0 or next == route.count:
		stop(game)

func _bay(game, home: bool) -> Transform3D:
	var pose: Transform3D = game.fleet_home_registry[active].pose
	if not home:
		pose.origin.x -= game.WESTERN_PITCH
	return pose
