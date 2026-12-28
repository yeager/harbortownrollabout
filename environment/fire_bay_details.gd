extends RefCounted

# Fixed trim only. Door guides, lights and collision bodies remain independent.
static func install(station: Node3D, glass: Material) -> void:
	finish_tower(station)
	finish_roof(station)
	_repeat_vents(station)
	var frames: Array[Vector3] = []
	var panes: Array[Vector3] = []
	var strips: Array[Vector3] = []
	var tracks: Array[Vector3] = []
	var hangers: Array[Vector3] = []
	var doors: Array[Vector3] = []
	var pulls: Array[Vector3] = []
	for bay in [-5.04, 0.0, 5.04]:
		frames.append(Vector3(bay, 5.52, -6.84))
		for segment in range(1, 5):
			strips.append(Vector3(bay, 4.447, 4.18 + segment * .56))
		for side in [-1, 1]:
			var rail: float = bay + side * 2.18
			tracks.append(Vector3(rail, 4.56, 5.275))
			hangers.append(Vector3(rail, 5.66, 4.36))
			doors.append(Vector3(bay + side * .44, .99, -5.709))
			pulls.append(Vector3(bay + side * .16, 1.0, -5.674))
			panes.append(Vector3(bay + side * .93, 5.52, -6.68))
	_repeat(station, "Sectional door hinge strips", strips, Vector3(4.16,.024,.038), _finish("723034"))
	_repeat(station, "Overhead door tracks", tracks, Vector3(.085,.074,2.19), _finish("68747c"))
	_repeat(station, "Track suspension brackets", hangers, Vector3(.061,2.22,.058), _finish("353d43"))
	_repeat(station, "Red locker doors", doors, Vector3(.82,1.84,.045), _finish("903334", .43))
	_repeat(station, "Locker pulls", pulls, Vector3(.058,.21,.055), _finish("b9b6aa", .32, .72))
	# The opaque wall spans -6.84 to -6.52. Fit one frosted face on each side.
	var faces := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	faces.set_material(glass)
	var pane := QuadMesh.new()
	pane.size = Vector2(1.78, 1.16)
	faces.append_from(pane, 0, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -.243)))
	faces.append_from(pane, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0, .20)))
	_instances(station, "Clerestory glass", panes, faces.commit())
	_reveals(station, frames)

static func _finish(hex: String, roughness := .82, metallic := 0.0) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(hex)
	finish.roughness = roughness
	finish.metallic = metallic
	return finish

static func _repeat(parent: Node3D, title: String, points: Array[Vector3], size: Vector3, finish: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = finish
	_instances(parent, title, points, box)

static func _instances(parent: Node3D, title: String, points: Array[Vector3], mesh: Mesh) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = points.size()
	for i in points.size():
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, points[i]))
	var group := MultiMeshInstance3D.new()
	group.name = title
	group.multimesh = batch
	parent.add_child(group)

static func _reveals(station: Node3D, centers: Array[Vector3]) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_finish("536068", .47, .35))
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	for center in centers:
		for x in [-1.86, 0.0, 1.86]:
			surface.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.08,1.16,.545)),
				center + Vector3(x,0,.1235)))
		for y in [-.625, .625]:
			surface.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(3.80,.09,.55)),
				center + Vector3(0,y,.121)))
		var slope := Basis(Vector3.RIGHT, -.15).scaled_local(Vector3(3.91,.042,.254))
		surface.append_from(unit, 0, Transform3D(slope, center + Vector3(0,-.687,-.121)))
	var trim := MeshInstance3D.new()
	trim.name = "Clerestory frames and drip sills"
	trim.mesh = surface.commit()
	station.add_child(trim)

static func finish_tower(station: Node3D) -> void:
	var boards := station.find_children("Drying tower timber cladding*", "MeshInstance3D", true, false)
	if boards.is_empty(): return
	var finish := StandardMaterial3D.new()
	finish.resource_name = "Painted tower boards"
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .76
	finish.detail_enabled = true
	finish.detail_albedo = preload("res://art/surfaces/wood.png")
	finish.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	finish.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	preload("res://art/surfaces/model_finish.gd").apply_microfinish(finish, "wood")
	var batch := SurfaceTool.new()
	var offset := 0
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	batch.set_material(finish)
	for board: MeshInstance3D in boards:
		var paint := board.get_active_material(0) as StandardMaterial3D
		var data := board.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var tint := paint.albedo_color

		for i in points.size():
			var v := board.transform * points[i]
			var n := (board.basis * normals[i]).normalized()
			# The source grain runs along U. Keep it upright on all four walls.
			var lateral := v.z if absf(n.x) > absf(n.z) else v.x
			batch.set_uv(Vector2(v.y*.52, lateral*1.04))
			batch.set_color(tint)
			batch.set_normal(n)
			batch.add_vertex(v)
		for index in data[Mesh.ARRAY_INDEX]:
			batch.add_index(offset + index)
		offset += points.size()
	batch.generate_tangents()
	var visual := MeshInstance3D.new()
	visual.name = "Tower board finish"
	visual.mesh = batch.commit()
	boards[0].get_parent().add_child(visual)
	for board in boards: board.free()

