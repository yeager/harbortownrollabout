extends RefCounted

# Keep opposing windows independently culled. All eight bakeries use the same GLB.
var shelves: Dictionary[StringName, ArrayMesh] = {}
var roof: Array[ArrayMesh] = [null, null]
var roof_finish := ShaderMaterial.new()
var door_glass := ShaderMaterial.new()
var hardware: Array[ArrayMesh] = [null, null]
var crust := ShaderMaterial.new()
var backing := ShaderMaterial.new()
var siding := ShaderMaterial.new()
var glazing := ShaderMaterial.new()
var brickwork: ArrayMesh
var awning_brace: Mesh
var trim_rows: MultiMesh
var metal_rows: MultiMesh
var upper_panes: MultiMesh

func _init() -> void:
	roof_finish.shader = preload("res://environment/bakery_roof.gdshader")
	door_glass.shader = preload("res://environment/bakery_door.gdshader")
	glazing.shader = preload("res://environment/clinic_windows.gdshader")
	siding.shader = preload("res://environment/fire_station_siding.gdshader")
	siding.set_shader_parameter("ochre_red", Color("#a43b2c"))
	crust.shader = preload("res://environment/bakery_display.gdshader")
	backing.shader = preload("res://environment/bakery_backing.gdshader")

func set_night(night: float) -> void:
	door_glass.set_shader_parameter("night", night)
	glazing.set_shader_parameter("night", night)
	crust.set_shader_parameter("night",night)
	backing.set_shader_parameter("night",night)

func install(home: Node3D) -> void:
	var chimney := home.find_child("Staggered chimney brickwork", true, false) as MeshInstance3D
	if not brickwork:
		brickwork = _brick_mesh(chimney.mesh)
	chimney.mesh = brickwork
	if not awning_brace:
		var frame := preload("res://environment/bakery_bracket.glb").instantiate()
		awning_brace = (frame.find_child("Brace", true, false) as MeshInstance3D).mesh
		frame.free()
	var plates := home.find_children("Awning mounting plate*", "MeshInstance3D", true, false)
	for arm: MeshInstance3D in home.find_children("Awning bracket*", "MeshInstance3D", true, false):
		for plate: MeshInstance3D in plates:
			if is_equal_approx(arm.position.x, plate.position.x):
				arm.position = plate.position
				arm.mesh = awning_brace
				arm.material_override = plate.get_active_material(0)
				break
	_install_roof(home)
	_install_door(home)
	_install_upper_windows(home)
	# Carry the same board seams through the gables and around the rear wall.
	for title in ["Timber house shell", "Bakery timber gables"]:
		var wall := home.find_child(title, true, false) as MeshInstance3D
		wall.material_override = siding
	for strip in home.find_children("*cladding course*", "MeshInstance3D", true, false):
		strip.free()
	var loaves := home.find_children("Bread in the window*", "MeshInstance3D", true, false)
	for panel: MeshInstance3D in home.find_children("Shop window recess*", "MeshInstance3D", true, false):
		panel.material_override = backing
		if not shelves.has(panel.name):
			shelves[panel.name] = _shelf_mesh(panel,loaves)
		var display := MeshInstance3D.new()
		display.name = "Bread display"
		display.mesh = shelves[panel.name]
		panel.add_child(display)
	for loaf in loaves:
		loaf.free()

# The mortar core closes the gaps between brick faces. At distance, omit
# recessed sides and bevels once their 13 mm depth is below the LOD threshold.
func _brick_mesh(source: Mesh) -> ArrayMesh:
	var result := ArrayMesh.new()
	var center := source.get_aabb().get_center()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var fronts := PackedInt32Array()
		for i in range(0, indices.size(), 3):
			var a := points[indices[i]]
			var b := points[indices[i+1]]
			var c := points[indices[i+2]]
			# Even the short corner bricks have faces above 20 cm².
			if (b-a).cross(c-a).length_squared() <= .004 * .004:
				continue
			var offset := a - center
			offset.y = 0
			if normals[indices[i]].dot(offset) > 0:
				fronts.append_array(indices.slice(i, i+3))
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.013: fronts})
		result.surface_set_material(surface, source.surface_get_material(surface))
	return result

