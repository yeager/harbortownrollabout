extends RefCounted
## Generic road–rail maintenance truck. The truck faces local -Z.
## Rail gear and road wheel hubs move independently.

const PAINT := Color("#97aba8")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")
const GLASS := Color(.32,.49,.53,.36)

var finishes := {}

const ARM := .85
const PIVOT_HEIGHT := .54
const RAIL_TOP := .1175
const TREAD := .25

static func lift(deployment: float) -> float:
	return maxf(0, RAIL_TOP + TREAD - PIVOT_HEIGHT + ARM * sin(angle() * deployment))

static func angle() -> float:
	return asin((PIVOT_HEIGHT - TREAD) / ARM)

static func pose(gear: Node3D, deployment: float) -> void:
	gear.rotation.x = float(gear.get_meta("deploy_angle")) * deployment
	var barrel: Node3D = gear.get_meta("barrel")
	var rod: Node3D = gear.get_meta("rod")
	var end := gear.transform * Vector3(0,0,signf(float(gear.get_meta("deploy_angle"))) * .62)
	var axis := (end - barrel.position).normalized()
	barrel.basis = Basis(Quaternion(Vector3.UP, axis))
	rod.basis = barrel.basis
	rod.position = end - axis * .21

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Road–rail maintenance truck"
	var truck: Node3D = yard._pivot(root, "Road-rail chassis", Vector3.ZERO)
	yard._box(truck, "Ladder frame", Vector3(1.05,.30,6.65), Vector3(0,.82,-.18), FRAME)
	for side in [-1,1]:
		yard._box(truck, "Frame rail", Vector3(.16,.28,6.8), Vector3(side*.48,.86,-.18), FRAME)
		yard._box(truck, "Side tank", Vector3(.46,.51,1.30), Vector3(side*.86,.78,-.56), STEEL)
		for z in [-1.0,-.12]:
			yard._box(truck, "Tank strap", Vector3(.48,.53,.055), Vector3(side*.86,.78,z), FRAME)
		yard._box(truck, "Cab step", Vector3(.43,.11,.52), Vector3(side*1.03,.72,-2.85), STEEL)
		for mount_z in [-3.05,-2.65]:
			yard._box(truck,"Step hanger",Vector3(.08,.38,.07),Vector3(side*.98,.92,mount_z),FRAME)
		yard._box(truck, "Rear mudguard", Vector3(.55,.10,1.21), Vector3(side*.94,1.055,1.32), FRAME)
		yard._box(truck, "Rear mudflap", Vector3(.49,.53,.055), Vector3(side*.94,.74,1.91), RUBBER)
	# Cab-over cab with a glazed passenger compartment.
	yard._box(truck, "Cab floor", Vector3(2.14,.20,1.66), Vector3(0,1.18,-2.56), PAINT)
	var cab_scene := preload("res://vehicles/road_rail_cab.glb").instantiate()
	var cab_src := cab_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var cab := MeshInstance3D.new()
	cab.name = "Rounded lower cab"
	cab.mesh = cab_src.mesh
	cab.position = Vector3(0,1.58,-2.55)
	cab.material_override = yard._cover_enamel(PAINT,.42)
	truck.add_child(cab)
	cab_scene.free()
	var bumper_scene := preload("res://vehicles/road_rail_bumper.glb").instantiate()
	var bumper_mesh := (bumper_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	bumper_scene.free()
	var front_bumper: MeshInstance3D = yard._box(truck, "Front bumper", Vector3(2.27,.23,.22), Vector3(0,.96,-3.48), FRAME)
	front_bumper.mesh = bumper_mesh
	yard._box(truck, "Radiator grille", Vector3(1.23,.43,.088), Vector3(0,1.58,-3.39), FRAME)
	for i in 4:
		yard._box(truck, "Grille slat", Vector3(1.14,.026,.055), Vector3(0,1.42+i*.10,-3.435), STEEL)
	for side in [-1,1]:
		yard._box(truck, "Headlight bezel", Vector3(.397,.259,.12), Vector3(side*.86,1.48,-3.38), FRAME)
		yard._box(truck, "Headlight", Vector3(.284,.168,.03), Vector3(side*.821,1.48,-3.445), Color("#e7e4c7"))
		yard._box(truck, "Indicator", Vector3(.053,.169,.028), Vector3(side*1.004,1.48,-3.445), Color("#e99522"))
		yard._box(truck, "Door handle", Vector3(.09,.06,.22), Vector3(side*1.12,1.85,-2.05), FRAME)
		for z in [-3.34,-1.75]:
			yard._box(truck, "Cab pillar", Vector3(.095,1.24,.095), Vector3(side*1.04,2.38,z), PAINT)
		yard._shaft(truck, "Mirror arm", Vector3(side*1.05,2.68,-3.30), Vector3(side*1.37,2.65,-3.38), .034, FRAME)
		yard._box(truck, "Mirror", Vector3(.12,.43,.19), Vector3(side*1.37,2.44,-3.38), FRAME)
		yard._box(truck, "Mirror face", Vector3(.099,.386,.017), Vector3(side*1.37,2.44,-3.282), STEEL)
	var roof_scene := preload("res://vehicles/tree_spade_cab.glb").instantiate()
	var roof_source := roof_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var roof := MeshInstance3D.new()
	roof.name = "Rounded cab roof"
	roof.mesh = roof_source.mesh
	roof.position = Vector3(0,3.04,-2.55)
	roof.material_override = cab.material_override
	truck.add_child(roof)
	roof_scene.free()
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1,1]:
		yard._box(truck, "Door header", Vector3(.066,.107,1.55), Vector3(side*1.055,2.888,-2.55), RUBBER)
		yard._box(truck, "Door sill", Vector3(.085,.075,1.545), Vector3(side*1.046,1.897,-2.55), RUBBER)
		var pane: MeshInstance3D = yard._box(truck, "Door glazing", Vector3(.018,.97,1.48), Vector3(side*1.055,2.37,-2.55), GLASS)
		pane.material_override = glass
	for z in [-3.34,-1.75]:
		yard._box(truck, "Glass header", Vector3(2.02,.105,.065), Vector3(0,2.892,z), RUBBER)
		yard._box(truck, "Glass sill", Vector3(2.02,.078,.092), Vector3(0,1.906,z), RUBBER)
		var pane: MeshInstance3D = yard._box(truck, "Cab glazing", Vector3(2.00,1.00,.018), Vector3(0,2.38,z), GLASS)
		pane.material_override = glass
	yard._box(truck, "Dashboard", Vector3(1.72,.23,.25), Vector3(0,1.91,-3.17), FRAME)
	yard._box(truck, "Seat cushion", Vector3(.52,.14,.53), Vector3(-.46,1.72,-2.27), RUBBER)
	yard._box(truck, "Seat back", Vector3(.52,.56,.14), Vector3(-.46,1.99,-2.02), RUBBER)
	# Windshield wipers, roof beacon and hand rails remain fixed to the cab.
	for side in [-1,1]:
		yard._shaft(truck, "Wiper arm", Vector3(side*.53,1.94,-3.365), Vector3(side*.31,2.38,-3.365), .016, FRAME)
		yard._shaft(truck, "Wiper blade", Vector3(side*.31-.24,2.38,-3.38), Vector3(side*.31+.24,2.38,-3.38), .019, RUBBER)
		for y in [1.63,2.42]:
			yard._shaft(truck, "Grab rail foot", Vector3(side*1.02,y,-1.85), Vector3(side*1.14,y,-1.85), .026, STEEL)
		yard._shaft(truck, "Cab grab rail", Vector3(side*1.14,1.63,-1.85), Vector3(side*1.14,2.42,-1.85), .028, STEEL)
	yard._cylinder(truck, "Beacon base", .12,.086,Vector3(.74,3.192,-2.01),FRAME,Vector3.UP)
	var beacon: MeshInstance3D = yard._cylinder(truck, "Amber beacon", .095,.18,Vector3(.74,3.31,-2.01),Color("#e99522"),Vector3.UP)
	beacon.material_override = yard.box_finishes[Color("#e99522")]
	var seat := Marker3D.new()
	seat.position = Vector3(-.46,1.76,-2.27)
	truck.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.48,0,-2.45)
	truck.add_child(boarding)
	var wheel: Node3D = yard._pivot(truck, "Steering wheel", Vector3(-.46,2.08,-2.94))
	wheel.rotation.x = .85
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	torus.rings = 32
	torus.ring_segments = 8
	rim.mesh = torus
	rim.rotation.x = PI/2
	rim.material_override = yard.city._material(RUBBER)
	wheel.add_child(rim)
	for i in 3:
		var angle := TAU*i/3
		yard._shaft(wheel, "Steering spoke", Vector3.ZERO, Vector3(cos(angle)*.15,sin(angle)*.15,0), .015, FRAME)
	var knuckles: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	for side in [-1,1]:
		var knuckle: Node3D = yard._pivot(truck, "Front steering knuckle", Vector3(side*.98,.48,-1.95))
		knuckles.append(knuckle)
		wheels.append(_wheel(knuckle, yard, Vector3.ZERO, side))
		var rear := wheels.back().duplicate() as Node3D
		rear.position = Vector3(side*.98,.48,1.32)
		truck.add_child(rear)
		wheels.append(rear)
	# The road chassis remains complete in both modes. Guide gear swings out
	# beyond each bumper and lowers its flanged wheels onto the rails.
	yard._box(truck,"Maintenance bed",Vector3(2.24,.17,3.54),Vector3(0,1.19,.43),FRAME)
	for side in [-1,1]:
		yard._box(truck,"Tool locker",Vector3(.48,.62,2.63),Vector3(side*.92,1.55,.61),YELLOW)
		for z in [-.22,.63,1.48]:
			yard._box(truck,"Locker door",Vector3(.035,.48,.77),Vector3(side*1.175,1.55,z),PAINT)
			yard._box(truck,"Locker latch",Vector3(.055,.055,.18),Vector3(side*1.20,1.65,z),FRAME)
		yard._shaft(truck,"Bed handrail",Vector3(side*.98,2.02,-.64),Vector3(side*.98,2.02,1.89),.035,STEEL)
		for z in [-.64,.63,1.89]:
			yard._shaft(truck,"Rail stanchion",Vector3(side*.98,1.83,z),Vector3(side*.98,2.02,z),.029,STEEL)
		yard._box(truck,"Rear lamp",Vector3(.28,.15,.06),Vector3(side*.84,1.11,2.22),Color("#b43423"))
	yard._box(truck,"Bed floor",Vector3(1.33,.07,2.84),Vector3(0,1.32,.42),STEEL)
	yard._box(truck,"Equipment chest",Vector3(1.06,.52,.80),Vector3(0,1.61,.12),FRAME)
	for i in 5:
		yard._box(truck,"Bed grip",Vector3(1.25,.025,.04),Vector3(0,1.37,.72+i*.24),FRAME)
	var rail_wheels: Array[Node3D] = []
	var guide_parts: Array[MeshInstance3D] = [
		_guide_part(preload("res://vehicles/road_rail_guide.glb"), "Machined guide wheel", STEEL, .72, .32),
		_guide_part(preload("res://vehicles/baler_tractor_hub.glb"), "Guide wheel hub", YELLOW, .2, .43)
	]
	guide_parts[1].scale = Vector3.ONE * .80
	guide_parts[1].position.x = .070
	var front_gear := _rail_gear(truck,yard,-2.35,-1,rail_wheels,guide_parts)
	var rear_gear := _rail_gear(truck,yard,2.15,1,rail_wheels,guide_parts)
	for template in guide_parts: template.free()
	for part in [truck,front_gear,rear_gear]:
		_batch_fixed(part)
	var grip_left := Marker3D.new()
	var grip_right := Marker3D.new()
	grip_left.position = Vector3(-.16,0,0)
	grip_right.position = Vector3(.16,0,0)
	wheel.add_child(grip_left)
	wheel.add_child(grip_right)
	return {"machine":truck,"boarding":boarding,"seat":seat,"steering":wheel,
		"wheels":wheels,"knuckles":knuckles,"front_gear":front_gear,"rear_gear":rear_gear,
		"rail_wheels":rail_wheels,"grip_left":grip_left,"grip_right":grip_right}

