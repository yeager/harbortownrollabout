extends RefCounted

const LIFETIME := 8.0
const INTERVAL := .70
const PROPAGATION := 2.8
const WAKE_SLOPE := .355
const WAKE_SPREAD := .56
const LAUNCH_EDGE_BLEND := 4.5
const FERRY_EDGE_BLEND := 8.0
const STERN_BLEND := 1.2

var packets := PackedVector4Array()
var courses := PackedVector2Array()
var launch_cooldown := 0.0
var ferry_cooldown := 0.0

func update(delta: float, launch: Vector2, launch_strength: float, ferry: Vector2, ferry_strength: float,
		launch_course := Vector2.ZERO, ferry_course := Vector2.ZERO) -> void:
	courses.resize(packets.size())
	for index in range(packets.size() - 1, -1, -1):
		var packet := packets[index]
		packet.z += delta
		if packet.z >= LIFETIME:
			packets.remove_at(index)
			courses.remove_at(index)
		else:
			packets[index] = packet
	if delta <= 0.0:
		return
	launch_cooldown = maxf(0.0, launch_cooldown - delta)
	ferry_cooldown = maxf(0.0, ferry_cooldown - delta)
	# Signed strength identifies the source so a moving hull ignores its own wake.
	if launch_strength > .01 and launch_cooldown == 0.0:
		packets.append(Vector4(launch.x, launch.y, 0.0, -launch_strength))
		courses.append(launch_course.normalized())
		launch_cooldown = INTERVAL
	if ferry_strength > .01 and ferry_cooldown == 0.0:
		packets.append(Vector4(ferry.x, ferry.y, 0.0, ferry_strength))
		courses.append(ferry_course.normalized())
		ferry_cooldown = INTERVAL

func surface(point: Vector3, ignore_source := 0) -> Vector3:
	var result := Vector3.ZERO
	for index in packets.size():
		var packet := packets[index]
		if signf(packet.w) == float(ignore_source):
			continue
		var offset := Vector2(point.x - packet.x, point.z - packet.y)
		var distance := offset.length()
		var wave := distance - packet.z * PROPAGATION
		if absf(wave) >= 3.0:
			continue
		# Sample the swell that reaches nearby floating objects.
		var envelope := 1.0 - absf(wave) / 3.0
		var amplitude := absf(packet.w) * (1.0 - packet.z / LIFETIME)
		var crest := sin(wave * 2.8)
		var strength := amplitude * envelope * envelope
		var envelope_slope := -2.0 * signf(wave) * envelope / 3.0
		var radial_slope := cos(wave * 2.8) * strength * 2.8 + crest * amplitude * envelope_slope
		var gradient := offset / maxf(distance, .001) * radial_slope
		var height := crest * strength
		var course := courses[index] if index < courses.size() else Vector2.ZERO
		if not course.is_zero_approx():
			var aft := -course.dot(offset)
			var sideways := Vector2(-course.y, course.x)
			var across := sideways.dot(offset)
			var edge := WAKE_SLOPE * aft + WAKE_SPREAD * packet.z - absf(across)
			var edge_blend := FERRY_EDGE_BLEND if packet.w > 0.0 else LAUNCH_EDGE_BLEND
			if aft <= 0.0 or edge <= -edge_blend:
				continue
			# Fade in downstream of the stern and across the spreading wake edge.
			var stern_progress := clampf(aft / STERN_BLEND, 0.0, 1.0)
			var edge_progress := clampf(1.0 + edge / edge_blend, 0.0, 1.0)
			var stern_weight := smoothstep(0.0, 1.0, stern_progress)
			var edge_weight := smoothstep(0.0, 1.0, edge_progress)
			var stern_slope := 6.0 * stern_progress * (1.0 - stern_progress) / STERN_BLEND
			var edge_slope := 6.0 * edge_progress * (1.0 - edge_progress) / edge_blend
			var edge_gradient := -WAKE_SLOPE * course - sideways * signf(across)
			gradient = gradient * stern_weight * edge_weight + height * (
				edge_gradient * edge_slope * stern_weight - course * stern_slope * edge_weight)
			height *= stern_weight * edge_weight
		result += Vector3(gradient.x, height, gradient.y)
	return result

func clear() -> void:
	packets.clear()
	courses.clear()
	launch_cooldown = 0.0
	ferry_cooldown = 0.0