func _shelf_mesh(panel: MeshInstance3D, loaves: Array[Node]) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var first := 0
	for loaf: MeshInstance3D in loaves:
		if signf(loaf.position.x) != signf(panel.position.x):
			continue
		var arrays := loaf.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var radius := loaf.get_aabb().size * .5
		var finish := Vector2(float(radius.x < .14),.78 + (radius.y - .0585) * 15.0)
		for i in vertices.size():
			# Preserve the coordinates on each individual loaf for the cuts.
			var p := vertices[i] / radius
			surface.set_uv(Vector2(p.x,p.y))
			surface.set_uv2(finish)
			surface.set_normal(normals[i])
			surface.add_vertex(vertices[i] + loaf.position - panel.position)
		for index in arrays[Mesh.ARRAY_INDEX]:
			surface.add_index(first + index)
		first += vertices.size()
	surface.set_material(crust)
	return surface.commit()

func _install_roof(home: Node3D) -> void:
	var slope := home.find_child("Graphite pitched roof", true, false) as MeshInstance3D
	var seam := home.find_child("Standing seams on roof slope", true, false) as MeshInstance3D
	var parent := slope.get_parent()
	var materials := [slope.get_active_material(0), seam.get_active_material(0)]
	# Only the fixed metalwork shares these two finishes in the bakery GLB.
	for i in materials.size():
		var parts: Array[MeshInstance3D] = []
		for part: MeshInstance3D in parent.find_children("*", "MeshInstance3D", false, false):
			if part.mesh.get_surface_count() == 1 and part.get_active_material(0) == materials[i]:
				parts.append(part)
		if roof[i] == null:
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			for part in parts:
				surface.append_from(part.mesh, 0, part.transform)
			surface.set_material(roof_finish if i == 0 else materials[i])
			roof[i] = surface.commit()
		for part in parts:
			part.free()
		var assembly := MeshInstance3D.new()
		assembly.name = "Bakery roof sheets" if i == 0 else "Bakery folded steel"
		assembly.mesh = roof[i]
		parent.add_child(assembly)

func _install_door(home: Node3D) -> void:
	var pane := home.find_child("Door glass", true, false) as MeshInstance3D
	pane.material_override = door_glass
	var door := home.find_child("Bakery glazed door", true, false) as MeshInstance3D
	# Keep fittings in door-local space so they move with each site's threshold.
	var groups: Array[Array] = [[], []]
	for part: MeshInstance3D in door.find_children("*", "MeshInstance3D", false, false):
		if part.name.begins_with("Bakery door hardware screw"):
			groups[0].append(part)
		elif part.name == "Bakery door backplate" or part.name == "Bakery rounded door pull" or part.name.begins_with("Bakery pull standoff"):
			groups[1].append(part)
	for i in groups.size():
		if hardware[i] == null:
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			for part: MeshInstance3D in groups[i]:
				surface.append_from(part.mesh, 0, part.transform)
			surface.set_material(groups[i][0].get_active_material(0))
			hardware[i] = surface.commit()
		for part in groups[i]:
			part.free()
		var assembly := MeshInstance3D.new()
		assembly.name = "Door screws" if i == 0 else "Door pull assembly"
		assembly.mesh = hardware[i]
		door.add_child(assembly)

