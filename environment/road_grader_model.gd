extends RefCounted
## Six-wheel grader facing local -Z. The central moldboard is the working tool.

const PAINT := Color("#dca62c")
const DARK := Color("#30383c")
const STEEL := Color("#899498")
const GLASS := Color("#507e8c")

func build(parent: Node3D, yard: Node3D, batch_fixed := true) -> Dictionary:
	parent.name = "Road grader"
	var frame: MeshInstance3D = yard._box(parent,"Tapered gooseneck frame",Vector3(.48,.37,6.32),Vector3(0,1.31,.04),DARK)
	_shape_frame(frame)
	yard._box(parent,"Front axle",Vector3(1.71,.19,.56),Vector3(0,.82,-2.92),DARK)
	yard._cylinder(parent,"Articulation pin",.22,.55,Vector3(0,1.34,.42),STEEL,Vector3.RIGHT)
	var knuckles: Array[Node3D] = []
	for side in [-1,1]:
		var knuckle: Node3D = yard._pivot(parent,"Front steering knuckle %s" % side,Vector3(side*.99,.57,-3.02))
		knuckles.append(knuckle)
		yard._wheel(knuckle,Vector3.ZERO,.57,side)
		for z in [1.46,2.98]:
			var tandem: Node3D = yard._pivot(parent,"Rear tandem %s %.2f" % [side,z],Vector3(side*1.03,.60,z))
			yard._wheel(tandem,Vector3.ZERO,.60,side)
		yard._beam(parent,"Tandem walking beam %s" % side,Vector3(side*.87,.69,1.46),Vector3(side*.87,.69,2.98),.16,.19,DARK)
	var cover: MeshInstance3D = yard._box(parent,"Rounded engine cover",Vector3(1.85,1.04,2.65),Vector3(0,1.74,2.10),PAINT)
	var hood_scene := preload("res://environment/road_grader_engine_hood.glb").instantiate()
	var hood_src := hood_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	cover.mesh = hood_src.mesh
	hood_scene.free()
	var guard_scene := preload("res://environment/road_grader_tandem_guard.glb").instantiate()
	var guard_mesh := (guard_scene.find_child("Guard", true, false) as MeshInstance3D).mesh
	guard_scene.free()
	for side in [-1,1]:
		yard._box(parent,"Service panel %s" % side,Vector3(.025,.54,1.36),Vector3(side*.935,1.75,2.24),PAINT.lightened(.12))
		for row in 5:
			yard._box(parent,"Cooling slot %s %s" % [side,row],Vector3(.03,.036,.47),Vector3(side*.95,1.54+row*.095,2.72),DARK)
		var guard: MeshInstance3D = yard._box(parent,"Rear mudguard %s" % side,Vector3(.32,.44,2.60),Vector3(side*1.13,1.22,2.22),PAINT)
		guard.mesh = guard_mesh
		yard._box(parent,"Rear lamp %s" % side,Vector3(.23,.13,.06),Vector3(side*.73,1.17,3.44),Color("#bc3934"))
	yard._cylinder(parent,"Exhaust stack",.075,.83,Vector3(.56,2.54,1.22),DARK)
	yard._cylinder(parent,"Exhaust cap",.105,.045,Vector3(.56,2.97,1.22),STEEL)
	yard._box(parent,"Rear ripper crossbar",Vector3(1.71,.16,.20),Vector3(0,1.02,3.38),DARK)
	for x in [-.53,0,.53]:
		yard._beam(parent,"Ripper shank",Vector3(x,1.02,3.38),Vector3(x,.48,3.70),.09,.12,STEEL)
	var cab: Node3D = yard._pivot(parent,"Operator cab",Vector3(0,0,.54))
	_build_cab(cab,yard)
	var seat: Node3D = yard._pivot(cab,"Driver seat",Vector3(0,1.63,.19))
	yard._box(seat,"Cushion",Vector3(.58,.14,.53),Vector3.ZERO,DARK)
	yard._box(seat,"Backrest",Vector3(.58,.67,.13),Vector3(0,.37,.25),DARK)
	var boarding: Node3D = yard._pivot(parent,"Boarding point",Vector3(-1.6,.2,.7))
	var wheel: Node3D = yard._pivot(cab,"Steering wheel",Vector3(0,1.84,-.37))
	var ring := TorusMesh.new()
	ring.inner_radius = .16
	ring.outer_radius = .22
	ring.rings = 32
	ring.ring_segments = 8
	var rim := MeshInstance3D.new()
	rim.name = "Steering rim"
	rim.mesh = ring
	rim.rotation.x = PI*.40
	rim.material_override = yard.city._material(DARK,.66)
	wheel.add_child(rim)
	yard._shaft(wheel,"Steering column",Vector3(0,-.27,.13),Vector3.ZERO,.045,STEEL)
	var blade: Node3D = yard._pivot(parent,"Moldboard pivot",Vector3(0,.93,-.90))
	yard._cylinder(blade,"Circle gear",.88,.085,Vector3.ZERO,DARK)
	yard._cylinder(blade,"Circle wear ring",.71,.092,Vector3(0,-.07,0),STEEL)
	for side in [-1,1]:
		yard._shaft(parent,"Blade lift ram %s" % side,Vector3(side*.16,1.42,-.22),Vector3(side*.72,.80,-.92),.073,STEEL)
		yard._cylinder(parent,"Blade lift pin %s" % side,.11,.21,Vector3(side*.72,.80,-.92),DARK,Vector3.RIGHT)
		yard._beam(blade,"Drawbar %s" % side,Vector3(side*.20,-.08,.17),Vector3(side*1.04,-.43,-.30),.13,.14,PAINT)
	_build_moldboard(blade,yard)
	blade.rotation.y = deg_to_rad(15)
	yard._box(parent,"Front push block",Vector3(.67,.39,.27),Vector3(0,1.05,-3.43),DARK)
	var snowplow: Node3D = yard._pivot(parent,"Front snowplow pivot",Vector3(0,.80,-3.78))
	_build_front_snowplow(snowplow,yard)
	for side in [-1,1]:
		yard._box(parent,"Front work lamp %s" % side,Vector3(.19,.13,.07),Vector3(side*.43,1.48,-3.37),Color("#f5efdf"))
	if batch_fixed:
		_batch_static_parts(parent)
		_batch_static_parts(cab)
		_batch_wheel_lugs(parent)
	return {"blade":blade,"snowplow":snowplow,"front_knuckles":knuckles,
		"steering_wheel":wheel,"seat":seat,"boarding":boarding}

