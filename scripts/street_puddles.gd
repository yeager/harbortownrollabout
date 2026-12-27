extends MultiMeshInstance3D

const Trailer := preload("res://vehicles/semitrailer.gd")

# One instanced draw for all low spots. Collision uses the same ellipse centres
# and axes as the planes, just inside the uneven waterline.
const GRID := 8.0
const RADIUS_SQUARED := .18
const SPLASH = preload("res://audio/tyre_puddle.wav")
var pools: Array[AABB] = []
var cells := {}
var fill := 0.0
var player := AudioStreamPlayer.new()
var cooldown := 0.0
var passing_sounds: Array[AudioStreamPlayer3D] = []
var previous_traffic := {}
var next_traffic := {}
var street_loss_db := 0.0
var traffic_cooldown := 0.0
var finish := ShaderMaterial.new()
var last_weather := Vector3.INF

func _init() -> void:
	name = "Street puddles"
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	finish.shader = preload("res://environment/street_puddle.gdshader")
	material_override = finish
	player.name = "Tyre splash"
	player.stream = SPLASH
	player.bus = &"Traffic and radio"
	player.max_polyphony = 2
	add_child(player)

func add_road(road: MeshInstance3D) -> void:
	if road.global_basis.y.normalized().dot(Vector3.UP) < .9999:
		return
	var box := road.global_transform * road.get_aabb()
	var along := 0 if box.size.x > box.size.z else 2
	var across := 2 - along
	var width := box.size[across]
	if width < 3.6 or width > 13.0 or box.size[along] < 9.0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(box.position)
	var distance := rng.randf_range(3.0, 6.0)
	while distance < box.size[along] - 2.5:
		var middle := box.get_center()
		middle[along] = box.position[along] + distance
		var lane := 0.0 if width < 6.0 else width * .25 * (-1 if rng.randi() % 2 else 1)
		middle[across] += lane + rng.randf_range(-.86, .86)
		middle.y = box.end.y + .006
		var radius := Vector3.ZERO
		radius[along] = rng.randf_range(1.18, 2.06)
		radius[across] = rng.randf_range(.62, .94)
		var pool := AABB(middle - radius, radius * 2.0)
		pools.append(pool)
		var first := _cell(pool.position)
		var last := _cell(pool.end)
		for x in range(first.x, last.x + 1):
			for z in range(first.y, last.y + 1):
				var key := Vector2i(x,z)
				if not cells.has(key):
					cells[key] = []
				cells[key].append(pool)
		distance += rng.randf_range(10.0, 19.0)

func build() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = plane
	batch.instance_count = pools.size()
	for i in pools.size():
		var pool := pools[i]
		var scale3 := Vector3(pool.size.x, 1.0, pool.size.z)
		batch.set_instance_transform(i, Transform3D(Basis.from_scale(scale3), pool.get_center()))
	multimesh = batch

func update_weather(wet: float, snow: float, rain: float) -> void:
	if last_weather == Vector3(wet, snow, rain):
		return
	last_weather = Vector3(wet, snow, rain)
	fill = smoothstep(.08, .83, wet) * (1.0 - smoothstep(.01, .22, snow))
	visible = fill > .01
	finish.set_shader_parameter("fill", fill)
	finish.set_shader_parameter("rain", rain)

func _cell(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x / GRID), floori(point.z / GRID))

func _inside(point: Vector3, pool: AABB) -> bool:
	var d := point - pool.get_center()
	var uv := Vector2(d.x / pool.size.x, d.z / pool.size.z)
	return uv.length_squared() < RADIUS_SQUARED * fill * fill

func underfoot(point: Vector3) -> bool:
	if fill < .18:
		return false
	var key := _cell(point)
	if cells.has(key):
		for pool: AABB in cells[key]:
			if absf(point.y - pool.position.y) < .1 and _inside(point, pool):
				return true
	return false

func drive(previous: Transform3D, current: Transform3D, wheels: Array[Node3D], delta: float,
		trailer: Trailer = null, previous_hitch := Transform3D.IDENTITY, narrow := false) -> bool:
	cooldown = maxf(0.0, cooldown - delta)
	if fill < .18 or cooldown > 0 or delta <= 0 or previous.origin.distance_squared_to(current.origin) > 144.0:
		return false
	if _wheel_splash(previous, current, wheels, delta, current.origin.y, false, narrow):
		return true
	if trailer and previous_hitch != Transform3D.IDENTITY:
		# The hitch pivot is above the road and rotates independently of the tractor.
		return _wheel_splash(previous_hitch, trailer.hitch.global_transform, trailer.wheels, delta, current.origin.y)
	return false

