extends RefCounted
## Generic tracked piste groomer. Forward is local -Z.
## The front blade, rear tiller, rotor, tracks and cab controls move independently.

const PAINT := Color("#ba462c")
const DARK := Color("#343d40")
const STEEL := Color("#849092")
const RUBBER := Color("#292d2f")
const GLASS := Color(.30,.48,.52,.35)
const TRACK_HALF := 1.72
const TRACK_RADIUS := .60
const TRACK_CENTER_Y := .66
const TRACK_LENGTH := 4*TRACK_HALF + TAU*TRACK_RADIUS
const CLEATS := 58

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Snow groomer"
	var machine: Node3D = yard._pivot(root, "Tracked chassis", Vector3.ZERO)
	yard._box(machine, "Main frame",Vector3(1.86,.34,4.37),Vector3(0,.95,0),DARK)
	yard._box(machine, "Cab platform",Vector3(2.17,.16,2.19),Vector3(0,1.19,-1.03),DARK)
	var roof: MeshInstance3D = yard._box(machine, "Cab roof",Vector3(2.35,.17,2.14),Vector3(0,3.03,-1.07),PAINT)
	yard._round_lift_panel(roof,.075)
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	for side in [-1,1]:
		for z in [-1.96,-.17]:
			yard._shaft(machine,"Cab post",Vector3(side*1.00,1.26,z),Vector3(side*1.04,2.96,z+.04),.055,DARK)
		var pane: MeshInstance3D = yard._box(machine,"Cab side glass",Vector3(.016,1.59,1.70),Vector3(side*1.025,2.09,-1.04),GLASS)
		pane.material_override = glass
		yard._box(machine,"Door sill",Vector3(.12,.18,1.81),Vector3(side*1.03,1.36,-1.04),PAINT)
		yard._box(machine,"Door handle",Vector3(.07,.05,.22),Vector3(side*1.10,1.71,-.34),STEEL)
		yard._box(machine,"Cab step",Vector3(.48,.08,.72),Vector3(side*1.17,1.03,-1.05),STEEL)
		yard._shaft(machine,"Mirror stalk",Vector3(side*1.03,2.71,-1.91),Vector3(side*1.41,2.66,-2.0),.035,DARK)
		yard._box(machine,"Mirror",Vector3(.11,.29,.19),Vector3(side*1.42,2.52,-2.0),DARK)
	for z in [-1.98,-.15]:
		var pane: MeshInstance3D = yard._box(machine,"Cab windscreen",Vector3(1.99,1.62,.016),Vector3(0,2.11,z),GLASS)
		pane.material_override = glass
	yard._shaft(machine,"Wiper arm",Vector3(-.32,1.35,-2.0),Vector3(.18,2.15,-2.0),.017,DARK)
	yard._shaft(machine,"Wiper blade",Vector3(-.16,2.15,-2.02),Vector3(.52,2.15,-2.02),.023,RUBBER)
	yard._box(machine,"Seat cushion",Vector3(.58,.14,.56),Vector3(0,1.49,-.91),RUBBER)
	yard._box(machine,"Seat back",Vector3(.58,.59,.14),Vector3(0,1.78,-.64),RUBBER)
	var seat := Marker3D.new()
	seat.position = Vector3(0,1.56,-.91)
	machine.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.9,0,-1.05)
	machine.add_child(boarding)
	var controls: Array[Node3D] = []
	for side in [-1,1]:
		yard._box(machine,"Armrest",Vector3(.16,.10,.55),Vector3(side*.43,1.66,-.91),DARK)
		var lever: Node3D = yard._pivot(machine,"Control lever",Vector3(side*.43,1.68,-1.11))
		yard._shaft(lever,"Lever stalk",Vector3.ZERO,Vector3(0,.30,-.04),.027,STEEL)
		yard._box(lever,"Control grip",Vector3(.10,.15,.13),Vector3(0,.32,-.04),RUBBER)
		var grip := Marker3D.new()
		grip.name = "Grip target"
		grip.position = Vector3(0,.32,-.04)
		lever.add_child(grip)
		lever.set_meta("grip_target", grip)
		controls.append(lever)
	for x in [-.87,-.57,.57,.87]:
		yard._box(machine,"Roof work light",Vector3(.22,.15,.18),Vector3(x,3.07,-2.10),DARK)
		yard._box(machine,"Lamp lens",Vector3(.18,.10,.025),Vector3(x,3.07,-2.20),Color("#e9e1bc"))
	yard._cylinder(machine,"Beacon base",.11,.07,Vector3(.88,3.16,-.26),DARK,Vector3.UP)
	yard._cylinder(machine,"Beacon",.09,.16,Vector3(.88,3.26,-.26),Color("#e99b2b"),Vector3.UP)
	# Bob-generated engine hood.
	var scene := preload("res://vehicles/snow_groomer_engine.glb").instantiate()
	var src := scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var hood := MeshInstance3D.new()
	hood.name = "Engine enclosure"
	hood.mesh = src.mesh
	hood.position = Vector3(0,1.73,1.04)
	hood.material_override = yard.city._material(PAINT,.42)
	machine.add_child(hood)
	scene.free()
	var vent_scene := preload("res://vehicles/snow_groomer_louvre.glb").instantiate()
	var vent_mesh := (vent_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	vent_scene.free()
	for side in [-1,1]:
		for i in 6:
			var lip: MeshInstance3D = yard._box(machine,"Engine ventilation louvre",Vector3(.058,.062,.65),Vector3(side*1.02,1.42+i*.105,1.06),DARK)
			lip.mesh = vent_mesh
			if side < 0:
				lip.rotation.y = PI
		yard._box(machine,"Rear lamp",Vector3(.31,.15,.06),Vector3(side*.74,1.53,2.16),Color("#b63b29"))
	yard._cylinder(machine,"Exhaust stack",.07,.75,Vector3(.78,2.22,1.59),DARK,Vector3.UP)
	# Two independent steel track belts and five road wheels per side.
	var wheels: Array[Node3D] = []
	var tracks: Array[MultiMeshInstance3D] = []
	for side in [-1,1]:
		var center_x: float = side*1.22
		var belt := MeshInstance3D.new()
		belt.name = "Track belt"
		belt.mesh = _belt_mesh()
		belt.position.x = center_x
		var finish: StandardMaterial3D = yard.city._material(RUBBER,.92).duplicate()
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		belt.material_override = finish
		machine.add_child(belt)
		var links := _track_links(center_x, yard)
		machine.add_child(links)
		tracks.append(links)
		for z in [-1.72,-.86,0,.86,1.72]:
			var wheel: Node3D = yard._pivot(machine,"Road wheel",Vector3(center_x,TRACK_CENTER_Y,z))
			wheel.set_meta("radius",.48)
			yard._cylinder(wheel,"Road tyre",.47,.52,Vector3.ZERO,RUBBER,Vector3.RIGHT)
			yard._cylinder(wheel,"Wheel disk",.33,.55,Vector3.ZERO,PAINT,Vector3.RIGHT)
			yard._cylinder(wheel,"Axle hub",.13,.60,Vector3.ZERO,STEEL,Vector3.RIGHT)
			for i in 6:
				var a := TAU*i/6
				yard._cylinder(wheel,"Hub bolt",.027,.61,Vector3(0,cos(a)*.23,sin(a)*.23),DARK,Vector3.RIGHT)
			_batch_fixed(wheel)
			wheels.append(wheel)
	# Front blade and rear tiller use their own lift pivots.
	var blade: Node3D = yard._pivot(machine,"Front blade hinge",Vector3(0,.85,-2.30))
	_blade_panel(blade, yard)
	var wing_scene := preload("res://vehicles/snow_groomer_blade_wing.glb").instantiate()
	var wing_mesh := (wing_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	wing_scene.free()
	for side in [-1,1]:
		yard._beam(blade,"Blade push arm",Vector3(side*.72,0,.10),Vector3(side*1.12,-.15,-1.03),.17,.18,DARK)
		yard._shaft(blade,"Blade lift cylinder",Vector3(side*.76,.30,.03),Vector3(side*.95,.18,-.75),.09,PAINT)
		yard._shaft(blade,"Blade piston",Vector3(side*.95,.18,-.75),Vector3(side*1.12,-.03,-1.03),.048,STEEL)
		var wing: MeshInstance3D = yard._box(blade,"Blade end wing",Vector3(.12,1.15,.62),Vector3(side*2.18,-.06,-.99),DARK)
		wing.mesh = wing_mesh
	yard._box(blade,"Cutting edge",Vector3(4.44,.14,.14),Vector3(0,-.69,-1.28),STEEL)
	var tiller: Node3D = yard._pivot(machine,"Rear tiller hinge",Vector3(0,.80,2.40))
	for side in [-1,1]:
		yard._beam(tiller,"Tiller tow arm",Vector3(side*.65,0,0),Vector3(side*1.12,-.06,.94),.14,.16,DARK)
		yard._shaft(tiller,"Tiller cylinder",Vector3(side*.68,.18,0),Vector3(side*.96,.07,.72),.075,PAINT)
	var tiller_scene := preload("res://vehicles/snow_groomer_tiller_hood.glb").instantiate()
	var tiller_mesh := (tiller_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	tiller_scene.free()
	var tiller_hood: MeshInstance3D = yard._box(tiller,"Tiller hood",Vector3(4.02,.24,.94),Vector3(0,.20,1.08),PAINT)
	tiller_hood.mesh = tiller_mesh
	for side in [-1,1]:
		yard._box(tiller,"Tiller end plate",Vector3(.13,.60,.89),Vector3(side*2.0,-.10,1.08),DARK)
	yard._box(tiller,"Grooming mat",Vector3(4.06,.045,.58),Vector3(0,-.22,1.64),RUBBER)
	var rotor: Node3D = yard._pivot(tiller,"Tiller rotor",Vector3(0,-.19,1.08))
	yard._cylinder(rotor,"Rotor drum",.19,3.84,Vector3.ZERO,STEEL,Vector3.RIGHT)
	for row in 14:
		var x := -1.82+row*.28
		for i in 5:
			var a := TAU*(i+row*.15)/5
			var tooth: MeshInstance3D = yard._box(rotor,"Tiller tooth",Vector3(.075,.16,.085),
				Vector3(x,cos(a)*.22,sin(a)*.22),DARK)
			tooth.rotation.x = a
	_batch_fixed(rotor)
	for part in [machine,blade,tiller]:
		_batch_fixed(part)
	return {"machine":machine,"boarding":boarding,"seat":seat,"control_left":controls[0],
		"control_right":controls[1],"wheels":wheels,"tracks":tracks,"blade":blade,"tiller":tiller,"rotor":rotor}

func _blade_panel(blade: Node3D, yard: Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	for col in 12:
		for row in 6:
			var a := _blade_point(float(col)/12,float(row)/6)
			var b := _blade_point(float(col+1)/12,float(row)/6)
			var c := _blade_point(float(col)/12,float(row+1)/6)
			var d := _blade_point(float(col+1)/12,float(row+1)/6)
			for p in [a,b,c,b,d,c]: surface.add_vertex(p)
	surface.generate_normals()
	var panel := MeshInstance3D.new()
	panel.name = "Curved snow blade"
	panel.mesh = surface.commit()
	var finish: StandardMaterial3D = yard.city._material(PAINT,.43).duplicate()
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	panel.material_override = finish
	blade.add_child(panel)

func _blade_point(u: float, v: float) -> Vector3:
	var x := (u-.5)*4.34
	var wing := pow(absf(u-.5)*2,4)
	return Vector3(x,-.64+v*1.24,-1.27+.45*sin(v*PI*.72)+wing*.30)

static func _track_point(distance: float, radius: float) -> Vector3:
	var d := fposmod(distance,TRACK_LENGTH)
	var straight := TRACK_HALF*2
	var arc := PI*TRACK_RADIUS
	if d < straight:
		return Vector3(0,TRACK_CENTER_Y+radius,-TRACK_HALF+d)
	d -= straight
	if d < arc:
		var a := d/TRACK_RADIUS
		return Vector3(0,TRACK_CENTER_Y+radius*cos(a),TRACK_HALF+radius*sin(a))
	d -= arc
	if d < straight:
		return Vector3(0,TRACK_CENTER_Y-radius,TRACK_HALF-d)
	d -= straight
	var a := d/TRACK_RADIUS
	return Vector3(0,TRACK_CENTER_Y-radius*cos(a),-TRACK_HALF-radius*sin(a))

func _belt_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 96:
		var d0 := TRACK_LENGTH*i/96
		var d1 := TRACK_LENGTH*(i+1)/96
		var o0 := _track_point(d0,.58)
		var o1 := _track_point(d1,.58)
		var n0 := _track_point(d0,.475)
		var n1 := _track_point(d1,.475)
		var a: Array[Vector3] = [o0+Vector3.LEFT*.34,o0+Vector3.RIGHT*.34,
			n0+Vector3.RIGHT*.34,n0+Vector3.LEFT*.34]
		var b: Array[Vector3] = [o1+Vector3.LEFT*.34,o1+Vector3.RIGHT*.34,
			n1+Vector3.RIGHT*.34,n1+Vector3.LEFT*.34]
		for edge in 4:
			var next := (edge+1)%4
			for p in [a[edge],a[next],b[edge],a[next],b[next],b[edge]]:
				surface.add_vertex(p)
	surface.generate_normals()
	return surface.commit()

func _track_links(center_x: float, yard: Node3D) -> MultiMeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(.73,.09,.15)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = CLEATS
	var links := MultiMeshInstance3D.new()
	links.name = "Track cleats"
	links.position.x = center_x
	links.multimesh = multimesh
	links.material_override = yard.city._material(STEEL,.74)
	# Moving instances must remain inside this conservative local bound.
	links.custom_aabb = AABB(Vector3(-.4,0,-2.4),Vector3(.8,1.35,4.8))
	_pose_links(links,0)
	return links

static func _link_pose(index: int, distance: float) -> Transform3D:
	var at := TRACK_LENGTH*index/CLEATS-distance
	var point := _track_point(at,TRACK_RADIUS)
	var tangent := _track_point(at+.005,TRACK_RADIUS)-_track_point(at-.005,TRACK_RADIUS)
	var angle := atan2(-tangent.y,tangent.z)
	return Transform3D(Basis(Vector3.RIGHT,angle),point)

static func _pose_links(links: MultiMeshInstance3D, distance: float) -> void:
	for i in CLEATS:
		links.multimesh.set_instance_transform(i,_link_pose(i,distance))

static func pose_tracks(tracks: Array[MultiMeshInstance3D], left_distance: float, right_distance: float) -> void:
	if tracks.size() != 2: return
	if left_distance == right_distance:
		# Straight travel shares the same cleat poses on both belts.
		for i in CLEATS:
			var pose := _link_pose(i,left_distance)
			tracks[0].multimesh.set_instance_transform(i,pose)
			tracks[1].multimesh.set_instance_transform(i,pose)
	else:
		_pose_links(tracks[0],left_distance)
		_pose_links(tracks[1],right_distance)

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
