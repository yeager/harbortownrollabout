extends RefCounted
## Foot contacts live in the current support frame, so a moving ferry deck
## carries planted feet without being mistaken for a walking displacement.
var held := [false, false]
var anchors := [Vector3.ZERO, Vector3.ZERO]
var yaw := PackedFloat32Array([0.0, 0.0])
var lift := PackedFloat32Array([0.0, 0.0])

func reset() -> void:
	held[0] = false
	held[1] = false
	yaw[0] = 0.0
	yaw[1] = 0.0

func solve(i: int, nominal: Vector3, motion: Vector3, cycle: float, stance: float,
		anticipation: float, settle: float) -> Vector3:
	var grounded := cycle < stance
	var planted := nominal
	var direction := anticipation
	lift[i] = 0.0
	if held[i]:
		# Undo this step's root rotation, then remove its displacement
		# expressed in the new walking frame. Keep the world sole stationary.
		var old: Vector3 = anchors[i].rotated(Vector3.UP, -motion.y) - Vector3(motion.x, 0, motion.z)
		var recovery := smoothstep(stance, stance + (1.0 - stance) * .55, cycle)
		recovery = maxf(recovery, settle)
		planted = old.lerp(nominal, recovery)
		direction = lerpf(yaw[i]-motion.y, anticipation, recovery)
		if settle > 0.0 and old.distance_squared_to(nominal) > .0001:
			lift[i] = .033 * sin(PI * settle)
		# A collision or sudden reversal can invalidate a proposed stance.
		# Release that contact rather than stretching the legs across the body.
		if absf(planted.x-nominal.x) > .24 or absf(planted.z) > .56 or absf(direction) > .72:
			planted = nominal
			direction = anticipation
	held[i] = grounded or (held[i] and cycle < stance+(1.0-stance)*.55)
	anchors[i] = planted
	yaw[i] = direction
	return planted