func _build_cab(cab: Node3D, yard: Node3D) -> void:
	var mirror_scene := preload("res://environment/road_grader_mirrors.glb").instantiate()
	var upper_mesh := (mirror_scene.find_child("Upper", true, false) as MeshInstance3D).mesh
	var lower_mesh := (mirror_scene.find_child("Lower", true, false) as MeshInstance3D).mesh
	mirror_scene.free()
	var glazing: StandardMaterial3D = yard.city._material(Color(.31,.53,.60,.45),.18)
	glazing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glazing.cull_mode = BaseMaterial3D.CULL_BACK
	# The shaped sides are single triangle fans. Keep them visible from the seat.
	var side_glazing := glazing.duplicate() as StandardMaterial3D
	side_glazing.cull_mode = BaseMaterial3D.CULL_DISABLED
	yard._box(cab,"Cab floor",Vector3(1.85,.13,1.47),Vector3(0,1.37,0),DARK)
	var roof: MeshInstance3D = yard._box(cab,"Rounded cab roof",Vector3(2.07,.19,1.66),Vector3(0,3.06,-.03),PAINT)
	yard._round_lift_panel(roof,.13)
	var rear: MeshInstance3D = yard._box(cab,"Rear bulkhead",Vector3(1.78,1.67,.08),Vector3(0,2.25,.72),PAINT)
	var frame_scene := preload("res://environment/road_grader_rear_frame.glb").instantiate()
	var frame_src := frame_scene.find_child("Frame", true, false) as MeshInstance3D
	rear.mesh = frame_src.mesh
	frame_scene.free()
	var rear_glass: MeshInstance3D = yard._box(cab,"Rear cab window",Vector3(1.45,1.08,.012),Vector3(0,2.40,.769),GLASS)
	rear_glass.material_override = glazing
	yard._box(cab,"Front fascia",Vector3(1.78,.34,.09),Vector3(0,1.56,-.72),PAINT)
	var console_scene := preload("res://environment/road_grader_console.glb").instantiate()
	var console_source := console_scene.find_child("Console", true, false) as MeshInstance3D
	var console: MeshInstance3D = yard._box(cab,"Instrument console",Vector3(.64,.22,.23),Vector3(0,1.66,-.51),DARK)
	console.mesh = console_source.mesh
	console_scene.free()
	yard._box(cab,"Instrument display",Vector3(.32,.08,.012),Vector3(0,1.70,-.385),STEEL)
	for side in [-1,1]:
		yard._shaft(cab,"Raked front pillar %s" % side,Vector3(side*.87,1.69,-.81),Vector3(side*.90,2.97,-.38),.061,DARK)
		yard._shaft(cab,"Rear pillar %s" % side,Vector3(side*.87,1.69,.67),Vector3(side*.90,2.97,.59),.061,DARK)
		var door: MeshInstance3D = yard._box(cab,"Raked lower door %s" % side,Vector3(.055,.65,1.25),Vector3(side*.91,1.83,0),PAINT)
		_shape_door(door,side)
		var glass: MeshInstance3D = yard._box(cab,"Side window %s" % side,Vector3(.022,.75,1.21),Vector3(side*.92,2.51,0),GLASS)
		glass.material_override = side_glazing
		_shape_side_window(glass,side)
		yard._box(cab,"Door handle %s" % side,Vector3(.075,.035,.18),Vector3(side*.95,2.06,-.28),DARK)
		yard._shaft(cab,"Mirror arm %s" % side,Vector3(side*.91,2.62,-.52),Vector3(side*1.16,2.62,-.67),.038,DARK)
		yard._box(cab,"Mirror lower stay %s" % side,Vector3(.023,.27,.023),Vector3(side*1.16,2.485,-.67),DARK)
		var upper_mirror: MeshInstance3D = yard._box(cab,"Upper mirror housing %s" % side,Vector3(.12,.27,.23),Vector3(side*1.16,2.65,-.68),DARK)
		upper_mirror.mesh = upper_mesh
		var lower_mirror: MeshInstance3D = yard._box(cab,"Lower mirror housing %s" % side,Vector3(.105,.16,.17),Vector3(side*1.16,2.36,-.68),DARK)
		lower_mirror.mesh = lower_mesh
		yard._box(cab,"Upper mirror glass %s" % side,Vector3(.095,.22,.012),Vector3(side*1.16,2.65,-.555),STEEL)
		yard._box(cab,"Lower mirror glass %s" % side,Vector3(.08,.12,.012),Vector3(side*1.16,2.36,-.585),STEEL)
		yard._box(cab,"Cab work lamp %s" % side,Vector3(.23,.13,.08),Vector3(side*.72,2.95,-.84),Color("#f5efdf"))
	var windshield: MeshInstance3D = yard._box(cab,"Panoramic windshield",Vector3(1.75,1.04,.024),Vector3(0,2.50,-.72),GLASS)
	windshield.material_override = glazing
	windshield.position.z = -.58
	windshield.rotation.x = .37
	var divider: MeshInstance3D = yard._box(cab,"Windshield divider",Vector3(.036,1.05,.045),Vector3(0,2.50,-.61),DARK)
	divider.rotation.x = .37
	var wiper_scene := preload("res://environment/road_grader_wipers.glb").instantiate()
	var wiper_source := wiper_scene.find_child("Wipers", true, false) as MeshInstance3D
	var wipers: MeshInstance3D = yard._box(cab,"Windshield wipers",Vector3(1.46,.21,.045),Vector3(0,1.99,-.79),DARK)
	wipers.mesh = wiper_source.mesh
	wipers.rotation.x = .37
	wiper_scene.free()
	yard._cylinder(cab,"Amber beacon",.12,.15,Vector3(0,3.25,.19),Color("#ef912b"))

