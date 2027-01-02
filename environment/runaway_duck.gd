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
var toy_mesh := _rubber_mesh()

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
	var shell := MeshInstance3D.new()
	shell.name = "Rubber shell"
	shell.mesh = toy_mesh
	# Face the towboat and retain the original waterline and beam.
	shell.rotation.y = PI / 2
	shell.scale = Vector3(6, 5.4, 6.7)
	shell.position = Vector3(0, -.21, .32)
	toy.add_child(shell)
	return toy

func _rubber_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var yellow := Color("#ffcf29")
	# Horizontal sections in mm (height, lengthwise centre, half length, half width).
	_rings(surface, yellow, 24, [
		Vector4(0,0,95,71), Vector4(5,0,130,92), Vector4(21,0,162,112),
		Vector4(57,6,200,129), Vector4(81,8,212,133), Vector4(100,9,215,134),
		Vector4(120,10,212,132), Vector4(140,12,200,125),
		Vector4(162,14,177,111), Vector4(181,54,132,91), Vector4(195,104,75,68)])
	_rings(surface, yellow, 32, [
		Vector4(149,130,47,45), Vector4(177,130,79,77), Vector4(213,130,103,99),
		Vector4(246,130,110,105), Vector4(279,130,105,100), Vector4(295,130,99,94), Vector4(310,130,91,87),
		Vector4(323,130,81,77), Vector4(334,130,68,65), Vector4(350,130,41,39), Vector4(357,130,14,13)])
	_rings(surface, yellow, 16, [
		Vector4(99,-148,40,52), Vector4(140,-164,48,68), Vector4(168,-178,37,51),
		Vector4(193,-195,20,34), Vector4(206,-205,8,17), Vector4(209,-205,3,7)])
	_rings(surface, Color("#ff7919"), 20, [
		Vector4(205,241,26,38), Vector4(212,249,50,59), Vector4(224,252,62,70),
		Vector4(229,250,51,63), Vector4(234,256,61,73), Vector4(244,247,51,61),
		Vector4(256,224,29,42), Vector4(259,219,16,24)])
	for side in [-1, 1]:
		_rings(surface, Color("#f9b520"), 24, [
			Vector4(61,-14,38,12), Vector4(73,-18,76,25), Vector4(85,-22,96,31),
			Vector4(99,-27,107,34), Vector4(110,-34,110,34),
			Vector4(120,-41,109,32), Vector4(131,-47,104,29), Vector4(139,-53,90,25), Vector4(146,-60,71,21), Vector4(151,-67,46,16),
			Vector4(154,-78,19,7)], side * 111)
		_rings(surface, Color("#241d28"), 14, [
			Vector4(257,189,6,6), Vector4(264,189,15,15), Vector4(275,189,19,19),
			Vector4(286,189,15,15), Vector4(293,189,6,6)], side * 82)
		_rings(surface, Color("#fff9e6"), 10, [
			Vector4(277,196,3,3), Vector4(282,196,6,6), Vector4(287,196,3,3)], side * 97)
	surface.index()
	surface.generate_normals()
	var rubber := _finish(Color.WHITE)
	rubber.vertex_color_use_as_albedo = true
	rubber.vertex_color_is_srgb = true
	surface.set_material(rubber)
	return surface.commit()

func _rings(surface: SurfaceTool, color: Color, sides: int, sections: Array, offset_z := 0) -> void:
	surface.set_color(color)
	var previous := PackedVector3Array()
	for section: Vector4 in sections:
		var ring := PackedVector3Array()
		for i in sides:
			var angle := TAU * i / sides
			ring.append(Vector3(section.y + section.z*cos(angle), section.x,
					offset_z + section.w*sin(angle)) * .001)
		if previous.is_empty():
			for i in range(1, sides-1):
				for point in [ring[0], ring[i+1], ring[i]]:
					surface.add_vertex(point)
		else:
			for i in sides:
				var j := (i+1) % sides
				for point in [previous[i], previous[j], ring[i], ring[i], previous[j], ring[j]]:
					surface.add_vertex(point)
		previous = ring
	for i in range(1, sides-1):
		for point in [previous[0], previous[i], previous[i+1]]:
			surface.add_vertex(point)

func _finish(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .42
	return material
