extends Node2D
## Planar articulated steering for the two equal-length sections of the rescue carrier.
const ARM := 1.84
const LIMIT := PI*.1
var vehicle
var speed := 0.0
var bend := 0.0
var heading := 0.0
var driving := false
var footprint := PhysicsShapeQueryParameters2D.new()
var motor := AudioStreamPlayer.new()

func _ready() -> void:
	vehicle = get_parent()
	var road := StaticBody2D.new()
	road.collision_layer = 4
	road.collision_mask = 0
	var edges := CollisionShape2D.new()
	edges.shape = preload("res://environment/sickla_road.tres")
	road.add_child(edges)
	add_child(road)
	var hull := RectangleShape2D.new()
	hull.size = Vector2(2.24,3.24)
	footprint.shape = hull
	footprint.collision_mask = 4
	motor.stream = preload("res://audio/tractor_diesel.wav")
	motor.bus = &"Engines"
	add_child(motor)

func reset() -> void:
	park()
	heading = atan2(56.77,38.56)
	bend = 0
	vehicle.rotation.y = heading
	vehicle.position = Vector3(-.90,.006,-9.22)
	vehicle._steer(0)
	vehicle.articulate()

func park() -> void:
	speed = 0
	driving = false
	motor.stop()
	if vehicle.turn: vehicle.turn.kill()

func _clear(pin: Vector3, yaw: float, half: float) -> bool:
	var space := get_world_2d().direct_space_state
	for side: int in [-1,1]:
		var angle: float = yaw+side*half
		var point := Vector2(pin.x,pin.z)+Vector2(sin(angle),cos(angle))*side*ARM
		footprint.transform = Transform2D(-angle,point)
		if not space.intersect_shape(footprint,1).is_empty(): return false
	return true

func drive(throttle: float, steer: float, delta: float) -> bool:
	if not driving:
		if throttle == 0 and steer == 0: return false
		vehicle.turn.kill()
		bend = vehicle.get_node("PassengerCabinPivot").rotation.y
		heading = vehicle.rotation.y + bend*.5
		driving = true
	if throttle == 0 and speed == 0 and steer*LIMIT == bend: return false
	var braking := throttle*speed < 0 or throttle == 0
	speed = move_toward(speed, throttle*(5.2 if throttle>0 else 2.4),delta*(6.5 if braking else 2.6))
	var next := move_toward(bend,steer*LIMIT,delta*.68)
	var step := speed*delta
	var yaw := -step*sin(next*.5)/ARM
	var pin: Vector3 = vehicle.position + Vector3.FORWARD.rotated(Vector3.UP,heading+yaw*.5)*step
	if not _clear(pin,heading+yaw,next*.5):
		# Retry at the previous bend only when that gives a different footprint.
		var retry := next != bend
		if retry:
			next = bend
			yaw = -step*sin(bend*.5)/ARM
			pin = vehicle.position + Vector3.FORWARD.rotated(Vector3.UP,heading+yaw*.5)*step
		if not retry or not _clear(pin,heading+yaw,bend*.5):
			speed = 0
			motor.stop()
			return false
	var half_change := (next-bend)*.5
	heading += yaw
	bend = next
	vehicle.position = pin
	vehicle.rotation.y = heading-bend*.5
	vehicle._steer(bend)
	var travel := step*cos(bend*.5)
	vehicle.get_node("Tractor/Belts").advance(travel,yaw-half_change)
	vehicle.get_node("PassengerCabinPivot/Belts").advance(travel,yaw+half_change)
	if speed == 0:
		motor.stop()
	else:
		motor.pitch_scale = .73+.115*absf(speed)
		motor.volume_db = -18+absf(speed)
		if not motor.playing: motor.play()
	return true
