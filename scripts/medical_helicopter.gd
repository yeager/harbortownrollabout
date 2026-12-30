extends Node3D

## The touchdown origin coincides with the bottom of the skids.
const MODEL = preload("res://vehicles/ambulance_helicopter.glb")
const RotorMotion := preload("res://scripts/rotor_motion.gd")
const LANDING_YAW := PI * .5
const MAX_HEIGHT_ABOVE_PAD := 49.0
const SEGMENT_SECONDS := [20.0, 14.0, 12.0, 15.0, 11.0, 16.0, 18.0, 18.0]
const CYCLE_SECONDS := 124.0
const TOUCHDOWN_AT := 46.0
const LIFTOFF_AT := 61.0
# Vertical velocities (m/s) at the two waypoints directly over the roof.
const DESCENT_SPEED := -1.0
const CLIMB_SPEED := 1.4

var pad: Vector3
var waypoints: Array[Vector3]
var flight_seconds := 29.0
var horizontal_speed := 0.0
var main_rotor: Node3D
var tail_rotor: Node3D
var rotor_blur: Array[MeshInstance3D] = []
var landing_lights: Array[SpotLight3D] = []
var landing_lens_finish: StandardMaterial3D
var beacon_finish: StandardMaterial3D
var rotor_audio := AudioStreamPlayer3D.new()


func configure(landing_center: Vector3) -> Node3D:
	name = "Ambulance Helicopter Flight"
	pad = landing_center
	waypoints = [
		pad + Vector3(-205, 40, -105),
		pad + Vector3(-83, 33, 0),
		pad + Vector3.UP * 24.0,
		pad,
		pad,
		pad + Vector3.UP * 25.0,
		pad + Vector3(109, 44, 0),
		pad + Vector3(17, MAX_HEIGHT_ABOVE_PAD, -164),
		pad + Vector3(-205, 40, -105),
	]
	var aircraft := MODEL.instantiate()
	LocalizedVehicleMarkings.install(aircraft, LocalizedVehicleMarkings.AMBULANCE_HELICOPTER)
	add_child(aircraft)
	main_rotor = aircraft.find_child("MainRotor", true, false) as Node3D
	tail_rotor = aircraft.find_child("TailRotor", true, false) as Node3D
	var rotor_hardware := StandardMaterial3D.new()
	rotor_hardware.albedo_color = Color("#a6afb4")
	rotor_hardware.metallic = .72
	rotor_hardware.roughness = .36
	for pattern in ["Rotor grip bolt*", "Rotor pitch link*"]:
		for part: MeshInstance3D in main_rotor.find_children(pattern, "MeshInstance3D", true, false):
			part.set_surface_override_material(0, rotor_hardware)
	rotor_blur = [RotorMotion.fit(main_rotor, 4.955, 5, false, true), RotorMotion.fit(tail_rotor, .515, 9, true)]
	for lens: MeshInstance3D in aircraft.find_children("Landing lamp lens*", "MeshInstance3D", true, false):
		if not landing_lens_finish:
			landing_lens_finish = lens.get_active_material(0).duplicate() as StandardMaterial3D
		lens.material_override = landing_lens_finish
		var light := SpotLight3D.new()
		light.name = "Landing light beam"
		light.position = to_local(lens.global_position)
		light.basis = Basis.looking_at(Vector3(0, -.92, .39))
		light.light_color = Color("#fff4dc")
		light.spot_range = 26.0
		light.spot_angle = 30.0
		add_child(light)
		landing_lights.append(light)
	var beacon := aircraft.find_child("Belly beacon lens", true, false) as MeshInstance3D
	if beacon:
		beacon_finish = beacon.get_active_material(0).duplicate() as StandardMaterial3D
		beacon.material_override = beacon_finish
	var rotor_loop := preload("res://scripts/audio_loop.gd").create(preload("res://audio/medical_helicopter_rotor.wav"))
	rotor_audio.name = "Medical helicopter rotor sound"
	rotor_audio.stream = rotor_loop
	rotor_audio.bus = &"Traffic and radio"
	rotor_audio.position.y = 2.8
	rotor_audio.unit_size = 15.0
	rotor_audio.max_distance = 125.0
	add_child(rotor_audio)
	advance(0.0)
	rotation.y = LANDING_YAW
	return aircraft


