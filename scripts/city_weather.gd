extends Node3D

signal weather_setting_changed(index: int)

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
		value = _seasonal_condition(value)
		if value == weather_setting: return
		if value == 0: forecast = weather_setting
		weather_setting = value
		forecast_age = 0
		weather_setting_changed.emit(value)
var season := 2
var forecast := 1
var season_age := 0.0
var forecast_age := 0.0
var intensity := Vector2.ZERO
var cloud_cover := 0.0
var wind_time := 0.0
var wind_angle := atan2(.06,.12)
var wind_load := .58
var wet := 0.0
var snow := 0.0
# Dedicated visual layer keeps cabin shelters from affecting smoke or other effects.
const PRECIPITATION_LAYER := 1 << 19
const PARTICLE_DRIFT_THRESHOLD_SQUARED := .002 * .002
const RAIN_SILENCE_DB := -60.0
const RAIN_OUTDOOR_DB := -23.0
const RAIN_SHELTER_DB := 12.0
var winter_wind: AudioStreamPlayer
var roof_audio: AudioStreamPlayer
var rain_audio := AudioStreamPlayer.new()
var rain_particles: GPUParticles3D
var snow_particles: GPUParticles3D
var emitter_intensity := Vector2(-1.0, -1.0)
var particle_simulation_time := 0.0
func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"harbor_scene_time", particle_simulation_time)
	rain_audio.name = "Rain ambience"
	rain_audio.bus = &"Traffic and radio"
	rain_audio.volume_db = RAIN_SILENCE_DB
	rain_audio.stream = preload("res://scripts/audio_loop.gd").create(preload("res://audio/street_rain.wav"))
	add_child(rain_audio)
	rain_particles = particles(false)
	snow_particles = particles(true)
	rain_particles.simulation_time = particle_simulation_time
	snow_particles.simulation_time = particle_simulation_time
	# Start a new session in the chosen conditions. Later changes still ease in.
	intensity = PRECIPITATION[_seasonal_condition(weather_setting if weather_setting else forecast)]
	cloud_cover = maxf(intensity.x,intensity.y)
	wet = intensity.x
	snow = intensity.y
	_update_emitters()

func _exit_tree() -> void:
	if is_instance_valid(winter_wind):
		winter_wind.stop()
		winter_wind.stream = null

func _apply_season(value: int) -> void:
	season = value
	if season == 4: return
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

func _seasonal_condition(condition: int) -> int:
	if season != 4:
		if condition == 3: return 1
		if condition == 4: return 2
	return condition

static func add_cabin_shelter(parent: Node3D, bounds: AABB) -> GPUParticlesCollisionBox3D:
	var shelter := GPUParticlesCollisionBox3D.new()
	shelter.name = "Cabin precipitation shelter"
	shelter.cull_mask = PRECIPITATION_LAYER
	shelter.size = bounds.size
	shelter.position = bounds.get_center()
	parent.add_child(shelter)
	return shelter


func particles(flakes: bool) -> GPUParticles3D:
	var emitter := GPUParticles3D.new()
	emitter.use_fixed_seed = true
	emitter.seed = 1234567
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(15,1,15)
	motion.direction = Vector3(.12,-1,.06)
	motion.spread = 7 if flakes else 2
	motion.gravity = Vector3.ZERO
	motion.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	motion.initial_velocity_min = 1.7 if flakes else 12.0
	motion.initial_velocity_max = 2.4 if flakes else 14.0
	emitter.process_material = motion
	emitter.layers = PRECIPITATION_LAYER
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
	particle_simulation_time += delta
	RenderingServer.global_shader_parameter_set(&"harbor_scene_time", particle_simulation_time)
	rain_particles.simulation_time = particle_simulation_time
	snow_particles.simulation_time = particle_simulation_time
	wind_time += delta
	wind_angle = atan2(.06,.12) + .95*sin(wind_time*.029) + .24*sin(wind_time*.083)
	wind_load = clampf(.49 + .34*sin(wind_time*.081) + .08*sin(wind_time*.29) + .14*intensity.x, .06, 1.0)
	if season_setting == 0: season_age += delta
	if weather_setting == 0: forecast_age += delta
	if season_age >= 1800:
		_apply_season(season%4+1)
		season_age = 0
	if forecast_age >= 300:
		forecast_age = 0
		var choices := [1, 2]
		if season == 4:
			choices = [1, 3, 4]
		choices.erase(forecast)
		forecast = choices.pick_random()
	# Keep the inherited manual forecast until the next seasonal forecast is due.
	var target: Vector2 = PRECIPITATION[_seasonal_condition(weather_setting if weather_setting else forecast)]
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
		for emitter: GPUParticles3D in [rain_particles, snow_particles]:
			if not emitter.emitting:
				continue
			var motion := emitter.process_material as ParticleProcessMaterial
			if motion.direction.distance_squared_to(drift) >= PARTICLE_DRIFT_THRESHOLD_SQUARED:
				motion.direction = drift

