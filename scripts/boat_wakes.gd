extends RefCounted

const LIFETIME := 8.0
const INTERVAL := .70
const PROPAGATION := 2.8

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
		courses.append(launch_course)
		launch_cooldown = INTERVAL
	if ferry_strength > .01 and ferry_cooldown == 0.0:
		packets.append(Vector4(ferry.x, ferry.y, 0.0, ferry_strength))
		courses.append(ferry_course)
		ferry_cooldown = INTERVAL

# Bound the whole packet set once per update. A V-shaped wake reaches at
# most one span aft and five band widths beyond its outer crest. The two
# projection axes are perpendicular, with the same length as the course.
func surface_bounds() -> Rect2:
	var bounds := Rect2()
	for i in packets.size():
		var packet := packets[i]
		var age := packet.z
		var center := Vector2(packet.x, packet.y)
		var extent: Vector2
		var course := courses[i] if i < courses.size() else Vector2.ZERO
		if course.is_zero_approx():
			extent = Vector2.ONE * (age * PROPAGATION + 3.0)
		else:
			# Invert the shader's dot products, including non-unit courses.
			# The packet covers [0, span] aft and at most ±across sideways.
			var span := 2.0 + age * 2.7
			var across := .355 * span + age * 1.2 + 5.0 * (.20 + age * .065)
			var axis := course / course.length_squared()
			center -= axis * (span * .5)
			extent = axis.abs() * (span * .5) + Vector2(absf(axis.y), absf(axis.x)) * across
		extent += Vector2.ONE * .01
		var area := Rect2(center - extent, extent * 2.0)
		bounds = area if i == 0 else bounds.merge(area)
	return bounds

func bounded_surface(point: Vector3, bounds: Rect2, ignore_source := 0) -> Vector3:
	if not bounds.has_point(Vector2(point.x, point.z)):
		return Vector3.ZERO
	return surface(point, ignore_source)

func surface(point: Vector3, ignore_source := 0) -> Vector3:
	var result := Vector3.ZERO
	for index in packets.size():
		var packet := packets[index]
		if signf(packet.w) == float(ignore_source):
			continue
		var offset := Vector2(point.x - packet.x, point.z - packet.y)
		var course := courses[index] if index < courses.size() else Vector2.ZERO
		if not course.is_zero_approx():
			result += _diverging_surface(packet, offset, course)
			continue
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
		result += Vector3(gradient.x, crest * strength, gradient.y)
	return result


func _diverging_surface(packet: Vector4, offset: Vector2, course: Vector2) -> Vector3:
	# Match the two crest positions and longitudinal fade in the water shader.
	var age := packet.z
	var aft := -offset.dot(course)
	var span := 2.0 + age * 2.7
	if aft <= 0.0 or aft >= span:
		return Vector3.ZERO
	var side := Vector2(-course.y, course.x)
	var across := offset.dot(side)
	var width := .20 + age * .065
	var band := (absf(across) - (.355 * aft + age * 1.2)) / width
	if absf(band) > 5.0:
		return Vector3.ZERO
	var entry := clampf(aft / .9, 0.0, 1.0)
	var exit := clampf((aft - .43 * span) / (.57 * span), 0.0, 1.0)
	var fade_in := smoothstep(0.0, 1.0, entry)
	var fade_out := 1.0 - smoothstep(0.0, 1.0, exit)
	var fade_slope := 6.0 * entry * (1.0 - entry) / .9 * fade_out \
		- fade_in * 6.0 * exit * (1.0 - exit) / (.57 * span)
	var amplitude := absf(packet.w) * (1.0 - age / LIFETIME)
	# A broad trough follows the narrow visible crest.
	var crest := exp(-band * band)
	var trough := .28 * exp(-band * band * .25)
	var wave := crest - trough
	var wave_slope := band * (-2.0 * crest + .5 * trough)
	var band_gradient := (side * signf(across) + course * .355) / width
	var gradient := amplitude * (wave_slope * fade_in * fade_out * band_gradient - wave * fade_slope * course)
	return Vector3(gradient.x, amplitude * wave * fade_in * fade_out, gradient.y)

func clear() -> void:
	packets.clear()
	courses.clear()
	launch_cooldown = 0.0
	ferry_cooldown = 0.0