func _guide_part(scene: PackedScene, label: String, color: Color, metal: float, rough: float) -> MeshInstance3D:
	var root := scene.instantiate()
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = root.find_children("*","MeshInstance3D",true,false)[0].mesh
	root.free()
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.metallic = metal
	finish.roughness = rough
	part.material_override = finish
	return part

func _rail_gear(truck: Node3D, yard: Node3D, z: float, side: int, wheels: Array[Node3D], guide_parts: Array[MeshInstance3D]) -> Node3D:
	var gear: Node3D = yard._pivot(truck,"Deployable rail gear",Vector3(0,PIVOT_HEIGHT,z))
	gear.set_meta("deploy_angle",side * angle())
	for x in [-.48,.48]:
		yard._box(truck,"Pivot bracket",Vector3(.14,.28,.19),Vector3(x,.64,z),FRAME)
		yard._cylinder(truck,"Pivot pin",.08,.24,Vector3(x,PIVOT_HEIGHT,z),STEEL,Vector3.RIGHT)
		yard._beam(gear,"Guide gear arm",Vector3(x,0,0),Vector3(x,0,side*ARM),.14,.14,YELLOW)
		yard._cylinder(gear,"Bearing",.118,.19,Vector3(x,0,side*ARM),YELLOW,Vector3.RIGHT)
	yard._cylinder(gear,"Rail axle",.095,1.56,Vector3(0,0,side*ARM),FRAME,Vector3.RIGHT)
	yard._cylinder(gear,"Clevis pin",.055,1.02,Vector3(0,0,side*.62),STEEL,Vector3.RIGHT)
	var anchor := Vector3(0,.42,z-side*.26)
	yard._box(truck,"Cylinder mount",Vector3(.19,.35,.15),anchor+Vector3.UP*.13,FRAME)
	var barrel: Node3D = yard._pivot(truck,"Lift cylinder",anchor)
	yard._cylinder(barrel,"Sleeve",.075,.51,Vector3.UP*.255,YELLOW)
	var slider: Node3D = yard._pivot(truck,"Slider",Vector3.ZERO)
	var rod: MeshInstance3D = yard._cylinder(slider,"Piston",.045,.42,Vector3.ZERO,STEEL)
	var chrome: StandardMaterial3D = yard.city._material(STEEL,.22).duplicate()
	chrome.metallic = .8
	rod.material_override = chrome
	gear.set_meta("barrel",barrel)
	gear.set_meta("rod",slider)
	pose(gear,0)
	for x in [-.7175,.7175]:
		var wheel: Node3D = yard._pivot(gear,"Flanged rail wheel",Vector3(x,0,side*ARM))
		wheel.set_meta("radius",.25)
		for template in guide_parts:
			var part := template.duplicate() as MeshInstance3D
			if x < 0: part.rotation.y = PI
			part.position.x *= signf(x)
			wheel.add_child(part)
		wheels.append(wheel)
	return gear

