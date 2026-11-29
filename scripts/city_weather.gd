extends Node3D

const SEASONS := ["Season · Automatic", "Spring", "Summer", "Autumn", "Winter"]
const CONDITIONS := ["Weather · Automatic", "Sun", "Rain", "Snow", "Slush"]
const PRECIPITATION := [Vector2.ZERO, Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2(.65,.55)]
var season_setting := 0:
	set(value):
		if value == season_setting: return
		season_setting = value
		season_age = 0
		if value != 0: _apply_season(value)

var weather_setting := 0:
	set(value):
		if value == weather_setting: return
		if value == 0: forecast = weather_setting
		weather_setting = value
		forecast_age = 0
var season := 2
var forecast := 1
var season_age := 0.0
var forecast_age := 0.0
var intensity := Vector2.ZERO
var cloud_cover := 0.0
var wind_time := 0.0
var wind_angle := atan2(.06,.12)
var wet := 0.0
var snow := 0.0
var rain_particles: GPUParticles3D
var snow_particles: GPUParticles3D
var emitter_intensity := Vector2(-1.0, -1.0)

func _ready() -> void:
	rain_particles = particles(false)
	snow_particles = particles(true)
	# Start a new session in the chosen conditions. Later changes still ease in.
	intensity = PRECIPITATION[weather_setting if weather_setting else forecast]
	cloud_cover = maxf(intensity.x,intensity.y)
	wet = intensity.x
	snow = intensity.y
	_update_emitters()

func _apply_season(value: int) -> void:
	season = value
	if season != 2: return
	var condition := weather_setting if weather_setting else forecast
	if condition in [3, 4]:
		weather_setting = 0
		forecast = 2 if condition == 4 else 1
		forecast_age = 0
		intensity = PRECIPITATION[forecast]
		cloud_cover = maxf(intensity.x, intensity.y)
	intensity.y = 0
	snow = 0
	if is_instance_valid(snow_particles):
		snow_particles.restart()
		emitter_intensity.y = -1.0
		_update_emitters()

func particles(flakes: bool) -> GPUParticles3D:
	var emitter := GPUParticles3D.new()
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(15,1,15)
	motion.direction = Vector3(.12,-1,.06)
	motion.spread = 7 if flakes else 2
	motion.gravity = Vector3.ZERO
	motion.initial_velocity_min = 1.7 if flakes else 12.0
	motion.initial_velocity_max = 2.4 if flakes else 14.0
	emitter.process_material = motion
	var drop: PrimitiveMesh
	if flakes:
		var crystal := CylinderMesh.new()
		crystal.radial_segments = 6
		crystal.rings = 0
		crystal.top_radius = .025
		crystal.bottom_radius = .025
		crystal.height = .022
		drop = crystal
		motion.particle_flag_rotate_y = true
		motion.angular_velocity_min = -70
		motion.angular_velocity_max = 70
		motion.scale_min = .55
		motion.scale_max = 1.35
	else:
		var streak := BoxMesh.new()
		streak.size = Vector3(.014,.20,.012)
		drop = streak
		motion.particle_flag_align_y = true
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#e7edf1") if flakes else Color("#a2b7c2")
	drop.material = finish
	emitter.draw_pass_1 = drop
	emitter.amount = 1200
	emitter.amount_ratio = 0
	emitter.lifetime = 14 if flakes else 2.0
	emitter.visibility_aabb = AABB(Vector3(-26,-36,-26),Vector3(52,40,52))
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(emitter)
	return emitter

func tick(delta: float) -> void:
	wind_time += delta
	wind_angle = atan2(.06,.12) + .95*sin(wind_time*.029) + .24*sin(wind_time*.083)
	if season_setting == 0: season_age += delta
	if weather_setting == 0: forecast_age += delta
	if season_age >= 1800:
		_apply_season(season%4+1)
		season_age = 0
	if forecast_age >= 300:
		forecast_age = 0
		var choices := [1, 2, 4] # Spring and autumn can bring sleet.
		if season == 2:
			choices = [1, 2]
		elif season == 4:
			choices = [1, 3, 4]
		choices.erase(forecast)
		forecast = choices.pick_random()
	# Keep the inherited manual forecast until the next seasonal forecast is due.
	var target: Vector2 = PRECIPITATION[weather_setting if weather_setting else forecast]
	var target_cover := maxf(target.x,target.y)
	var cover_time := 32.0 if target_cover > cloud_cover else 120.0
	cloud_cover = move_toward(cloud_cover,target_cover,delta/cover_time)
	# Let the sky dim before a new shower starts.
	var shower := smoothstep(0.18,0.52,cloud_cover)
	intensity = intensity.move_toward(target*shower,delta/75.0)
	var previous_snow := snow
	snow = move_toward(snow,intensity.y,delta/55)
	var meltwater := maxf(0.0,previous_snow-snow)
	# Melt first wets exposed pavement, which then dries more slowly than rain accumulates.
	var moisture_time := 35.0 if intensity.x > wet else 95.0
	wet = minf(1.0,move_toward(wet,intensity.x,delta/moisture_time)+meltwater)
	_update_emitters()
	if rain_particles.emitting or snow_particles.emitting:
		var drift := Vector3(cos(wind_angle)*.135,-1,sin(wind_angle)*.135)
		if rain_particles.emitting:
			rain_particles.process_material.direction = drift
		if snow_particles.emitting:
			snow_particles.process_material.direction = drift

func _update_emitters() -> void:
	if emitter_intensity.x != intensity.x:
		rain_particles.emitting = intensity.x > 0.0
		rain_particles.amount_ratio = intensity.x
	if emitter_intensity.y != intensity.y:
		snow_particles.emitting = intensity.y > 0.0
		snow_particles.amount_ratio = intensity.y
	emitter_intensity = intensity
