extends Node3D
const Coverage := preload("res://environment/road_grader_coverage.gd")
const Model := preload("res://environment/road_grader_model.gd")
const SITE := Vector3(-533, -.20, 82)
const HOME := Vector3(-12, 0, 9)
const HULL := AABB(Vector3(-1.85, -.15, -4.2), Vector3(3.7, 3.6, 8.0))
const EARTH_TITLE := "Grade the soil and sand with the blade lowered."
const SNOW_TITLE := "Clear the grader lane of snow with the blade lowered."
const EARTH_RECEIPT := "The soil and sand are graded!"
const SNOW_RECEIPT := "The grader lane is clear of snow!"
const VEHICLE_NAME := "Road grader"
var city: Node3D
var machine: Node3D
var operator: Node3D
var blade: Node3D
var snowplow: Node3D
var front_knuckles: Array[Node3D] = []
var steering_wheel: Node3D
var steering_rest := Basis.IDENTITY
const WHEEL_AXIS := Vector3(0, .30901699, .95105652)
var boarding: Node3D
var finish: ShaderMaterial
var mask: ImageTexture
var coverage := Coverage.new()
var driving := false
var cab_view := false
var drive_speed := 0.0
var steering := 0.0
var posed_steering := INF
var blade_lowered := false
var blade_key_was_down := false
var completed_earth := false
var completed_snow := false
var machine_bound := -1
var nearby_bounds: Array[int] = []
var uploaded_revision := -1
var displayed_winter := false
var engine_audio: AudioStreamPlayer3D
var blade_audio: AudioStreamPlayer3D

func build(town: Node3D, at: Vector3 = SITE) -> void:
	city = town
	name = "RoadGraderJob"
	position = at
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Grader soil and sand lane", Vector3(30, .10, 12), Vector3(0, -.05, 0), Color("#9b7958"), true, self)
	ground.material_override = city._noise_material(Color("#806046"), Color("#b69a73"), 4.0, .24)
	city.ground_finishes.append(ground.material_override)
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 12)
	var overlay := MeshInstance3D.new()
	overlay.name = "Graded surface"
	overlay.mesh = plane
	overlay.position.y = .008
	overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(overlay)
	finish = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode cull_disabled; uniform sampler2D progress_mask : filter_nearest; uniform bool winter = false; void fragment() { float done = texture(progress_mask, UV).r; vec3 soil_color = UV.x < .5 ? vec3(.34,.24,.17) : vec3(.60,.50,.34); vec3 graded_color = UV.x < .5 ? vec3(.46,.35,.23) : vec3(.72,.61,.43); vec3 snow_color = vec3(.79,.85,.88); ALBEDO = winter ? mix(snow_color, graded_color, done) : mix(soil_color, graded_color, done); ROUGHNESS = winter ? mix(.86,.95,done) : mix(1.0,.91,done); }"
	finish.shader = shader
	overlay.material_override = finish
	machine = Node3D.new()
	machine.name = "RoadGrader"
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine, city.work_vehicle_yard)
	blade = parts.blade
	snowplow = parts.snowplow
	front_knuckles.assign(parts.front_knuckles)
	steering_wheel = parts.steering_wheel
	steering_rest = steering_wheel.basis
	boarding = parts.boarding
	var seat: Node3D = parts.seat
	var seat_point := machine.to_local(seat.global_position)
	operator = city._add_seated_occupant(machine, VEHICLE_NAME, seat_point + Vector3.UP * .68, true)
	operator.rotation.y = 0.0
	city._add_gripping_hands(operator)
	_pose_steering()
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(Vector3(-557, -1, 65), Vector3(48, 6, 34))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	set_blade_lowered(false)
	engine_audio = AudioStreamPlayer3D.new()
	engine_audio.name = "Grader diesel"
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18.0
	machine.add_child(engine_audio)
	blade_audio = AudioStreamPlayer3D.new()
	blade_audio.name = "Grader blade contact"
	blade_audio.stream = preload("res://audio/plough.wav")
	blade_audio.volume_db = -16.0
	machine.add_child(blade_audio)
	_upload(true)