func set_audio_active(active: bool) -> void:
	if active and not rotor_audio.playing:
		rotor_audio.play()
	elif not active and rotor_audio.playing:
		rotor_audio.stop()


func advance(delta: float, street_loss_db := 0.0) -> void:
	flight_seconds = fposmod(flight_seconds + delta, CYCLE_SECONDS)
	var phase := 0
	var remaining := flight_seconds
	while remaining >= SEGMENT_SECONDS[phase] and phase < SEGMENT_SECONDS.size() - 1:
		remaining -= SEGMENT_SECONDS[phase]
		phase += 1
	var from: Vector3 = waypoints[phase]
	var toward: Vector3 = waypoints[phase + 1]
	var progress: float = remaining / SEGMENT_SECONDS[phase]
	# Speed is the derivative of the same smoothstep used for the flight path.
	var travel := toward - from
	horizontal_speed = Vector2(travel.x, travel.z).length() * 6.0 * progress * (1.0 - progress) / SEGMENT_SECONDS[phase]
	var location := from.lerp(toward, smoothstep(0.0, 1.0, progress))
	# Match the vertical tangent across each transition from forward flight
	# to the landing column. Keep zero velocity at touchdown and liftoff.
	if phase == 1 or phase == 4:
		var end_speed := DESCENT_SPEED if phase == 1 else CLIMB_SPEED
		location.y += end_speed * SEGMENT_SECONDS[phase] * progress * progress * (progress - 1.0)
	elif phase == 2 or phase == 5:
		var start_speed := DESCENT_SPEED if phase == 2 else CLIMB_SPEED
		location.y += start_speed * SEGMENT_SECONDS[phase] * progress * (1.0 - progress) * (1.0 - progress)
	if position != location:
		position = location
	var beam := 0.0
	if phase == 2:
		beam = smoothstep(.04, .28, progress)
	elif phase == 3:
		beam = 1.0 - smoothstep(0.0, .19, progress)
		beam += smoothstep(.87, 1.0, progress)
	elif phase == 4:
		beam = 1.0 - smoothstep(.35, .70, progress)
	for light in landing_lights:
		light.visible = beam > .001
		light.light_energy = 3.8 * beam
	if landing_lens_finish:
		landing_lens_finish.emission_energy_multiplier = 2.0 * beam
	if beacon_finish:
		var pulse := maxf(0.0, cos(TAU * flight_seconds))
		beacon_finish.emission_energy_multiplier = 0.05 + 2.95 * pow(pulse, 5.0)
	var heading := LANDING_YAW if is_zero_approx(Vector2(travel.x, travel.z).length_squared()) else atan2(travel.x, travel.z)
	# Compare at the precision stored by Node3D before dirtying the whole aircraft.
	var attitude := rotation
	attitude.y = rotate_toward(attitude.y, heading, delta * .45)
	if rotation != attitude:
		rotation = attitude
	var rotor_rate := 28.0
	if phase == 3:
		# Slow the blades while on the pad, then bring them up before lifting off.
		rotor_rate = lerpf(28.0, 3.0, smoothstep(0.0, .28, progress))
		rotor_rate = lerpf(rotor_rate, 28.0, smoothstep(.68, 1.0, progress))
	main_rotor.rotate_y(delta * rotor_rate)
	tail_rotor.rotate_x(delta * rotor_rate * 2.0)
	var power := rotor_rate / 28.0
	for motion in rotor_blur:
		motion.material_override.set_shader_parameter("power", power)
	rotor_audio.pitch_scale = lerpf(.48, 1.0, power)
	rotor_audio.volume_db = lerpf(-28.0, -10.0, power) - street_loss_db
