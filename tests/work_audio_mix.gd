extends SceneTree
## Capture the actual Master effects chain with only the equipment under test.
## Pass -- --save-preview to write a listening sample to user://work-audio.wav.

class Fixture extends Node3D:
	const Game = preload("res://scripts/main.gd")
	const DUMPER = Game.DUMPER
	const SWEEPER = Game.SWEEPER
	const ROAD_MILL = Game.ROAD_MILL
	const ROAD_MARKER = Game.ROAD_MARKER
	const BUS = Game.BUS
	const BUS_DOOR_CYCLE = Game.BUS_DOOR_CYCLE
	const BUS_DOOR_SWING_TIME = Game.BUS_DOOR_SWING_TIME
	const RECOVERY = Game.RECOVERY
	const HEAVY_RECOVERY = Game.HEAVY_RECOVERY
	const HOOKLIFT_TRUCK = Game.HOOKLIFT_TRUCK
	var wiper_phase := 0.0
	var wiper_pivots := []
	var shopper_wiper_parts := []
	var cockpit_view := true
	var weather := {"intensity": Vector2.ZERO}
	var mode := "playing"
	var paused := false
	var sound_on := true
	var vehicle_index := BUS
	var bus_door_time := 0.0
	var recovery_pull_elapsed := 0.0
	var mill_discharge := Timer.new()
	var road_marker_spray := MeshInstance3D.new()
	var player_sweeper_brushes := [Node3D.new()]
	var practice_hose := Node3D.new()
	var practice_spray := CPUParticles3D.new()
	var hose_seconds := 0.0
	var vacuum_elapsed := 0.0
	var tipper_bed := Node3D.new()
	var tipper_falling_gravel := CPUParticles3D.new()
	var tipper_tip_elapsed := 0.0
	var tipper_discharged := 0.0
	var blower_discharge := CPUParticles3D.new()

var capture := AudioEffectCapture.new()
var samples := PackedVector2Array()
var valid := true

func _initialize() -> void:
	run.call_deferred()

func measure(label: String, seconds: float, silent := false) -> void:
	await create_timer(seconds).timeout
	var frames := capture.get_buffer(capture.get_frames_available())
	var energy := 0.0
	var peak := 0.0
	for frame in frames:
		energy += frame.length_squared() * .5
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	var rms := sqrt(energy / maxi(1, frames.size()))
	print("%s  %d frames  RMS %.1f dBFS  peak %.1f dBFS" % [label, frames.size(), linear_to_db(rms), linear_to_db(peak)])
	if frames.is_empty() or peak >= 1.0 or (peak > .0001 if silent else rms < .001):
		printerr("Unexpected output for ", label)
		valid = false
	samples.append_array(frames)

func drain_tail() -> void:
	# Output latency varies. Keep the final buffer without requiring it to be audible.
	await create_timer(.25).timeout
	samples.append_array(capture.get_buffer(capture.get_frames_available()))

