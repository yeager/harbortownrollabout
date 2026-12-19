extends Node3D
## A replayable, untimed straight course inside the monster arena.

const TITLE := "Cushion party"
const DRIVE := "Drive through the cushion stacks and up the ramp!"
const JUMP := "Here comes the giant sofa!"
const DONE := "Poof! You landed on the sofa!"
const ROWS := [-615.0, -605.0, -595.0]
const LANE := 7.0
const CREST := -575.0
const LANDING := -566.0

var active := false
var flight := 0.0
var rows_hit := 0
var ground := 0.0
var sofa: Node3D
var poof: AudioStreamPlayer3D
var row_hits: Array[AudioStreamPlayer3D] = []
var launch := Vector3.ZERO
var stacks: Array[Node3D] = []
var scattered: Array[Dictionary] = []

func reset() -> void:
	active = false
	flight = 0.0
	rows_hit = 0
	scattered.clear()
	for child in get_children():
		remove_child(child)
		child.queue_free()
	stacks.clear()
	row_hits.clear()

func start(city: Node3D) -> void:
	reset()
	ground = city._surface_height(-625.0, LANE)
	active = true
	city.ambulance.global_position = Vector3(-625, ground, LANE)
	city.ambulance.rotation.y = -PI / 2.0
	city.speed = 0.0
	city.bridge_jump_left = 0.0
	var colors := [Color("#ffb75f"), Color("#ed759c"), Color("#79cfba")]
	for index in ROWS.size():
		var stack := Node3D.new()
		add_child(stack)
		stacks.append(stack)
		for height in 3:
			for column in 3:
				_pillow(stack, Vector3(.9, .56, 1.65),
					Vector3(ROWS[index], ground + .3 + height * .48, LANE + (column - 1) * 1.56),
					colors[(index + height + column) % colors.size()])
	var ramp: MeshInstance3D = city._make_box("Cushion ramp", Vector3(sqrt(101.44), .18, 5.6),
		Vector3(CREST - 5, ground + .51, LANE), Color("#5d4887"), false, self)
	ramp.rotation.z = atan(.12)
	for index in 5:
		var lengthwise := -3.2 + index * 1.5
		city._make_box("Ramp grip stripe", Vector3(.12, .02, 5.0), Vector3(lengthwise, .1, 0), Color("#f9c971"), false, ramp)
	sofa = Node3D.new()
	add_child(sofa)
	sofa.position = Vector3(LANDING, ground, LANE)
	var fabric := Color("#b54b36")
	_pillow(sofa, Vector3(8.7, 1.30, 9.8), Vector3(0, .51, 0), fabric)
	_pillow(sofa, Vector3(1.7, 3.65, 9.8), Vector3(3.55, 1.65, 0), fabric)
	for side in [-1, 1]:
		_pillow(sofa, Vector3(8.7, 1.94, 1.45), Vector3(0, 1.13, side * 4.12), fabric)
	for index in 3:
		_pillow(sofa, Vector3(6.7, .54, 2.22), Vector3(-.69, .99, (index - 1) * 2.17), Color("#ef8b62"))
	poof = AudioStreamPlayer3D.new()
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(8820)
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	var noise := 0.0
	for index in 4410:
		var time := float(index) / wave.mix_rate
		noise = lerpf(noise, rng.randf_range(-1, 1), .16)
		var sample := (noise + sin(TAU * (89.0 - 165.0 * time) * time) * .54)
		samples.encode_s16(index * 2, int(sample * 16000 * minf(time * 180.0, 1.0) * exp(-20.0 * time)))
	wave.data = samples
	poof.stream = wave
	poof.bus = &"Traffic and radio"
	poof.volume_db = -6.0
	sofa.add_child(poof)
	for index in ROWS.size():
		var hit := AudioStreamPlayer3D.new()
		hit.stream = wave
		hit.bus = poof.bus
		hit.position = Vector3(ROWS[index], ground + .8, LANE)
		hit.pitch_scale = [1.32, 1.14, 1.24][index]
		hit.max_distance = 32.0
		add_child(hit)
		row_hits.append(hit)

