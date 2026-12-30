extends RefCounted

# Share repeated shop fittings across all eight bakery sites.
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
var window_panes: MultiMesh
var fascia := ShaderMaterial.new()
var fittings: Dictionary[String, ArrayMesh] = {}
var rear_joinery: ArrayMesh

func _init() -> void:
	fascia.shader = preload("res://environment/bakery_fascia.gdshader")
	roof_finish.shader = preload("res://environment/bakery_roof.gdshader")
	door_glass.shader = preload("res://environment/bakery_door.gdshader")
	glazing.shader = preload("res://environment/clinic_windows.gdshader")
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Cover the most expensive siding fragments with opaque panes first.
		glazing.render_priority = -2
		backing.render_priority = -2
		door_glass.render_priority = -2
		siding.render_priority = -1
	siding.shader = preload("res://environment/fire_station_siding.gdshader")
	siding.set_shader_parameter("ochre_red", Color("#a43b2c"))
	crust.shader = preload("res://environment/bakery_display.gdshader")
	backing.shader = preload("res://environment/bakery_backing.gdshader")

func set_night(night: float) -> void:
	fascia.set_shader_parameter("night", night)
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
	var board := home.find_child("Bakery signboard", true, false) as MeshInstance3D
	board.material_override = fascia
	for title in ["Shop window jamb", "Oak bread shelf", "Awning mounting bolt"]:
		_group_fittings(home, title)
	_install_roof(home)
	_install_door(home)
	_install_windows(home)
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

func _group_fittings(home: Node3D, title: String) -> void:
	var parts := home.find_children(title + "*", "MeshInstance3D", true, false)
	if not fittings.has(title):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			surface.append_from(part.mesh, 0, part.transform)
		surface.set_material(parts[0].get_active_material(0))
		fittings[title] = surface.commit()
	var batch := MeshInstance3D.new()
	batch.name = title + " group"
	batch.mesh = fittings[title]
	home.add_child(batch)
	for part in parts:
		part.free()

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

# The rear is local -Z, including at the three rotated sites. The threshold
# covers the projecting foundation. Only the street door is a delivery point.
func _service_entrance() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var colors := PackedColorArray()
	var block := BoxMesh.new()
	var count: int = block.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
	var add := func(at: Vector3, size: Vector3, color: Color):
		block.size = size
		surface.append_from(block,0,Transform3D(Basis.IDENTITY,at))
		for i in count:
			colors.append(color)
	const CREAM := Color("#f1e7ce")
	const PINE := Color("#305846")
	const SHADOW := Color("#172e28")
	const ZINC := Color("#83908c")
	add.call(Vector3(0,.058,-5.80),Vector3(2.40,.12,.43),ZINC)
	add.call(Vector3(0,2.77,-5.75),Vector3(2.45,.17,.27),CREAM)
	add.call(Vector3(0,2.88,-5.78),Vector3(2.57,.055,.35),ZINC)
	for side: float in [-1.0,1.0]:
		var x := side*.505
		add.call(Vector3(side*6.22,3.28,-5.674),Vector3(.21,5.34,.098),CREAM)
		add.call(Vector3(side*1.10,1.40,-5.744),Vector3(.18,2.57,.26),CREAM)
		add.call(Vector3(x,1.40,-5.735),Vector3(1.01,2.57,.20),SHADOW)
		add.call(Vector3(x,1.40,-5.84),Vector3(.976,2.53,.036),PINE)
		add.call(Vector3(x,.244,-5.865),Vector3(.926,.19,.018),ZINC)
		# Fielded lower panel and four lights in each leaf.
		add.call(Vector3(x,.735,-5.862),Vector3(.754,.696,.016),SHADOW)
		add.call(Vector3(x,.735,-5.876),Vector3(.681,.627,.019),PINE)
		add.call(Vector3(side*.066,1.934,-5.889),Vector3(.108,1.19,.084),PINE)
		add.call(Vector3(x,1.934,-5.922),Vector3(.044,1.177,.036),PINE)
		add.call(Vector3(x,1.934,-5.924),Vector3(.774,.044,.036),PINE)
		# Kitchen windows below the two outer attic windows.
		var bay := side*4.08
		add.call(Vector3(bay,2.08,-5.725),Vector3(1.72,1.36,.174),CREAM)
		add.call(Vector3(bay,2.08,-5.921),Vector3(.07,1.16,.038),CREAM)
		add.call(Vector3(bay,2.30,-5.923),Vector3(1.49,.052,.038),CREAM)
		add.call(Vector3(bay,1.388,-5.80),Vector3(1.86,.078,.36),ZINC)
	add.call(Vector3(0,1.934,-5.885),Vector3(.024,1.19,.064),SHADOW)
	add.call(Vector3(.105,1.163,-5.894),Vector3(.05,.106,.08),SHADOW)
	add.call(Vector3(.18,1.18,-5.946),Vector3(.197,.035,.038),ZINC)
	var arrays := surface.commit_to_arrays()
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	result.surface_set_material(0,trim_rows.mesh.surface_get_material(0))
	return result

func _install_windows(home: Node3D) -> void:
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
		trim_rows = _instances(row_mesh, 6)
		metal_rows = _instances(_flashings(block), 6)
		var lite := BoxMesh.new()
		lite.size = panes[0].get_aabb().size
		window_panes = _instances(lite, 6 * panes.size() + 3)
		# The side walls sit 70 cm farther from the origin than the shopfront.
		for i in 6:
			# Short kitchen windows along both eaves keep the counter zone clear.
			var wall := i if i < 4 else (1 if i == 4 else 3)
			var facing := Basis(Vector3.UP, wall * PI * .5)
			var row := Transform3D(facing, facing.z * (.70 if wall % 2 else 0.0))
			if i >= 4:
				row.basis.y *= .78
				row.origin.y = 2.08 - 4.64*.78
			trim_rows.set_instance_transform(i, row)
			metal_rows.set_instance_transform(i, row)
			for j in panes.size():
				window_panes.set_instance_transform(i * panes.size() + j, row * panes[j].transform)
		rear_joinery = _service_entrance()
		# A single pane behind both door leaves keeps their light in sync.
		for i in 3:
			var center := Vector3(0,1.934,-5.88) if i == 1 else Vector3((i-1)*4.08,2.08,-5.84)
			var size := Vector3(1.784,1.177,.05) if i == 1 else Vector3(1.49,1.16,.13)
			var pose := Transform3D(Basis.from_scale(size/lite.size),center)
			window_panes.set_instance_transform(6*panes.size()+i,pose)
	var service := MeshInstance3D.new()
	service.name = "Bakery service entrance"
	service.mesh = rear_joinery
	parent.add_child(service)
	for frame in frames:
		frame.free()
	for pane in panes:
		pane.free()
	var trim := MultiMeshInstance3D.new()
	trim.name = "Bakery window trim"
	trim.multimesh = trim_rows
	parent.add_child(trim)
	var metal := MultiMeshInstance3D.new()
	metal.name = "Bakery window flashings"
	metal.multimesh = metal_rows
	parent.add_child(metal)
	var windows := MultiMeshInstance3D.new()
	windows.name = "Bakery glazing"
	windows.multimesh = window_panes
	windows.material_override = glazing
	parent.add_child(windows)

# One row of folded sheet metal follows the same six transforms as the timber.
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