func _build_moldboard(circle: Node3D, yard: Node3D) -> void:
	var blade: Node3D = yard._pivot(circle,"Moldboard blade",Vector3(0,-.39,-.27))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for column in 24:
		var xa := lerpf(-1.73,1.73,float(column)/24.0)
		var xb := lerpf(-1.73,1.73,float(column+1)/24.0)
		for row in 8:
			var lo := float(row)/8.0
			var hi := float(row+1)/8.0
			surface.add_triangle_fan(PackedVector3Array([_blade_point(xa,lo),_blade_point(xb,lo),_blade_point(xb,hi),_blade_point(xa,hi)]))
	surface.generate_normals()
	surface.index()
	var face := MeshInstance3D.new()
	face.name = "Curved moldboard face"
	face.mesh = surface.commit()
	face.material_override = yard.city._material(PAINT,.44)
	blade.add_child(face)
	yard._box(blade,"Hardened cutting edge",Vector3(3.49,.12,.08),Vector3(0,-.10,-.27),STEEL)
	yard._cylinder(blade,"Rolled moldboard lip",.065,3.44,Vector3(0,.64,.025),PAINT.lightened(.14),Vector3.RIGHT)
	yard._box(blade,"Moldboard backing rib",Vector3(3.20,.095,.075),Vector3(0,.36,.15),DARK)
	for side in [-1,1]:
		yard._box(blade,"Blade end bit %s" % side,Vector3(.08,.71,.29),Vector3(side*1.75,.24,-.12),STEEL)
		yard._shaft(blade,"Blade brace %s" % side,Vector3(side*.96,.30,.15),Vector3(side*1.42,.37,.34),.055,DARK)
	blade.set_meta("cutting_edge_left",Vector3(-1.73,-.10,-.27))
	blade.set_meta("cutting_edge_right",Vector3(1.73,-.10,-.27))

