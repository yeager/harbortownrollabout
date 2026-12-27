extends RefCounted
## A surveyed bay change on the western apron. The cursor identifies the last
## accepted pose. A rejected candidate must leave the cursor untouched.

const STEP := .05
const LOCK := .46

var key: String
var returning: bool
var retracing := false
var cursor := 0
var count := 0
var legs: Array[Vector2] = []
var ends := PackedInt32Array()
var _starts: Array[Vector3] = []
var _angles := PackedFloat64Array()
var _rear: float

func _init(vehicle_key: String, home: Vector3, pitch: float, rear: float, wheelbase: float, passes: int, inbound: bool) -> void:
	key = vehicle_key
	returning = inbound
	_rear = rear
	var radius := wheelbase / tan(LOCK)
	var angle := acos(1.0 - pitch / (2 * passes * radius))
	var reach := radius * sin(angle)
	var curve := (1.0 if inbound else -1.0) / radius
	var distance := radius * angle
	legs.append(Vector2(-reach - .3, 0))
	for i in passes:
		legs.append(Vector2(distance, curve))
		legs.append(Vector2(distance, -curve))
		distance = -distance
	legs.append(Vector2((reach if passes % 2 == 0 else -reach) + .3, 0))
	var axle := home - Vector3.BACK * rear
	if inbound:
		axle.x -= pitch
	var yaw := 0.0
	for leg in legs:
		_starts.append(axle)
		_angles.append(yaw)
		count += ceili(absf(leg.x) / STEP)
		ends.append(count)
		axle = _advance(axle, yaw, leg.y, leg.x)
		yaw += leg.y * leg.x

func _advance(axle: Vector3, yaw: float, curve: float, distance: float) -> Vector3:
	if curve == 0.0:
		return axle + Vector3.BACK * distance
	var next := yaw + distance * curve
	return axle + Vector3(cos(yaw) - cos(next), 0, sin(next) - sin(yaw)) / curve

func leg_at(step: int) -> int:
	return ends.bsearch(step)

func travel(index: int) -> float:
	var start := 0 if index == 0 else ends[index - 1]
	return legs[index].x / (ends[index] - start)

func sample(step: int) -> Transform3D:
	var i := leg_at(step)
	var start := 0 if i == 0 else ends[i - 1]
	var distance := travel(i) * (step - start)
	var yaw := _angles[i]
	var axle := _advance(_starts[i], yaw, legs[i].y, distance)
	var basis := Basis(Vector3.UP, PI + yaw + distance * legs[i].y)
	return Transform3D(basis, axle - basis.z * _rear)

func snapshot() -> Dictionary:
	return {"key": key, "returning": returning, "step": cursor, "retracing": retracing}

func recover(saved: Variant, actual: Transform3D) -> bool:
	if not saved is Dictionary or not saved.get("key") is String or saved.key != key:
		return false
	if not saved.get("returning") is bool or saved.returning != returning or not saved.get("step") is int:
		return false
	if not saved.get("retracing", false) is bool:
		return false
	if saved.step <= 0 or saved.step >= count or not actual.is_finite():
		return false
	var expected := sample(saved.step)
	if actual.origin.distance_to(expected.origin) > .001 or not actual.basis.is_equal_approx(expected.basis):
		return false
	retracing = saved.get("retracing", false)
	cursor = saved.step
	return true
