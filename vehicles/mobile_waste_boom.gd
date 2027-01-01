extends RefCounted
## Roof-mounted mobile collection line. All dimensions below are local metres.
const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
const HEIGHT := 3.45
const DROP_Z := 5.42
const STOWED := 1.18
const LANDED := .10
const WHITE := Color("#d5d4cb")
const STEEL := Color("#acb5ba")
const RUBBER := Color("#292d31")
const ORANGE := Color("#d66d27")

static func build(builder, model: Node3D) -> void:
	var boom: Node3D = builder._pivot(model, "Waste suction boom", Vector3(0, HEIGHT, -.1))
	if not Fixed.restore_lod_cached(boom, "Collector pipe", "mobile-waste-pipe/v1"):
		_pipe(builder, boom)
		_group(boom, "Collector pipe", "mobile-waste-pipe/v1")
	var throat: Node3D = builder._pivot(boom, "Telescoping intake", Vector3(0, STOWED - HEIGHT, DROP_Z))
	if not Fixed.restore_lod_cached(throat, "Docking shoe", "mobile-waste-shoe/v2"):
		# The inner tube remains engaged inside the bellows throughout the stroke.
		var tube: MeshInstance3D = builder._cylinder(throat, "Slip tube", .151, 1.46, Vector3(0,.82,0), STEEL)
		# Both ends are enclosed. Leave the yard's shared cylinder intact.
		var sleeve := tube.mesh.duplicate() as CylinderMesh
		sleeve.cap_top = false
		sleeve.cap_bottom = false
		tube.mesh = sleeve
		builder._cylinder(throat, "Cast adapter", .178, .117, Vector3(0,.109,0), WHITE)
		builder._cylinder(throat, "Seat flange", .209, .033, Vector3(0,.053,0), STEEL)
		builder._cylinder(throat, "Seal", .192, .039, Vector3(0,.0195,0), RUBBER)
		var bolt: CylinderMesh
		for j in 8:
			var a := j * TAU / 8.0
			var stud: MeshInstance3D = builder._cylinder(throat, "Stud", .009, .016, Vector3(.191*cos(a),.077,.191*sin(a)), RUBBER)
			if not bolt:
				bolt = stud.mesh.duplicate() as CylinderMesh
				bolt.cap_bottom = false # Embedded in the flange.
			stud.mesh = bolt
		_group(throat, "Docking shoe", "mobile-waste-shoe/v2")

static func deploy(model: Node3D, fraction: float) -> void:
	var throat := model.get_node("Waste suction boom/Telescoping intake") as Node3D
	throat.position.y = lerpf(STOWED, LANDED, clampf(fraction, 0.0, 1.0)) - HEIGHT