func _winter() -> bool:
	return city.weather.season == 4 and city.weather.snow >= .12

func _upload(force := false) -> void:
	var winter := _winter()
	if not force and uploaded_revision == coverage.revision and displayed_winter == winter: return
	if mask == null or displayed_winter != winter:
		mask = ImageTexture.create_from_image(coverage.image(winter))
		finish.set_shader_parameter("progress_mask", mask)
	else:
		mask.update(coverage.image(winter))
	finish.set_shader_parameter("winter", winter)
	if is_instance_valid(snowplow):
		snowplow.show()
		snowplow.position.y = snowplow.get_meta("working_y") if winter and blade_lowered else snowplow.get_meta("raised_y")
	uploaded_revision = coverage.revision
	displayed_winter = winter

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	drive_speed = 0.0
	steering = 0.0
	operator.show()
	engine_audio.play()
	city.walker.hide()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	city.release_pedal_keys = city._keyboard_pedal_pressed()
	city.phone.receive(SNOW_TITLE if _winter() else EARTH_TITLE)
	return true

func leave(recovery := false) -> bool:
	if not driving or (absf(drive_speed) > .2 and not recovery): return false
	var landing := Vector3.INF
	for offset in [Vector3(-2.45, 0, .7), Vector3(-2.8, 0, 1.5), Vector3(2.6, 0, .7)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point):
			landing = point
			break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-18, 0, 9))
		point.y = city._foot_height(point.x, point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	drive_speed = 0.0
	operator.hide()
	engine_audio.stop()
	blade_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func set_blade_lowered(lowered: bool) -> void:
	blade_lowered = lowered
	if is_instance_valid(blade): blade.position.y = .58 if lowered else .93
	if is_instance_valid(snowplow): snowplow.position.y = snowplow.get_meta("working_y") if lowered and _winter() else snowplow.get_meta("raised_y")

func toggle_blade() -> void:
	set_blade_lowered(not blade_lowered)

func driver_eye() -> Vector3:
	return machine.to_local(operator.global_position) + Vector3(0, .55, -.10)

func pose_allowed(pose: Transform3D) -> bool:
	var point := pose.origin
	if absf(point.x) > 18 or absf(point.z) > 11: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0.0: return
	var key_down := Input.is_key_pressed(KEY_Q)
	if key_down and not blade_key_was_down: toggle_blade()
	blade_key_was_down = key_down
	if not city._forklift_controls_available(): keys = Vector2.ZERO
	var input := keys.clamp(Vector2(-1, -1), Vector2.ONE)
	steering = move_toward(steering, input.x * .50, delta * .9)
	drive_speed = move_toward(drive_speed, -input.y * (3.4 if input.y < 0 else 1.8), delta * 3.5)
	var distance := drive_speed * delta
	var pieces := maxi(1, ceili(absf(distance) / .12))
	var travelled := 0.0
	for part in pieces:
		var step := distance / pieces
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP, machine.rotation.y - step * tan(steering) / 4.3)
		pose.origin += -pose.basis.z * step
		if not pose_allowed(pose):
			drive_speed = 0.0
			break
		var before_left := _blade_point(-1.35)
		var before_right := _blade_point(1.35)
		machine.transform = pose
		travelled += step
		if blade_lowered and step > 0.0:
			coverage.stamp(before_left, before_right, _blade_point(-1.35), _blade_point(1.35), _winter())
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	_pose_steering()
	if blade_lowered and travelled > .01 and not blade_audio.playing: blade_audio.play()
	if not blade_lowered or travelled <= .01: blade_audio.stop()
	_upload()
	_check_completion()