func _update_emitters() -> void:
	if emitter_intensity.x != intensity.x:
		rain_particles.emitting = intensity.x > 0.0
		rain_particles.amount_ratio = intensity.x
	if emitter_intensity.y != intensity.y:
		snow_particles.emitting = intensity.y > 0.0
		snow_particles.amount_ratio = intensity.y
	emitter_intensity = intensity


func update_rain_audio(delta: float, active: bool, sheltered: bool, in_cab := false, shelter_fraction := 1.0) -> void:
	var cover := 1.0 if in_cab else shelter_fraction if sheltered else 0.0
	if season == 4 or is_instance_valid(winter_wind):
		_update_winter_wind(delta, active, cover)
	if in_cab or is_instance_valid(roof_audio):
		_update_roof_rain(delta, active, in_cab and not sheltered)
	if not active:
		if rain_audio.playing:
			rain_audio.stop()
		if rain_audio.volume_db != RAIN_SILENCE_DB:
			rain_audio.volume_db = RAIN_SILENCE_DB
		return
	var rain := intensity.x
	var target_db := RAIN_SILENCE_DB
	if rain > .025:
		target_db = maxf(RAIN_SILENCE_DB, RAIN_OUTDOOR_DB + linear_to_db(rain)
			- RAIN_SHELTER_DB * cover)
		if not rain_audio.playing:
			rain_audio.play()
	rain_audio.volume_db = move_toward(rain_audio.volume_db, target_db, delta * 46.0)
	if rain_audio.playing and rain_audio.volume_db <= RAIN_SILENCE_DB and rain <= .025:
		rain_audio.stop()

func _update_winter_wind(delta: float, active: bool, cover: float) -> void:
	var strength := smoothstep(.18, .95, wind_load)
	var audible := active and season == 4 and strength > .01
	if not winter_wind:
		if not audible:
			return
		winter_wind = AudioStreamPlayer.new()
		winter_wind.name = "Winter gusts"
		winter_wind.bus = &"Traffic and radio"
		winter_wind.stream = load("res://audio/winter_wind.ogg")
		winter_wind.volume_db = RAIN_SILENCE_DB
		add_child(winter_wind)
	if not active:
		winter_wind.stop()
		winter_wind.volume_db = RAIN_SILENCE_DB
		return
	var target := RAIN_SILENCE_DB
	if audible:
		target = -22.0 + linear_to_db(strength) - 15.0 * cover
		target = maxf(target, RAIN_SILENCE_DB)
		winter_wind.pitch_scale = lerpf(.85, 1.06, strength)
		if not winter_wind.playing:
			winter_wind.play()
	elif not winter_wind.playing:
		return
	winter_wind.volume_db = move_toward(winter_wind.volume_db, target, delta * 42.0)
	if not audible and winter_wind.volume_db <= RAIN_SILENCE_DB:
		winter_wind.stop()

func _update_roof_rain(delta: float, active: bool, in_cab: bool) -> void:
	var wet := active and in_cab and intensity.x > .025
	if not is_instance_valid(roof_audio):
		if not wet:
			return
		roof_audio = AudioStreamPlayer.new()
		roof_audio.name = "Cab roof rain"
		roof_audio.bus = &"Traffic and radio"
		roof_audio.volume_db = RAIN_SILENCE_DB
		var drops := preload("res://scripts/audio_loop.gd").create(load("res://audio/roof_rain.wav"))
		roof_audio.stream = drops
		add_child(roof_audio)
	if not active:
		roof_audio.stop()
		roof_audio.volume_db = RAIN_SILENCE_DB
		return
	if not wet and not roof_audio.playing:
		return
	var target := -19.0 + linear_to_db(intensity.x) if wet else RAIN_SILENCE_DB
	if wet and not roof_audio.playing:
		roof_audio.play()
	roof_audio.volume_db = move_toward(roof_audio.volume_db, target, delta * 86.0)
	if not wet and roof_audio.volume_db <= RAIN_SILENCE_DB:
		roof_audio.stop()