static func _pipe(b, root: Node3D) -> void:
	b._cylinder(root, "Roof pedestal", .355, .15, Vector3(0,.075,0), WHITE)
	b._cylinder(root, "Slew ring", .32, .073, Vector3(0,.186,0), RUBBER)
	b._cylinder(root, "Swivel", .243, .49, Vector3(0,.4,0), WHITE, Vector3.RIGHT)
	b._cylinder(root, "Main duct", .184, 4.64, Vector3(0,.4,2.32), WHITE, Vector3.BACK)
	for z in [.31, 1.07, 3.21, 4.51]:
		b._cylinder(root, "Joint", .199, .068, Vector3(0,.4,z), STEEL, Vector3.BACK)
	b._box(root, "Ram cover", Vector3(.436,.164,2.18), Vector3(0,.548,2.14), WHITE)
	b._box(root, "Support block", Vector3(.5,.2,.26), Vector3(0,.10,4.27), WHITE)
	b._box(root, "Cradle pad", Vector3(.45,.034,.24), Vector3(0,.217,4.27), RUBBER)
	for side in [-1, 1]:
		var x: float = side * .211
		b._cylinder(root, "Pivot pin", .10, .055, Vector3(side*.25,.4,0), STEEL, Vector3.RIGHT)
		b._cylinder(root, "Hydraulic sleeve", .061, 2.64, Vector3(x,.362,1.71), RUBBER, Vector3.BACK)
		b._cylinder(root, "Ram rod", .037, 1.41, Vector3(x,.362,3.735), STEEL, Vector3.BACK)
		for z in [.41, 2.99, 4.39]:
			b._box(root, "Ram keeper", Vector3(.124,.185,.07), Vector3(x,.362,z), WHITE)
		b._cylinder(root, "Hydraulic feed", .018, 4.64, Vector3(side*.19,.40,2.32), RUBBER, Vector3.BACK)
		_bend(root, side*.19, .018, RUBBER, 8)
		b._cylinder(root, "Sensor cable", .014, 1.52, Vector3(side*.19,-1.14,DROP_Z), ORANGE if side==1 else RUBBER)
	_bend(root, 0, .184, WHITE, 24)
	for y in [-.405, -.516, -1.79, -1.90]:
		b._cylinder(root, "Hose band", .2, .049, Vector3(0,y,DROP_Z), STEEL)
	b._cylinder(root, "Upper spigot", .181, .155, Vector3(0,-.45,DROP_Z), WHITE)
	b._cylinder(root, "Lower sleeve", .176, .158, Vector3(0,-1.863,DROP_Z), RUBBER)
	var centers := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 89:
		centers.append(Vector3(0, -.52 - 1.28*i/88.0, DROP_Z))
		radii.append(.1805 - .0095*cos(i*PI*.5))
	_sweep(root, "Corrugated hose", centers, radii, 20, RUBBER, false)

static func _bend(root: Node3D, x: float, radius: float, color: Color, sides: int) -> void:
	var centers := PackedVector3Array()
	var radii := PackedFloat32Array()
	for i in 21:
		var a := PI*.5*i/20.0
		centers.append(Vector3(x, -.38+.78*cos(a), 4.64+.78*sin(a)))
		radii.append(radius)
	_sweep(root, "Swept elbow", centers, radii, sides, color, true)

static func _sweep(root: Node3D, label: String, centers: PackedVector3Array,
		radii: PackedFloat32Array, sides: int, color: Color, curved: bool) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in centers.size():
		var angle := PI*.5*row/(centers.size()-1) if curved else PI*.5
		var up := Vector3(0, cos(angle), sin(angle))
		# Use the local bellows slope so the corrugation also reads head-on.
		var slope := 0.0
		if not curved and row > 0 and row < radii.size()-1:
			slope = (radii[row+1] - radii[row-1]) / centers[row+1].distance_to(centers[row-1])
		for col in sides:
			var phase := TAU*col/sides
			var normal := Vector3.RIGHT*cos(phase) + up*sin(phase)
			surface.set_normal((normal + Vector3.UP*slope).normalized())
			surface.add_vertex(centers[row] + normal*radii[row])
			if row == 0:
				continue
			var a := (row-1)*sides + col
			var b := (row-1)*sides + (col+1)%sides
			for index in [a,a+sides,b,b,a+sides,b+sides]:
				surface.add_index(index)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = surface.commit()
	part.material_override = StandardMaterial3D.new()
	part.material_override.albedo_color = color
	root.add_child(part)

static func _group(root: Node3D, label: String, key: String) -> void:
	var parts: Array[MeshInstance3D] = []
	var finishes := {}
	for part: MeshInstance3D in root.get_children():
		var tint: Color = part.material_override.albedo_color
		if not finishes.has(tint):
			var finish := StandardMaterial3D.new()
			finish.albedo_color = tint
			finish.metallic = .78 if tint==STEEL else 0.0
			finish.roughness = .33 if tint==STEEL else (.78 if tint==RUBBER else .49)
			finishes[tint] = finish
		part.material_override = finishes[tint]
		parts.append(part)
	Fixed.build_lod_cached(root, parts, label, key)
