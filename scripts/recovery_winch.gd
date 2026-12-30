extends Node3D
## Rig the existing hook, ferrule and latch as one fitting on the moving deck.
const OUTLET := Vector3(.102, .132, 2.045)
const KEEPER := Vector3(0, .068, 1.699)
const FERRULE := Vector3(0, .083, 1.833)
var tail: MeshInstance3D
var across: MeshInstance3D
var lead: MeshInstance3D


func fit(deck: Node3D, cable: MeshInstance3D) -> void:
	name = "HookAssembly"
	deck.add_child(self)
	position = KEEPER
	tail = deck.get_node("Short stowed winch cable")
	across = cable.get_node("OverDeck")
	lead = cable.get_node("ToHook")
	for span: MeshInstance3D in [cable, across, lead]:
		span.material_override = tail.get_active_material(0)
	# Put the keeper crossbar inside the hook and keep its feet on the plate.
	var loop := deck.get_node("Winch hook keeper loop") as MeshInstance3D
	loop.transform = Transform3D(Basis.from_scale(Vector3(1, 1.25, 1)), Vector3(0, -.002, .047)) * loop.transform
	var sleeve := deck.get_node("Winch cable swage") as MeshInstance3D
	sleeve.position.z -= .016
	var latch := deck.get_node("Recovery hook safety latch") as MeshInstance3D
	# Extend the latch to the tip while keeping the hinge fixed.
	var hinge := Vector3(0, .081, 1.786)
	latch.transform = Transform3D(Basis.from_scale(Vector3(1, 1, 1.56)), Vector3(0, 0, -.56 * hinge.z)) * latch.transform
	for part: MeshInstance3D in [deck.get_node("Stowed recovery hook"), latch]:
		part.position.y += .007
		part.reparent(self, true)
	sleeve.reparent(self, true)


func stow() -> void:
	if not tail.visible:
		tail.show()
		transform = Transform3D(Basis.IDENTITY, KEEPER)


func pull(deck: Node3D, cable: MeshInstance3D, target: Vector3) -> void:
	tail.hide()
	# Clear both upright rollers before turning toward an off-axis pickup.
	var guide := OUTLET + Vector3.FORWARD * .074
	var local_target := deck.to_local(target)
	var delta := local_target - guide
	var bend := guide
	# Clip the horizontal run to the first side rail or the rear loading lip.
	var fraction := 1.0
	if absf(local_target.x) > 1.26:
		fraction = (signf(delta.x) * 1.26 - guide.x) / delta.x
	if local_target.z < -2.63:
		fraction = minf(fraction, (-2.63 - guide.z) / delta.z)
	var edge := guide + delta * fraction
	across.visible = fraction < 1.0 and edge.y < .032
	var up := deck.global_basis.y
	_span(cable, deck.to_global(OUTLET), deck.to_global(guide), up)
	if across.visible:
		bend = Vector3(edge.x, .032, minf(edge.z, guide.z))
		_span(across, deck.to_global(guide), deck.to_global(bend), up)
	var start := deck.to_global(bend)
	global_transform = Transform3D(Basis.looking_at(target - start, up), target)
	_span(lead, start, to_global(FERRULE - KEEPER), up)


static func _span(span: MeshInstance3D, start: Vector3, end: Vector3, up: Vector3) -> void:
	var line := Basis.looking_at(end - start, up)
	line.z *= start.distance_to(end)
	span.global_transform = Transform3D(line, (start + end) * .5)


static func make_cable() -> MeshInstance3D:
	# Match the 11 mm rope radius. Local +Z remains the winch audio source.
	var wire := CylinderMesh.new()
	wire.top_radius = .011
	wire.bottom_radius = .011
	wire.height = 1.0
	wire.radial_segments = 10
	wire.rings = 0
	wire.cap_top = false
	wire.cap_bottom = false
	var surface := SurfaceTool.new()
	surface.append_from(wire, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO))
	var cable := MeshInstance3D.new()
	cable.name = "Recovery winch cable"
	cable.mesh = surface.commit()
	# Inherit visibility without inheriting the short outlet span's scale.
	for label: String in ["OverDeck", "ToHook"]:
		var span := MeshInstance3D.new()
		span.name = label
		span.mesh = cable.mesh
		span.top_level = true
		cable.add_child(span)
	return cable
