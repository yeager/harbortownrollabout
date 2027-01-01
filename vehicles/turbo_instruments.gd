extends RefCounted
## Model X increases to the driver's left. The dial faces look toward -Z.

const PRINT := preload("res://art/turbo_dials.svg")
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

	var printing := preload("res://vehicles/printed_instruments.gd").new()
	var pivots := printing.fit(panel, faces, PRINT, "Turbo")
	for i in pivots.size():
		var p := pivots[i]
		var pin := Vector3(p.x, p.y, p.z)
		var radius := p.w
		match i:
			0:
				# This car has no fuel simulation. Keep a fixed three-quarter tank.
				var fuel := printing.add_pointer(panel, "Fuel", pin, radius * .85)
				fuel.rotation_degrees.z = 37.5
			1:
				oil = printing.add_pointer(panel, "Oil pressure", pin, radius * .85)
			2:
				tachometer = printing.add_pointer(panel, "Tachometer", pin, radius * .89)
				boost = printing.add_pointer(panel, "Boost", pin + Vector3.DOWN * radius * 145 / 192, radius * .25)
			3:
				speedometer = printing.add_pointer(panel, "Speed", pin, radius * .88)
			4:
				hour = printing.add_pointer(panel, "Hour", pin, radius * .49)
				minute = printing.add_pointer(panel, "Minute", pin + Vector3.FORWARD * .001, radius * .85)
	update(0.0, 0.0)
	return true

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