func _blade_point(x: float, t: float) -> Vector3:
	return Vector3(x,-.06+t*.71,-.24+.27*sin(t*PI*.72))

func _shape_frame(part: MeshInstance3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	var previous := PackedVector3Array()
	for step in 13:
		var f := float(step)/12.0
		var z := lerpf(-3.16,3.16,f)
		var width := lerpf(.20,.33,smoothstep(.15,.80,f))
		var rise := .055*sin(PI*f)
		var ring := PackedVector3Array([
			Vector3(-width*.73,-.19+rise,z),Vector3(-width,-.12+rise,z),
			Vector3(-width,.11+rise,z),Vector3(-width*.73,.19+rise,z),
			Vector3(width*.73,.19+rise,z),Vector3(width,.11+rise,z),
			Vector3(width,-.12+rise,z),Vector3(width*.73,-.19+rise,z)])
		if step == 0:
			surface.set_smooth_group(-1)
			var cap := ring.duplicate()
			cap.reverse()
			surface.add_triangle_fan(cap)
			surface.set_smooth_group(0)
		else:
			for edge in ring.size():
				var next := (edge+1)%ring.size()
				surface.add_triangle_fan(PackedVector3Array([ring[edge],previous[edge],previous[next],ring[next]]))
		if step == 12:
			surface.set_smooth_group(-1)
			surface.add_triangle_fan(ring)
		previous = ring
	surface.generate_normals()
	surface.index()
	part.mesh = surface.commit()

func _shape_door(part: MeshInstance3D, side: int) -> void:
	var outer_x := side*.028
	var inner_x := -side*.028
	var profile := PackedVector3Array([
		Vector3(outer_x,-.325,-.65),Vector3(outer_x,.325,-.35),
		Vector3(outer_x,.325,.56),Vector3(outer_x,-.325,.625)])
	var inner := PackedVector3Array()
	for point in profile: inner.append(Vector3(inner_x,point.y,point.z))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if side > 0:
		surface.add_triangle_fan(profile)
		inner.reverse()
		surface.add_triangle_fan(inner)
	else:
		var outer := profile.duplicate()
		outer.reverse()
		surface.add_triangle_fan(outer)
		surface.add_triangle_fan(inner)
	for edge in profile.size():
		var next := (edge+1)%profile.size()
		surface.add_triangle_fan(PackedVector3Array([profile[edge],inner_x_form(profile[edge],inner_x),inner_x_form(profile[next],inner_x),profile[next]]))
	surface.generate_normals()
	surface.index()
	part.mesh = surface.commit()

func inner_x_form(point: Vector3, x: float) -> Vector3:
	return Vector3(x,point.y,point.z)

func _shape_side_window(part: MeshInstance3D, side: int) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outline := PackedVector3Array([
		Vector3(0,-.375,-.625),Vector3(0,.375,-.32),
		Vector3(0,.375,.56),Vector3(0,-.375,.605)])
	if side < 0: outline.reverse()
	surface.add_triangle_fan(outline)
	surface.generate_normals()
	part.mesh = surface.commit()

func _build_front_snowplow(pivot: Node3D, yard: Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for column in 20:
		var left := lerpf(-1.59,1.59,float(column)/20.0)
		var right := lerpf(-1.59,1.59,float(column+1)/20.0)
		for row in 6:
			var low := float(row)/6.0
			var high := float(row+1)/6.0
			surface.add_triangle_fan(PackedVector3Array([
				_snowplow_point(left,low),_snowplow_point(right,low),
				_snowplow_point(right,high),_snowplow_point(left,high)]))
	surface.generate_normals()
	surface.index()
	var face := MeshInstance3D.new()
	face.name = "Curved winter plow face"
	face.mesh = surface.commit()
	face.material_override = yard.city._material(Color("#b39a69"),.73)
	pivot.add_child(face)
	yard._box(pivot,"Winter plow cutting edge",Vector3(3.24,.10,.08),Vector3(0,-.37,-.10),STEEL)
	yard._cylinder(pivot,"Rolled winter plow lip",.07,3.18,Vector3(0,.35,.08),STEEL,Vector3.RIGHT)
	for side in [-1,1]:
		yard._box(pivot,"Winter plow end plate %s" % side,Vector3(.09,.74,.36),Vector3(side*1.60,0,0),DARK)
		yard._beam(pivot,"Winter plow mount %s" % side,Vector3(side*.35,.40,.25),Vector3(side*1.12,-.06,.08),.09,.12,DARK)
	pivot.set_meta("raised_y",.80)
	pivot.set_meta("working_y",.42)
	pivot.set_meta("cutting_edge_left",Vector3(-1.59,-.37,-.10))
	pivot.set_meta("cutting_edge_right",Vector3(1.59,-.37,-.10))

func _snowplow_point(x: float, t: float) -> Vector3:
	return Vector3(x,-.34+t*.68,-.08+.22*sin(t*PI*.72))

func _batch_static_parts(root: Node3D) -> void:
	# Keep semantic source nodes for inspection while replacing opaque fixed pieces.
	var by_finish := {}
	for child in root.get_children():
		if not child is MeshInstance3D: continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		if String(part.name).contains("lamp") or String(part.name).contains("beacon"): continue
		var key := finish.get_instance_id()
		if not by_finish.has(key): by_finish[key] = []
		by_finish[key].append(part)
	for key in by_finish:
		var parts: Array = by_finish[key]
		if parts.size() < 2: continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			for index in part.mesh.get_surface_count():
				surface.append_from(part.mesh,index,part.transform)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed body finish batch"
		batch.mesh = surface.commit()
		batch.material_override = parts[0].material_override
		root.add_child(batch)
		for part: MeshInstance3D in parts: part.visible = false

func _batch_wheel_lugs(root: Node3D) -> void:
	for node in root.find_children("Wheel","Node3D",true,false):
		var wheel := node as Node3D
		var lugs: Array[MeshInstance3D] = []
		for child in wheel.get_children():
			if child is MeshInstance3D and child.name == "Lug nut": lugs.append(child)
		if lugs.size() < 2: continue
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = lugs[0].mesh
		instances.instance_count = lugs.size()
		for index in lugs.size():
			instances.set_instance_transform(index,lugs[index].transform)
			lugs[index].visible = false
		var batch := MultiMeshInstance3D.new()
		batch.name = "Wheel lug instances"
		batch.multimesh = instances
		batch.material_override = lugs[0].material_override
		wheel.add_child(batch)
