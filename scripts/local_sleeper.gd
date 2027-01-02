extends RefCounted
## Replace the cab only. The tractor and trailer retain their independent axles.

const KEY := "sleeper"


static func _keep(part: GeometryInstance3D, hitch: Node3D) -> bool:
	if hitch.is_ancestor_of(part) or part.find_parent("Rolling wheel*"):
		return true
	for prefix in ["Fifth wheel", "Trailer service", "Tractor ladder frame",
			"Peterbild axle", "Peterbild air springs", "Peterbild suspension",
			"Peterbild seat", "Peterbild footwell", "Peterbild steering", "Steering wheel"]:
		if part.name.begins_with(prefix):
			return true
	return false


static func _mount(host: Node3D, body: Node3D, fleet = null) -> ShaderMaterial:
	var hitch := host.find_child("Trailer articulation", true, false) as Node3D
	var panel := body.find_child("Sleeper tractor", true, false) as MeshInstance3D
	if not hitch or not panel or not panel.mesh or panel.mesh.get_surface_count() != 3:
		return null
	var paint := panel.mesh.surface_get_material(0) as StandardMaterial3D
	if not paint or not paint.albedo_texture:
		return null
	var coating := ShaderMaterial.new()
	coating.shader = preload("res://scripts/sleeper_finish.gdshader")
	coating.set_shader_parameter("paint", paint.albedo_texture)
	coating.set_shader_parameter("surface", paint.roughness_texture)
	coating.set_shader_parameter("detail", paint.normal_texture)
	coating.set_shader_parameter("front_beam", 0.0)
	coating.set_shader_parameter("lamps", Vector4.ZERO)
	panel.set_surface_override_material(0, coating)
	# Exiting duplicates the mesh. Keep parked pointers independent at zero.
	var dials := ShaderMaterial.new()
	dials.shader = preload("res://scripts/sleeper_dials.gdshader")
	dials.set_shader_parameter("scales", preload("res://art/sleeper_scales.svg"))
	dials.set_shader_parameter("dial_turn", Vector2.ZERO)
	panel.set_surface_override_material(2, dials)
	if fleet:
		fleet.sleeper_dials = dials
	for pod: MeshInstance3D in hitch.find_children("Trailer tail lamps*", "MeshInstance3D", true, false):
		var lens := ShaderMaterial.new()
		lens.shader = preload("res://scripts/sleeper_tail.gdshader")
		lens.set_shader_parameter("side", -signf(pod.position.x))
		lens.set_shader_parameter("lamps", Vector4.ZERO)
		pod.set_surface_override_material(0, lens)
		if fleet:
			fleet.lens_finishes.append(lens)
	var beacon := host.find_child("Amber warning beacon*", true, false) as Node3D
	if beacon:
		beacon.position = Vector3(.58, 4.07, -.85)
	for part: GeometryInstance3D in host.find_children("*", "GeometryInstance3D", true, false):
		if (beacon and beacon.is_ancestor_of(part)) or _keep(part, hitch):
			continue
		part.hide()
		if fleet:
			fleet._retire_geometry(part)
	return coating


static func update_dials(game, fleet) -> void:
	# Engine load on the left, measured road speed up to 120 km/h on the right.
	var kmh := absf(game._current_measured_speed(game.ambulance)) * 3.6
	var reading := Vector2(clampf(game.road_engine_load, 0., 1.), minf(kmh / 120., 1.))
	if reading != fleet.sleeper_input:
		fleet.sleeper_input = reading
		fleet.sleeper_dials.set_shader_parameter("dial_turn", reading * deg_to_rad(248.))


static func fit(game, fleet, body: Node3D) -> void:
	var coating := _mount(game.vehicle_model, body, fleet)
	if not coating:
		body.free()
		return
	fleet.shell = body
	fleet.finish = coating
	fleet.seat_adjustment = 0.0
	fleet.last_front_beam = -1.0
	fleet.last_lamps = Vector4(-1, -1, -1, -1)
	body.name = "Local coachwork"
	body.set_meta("body_key", KEY)
	body.rotation.y = PI
	game.vehicle_model.add_child(body)
	fleet.update(game)


static func park(game, parked: Node3D, body: Node3D) -> bool:
	var host := parked.get_child(0) as Node3D
	if not _mount(host, body):
		body.free()
		return false
	var exterior := Node3D.new()
	exterior.name = "Parked exterior"
	exterior.set_meta("body_key", KEY)
	exterior.add_child(body)
	parked.add_child(exterior)
	game._move_parked_render_state(exterior, null, parked)
	return true