func traffic(city: Node3D, listener: Vector3, playing: bool, delta: float, loss_db := 0.0) -> void:
	if street_loss_db != loss_db:
		for sound in passing_sounds:
			if sound.playing:
				sound.volume_db += street_loss_db - loss_db
		street_loss_db = loss_db
	if not playing or fill < .18 or delta <= 0:
		if not previous_traffic.is_empty():
			previous_traffic.clear()
		if not playing:
			for sound in passing_sounds:
				if sound.playing:
					sound.stop()
		traffic_cooldown = 0.0
		return
	traffic_cooldown = maxf(0.0, traffic_cooldown - delta)
	_track_vehicles(city.traffic_data, listener, delta)
	_track_vehicles(city.tram.road_cars, listener, delta)
	var old := previous_traffic
	previous_traffic = next_traffic
	next_traffic = old
	next_traffic.clear()

func _track_vehicles(vehicles: Array[Dictionary], listener: Vector3, delta: float) -> void:
	for item in vehicles:
		var actor: Node3D = item.actor
		if actor.global_position.distance_squared_to(listener) > 30.0 * 30.0 or not actor.is_visible_in_tree():
			continue
		var id := actor.get_instance_id()
		var current := actor.global_transform
		next_traffic[id] = current
		if traffic_cooldown > 0.0 or not previous_traffic.has(id) or not item.has("wheels"):
			continue
		var previous: Transform3D = previous_traffic[id]
		if previous.origin.distance_squared_to(current.origin) > 144.0:
			continue
		var narrow := item.has("scooter") or item.get("pedals") != null
		if _wheel_splash(previous, current, item.wheels, delta, current.origin.y, true, narrow):
			traffic_cooldown = .26

func _passing_splash(point: Vector3, gain: float, pitch: float) -> void:
	var source: AudioStreamPlayer3D
	for sound in passing_sounds:
		if not sound.playing:
			source = sound
			break
	if not source:
		if passing_sounds.size() >= 2:
			return
		source = AudioStreamPlayer3D.new()
		source.stream = SPLASH
		source.bus = player.bus
		source.max_distance = 24.0
		add_child(source)
		passing_sounds.append(source)
	source.global_position = point
	source.volume_db = gain - 9.0 - street_loss_db
	source.pitch_scale = pitch
	source.play()

func _wheel_splash(previous: Transform3D, current: Transform3D, wheels: Array[Node3D], delta: float, road_y: float, passing := false, narrow := false) -> bool:
	if previous == current:
		return false
	var inverse := current.affine_inverse()
	for wheel in wheels:
		if wheel.has_meta("equipment_wheel"):
			continue
		var end := wheel.global_position
		var start := previous * (inverse * end)
		var travel := start.distance_to(end)
		if travel < delta * .65 or travel > 12.0:
			continue
		var low := start.min(end)
		var high := start.max(end)
		var first := _cell(low)
		var last := _cell(high)
		for x in range(first.x, last.x + 1):
			for z in range(first.y, last.y + 1):
				var nearby: Variant = cells.get(Vector2i(x, z))
				if nearby == null:
					continue
				for pool: AABB in nearby:
					if absf(road_y - pool.position.y) > .25:
						continue
					# The ellipse stays inside the pool even at full fill.
					if high.x < pool.position.x or low.x > pool.end.x or high.z < pool.position.z or low.z > pool.end.z:
						continue
					var t := _contact_fraction(start, end, pool)
					if t < 0:
						continue
					var strength := smoothstep(.65, 17.0, travel / delta)
					var gain := lerpf(-15.0, -2.0, strength) + linear_to_db(fill)
					var pitch := lerpf(.84, 1.19, strength) + sin(pool.position.x + pool.position.z) * .06
					if narrow:
						gain -= 5.0
						pitch *= 1.32
					if passing:
						var point := start.lerp(end, t)
						point.y = pool.position.y
						_passing_splash(point, gain, pitch)
						return true
					player.volume_db = gain
					player.pitch_scale = pitch
					player.play()
					cooldown = .26
					return true
	return false

func _contact_fraction(start: Vector3, end: Vector3, pool: AABB) -> float:
	# Normalize the ellipse to a circle and sweep the full wheel path.
	var center := pool.get_center()
	var axes := Vector2(pool.size.x, pool.size.z)
	var from_uv := Vector2(start.x - center.x, start.z - center.z) / axes
	var radius_sq := RADIUS_SQUARED * fill * fill
	if from_uv.length_squared() < radius_sq:
		return -1.0
	var motion := Vector2(end.x - start.x, end.z - start.z) / axes
	var length_sq := motion.length_squared()
	if length_sq == 0.0:
		return -1.0
	var t := clampf(-from_uv.dot(motion) / length_sq, 0.0, 1.0)
	if (from_uv + motion * t).length_squared() >= radius_sq:
		return -1.0
	return t
