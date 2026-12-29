extends RefCounted

# Keep the curved, individually clipped bars, with one surface per finish.
static func _lattice(model: Node3D, pattern: String) -> void:
	var bars := model.find_children(pattern, "MeshInstance3D", true, false)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bar: MeshInstance3D in bars:
		st.append_from(bar.mesh, 0, bar.transform)
	var grille := bars.pop_back() as MeshInstance3D
	st.set_material(grille.get_active_material(0))
	grille.mesh = st.commit()
	grille.transform = Transform3D.IDENTITY
	for bar in bars:
		bar.free()


# Section from projector to the outer gasket. Local Y points out of the bonnet.
static func _reflector(radius: float) -> ArrayMesh:
	var profile := PackedVector2Array([
		Vector2(.24, .063), Vector2(.32, .068), Vector2(.39, .068),
		Vector2(.46, .063), Vector2(.72, .064), Vector2(.82, .072),
		Vector2(.87, .072), Vector2(.90, .064), Vector2(1., .063),
		Vector2(1., -.052)
	])
	var finishes := [Color("353941"), Color("d9dce1"), Color("44474a"),
		Color("c8c3b9"), Color("dedfdd"), Color("85898e"),
		Color("343638"), Color("24262b"), Color("37393b")]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		var a := Vector3(cos(TAU * i / 32.), 0, sin(TAU * i / 32.))
		var b := Vector3(cos(TAU * (i + 1) / 32.), 0, sin(TAU * (i + 1) / 32.))
		for j in range(1, profile.size()):
			var p := profile[j - 1]
			var q := profile[j]
			st.set_color(finishes[j - 1])
			for corner in [0, 2, 3, 0, 3, 1]:
				var r := p if corner < 2 else q
				var radial := a if corner % 2 == 0 else b
				# Alternate the outer reflector facets to break up the reflection.
				var facet: int = (i + corner % 2) % 2
				var lift := .0025 if facet and is_equal_approx(r.x, .72) else 0.0
				var normal := Vector3.UP * radius * (q.x - p.x) + radial * (p.y - q.y)
				if j in [4, 5]:
					normal += (b - a).normalized() * (.003 if i % 2 else -.003)
				st.set_normal(normal.normalized())
				st.add_vertex(Vector3.UP * (r.y + lift) + radial * r.x * radius)
	st.index()
	return st.commit()


# The reflector profiles are fixed. Keep paint and lighting overrides per car.
static var _large_reflector: ArrayMesh
static var _small_reflector: ArrayMesh


static func fit(model: Node3D) -> void:
	_lattice(model, "Grille clipped diamond bar*")
	_lattice(model, "Lower intake clipped diamond bar*")
	if _large_reflector == null:
		_large_reflector = _reflector(.104)
		_small_reflector = _reflector(.068)
	var chrome := StandardMaterial3D.new()
	chrome.vertex_color_use_as_albedo = true
	chrome.vertex_color_is_srgb = true
	chrome.roughness = .24
	chrome.metallic = .58
	for bezel: MeshInstance3D in model.find_children("Inset headlamp bezel*", "MeshInstance3D", true, false):
		var inner := absf(bezel.position.x) < .75
		bezel.mesh = _large_reflector if inner else _small_reflector
		bezel.transform = _seat(bezel.position.x, .060)
		bezel.material_override = chrome
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("849db0")
	glass.roughness = .13
	glass.metallic = .35
	for lens: MeshInstance3D in model.find_children("Headlamp lens*", "MeshInstance3D", true, false):
		lens.transform = _seat(lens.position.x, 0)
		var dome := SphereMesh.new()
		dome.radius = .033 if absf(lens.position.x) < .75 else .021
		dome.height = .034
		dome.radial_segments = 24
		dome.rings = 5
		dome.material = glass
		lens.mesh = dome


# Fit the two apertures to the different bonnet slopes at the centre and shoulder.
static func _seat(x: float, inset: float) -> Transform3D:
	var side := signf(x)
	var inner := absf(x) < .75
	var center := Vector3(.607 * side, .689, 2.29) if inner else Vector3(.788 * side, .718, 2.20)
	var tilt := Basis(Vector3.RIGHT, .510 if inner else .46)
	if not inner:
		tilt = Basis(Vector3.BACK, -.19 * side) * tilt
	return Transform3D(tilt, center - tilt.y * (inset + .012))
