extends RefCounted
## Authored AX40 linkage solver. It has no frame callback or gameplay side effects.
## The imported mesh uses +Z nose, +Y up, with the articulation at its origin.

const STEERING_LIMIT := 45.0
const TIP_LIMIT := 69.0
const WHEEL_ROLES := ["wheel_0_L", "wheel_0_R", "wheel_1_L", "wheel_1_R", "wheel_2_L", "wheel_2_R"]
var model: Node3D
var roles: Dictionary = {}
var cylinders: Array[Dictionary] = []
var wheel_rest: Array[Transform3D] = []
var wheel_angles := PackedFloat64Array()
var front_rest := Transform3D.IDENTITY
var tip_rest := Transform3D.IDENTITY
var suspension_active := false
var tire_radius := 0.951
var steering_degrees := 0.0
var tip_degrees := 0.0


func bind(root: Node3D) -> void:
	assert(model == null, "Bind one solver per dumper")
	model = root
	for node in [root] + root.find_children("*", "Node3D", true, false):
		var extras: Dictionary = node.get_meta("extras", {})
		var role := String(extras.get("rig_role", ""))
		if role.is_empty(): continue
		assert(not roles.has(role), "Duplicate AX40 rig role: " + role)
		roles[role] = node
	assert(roles.has("front") and roles.has("tip"))
	front_rest = roles.front.transform
	tip_rest = roles.tip.transform
	for kind in ["hoist", "steering"]:
		for side in [-1, 1]:
			var role := "%s_%d" % [kind, side]
			for required in [role, role + "_slider", role + "_end", "%s_target_%d" % [kind, side]]:
				assert(roles.has(required), "Missing AX40 rig role: " + required)
			var ram: Node3D = roles[role]
			var extras: Dictionary = ram.get_meta("extras")
			cylinders.append({"role": role, "ram": ram, "basis": ram.basis,
				"slider": roles[role + "_slider"], "end": roles[role + "_end"],
				"target": roles["%s_target_%d" % [kind, side]],
				"barrel": float(extras.barrel_length),
				"rest_stroke": float(extras.rest_stroke),
				"barrel_body_length": float(extras.barrel_body_length),
				"eye_offset": float(extras.eye_offset), "rod_rest_length": float(extras.rod_rest_length),
				"max_stroke": float(extras.max_stroke)})
	for role in WHEEL_ROLES:
		assert(roles.has(role), "Missing AX40 wheel: " + role)
		wheel_rest.append(roles[role].transform)
	wheel_angles.resize(6)
	pose(0.0, 0.0)


func pose(steering: float, tipping: float) -> void:
	## With +Z nose and +X physical left, positive steering turns LEFT.
	assert(is_finite(steering) and is_finite(tipping))
	steering_degrees = clampf(steering, -STEERING_LIMIT, STEERING_LIMIT)
	tip_degrees = clampf(tipping, 0.0, TIP_LIMIT)
	var front: Node3D = roles.front
	var tip: Node3D = roles.tip
	front.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(steering_degrees)) * front_rest.basis, front_rest.origin)
	tip.transform = tip_rest * Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(tip_degrees)), Vector3.ZERO)
	for item in cylinders:
		var ram: Node3D = item.ram
		var parent_pose := relative_transform(ram.get_parent(), model)
		var target := parent_pose.affine_inverse() * relative_transform(item.target, model).origin
		var delta := target - ram.position
		var length := delta.length()
		var stroke: float = length - item.barrel
		assert(stroke > 0.01 and stroke < item.max_stroke, "AX40 single-stage cylinder outside its stroke: " + item.role)
		var rest: Basis = item.basis
		ram.basis = Basis(Quaternion(rest.y.normalized(), delta.normalized())) * rest
		var slider: Node3D = item.slider
		slider.scale = Vector3(1.0, (stroke - item.eye_offset) / item.rod_rest_length, 1.0)
		var end: Node3D = item.end
		end.position = Vector3(0.0, length, 0.0)


func roll_wheels(distances: PackedFloat64Array) -> void:
	## Supply actual signed paths in WHEEL_ROLES order, including inner/outer turns.
	assert(distances.size() == 6)
	for index in 6:
		assert(is_finite(distances[index]))
		wheel_angles[index] = wrapf(wheel_angles[index] + distances[index] / tire_radius, -PI, PI)
		var wheel: Node3D = roles[WHEEL_ROLES[index]]
		wheel.transform = wheel_rest[index] * Transform3D(Basis(Vector3.RIGHT, wheel_angles[index]), Vector3.ZERO)


static func relative_transform(node: Node3D, ancestor: Node3D) -> Transform3D:
	## Also valid before SceneTree attachment: avoids stale global transforms.
	var result := Transform3D.IDENTITY
	var cursor := node
	while cursor != ancestor:
		assert(cursor != null, "AX40 anchor must be inside its assembly")
		result = cursor.transform * result
		cursor = cursor.get_parent() as Node3D
	return result


func fit_road(road: Node3D) -> void:
	var offsets: Array[float] = []
	var actor := model.get_parent_node_3d()
	var flat := -actor.global_basis.z
	suspension_active = false
	model.global_transform = road_frame(road, actor.global_position, flat, roles.front.transform, offsets)
	for i in WHEEL_ROLES.size():
		var wheel: Node3D = roles[WHEEL_ROLES[i]]
		var mount := wheel.get_parent_node_3d()
		if absf(offsets[i]) > .0001: suspension_active = true
		wheel.position = wheel_rest[i].origin + mount.global_basis.inverse() * Vector3.UP * offsets[i]


