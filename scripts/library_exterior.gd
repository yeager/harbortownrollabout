extends RefCounted

var glass := ShaderMaterial.new()
var granite := ShaderMaterial.new()
var batches: Array[MultiMesh] = []
var members: Array[NodePath] = []
var windows: Array[MultiMesh] = []
var pane_mesh: Mesh
var books: ArrayMesh
var roof: ArrayMesh
# Western sites by street X. Drops run left to right in facade space.
# A fully retracted blind leaves a single uninterrupted quad.
const BRANCHES := {
	-400: { "clay": "ad864e", "mortar": "ab9876", "outline": true, "drops": [0., .62, .62, 0.] },
	-358: { "clay": "774a42", "mortar": "857064", "drops": [.78, .43, 0., 0.] },
	-310: { "clay": "98644e", "mortar": "ab917a", "drops": [0., .38, 0., .78] },
	-268: { "clay": "836852", "mortar": "98856d", "drops": [.83, 0., 0., .83] },
	-130: { "clay": "a05236", "mortar": "94705b", "drops": [0., 0., .52, .94] },
	-88: { "clay": "ad905f", "mortar": "aa9a81", "outline": true, "drops": [.64, 0., .36, 0.] },
}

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
		books = _display_books(model)
	_install_copper(model)
	var display := model.find_child("Book display contents", true, false) as MeshInstance3D
	display.mesh = books
	display.transform = Transform3D.IDENTITY
	var panes := model.find_children("Upper glazing*", "MeshInstance3D", true, false)
	var scheme: Dictionary = BRANCHES.get(roundi(model.position.x), {})
	if not scheme.is_empty():
		var masonry := ShaderMaterial.new()
		masonry.shader = preload("res://environment/library_brick.gdshader")
		masonry.set_shader_parameter("clay", Color(scheme.clay))
		masonry.set_shader_parameter("mortar", Color(scheme.mortar))
		for label in ["Brick library", "Brick gable"]:
			var part := model.find_child(label, true, false) as MeshInstance3D
			part.material_override = masonry
		if scheme.get("outline", false):
			var sign_label := model.get_node("Localized venue name") as Label3D
			sign_label.outline_modulate = Color("#30281e")
			sign_label.outline_size = 9
	var front := MeshInstance3D.new()
	front.name = "Reading room glazing"
	front.mesh = _reading_room(panes, scheme.get("drops", [.58, .34, .34, .58]))
	front.position.y = (panes[0] as MeshInstance3D).position.y
	front.material_override = glass
	model.add_child(front)
	for pane: MeshInstance3D in panes:
		pane.layers = 0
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

func _install_copper(model: Node3D) -> void:
	var cap := model.find_child("Copper ridge cap", true, false) as MeshInstance3D
	var panels := model.find_children("Pitched copper roof*", "MeshInstance3D", true, false)
	panels.append(cap)
	if roof == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for panel: MeshInstance3D in panels:
			surface.append_from(panel.mesh, 0, panel.transform)
		var finish := ShaderMaterial.new()
		finish.shader = preload("res://environment/library_copper.gdshader")
		surface.set_material(finish)
		roof = surface.commit()
	var cover := MeshInstance3D.new()
	cover.name = "Library copper sheets"
	cover.mesh = roof
	cap.get_parent().add_child(cover)
	for panel in panels:
		panel.free()

# Model the exposed stone around the pane instead of a solid slab behind it.
# Local -X faces the street. The sill falls 22 mm towards the drip edge.
func _window_stone(material: Material) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	var block := BoxMesh.new()
	block.size = Vector3.ONE
	for side: float in [-1, 1]:
		var jamb := Transform3D(Basis.from_scale(Vector3(.16,1.74,.10)), Vector3(-.065,0,side*.73))
		surface.append_from(block, 0, jamb)
	var head := Transform3D(Basis.from_scale(Vector3(.16,.115,1.56)), Vector3(-.065,.9275,0))
	surface.append_from(block, 0, head)
	var sill := BoxMesh.new()
	sill.size = Vector3(.245,.115,1.63)
	var arrays := sill.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var slope := .022 / sill.size.x
	for i in points.size():
		if points[i].y > 0:
			points[i].y += (points[i].x + sill.size.x * .5) * slope
		if normals[i].y > .9:
			normals[i] = Vector3(-slope,1,0).normalized()
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	var ledge := ArrayMesh.new()
	ledge.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	surface.append_from(ledge, 0, Transform3D(Basis.IDENTITY, Vector3(-.1075,-.9275,0)))
	return surface.commit()

