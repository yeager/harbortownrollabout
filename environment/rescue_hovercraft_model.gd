extends RefCounted
## Compact generic rescue hovercraft. Bow is local -Z; thrust exits +Z.

const ORANGE := Color("#d85e26")
const DARK := Color("#303737")
const SKIRT := Color("#292d2d")
const STEEL := Color("#859093")
const YELLOW := Color("#e6bc42")
const GLASS := Color(.30,.48,.52,.34)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Rescue hovercraft"
	var machine: Node3D = yard._pivot(root,"Hovercraft chassis",Vector3.ZERO)
	var source := preload("res://vehicles/rescue_hovercraft_hull.glb").instantiate()
	var original := source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var hull := MeshInstance3D.new()
	hull.name = "Composite hull"
	hull.mesh = original.mesh
	hull.position = Vector3(0,.70,0)
	hull.material_override = yard._cover_enamel(ORANGE,.44)
	machine.add_child(hull)
	source.free()
	# Inflated skirt around the full perimeter with replaceable fingers.
	var path := _skirt_path()
	var skirt := MeshInstance3D.new()
	skirt.name = "Inflatable skirt"
	skirt.mesh = _skirt_mesh(path)
	var rubber: StandardMaterial3D = yard.city._material(SKIRT,.94).duplicate()
	rubber.normal_enabled = true
	rubber.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	rubber.normal_scale = .32
	preload("res://art/surfaces/model_finish.gd").apply_microfinish(rubber,"rubber")
	rubber.cull_mode = BaseMaterial3D.CULL_DISABLED
	skirt.material_override = rubber
	machine.add_child(skirt)
	# Deck rails and bow fittings.
	yard._box(machine,"Cockpit floor",Vector3(1.86,.05,2.38),Vector3(0,.91,-.44),DARK)
	for i in 12:
		yard._box(machine,"Deck grip",Vector3(1.72,.016,.024),Vector3(0,.943,-1.54+i*.19),SKIRT)
	for side in [-1,1]:
		yard._box(machine,"Reflective hull stripe",Vector3(.025,.075,2.90),Vector3(side*1.12,.78,.10),YELLOW)
		yard._cylinder(machine,"Bow cleat base",.075,.09,Vector3(side*.63,.95,-1.94),STEEL,Vector3.UP)
		yard._shaft(machine,"Bow cleat",Vector3(side*.63-.12,1.01,-1.94),Vector3(side*.63+.12,1.01,-1.94),.035,DARK)
		yard._box(machine,"Bow lamp housing",Vector3(.32,.17,.13),Vector3(side*.56,.82,-2.14),DARK)
		yard._box(machine,"Bow lamp lens",Vector3(.26,.12,.028),Vector3(side*.56,.82,-2.22),Color("#eee5c6"))
		yard._shaft(machine,"Side grab rail",Vector3(side*1.02,1.13,-1.22),Vector3(side*1.02,1.13,.53),.035,STEEL)
		for z in [-1.22,.53]:
			yard._shaft(machine,"Grab rail support",Vector3(side*1.02,.92,z),Vector3(side*1.02,1.13,z),.028,STEEL)
	# Open cockpit with paired seats.
	for x in [-.45,.45]:
		yard._box(machine,"Seat pedestal",Vector3(.39,.14,.40),Vector3(x,.99,-.92),DARK)
		var cushion: MeshInstance3D = yard._box(machine,"Seat cushion",Vector3(.54,.13,.51),Vector3(x,1.10,-.92),SKIRT)
		yard._round_lift_panel(cushion,.054)
		var back: MeshInstance3D = yard._box(machine,"Seat back",Vector3(.54,.46,.12),Vector3(x,1.32,-.66),SKIRT)
		yard._round_lift_panel(back,.055)
		back.rotation.x = .14
		for side in [-1,1]:
			var bolster: MeshInstance3D = yard._box(machine,"Side bolster",Vector3(.085,.35,.12),Vector3(x+side*.22,1.33,-.722),SKIRT)
			yard._round_lift_panel(bolster,.04)
			bolster.rotation.x = back.rotation.x
	var seat := Marker3D.new()
	seat.position = Vector3(-.45,1.17,-.92)
	machine.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.68,0,-.92)
	machine.add_child(boarding)
	var console: MeshInstance3D = yard._box(machine,"Instrument console",Vector3(.85,.30,.31),Vector3(-.45,1.09,-1.52),DARK)
	yard._round_lift_panel(console,.035)
	for x in [-.73,-.17]:
		yard._cylinder(machine,"Gauge bezel",.068,.022,Vector3(x,1.246,-1.48),STEEL)
		var dial: MeshInstance3D = yard._cylinder(machine,"Gauge face",.057,.006,Vector3(x,1.259,-1.48),DARK)
		dial.material_override = console.material_override
		var needle: MeshInstance3D = yard._box(machine,"Gauge needle",Vector3(.008,.004,.046),Vector3(x,1.264,-1.50),YELLOW)
		needle.rotation.y = .34 if x < -.45 else -.34
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	var screen: MeshInstance3D = yard._box(machine,"Low windscreen",Vector3(1.80,.43,.018),Vector3(0,1.25,-1.77),GLASS)
	screen.rotation.x = .27
	screen.material_override = glass
	for side in [-1,1]:
		yard._shaft(machine,"Windscreen frame",Vector3(side*.91,1.02,-1.83),Vector3(side*.91,1.46,-1.71),.029,DARK)
	var steering: Node3D = yard._pivot(machine,"Steering wheel",Vector3(-.45,1.40,-1.37))
	steering.rotation.x = -.85
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	torus.rings = 32
	torus.ring_segments = 8
	rim.mesh = torus
	rim.rotation.x = PI/2
	rim.material_override = yard.city._material(DARK,.58)
	steering.add_child(rim)
	var grip_left := Marker3D.new()
	var grip_right := Marker3D.new()
	grip_left.position = Vector3(-.16,0,0)
	grip_right.position = Vector3(.16,0,0)
	steering.add_child(grip_left)
	steering.add_child(grip_right)
	for i in 3:
		var a := TAU*i/3
		yard._shaft(steering,"Steering spoke",Vector3.ZERO,Vector3(cos(a)*.15,sin(a)*.15,0),.018,DARK)
	for part in steering.get_children():
		if part is MeshInstance3D:
			part.material_override = rim.material_override
	yard._shaft(machine,"Steering column",steering.position - steering.basis.z*.32,steering.position,.037,STEEL)
	# Ducted thrust fan and protected intake.
	yard._box(machine,"Fan engine bed",Vector3(1.28,.17,.88),Vector3(0,.98,1.34),DARK)
	var duct := MeshInstance3D.new()
	duct.name = "Fan shroud"
	duct.mesh = _duct_mesh(.98,.85,.39)
	var duct_finish: StandardMaterial3D = yard._cover_enamel(ORANGE,.44).duplicate()
	duct_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	duct.material_override = duct_finish
	duct.position = Vector3(0,1.73,1.58)
	machine.add_child(duct)
	for side in [-1,1]:
		yard._beam(machine,"Duct support",Vector3(side*.70,.96,1.19),Vector3(side*.80,1.29,1.59),.13,.13,DARK)
	var fan: Node3D = yard._pivot(machine,"Thrust fan",Vector3(0,1.73,1.58))
	yard._cylinder(fan,"Fan hub",.17,.29,Vector3.ZERO,STEEL,Vector3.BACK)
	var fan_scene := preload("res://vehicles/rescue_hovercraft_fan.glb").instantiate()
	var fan_mesh := (fan_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	fan_scene.free()
	var blades: MeshInstance3D = yard._box(fan,"Swept fan blades",Vector3(1.64,1.64,.18),Vector3.ZERO,DARK)
	blades.mesh = fan_mesh
	var guard := MeshInstance3D.new()
	guard.name = "Fixed fan guard"
	guard.mesh = _fan_guard()
	guard.position = duct.position + Vector3.BACK * .195
	var guard_finish := yard.city._material(STEEL, .39) as StandardMaterial3D
	guard_finish.metallic = .62
	guard.material_override = guard_finish
	machine.add_child(guard)
	var rudder_scene := preload("res://vehicles/rescue_hovercraft_rudder.glb").instantiate()
	var rudder_mesh := (rudder_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	rudder_scene.free()
	var rudders: Array[Node3D] = []
	for x in [-.42,.42]:
		var rudder: Node3D = yard._pivot(machine,"Steering rudder",Vector3(x,1.73,1.85))
		var vane: MeshInstance3D = yard._box(rudder,"Rudder vane",Vector3(.055,1.10,.37),Vector3(0,0,.19),DARK)
		vane.mesh = rudder_mesh
		yard._cylinder(rudder,"Rudder spindle",.028,1.16,Vector3.ZERO,STEEL,Vector3.UP)
		rudders.append(rudder)
	for part in [machine,fan,steering]:
		_batch_fixed(part)
	return {"machine":machine,"boarding":boarding,"seat":seat,"steering":steering,
		"fan":fan,"rudders":rudders,"grip_left":grip_left,"grip_right":grip_right}

static var _guard_mesh: ArrayMesh

static func _fan_guard() -> ArrayMesh:
	if _guard_mesh:
		return _guard_mesh
	# All dimensions are local to the aft shroud face. Keep the guard independent of the rotor.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var hoop := TorusMesh.new()
		var radius := .15 + .12 * i
		var wire := .014 if i == 6 else .006
		hoop.inner_radius = radius - wire
		hoop.outer_radius = radius + wire
		hoop.rings = 16 + 8 * i
		hoop.ring_segments = 8 if i == 6 else 6
		var depth := .012 if i == 6 else .032
		surface.append_from(hoop, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.BACK * depth))
	var spoke := CylinderMesh.new()
	spoke.top_radius = .010
	spoke.bottom_radius = .010
	spoke.height = .80
	spoke.radial_segments = 8
	spoke.rings = 0
	for i in 12:
		var spin := Basis(Vector3.BACK, TAU * i / 12)
		surface.append_from(spoke, 0, Transform3D(spin, spin * Vector3(0,.47,.018)))
	var cap := CylinderMesh.new()
	cap.top_radius = .093
	cap.bottom_radius = .105
	cap.height = .028
	cap.radial_segments = 24
	cap.rings = 0
	surface.append_from(cap, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.BACK * .020))
	_guard_mesh = surface.commit()
	return _guard_mesh

