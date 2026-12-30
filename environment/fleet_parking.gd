extends Node3D
## Wide, two-bank parking beside the western equipment yard.

const SITE := Rect2(-92,39.8,35,44)
const AISLE := Rect2(-81,39.8,11,44)
const APRON := Rect2(-92,42.6,35,41.2)
const DRAINS := [Vector2(-91.4,57),Vector2(-57.6,57),Vector2(-91.4,77.5),Vector2(-57.6,77.5)]
const REAR_WALK := Rect2(-93.5,83.8,38,1.5)
const GARDEN_CENTRES := [-87.5,-74.5,-61.5]
const TOP := -.015
const ROWS := [44.5,53.0,61.5,70.0]
const STATIC_FOOD := Vector3(-86,TOP,53)
const KEBAB := Vector3(-63.5,TOP,61.5)
const PARKING_SIGN := Vector3(-54.8,TOP,40)
const ICE_SIGN := Vector3(-54.8,0,45)
const ICE_SIGN_YAW := -PI*.5
const LAMP_SITES := [Vector3(-92.5,0,57),Vector3(-56.5,0,57),Vector3(-92.5,0,77.5),Vector3(-56.5,0,77.5)]
const BAYS := {
	"ice_cream_van": Vector2(-86,44.5),
	"tipper": Vector2(-86,61.5),
	"refuse_truck": Vector2(-86,70),
	"food_truck_road": Vector2(-63.5,70),
	"harly": Vector2(-63.5,46.6),
	"classic_moped": Vector2(-63.5,44.5),
	"shopping_trike": Vector2(-63.5,53),
	"tuk_tuk": Vector2(-66.5,55.15),
}

var footpath_finish: ShaderMaterial

static func yaw_for(key: String) -> float:
	return -PI*.5 if BAYS[key].x < AISLE.get_center().x else PI*.5

func build(world: Node3D) -> void:
	name = "Western fleet parking"
	footpath_finish = world.sidewalk_finish.duplicate()
	footpath_finish.set_shader_parameter("paving_size",Vector2(.6,.4))
	footpath_finish.set_shader_parameter("paving_stagger",.5)
	world.ground_finishes.append(footpath_finish)
	var pavement: MeshInstance3D = world._make_driving_surface("Fleet parking asphalt",
		Vector3(APRON.size.x,.185,APRON.size.y),Vector3(APRON.get_center().x,TOP-.0925,APRON.get_center().y),
		Color.WHITE,true,self)
	pavement.mesh = _pavement_mesh()
	pavement.material_override = world.road_finish
	for x in [-92.75,-56.25]:
		var path_start := APRON.position.y if x < -80 else SITE.position.y
		var path_depth := SITE.end.y - path_start
		var path: MeshInstance3D = world._make_driving_surface("Fleet parking footpath",
			Vector3(1.5,.265,path_depth),Vector3(x,-.0675,path_start+path_depth*.5),Color.WHITE,true,self)
		path.material_override = footpath_finish
		var guard: MeshInstance3D = world._make_roadside_solid("Fleet parking kerb",Vector3(.16,.16,SITE.size.y),
			Vector3(x+.67 if x < -80 else x-.67,.025,SITE.get_center().y),Color("#aaa79e"),true,self)
		guard.hide()
	# Join the avenue pavement to the eastern footpath across the end of the block.
	var corner: MeshInstance3D = world._make_driving_surface("Fleet parking footpath connection",
		Vector3(2.8,.265,2.8),Vector3(SITE.end.x - 1.4,-.0675,SITE.position.y + 1.4),Color.WHITE,true,self)
	corner.material_override = footpath_finish
	_build_kerb_stones(world)
	# Eight generous ten-metre stalls, separated by 2.5 m pedestrian gaps.
	for bank in [-86.0,-63.5]:
		for row in ROWS:
			var front := maxf(row - 3.0, APRON.position.y + .06)
			var rear: float = row + 3.0
			for z in [front, rear]:
				stripe(world,Vector3(10,.012,.12),Vector3(bank,TOP+.009,z))
			stripe(world,Vector3(.12,.012,rear-front+.12),
				Vector3(bank-5 if bank < -80 else bank+5,TOP+.009,(front+rear)*.5))
			var number := ROWS.find(row)+1+(0 if bank < -80 else 4)
			var label: Label3D = world._station_sign(str(number),
				Vector3(bank+4 if bank < -80 else bank-4,TOP+.021,row),.015,Color.WHITE,0,self)
			label.rotation = Vector3(-PI*.5,0,0)
			label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The rear cross-aisle gives larger vehicles room to turn around.
	for z in [44.0,49.0,54.0,59.0,64.0,69.0,74.0,79.0]:
		stripe(world,Vector3(.12,.012,2.4),Vector3(AISLE.get_center().x,TOP+.009,z))
	stripe(world,Vector3(SITE.size.x,.012,.12),Vector3(SITE.get_center().x,TOP+.009,SITE.end.y-.5))
	var sign: Node3D = world._signpost(PARKING_SIGN,PI,0.0,2.45)
	sign.name = "Fleet entrance post"
	# The plate faces local -Z. Keep both bands on the breakaway mast.
	var plate := preload("res://environment/fleet_sign.glb").instantiate() as Node3D
	var mast: MeshInstance3D = sign.get_node("Signpost")
	plate.position.y = mast.position.y + mast.get_aabb().end.y - .725
	plate.rotation.y = PI
	sign.add_child(plate)

