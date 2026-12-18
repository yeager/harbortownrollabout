extends Node3D
## A short, repeatable rescue offered while driving the police boat.

const TITLE := "The runaway rubber duck"
const SEARCH := "Sail close to the big duck."
const TOW := "Bring the duck back to the police landing."
const DONE := "Quack! The duck family is home."
const START := Vector3(69, -.94, 88)
enum Stage { READY, SEARCHING, TOWING, HOME }

var stage := Stage.READY
var duck: Node3D
var ducklings: Array[Node3D] = []
var towline: MeshInstance3D
var quack: AudioStreamPlayer3D
var clock := 0.0

func start() -> void:
	if not is_instance_valid(duck):
		duck = _make_duck(1.0)
		for index in 3:
			ducklings.append(_make_duck(.27))
		towline = MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = .023
		cylinder.bottom_radius = .023
		cylinder.height = 1.0
		towline.mesh = cylinder
		towline.material_override = _finish(Color("#eacba0"))
		add_child(towline)
		quack = AudioStreamPlayer3D.new()
		quack.bus = &"Traffic and radio"
		quack.max_distance = 42.0
		quack.volume_db = -16.0
		duck.add_child(quack)
	quack.stop()
	stage = Stage.SEARCHING
	clock = 0.0
	duck.position = START
	duck.rotation = Vector3.ZERO
	show()
	towline.hide()
	for little in ducklings:
		little.hide()

func reset() -> void:
	if quack:
		quack.stop()
	stage = Stage.READY
	hide()

func instruction() -> String:
	match stage:
		Stage.SEARCHING: return SEARCH
		Stage.TOWING: return TOW
	return ""

func target() -> Vector3:
	return START if stage == Stage.SEARCHING else Vector3.INF

func advance(city: Node3D, delta: float) -> void:
	if stage == Stage.READY:
		return
	clock += delta
	var skiff: Node3D = city.launch
	var aboard: bool = city.boating and city.police_boating
	var completed := false
	if stage == Stage.SEARCHING and aboard and _horizontal_distance(duck.position, skiff.position) < 7.0:
		stage = Stage.TOWING
		for little in ducklings:
			little.position = duck.position
			little.show()
		quack.stream = preload("res://audio/duck_found.wav")
		quack.play()
		city.phone.receive(TOW)
		city._refresh_dispatch()
	elif stage == Stage.TOWING and aboard:
		var behind := skiff.to_global(Vector3(0, 0, 6.0))
		behind.x = clampf(behind.x, 54.0 if behind.z >= 84.0 else city.LAUNCH_CHANNEL.position.x, 79.0)
		behind.z = clampf(behind.z, city.LAUNCH_CHANNEL.position.y, city.LAUNCH_CHANNEL.end.y)
		duck.position.x = move_toward(duck.position.x, behind.x, delta * 11.0)
		duck.position.z = move_toward(duck.position.z, behind.z, delta * 11.0)
		duck.rotation.y = lerp_angle(duck.rotation.y, skiff.rotation.y, 1.0 - exp(-3.0 * delta))
		completed = city._launch_at_berth() and _horizontal_distance(duck.position, skiff.position) < 8.5
	if completed:
		stage = Stage.HOME
		city.police_boat_lights_on = true
		city._update_emergency_lights()
		quack.stream = preload("res://audio/duck_home.wav")
		quack.play()
		city.phone.receive(DONE)
		city.message = tr(DONE)
		city.message_timer = 8.0
		city._refresh_dispatch()
	_float_on_water(city, duck, 0.0)
	for index in ducklings.size():
		var little := ducklings[index]
		if not little.visible:
			continue
		var row := duck.to_global(Vector3((index - 1) * .85, 0, 2.0 + index * .75))
		row.x = minf(row.x, 79.0)
		little.position.x = lerpf(little.position.x, row.x, 1.0 - exp(-4.0 * delta))
		little.position.z = lerpf(little.position.z, row.z, 1.0 - exp(-4.0 * delta))
		little.rotation.y = duck.rotation.y
		_float_on_water(city, little, float(index + 1))
	towline.visible = stage == Stage.TOWING and aboard
	if towline.visible:
		var stern := skiff.to_global(Vector3(0, .35, 4.1))
		var bow := duck.to_global(Vector3(0, .40, -1.0))
		var line := bow - stern
		if line.length_squared() > .001:
			towline.position = (stern + bow) * .5
			towline.basis = Basis(Quaternion(Vector3.UP, line.normalized())).scaled_local(Vector3(1, line.length(), 1))

func _float_on_water(city: Node3D, model: Node3D, offset: float) -> void:
	var wave: Vector3 = city.boat_wakes.surface(model.position).rotated(Vector3.UP, -model.rotation.y)
	model.position.y = START.y + sin(clock * 2.5 + offset) * .065 + clampf(wave.y, -.20, .20)
	# Keep the toys upright when several wakes overlap.
	var lean := Vector2(-wave.z, wave.x).limit_length(.75) * .45
	model.rotation.x = lean.x
	model.rotation.z = lean.y

func _horizontal_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _make_duck(size: float) -> Node3D:
	var toy := Node3D.new()
	add_child(toy)
	toy.scale = Vector3.ONE * size
	var yellow := _finish(Color("#ffcf29"))
	var wing := _finish(Color("#f4ac17"))
	var orange := _finish(Color("#ff751b"))
	var black := _finish(Color("#291b26"))
	var white := _finish(Color("#fff7dd"))
	_oval(toy, Vector3(0, .38, .20), Vector3(1.90, 1.18, 2.70), yellow)
	_oval(toy, Vector3(0, 1.06, -.66), Vector3(1.17, 1.31, 1.25), yellow)
	_oval(toy, Vector3(0, 1.0, -1.23), Vector3(.90, .28, .68), orange)
	_oval(toy, Vector3(0, .66, 1.24), Vector3(.97, .67, .72), yellow)
	for side in [-1, 1]:
		_oval(toy, Vector3(side * .75, .48, .29), Vector3(.48, .60, 1.43), wing)
		_oval(toy, Vector3(side * .37, 1.30, -.98), Vector3(.25, .27, .23), white)
		_oval(toy, Vector3(side * .415, 1.29, -1.05), Vector3(.13, .16, .14), black)
	return toy

func _oval(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radial_segments = 24
	shape.rings = 12
	part.mesh = shape
	part.material_override = material
	part.position = at
	part.scale = dimensions
	parent.add_child(part)

func _finish(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .42
	return material