func _prepare_windows(model: Node3D) -> void:
	# Use the side-wall profiles for three pairs of rear windows. Each
	# elevation has its own bounds so the walls can be culled separately.
	for label: String in ["Side limestone surround", "Side glazing", "Side window mullion"]:
		var source := model.find_child(label, true, false) as MeshInstance3D
		var profile: Mesh
		if label == "Side limestone surround":
			profile = _window_stone(source.get_active_material(0))
		else:
			var block := BoxMesh.new()
			block.size = source.get_aabb().size
			block.material = source.get_active_material(0)
			profile = block
			if label == "Side glazing":
				pane_mesh = profile
		var left: Array[Transform3D] = []
		var right: Array[Transform3D] = []
		var rear: Array[Transform3D] = []
		for part: MeshInstance3D in model.find_children(label + "*", "MeshInstance3D", true, false):
			var row := left if part.position.x < 0 else right
			var placement := part.transform
			if part.position.x > 0 and label == "Side limestone surround":
				placement.basis = Basis(Vector3.UP, PI)
			row.append(placement)
			members.append(model.get_path_to(part))
		# Side walls end at 6.60 m, the back at 6.35 m.
		var z := .25 - absf(source.position.x)
		for centre in [-4.25, 0.0, 4.25]:
			for offset in [-.84, .84]:
				rear.append(Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(centre + offset, source.position.y, z)))
		for row: Array in [left, right, rear]:
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = profile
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
		if parts[0].name.begins_with("Copper standing seam"):
			# The 35 mm raised folds keep their full profile and original transforms.
			var fold := BoxMesh.new()
			fold.size = parts[0].get_aabb().size
			var metal := parts[0].get_active_material(0).duplicate() as StandardMaterial3D
			metal.cull_mode = BaseMaterial3D.CULL_BACK
			fold.material = metal
			batch.mesh = fold
		batch.instance_count = parts.size()
		for i in parts.size():
			var part: MeshInstance3D = parts[i]
			batch.set_instance_transform(i, local * part.global_transform)
			members.append(model.get_path_to(part))
		batches.append(batch)

# Build once from the imported shelves, including the narrower bays beside the entrance.
func _display_books(model: Node3D) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var card := QuadMesh.new()
	card.size = Vector2.ONE
	var solid := box.surface_get_arrays(0)
	var print_face := card.surface_get_arrays(0)
	var palette := [Color("#3885a0"), Color("#e0a247"), Color("#ca5241"),
		Color("#5a9579"), Color("#83638a"), Color("#e4c782"), Color("#385377")]
	var paper := Color("#ede2c5")
	var row := 0
	for shelf: MeshInstance3D in model.find_children("Display shelf*", "MeshInstance3D", true, false):
		var bounds := shelf.transform * shelf.get_aabb()
		var scale_x := bounds.size.x / 2.14
		var base := Vector3(bounds.get_center().x, bounds.end.y, bounds.get_center().z)
		var direction := -1.0 if row % 3 == 1 else 1.0
		for i in 11:
			var code := (i * 17 + row * 13 + i * row * 3) % 29
			var cloth: Color = palette[(i * 3 + row * 2 + i / 3) % palette.size()]
			var accent: Color = palette[(i * 3 + row * 2 + i / 3 + 3) % palette.size()]
			if i < 9:
				var h := .196 + .024 * ((code + i*i) % 6)
				var w := (.099 + .012 * (code % 4)) * scale_x
				var center := base + Vector3((-.96 + .161*i)*scale_x*direction, h*.5, .006)
				_book_part(surface, solid, center, Vector3(w,h,.116), cloth)
				_book_part(surface, print_face, center + Vector3(0,.034-h*.5,.059), Vector3(w*.71,.024,1), paper)
				_book_part(surface, print_face, center + Vector3(0,h*.25,.059), Vector3(w*.86,.011,1), accent)
			else:
				var height := .273 + .022 * (code % 4)
				var center := base + Vector3((.57 + .30*(i-9))*scale_x*direction, height*.5, .014)
				_book_part(surface, solid, center, Vector3(.226*scale_x,height,.036), cloth)
				_book_part(surface, solid, center - Vector3(0,0,.029), Vector3(.209*scale_x,height-.016,.022), paper, true)
				for line in 2:
					_book_part(surface, print_face, center + Vector3(0,height*.33-.018*line,.019),
						Vector3((.135-.043*line)*scale_x,.008,1), paper)
				# A small harbour scene on the cover, with the sun on alternating sides.
				_book_part(surface, print_face, center + Vector3(0,-.025,.019), Vector3(.172*scale_x,.12,1), accent)
				_book_part(surface, print_face, center + Vector3(0,-.068,.020), Vector3(.172*scale_x,.034,1), palette[6])
				_book_part(surface, print_face, center + Vector3(.046*direction*scale_x,.006,.020), Vector3(.029*scale_x,.029,1), paper)
				var mast := center + Vector3(-.018*direction*scale_x,-.051,.021)
				for offset in [Vector2(-.031,0), Vector2(.012,.065), Vector2(.012,0)]:
					surface.set_normal(Vector3.BACK)
					surface.set_uv(Vector2.ZERO)
					surface.set_uv2(Vector2.ZERO)
					surface.set_color(paper)
					surface.add_vertex(mast + Vector3(offset.x*scale_x,offset.y,0))
		row += 1
	surface.index()
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/book_cloth.gdshader")
	finish.set_shader_parameter("weave", preload("res://art/surfaces/weave.png"))
	surface.set_material(finish)
	return surface.commit()

