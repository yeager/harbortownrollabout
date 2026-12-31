extends RefCounted
## Bind the articulated local tanker without replacing the native cab or mission.

const SEAT_SHIFT := Vector3(0, .84, -.74)
const AXLES := [-3.45, .91, 2.31, 3.70]
const RADIUS := .536
const KEY := "tridem"

static func valid(body: Node3D) -> bool:
	var lamps := body.find_child("Tanker optics", true, false) as MeshInstance3D
	var hose := body.find_child("Suction hose drop", true, false) as Node3D
	var tank := body.find_child("Tridem tanker", true, false) as MeshInstance3D
	if not tank or not tank.mesh or not hose or not hose.get_node_or_null("Suction coupling") is Node3D:
		return false
	if not lamps or not lamps.mesh or not lamps.mesh.get_surface_count():
		return false
	for side in [-1, 1]:
		for axle in AXLES.size():
			var joint := body.find_child("Knuckle %d %d" % [axle, side], true, false) as Node3D
			if not joint or joint.get_child_count() != 1 or not joint.get_child(0) is Node3D:
				return false
			var rolling := joint.get_child(0).get_node_or_null("Rolling wheel %d %d" % [axle, side])
			if not rolling or not rolling.find_child("Tire*", true, false) is MeshInstance3D:
				return false
			if absf(joint.position.z - AXLES[axle]) > .001 or absf(joint.position.y - RADIUS) > .001:
				return false
	return true

static func optics(body: Node3D) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://scripts/tridem_lamps.gdshader")
	material.set_shader_parameter("lamps", Vector4.ZERO)
	material.set_shader_parameter("front_beam", 0.0)
	var lamps := body.find_child("Tanker optics", true, false) as MeshInstance3D
	lamps.set_surface_override_material(0, material)
	return material

static func fit(game, local, body: Node3D) -> void:
	var model: Node3D = game.vehicle_model
	var actor: Node3D = game.ambulance
	var wheel: Node3D = game.cabin_wheel
	var column := model.find_child("Steering column", true, false) as Node3D
	if not valid(body) or not wheel or not column:
		body.free()
		return
	for part: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		if part == wheel or wheel.is_ancestor_of(part) or part == column or column.is_ancestor_of(part):
			continue
		local.stock.append({"piece":part, "layers":part.layers, "shadow":part.cast_shadow,
				"notify":part.is_transform_notification_enabled()})
	for control: Node3D in [wheel, column]:
		var shift := control.get_parent_node_3d().global_basis.inverse() * actor.global_basis * SEAT_SHIFT
		local.controls.append({"node":control, "rest":control.position, "offset":shift})
	for beam in game.headlights + game.player_high_beams.get_children():
		if beam is SpotLight3D:
			var side := signf(actor.to_local(beam.global_position).x)
			var lens := actor.to_global(Vector3(side * .912, 1.045, -5.145))
			var target: Vector3 = beam.get_parent_node_3d().to_local(lens)
			local.controls.append({"node":beam, "rest":beam.position, "offset":target - beam.position})
	body.name = "Local coachwork"
	body.set_meta("body_key", KEY)
	body.transform = model.global_transform.affine_inverse() * actor.global_transform
	body.hide()
	model.add_child(body)
	local.shell = body
	local.finish = optics(body)
	local.seat_adjustment = SEAT_SHIFT.y
	local.seat_back = SEAT_SHIFT.z
	local.last_front_beam = -1.0
	local.last_lamps = Vector4(-1,-1,-1,-1)
	game.vacuum_hose = body.find_child("Suction hose drop", true, false)
	game.player_wheels.clear()
	game.front_knuckles.clear()
	game.rear_tire_contacts.clear()
	for side in [-1, 1]:
		for axle in AXLES.size():
			var joint := body.find_child("Knuckle %d %d" % [axle, side], true, false) as Node3D
			var pivot := joint.get_child(0) as Node3D
			pivot.set_meta("radius", RADIUS)
			game.player_wheels.append(pivot)
			if axle == 0:
				game.front_knuckles.append(joint)
			else:
				var hub := actor.to_local(joint.global_position)
				game.rear_tire_contacts.append(Vector3(hub.x, 0, hub.z))
				if axle == 3:
					local.tag_axle.append(joint)
	model.set_meta("bridge_axles", Vector2(AXLES.front(), AXLES.back()))
	game.player_half_size = game._vehicle_half_size(actor, body)
	game.wash_hall.fit_vehicle(game._model_bounds(actor, body))
	local.update(game)

static func park(game, parked: Node3D, body: Node3D) -> bool:
	if not valid(body):
		body.free()
		return false
	var exterior := Node3D.new()
	exterior.name = "Parked exterior"
	exterior.set_meta("body_key", KEY)
	body.name = "Local coachwork"
	body.transform = Transform3D.IDENTITY
	body.show()
	exterior.add_child(body)
	optics(body)
	parked.get_child(0).hide()
	parked.add_child(exterior)
	game._move_parked_render_state(exterior, null, parked)
	var bounds: AABB = game._model_bounds(parked, body)
	game._set_parked_footprint(game.VACUUM_TRUCK, bounds)
	game.parked_sizes[game.VACUUM_TRUCK] = Vector2(maxf(-bounds.position.x, bounds.end.x), maxf(-bounds.position.z, bounds.end.z))
	return true
