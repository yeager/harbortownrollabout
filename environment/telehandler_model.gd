extends RefCounted
## Generic telescopic handler facing local -Z.

const PAINT := Color("#dba52d")
const FRAME := Color("#30383d")
const STEEL := Color("#88969a")
const RUBBER := Color("#24282a")
const GLASS := Color(.30, .50, .57, .42)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Telescopic handler"
	var frame: MeshInstance3D = yard._box(root, "Box-section chassis", Vector3(1.48,.46,4.68), Vector3(0,.70,.05), FRAME)
	yard._round_lift_panel(frame, .12)
	var fender_scene := preload("res://vehicles/telehandler_fender.glb").instantiate()
	var fender_mesh := (fender_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	fender_scene.free()
	var knuckles: Array[Node3D] = []
	for side in [-1, 1]:
		for z in [-1.45, 1.45]:
			var axle: Node3D = yard._pivot(root, "Steering knuckle", Vector3(side*.96,.58,z))
			knuckles.append(axle)
			_build_wheel(axle, yard, side)
			yard._cylinder(root, "Axle end", .16, .40, Vector3(side*.74,.58,z), STEEL, Vector3.RIGHT)
			var guard: MeshInstance3D = yard._box(root, "Wheel guard", Vector3(.44,.12,1.35), Vector3(side*.96,1.20,z), PAINT)
			guard.mesh = fender_mesh
		yard._box(root, "Chassis side rail", Vector3(.13,.25,3.8), Vector3(side*.72,.87,.10), PAINT)
	# The engine cover is a single Bob-generated mesh.
	var hood_source := preload("res://vehicles/telehandler_hood.glb").instantiate()
	var hood_mesh := hood_source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var hood := MeshInstance3D.new()
	hood.name = "Rounded engine cover"
	hood.mesh = _painted_cover(hood_mesh.mesh)
	var enamel: StandardMaterial3D = yard.city._material(PAINT, .43)
	enamel.albedo_texture = preload("res://art/surfaces/paint.png")
	enamel.normal_enabled = true
	enamel.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	enamel.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	enamel.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	hood.material_override = enamel
	hood.position = Vector3(.77,1.62,.75)
	root.add_child(hood)
	hood_source.free()
	_build_rear(root, yard)
	yard._cylinder(root, "Exhaust stack", .062, .79, Vector3(.94,2.24,1.39), FRAME)
	yard._cylinder(root, "Exhaust collar", .09, .09, Vector3(.94,2.03,1.39), STEEL)
	var cab: Node3D = yard._pivot(root, "Operator cab", Vector3(-.69,0,-.18))
	yard._box(cab, "Cab floor", Vector3(1.00,.13,1.78), Vector3(0,1.10,0), FRAME)
	var roof: MeshInstance3D = yard._box(cab, "Cab roof", Vector3(1.12,.16,1.86), Vector3(0,2.58,-.02), PAINT)
	yard._round_lift_panel(roof, .075)
	var glass: StandardMaterial3D = yard.city._material(GLASS, .16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Each closed pane has an outward face on both sides. Draw one layer per view.
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1, 1]:
		yard._shaft(cab, "Front cab pillar", Vector3(side*.47,1.20,-.84), Vector3(side*.49,2.51,-.59), .045, FRAME)
		yard._shaft(cab, "Rear cab pillar", Vector3(side*.47,1.20,.83), Vector3(side*.49,2.51,.79), .045, FRAME)
		var window: MeshInstance3D = yard._box(cab, "Side glazing", Vector3(.014,1.13,1.42), Vector3(side*.485,1.91,.05), GLASS)
		window.material_override = glass
		yard._box(cab, "Door latch", Vector3(.07,.045,.18), Vector3(side*.53,1.59,.48), STEEL)
		yard._shaft(cab, "Mirror stalk", Vector3(side*.48,2.29,-.58), Vector3(side*.72,2.28,-.77), .025, FRAME)
		yard._box(cab, "Mirror housing", Vector3(.08,.22,.15), Vector3(side*.72,2.28,-.77), FRAME)
	var windscreen: MeshInstance3D = yard._box(cab, "Windscreen", Vector3(.91,1.32,.018), Vector3(0,1.89,-.72), GLASS)
	windscreen.rotation.x = .18
	windscreen.material_override = glass
	var rear: MeshInstance3D = yard._box(cab, "Rear glazing", Vector3(.91,1.15,.018), Vector3(0,1.93,.81), GLASS)
	rear.material_override = glass
	_build_seat(cab, yard)
	var dash: MeshInstance3D = yard._box(cab, "Dashboard", Vector3(.82,.22,.24), Vector3(0,1.57,-.62), FRAME)
	dash.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((dash.mesh as BoxMesh).size, .045, 2)
	yard._box(cab, "Column pedestal", Vector3(.19,.31,.16), Vector3(0,1.32,-.62), FRAME)
	# Flush slats share the latch finish and need only their upward faces.
	var slat := PlaneMesh.new()
	slat.size = Vector2(.175, .007)
	for side in [-1, 1]:
		for row in 4:
			var vent := MeshInstance3D.new()
			vent.name = "Demister slat"
			vent.mesh = slat
			vent.material_override = yard.box_finishes[STEEL]
			vent.position = Vector3(side*.255, 1.681, -.675 + row*.014)
			cab.add_child(vent)
	var wheel: Node3D = yard._pivot(cab, "Steering wheel", Vector3(0,1.78,-.42))
	yard._add_dished_wheel(wheel, .14, .18, RUBBER, 24)
	yard._shaft(cab, "Steering column", Vector3(0,1.52,-.53), wheel.position, .035, FRAME)
	# The boom rotates about the rear chassis pin. Its inner section and
	# fork carriage remain children so their alignment follows the lift.
	var boom: Node3D = yard._pivot(root, "Boom lift pivot", Vector3(.04,1.53,1.65))
	yard._cylinder(root, "Boom pivot pin", .20, .58, boom.position, STEEL, Vector3.RIGHT)
	# The job advances the slider along local -Z. Keep the sleeve on that
	# axis and overlap it by 34 cm even at the full 1.5 m stroke.
	yard._beam(boom, "Boom heel", Vector3.ZERO, Vector3(0,-.42,-1.46), .45,.46, PAINT)
	yard._box(boom, "Outer boom", Vector3(.45,.46,1.86), Vector3(0,-.42,-2.29), PAINT)
	yard._box(boom, "Wear collar", Vector3(.49,.50,.13), Vector3(0,-.42,-3.17), FRAME)
	var extension: Node3D = yard._pivot(boom, "Telescopic section", Vector3(0,-.42,-2.86))
	yard._box(extension, "Inner boom", Vector3(.32,.33,2.88), Vector3(0,0,.04), FRAME)
	yard._box(extension, "Carriage clevis", Vector3(.35,.38,.22), Vector3(0,-.14,-1.35), PAINT)
	yard._cylinder(extension, "Carriage pin", .088,.46, Vector3(0,-.21,-1.40), STEEL, Vector3.RIGHT)
	var forks: Node3D = yard._pivot(extension, "Fork carriage pivot", Vector3(0,-.21,-1.40))
	var rams: Array[Dictionary] = []
	yard._box(forks, "Carriage top rail", Vector3(1.65,.13,.15), Vector3(0,.23,0), FRAME)
	yard._box(forks, "Carriage bottom rail", Vector3(1.65,.13,.15), Vector3(0,-.39,0), FRAME)
	if not fork_pair:
		fork_pair = _build_forks()
	var blades := MeshInstance3D.new()
	blades.name = "Forged forks"
	blades.mesh = fork_pair
	forks.add_child(blades)
	for side in [-1, 1]:
		yard._box(forks, "Carriage upright", Vector3(.12,.79,.14), Vector3(side*.72,-.06,0), FRAME)
		var barrel: Node3D = yard._pivot(root, "Lift cylinder", Vector3.ZERO)
		var piston: Node3D = yard._pivot(root, "Lift piston", Vector3.ZERO)
		yard._cylinder(barrel, "Cylinder barrel", .095, 1.0, Vector3(0,0,-.5), FRAME, Vector3.BACK)
		yard._cylinder(piston, "Piston rod", .055, 1.0, Vector3(0,0,-.5), STEEL, Vector3.BACK)
		rams.append({"barrel":barrel, "piston":piston, "base":Vector3(side*.25,.89,.53),
			"pin":Vector3(side*.25,-.19,-2.20)})
		yard._cylinder(boom, "Boom pivot boss", .16, .08, Vector3(side*.27,0,0), PAINT, Vector3.RIGHT)
		yard._box(cab, "Entry step", Vector3(.27,.055,.61), Vector3(side*.55,.67,.15), FRAME)
		for tread in 4:
			yard._box(cab, "Step grip", Vector3(.24,.018,.035), Vector3(side*.55,.704,-.07+tread*.14), STEEL)
		yard._box(root, "Front work lamp", Vector3(.22,.15,.07), Vector3(side*.61,1.04,-2.30), Color("#f1ead4"))
	_batch_fixed(root, yard)
	# All seven cab shafts share the same graphite finish. Keep the uniform tint.
	_batch_fixed(cab)
	_batch_fixed(boom, yard)
	_batch_fixed(forks, yard)
	pose_rams(boom, rams)
	return {"boom":boom, "extension":extension, "forks":forks, "steering_knuckles":knuckles, "rams":rams,
		"steering_wheel":wheel, "seat":cab.get_node("Seat cushion"),
		"boarding":yard._pivot(root, "Boarding point", Vector3(-1.65,.2,-.12))}

static var fork_pair: ArrayMesh

static func _build_forks() -> ArrayMesh:
	# Each station gives the outside and inside edges of the bent steel in Y/Z.
	# The flat carrying face meets the underside of the deck at -353 mm.
	var outside := PackedVector2Array([Vector2(.23,-.035), Vector2(-.37,-.035),
		Vector2(-.418,-.054), Vector2(-.445,-.107), Vector2(-.445,-.34),
		Vector2(-.407,-.95), Vector2(-.377,-1.17), Vector2(-.37,-1.21)])
	var inside := PackedVector2Array([Vector2(.23,-.165), Vector2(-.318,-.165),
		Vector2(-.343,-.175), Vector2(-.353,-.195), Vector2(-.353,-.34),
		Vector2(-.353,-.95), Vector2(-.353,-1.17), Vector2(-.356,-1.21)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for side in [-1, 1]:
		var previous := PackedVector3Array()
		for i in outside.size():
			var width := .046 if i == outside.size() - 1 else .065
			var ring := PackedVector3Array()
			for corner in 4:
				var point := outside[i] if corner < 2 else inside[i]
				var x: float = side * .29 + (width if corner in [1, 2] else -width)
				ring.append(Vector3(x, point.x, point.y))
			if i == 0:
				_fork_face(surface, ring[3], ring[2], ring[1], ring[0], Color("#57595a"))
			else:
				for edge in 4:
					var next := (edge + 1) % 4
					var tint := Color("#494c4d")
					if edge == 2 and i >= 4:
						tint = Color("#a49f91")
					elif i >= 6:
						tint = Color("#77736a")
					_fork_face(surface, previous[edge], previous[next], ring[next], ring[edge], tint)
			previous = ring
		_fork_face(surface, previous[0], previous[1], previous[2], previous[3], Color("#b0a994"))
	var steel := StandardMaterial3D.new()
	steel.vertex_color_use_as_albedo = true
	steel.vertex_color_is_srgb = true
	steel.roughness = .49
	steel.metallic = .68
	surface.set_material(steel)
	surface.generate_normals()
	surface.index()
	return surface.commit()

static func _fork_face(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	surface.set_color(tint)
	for point in [a, b, c, a, c, d]:
		surface.add_vertex(point)

# The Bob cover has normals but no UVs. Project each triangle once at build
# time so the paint uses one texture lookup per map even in close views.
static func _painted_cover(source: Mesh) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.create_from(source, 0)
	surface.deindex()
	var arrays := surface.commit_to_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var result := SurfaceTool.new()
	result.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, points.size(), 3):
		var face := (points[i+1] - points[i]).cross(points[i+2] - points[i])
		var axis := face.abs().max_axis_index()
		for j in range(i, i+3):
			var p := points[j]
			result.set_uv(Vector2(p[(axis+1)%3], p[(axis+2)%3]) * 5.0)
			result.set_normal(normals[j])
			result.add_vertex(p)
	result.index()
	result.generate_tangents()
	return result.commit()

func _build_rear(root: Node3D, yard: Node3D) -> void:
	# Leave the centre open for the moving boom and the two lift rams.
	for side in [-1, 1]:
		var x: float = .04 + side * .31
		yard._beam(root, "Pivot cheek", Vector3(x,.88,1.90), Vector3(x,1.58,1.65), .095,.32, FRAME).set_meta("pivot_support", true)
		yard._beam(root, "Pivot brace", Vector3(x,.88,1.13), Vector3(x,1.44,1.66), .09,.14, FRAME)
		yard._cylinder(root, "Bearing cap", .105,.06, Vector3(x+side*.05,1.53,1.65), STEEL, Vector3.RIGHT)
	yard._box(root, "Engine cradle", Vector3(.27,.39,1.96), Vector3(.55,1.09,.75), FRAME)
	yard._box(root, "Hood lower seal", Vector3(.63,.04,2.01), Vector3(.77,1.26,.75), RUBBER)
	yard._box(root, "Side intake", Vector3(.018,.36,.78), Vector3(1.153,1.62,1.14), RUBBER)
	yard._box(root, "Rear intake", Vector3(.49,.36,.018), Vector3(.77,1.62,1.843), RUBBER)
	for i in 6:
		var y := 1.48 + i * .056
		yard._box(root, "Side cooling vane", Vector3(.041,.019,.735), Vector3(1.174,y,1.14), FRAME).rotation.z = -.36
		yard._box(root, "Rear cooling vane", Vector3(.455,.019,.041), Vector3(.77,y,1.864), FRAME).rotation.x = .36
	yard._box(root, "Service door seam", Vector3(.009,.56,.012), Vector3(1.151,1.57,.58), FRAME)
	yard._box(root, "Service latch", Vector3(.03,.055,.14), Vector3(1.16,1.75,.43), FRAME)
	var weight: MeshInstance3D = yard._box(root, "Rear counterweight", Vector3(1.64,.52,.36), Vector3(0,.96,2.30), FRAME)
	yard._round_lift_panel(weight, .105)
	yard._box(root, "Tow receiver", Vector3(.26,.17,.07), Vector3(0,.88,2.49), RUBBER)
	yard._box(root, "Tow pin", Vector3(.05,.20,.045), Vector3(0,.88,2.53), STEEL)
	for side in [-1, 1]:
		yard._box(root, "Lamp recess", Vector3(.34,.16,.04), Vector3(side*.53,1.025,2.49), RUBBER)
		yard._box(root, "Tail lens", Vector3(.18,.105,.025), Vector3(side*.48,1.025,2.517), Color("#b52921"))
		yard._box(root, "Indicator lens", Vector3(.075,.105,.025), Vector3(side*.62,1.025,2.517), Color("#f28716"))

static func pose_rams(boom: Node3D, rams: Array) -> void:
	for ram: Dictionary in rams:
		var base: Vector3 = ram.base
		var local_pin: Vector3 = ram.pin
		var pin: Vector3 = boom.transform * local_pin
		var joint := base.lerp(pin, .66)
		_place_ram_segment(ram.barrel, base, joint)
		_place_ram_segment(ram.piston, joint, pin)

static func _place_ram_segment(segment: Node3D, start: Vector3, end: Vector3) -> void:
	var span := end - start
	var basis := Basis.looking_at(span.normalized(), Vector3.UP)
	segment.transform = Transform3D(basis.scaled_local(Vector3(1, 1, span.length())), start)

func _build_wheel(axle: Node3D, yard: Node3D, side: int) -> void:
	var wheel: Node3D = yard._pivot(axle, "Wheel", Vector3.ZERO)
	wheel.set_meta("radius", .58)
	wheel.add_to_group("yard_wheels")
	yard._cylinder(wheel, "Tire carcass", .53, .36, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	yard._cylinder(wheel, "Recessed rim", .33, .035, Vector3(side*.19,0,0), PAINT, Vector3.RIGHT)
	yard._cylinder(wheel, "Axle hub", .15, .09, Vector3(side*.22,0,0), FRAME, Vector3.RIGHT)
	var nut_mesh := CylinderMesh.new()
	nut_mesh.radial_segments = 6
	nut_mesh.rings = 0
	nut_mesh.top_radius = .026
	nut_mesh.bottom_radius = .026
	nut_mesh.height = .035
	for lug in 8:
		var angle := TAU * lug / 8.0
		var nut: MeshInstance3D = yard._cylinder(wheel, "Wheel nut", .026, .035,
			Vector3(side*.222,cos(angle)*.24,sin(angle)*.24), STEEL, Vector3.RIGHT)
		nut.mesh = nut_mesh
	var tread := BoxMesh.new()
	tread.size = Vector3(.19,.075,.17)
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = tread
	instances.instance_count = 48
	for row in 24:
		for half in 2:
			var angle := TAU * (row + half*.24) / 24.0
			var across := -1.0 if half == 0 else 1.0
			var basis := Basis(Vector3.RIGHT, angle) * Basis(Vector3.UP, across*.35)
			var center := Vector3(across*.085, cos(angle)*.55, sin(angle)*.55)
			instances.set_instance_transform(row*2+half, Transform3D(basis, center))
	var blocks := MultiMeshInstance3D.new()
	blocks.multimesh = instances
	blocks.material_override = yard.city._material(RUBBER.darkened(.08), .92)
	wheel.add_child(blocks)
	_batch_fixed(wheel, yard)


func _build_seat(cab: Node3D, yard: Node3D) -> void:
	# Bridge the floor at 1.165 m to the cushion underside at 1.365 m.
	yard._box(cab, "Seat plinth", Vector3(.35,.03,.35), Vector3(0,1.18,.27), FRAME)
	yard._box(cab, "Suspension core", Vector3(.26,.14,.26), Vector3(0,1.265,.27), FRAME)
	for fold in 4:
		yard._box(cab, "Boot rib", Vector3(.29,.018,.29), Vector3(0,1.211+fold*.036,.27), FRAME)
	yard._box(cab, "Seat pan", Vector3(.44,.03,.39), Vector3(0,1.35,.27), FRAME)
	var cloth: StandardMaterial3D = yard.city._material(Color("#585e64"), .95)
	cloth.albedo_texture = preload("res://art/surfaces/weave.png")
	cloth.normal_enabled = true
	cloth.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	cloth.normal_scale = .35
	cloth.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	cloth.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	cloth.uv1_scale = Vector3(2, 2, 1)
	# The driver uses the cushion origin as the seating reference.
	var cushion: MeshInstance3D = yard._box(cab, "Seat cushion", Vector3(.39,.13,.48), Vector3(0,1.43,.27), RUBBER)
	cushion.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((cushion.mesh as BoxMesh).size, .055, 2)
	cushion.material_override = cloth
	var back: MeshInstance3D = yard._box(cab, "Seat back", Vector3(.39,.53,.12), Vector3(0,1.70,.445), RUBBER)
	back.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((back.mesh as BoxMesh).size, .055, 2)
	back.material_override = cloth
	back.rotation.x = .12
	for side in [-1, 1]:
		var bolster: MeshInstance3D = yard._box(cab, "Thigh bolster", Vector3(.10,.145,.43),
				Vector3(side*.214,1.448,.27), RUBBER)
		bolster.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((bolster.mesh as BoxMesh).size, .047, 2)
		bolster.material_override = cloth
		var wing: MeshInstance3D = yard._box(cab, "Backrest wing", Vector3(.105,.47,.14),
				Vector3(side*.208,1.698,.405), RUBBER)
		wing.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((wing.mesh as BoxMesh).size, .05, 2)
		wing.material_override = cloth
		wing.rotation.x = back.rotation.x

func _batch_fixed(root: Node3D, yard: Node3D = null) -> void:
	# Keep glazing and animated children separate from fixed opaque parts.
	var groups := {}
	var cylinders: StandardMaterial3D
	for child in root.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0:
			continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		# Yard cylinders differ only in tint. Keep the paint maps and glass separate.
		if yard != null and finish == yard.cylinder_finishes.get(finish.albedo_color):
			if cylinders == null:
				cylinders = finish.duplicate() as StandardMaterial3D
				cylinders.albedo_color = Color.WHITE
				cylinders.vertex_color_use_as_albedo = true
				cylinders.vertex_color_is_srgb = true
			finish = cylinders
		if not groups.has(finish): groups[finish] = []
		groups[finish].append(part)
	for finish in groups:
		var parts: Array = groups[finish]
		if parts.size() < 2: continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var colors := PackedColorArray()
		for part: MeshInstance3D in parts:
			for index in part.mesh.get_surface_count():
				surface.append_from(part.mesh, index, part.transform)
				if finish != cylinders: continue
				var tint := (part.material_override as StandardMaterial3D).albedo_color
				for vertex in part.mesh.surface_get_arrays(index)[Mesh.ARRAY_VERTEX].size():
					colors.append(tint)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed finish batch"
		if finish.normal_enabled:
			surface.generate_tangents()
		var arrays := surface.commit_to_arrays()
		if finish == cylinders:
			arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		batch.mesh = mesh
		batch.material_override = finish
		root.add_child(batch)
		for part: MeshInstance3D in parts: part.hide()