func _install_upper_windows(home: Node3D) -> void:
	var frames := home.find_children("Upper window*", "MeshInstance3D", true, false)
	var parent := frames[0].get_parent() as Node3D
	var panes: Array[MeshInstance3D] = []
	for pane: MeshInstance3D in parent.find_children("Insulated glazing*", "MeshInstance3D", false, false):
		if not pane.name.begins_with("Insulated glazing display"):
			panes.append(pane)
	if trim_rows == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var block := BoxMesh.new()
		block.size = Vector3.ONE
		var colors := PackedColorArray()
		var vertex_count: int = block.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
		for frame: MeshInstance3D in frames:
			var bounds := frame.get_aabb()
			var fit := Transform3D(Basis.from_scale(bounds.size), bounds.get_center())
			if frame.name.begins_with("Upper window sill"):
				# Slope the projecting lip outward without opening a wall gap.
				fit.basis = Basis(Vector3.RIGHT, deg_to_rad(5.0)) * fit.basis
			surface.append_from(block, 0, frame.transform * fit)
			var paint := frame.get_active_material(0) as StandardMaterial3D
			for vertex in vertex_count:
				colors.append(paint.albedo_color)
		# Keep the warm white sill distinct from the cream surround in one draw.
		var arrays := surface.commit_to_arrays()
		arrays[Mesh.ARRAY_COLOR] = colors
		var wood := StandardMaterial3D.new()
		wood.vertex_color_use_as_albedo = true
		wood.vertex_color_is_srgb = true
		wood.roughness = .66
		var row_mesh := ArrayMesh.new()
		row_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		row_mesh.surface_set_material(0, wood)
		trim_rows = _instances(row_mesh, 4)
		metal_rows = _instances(_flashings(block), 4)
		var lite := BoxMesh.new()
		lite.size = panes[0].get_aabb().size
		upper_panes = _instances(lite, 4 * panes.size())
		# The side walls sit 70 cm farther from the origin than the shopfront.
		for i in 4:
			var facing := Basis(Vector3.UP, i * PI * .5)
			var row := Transform3D(facing, facing.z * (.70 if i % 2 else 0.0))
			trim_rows.set_instance_transform(i, row)
			metal_rows.set_instance_transform(i, row)
			for j in panes.size():
				upper_panes.set_instance_transform(i * panes.size() + j, row * panes[j].transform)
	for frame in frames:
		frame.free()
	for pane in panes:
		pane.free()
	var trim := MultiMeshInstance3D.new()
	trim.name = "Bakery upper trim"
	trim.multimesh = trim_rows
	parent.add_child(trim)
	var metal := MultiMeshInstance3D.new()
	metal.name = "Bakery upper window flashings"
	metal.multimesh = metal_rows
	parent.add_child(metal)
	var windows := MultiMeshInstance3D.new()
	windows.name = "Bakery upper glazing"
	windows.multimesh = upper_panes
	windows.material_override = glazing
	parent.add_child(windows)

# One row of folded sheet metal follows the same four transforms as the timber.
func _flashings(block: BoxMesh) -> ArrayMesh:
	var sheet := SurfaceTool.new()
	sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#838985")
	steel.roughness = .47
	steel.metallic = .24
	sheet.set_material(steel)
	for x: float in [-4.08,0.0,4.08]:
		for sill: bool in [true,false]:
			# Timber sill top at 3.8955 m, surround top at 5.465 m.
			var height := 3.900 if sill else 5.471
			var width := 1.82 if sill else 1.75
			var depth := .31 if sill else .20
			var front := 5.936 if sill else 5.825
			var slope := Basis(Vector3.RIGHT,deg_to_rad(5.0) if sill else .14)
			var center := Vector3(x,height,front-depth*.5)
			var plate := Vector3(width,.015,depth)
			sheet.append_from(block,0,Transform3D(slope*Basis.from_scale(plate),center))
			var lip := center+slope.z*(depth*.5-.004)-Vector3.UP*.014
			sheet.append_from(block,0,Transform3D(Basis.from_scale(Vector3(width,.042,.016)),lip))
			for side: int in [-1,1]:
				var end := center+Vector3(side*(width*.5-.008),.014,0)
				var fold := Vector3(.016,.039,depth-.014)
				sheet.append_from(block,0,Transform3D(slope*Basis.from_scale(fold),end))
	return sheet.commit()

func _instances(mesh: Mesh, count: int) -> MultiMesh:
	var result := MultiMesh.new()
	result.transform_format = MultiMesh.TRANSFORM_3D
	result.mesh = mesh
	result.instance_count = count
	return result
