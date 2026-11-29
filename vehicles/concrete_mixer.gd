extends Node3D

const CHASSIS := preload("res://vehicles/tipper.glb")
const STEEL := Color("#7b8588")
const DARK := Color("#293337")
const CHUTE_END := 2.505

var drum := Node3D.new()
var chute := Node3D.new()
var stream: MeshInstance3D
var falling_concrete: MeshInstance3D
var wheels: Array[Node3D] = []
var reversing_lenses: Array[MeshInstance3D] = []
var reverse_glow: StandardMaterial3D

func build(city: Node3D) -> void:
	name = "ConcreteMixer"
	var chassis := CHASSIS.instantiate() as Node3D
	add_child(chassis)
	# The imported tipper faces +Z. The mixer rig faces -Z.
	chassis.rotation.y = PI
	for wheel: Node3D in chassis.find_children("Wheel*", "Node3D", true, false):
		if not wheel is MeshInstance3D:
			wheels.append(wheel)
	for lens: MeshInstance3D in chassis.find_children("Reversing lens*", "MeshInstance3D", true, false):
		reversing_lenses.append(lens)
	reverse_glow = city._material(Color("#f8f5e3"), .25, true)
	for part_name in ["TipBed", "TipRam"]:
		chassis.find_child(part_name, true, false).hide()
	city._add_seated_occupant(self, "Mixer", Vector3(-.55, 2.72, -3.06), true)
	var axle := Node3D.new()
	add_child(axle)
	axle.position = Vector3(0, 2.65, 1.05)
	axle.rotation.x = PI / 2.0 - .22
	axle.add_child(drum)
	drum.name = "MixingDrum"
	var rings := [Vector2(-2.45,.54), Vector2(-2.13,1.12), Vector2(-1.23,1.24),
		Vector2(.15,1.24), Vector2(.42,1.20), Vector2(1.80,.63), Vector2(2.30,.54)]
	for i in range(rings.size() - 1):
		var lower: Vector2 = rings[i]
		var upper: Vector2 = rings[i+1]
		var section := CylinderMesh.new()
		section.bottom_radius = lower.y
		section.top_radius = upper.y
		section.height = upper.x - lower.x
		section.radial_segments = 32
		section.rings = 0
		var shell := MeshInstance3D.new()
		shell.mesh = section
		shell.material_override = city._material(Color("#1a846b") if i in [2, 4] else Color("#eee9dc"), .36)
		shell.position.y = (lower.x + upper.x) * .5
		drum.add_child(shell)
	for angle in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		var rib: MeshInstance3D = city._make_box("Drum access detail", Vector3(.24,.64,.042),
			Vector3(sin(angle),0,cos(angle)) * 1.23, Color("#1a846b"), false, drum)
		rib.rotation.y = angle
	for side in [-1, 1]:
		city._make_box("Drum carrier", Vector3(.20,1.9,.38), Vector3(side*.70,2.04,3.42), DARK, false, self)
		city._make_box("Rear ladder rail", Vector3(.05,2.46,.06), Vector3(.88+side*.18,2.22,3.57), STEEL, false, self)
	for i in range(9):
		city._make_box("Rear ladder rung", Vector3(.40,.047,.10), Vector3(.88,1.08+i*.28,3.57), STEEL, false, self)
	city._make_box("Service step", Vector3(.58,.10,.55), Vector3(.89,3.36,3.55), DARK, false, self)
	var hopper_mesh := CylinderMesh.new()
	hopper_mesh.top_radius = .51
	hopper_mesh.bottom_radius = .25
	hopper_mesh.height = .58
	hopper_mesh.radial_segments = 8
	var hopper := MeshInstance3D.new()
	hopper.mesh = hopper_mesh
	hopper.material_override = city._material(DARK)
	hopper.position = Vector3(0,3.24,3.54)
	add_child(hopper)
	add_child(chute)
	chute.position = Vector3(0,2.68,3.65)
	city._make_box("Channel floor", Vector3(.45,.08,2.55), Vector3(0,0,1.23), STEEL, false, chute)
	for side in [-1, 1]:
		var edge: MeshInstance3D = city._make_box("Channel side", Vector3(.06,.20,2.55),
			Vector3(side*.231,.075,1.23), STEEL, false, chute)
		edge.rotation.z = -side*.26
	city._make_box("Underrun bar", Vector3(2.34,.13,.14), Vector3(0,.58,4.17), STEEL, false, self)
	stream = city._make_box("Wet concrete stream", Vector3(.24,.053,2.46), Vector3(0,.065,1.28),
		Color("#99958b"), false, chute)
	falling_concrete = city._make_box("Concrete falling into formwork", Vector3(.17,1,.19),
		Vector3.ZERO, Color("#99958b"), false, self)

func update_mixer(delta: float, opening: float, discharging: bool, travel: float, concrete_surface_y: float) -> void:
	for wheel in wheels:
		wheel.rotate_x(-travel / .51)
	var reversing := travel > 0.0001
	for lens in reversing_lenses:
		lens.material_override = reverse_glow if reversing else null
	drum.rotate_y(delta * (-1.85 if discharging else .65))
	chute.rotation.x = lerpf(PI*.48, .49, opening)
	stream.visible = discharging
	falling_concrete.visible = discharging
	if discharging:
		var outlet := chute.transform * Vector3(0,.065,CHUTE_END)
		var drop := maxf(.01, outlet.y - concrete_surface_y)
		falling_concrete.position = Vector3(outlet.x, outlet.y - drop * .5, outlet.z)
		falling_concrete.scale.y = drop