# Retain the imported mesh, bevels and LODs for each repeated component.
static func _repeat_vents(station: Node3D) -> void:
	for key in ["Facade vent frame jamb", "Facade vent frame crossbar", "Facade vent frame screw",
			"Facade vent angled blade", "Facade vent recessed backing", "Facade vent vertical screen wire"]:
		var parts := station.find_children(key + "*", "MeshInstance3D", true, false)
		if parts.is_empty():
			continue
		var first: MeshInstance3D = parts[0]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = first.mesh
		batch.instance_count = parts.size()
		var visual := MultiMeshInstance3D.new()
		visual.name = key + " instances"
		visual.multimesh = batch
		first.get_parent().add_child(visual)
		for index in parts.size():
			batch.set_instance_transform(index, parts[index].transform)
			parts[index].free()

static func finish_roof(station: Node3D) -> void:
	var vents := station.find_children("Smoke vent *", "MeshInstance3D", true, false)
	if vents.is_empty(): return
	var groups: Dictionary[Material, SurfaceTool] = {}
	var to_station := station.global_transform.affine_inverse()
	var flashing: SurfaceTool
	var steel: SurfaceTool
	for part: MeshInstance3D in vents:
		var finish := part.get_active_material(0)
		if not groups.has(finish):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			surface.set_material(finish)
			groups[finish] = surface
		var batch: SurfaceTool = groups[finish]
		batch.append_from(part.mesh, 0, to_station * part.global_transform)
		if part.name.begins_with("Smoke vent roof flashing"): flashing = batch
		if part.name.begins_with("Smoke vent insulated curb"): steel = batch
	var roof := station.find_child("Station roof", true, false) as MeshInstance3D
	var bounds := (to_station * roof.global_transform) * roof.get_aabb()
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	for edge in 4:
		var turn := Basis(Vector3.UP, edge * PI * .5)
		var span := bounds.size.x if edge % 2 == 0 else bounds.size.z
		var depth := bounds.size.z if edge % 2 == 0 else bounds.size.x
		var rim := Vector3(bounds.get_center().x, bounds.end.y, bounds.get_center().z) + turn.z * depth * .5
		# Butt the short returns against the front and back runs.
		var full := edge % 2 == 0
		var cap := Vector3(span + (.06 if full else -.26), .036, .16)
		var apron := Vector3(span + (.06 if full else -.02), .16, .04)
		var lip := Vector3(span + (.091 if full else -.019), .025, .055)
		flashing.append_from(unit, 0, Transform3D(turn.scaled_local(cap), rim - turn.z*.05))
		flashing.append_from(unit, 0, Transform3D(turn.scaled_local(apron), rim + turn*Vector3(0,-.09,.01)))
		steel.append_from(unit, 0, Transform3D(turn.scaled_local(lip), rim + turn*Vector3(0,-.17,.018)))
	for finish: Material in groups:
		var visual := MeshInstance3D.new()
		visual.name = "Roof hardware " + finish.resource_name
		visual.mesh = groups[finish].commit()
		station.add_child(visual)
	for part in vents: part.free()

static func felt_roof(station: Node3D) -> ShaderMaterial:
	var roof := station.find_child("Station roof", true, false) as MeshInstance3D
	var arrays := roof.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var crown := roof.get_aabb().end.y
	var deck := PackedInt32Array()
	var shell := PackedInt32Array()
	# Keep the original material on the ceiling, bevels and vertical faces.
	for i in range(0, indices.size(), 3):
		var face := indices.slice(i, i + 3)
		if minf(points[face[0]].y, minf(points[face[1]].y, points[face[2]].y)) >= crown - .001:
			deck.append_array(face)
		else:
			shell.append_array(face)
	var felt := ShaderMaterial.new()
	felt.shader = preload("res://environment/fire_roof.gdshader")
	felt.set_shader_parameter("mineral", preload("res://art/surfaces/mineral.png"))
	felt.set_shader_parameter("grain_normal", preload("res://art/surfaces/fine_grain_normal.png"))
	felt.set_shader_parameter("grain_rm", preload("res://art/surfaces/fine_grain_rm.png"))
	var slab := ArrayMesh.new()
	for faces in [shell, deck]:
		arrays[Mesh.ARRAY_INDEX] = faces
		slab.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	slab.surface_set_material(0, roof.get_active_material(0))
	slab.surface_set_material(1, felt)
	roof.mesh = slab
	return felt
