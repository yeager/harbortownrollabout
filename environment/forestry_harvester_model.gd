extends RefCounted
## Generic eight-wheel forestry harvester facing local -Z.

const PAINT := Color("#829341")
const FRAME := Color("#323a35")
const STEEL := Color("#89928b")
const RUBBER := Color("#232626")
const GLASS := Color(.27, .45, .49, .43)
const Batch := preload("res://environment/telehandler_model.gd")

class FeedRollers extends MultiMesh:
	# Keep the axle positions on the CPU. The dummy renderer returns identity on readback.
	var poses: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY]

	func set_angle(angle: float) -> void:
		for index in 2:
			poses[index].basis = Basis(Vector3.UP, -angle if index == 0 else angle)
			set_instance_transform(index, poses[index])

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Forestry harvester"
	var front: Node3D = yard._pivot(root, "Articulated front frame", Vector3.ZERO)
	var rear: Node3D = yard._pivot(root, "Rear frame", Vector3.ZERO)
	yard._box(front, "Front frame rail", Vector3(1.48,.46,3.55), Vector3(0,1.03,-1.83), FRAME)
	yard._box(rear, "Rear frame rail", Vector3(1.56,.48,3.35), Vector3(0,1.05,1.77), FRAME)
	yard._cylinder(root, "Articulation pin", .24, .72, Vector3(0,1.07,0), STEEL)
	for side in [-1, 1]:
		yard._shaft(root, "Steering cylinder", Vector3(side*.61,1.07,.63), Vector3(side*.61,1.07,-.63), .09, STEEL)
		yard._box(front, "Front work lamp housing", Vector3(.34,.20,.16), Vector3(side*.53,1.26,-3.61), FRAME)
		yard._box(front, "Front work lamp lens", Vector3(.27,.13,.025), Vector3(side*.53,1.26,-3.70), Color("#e5dcb8"))
		for step in 3:
			yard._box(front, "Cab access tread", Vector3(.31,.065,.63), Vector3(side*.91,.72+step*.23,-.76), STEEL)
	var bogies: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	var guard_scene := preload("res://vehicles/forestry_harvester_tandem_guard.glb").instantiate()
	var guard_mesh := (guard_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	guard_scene.free()
	for frame in [front, rear]:
		var z: float = -2.08 if frame == front else 1.94
		for side in [-1, 1]:
			var guard: MeshInstance3D = yard._box(frame, "Tandem wheel guard", Vector3(.50,.10,2.50), Vector3(side*1.14,1.34,z), PAINT)
			guard.mesh = guard_mesh
			var bogie: Node3D = yard._pivot(frame, "Bogie", Vector3(side*1.14,.63,z))
			bogies.append(bogie)
			yard._box(bogie, "Bogie beam", Vector3(.26,.26,1.48), Vector3.ZERO, FRAME)
			for axle in [-.65, .65]:
				var wheel: Node3D = yard._pivot(bogie, "Rolling wheel", Vector3(side*.12,0,axle))
				wheels.append(wheel)
				wheel.set_meta("radius", .61)
				yard._cylinder(wheel, "Tire", .56, .42, Vector3.ZERO, RUBBER, Vector3.RIGHT)
				yard._cylinder(wheel, "Rim", .33, .045, Vector3(side*.22,0,0), PAINT, Vector3.RIGHT)
				yard._cylinder(wheel, "Hub", .15, .09, Vector3(side*.25,0,0), STEEL, Vector3.RIGHT)
				for lug in 6:
					var a := TAU * lug / 6.0
					yard._cylinder(wheel, "Hub nut", .026, .035, Vector3(side*.30,cos(a)*.23,sin(a)*.23), STEEL, Vector3.RIGHT)
				_tread(wheel, yard)
				Batch.new()._batch_fixed(wheel)
	var hood_source := preload("res://vehicles/forestry_harvester_hood.glb").instantiate()
	var hood_mesh := hood_source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var hood := MeshInstance3D.new()
	hood.name = "Rounded engine enclosure"
	hood.mesh = hood_mesh.mesh
	hood.material_override = yard.city._material(PAINT, .43)
	hood.position = Vector3(0,1.87,1.75)
	rear.add_child(hood)
	hood_source.free()
	for side in [-1, 1]:
		for slot in 8:
			for row in 3:
				yard._box(rear, "Cooling louvre", Vector3(.018,.038,.18), Vector3(side*.918,1.70+row*.19,.76+slot*.28), FRAME)
		yard._box(rear, "Rear lamp", Vector3(.22,.15,.08), Vector3(side*.64,1.42,3.46), Color("#b83c26"))
	yard._cylinder(rear, "Exhaust", .075, .90, Vector3(.64,2.52,2.53), FRAME)
	yard._box(rear, "Rear radiator grille", Vector3(1.38,.68,.045), Vector3(0,1.87,3.035), FRAME)
	for slat in 9:
		var x := -.60 + slat * .15
		yard._box(rear, "Radiator guard slat", Vector3(.035,.61,.025), Vector3(x,1.87,3.065), STEEL)
	yard._box(rear, "Rear bumper", Vector3(2.12,.22,.25), Vector3(0,1.02,3.50), FRAME)
	yard._cylinder(rear, "Tow pin", .10, .22, Vector3(0,.91,3.65), STEEL)
	var cab: Node3D = yard._pivot(front, "Leveling cab", Vector3(0,1.40,-.92))
	yard._box(cab, "Cab floor", Vector3(1.55,.18,1.78), Vector3(0,.09,0), FRAME)
	var roof: MeshInstance3D = yard._box(cab, "Cab roof", Vector3(1.66,.19,1.89), Vector3(0,2.20,-.02), PAINT)
	yard._round_lift_panel(roof, .09)
	var glass: StandardMaterial3D = yard.city._material(GLASS, .16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1, 1]:
		for z in [-.80, .80]:
			yard._shaft(cab, "Cab pillar", Vector3(side*.72,.16,z), Vector3(side*.76,2.12,z*.90), .05, FRAME)
		var pane: MeshInstance3D = yard._box(cab, "Side glazing", Vector3(.018,1.80,1.52), Vector3(side*.74,1.15,0), GLASS)
		pane.material_override = glass
		yard._box(cab, "Entry step", Vector3(.32,.08,.72), Vector3(side*.86,-.28,.25), FRAME)
		yard._shaft(cab, "Door handle", Vector3(side*.79,.75,.30), Vector3(side*.79,.75,.57), .025, STEEL)
		yard._shaft(cab, "Mirror arm", Vector3(side*.74,1.80,-.71), Vector3(side*1.04,1.78,-.91), .028, FRAME)
		yard._box(cab, "Mirror housing", Vector3(.09,.27,.20), Vector3(side*1.04,1.78,-.91), FRAME)
		yard._box(cab, "Mirror face", Vector3(.012,.22,.15), Vector3(side*1.09,1.78,-.91), STEEL)
		for lamp_x in [.40, .65]:
			yard._box(cab, "Roof work light", Vector3(.17,.13,.12), Vector3(side*lamp_x,2.09,-.94), FRAME)
			yard._box(cab, "Roof work lens", Vector3(.13,.09,.02), Vector3(side*lamp_x,2.09,-1.01), Color("#e5dcb8"))
	for z in [-.78, .78]:
		var pane: MeshInstance3D = yard._box(cab, "End glazing", Vector3(1.40,1.86,.018), Vector3(0,1.15,z), GLASS)
		pane.material_override = glass
	yard._shaft(cab, "Wiper arm", Vector3(-.12,.35,-.80), Vector3(.39,1.19,-.80), .018, FRAME)
	yard._shaft(cab, "Wiper blade", Vector3(.15,1.18,-.81), Vector3(.63,1.18,-.81), .022, RUBBER)
	yard._box(cab, "Seat cushion", Vector3(.59,.15,.55), Vector3(0,.56,.20), RUBBER)
	yard._box(cab, "Seat back", Vector3(.59,.65,.14), Vector3(0,.88,.44), RUBBER)
	yard._box(cab, "Dashboard", Vector3(1.12,.24,.28), Vector3(0,.83,-.66), FRAME)
	var wheel: Node3D = yard._pivot(cab, "Steering wheel", Vector3(0,1.08,-.42))
	yard._add_dished_wheel(wheel, .16, .21, RUBBER)
	yard._shaft(cab, "Steering column", Vector3(0,.78,-.60), wheel.position, .04, FRAME)
	var boom: Node3D = yard._pivot(front, "Crane lift", Vector3(0,1.55,-2.30))
	yard._cylinder(front, "Crane base", .38, .32, boom.position, FRAME)
	yard._beam(boom, "Main boom", Vector3.ZERO, Vector3(0,2.20,-1.25), .34,.43, PAINT)
	yard._shaft(boom, "Lift ram", Vector3(.22,.12,-.05), Vector3(.22,1.63,-.92), .075, STEEL)
	_hose(yard, boom, [Vector3(-.20,.05,0), Vector3(-.23,.75,-.24),
		Vector3(-.23,1.50,-.78), Vector3(-.20,2.16,-1.22)])
	var stick: Node3D = yard._pivot(boom, "Crane elbow", Vector3(0,2.20,-1.25))
	yard._cylinder(stick, "Elbow pin", .20, .52, Vector3.ZERO, STEEL, Vector3.RIGHT)
	yard._beam(stick, "Outer boom", Vector3.ZERO, Vector3(0,-1.52,-1.36), .26,.30, PAINT)
	yard._shaft(stick, "Outer ram", Vector3(.17,-.12,0), Vector3(.17,-1.16,-1.04), .055, STEEL)
	_hose(yard, stick, [Vector3(-.18,0,0), Vector3(-.21,-.5,-.35),
		Vector3(-.20,-1.02,-.91), Vector3(-.17,-1.50,-1.34)])
	var head: Node3D = yard._pivot(stick, "Harvesting head", Vector3(0,-1.52,-1.36))
	yard._box(head, "Head back plate", Vector3(.78,1.03,.15), Vector3(0,-.55,.16), PAINT)
	yard._cylinder(head, "Head rotator", .17, .32, Vector3(0,-.13,0), STEEL)
	var bars := preload("res://vehicles/forestry_feed_teeth.glb").instantiate()
	var teeth := (bars.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	bars.free()
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#948b79")
	steel.metallic = .72
	steel.roughness = .49
	var rollers := FeedRollers.new()
	rollers.transform_format = MultiMesh.TRANSFORM_3D
	rollers.mesh = teeth
	rollers.instance_count = 2
	for side in [-1, 1]:
		yard._box(head, "Head cheek %d" % side, Vector3(.13,.90,.23), Vector3(side*.38,-.55,.055), PAINT)
		yard._cylinder(head, "Knife pivot", .10, .17, Vector3(side*.36,-.25,-.11), STEEL, Vector3.UP)
		for level in [-.27, -.88]:
			var elbow := Vector3(side*.57,level,-.31)
			yard._beam(head, "Curved knife root", Vector3(side*.36,level,-.10), elbow, .13,.13, STEEL)
			yard._beam(head, "Curved knife tip", elbow, Vector3(side*.24,level,-.51), .10,.11, STEEL)
		var centre := Vector3(side*.35,-.59,-.25)
		yard._cylinder(head, "Roller axle", .092, .49, centre, FRAME)
		for end in [-1, 1]:
			yard._cylinder(head, "Roller flange", .137, .022, centre + Vector3.UP*end*.183, STEEL)
			yard._box(head, "Bearing carrier", Vector3(.18,.065,.37),
				centre + Vector3(0,end*.23,.11), PAINT)
		rollers.poses[0 if side < 0 else 1].origin = centre
	rollers.set_angle(0.0)
	var pair := MultiMeshInstance3D.new()
	pair.name = "Feed roller teeth"
	pair.multimesh = rollers
	pair.material_override = steel
	# The axle and flanges cast the drum shadow.
	pair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(pair)
	yard._box(head, "Saw housing", Vector3(.95,.18,.61), Vector3(0,-1.10,-.04), FRAME)
	for frame in [root, front, rear, cab, boom, stick, head]:
		Batch.new()._batch_fixed(frame, yard if frame == head else null)
	return {"front":front, "rear":rear, "bogies":bogies, "wheels":wheels, "cab":cab,
		"wheel":wheel, "boom":boom, "stick":stick, "head":head, "rollers":rollers,
		"seat":cab.get_node("Seat cushion")}

func _hose(yard: Node3D, parent: Node3D, points: Array) -> void:
	for i in range(1, points.size()):
		yard._shaft(parent, "Hydraulic hose", points[i - 1], points[i], .028, RUBBER)

func _tread(wheel: Node3D, yard: Node3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(.21,.065,.17)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = 40
	for row in 20:
		for side in 2:
			var a := TAU * (row + side*.2) / 20.0
			var s := -1.0 if side == 0 else 1.0
			var basis := Basis(Vector3.RIGHT, a) * Basis(Vector3.UP, s*.35)
			multi.set_instance_transform(row*2+side, Transform3D(basis, Vector3(s*.10,cos(a)*.575,sin(a)*.575)))
	var tread := MultiMeshInstance3D.new()
	tread.multimesh = multi
	tread.material_override = yard.city._material(RUBBER.darkened(.06))
	wheel.add_child(tread)
