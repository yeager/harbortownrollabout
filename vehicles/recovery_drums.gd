extends RefCounted

var winding: ArrayMesh

func fit(model: Node3D) -> void:
	var drums := model.find_children("Recovery winch drum*", "MeshInstance3D", true, false)
	var discs := model.find_children("Wound recovery wire*", "MeshInstance3D", true, false)
	if drums.size() != 2 or discs.size() != 26:
		return
	if not winding:
		winding = _winding()
	for drum: MeshInstance3D in drums:
		# Seat the outside end against the cabinet wall, clear of the moving boom.
		drum.position.x = signf(drum.position.x) * .51
		var coil := MeshInstance3D.new()
		coil.name = "Wire and retaining flanges"
		coil.mesh = winding
		coil.visibility_range_end = 24.0
		drum.add_child(coil)
	for disc in discs:
		disc.hide()

func _winding() -> ArrayMesh:
	# A single radial profile replaces the hidden disc faces inside the drum.
	const SIDES := 24
	var profile := PackedVector2Array([
		Vector2(.187, -.19), Vector2(.222, -.19), Vector2(.228, -.185),
		Vector2(.228, -.174), Vector2(.222, -.169)])
	for turn in 13:
		var y := -.156 + turn * .026
		profile.append(Vector2(.194, y - .013))
		profile.append(Vector2(.203, y))
	profile.append(Vector2(.194, .169))
	for i in range(4, -1, -1):
		profile.append(Vector2(profile[i].x, -profile[i].y))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in profile.size():
		var ring := profile[row]
		var flange := row < 5 or row >= profile.size() - 5
		var color := Color("#586574") if flange else Color("#b2b5b4")
		if is_equal_approx(ring.x, .194):
			color = Color("#626c73")
		surface.set_color(color)
		for i in SIDES:
			var angle := TAU * i / SIDES
			surface.add_vertex(Vector3(ring.x * cos(angle), ring.y, ring.x * sin(angle)))
			if row > 0:
				var a := row * SIDES + i
				var b := row * SIDES + (i + 1) % SIDES
				for vertex in [a-SIDES, b-SIDES, a, a, b-SIDES, b]:
					surface.add_index(vertex)
	surface.generate_normals()
	var steel := StandardMaterial3D.new()
	steel.vertex_color_use_as_albedo = true
	steel.vertex_color_is_srgb = true
	steel.metallic = .68
	steel.roughness = .39
	surface.set_material(steel)
	return surface.commit()
