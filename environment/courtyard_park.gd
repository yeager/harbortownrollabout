extends Node3D
## Compact planted edges and a chess/picnic table for the existing workshop square.
## Local origin is paving top; swing clearance and the south entrance stay open.
var batches := {}
var box := BoxMesh.new()
var obstacles: Array[AABB] = []

func part(finish: Material, mesh: Mesh, at: Vector3, size := Vector3.ONE) -> void:
	if not batches.has(finish):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(finish)
		batches[finish] = surface
	batches[finish].append_from(mesh, 0, Transform3D(Basis.IDENTITY.scaled(size), at))

func build() -> void:
	name = "Workshop pocket park planting"
	var finishes := []
	for color in ["#aa9880", "#483d32", "#52734b", "#d8b962", "#925f77", "#83705b", "#e4d7b8", "#394944"]:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		material.roughness = .88
		finishes.append(material)
	var leaf := SphereMesh.new()
	leaf.radius = .5
	leaf.height = 1.0
	leaf.radial_segments = 8
	leaf.rings = 3
	for side in [-1, 1]:
		var center := Vector3(side * 5.1, 0, -1.65)
		# Hollow stone edging: soil is recessed, foliage stays within the bed.
		for edge in [-1, 1]:
			part(finishes[0], box, center + Vector3(edge * .53, .16, 0), Vector3(.10, .32, 4.7))
			part(finishes[0], box, center + Vector3(0, .16, edge * 2.3), Vector3(.96, .32, .10))
		part(finishes[1], box, center + Vector3(0, .24, 0), Vector3(.96, .06, 4.5))
		obstacles.append(AABB(center + Vector3(-.58, -2, -2.35), Vector3(1.16, 2.7, 4.7)))
		for plant in 11:
			var at := center + Vector3(.16 * sin(plant * 2.4), .42, -2.0 + plant * .4)
			part(finishes[2], leaf, at, Vector3(.54, .38, .52))
			part(finishes[3 + plant % 2], leaf, at + Vector3(0, .19, 0), Vector3(.15, .12, .15))
	# Two facing stools: the table is separate from the existing side benches.
	var table := Vector3(0, .74, 2.25)
	part(finishes[5], box, table, Vector3(1.2, .10, 1.2))
	part(finishes[7], box, table - Vector3(0, .38, 0), Vector3(.22, .66, .22))
	for x in 8:
		for z in 8:
			part(finishes[6 if (x + z) % 2 == 0 else 7], box,
				table + Vector3((x - 3.5) * .11, .053, (z - 3.5) * .11), Vector3(.11, .006, .11))
	obstacles.append(AABB(Vector3(-.6, -2, 1.65), Vector3(1.2, 2.81, 1.2)))
	for side in [-1, 1]:
		var seat := Vector3(side * 1.15, .45, 2.25)
		part(finishes[5], box, seat, Vector3(.48, .10, .48))
		part(finishes[7], box, seat - Vector3(0, .22, 0), Vector3(.14, .40, .14))
		obstacles.append(AABB(seat + Vector3(-.24, -2.45, -.24), Vector3(.48, 2.5, .48)))
	for material in batches:
		var mesh := MeshInstance3D.new()
		mesh.name = "Park shared finish"
		mesh.mesh = batches[material].commit()
		add_child(mesh)
	batches.clear()
