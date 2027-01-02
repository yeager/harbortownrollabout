extends Node3D
## A repeatable delivery on the civilian motorboat.

const TITLE := "The great duck launch"
const PICKUP := "Pick up 1,000 rubber ducks at the police landing."
const RELEASE := "Take the ducks to the buoy and stop to release them."
const DONE := "All 1,000 ducks are afloat!"
const BUOY := Vector3(69, -.94, 90)
const COUNT := 1000
enum Stage { READY, COLLECT, CARRY, POUR, AFLOAT }
var stage := Stage.READY
var elapsed := 0.0
var marker: MeshInstance3D
var flock: MultiMeshInstance3D
var sound: AudioStreamPlayer3D

func active() -> bool:
	return stage in [Stage.COLLECT, Stage.CARRY, Stage.POUR]

func instruction() -> String:
	return PICKUP if stage == Stage.COLLECT else RELEASE

func target(city: Node3D) -> Vector3:
	# Leave room for the moored police boat.
	return city.POLICE_BOAT_BERTH + Vector3.LEFT * 5 if stage == Stage.COLLECT else BUOY

func reset() -> void:
	stage = Stage.READY
	if marker:
		marker.hide()
		sound.stop()
	if flock:
		flock.hide()

func start(city: Node3D) -> void:
	reset()
	if not marker:
		marker = MeshInstance3D.new()
		var buoy := CapsuleMesh.new()
		buoy.radius = .34
		buoy.height = 1.65
		buoy.material = city.runaway_duck._finish(Color("#ff5023"))
		marker.mesh = buoy
		add_child(marker)
		sound = AudioStreamPlayer3D.new()
		sound.bus = &"Traffic and radio"
		sound.volume_db = -12
		add_child(sound)
	stage = Stage.COLLECT
	marker.position = target(city)
	marker.show()
	city.phone.receive(PICKUP)

func advance(city: Node3D, delta: float) -> void:
	if city.paused:
		return
	if stage in [Stage.POUR, Stage.AFLOAT]:
		# Move the shared surface without updating a thousand instance transforms.
		elapsed += delta
		flock.position.y = BUOY.y + .018 * sin(elapsed * 2.3)
		flock.rotation.x = .002 * sin(elapsed * 1.7)
		if stage == Stage.AFLOAT:
			return
	if stage != Stage.POUR and (not active() or not city.boating or city.police_boating):
		return
	if stage == Stage.POUR:
		var amount := mini(COUNT, int(elapsed * 200))
		flock.multimesh.visible_instance_count = amount
		if amount == COUNT:
			stage = Stage.AFLOAT
			sound.position = BUOY
			sound.stream = preload("res://audio/duck_home.wav")
			sound.play()
			city.phone.receive(DONE)
			city.message = tr(DONE)
			city.message_timer = 8.0
			city._refresh_dispatch()
		return
	if city.launch.position.distance_to(target(city)) > 5.0 or absf(city.launch_speed) > 1.0:
		return
	if stage == Stage.COLLECT:
		stage = Stage.CARRY
		sound.position = marker.position
		sound.stream = preload("res://audio/duck_found.wav")
		sound.play()
		marker.position = BUOY
		city.phone.receive(RELEASE)
		city._refresh_dispatch()
		return
	stage = Stage.POUR
	elapsed = 0.0
	marker.hide()
	if not flock:
		_build_flock(city.runaway_duck)
	var layout := _layout(city._launch_footprint(city.launch.position, city.launch.rotation.y))
	for index in layout.size():
		flock.multimesh.set_instance_transform(index, layout[index])
	flock.multimesh.visible_instance_count = 0
	flock.show()

func _build_flock(toy: Node3D) -> void:
	# Use the rescue toy's profile at a lower resolution for the mass release.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yellow := Color("#ffcf29")
	toy._rings(surface, yellow, 10, [Vector4(0,0,120,88), Vector4(80,0,215,134),
			Vector4(140,12,190,115), Vector4(185,65,108,66)])
	toy._rings(surface, yellow, 8, [Vector4(150,130,48,45), Vector4(220,130,104,101),
			Vector4(295,130,99,94), Vector4(345,130,50,48), Vector4(357,130,12,12)])
	toy._rings(surface, Color("#ff7919"), 6, [Vector4(205,241,26,38),
			Vector4(227,252,62,70), Vector4(252,224,29,42)])
	for side in [-1, 1]:
		toy._rings(surface, Color("#201913"), 5, [Vector4(255,195,5,5),
				Vector4(275,195,19,17), Vector4(295,195,5,5)], side * 79)
	surface.index()
	surface.generate_normals()
	var arrays := surface.commit_to_arrays()
	# Once even the nearest toys are small on screen, keep the body, head
	# and orange bill in a second index buffer on the same surface.
	var distant := SurfaceTool.new()
	distant.begin(Mesh.PRIMITIVE_TRIANGLES)
	toy._rings(distant, yellow, 8, [Vector4(0,0,125,94), Vector4(87,0,218,139),
			Vector4(170,38,151,87)])
	toy._rings(distant, yellow, 8, [Vector4(151,130,70,65), Vector4(249,130,119,113),
			Vector4(350,130,55,51)])
	toy._rings(distant, Color("#ff7919"), 4, [Vector4(205,241,29,44),
			Vector4(227,252,62,70), Vector4(252,224,29,42)])
	distant.index()
	distant.generate_normals()
	var coarse := distant.commit_to_arrays()
	var indices: PackedInt32Array = coarse[Mesh.ARRAY_INDEX]
	var offset: int = arrays[Mesh.ARRAY_VERTEX].size()
	for i in indices.size():
		indices[i] += offset
	for channel in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
		arrays[channel].append_array(coarse[channel])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.025: indices})
	mesh.surface_set_material(0, toy.toy_mesh.surface_get_material(0))
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = COUNT
	flock = MultiMeshInstance3D.new()
	flock.multimesh = batch
	flock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flock.visibility_range_end = 105
	flock.position = BUOY
	add_child(flock)

func _layout(hull: Rect2) -> Array[Transform3D]:
	var transforms: Array[Transform3D] = []
	var clearance := hull.grow(.25)
	# Leave occasional gaps and vary headings without consuming the city's RNG.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7423
	var skipped := 0
	var candidate := 0
	while transforms.size() < COUNT:
		candidate += 1
		var angle := candidate * 2.39996323
		var radius := sqrt(float(candidate)) * .265
		var point := Vector2.from_angle(angle) * radius
		point += Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(.025, .071)
		point.x += .38 * sin(point.y * .64)
		if clearance.has_point(Vector2(BUOY.x, BUOY.z) + point):
			continue
		if skipped < 55 and rng.randf() < .06:
			skipped += 1
			continue
		var pose := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(.50, .60))
		var origin := Vector3(point.x, -.035, point.y)
		transforms.append(Transform3D(pose, origin))
	return transforms