func _book_part(surface: SurfaceTool, shape: Array, center: Vector3, size: Vector3, tint: Color, pages := false) -> void:
	var vertices: PackedVector3Array = shape[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = shape[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = shape[Mesh.ARRAY_INDEX]
	var print_layer := vertices.size() == 4
	for i in indices:
		var normal := normals[i]
		# The shelf hides the binding base. The opaque recess hides all rear faces.
		# Each inset paper block also meets its cover at +Z.
		if normal.z < -.9 or (normal.y < -.9 and not pages) or (pages and normal.z > .9):
			continue
		var point := vertices[i]
		var uv := Vector2(point.x, point.y)
		var metres := Vector2(size.x, size.y)
		if absf(normal.x) > .5:
			uv.x = point.z
			metres.x = size.z
		elif absf(normal.y) > .5:
			uv.y = point.z
			metres.y = size.z
		surface.set_uv(uv + Vector2(.5, .5))
		surface.set_uv2(Vector2.ZERO if print_layer else -metres if pages else metres)
		surface.set_color(tint)
		surface.set_normal(normals[i])
		surface.add_vertex(center + vertices[i] * size)

# The facade hides the edges and backs. Keep pane height local for the same
# ceiling gradient as the doors, and bake the blind and bottom rail into strips.
func _reading_room(panes: Array[Node], drops: Array) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	panes.sort_custom(func(a: Node3D, b: Node3D): return a.position.x < b.position.x)
	for i in panes.size():
		var pane := panes[i] as MeshInstance3D
		var box := pane.get_aabb()
		var left := pane.position.x + box.position.x
		var right := pane.position.x + box.end.x
		var z := pane.position.z + box.end.z
		var drop: float = drops[i]
		var rail := box.end.y - drop
		var heights := [box.end.y, box.end.y - .06, rail, rail - .038, rail - .065, box.position.y]
		# Red controls the glass tint, green the transmitted room light.
		var tones := [Color(.53, .42, 0), Color(.22, .71, 0), Color(.30, .65, 0),
				Color(.96, .13, 0), Color(1, .68, 0), Color.WHITE]
		if drop == 0.0:
			heights = [box.end.y, box.position.y]
			tones = [Color.WHITE, Color.WHITE]
		for row in heights.size() - 1:
			for corner in [0, 1, 2, 2, 1, 3]:
				var level: int = row + (corner >> 1)
				surface.set_normal(Vector3.BACK)
				surface.set_color(tones[3] if row == 2 else tones[level])
				surface.add_vertex(Vector3(left if corner % 2 == 0 else right, heights[level], z))
	surface.index()
	return surface.commit()
