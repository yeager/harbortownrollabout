extends RefCounted
## Low-speed rigid cars. Curvature and signed travel refer to the rear axle centre.

var wheels: Array[Node3D] = []
var points: Array[Vector3] = []
var rear := 0.0
var wheelbase := 0.0
var _angles := PackedFloat64Array()
var _rates := PackedFloat64Array()

func _init(car: Node3D, pivots: Array) -> void:
	var front := 0.0
	for pivot: Node3D in pivots:
		wheels.append(pivot)
		var point := car.to_local(pivot.global_position)
		points.append(point)
		rear = maxf(rear, point.z)
		front = minf(front, point.z)
	wheelbase = rear - front
	_angles.resize(wheels.size())
	_rates.resize(wheels.size())

func plan_arc(curvature: float) -> void:
	for i in wheels.size():
		# A positive yaw turns toward local -X. The inner tyre follows a shorter arc.
		var tangent := Vector2(1.0 + points[i].x * curvature, (rear - points[i].z) * curvature)
		_angles[i] = tangent.angle()
		var wheel := wheels[i]
		var sign_x := signf(wheel.global_basis.x.dot(wheel.get_parent().global_basis.x))
		_rates[i] = -sign_x * tangent.length() / float(wheel.get_meta("radius"))

func steer(max_change: float) -> bool:
	var ready := true
	for i in wheels.size():
		if points[i].z >= 0.0:
			continue
		var joint := wheels[i].get_parent() as Node3D
		joint.rotation.y = move_toward(joint.rotation.y, _angles[i], max_change)
		if not is_equal_approx(joint.rotation.y, _angles[i]):
			ready = false
	return ready

## Only advance after collision checks accept the chassis move.
func roll(travel: float) -> void:
	for i in wheels.size():
		wheels[i].rotate_x(_rates[i] * travel)