func _skirt_path() -> PackedVector3Array:
	var controls := PackedVector3Array([Vector3(-.29,0,-2.35),Vector3(.29,0,-2.35),
		Vector3(.80,0,-2.13),Vector3(1.20,0,-1.57),Vector3(1.24,0,1.85),
		Vector3(1.00,0,2.20),Vector3(-1.00,0,2.20),Vector3(-1.24,0,1.85),
		Vector3(-1.20,0,-1.57),Vector3(-.80,0,-2.13)])
	var dense := PackedVector3Array()
	for i in controls.size():
		var a := controls[posmod(i-1,controls.size())]
		var b := controls[i]
		var c := controls[(i+1)%controls.size()]
		var d := controls[(i+2)%controls.size()]
		for step in 16: dense.append(b.cubic_interpolate(c,a,d,float(step)/16))
	dense.append(dense[0])
	var lengths := PackedFloat32Array([0])
	for i in dense.size()-1:
		lengths.append(lengths[i]+dense[i].distance_to(dense[i+1]))
	var result := PackedVector3Array()
	var segment := 0
	for i in 76:
		var distance := lengths[-1]*i/76
		while segment < dense.size()-2 and lengths[segment+1] < distance: segment += 1
		var t := (distance-lengths[segment])/(lengths[segment+1]-lengths[segment])
		result.append(dense[segment].lerp(dense[segment+1],t))
	return result

