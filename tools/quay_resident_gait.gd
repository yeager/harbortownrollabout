extends "res://characters/quay_cast_gait.gd"

func turnaround(seconds: float, speed: float, direction: int) -> Transform3D:
	if seconds >= 0 and seconds <= TURN_SECONDS:
		return Transform3D(Basis(Vector3.UP, pivot(seconds / TURN_SECONDS, direction)), Vector3.ZERO)
	var leaving := seconds > TURN_SECONDS
	var away := seconds - TURN_SECONDS if leaving else -seconds
	var duration := stride * .5 / speed
	var distance := stride * .25 + (away - duration) * speed
	if away >= duration:
		var travel := distance - stride * .25
		pose_at(JOIN_PHASE * stride + (travel if leaving else -travel))
	else:
		var t := away / duration
		distance = stride * .25 * t * t
		_half_step(t, distance, leaving)
	return Transform3D(Basis(Vector3.UP, direction * PI if leaving else 0.0), Vector3.BACK * distance)
