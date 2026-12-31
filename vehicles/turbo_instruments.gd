extends RefCounted
## Model X increases to the driver's left. The dial faces look toward -Z.

const PRINT := preload("res://art/turbo_dials.svg")
const POINTER := preload("res://vehicles/turbo_pointer.obj")
const SHIFT_SPEEDS := [65.0, 115.0, 177.0, 260.0]
var speedometer: MeshInstance3D
var tachometer: MeshInstance3D
var oil: MeshInstance3D
var boost: MeshInstance3D
var hour: MeshInstance3D
var minute: MeshInstance3D
var last_input := Vector2.INF

func fit(model: Node3D) -> bool:
	var faces := model.find_children("Turbo gauge face*", "MeshInstance3D", true, false)
	var rings := model.find_children("Turbo gauge bezel*", "MeshInstance3D", true, false)
	if faces.size() != 5 or rings.size() != 5:
		return false
	faces.sort_custom(func(a: Node3D, b: Node3D): return a.position.x > b.position.x)
	rings.sort_custom(func(a: Node3D, b: Node3D): return a.position.x > b.position.x)
	var panel: Node3D = faces[0].get_parent()
	var hood := MeshInstance3D.new()
	hood.name = "Padded instrument hood"
	hood.mesh = preload("res://vehicles/turbo_binnacle.obj")
	hood.position.x = .33
	var vinyl := StandardMaterial3D.new()
	vinyl.albedo_color = Color("#242325")
	vinyl.roughness = .82
	hood.material_override = vinyl
	panel.add_child(hood)
	# Raise the centre dials above the rim at the existing driving eye point.
	for i in 5:
		var height: float = [.895, .913, .926, .913, .895][i]
		faces[i].position.y = height
		rings[i].position.y = height
	for pattern in ["Turbo dial tick*", "Turbo analog needle*"]:
		for part in panel.find_children(pattern, "GeometryInstance3D", false, false):
			part.free()

	var ink := StandardMaterial3D.new()
	ink.albedo_texture = PRINT
	ink.roughness = .86
	ink.emission_enabled = true
	ink.emission_texture = PRINT
	ink.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	ink.emission = Color.WHITE
	ink.emission_energy_multiplier = .25
	var orange := StandardMaterial3D.new()
	orange.albedo_color = Color("#ff5229")
	orange.emission_enabled = true
	orange.emission = Color("#ff3913")
	orange.emission_energy_multiplier = .45
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(ink)
	for i in faces.size():
		var face := faces[i] as MeshInstance3D
		var radius := face.get_aabb().size.x * .495
		var centre := face.position - Vector3.BACK * (face.get_aabb().size.y * .5 + .00025)
		# The side wall reaches into the bezel. Sample the plain margin of the
		# same tile so the five printed faces and rims need only one surface.
		for j in 40:
			var a := Vector2.from_angle(j * TAU / 40)
			var b := Vector2.from_angle((j + 1) * TAU / 40)
			for xy: Vector2 in [Vector2.ZERO, a, b]:
				surface.set_uv(Vector2((i + .5 - xy.x * .5) / 5.0, .5 - xy.y * .5))
				surface.set_normal(Vector3.FORWARD)
				surface.add_vertex(centre + Vector3(xy.x, xy.y, 0) * radius)
			surface.set_uv(Vector2((i + .03) / 5.0, .03))
			for corner in [0, 2, 1, 1, 2, 3]:
				var xy := a if corner % 2 == 0 else b
				surface.set_normal(Vector3(xy.x, xy.y, 0))
				surface.add_vertex(centre + Vector3(xy.x * radius, xy.y * radius, .017 if corner >= 2 else 0.0))
		face.free()
		var pin := centre + Vector3.FORWARD * .001
		match i:
			0:
				# This car has no fuel simulation. Keep a fixed three-quarter tank.
				var fuel := _pointer(panel, orange, "Fuel", pin, radius * .85)
				fuel.rotation_degrees.z = 37.5
			1:
				oil = _pointer(panel, orange, "Oil pressure", pin, radius * .85)
			2:
				tachometer = _pointer(panel, orange, "Tachometer", pin, radius * .89)
				boost = _pointer(panel, orange, "Boost", pin + Vector3.DOWN * radius * 145 / 192, radius * .25)
			3:
				speedometer = _pointer(panel, orange, "Speed", pin, radius * .88)
			4:
				hour = _pointer(panel, orange, "Hour", pin, radius * .49)
				minute = _pointer(panel, orange, "Minute", pin + Vector3.FORWARD * .001, radius * .85)
	var print_layer := MeshInstance3D.new()
	print_layer.name = "Turbo dial printing"
	surface.index()
	print_layer.mesh = surface.commit()
	print_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	panel.add_child(print_layer)
	update(0.0, 0.0)
	return true

func _pointer(panel: Node3D, finish: Material, label: String, pin: Vector3, length_m: float) -> MeshInstance3D:
	var pointer := MeshInstance3D.new()
	pointer.name = label + " pointer"
	pointer.mesh = POINTER
	pointer.material_override = finish
	pointer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pointer.position = pin
	pointer.scale = Vector3(minf(.046, length_m * 1.45), length_m, .03)
	panel.add_child(pointer)
	return pointer

func set_clock(hours: float) -> void:
	hour.rotation.z = hours * TAU / 12
	minute.rotation.z = fposmod(hours, 1.0) * TAU

func update(kmh: float, throttle: float) -> void:
	var pace := absf(kmh)
	if last_input == Vector2(pace, throttle):
		return
	last_input = Vector2(pace, throttle)
	speedometer.rotation_degrees.z = lerpf(-120, 120, minf(1, pace / 340))
	# Approximate revs and pressure from the game's road speed and load.
	var lower := 0.0
	var rpm := 6700.0
	for upper: float in SHIFT_SPEEDS:
		if pace <= upper:
			rpm = lerpf(900 if lower == 0 else 3600, 6200, inverse_lerp(lower, upper, pace))
			break
		lower = upper
	rpm = minf(6700, rpm + 500 * throttle)
	tachometer.rotation_degrees.z = lerpf(-120, 120, rpm / 7000)
	oil.rotation_degrees.z = lerpf(-100, 100, clampf(rpm / 5200, .2, .95))
	boost.rotation_degrees.z = lerpf(-60, 60, throttle * smoothstep(1800, 4200, rpm))
