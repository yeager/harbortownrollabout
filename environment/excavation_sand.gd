extends Node3D

const LOADS := 6
const TOOTH_TIP := Vector3(0, -1.048, -.95)
var remaining := LOADS
var delivered := 0
var hauled := 0
var loader_carrying := false
var pile: MeshInstance3D
var cargo: MeshInstance3D
var deposit: MeshInstance3D
var spills: Array[MeshInstance3D] = []
var bed := Node3D.new()
var mound_mesh: ArrayMesh

func setup(world: Node3D, joint: Node3D, yard: Vector3) -> void:
	var sand: ShaderMaterial = world._noise_material(Color("#746955"), Color("#beb398"), 18.0, .80)
	pile = mound(self, sand)
	pile.position = yard + Vector3(-1.1,.06,-4)
	cargo = mound(joint, sand)
	# Keep the mound inside the bucket cheeks and below the open lip in joint space.
	cargo.position = Vector3(0,-.76,-.01)
	cargo.scale = Vector3(.66,.099,.27)
	add_child(bed)
	bed.position = yard + Vector3(-7,.06,2)
	world._make_box("Sand loading deck",Vector3(3.6,.24,2.6),Vector3.UP*.48,Color("#635342"),false,bed)
	for side in [-1,1]:
		world._make_box("Flatbed runner",Vector3(3.25,.36,.24),Vector3(0,.18,side*.94),Color("#464c4f"),false,bed)
		world._make_box("Flatbed rail",Vector3(3.62,.25,.10),Vector3(0,.72,side*1.27),Color("#aa7847"),false,bed)
	deposit = mound(bed, sand)
	deposit.position.y = .60
	refresh()

func mound(parent: Node3D, material: Material) -> MeshInstance3D:
	if not mound_mesh:
		var shape := SphereMesh.new()
		shape.radius = 1.0
		shape.height = 2.0
		shape.is_hemisphere = true
		shape.radial_segments = 36
		shape.rings = 12
		var arrays := shape.get_mesh_arrays()
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for index in vertices.size():
			var point := vertices[index]
			var angle := atan2(point.z, point.x)
			var variation := 1.0 + .072 * cos(3.0 * angle) + .036 * sin(7.0 * angle + point.y * 5.0)
			point.x = point.x * variation + .13 * point.y * point.y
			point.z *= variation
			point.y = pow(maxf(point.y, 0.0), 1.48)
			vertices[index] = point
		arrays[Mesh.ARRAY_VERTEX] = vertices
		mound_mesh = ArrayMesh.new()
		mound_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mesh := MeshInstance3D.new()
	mesh.mesh = mound_mesh
	mesh.material_override = material
	parent.add_child(mesh)
	return mesh

func refresh() -> void:
	pile.visible = remaining > 0
	pile.scale = Vector3(2.05,.72,1.65) * pow(maxi(remaining,1)/float(LOADS),1.0/3.0)
	cargo.visible = remaining + delivered + hauled + spills.size() + int(loader_carrying) < LOADS
	deposit.visible = delivered > 0
	deposit.scale = Vector3(1.72,.94,1.20) * pow(maxi(delivered,1)/float(LOADS),1.0/3.0)

func move_bucket(joint: Node3D, curl: float) -> void:
	var tip := joint.to_global(TOOTH_TIP)
	if curl > 0 and not cargo.visible:
		for spill in spills:
			var contact := spill.to_local(tip)
			if contact.y >= -.12 and contact.length_squared() <= 1:
				spills.erase(spill)
				spill.hide()
				spill.queue_free()
				refresh()
				return
		if remaining > 0:
			var contact := pile.to_local(tip)
			if contact.y >= -.12 and contact.length_squared() <= 1:
				remaining -= 1
				refresh()
	elif curl < 0 and cargo.visible and joint.rotation.x < -.20:
		var over_bed := bed.to_local(tip)
		if absf(over_bed.x) < 1.80 and absf(over_bed.z) < 1.30 and over_bed.y >= .60:
			delivered += 1
			refresh()

func add_spill(point: Vector3) -> void:
	var spill := mound(self, pile.material_override)
	spill.position = point
	spill.scale = Vector3(.92, .32, .78)
	spills.append(spill)
	refresh()

func spill_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for spill in spills:
		positions.append(spill.position)
	return positions

func clear_spills() -> void:
	for spill in spills:
		spill.hide()
		spill.queue_free()
	spills.clear()
