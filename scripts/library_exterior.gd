extends RefCounted

var glass := ShaderMaterial.new()
var granite := ShaderMaterial.new()
var batches: Array[MultiMesh] = []
var members: Array[NodePath] = []
var windows: Array[MultiMesh] = []
var pane_mesh: Mesh

func _init() -> void:
	glass.shader = preload("res://environment/library_glazing.gdshader")
	granite.shader = preload("res://environment/library_granite.gdshader")

func install(model: Node3D, room_glass: ShaderMaterial) -> void:
	# All seven instances come from the same packed scene. Prepare its static
	# fittings once and keep a separate visibility bound at each address.
	if batches.is_empty():
		var pane := model.find_child("Upper glazing", true, false) as MeshInstance3D
		glass.set_shader_parameter("glass_color", (pane.get_active_material(0) as BaseMaterial3D).albedo_color)
		_prepare_fittings(model)
		_prepare_windows(model)
	for pane: MeshInstance3D in model.find_children("Upper glazing*", "MeshInstance3D", true, false):
		pane.material_override = glass
	for path in members:
		# The original meshes are still used for walking bounds.
		(model.get_node(path) as MeshInstance3D).layers = 0
	for batch in batches:
		var fittings := MultiMeshInstance3D.new()
		fittings.name = "Library copperwork"
		fittings.multimesh = batch
		model.add_child(fittings, true)
	for batch in windows:
		var bays := MultiMeshInstance3D.new()
		bays.name = "Library window bays"
		bays.multimesh = batch
		if batch.mesh == pane_mesh:
			bays.material_override = room_glass
		model.add_child(bays, true)

func _prepare_windows(model: Node3D) -> void:
	# Use the side-wall profiles for three pairs of rear windows. Each
	# elevation has its own bounds so the walls can be culled separately.
	for label: String in ["Side limestone surround", "Side glazing", "Side window mullion"]:
		var source := model.find_child(label, true, false) as MeshInstance3D
		if label == "Side glazing":
			pane_mesh = source.mesh
		var left: Array[Transform3D] = []
		var right: Array[Transform3D] = []
		var rear: Array[Transform3D] = []
		for part: MeshInstance3D in model.find_children(label + "*", "MeshInstance3D", true, false):
			var row := left if part.position.x < 0 else right
			row.append(part.transform)
			members.append(model.get_path_to(part))
		# Side walls end at 6.60 m, the back at 6.35 m.
		var z := .25 - absf(source.position.x)
		for centre in [-4.25, 0.0, 4.25]:
			for offset in [-.84, .84]:
				rear.append(Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(centre + offset, source.position.y, z)))
		for row: Array in [left, right, rear]:
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = source.mesh
			batch.instance_count = row.size()
			for i in row.size():
				batch.set_instance_transform(i, row[i])
			windows.append(batch)


func _prepare_fittings(model: Node3D) -> void:
	var groups := {}
	for pattern in ["Copper standing seam*", "Downpipe anchor*", "Downpipe collar*", "Gutter support bracket*"]:
		for part: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			if part.mesh.get_surface_count() != 1 or part.get_active_material(0) != part.mesh.surface_get_material(0):
				continue
			var key := [part.get_active_material(0), part.mesh.surface_get_arrays(0)]
			if not groups.has(key):
				groups[key] = []
			groups[key].append(part)
	var local := model.global_transform.affine_inverse()
	for parts: Array in groups.values():
		if parts.size() < 3:
			continue
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = parts[0].mesh
		batch.instance_count = parts.size()
		for i in parts.size():
			var part: MeshInstance3D = parts[i]
			batch.set_instance_transform(i, local * part.global_transform)
			members.append(model.get_path_to(part))
		batches.append(batch)
