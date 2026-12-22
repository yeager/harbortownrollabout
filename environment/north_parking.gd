extends RefCounted
## The two wings share the elevation of the container driveway, service lay-by
## and rear truck approach. See tools/north_parking.bob for the cut-outs.
const CENTER := Vector2(-207, 52)
const TOP := -.018
const CHANNEL_X := -216.05
const HALF_WIDTH := 2.05
const CROSSFALL := .01
const FRONT := 46.2
const BACK := 58.0

static func height(x: float) -> float:
	return TOP - maxf(0.0, HALF_WIDTH - absf(x - CHANNEL_X)) * CROSSFALL

static func build(city: Node3D) -> void:
	var apron := MeshInstance3D.new()
	apron.name = "Neighbourhood parking"
	apron.position = Vector3(CENTER.x, 0, CENTER.y)
	apron.mesh = preload("res://environment/north_parking.obj")
	# Flat road puddles cannot span this slope or its driveway cut-out.
	apron.set_surface_override_material(0, city.road_finish)
	apron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city.add_child(apron)
	# Index only the level pads. Leave the existing lay-by, driveway and
	# truck approach uncovered, and sample the sloping band analytically.
	for pad: Rect2 in [
		Rect2(-221.25, FRONT, .75, 46.5 - FRONT),
		Rect2(-222.5, 53.5, 2, BACK - 53.5),
		Rect2(-220.5, FRONT, CHANNEL_X - HALF_WIDTH + 220.5, BACK - FRONT),
		Rect2(CHANNEL_X + HALF_WIDTH, FRONT, -211 - CHANNEL_X - HALF_WIDTH, BACK - FRONT),
		Rect2(-203, FRONT, 11.5, 55 - FRONT),
	]:
		city.driving_surfaces.append(AABB(Vector3(pad.position.x, -.2, pad.position.y),
			Vector3(pad.size.x, TOP + .2, pad.size.y)))

static func stripe(at: Vector3) -> Transform3D:
	# Both long edges sit on the same planar face as their centre.
	var angle := atan2(height(at.x + .05) - height(at.x - .05), .1)
	var axes := Basis(Vector3.BACK, angle).scaled_local(Vector3(.10, .009, 7.8))
	return Transform3D(axes, Vector3(at.x, height(at.x) + .005, at.z))

# Only the exposed parts of the old -100 mm parking slab changed. Its wide
# base also ran under the avenue, sidewalk, driveway, lay-by and truck bay.
static func on_old_slab(point: Vector3) -> bool:
	if not is_equal_approx(point.y, -.1) or point.z <= FRONT or point.z > BACK:
		return false
	if point.x >= -222.5 and point.x < -211.0:
		if point.z <= 46.5 and point.x <= -221.25:
			return false
		return point.x > -220.5 or point.z < 46.5 or point.z > 53.5
	return point.x > -203.0 and point.x <= -191.5 and point.z < 55.0
