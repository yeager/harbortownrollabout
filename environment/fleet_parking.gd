extends Node3D
## Wide, two-bank parking beside the western equipment yard.

const SITE := Rect2(-92,39.8,35,44)
const AISLE := Rect2(-81,39.8,11,44)
const DRAINS := [Vector2(-91.4,57),Vector2(-57.6,57),Vector2(-91.4,77.5),Vector2(-57.6,77.5)]
const TOP := -.015
const ROWS := [44.5,53.0,61.5,70.0]
const STATIC_FOOD := Vector3(-86,TOP,53)
const KEBAB := Vector3(-63.5,TOP,61.5)
const ICE_SIGN := Vector3(-92.65,0,44.5)
const LAMP_SITES := [Vector3(-92.5,0,57),Vector3(-56.5,0,57),Vector3(-92.5,0,77.5),Vector3(-56.5,0,77.5)]
const BAYS := {
	"ice_cream_van": Vector2(-86,44.5),
	"tipper": Vector2(-86,61.5),
	"refuse_truck": Vector2(-86,70),
	"food_truck_road": Vector2(-63.5,70),
	"classic_moped": Vector2(-63.5,44.5),
	"shopping_trike": Vector2(-63.5,53),
}

static func yaw_for(key: String) -> float:
	return -PI*.5 if BAYS[key].x < AISLE.get_center().x else PI*.5

func build(world: Node3D) -> void:
	name = "Western fleet parking"
	var pavement: MeshInstance3D = world._make_driving_surface("Fleet parking asphalt",
		Vector3(SITE.size.x,.185,SITE.size.y),Vector3(SITE.get_center().x,TOP-.0925,SITE.get_center().y),
		Color.WHITE,true,self)
	pavement.mesh = _pavement_mesh()
	pavement.material_override = world.road_finish
	for x in [-92.75,-56.25]:
		var path: MeshInstance3D = world._make_driving_surface("Fleet parking footpath",
			Vector3(1.5,.265,SITE.size.y),Vector3(x,-.0675,SITE.get_center().y),Color.WHITE,true,self)
		path.material_override = world.sidewalk_finish
		world._make_roadside_solid("Fleet parking kerb",Vector3(.16,.16,SITE.size.y),
			Vector3(x+.67 if x < -80 else x-.67,.025,SITE.get_center().y),Color("#aaa79e"),true,self)
	# Eight generous ten-metre stalls, separated by 2.5 m pedestrian gaps.
	for bank in [-86.0,-63.5]:
		for row in ROWS:
			for edge in [-3.0,3.0]:
				stripe(world,Vector3(10,.012,.12),Vector3(bank,TOP+.009,row+edge))
			stripe(world,Vector3(.12,.012,6.12),Vector3(bank-5 if bank < -80 else bank+5,TOP+.009,row))
			var number := ROWS.find(row)+1+(0 if bank < -80 else 4)
			var label: Label3D = world._station_sign(str(number),
				Vector3(bank+4 if bank < -80 else bank-4,TOP+.021,row),.015,Color.WHITE,0,self)
			label.rotation = Vector3(-PI*.5,0,0)
			label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The rear cross-aisle gives larger vehicles room to turn around.
	for z in [44.0,49.0,54.0,59.0,64.0,69.0,74.0,79.0]:
		stripe(world,Vector3(.12,.012,2.4),Vector3(AISLE.get_center().x,TOP+.009,z))
	stripe(world,Vector3(SITE.size.x,.012,.12),Vector3(SITE.get_center().x,TOP+.009,SITE.end.y-.5))
	var sign: Node3D = world._signpost(Vector3(-69,TOP,40),PI,1.05)
	world._make_box("Fleet parking sign rim",Vector3(.65,.75,.05),Vector3(0,2.1,0),Color.WHITE,false,sign)
	world._make_box("Fleet parking sign blue",Vector3(.59,.69,.018),Vector3(0,2.1,.035),Color("#175499"),false,sign)
	world._station_sign("P",Vector3(0,2.1,.049),.012,Color.WHITE,0,sign)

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
	var strips: Array[Rect2] = [SITE]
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
		var middle := strip.get_center()-SITE.get_center()
		surface.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(middle.x,0,middle.y)))
	return surface.commit()