func surface_at(x: float, z: float) -> float:
	if is_instance_valid(sofa) and sofa.get_parent() == self and absf(z - LANE) < 3.25 and absf(x - LANDING) < 3.4:
		return ground + 1.24
	if not active:
		return -INF
	if absf(z - LANE) < 2.8 and x >= CREST - 10.0 and x <= CREST:
		return ground + (x - CREST + 10.0) * .12
	return -INF

func advance(city: Node3D, delta: float, previous: Vector3) -> void:
	for cushion in scattered:
		var pillow: Node3D = cushion.pillow
		var velocity: Vector3 = cushion.velocity
		if pillow.position.y <= ground + .26 and velocity.y < 0:
			pillow.position.y = ground + .26
			continue
		pillow.position += velocity * delta
		pillow.rotate_z(cushion.spin * delta)
		cushion.velocity = velocity + Vector3.DOWN * 9.8 * delta
	if not active:
		return
	if flight > 0.0:
		flight += delta
		var progress := minf(flight / 1.05, 1.0)
		var point := launch.lerp(Vector3(LANDING, ground + 1.24, LANE), progress)
		point.y += sin(PI * progress) * 2.0
		city.ambulance.global_position = point
		var model: Node3D = city.vehicle_model
		var level: Basis = model.get_meta("monster_level", model.basis)
		model.basis = level * Basis(Vector3.RIGHT, -.16 * cos(PI * progress) * (1.0 - progress))
		for wheel: Node3D in city.player_wheels:
			wheel.position = wheel.get_meta("monster_rest", wheel.position)
		city._pose_monster_axles(model, city.player_wheels)
		city.road_driver_mount.basis = model.basis * Basis(Vector3.UP, PI)
		if progress >= 1.0:
			flight = 0.0
			active = false
			poof.play()
			var bounce := create_tween()
			bounce.tween_property(sofa, "scale:y", .93, .12)
			bounce.tween_property(sofa, "scale:y", 1.0, .26).set_trans(Tween.TRANS_ELASTIC)
			city.phone.receive(DONE)
			city.message = tr(DONE)
			city.message_timer = 4.0
			city._refresh_ui()
		return
	var position_now: Vector3 = city.ambulance.global_position
	if absf(position_now.z - LANE) > 2.6:
		return
	for index in ROWS.size():
		if not stacks[index].has_meta("hit") and minf(previous.x, position_now.x) - 1.7 <= ROWS[index] and maxf(previous.x, position_now.x) + 1.7 >= ROWS[index]:
			stacks[index].set_meta("hit", true)
			var hit := row_hits[index]
			hit.volume_db = lerpf(-18.0, -8.0, clampf(absf(city.speed) / 18.0, 0.0, 1.0))
			hit.play()
			rows_hit += 1
			var pieces := stacks[index].get_children()
			for part in pieces.size():
				scattered.append({"pillow": pieces[part],
					"velocity": Vector3(clampf(absf(city.speed) * .4, 1.0, 5.0), 2.5 + part * .16, float(part % 3 - 1) * 3.0),
					"spin": 1.5 + part * .4})
	if rows_hit == ROWS.size() and previous.x < CREST and position_now.x >= CREST:
		launch = Vector3(CREST, ground + 1.20, position_now.z)
		flight = .001
		city.speed = 0.0
		city.bridge_jump_left = 0.0
		city.ambulance.rotation.y = -PI / 2.0

func _pillow(parent: Node3D, size: Vector3, point: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var arrays := mesh.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	# Squared-off upholstery with continuous shading around the edges.
	for index in vertices.size():
		var direction := vertices[index] * 2.0
		var squared := direction / maxf(pow(pow(absf(direction.x), 6) + pow(absf(direction.y), 6) + pow(absf(direction.z), 6), 1.0 / 6.0), .001)
		vertices[index] = squared * size * .5
		normals[index] = (squared.sign() * Vector3(pow(absf(squared.x), 5), pow(absf(squared.y), 5), pow(absf(squared.z), 5)) / size).normalized()
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	var plush := ArrayMesh.new()
	plush.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	instance.mesh = plush
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .93
	instance.material_override = material
	parent.add_child(instance)
	instance.position = point
