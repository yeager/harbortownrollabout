extends RefCounted

# The imported slats share a local origin at the centre of each blade.
static func _blade() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Cross section in Y/Z. Roll the upper lip into a narrow satin highlight.
	var profile := PackedVector2Array([
		Vector2(-.004, -.002), Vector2(-.003, .006), Vector2(.001, .008),
		Vector2(.003, .007), Vector2(.004, -.002)
	])
	for i in range(profile.size() - 1):
		var a := profile[i]
		var b := profile[i + 1]
		var normal := Vector3(0, a.y - b.y, b.x - a.x).normalized()
		surface.set_normal(normal)
		surface.set_color(Color("6b7074") if i == 2 else Color("262a2e"))
		for corner in [0, 2, 1, 1, 2, 3]:
			var p := a if corner < 2 else b
			surface.add_vertex(Vector3(-.548 if corner % 2 == 0 else .548, p.x, p.y))
	surface.index()
	return surface.commit()


static func fit(model: Node3D) -> void:
	# The spoiler and its supports share the car origin. Shorten the supports
	# about their feet on the hatch while preserving the thickness of the blade.
	const HATCH_Y := .828
	for support: MeshInstance3D in model.find_children("Molded rear spoiler pedestal*", "MeshInstance3D", true, false):
		support.scale.y = .70
		support.position.y = HATCH_Y * (1.0 - support.scale.y)
	var spoiler := model.find_child("Trailing edge spoiler", true, false) as MeshInstance3D
	spoiler.position.y = -.040

	var satin := StandardMaterial3D.new()
	satin.vertex_color_use_as_albedo = true
	satin.vertex_color_is_srgb = true
	satin.roughness = .36
	satin.metallic = .21
	var blade := _blade()
	for part: MeshInstance3D in model.find_children("Horizontal grille slat*", "MeshInstance3D", true, false):
		part.mesh = blade
		part.material_override = satin

	# Recess the uprights behind the blades and close both ends in one draw.
	var supports := SurfaceTool.new()
	supports.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rail := BoxMesh.new()
	rail.size = Vector3(.007, .184, .01)
	for x in [-.362, -.181, 0., .181, .362]:
		supports.append_from(rail, 0, Transform3D(Basis.IDENTITY, Vector3(x, .655, 2.070)))
	rail.size = Vector3(.013, .192, .022)
	for x in [-.551, .551]:
		supports.append_from(rail, 0, Transform3D(Basis.IDENTITY, Vector3(x, .655, 2.073)))
	var uprights := model.find_children("Grille upright*", "MeshInstance3D", true, false)
	var frame := uprights.pop_back() as MeshInstance3D
	frame.mesh = supports.commit()
	frame.position = Vector3.ZERO
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color("202328")
	trim.roughness = .57
	frame.material_override = trim
	for redundant in uprights:
		redundant.free()

	var glass := ShaderMaterial.new()
	glass.shader = preload("res://vehicles/teslo_glazing.gdshader")
	for pane: MeshInstance3D in model.find_children("*glass*", "MeshInstance3D", true, false):
		if pane.get_active_material(0).resource_name == "Blue-green laminated glazing":
			pane.material_override = glass