func run() -> void:
	var city := Fixture.new()
	root.add_child(city)
	city.add_child(city.blower_discharge)
	city.add_child(city.tipper_bed)
	city.add_child(city.tipper_falling_gravel)
	var audio := preload("res://scripts/vehicle_audio.gd").new()
	capture.buffer_length = 8.0
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, capture)
	await measure("Background", .25, true)
	audio.ring_bus_bell(city)
	await measure("Stop bell", 1.0)
	city.bus_door_time = city.BUS_DOOR_CYCLE
	audio._update_bus_audio(city, true)
	await measure("Opening doors", .9)
	city.bus_door_time = 1.4
	audio._update_bus_audio(city, true)
	await measure("Doors open", .35, true)
	city.bus_door_time = city.BUS_DOOR_SWING_TIME
	audio._update_bus_audio(city, true)
	await measure("Closing doors", .95)
	city.vehicle_index = city.HOOKLIFT_TRUCK
	audio.play_hook_contact(city, true)
	await measure("Steel hook", .9)
	city.vehicle_index = city.RECOVERY
	city.recovery_pull_elapsed = .6
	audio._update_recovery_tool(city, true, city.vehicle_index, .016)
	await measure("Winch", 2.2)
	audio._update_recovery_tool(city, false, city.vehicle_index, .016)
	await drain_tail()
	await measure("Winch stopped", .25, true)
	city.vehicle_index = city.Game.SNOW_BLOWER
	city.blower_discharge.emitting = true
	audio._update_snow_discharge(city, true, 4.0, .016)
	await measure("Snow discharge", 1.5)
	audio._update_snow_discharge(city, false, 0.0, .016)
	await drain_tail()
	city.vehicle_index = city.Game.VACUUM_TRUCK
	city.vacuum_elapsed = .001
	audio._update_vacuum_cycle(city, true)
	await measure("Drain pump", 5.95)
	await measure("Pump stopped", .25, true)
	city.vehicle_index = city.Game.TIPPER
	city.tipper_tip_elapsed = 1.6
	city.tipper_bed.rotation.x = -.8
	city.tipper_discharged = .5
	city.tipper_falling_gravel.emitting = true
	audio._update_tipper(city, true, .016)
	await measure("Hydraulics and gravel", .65)
	audio._update_tipper(city, false, .016)
	await drain_tail()
	var water := preload("res://scripts/street_puddles.gd").new()
	root.add_child(water)
	var road := MeshInstance3D.new()
	var asphalt := BoxMesh.new()
	asphalt.size = Vector3(30, .1, 8)
	road.mesh = asphalt
	root.add_child(road)
	water.add_road(road)
	water.build()
	water.update_weather(1, 0, 1)
	var wheel := Node3D.new()
	root.add_child(wheel)
	wheel.position = water.pools[0].get_center()
	var wheels: Array[Node3D] = [wheel]
	var end := wheel.global_transform
	var start := end.translated(Vector3.LEFT * 3)
	for speed in [4.0, 17.0]:
		if not water.drive(start, end, wheels, 3.0/speed):
			valid = false
		await measure("Puddle at %.0f m/s" % speed, 1.15)
		water.drive(end, end, wheels, 1.15)
	await drain_tail()
	city.add_child(city.mill_discharge)
	city.add_child(city.road_marker_spray)
	city.add_child(city.player_sweeper_brushes[0])
	city.mill_discharge.start(3.0)
	for id in [city.SWEEPER, city.ROAD_MILL, city.ROAD_MARKER]:
		city.vehicle_index = id
		audio._update_roadwork(city, true, 2.0, .016)
		await measure(city.Game.VEHICLE_NAMES_ALL[id], 1.4)
		audio._update_roadwork(city, false, 0.0, .016)
		await drain_tail()
		await measure("Tool off", .2, true)
	var camera := Camera3D.new()
	city.add_child(camera)
	camera.make_current()
	city.add_child(city.practice_hose)
	city.practice_hose.add_child(city.practice_spray)
	city.practice_spray.position = Vector3(2, 0, -6)
	city.practice_spray.emitting = true
	audio._update_fire_hose(city, true)
	await measure("Fire hose", 1.0)
	audio._update_fire_hose(city, false)
	await drain_tail()
	await measure("Hose paused", .25, true)
	city.hose_seconds = 1.0
	audio._update_fire_hose(city, true)
	await measure("Resumed jet", 1.5)
	await drain_tail()
	await measure("Valve closed", .25, true)
	var farm := preload("res://environment/harvest_landmark.gd").new()
	city.add_child(farm)
	farm.reel_pivot = Node3D.new()
	farm.add_child(farm.reel_pivot)
	farm.reel_pivot.position = Vector3(0, 0, -5)
	farm.driving = true
	farm.reaping = true
	farm.drive_speed = 3.4
	audio._update_harvest_audio(farm, true, .016)
	await measure("Cutting barley", 1.8)
	farm.reaping = false
	audio._update_harvest_audio(farm, true, .016)
	await drain_tail()
	await measure("Header stopped", .25, true)
	camera.position = farm.DELIVERY + Vector3(0, 2, 6)
	audio.play_grain_delivery(farm)
	await measure("Grain grate", 2.0)
	await drain_tail()
	await measure("Delivery complete", .25, true)
	var warehouse := preload("res://environment/warehouse.gd").new()
	city.add_child(warehouse)
	warehouse.set_process(false)
	warehouse.loader = Node3D.new()
	warehouse.add_child(warehouse.loader)
	warehouse.carriage = Node3D.new()
	warehouse.loader.add_child(warehouse.carriage)
	camera.position = Vector3(1, 1, 4)
	audio._update_forks(warehouse, true, .1)
	audio.play_pallet_contact(warehouse, true)
	await measure("Picking up pallet", .6)
	warehouse.carriage.position.y += .075
	audio._update_forks(warehouse, true, .1)
	await measure("Raising forks", 1.2)
	warehouse.carriage.position.y -= .075
	audio._update_forks(warehouse, true, .1)
	await measure("Lowering forks", 1.2)
	audio._update_forks(warehouse, true, .1)
	await drain_tail()
	await measure("Forks stopped", .25, true)
	audio.play_pallet_contact(warehouse, false)
	await measure("Placing pallet", .7)
	await drain_tail()
	await measure("Pallet at rest", .25, true)
	city.weather.intensity = Vector2.RIGHT
	audio._update_wipers(city, true)
	await measure("No wiper fitted", .25, true)
	city.shopper_wiper_parts.append(city)
	for rain in [.25, 1.0]:
		city.weather.intensity.x = rain
		var elapsed := 0.0
		var rate := lerpf(2.0, 5.4, rain)
		while elapsed < TAU / rate:
			city.wiper_phase = elapsed * rate
			audio._update_wipers(city, true)
			await process_frame
			elapsed += city.get_process_delta_time()
		await measure("Wipers at %.0f%% rain" % (rain * 100), .02)
	city.weather.intensity = Vector2.ZERO
	city.wiper_phase = 0.0
	audio._update_wipers(city, true)
	await drain_tail()
	await measure("Wipers parked", .25, true)
	AudioServer.remove_bus_effect(0, slot)
	if capture.get_discarded_frames() > 0:
		valid = false
	if "--save-preview" in OS.get_cmdline_user_args():
		if preload("res://tests/audio_preview.gd").save(samples, "user://work-audio.wav") != OK:
			valid = false
	quit(0 if valid else 1)