func _wheel(parent: Node3D, yard: Node3D, at: Vector3, side: int) -> Node3D:
	var wheel: Node3D = yard._pivot(parent, "Rolling wheel", at)
	wheel.set_meta("radius", .48)
	yard._cylinder(wheel, "Tyre", .46, .35, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	yard._cylinder(wheel, "Wheel rim", .31, .035, Vector3(side*.18,0,0), STEEL, Vector3.RIGHT)
	yard._cylinder(wheel, "Hub", .15, .10, Vector3(side*.20,0,0), FRAME, Vector3.RIGHT)
	var nut := CylinderMesh.new()
	nut.top_radius = .026
	nut.bottom_radius = .026
	nut.height = .035
	nut.radial_segments = 6
	nut.rings = 0
	for i in 8:
		var a := TAU*i/8
		yard._cylinder(wheel, "Wheel nut", .026,.035,Vector3(side*.21,cos(a)*.23,sin(a)*.23),FRAME,Vector3.RIGHT).mesh = nut
	# Merge the tyre lugs into the wheel's fixed finish batch.
	for i in 22:
		var a := TAU*i/22
		var lug: MeshInstance3D = yard._box(wheel, "Tyre tread", Vector3(.32,.055,.11), Vector3(0,cos(a)*.455,sin(a)*.455), RUBBER)
		lug.rotation.x = a
	_batch_fixed(wheel)
	return wheel

func _batch_fixed(parent: Node3D) -> void:
	# Batch fixed opaque surfaces while preserving moving children and glazing.
	var groups := {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0: continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		# Keep yard materials immutable. Share each truck finish across primitives.
		var tint := finish.albedo_color
		if tint in [STEEL, FRAME, RUBBER, PAINT, YELLOW] and part.mesh is PrimitiveMesh:
			if not finishes.has(tint):
				var surface_finish: StandardMaterial3D = finish.duplicate()
				surface_finish.roughness = .36 if tint == STEEL else (.84 if tint == RUBBER else .49)
				surface_finish.metallic = .36 if tint == STEEL else 0.0
				var grain := "brushed" if tint == STEEL else ("rubber" if tint == RUBBER else "paint")
				preload("res://art/surfaces/model_finish.gd").apply_microfinish(surface_finish, grain)
				finishes[tint] = surface_finish
			finish = finishes[tint]
			part.material_override = finish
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
