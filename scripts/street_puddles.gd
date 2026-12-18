extends MultiMeshInstance3D

const Trailer := preload("res://vehicles/semitrailer.gd")

# One instanced draw for all low spots. Collision uses the same ellipse centres
# and axes as the planes, just inside the uneven waterline.
const GRID := 8.0
const SPLASH = preload("res://audio/tyre_puddle.wav")
var pools: Array[AABB] = []
var cells := {}
var fill := 0.0
var player := AudioStreamPlayer.new()
var cooldown := 0.0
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
	return uv.length_squared() < .18 * fill * fill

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
		trailer: Trailer = null, previous_hitch := Transform3D.IDENTITY) -> bool:
	cooldown = maxf(0.0, cooldown - delta)
	if fill < .18 or cooldown > 0 or delta <= 0 or previous.origin.distance_squared_to(current.origin) > 144.0:
		return false
	if _wheel_splash(previous, current, wheels, delta, current.origin.y):
		return true
	if trailer and previous_hitch != Transform3D.IDENTITY:
		# The hitch pivot is above the road and rotates independently of the tractor.
		return _wheel_splash(previous_hitch, trailer.hitch.global_transform, trailer.wheels, delta, current.origin.y)
	return false

func _wheel_splash(previous: Transform3D, current: Transform3D, wheels: Array[Node3D], delta: float, road_y: float) -> bool:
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
		var steps := ceili(travel / (.7 * fill))
		for step in range(1, steps + 1):
			var point := start.lerp(end, float(step) / steps)
			var key := _cell(point)
			if not cells.has(key):
				continue
			for pool: AABB in cells[key]:
				if absf(road_y - pool.position.y) > .25:
					continue
				if _inside(point, pool) and not _inside(start, pool):
					var strength := smoothstep(.65, 17.0, travel / delta)
					player.volume_db = lerpf(-15.0, -2.0, strength) + linear_to_db(fill)
					player.pitch_scale = lerpf(.84, 1.19, strength) + sin(pool.position.x + pool.position.z) * .06
					player.play()
					cooldown = .26
					return true
	return false