# Shared by the visual rig and collision prediction. No scene mutations.
func road_frame(road: Node3D, origin: Vector3, flat: Vector3, joint: Transform3D, offsets: Array[float]) -> Transform3D:
	var pitch := 0.0
	var bridge_grade := false
	var lift := 0.0
	var front_axle: Vector3 = joint * ((wheel_rest[0].origin + wheel_rest[1].origin) * .5)
	var rear_z := (wheel_rest[2].origin.z + wheel_rest[4].origin.z) * .5
	var span := front_axle.z - rear_z
	for iteration in 4:
		var front := origin + flat * front_axle.z * cos(pitch) + Vector3.UP.cross(flat) * front_axle.x
		var rear := origin + flat * rear_z * cos(pitch)
		var a: float = road._surface_height(front.x, front.z)
		var b: float = road._surface_height(rear.x, rear.z)
		lift = lerpf(b, a, -rear_z / span) - origin.y
		pitch = atan2(a - b, span * cos(pitch))
		if absf(pitch) < .00001: break
		if iteration == 3 and absf(flat.z) > .001:
			bridge_grade = road._bridge_rise(front.x, front.z) > 0.0 or road._bridge_rise(rear.x, rear.z) > 0.0
	var frame := Transform3D(Basis(Vector3.UP.cross(flat), Vector3.UP, flat) * Basis(Vector3.RIGHT, -pitch), origin + Vector3.UP * lift)
	# Tilt across the grade when the rear frame is oblique to the ramp.
	# Rotate around local Z so the pitch solver keeps its longitudinal axis.
	# The high bridge rises along world X. Use the same axle-averaged
	# grade for roll as for pitch, even when the hinge passes the crest.
	if bridge_grade and absf(flat.x) > .1:
		frame.basis *= Basis(Vector3.BACK, atan(sin(pitch) * flat.z / flat.x))
	for i in WHEEL_ROLES.size():
		var mount := frame * joint if i < 2 else frame
		var hub := mount * wheel_rest[i].origin
		var ground: float = road._surface_height(hub.x, hub.z)
		# Contact moves away from the hub vertical on the curved bridge ramps.
		var support := ground + tire_radius
		if bridge_grade or road._bridge_rise(hub.x, hub.z) > 0.0:
			for sample in range(-5, 6):
				if sample == 0: continue
				var dx := sample * .12
				var road_y: float = road._surface_height(hub.x + dx, hub.z)
				support = maxf(support, road_y + sqrt(tire_radius*tire_radius - dx*dx))
		# A kerb can run along either map axis. Probe the rolling direction
		# independently for the articulated front and rear wheel pairs.
		var rolling := mount.basis.z.slide(Vector3.UP).normalized()
		for sign_value in [-1.0, 1.0]:
			var ray: Vector3 = rolling * sign_value
			var previous := ground
			for sample in range(1, 5):
				var distance := sample * .15
				var point := hub + ray * distance
				var level: float = road._surface_height(point.x, point.z)
				if level > previous + .06:
					# Locate the near lip instead of snapping to the sample grid.
					var low := distance - .15
					var high := distance
					for iteration in 4:
						var mid := (low + high) * .5
						var probe := hub + ray * mid
						if road._surface_height(probe.x, probe.z) >= level - .001:
							high = mid
						else:
							low = mid
					distance = high
				support = maxf(support, level + sqrt(tire_radius*tire_radius - distance*distance))
				previous = level
		offsets.append(support - hub.y)
	# Share the travel between chassis and suspension at a change of grade.
	var shift: float = (offsets.min() + offsets.max()) * .5
	frame.origin.y += shift
	for i in offsets.size():
		offsets[i] = clampf(offsets[i] - shift, -.36, .36)
	return frame

# Cache component bounds in the hinge frame. Never pose the visible bed to
# predict clearance. The same swept space covers the return stroke.
var bed_parts: Array[AABB] = []

func bed_clear(obstacles: Array[AABB], start_angle: float, end_angle: float) -> bool:
	var tip: Node3D = roles.tip
	if bed_parts.is_empty():
		for part: MeshInstance3D in tip.find_children("*", "MeshInstance3D", true, false):
			if part.has_meta("payload"): continue
			bed_parts.append(relative_transform(part, tip) * part.get_aabb())
	assert(not bed_parts.is_empty())
	var pivot := tip.get_parent_node_3d().global_transform * tip_rest
	var steps := maxi(1, ceili(absf(end_angle - start_angle) / 2.0))
	var step := deg_to_rad(end_angle - start_angle) / steps
	var initial := deg_to_rad(start_angle)
	for part in bed_parts:
		var radius := Vector2(maxf(absf(part.position.y), absf(part.end.y)),
			maxf(absf(part.position.z), absf(part.end.z))).length()
		# A rotating point stays within this distance of its endpoint chord.
		var margin := radius * (1.0 - cos(step * .5)) + .005
		var previous := pivot * Transform3D(Basis(Vector3.RIGHT, -initial), Vector3.ZERO)
		for index in steps:
			var next := pivot * Transform3D(Basis(Vector3.RIGHT, -initial - step * (index + 1)), Vector3.ZERO)
			var bounds := (previous * part).merge(next * part).grow(margin)
			var middle := pivot * Transform3D(Basis(Vector3.RIGHT, -initial - step * (index + .5)), Vector3.ZERO)
			var padded := part.grow(radius * absf(step) * .5 + .005)
			for obstacle in obstacles:
				if bounds.intersects(obstacle) and padded.intersects(middle.affine_inverse() * obstacle):
					return false
			previous = next
	return true