func _pose_steering() -> void:
	if posed_steering == steering: return
	posed_steering = steering
	for pivot in front_knuckles:
		pivot.rotation.y = -steering
	steering_wheel.basis = steering_rest * Basis(WHEEL_AXIS, -steering * 2.4)
	for arm: Node3D in operator.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := Vector3.RIGHT * side
		var shoulder_basis := arm.global_basis.orthonormalized()
		var wheel_basis := steering_wheel.global_basis.orthonormalized()
		var across := shoulder_basis.inverse() * (wheel_basis * radial)
		var toward_driver := shoulder_basis.inverse() * (wheel_basis * WHEEL_AXIS)
		var hand := arm.get_node("Hand") as Node3D
		hand.basis = Basis(across, toward_driver, across.cross(toward_driver) * side)
		city._fit_driver_arm(arm, steering_wheel.to_global(radial * .19), Vector3.UP * .060)

func _blade_point(side: float) -> Vector2:
	if _winter():
		var snow_tip: Vector3 = snowplow.get_meta("cutting_edge_left" if side < 0.0 else "cutting_edge_right", Vector3(side * 1.59, -.37, -.10))
		var snow_point := to_local(snowplow.to_global(snow_tip))
		return Vector2(snow_point.x, snow_point.z)
	var edge := blade.get_node("Moldboard blade") as Node3D
	var tip: Vector3 = edge.get_meta("cutting_edge_left" if side < 0.0 else "cutting_edge_right")
	var point := to_local(edge.to_global(tip))
	return Vector2(point.x, point.z)

func _check_completion() -> void:
	var winter := _winter()
	if not coverage.complete(winter): return
	if winter:
		if completed_snow: return
		completed_snow = true
	else:
		if completed_earth: return
		completed_earth = true
	city._reward_delivery(25)
	var receipt := SNOW_RECEIPT if winter else EARTH_RECEIPT
	city.phone.record_delivery(receipt, VEHICLE_NAME)
	city.phone.receive(receipt)
	city._save_checkpoint()
	city._refresh_ui()

func hint() -> String:
	var blade_hint := tr("Blade lowered · Q") if blade_lowered else tr("Blade raised · Q")
	if _winter():
		return tr(SNOW_RECEIPT) if completed_snow else tr(SNOW_TITLE) + " %d%% · " % floori(coverage.fraction(true) * 100.0) + blade_hint
	return tr(EARTH_RECEIPT) if completed_earth else tr(EARTH_TITLE) + " %d%% / %d%% · " % [floori(coverage.fraction(false, 0) * 100.0), floori(coverage.fraction(false, 1) * 100.0)] + blade_hint

func checkpoint() -> Dictionary:
	return {"version": 1, "coverage": coverage.checkpoint(), "completed_earth": completed_earth,
		"completed_snow": completed_snow, "position": machine.position, "heading": machine.rotation.y,
		"driving": driving, "cab_view": cab_view, "blade_lowered": blade_lowered}

func restore(saved: Variant, resume_driver := true) -> bool:
	if not saved is Dictionary or saved.get("version") != 1: return false
	var point: Variant = saved.get("position")
	var heading: Variant = saved.get("heading")
	if not point is Vector3 or not point.is_finite() or not heading is float or not is_finite(heading): return false
	for flag in ["completed_earth", "completed_snow", "driving", "cab_view", "blade_lowered"]:
		if not saved.get(flag) is bool: return false
	var checked := Coverage.new()
	if not checked.restore(saved.get("coverage")): return false
	if checked.complete(false) != saved.completed_earth or checked.complete(true) != saved.completed_snow: return false
	var pose := Transform3D(Basis(Vector3.UP, heading), point)
	if not pose_allowed(pose): return false
	if driving and not leave(true): return false
	coverage = checked
	completed_earth = saved.completed_earth
	completed_snow = saved.completed_snow
	machine.transform = pose
	set_blade_lowered(saved.blade_lowered)
	city.replace_building_bound(machine_bound, machine.global_transform * HULL)
	drive_speed = 0.0
	steering = 0.0
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	_upload(true)
	return true

func _process(_delta: float) -> void:
	if city != null and city.mode == "playing": _upload()
