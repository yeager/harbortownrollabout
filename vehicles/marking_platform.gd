extends RefCounted
## Static paint equipment in carrier coordinates. The moving spray arm stays separate.

const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
const RoundedPanel = preload("res://vehicles/rounded_vehicle_panel.gd")
const GROUP := "Marking platform equipment"
const KEY := "marking-platform/v4"

var yard
var root: Node3D
var parts: Array[MeshInstance3D] = []
var fittings: Dictionary = {}

const GAUGE_RADIUS := .11
static var gauge_mesh: ArrayMesh

static func fit_gauge_wheel(pivot: Node3D) -> void:
	const Rings = preload("res://scripts/refuse_wheel_trim.gd")
	if not gauge_mesh:
		# Revolve the shoulder and pressed dish together so the hub has no
		# hidden cylinder walls. The axle ends meet the cheek pins at 48 mm.
		var half := SurfaceTool.new()
		half.begin(Mesh.PRIMITIVE_TRIANGLES)
		half.set_smooth_group(0)
		half.set_color(Color("#28292a"))
		Rings.append_ring(half, Vector3.ZERO, 24, [Vector2(0,GAUGE_RADIUS),
			Vector2(.032,GAUGE_RADIUS), Vector2(.0415,.101)])
		half.set_smooth_group(-1)
		Rings.append_ring(half, Vector3.ZERO, 24, [Vector2(.0415,.101), Vector2(.0415,.067)])
		half.set_color(Color("#98948a"))
		Rings.append_ring(half, Vector3.ZERO, 24, [Vector2(.0415,.067),
			Vector2(.044,.061), Vector2(.035,.052), Vector2(.035,.026)])
		half.set_color(Color("#4b5155"))
		Rings.append_ring(half, Vector3.ZERO, 24, [Vector2(.035,.026),
			Vector2(.048,.023), Vector2(.048,0)])
		half.set_color(Color("#b6b3a8"))
		for i in 4:
			var angle := TAU * i / 4
			Rings.append_ring(half, Vector3(0,cos(angle),sin(angle)) * .041, 6,
				[Vector2(.034,.006), Vector2(.040,.006), Vector2(.040,0)])
		half.generate_normals()
		half.index()
		var face := half.commit()
		var wheel := SurfaceTool.new()
		wheel.begin(Mesh.PRIMITIVE_TRIANGLES)
		wheel.append_from(face, 0, Transform3D.IDENTITY)
		wheel.append_from(face, 0, Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		var finish := StandardMaterial3D.new()
		finish.vertex_color_use_as_albedo = true
		finish.vertex_color_is_srgb = true
		finish.roughness = .67
		var imported := ImporterMesh.new()
		imported.add_surface(Mesh.PRIMITIVE_TRIANGLES, wheel.commit_to_arrays(), [], {}, finish)
		imported.generate_lods(60.0, 0.0, [])
		gauge_mesh = imported.get_mesh()
	var part := MeshInstance3D.new()
	part.name = "Gauge wheel"
	part.mesh = gauge_mesh
	pivot.add_child(part)


# The rear face sits inside the grille recess. Taper both ends of the pressed hood.
static func _vent_hood() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var points := [
		Vector3(0,.024,-.35), Vector3(0,-.016,-.35), Vector3(.035,-.016,-.325),
		Vector3(0,.024,.35), Vector3(0,-.016,.35), Vector3(.035,-.016,.325)]
	for index in [0,2,5, 0,5,3, 2,1,4, 2,4,5, 0,1,2, 3,5,4]:
		var p: Vector3 = points[index]
		surface.set_uv(Vector2(p.z, p.y - p.x))
		surface.add_vertex(p)
	surface.generate_normals()
	surface.generate_tangents()
	surface.index()
	return surface.commit()

func build(builder, parent: Node3D) -> void:
	if Fixed.restore_lod_cached(parent, GROUP, KEY):
		return
	yard = builder
	root = parent
	var steel := _finish("#a3b2b9", .37, .68)
	var rubber := _finish("#252c33", .81)
	var teal := _finish("#347270", .39)
	var yellow := _finish("#e7a921", .45)
	var enamel := _finish("#aaaead", .41)
	var hood := _vent_hood()
	_box("Generator", Vector3(0, 1.75, -.60), Vector3(1.86, 1.04, 1.53), teal, .065)
	for side in [-1, 1]:
		var x: float = side * .60
		var rail: float = side * 1.077
		_box("Grille recess", Vector3(side * .931, 1.77, -.81), Vector3(.016, .71, .76), rubber)
		for row in 7:
			var vent := MeshInstance3D.new()
			vent.mesh = hood
			vent.material_override = teal
			vent.position = Vector3(side * .937, 1.50 + row * .09, -.81)
			if side < 0: vent.rotation.y = PI
			root.add_child(vent)
			parts.append(vent)
		_box("Access door", Vector3(side * .937, 1.77, -.13), Vector3(.025, .72, .46), teal)
		_box("Recessed pull", Vector3(side * .953, 1.78, -.21), Vector3(.013, .15, .043), rubber)
		# Circular collars follow the tank wall without protruding square corners.
		_tube(Vector3(x, 1.23, 1.10), Vector3(x, 2.50, 1.10), .48, enamel, 24, false)
		for height in [1.29, 2.36]:
			_tube(Vector3(x, height - .04, 1.10), Vector3(x, height + .04, 1.10), .492, steel)
		_tube(Vector3(x, 2.50, 1.10), Vector3(x, 2.53, 1.10), .302, rubber, 24, false)
		_tube(Vector3(x, 2.53, 1.10), Vector3(x, 2.59, 1.10), .29, steel, 24, false)
		for dz in [-.09, .09]:
			_box("Handle foot", Vector3(x, 2.62, 1.10 + dz), Vector3(.029, .06, .029), rubber)
		_box("Filler handle", Vector3(x, 2.66, 1.10), Vector3(.034, .028, .212), rubber)
		# The outlets meet the transverse header behind the vessels.
		_tube(Vector3(x, 1.54, 1.57), Vector3(x, 1.54, 1.66), .072, steel)
		_tube(Vector3(x, 1.54, 1.66), Vector3(x, 1.54, 1.82), .044, rubber)
		_tube(Vector3(x, 1.54, 1.72), Vector3(x, 1.67, 1.72), .023, steel)
		_box("Shutoff lever", Vector3(x, 1.68, 1.72), Vector3(.19, .026, .038), yellow)
		_box("Toe board", Vector3(rail, 1.324, 2.77), Vector3(.058, .188, 2.12), yellow)
		for z in [1.76, 2.77, 3.78]:
			_box("Stanchion", Vector3(rail, 1.70, z), Vector3(.052, .94, .052), steel)
		for h in [1.77, 2.17]:
			_tube(Vector3(rail, h, 1.734), Vector3(rail, h, 3.806), .032, yellow)
		_box("Side board", Vector3(rail, 1.31, -.65), Vector3(.058, .16, 1.88), yellow)
	_tube(Vector3(-.64, 1.54, 1.80), Vector3(.75, 1.54, 1.80), .045, steel)
	# Drop through a deck gland, then route aft to the flexible carriage lead.
	_paint_feed(rubber)
	_tube(Vector3(.73, 1.505, 1.80), Vector3(.73, 1.54, 1.80), .052, steel)
	_tube(Vector3(.89, 1.315, 3.32), Vector3(.89, 1.24, 3.32), .071, steel)
	_tube(Vector3(.89, 1.25, 3.32), Vector3(.89, .68, 3.30), .038, rubber)
	_box("Pedestal foot", Vector3(-.44, 1.26, 2.85), Vector3(.38, .06, .38), steel)
	_tube(Vector3(-.44, 1.29, 2.85), Vector3(-.44, 1.59, 2.85), .084, steel)
	_box("Seat cushion", Vector3(-.44, 1.66, 2.85), Vector3(.47, .14, .48), rubber, .052)
	_box("Backrest", Vector3(-.44, 1.86, 3.11), Vector3(.47, .43, .09), rubber, .04)
	# Leave knee room between the seat edge and the instrument pedestal.
	_box("Console foot", Vector3(-.44, 1.25, 2.08), Vector3(.27, .04, .23), steel)
	_tube(Vector3(-.44, 1.27, 2.08), Vector3(-.44, 1.96, 2.08), .052, steel)
	_box("Regulator cabinet", Vector3(-.44, 2.045, 2.08), Vector3(.56, .26, .18), teal, .023)
	_box("Switch shelf", Vector3(-.44, 1.94, 2.23), Vector3(.56, .048, .17), steel)
	var major_tick := QuadMesh.new()
	major_tick.size = Vector2(.004, .012)
	var minor_tick := QuadMesh.new()
	minor_tick.size = Vector2(.002, .006)
	for side in [-1, 1]:
		var dial := Vector3(-.44 + side*.132, 2.061, 2.17)
		_tube(dial, dial + Vector3.BACK*.024, .077, steel, 24, false)
		_tube(dial + Vector3.BACK*.024, dial + Vector3.BACK*.029, .064, enamel, 24, false)
		_tube(dial + Vector3.BACK*.032, dial + Vector3(side*.026,.041,.032), .005, rubber)
		_tube(dial + Vector3.BACK*.028, dial + Vector3.BACK*.039, .011, rubber)
		# Printed scale on the enamel face, below the raised pointer.
		for tick in 25:
			var angle := (tick - 12) * PI / 16.0
			var edge := Vector3(sin(angle), cos(angle), 0)
			var ink := major_tick if tick % 3 == 0 else minor_tick
			var mark := MeshInstance3D.new()
			mark.mesh = ink
			mark.material_override = rubber
			mark.position = dial + edge * (.058 - ink.size.y * .5) + Vector3.BACK * .0295
			mark.rotation.z = -angle
			root.add_child(mark)
			parts.append(mark)
		var stem := Vector3(-.44 + side*.034, 1.964, 2.254)
		_tube(stem, stem + Vector3.UP*.021, .034, rubber)
		_tube(stem, stem + Vector3.UP*.055, .012, steel)
		_tube(stem + Vector3.UP*.050, stem + Vector3.UP*.085, .029, yellow)
	Fixed.build_lod_cached(root, parts, GROUP, KEY)
	# Use existing mesh UVs to avoid three texture projections per sample.
	for surface in [steel, rubber, teal, yellow, enamel]:
		var texture := "brushed" if surface == steel else ("rubber" if surface == rubber else "paint")
		preload("res://art/surfaces/model_finish.gd").apply_microfinish(surface, texture)
		surface.albedo_texture = preload("res://art/surfaces/model_finish.gd").TILES[texture]
		surface.normal_texture = surface.detail_normal
		surface.normal_enabled = true
		surface.normal_scale = .35
		surface.uv1_scale = Vector3(3, 3, 1)

func build_carriage(builder, carriage: Node3D) -> void:
	const LABEL := "Spray carriage hardware"
	const CACHE := "marking-carriage/v3"
	if Fixed.restore_lod_cached(carriage, LABEL, CACHE):
		return
	yard = builder
	root = carriage
	var steel := _finish("#a3b2b9", .37, .68)
	var rubber := _finish("#252c33", .81)
	var yellow := _finish("#e7a921", .45)
	var brass := _finish("#b19866", .42, .61)
	_box("Carriage casting", Vector3.ZERO, Vector3(.31,.14,.42), rubber, .025)
	_box("Height bracket", Vector3(0,-.17,0), Vector3(.14,.28,.13), steel)
	_box("Spray shield", Vector3(0,-.24,0), Vector3(.42,.095,.58), yellow, .014)
	for x in [-.12,.12]:
		# Twin front guns with wrench flats and a fork guarding each spray tip.
		_tube(Vector3(x,-.304,-.13), Vector3(x,-.38,-.13), .044, steel, 10)
		_tube(Vector3(x,-.38,-.13), Vector3(x,-.405,-.13), .036, brass, 6, false)
		_tube(Vector3(x,-.405,-.13), Vector3(x,-.441,-.13), .023, rubber, 8, false)
		_tube(Vector3(x,-.441,-.13), Vector3(x,-.465,-.13), .013, brass, 6, false)
		for side in [-1, 1]:
			_box("Tip guard", Vector3(x + side*.026,-.449,-.13),
				Vector3(.011,.046,.023), yellow).rotation.z = side*.34
		# Rear bead valves spread reflective beads behind the paint tips.
		_tube(Vector3(x,-.305,.13), Vector3(x,-.363,.13), .041, steel, 10)
		_tube(Vector3(x,-.363,.13), Vector3(x,-.374,.13), .036, rubber, 8, false)
		_tube(Vector3(x,-.374,.13), Vector3(x,-.403,.13), .031, brass, 6, false)
		_tube(Vector3(x,-.403,.13), Vector3(x,-.433,.13), .017, steel, 8, false)
		_box("Diffuser clamp", Vector3(x,-.411,.111), Vector3(.021,.042,.014), steel)
		_box("Bead diffuser", Vector3(x,-.448,.135),
			Vector3(.084,.006,.061), steel).rotation.x = .55
		_tube(Vector3(x,-.025,-.11), Vector3(x,-.31,-.13), .016, rubber, 6, false, false)
		_tube(Vector3(x,-.02,.09), Vector3(x,-.31,.13), .018, rubber, 6, false, false)
		for z in [-.13,.13]:
			_tube(Vector3(x,-.307,z), Vector3(x,-.286,z), .038, steel, 8, false, false)
	# The tyre spans x=.2385 to .3215. Both cheeks sit outside the rotating hub.
	_box("Fork bridge", Vector3(.27,-.264,.20), Vector3(.19,.047,.085), steel, .008)
	for x in [.21,.35]:
		_box("Fork cheek", Vector3(x,-.411,.20), Vector3(.028,.286,.066), steel, .007)
		_tube(Vector3(x-.014,-.55,.20), Vector3(x+.014,-.55,.20), .035, steel)
		_tube(Vector3(x-.022,-.55,.20), Vector3(x+.022,-.55,.20), .019, brass)
		_box("Safety stripe", Vector3(x,-.345,.20), Vector3(.030,.061,.068), yellow)
	Fixed.build_lod_cached(root, parts, LABEL, CACHE)

func _paint_feed(rubber: Material) -> void:
	# Two quarter bends in the vertical plane between the header and deck gland.
	const SIDES := 8
	const STEPS := 3
	const BEND := .105
	var start := Vector3(.73, 1.515, 1.80)
	var end := Vector3(.89, 1.305, 3.32)
	var along := (end - start).slide(Vector3.UP).normalized()
	var axis := along.cross(Vector3.UP)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := 0.0
	var previous := start
	for ring in 2 * (STEPS + 1):
		var angle := (ring % (STEPS + 1)) * PI * .5 / STEPS
		if ring > STEPS:
			angle = PI * .5 - angle
		var offset := (Vector3.DOWN * sin(angle) + along * (1.0 - cos(angle))) * BEND
		var center := start + offset if ring <= STEPS else end - offset
		length += previous.distance_to(center)
		previous = center
		var tangent := Vector3.DOWN * cos(angle) + along * sin(angle)
		for edge in SIDES + 1:
			var phase := TAU * edge / SIDES
			var normal := axis * cos(phase) + tangent.cross(axis) * sin(phase)
			surface.set_normal(normal)
			surface.set_uv(Vector2(float(edge) / SIDES, length / (.038 * TAU)))
			surface.add_vertex(center + normal * .038)
			if ring > 0 and edge < SIDES:
				var a := (ring - 1) * (SIDES + 1) + edge
				var b := a + SIDES + 1
				for index in [a, b, a + 1, a + 1, b, b + 1]:
					surface.add_index(index)
	surface.generate_tangents()
	var hose := MeshInstance3D.new()
	hose.name = "Paint feed"
	hose.mesh = surface.commit()
	hose.material_override = rubber
	root.add_child(hose)
	parts.append(hose)

func _finish(color: String, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(color)
	finish.roughness = roughness
	finish.metallic = metallic
	return finish

func _box(label: String, at: Vector3, size: Vector3, finish: Material, radius := 0.0) -> MeshInstance3D:
	var part: MeshInstance3D = yard._box(root, label, size, at, Color.WHITE)
	if radius > 0.0:
		part.mesh = RoundedPanel.build(size, radius)
	part.material_override = finish
	parts.append(part)
	return part

func _tube(a: Vector3, b: Vector3, radius: float, finish: Material, segments := 0, cap_start := true, cap_end := true) -> void:
	var part: MeshInstance3D = yard._cylinder(root, "Plumbing", radius, a.distance_to(b), (a + b) * .5, Color.WHITE, b - a)
	# Narrow fittings need fewer facets than the tanks. Never edit the shared yard cylinder.
	if radius < .10 or not cap_start or not cap_end:
		var key := [part.mesh, segments, cap_start, cap_end]
		if not fittings.has(key):
			var fitting := part.mesh.duplicate() as CylinderMesh
			fitting.radial_segments = segments if segments else (8 if radius < .05 else 12)
			fitting.cap_bottom = cap_start
			fitting.cap_top = cap_end
			fittings[key] = fitting
		part.mesh = fittings[key]
	part.material_override = finish
	parts.append(part)