func _skirt_mesh(path: PackedVector3Array) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	var rings: Array[PackedVector3Array] = []
	# Each finger runs from a rounded crown to the crease between neighbours.
	# Tuck the upper seam into the hull rather than stopping below its keel.
	for i in path.size():
		var p := path[i]
		var following := path[(i+1)%path.size()]
		var tangent := (following-path[posmod(i-1,path.size())]).normalized()
		for crease in [false, true]:
			var center := (p+following)*.5 if crease else p
			var outward := Vector3.UP.cross((following-p).normalized() if crease else tangent)
			var inset := .038 if crease else 0.0
			var lip := Vector3(center.x*.75, .635, center.z*.81)
			rings.append(PackedVector3Array([
				center + outward*(.17-inset) + Vector3.UP*.27,
				center + outward*(.145-inset) + Vector3.UP*.43,
				center + outward*(.065-inset) + Vector3.UP*.555,
				center.lerp(lip,.55) + Vector3.UP*.26,
				lip,
				center - outward*.15 + Vector3.UP*.21,
				center + Vector3.UP*(.02 + inset*.32),
				center + outward*(.11-inset) + Vector3.UP*.075,
			]))
	for i in rings.size():
		var next := (i+1)%rings.size()
		# Retain a sharp fold at each joint, smoothing over each inflated finger.
		surface.set_smooth_group(((i+1) >> 1) % 2)
		for j in rings[i].size():
			var k := (j+1)%rings[i].size()
			# Duplicate seam UVs so the normal map wraps around the skirt.
			for corner in [0,1,2,2,1,3]:
				var u: int = corner & 1
				var v: int = corner >> 1
				surface.set_uv(Vector2((i+u)*.25,(j+v)*.25))
				surface.add_vertex(rings[next if u else i][k if v else j])
	surface.generate_normals()
	surface.generate_tangents()
	surface.index()
	return surface.commit()

func _duct_mesh(outer: float, inner: float, depth: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	var profile := [Vector2(inner,-depth*.5),Vector2(outer,-depth*.5),
		Vector2(outer,depth*.5),Vector2(inner,depth*.5)]
	for i in 48:
		var a := TAU*i/48
		var b := TAU*(i+1)/48
		for j in 4:
			var k := (j+1)%4
			var p := Vector3(cos(a)*profile[j].x,sin(a)*profile[j].x,profile[j].y)
			var q := Vector3(cos(b)*profile[j].x,sin(b)*profile[j].x,profile[j].y)
			var r := Vector3(cos(a)*profile[k].x,sin(a)*profile[k].x,profile[k].y)
			var s := Vector3(cos(b)*profile[k].x,sin(b)*profile[k].x,profile[k].y)
			for v in [p,q,r,q,s,r]: surface.add_vertex(v)
	surface.generate_normals()
	return surface.commit()

func _batch_fixed(parent: Node3D) -> void:
	# Batch fixed opaque surfaces while preserving moving children and glazing.
	var groups := {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0: continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		if not groups.has(finish): groups[finish] = []
		groups[finish].append(part)
	for finish in groups:
		var parts: Array = groups[finish]
		if parts.size() < 2: continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			for i in part.mesh.get_surface_count():
				surface.append_from(part.mesh, i, part.transform)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed finish batch"
		batch.mesh = surface.commit()
		batch.material_override = finish
		parent.add_child(batch)
		for part: MeshInstance3D in parts: part.free()
