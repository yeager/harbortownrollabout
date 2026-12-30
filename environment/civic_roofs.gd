extends RefCounted

static func felt_roof(roof: MeshInstance3D) -> ShaderMaterial:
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
	var felt := _mineral_felt()
	var slab := ArrayMesh.new()
	for faces in [shell, deck]:
		arrays[Mesh.ARRAY_INDEX] = faces
		slab.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	slab.surface_set_material(0, roof.get_active_material(0))
	slab.surface_set_material(1, felt)
	roof.mesh = slab
	return felt

static func police_roof(model: Node3D) -> ShaderMaterial:
	var station := model.get_node("Polisstation") as Node3D
	var roof := station.get_node("Parapet") as MeshInstance3D
	var top := roof.position.y + roof.get_aabb().end.y
	var metal := _surface("83919a", .57, .41)
	var recess := _surface("262e34", .18, .66)
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	# Keep the rounded housings. The small service parts share two finishes.
	for pattern in ["Roof ventilation *", "Ventilation support rail*"]:
		for part: MeshInstance3D in station.find_children(pattern, "MeshInstance3D", false, false):
			if part.name.begins_with("Roof ventilation casing"):
				continue
			var dark := "intake" in part.name or "handle" in part.name or "rail" in part.name
			var bounds := part.get_aabb()
			var local := Transform3D(Basis.from_scale(bounds.size), bounds.get_center())
			var surface := recess if dark else metal
			surface.append_from(box, 0, part.transform * local)
			part.free()
	for side in [-1, 1]:
		var center := Vector3(side * 2.7, 9.72, -1.15)
		# Cap flashing, gasket and side catches on the removable lid.
		_add(metal, box, center + Vector3(0,.40,0), Vector3(1.79,.042,1.48))
		_add(recess, box, center + Vector3(0,.374,0), Vector3(1.74,.015,1.43))
		for x in [-.79,.79]:
			for z in [-.71,.71]:
				_add(metal, box, center + Vector3(x,.23,z), Vector3(.052,.25,.036))
		# Strainer bars over a dark throat aligned with the two rear downpipes.
		var drain := Vector3(side * 6.14, top, -4.27)
		_add(metal, box, drain + Vector3.UP * .009, Vector3(.43,.018,.49))
		_add(recess, box, drain + Vector3.UP * .021, Vector3(.34,.012,.39))
		for bar in range(-3,4):
			_add(metal, box, drain + Vector3(bar * .045,.035,0), Vector3(.018,.022,.42))
		_add(metal, box, Vector3(side * 6.59,top + .034,0), Vector3(.13,.092,9.30))
		_add(metal, box, Vector3(0,top + .034,side * 4.58), Vector3(13.05,.092,.14))
	var fittings := MeshInstance3D.new()
	fittings.name = "Roof plant fittings and drains"
	fittings.mesh = recess.commit(metal.commit())
	station.add_child(fittings)
	return felt_roof(roof)

static func _surface(color: String, metallic: float, roughness: float) -> SurfaceTool:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(color)
	finish.metallic = metallic
	finish.roughness = roughness
	var batch := SurfaceTool.new()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	batch.set_material(finish)
	return batch

static func _add(surface: SurfaceTool, box: BoxMesh, center: Vector3, size: Vector3) -> void:
	surface.append_from(box, 0, Transform3D(Basis.from_scale(size), center))

static func _mineral_felt() -> ShaderMaterial:
	var felt := ShaderMaterial.new()
	felt.shader = preload("res://environment/fire_roof.gdshader")
	felt.set_shader_parameter("mineral", preload("res://art/surfaces/mineral.png"))
	felt.set_shader_parameter("grain_normal", preload("res://art/surfaces/fine_grain_normal.png"))
	felt.set_shader_parameter("grain_rm", preload("res://art/surfaces/fine_grain_rm.png"))
	return felt

# Only the exposed face is visible between the four parapets. Keep the deck
# and fixed hardware in local building space so all seven sites share them.
static func clinic_deck(home: Node3D) -> ArrayMesh:
	var sheet := home.find_child("Roof membrane", true, false) as MeshInstance3D
	var top := sheet.position.y + sheet.get_aabb().end.y
	var deck := SurfaceTool.new()
	deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	deck.set_material(_mineral_felt())
	var quad := QuadMesh.new()
	quad.size = Vector2(sheet.get_aabb().size.x, sheet.get_aabb().size.z)
	deck.append_from(quad, 0, Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.UP * top))
	var metal := _surface("92a3ab", .56, .39)
	var rubber := _surface("263138", .04, .85)
	var tread := _surface("a4563f", .02, .86)
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	for part: MeshInstance3D in clinic_parts(home):
		var bounds := part.get_aabb()
		var transform := part.transform.translated_local(bounds.get_center())
		var dark := "membrane" in part.name or "well" in part.name or "upstand" in part.name
		var surface := rubber if dark else metal
		if "well" in part.name or "flange" in part.name:
			var disc := CylinderMesh.new()
			disc.radial_segments = 24
			disc.rings = 0
			disc.top_radius = bounds.size.x * .5
			disc.bottom_radius = disc.top_radius
			disc.height = bounds.size.y
			surface.append_from(disc, 0, transform)
		else:
			surface.append_from(box, 0, transform * Transform3D(Basis.from_scale(bounds.size), Vector3.ZERO))
	var unit := home.find_child("Roof ventilation enclosure", true, false) as MeshInstance3D
	var center := unit.position
	_add(metal, box, center + Vector3(0,.35,0), Vector3(2.30,.04,1.76))
	_add(rubber, box, center + Vector3(0,.015,.844), Vector3(1.94,.533,.013))
	# Two removable panels on the side facing the maintenance path.
	for side in [-1, 1]:
		var panel := center + Vector3(side * .51,.025,-.845)
		_add(rubber, box, panel, Vector3(.998,.50,.024))
		_add(metal, box, panel + Vector3(0,0,-.015), Vector3(.966,.47,.02))
		_add(rubber, box, panel + Vector3(-side * .39,0,-.037), Vector3(.04,.145,.035))
	var hatch := Vector3(-2.70,top,-3.62)
	_add(rubber, box, hatch + Vector3.UP * .107, Vector3(1.05,.22,1.30))
	_add(metal, box, hatch + Vector3.UP * .241, Vector3(1.13,.061,1.38))
	for z in [-.42,.42]:
		_add(rubber, box, hatch + Vector3(-.54,.21,z), Vector3(.10,.10,.135))
	for z in [-.10,.10]:
		_add(rubber, box, hatch + Vector3(.43,.30,z), Vector3(.034,.074,.033))
	_add(rubber, box, hatch + Vector3(.43,.34,0), Vector3(.034,.031,.23))
	for i in 11:
		_add(tread, box, hatch + Vector3(.86 + .52 * i,.014,0), Vector3(.50,.034,.84))
	return tread.commit(rubber.commit(metal.commit(deck.commit())))

static func clinic_parts(home: Node3D) -> Array[Node]:
	var parts := home.find_children("Roof drain *", "MeshInstance3D", true, false)
	for pattern in ["Membrane upstand*", "Roof ventilation louvre*"]:
		parts.append_array(home.find_children(pattern, "MeshInstance3D", true, false))
	return parts
