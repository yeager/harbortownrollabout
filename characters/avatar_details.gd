extends RefCounted
## Small features that attach to the existing portrait and articulated shoe.

static var trainer_sidewall: ShaderMaterial
static var trainer_outsole: ShaderMaterial

static func add_trainer_details(shoe: MeshInstance3D, accent: Color) -> void:
	if trainer_sidewall == null:
		trainer_sidewall = ShaderMaterial.new()
		trainer_sidewall.shader = preload("res://characters/trainer_sidewall.gdshader")
	if trainer_outsole == null:
		trainer_outsole = ShaderMaterial.new()
		trainer_outsole.shader = preload("res://characters/trainer_outsole.gdshader")
	for surface in shoe.mesh.get_surface_count():
		if shoe.mesh.surface_get_name(surface) == "Midsole":
			shoe.set_surface_override_material(surface, trainer_sidewall)
		elif shoe.mesh.surface_get_name(surface) == "Outsole":
			shoe.set_surface_override_material(surface, trainer_outsole)
	var liner := _finish(Color("#302c2b"))
	var lace := _finish(Color("#cfc4ae"))
	var rubber := _finish(Color("#999188"))
	var panel := _finish(accent)
	var eyelet := _finish(Color("#3a3532"))
	var upper := Vector3(0, .047, -.058)
	_oval(shoe, "Lace panel", upper, Vector3(.042, .005, .047), liner).rotation.x = -.41
	for row in 4:
		var z := -.043 - row * .017
		var y: float = [.062, .058, .048, .032][row]
		for side in [-1, 1]:
			_oval(shoe, "Lace eyelet", Vector3(side * .032, y - .005, z), Vector3(.005, .003, .005), eyelet)
		var crossing := _oval(shoe, "Woven lace", Vector3(0, y + .001, z), Vector3(.036, .0027, .0031), lace)
		crossing.rotation.y = .12 if row % 2 == 0 else -.12
	var bow := Node3D.new()
	bow.name = "Trainer tied laces"
	bow.position = Vector3(0, .061, -.060)
	bow.rotation.x = .27
	shoe.add_child(bow)
	_oval(bow, "Lace knot", Vector3(0,.004,0), Vector3(.007,.005,.006), lace)
	var loop := TorusMesh.new()
	loop.inner_radius = .010
	loop.outer_radius = .014
	loop.rings = 20
	loop.ring_segments = 6
	for side in [-1, 1]:
		var bow_loop := MeshInstance3D.new()
		bow_loop.name = "Lace loop"
		bow_loop.mesh = loop
		bow_loop.position = Vector3(side*.014,.003,.004)
		bow_loop.scale.z = .60
		bow_loop.rotation.y = -side*.27
		bow_loop.material_override = lace
		bow.add_child(bow_loop)
		var end := _oval(bow, "Lace end", Vector3(side*.012,.001,-.012),
			Vector3(.016,.0018,.0022), lace)
		end.rotation.y = side*.73
	for side in [-1, 1]:
		var stripe := _oval(shoe, "Side panel", Vector3(side * .073, -.009, -.027), Vector3(.006, .008, .040), panel)
		stripe.rotation.x = -.18
	_oval(shoe, "Heel patch", Vector3(0, .014, .074), Vector3(.043, .018, .005), panel)
	_oval(shoe, "Toe bumper", Vector3(0, -.031, -.128), Vector3(.064, .007, .019), rubber)

static func add_jacket_details(torso: MeshInstance3D) -> void:
	var pockets := preload("res://characters/JacketPockets.glb").instantiate()
	pockets.name = "Jacket pockets"
	torso.add_child(pockets)


static func add_ear_details(ear: MeshInstance3D, side: int, skin: Color) -> void:
	# Local dimensions are expressed relative to the scaled outer ear.
	_oval(ear, "Concha", Vector3(side * .150, -.012, -.032), Vector3(.026, .091, .102), _finish(skin.darkened(.22)))
	var fold := _oval(ear, "Ear fold", Vector3(side * .158, .014, -.017), Vector3(.022, .069, .053), _finish(skin.darkened(.055)))
	fold.rotation.x = -.30
	_oval(ear, "Tragus", Vector3(side * .091, -.036, -.103), Vector3(.027, .038, .034), _finish(skin))

static func _finish(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .87
	return material

static func _oval(parent: Node3D, title: String, at: Vector3, radii: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 12
	mesh.rings = 6
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.scale = radii
	parent.add_child(part)
	return part