func stripe(world: Node3D, size: Vector3, at: Vector3) -> void:
	var paint: MeshInstance3D = world._make_box("Fleet parking line",size,at,Color.WHITE,false,self)
	paint.material_override = world.marking_finish
	paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func build_drains(world: Node3D) -> void:
	for at in DRAINS:
		var water: MeshInstance3D = world.work_vehicle_yard._make_vacuum_drain(self,Vector3(at.x,TOP,at.y))
		# These drains are clear; standing water belongs to the vacuum-truck jobs.
		water.queue_free()

func _pavement_mesh() -> ArrayMesh:
	# Keep the driving surface continuous, but leave real openings beneath the grates.
	var strips: Array[Rect2] = [APRON]
	for at in DRAINS:
		var opening := Rect2(at-Vector2(.289,.204),Vector2(.578,.408))
		var next: Array[Rect2] = []
		for strip in strips:
			if not strip.intersects(opening):
				next.append(strip)
				continue
			var cut := strip.intersection(opening)
			for piece in [
				Rect2(strip.position,Vector2(cut.position.x-strip.position.x,strip.size.y)),
				Rect2(Vector2(cut.end.x,strip.position.y),Vector2(strip.end.x-cut.end.x,strip.size.y)),
				Rect2(Vector2(cut.position.x,strip.position.y),Vector2(cut.size.x,cut.position.y-strip.position.y)),
				Rect2(Vector2(cut.position.x,cut.end.y),Vector2(cut.size.x,strip.end.y-cut.end.y)),
			]:
				if piece.has_area():next.append(piece)
		strips=next
	var surface := SurfaceTool.new()
	for strip in strips:
		var box := BoxMesh.new()
		box.size=Vector3(strip.size.x,.185,strip.size.y)
		var middle := strip.get_center()-APRON.get_center()
		surface.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(middle.x,0,middle.y)))
	return surface.commit()

func _build_kerb_stones(world: Node3D) -> void:
	var stones := MultiMeshInstance3D.new()
	stones.name = "Fleet parking jointed kerbstones"
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.mesh = _kerb_mesh()
	copies.instance_count = 88
	for bank in 2:
		var x := -92.08 if bank == 0 else -56.92
		for stone in 44:
			copies.set_instance_transform(bank*44+stone,Transform3D(Basis.IDENTITY,
				Vector3(x,.025,SITE.position.y+stone+.5)))
	stones.multimesh = copies
	stones.material_override = world._material(Color("#aaa79e"),.9,false,"mineral")
	add_child(stones)

func _kerb_mesh() -> ArrayMesh:
	# One-metre modules with an 8 mm joint and a 20 mm bevel on both top edges.
	var section := PackedVector2Array([Vector2(-.08,-.08),Vector2(.08,-.08),
		Vector2(.08,.06),Vector2(.06,.08),Vector2(-.06,.08),Vector2(-.08,.06)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for edge in section.size():
		var a := section[edge]
		var b := section[(edge+1)%section.size()]
		var normal := Vector3(b.y-a.y,a.x-b.x,0).normalized()
		var corners := [Vector3(a.x,a.y,-.496),Vector3(b.x,b.y,-.496),
			Vector3(b.x,b.y,.496),Vector3(a.x,a.y,.496)]
		_kerb_triangle(surface,corners[0],corners[1],corners[2],normal)
		_kerb_triangle(surface,corners[0],corners[2],corners[3],normal)
	for side in [-1,1]:
		for i in range(1,section.size()-1):
			_kerb_triangle(surface,Vector3(section[0].x,section[0].y,side*.496),
				Vector3(section[i].x,section[i].y,side*.496),
				Vector3(section[i+1].x,section[i+1].y,side*.496),Vector3(0,0,side))
	return surface.commit()

func _kerb_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
	var vertices := [a,b,c] if (b-a).cross(c-a).dot(normal)<0 else [a,c,b]
	for vertex: Vector3 in vertices:
		surface.set_normal(normal)
		surface.set_uv(Vector2(vertex.x,vertex.z))
		surface.add_vertex(vertex)

func build_gardens(world: Node3D) -> void:
	var path: MeshInstance3D = world._make_driving_surface("Fleet parking rear footpath",
		Vector3(REAR_WALK.size.x,.265,REAR_WALK.size.y),
		Vector3(REAR_WALK.get_center().x,-.0675,REAR_WALK.get_center().y),Color.WHITE,true,self)
	path.material_override = footpath_finish
	var soil: ShaderMaterial = world._noise_material(Color("#352c22"),Color("#61513a"),18,.15)
	world.ground_finishes.append(soil)
	var edging: Material = world._material(Color("#96958b"),.94,false,"mineral")
	for x in GARDEN_CENTRES:
		var bed := Node3D.new()
		bed.name = "Fleet parking tree bed " + str(x)
		add_child(bed)
		bed.position=Vector3(x,0,87.1)
		for z in [-1.43,1.43]:
			world._make_roadside_solid("Garden edge",Vector3(8,.3,.14),
				Vector3(0,-.05,z),Color.WHITE,true,bed).material_override=edging
		for side in [-1,1]:
			world._make_roadside_solid("Garden edge",Vector3(.14,.3,2.72),
				Vector3(side*3.93,-.05,0),Color.WHITE,true,bed).material_override=edging
		world._make_box("Planting soil",Vector3(7.72,.14,2.72),Vector3(0,-.13,0),Color.WHITE,false,bed).material_override=soil
		world._make_tree(Vector3(x,0,87.1),.62,world.TREE_SCENES[0],-.06)
