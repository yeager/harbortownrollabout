extends Node3D
## Parked municipal and contractor equipment. Separate tool pivots are in local model space.

const WorkBeltLoop := preload("res://environment/work_belt_loop.gd")

const SITE := Vector3(-169, 0, 60)
const CONTAINER_ROLLER_CENTER := Vector3(0, 1.125, 3.83)
const CONTAINER_ROLLER_RADIUS := .13
const CONTAINER_RUNNER_BOTTOM := .045
const CONTAINER_BAY := Vector2(-208, 88)
const CONTAINER_ENTRY_X := -207.0
const CONTAINER_ENTRY_HALF_WIDTH := 4.0
const CONTAINER_APRON_START := 76.0
const CONTAINER_APRON := Rect2(-251.0, CONTAINER_APRON_START, 48.0, 25.0)
const CONTAINER_PICKUP := Vector3(-225, -.018, 88)
const CONTAINER_DROPOFF := Vector3(-243, -.018, 88)
const BUCKET_BAY := Vector2(SITE.x-26,SITE.z+5)
const LIFT_RAM_BASE := Vector3(0, .17, .34)
const LIFT_RAM_PIN := Vector3(0, -.30, 1.85)
const LIFT_BARREL_LENGTH := 1.24
const TIMBER_DELIVERY := Vector3(-338,.02,59)
const SAWMILL_DRIVEWAY_X := TIMBER_DELIVERY.x + 5.85
const SAWMILL_DRIVEWAY_WIDTH := 5.3
const SERVICE_ACCESS_X := SITE.x + 11.0
const SERVICE_ACCESS_HALF_WIDTH := 2.75
const AVENUE_EDGE_Z := 43.4
const WALK_BACK_Z := 46.2
const PUMP_BAY := Vector2(SITE.x-9, SITE.z+3)
const TIMBER_BAY := Vector2(SITE.x-15, SITE.z+3)
const BLOWER_BAY := Vector2(SITE.x-3, SITE.z+3)
const CROSSWALK_START := Vector3(-137,-.018,63)
const CROSSWALK_LENGTH := 3.0
const PARKING_STRIPE_START := Vector3(-125,-.018,59.4)
const PARKING_STRIPE_LENGTH := 4.8
const PARKING_STRIPE_SPACING := 2.6
const CENTERLINE_START := Vector3(-140,-.018,68)
const CENTERLINE_LENGTH := 7.0
const CENTERLINE_DASH_LENGTH := 1.0
const CENTERLINE_SPACING := 2.0
const CROSSWALK_BAR_Z := 4.0
const GENTLE_PAINT_TOLERANCE := .55
const YARD_HALF_DEPTH := 11.0
const BLOWER_LANE_START := 66.0
const BLOWER_LANE_END := 72.0
const VACUUM_BAY := Vector2(SITE.x+15, SITE.z+3)
const VACUUM_DRAIN := Vector3(15.79, 0, -.27)
const CITY_VACUUM_STOP := Vector3(-230,-.018,50)
const CITY_VACUUM_ACCESS_END := 46.5
const CITY_VACUUM_ACCESS := Vector3(CITY_VACUUM_STOP.x + 6, CITY_VACUUM_STOP.y - .06, (AVENUE_EDGE_Z + CITY_VACUUM_ACCESS_END) * .5)
const CITY_VACUUM_ACCESS_WIDTH := 5.5
const CITY_VACUUM_DRAIN := CITY_VACUUM_STOP + Vector3(-4.73,0,.79)
const VACUUM_FLOOD_LEVEL := .20
const MARKER_BAY := Vector2(SITE.x+9, SITE.z+3)
const MILL_BAY := Vector2(SITE.x-17, SITE.z-6)
const MILL_YAW := -PI*.5
const MILL_LANE_START := .5
const MILL_LANE_LENGTH := 8.0
const MILL_LANE_WIDTH := 2.0
const MILL_ROLLER_PASS := MILL_LANE_LENGTH + 1.0
const MILL_ROLLER_FINISH := MILL_ROLLER_PASS * 2.0 + 1.0
const MILL_EDGE_LINE_X := 3.0 - MILL_LANE_WIDTH*.5 + .13
const MILL_TRUCK_CLEARANCE_TRAVEL := 6.0
const STEEL := Color("#89969a")
const FRAME := Color("#292f36")
const TIRE := Color("#24272b")
const WHITE := Color("#e6ebe7")
const GLASS := Color("#315363")
const AMBER := Color("#f7a622")
const RED := Color("#b83c32")
const YELLOW := Color("#e7ad32")
var city: Node3D
var box_meshes: Dictionary[Vector3, BoxMesh] = {}
var cylinder_meshes: Dictionary[Vector2, CylinderMesh] = {}
var box_finishes: Dictionary[Color, StandardMaterial3D] = {}
var cylinder_finishes: Dictionary[Color, StandardMaterial3D] = {}
var mudguard_mesh: ArrayMesh
var milling_lane: Node3D
var milled_surface: MeshInstance3D
var resurfaced_strip: MeshInstance3D
var compacted_strip: MeshInstance3D
var painted_line: MeshInstance3D
var painting_guide: Node3D
var painted_length := 0.0
var crosswalk_length := 0.0
var centerline_length := 0.0
var centerline_dashes: Array[MeshInstance3D] = []
var centerline_guide: Node3D
var parking_progress: Array[float] = [0.0,0.0,0.0,0.0]
var parking_stripes: Array[MeshInstance3D] = []
var parking_guides: Array[Node3D] = []
var crosswalk_stripes: Array[MeshInstance3D] = []
var blower_snow: Array[MeshInstance3D] = []
var milled_length := 0.0
var resurfaced_length := 0.0
var mill_roller: Node3D
var mill_roller_parts: Array[Node]
var mill_roller_bounds: AABB
var mill_roller_obstacle: int
var mill_roller_travel := 0.0
var drain_iron_finish: ShaderMaterial
var drain_asphalt_patch: ShaderMaterial
var drain_bitumen_joint: ShaderMaterial
var vacuum_puddle: MeshInstance3D
var vacuum_water := 1.0
var city_vacuum_water := 0.0
var city_vacuum_puddle: MeshInstance3D
var mill_truck_clearance := 0.0
var mill_truck: Node3D
var mill_truck_wheels: Array[Node3D]
var mill_truck_load: MeshInstance3D
var mill_truck_bounds: AABB
var mill_truck_obstacle: int

func build(world: Node3D) -> void:
	city = world
	name = "Work vehicle yard"
	world.add_child(self)
	position = SITE
	_drain_pavement("Service yard",Vector3(40,.12,YARD_HALF_DEPTH*2),Vector3(0,-.078,0),VACUUM_DRAIN)
	world._make_driving_surface("Bucket truck bay", Vector3(12,.12,12),
		Vector3(BUCKET_BAY.x-SITE.x,-.078,BUCKET_BAY.y-SITE.z), Color.WHITE, false, self).material_override = world.road_finish
	var yard_front := SITE.z - YARD_HALF_DEPTH
	world._make_driving_surface("Service yard access",
		Vector3(SERVICE_ACCESS_HALF_WIDTH * 2, .12, yard_front - AVENUE_EDGE_Z),
		Vector3(SERVICE_ACCESS_X - SITE.x, -.078, (AVENUE_EDGE_Z + yard_front) * .5 - SITE.z),
		Color.WHITE, false, self).material_override = world.road_finish
	_mark_parking_bay(-15.0)
	for z in [4.85, 8.25]:
		_box(self, "Timber loading cradle", Vector3(.65,.39,.27),
			Vector3(-17.20,.177,z), STEEL)
	_mark_parking_bay(-9.0)
	_mark_parking_bay(-3.0)
	_build_blower_lane()
	_build_milling_lane()
	_mark_parking_bay(9.0)
	_mark_parking_bay(15.0)
	_build_milling_truck()
	_build_vacuum_drain()
	_build_sawmill()
	_build_crosswalk_lane()
	_build_centerline()
	_build_parking_marking()
	_build_container_yard()

func _build_crosswalk_lane() -> void:
	var start := CROSSWALK_START - SITE
	city._make_driving_surface("Road marking practice lane",Vector3(26,.12,13),
		Vector3(33,-.078,4.0),WHITE,false,self).material_override = city.road_finish
	for index in range(-2,3):
		var stripe := _box(self,"Crosswalk stripe",Vector3(1,.004,.37),
			start+Vector3(0,.004,index*.58),WHITE)
		stripe.material_override = city.marking_finish
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		crosswalk_stripes.append(stripe)
	for index in range(7):
		var dash := _box(self,"Crosswalk alignment dash",Vector3(.34,.004,.09),
			start+Vector3(2.2+index*.8,.005,0),Color("#54cbd8"))
		dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	restore_crosswalk(0.0)

func _build_parking_marking() -> void:
	for index in parking_progress.size():
		var start := PARKING_STRIPE_START - SITE + Vector3.BACK*index*PARKING_STRIPE_SPACING
		var stripe := _box(self,"Parking divider",Vector3(1,.004,.10),start+Vector3.UP*.004,WHITE)
		stripe.material_override = city.marking_finish
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stripe.hide()
		parking_stripes.append(stripe)
		var guide := _pivot(self,"Parking alignment guide", Vector3.ZERO)
		for dash_index in range(8):
			var dash := _box(guide,"Alignment dash",Vector3(.34,.004,.09),
				start+Vector3(.75-dash_index*.8,.005,0),Color("#54cbd8"))
			dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		guide.hide()
		parking_guides.append(guide)

func road_painting_fraction() -> float:
	if crosswalk_length < CROSSWALK_LENGTH:
		return crosswalk_length / CROSSWALK_LENGTH
	if centerline_length < CENTERLINE_LENGTH:
		return centerline_length / CENTERLINE_LENGTH
	var painted := 0.0
	for length in parking_progress:
		painted += length
	return painted / (PARKING_STRIPE_LENGTH * parking_progress.size())

func next_parking_stripe() -> int:
	for index in parking_progress.size():
		if parking_progress[index] < PARKING_STRIPE_LENGTH:
			return index
	return -1

func restore_parking_marking(saved: Variant) -> void:
	for index in parking_progress.size():
		var length: Variant = saved[index] if saved is Array and saved.size() == parking_progress.size() else 0.0
		_set_parking_stripe(index, clampf(length,0.0,PARKING_STRIPE_LENGTH) if length is float and is_finite(length) else 0.0)

func _set_parking_stripe(index: int, length: float) -> void:
	parking_progress[index] = length
	var stripe := parking_stripes[index]
	stripe.scale.x = maxf(length,.001)
	stripe.position.x = PARKING_STRIPE_START.x - SITE.x - length*.5
	stripe.visible = length > 0.0

func paint_parking_stripe(previous: Vector3, current: Vector3, forward: Vector3) -> bool:
	if forward.dot(Vector3.LEFT) < .99:
		return false
	var index := roundi((current.z-PARKING_STRIPE_START.z)/PARKING_STRIPE_SPACING)
	if index < 0 or index >= parking_progress.size() or parking_progress[index] >= PARKING_STRIPE_LENGTH:
		return false
	var z := PARKING_STRIPE_START.z + index*PARKING_STRIPE_SPACING
	var edge := PARKING_STRIPE_START.x - parking_progress[index]
	var tolerance := GENTLE_PAINT_TOLERANCE if city.gentle_driving else .20
	if absf(current.z-z) > tolerance or absf(previous.z-z) > tolerance or previous.x < edge-.001 or current.x >= edge:
		return false
	_set_parking_stripe(index,minf(PARKING_STRIPE_START.x-current.x,PARKING_STRIPE_LENGTH))
	return true

func _build_centerline() -> void:
	var start := CENTERLINE_START - SITE
	centerline_guide = _pivot(self,"Centerline alignment guide", Vector3.ZERO)
	for index in range(4):
		var dash := _box(self,"Painted centerline dash",Vector3(1,.004,.12),start,WHITE)
		dash.material_override = city.marking_finish
		dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		centerline_dashes.append(dash)
	for index in range(11):
		var guide_dash := _box(centerline_guide,"Alignment dash",Vector3(.34,.004,.09),
			start + Vector3(index*.8,.005,0),Color("#54cbd8"))
		guide_dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	centerline_guide.hide()
	restore_centerline(0.0)

func restore_centerline(length: float) -> void:
	centerline_length = clampf(length,0.0,CENTERLINE_LENGTH)
	for index in centerline_dashes.size():
		var dash := centerline_dashes[index]
		var start := index*CENTERLINE_SPACING
		var extent := clampf(centerline_length-start,0.0,CENTERLINE_DASH_LENGTH)
		dash.scale.x = maxf(extent,.001)
		dash.position.x = CENTERLINE_START.x-SITE.x+start+extent*.5
		dash.visible = extent > 0.0

func paint_centerline(previous: Vector3, current: Vector3, forward: Vector3) -> bool:
	if centerline_length >= CENTERLINE_LENGTH or forward.dot(Vector3.RIGHT) < .99:
		return false
	var edge := CENTERLINE_START.x + centerline_length
	var tolerance := GENTLE_PAINT_TOLERANCE if city.gentle_driving else .20
	if absf(current.z-CENTERLINE_START.z) > tolerance or absf(previous.z-CENTERLINE_START.z) > tolerance \
			or previous.x > edge + .001 or current.x <= edge:
		return false
	var next_length := clampf(current.x-CENTERLINE_START.x,0.0,CENTERLINE_LENGTH)
	var spraying := fposmod(next_length,CENTERLINE_SPACING) < CENTERLINE_DASH_LENGTH
	restore_centerline(next_length)
	return spraying

func restore_crosswalk(length: float) -> void:
	crosswalk_length = clampf(length,0.0,CROSSWALK_LENGTH)
	for stripe in crosswalk_stripes:
		stripe.scale.x = maxf(crosswalk_length,.001)
		stripe.position.x = CROSSWALK_START.x - SITE.x + crosswalk_length*.5
		stripe.visible = length > 0.0

func paint_crosswalk(previous: Vector3, current: Vector3, forward: Vector3) -> bool:
	if crosswalk_length >= CROSSWALK_LENGTH or forward.dot(Vector3.RIGHT) < .99:
		return false
	var edge := CROSSWALK_START.x + crosswalk_length
	var tolerance := GENTLE_PAINT_TOLERANCE if city.gentle_driving else .22
	if absf(current.z-CROSSWALK_START.z) > tolerance or absf(previous.z-CROSSWALK_START.z) > tolerance \
			or previous.x > edge + .001 or current.x <= edge:
		return false
	restore_crosswalk(current.x-CROSSWALK_START.x)
	return true

func fit_crosswalk_bar(truck: Node3D) -> Node3D:
	var bar := _pivot(truck,"Crosswalk spray bar",Vector3(0,.35,CROSSWALK_BAR_Z))
	_box(bar,"Manifold",Vector3(2.48,.08,.105),Vector3.ZERO,STEEL)
	for side in [-1,1]:
		_beam(bar,"Spray bar hanger",Vector3(side*.48,.50,-.17),
			Vector3(side*.52,0,0),.07,.08,FRAME)
	for index in range(-2,3):
		var nozzle := _box(bar,"Crosswalk spray head",Vector3(.10,.10,.11),
			Vector3(index*.58,-.06,0),STEEL)
		var spray := fit_paint_spray(nozzle)
		spray.scale = Vector3(3.77,1.4,1.0)
		spray.position.y = -.17
		spray.show()
	bar.hide()
	return bar

func _build_blower_lane() -> void:
	var lane_length := BLOWER_LANE_END - BLOWER_LANE_START
	var lane_end := BLOWER_LANE_END - SITE.z
	city._make_driving_surface("Snow clearing lane", Vector3(4.6,.12,lane_end-YARD_HALF_DEPTH),
		Vector3(-3,-.078,(lane_end+YARD_HALF_DEPTH)*.5), WHITE, false, self).material_override = city.road_finish
	for edge in [-1,1]:
		var line := _box(self,"Snow lane side stripe",Vector3(.09,.009,6.0),
			Vector3(-3+edge*1.35,-.011,9),YELLOW)
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for index in roundi(lane_length * 4.0):
		var z := BLOWER_LANE_START - SITE.z + (index + .5) * .25
		var snow := _box(self, "Snow clearing practice strip", Vector3(1.86,.04,.249),
			Vector3(-3,.008,z),Color("#e6f0f5"))
		snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		blower_snow.append(snow)

func clear_blower_snow(from: Vector3, to: Vector3) -> bool:
	var cleared := false
	for snow in blower_snow:
		if not snow.visible:
			continue
		var row := snow.global_position
		var closest := Geometry3D.get_closest_point_to_segment(row, from, to)
		if absf(closest.z - row.z) <= .16 and absf(closest.x - row.x) <= .65:
			snow.hide()
			cleared = true
	return cleared

func blower_lane_clear() -> bool:
	return blower_snow.all(func(snow: MeshInstance3D) -> bool: return not snow.visible)

func blower_snow_mask() -> int:
	var cleared := 0
	for i in blower_snow.size():
		if not blower_snow[i].visible:
			cleared |= 1 << i
	return cleared

func restore_blower_snow(mask: int, complete := false) -> void:
	for i in blower_snow.size():
		blower_snow[i].visible = not complete and (mask & (1 << i)) == 0

func blower_cleared_fraction() -> float:
	var remaining := 0
	for snow in blower_snow:
		remaining += int(snow.visible)
	return 1.0 - float(remaining) / maxf(1, blower_snow.size())

func reset_blower_lane(ground_work) -> void:
	if blower_snow_mask() != 0:
		ground_work.refill_snow(Rect2(BLOWER_BAY.x - 1.10, BLOWER_LANE_START, 2.20,
			BLOWER_LANE_END - BLOWER_LANE_START))
	restore_blower_snow(0)

func restore_blower_lane(ground_work) -> void:
	for snow in blower_snow:
		if not snow.visible:
			var row := Transform3D(Basis.IDENTITY, snow.global_position)
			ground_work.sweep(row, row, Vector3.LEFT*1.10, Vector3.RIGHT*1.10, false)

func _build_sawmill() -> void:
	var mill := _pivot(self, "Sawmill", TIMBER_DELIVERY - SITE)
	var apron_start := WALK_BACK_Z - TIMBER_DELIVERY.z
	var apron_end := 11.0
	city._make_driving_surface("Sawmill receiving apron", Vector3(17,.14,apron_end - apron_start),
		Vector3(0,-.108,(apron_start + apron_end) * .5), WHITE, false, mill).material_override = city.road_finish
	city._make_driving_surface("Sawmill driveway", Vector3(SAWMILL_DRIVEWAY_WIDTH,.14,WALK_BACK_Z - AVENUE_EDGE_Z),
		Vector3(SAWMILL_DRIVEWAY_X - TIMBER_DELIVERY.x,-.108,(AVENUE_EDGE_Z + WALK_BACK_Z) * .5 - TIMBER_DELIVERY.z),
		WHITE, false, mill).material_override = city.road_finish
	city._make_roadside_solid("Sawmill hall", Vector3(15,4.7,14),
		Vector3(13,2.26,1), Color("#934b3e"), false, mill)
	_box(mill, "Roof cap", Vector3(15.6,.24,14.7), Vector3(13,4.72,1), FRAME)
	for x in [9,17]:
		_box(mill, "Mill door", Vector3(3.2,3.0,.10), Vector3(x,1.52,-6.06), FRAME)
	var sign := Label3D.new()
	sign.text = city.tr("Sawmill")
	sign.font_size = 56
	sign.pixel_size = .012
	sign.position = Vector3(13,3.83,-6.08)
	sign.rotation.y = PI
	mill.add_child(sign)
	for side in [-1,1]:
		for z in [-5,-3,-1,1,3,5]:
			_box(mill, "Receiving bay stripe", Vector3(.10,.012,1.2),
				Vector3(side*2.15,-.035,z), YELLOW).material_override = city.marking_finish
	for index in range(2):
		_box(mill, "Log pile sleeper %d" % index, Vector3(2.36,.07,.22),
			Vector3(3.75,-.005,-.75 + index * 3.5), Color("#84654b"))
	var pile_bounds := AABB()
	for layer in range(3):
		for log in range(4-layer):
			var stock := _cylinder(mill, "Mill log pile", .29, 5.2,
				Vector3(3.75 + (log-(3.0-layer)*.5)*.57,.32+layer*.47,1), Color("#795237"), Vector3.BACK)
			stock.material_override = preload("res://environment/bark.tres")
			var bounds := stock.global_transform * stock.get_aabb()
			pile_bounds = bounds if not pile_bounds.has_volume() else pile_bounds.merge(bounds)
	city.roadside_solids.append(pile_bounds.grow(.05).expand(
		Vector3(pile_bounds.position.x, TIMBER_DELIVERY.y - .2, pile_bounds.position.z)))

func _build_vacuum_drain() -> void:
	var stop_line := _box(self, "Vacuum truck stop line", Vector3(2.9,.005,.12),
		Vector3(15,-.013,-9.6), YELLOW)
	stop_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vacuum_puddle = _make_vacuum_drain(self,VACUUM_DRAIN + Vector3.DOWN*.018)
	set_vacuum_water(1.0)
	var stop := CITY_VACUUM_STOP - SITE
	_drain_pavement("Junction service lay-by",Vector3(19,.12,7),
		stop+Vector3.DOWN*.06,CITY_VACUUM_DRAIN-SITE)
	city._make_driving_surface("Junction service access",Vector3(CITY_VACUUM_ACCESS_WIDTH,.12,CITY_VACUUM_ACCESS_END - AVENUE_EDGE_Z),
		CITY_VACUUM_ACCESS-SITE,WHITE,false,self).material_override = city.road_finish
	var city_line := _box(self,"Junction vacuum stop line",Vector3(.095,.006,2.9),
		stop+Vector3(4.6,.005,0),YELLOW)
	city_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	city_vacuum_puddle = _make_vacuum_drain(self,CITY_VACUUM_DRAIN-SITE)
	set_vacuum_water(0.0,true)

func _drain_pavement(title: String, size: Vector3, centre: Vector3, drain_at: Vector3) -> void:
	# Register the full pavement so vehicles ride across the sturdy grate.
	var pavement: MeshInstance3D = city._make_driving_surface(title,size,centre,WHITE,false,self)
	var outer := Rect2(-Vector2(size.x,size.z)*.5,Vector2(size.x,size.z))
	var opening := Rect2(Vector2(drain_at.x-centre.x,drain_at.z-centre.z)-Vector2(.289,.204),
		Vector2(.578,.408))
	var strips := [
		Rect2(outer.position,Vector2(opening.position.x-outer.position.x,outer.size.y)),
		Rect2(Vector2(opening.end.x,outer.position.y),Vector2(outer.end.x-opening.end.x,outer.size.y)),
		Rect2(Vector2(opening.position.x,outer.position.y),Vector2(opening.size.x,opening.position.y-outer.position.y)),
		Rect2(Vector2(opening.position.x,opening.end.y),Vector2(opening.size.x,outer.end.y-opening.end.y)),
	]
	var surface := SurfaceTool.new()
	for strip: Rect2 in strips:
		var section := BoxMesh.new()
		section.size = Vector3(strip.size.x,size.y,strip.size.y)
		var middle := strip.get_center()
		surface.append_from(section,0,Transform3D(Basis.IDENTITY,Vector3(middle.x,0,middle.y)))
	pavement.mesh = surface.commit()
	pavement.material_override = city.road_finish

func _make_vacuum_drain(parent: Node3D, at: Vector3) -> MeshInstance3D:
	var drain := _pivot(parent, "Storm drain", at)
	var worn_iron := Color("#535759")
	if drain_iron_finish == null:
		drain_iron_finish = ShaderMaterial.new()
		drain_iron_finish.shader = preload("res://environment/drain_cast_iron.gdshader")
	if drain_asphalt_patch == null:
		drain_asphalt_patch = city._noise_material(Color("#171819"), Color("#343738"), 12.0, .13)
		drain_bitumen_joint = city._noise_material(Color("#101110"), Color("#1b1c1c"), 23.0, .10)
		city.ground_finishes.append_array([drain_asphalt_patch, drain_bitumen_joint])
	var throat := MeshInstance3D.new()
	throat.name = "Recessed storm drain throat"
	throat.mesh = _drain_profile_mesh([
		Vector3(.289,.204,.002), Vector3(.289,.204,-.016),
		Vector3(.276,.191,-.020), Vector3(.276,.191,-.031),
		Vector3(.263,.178,-.059), Vector3(.263,.178,-.145),
	], .022)
	throat.material_override = city._material(Color("#514d44"),.92,false,"mineral")
	drain.add_child(throat)
	_box(drain,"Drain sump floor",Vector3(.53,.012,.36),
		Vector3(0,-.148,0),Color("#252723"))
	# A narrow asphalt repair tapers from the casting back into the road.
	var collar := MeshInstance3D.new()
	collar.name = "Tapered asphalt surround"
	collar.mesh = _drain_profile_mesh([
		Vector3(.374,.289,-.004), Vector3(.356,.271,.0025),
		Vector3(.322,.237,.0035),
	], .022)
	collar.material_override = drain_asphalt_patch
	collar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drain.add_child(collar)
	var joint := MeshInstance3D.new()
	joint.name = "Bitumen frame joint"
	joint.mesh = _drain_profile_mesh([
		Vector3(.340,.255,.0028),
		Vector3(.338,.253,.0044),
		Vector3(.332,.247,.0053),
		Vector3(.321,.236,.0056),
	], .022)
	joint.material_override = drain_bitumen_joint
	joint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drain.add_child(joint)
	var rim := MeshInstance3D.new()
	rim.name = "Cast drain frame"
	rim.mesh = _drain_profile_mesh([
		Vector3(.325,.240,.001),
		Vector3(.320,.235,.011),
		Vector3(.314,.229,.015),
		Vector3(.294,.209,.015),
		Vector3(.289,.204,.010),
		Vector3(.289,.204,.002),
	], .022)
	rim.material_override = drain_iron_finish
	drain.add_child(rim)
	for side in [-1, 1]:
		var z: float = side*.139
		var leaf := _box(drain, "Grate hinge leaf", Vector3(.045,.009,.025),
			Vector3(-.272,.006,z), worn_iron)
		leaf.material_override = drain_iron_finish
		_cylinder(drain, "Captive hinge pin", .0048,.064,
			Vector3(-.288,.010,z), worn_iron, Vector3.BACK)
		for station in [-1,0,1]:
			var sleeve := _cylinder(drain, "Cast hinge knuckle", .0085,
				.023 if station == 0 else .015,
				Vector3(-.288,.010,z + station*.022), worn_iron, Vector3.BACK)
			sleeve.material_override = drain_iron_finish
	var bar_mesh := _drain_bar_mesh()
	var grip_mesh := CylinderMesh.new()
	grip_mesh.bottom_radius = .012
	grip_mesh.top_radius = .0085
	grip_mesh.height = .006
	grip_mesh.radial_segments = 8
	grip_mesh.rings = 0
	grip_mesh.material = drain_iron_finish
	for bar in range(8):
		var x := (bar-3.5)*.068
		var rib := MeshInstance3D.new()
		rib.name = "Cast grate bar"
		rib.mesh = bar_mesh
		rib.material_override = drain_iron_finish
		rib.position.x = x
		drain.add_child(rib)
		for row in [-1,0,1]:
			var grip := MeshInstance3D.new()
			grip.name = "Raised grip"
			grip.mesh = grip_mesh
			grip.scale.z = 1.65
			grip.position = Vector3(x, .0165, row*.106 + (.017 if bar % 2 == 0 else -.017))
			drain.add_child(grip, true)
	# Lifting keys fit through two eyelets cast between the bars opposite the hinge.
	var key_mesh := _drain_profile_mesh([
		Vector3(.031,.023,.008),Vector3(.028,.021,.015),
		Vector3(.017,.010,.015),Vector3(.013,.0065,.011),
		Vector3(.013,.0065,.004),
	])
	for side in [-1,1]:
		var eyelet := MeshInstance3D.new()
		eyelet.name = "Grate lifting eyelet"
		eyelet.mesh = key_mesh
		eyelet.material_override = drain_iron_finish
		eyelet.position = Vector3(.204,0,side*.157)
		drain.add_child(eyelet)
	var brace := _box(drain, "Grate centre brace", Vector3(.57,.008,.024),
		Vector3(0,.007,0), FRAME)
	brace.material_override = drain_iron_finish
	var puddle := _cylinder(parent, "Water over storm drain", 1.0,.004,
		at+Vector3.UP*.020,Color("#446477"))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(.27,.44,.53,.74)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = .14
	puddle.material_override = water
	puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return puddle

func _drain_bar_mesh() -> ArrayMesh:
	var section := PackedVector2Array([
		Vector2(-.016,0), Vector2(.016,0), Vector2(.016,.011),
		Vector2(.013,.014), Vector2(-.013,.014), Vector2(-.016,.011),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for point in section:
		front.append(Vector3(point.x,point.y,-.211))
		back.append(Vector3(point.x,point.y,.211))
	for edge in section.size():
		var next := (edge+1)%section.size()
		for vertex in [front[edge], back[next], front[next], front[edge], back[edge], back[next]]:
			surface.add_vertex(vertex)
	for index in range(1,section.size()-1):
		for vertex in [front[0], front[index], front[index+1], back[0], back[index+1], back[index]]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()

func _drain_profile_mesh(profiles: Array[Vector3], corner_radius := 0.0) -> ArrayMesh:
	# Sections store half-width, half-depth and height above the pavement.
	var corners: Array[Vector2] = [Vector2(-1,-1), Vector2(1,-1), Vector2(1,1), Vector2(-1,1)]
	var contours: Array[PackedVector3Array] = []
	for profile in profiles:
		var contour := PackedVector3Array()
		for corner in corners.size():
			var corner_sign := corners[corner]
			if is_zero_approx(corner_radius):
				contour.append(Vector3(corner_sign.x*profile.x,profile.z,corner_sign.y*profile.y))
				continue
			var radius := maxf(.012, corner_radius + (profile.x-.289)*.50)
			var centre := corner_sign * (Vector2(profile.x,profile.y) - Vector2.ONE*radius)
			for segment in 5:
				var angle := PI + (corner + segment*.25)*PI*.5
				contour.append(Vector3(centre.x+cos(angle)*radius,profile.z,
					centre.y+sin(angle)*radius))
		contours.append(contour)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for ring in contours.size()-1:
		var outer := contours[ring]
		var inner := contours[ring+1]
		for index in outer.size():
			var next := (index+1)%outer.size()
			for vertex in [outer[index],outer[next],inner[next],outer[index],inner[next],inner[index]]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()

func set_vacuum_water(level: float, junction := false) -> void:
	var water := clampf(level,0.0,1.0) if is_finite(level) else (0.0 if junction else 1.0)
	var puddle := city_vacuum_puddle if junction else vacuum_puddle
	if junction:
		city_vacuum_water = water
	else:
		vacuum_water = water
	var radius := sqrt(maxf(water,.001))
	puddle.scale = Vector3(1.42*radius,1.0,1.18*radius) if junction else Vector3(1.12*radius,1.0,1.48*radius)
	puddle.visible = water > .001

func advance_vacuum_flood(delta: float, rain: float) -> bool:
	if rain <= .65:
		return false
	var rise := delta * smoothstep(.65, 1.0, rain)
	var yard_flooded := vacuum_drain_flooded()
	var city_flooded := vacuum_drain_flooded(true)
	if vacuum_water < 1.0:
		set_vacuum_water(vacuum_water + rise*.024)
	if city_vacuum_water < 1.0:
		set_vacuum_water(city_vacuum_water + rise*.009,true)
	return yard_flooded != vacuum_drain_flooded() or city_flooded != vacuum_drain_flooded(true)

func vacuum_drain_flooded(junction := false) -> bool:
	return (city_vacuum_water if junction else vacuum_water) >= VACUUM_FLOOD_LEVEL

func _build_milling_truck() -> void:
	mill_truck = _pivot(milling_lane, "Milling support truck", Vector3(3,0,MILL_LANE_START - 7.60))
	var model: Node3D = preload("res://vehicles/tipper.glb").instantiate()
	mill_truck.add_child(model)
	model.rotation.y = PI
	mill_truck_wheels = city._rig_wheels(model)
	mill_truck_bounds = city._model_bounds(mill_truck, mill_truck)
	mill_truck_bounds = mill_truck_bounds.expand(mill_truck_bounds.position - Vector3.UP)
	mill_truck_obstacle = city.roadside_solids.size()
	city.roadside_solids.append(AABB())
	var bed := model.find_child("TipBed", true, false) as Node3D
	var aggregate: ShaderMaterial = city._noise_material(Color("#25272a"), Color("#505056"), 28.0, .48)
	mill_truck_load = city.excavation_sand.mound(bed, aggregate)
	mill_truck_load.position = Vector3(0,.27,2.55)
	_fit_milling_truck_driver(model)
	_update_milling_truck(0.0)

func _fit_milling_truck_driver(model: Node3D) -> void:
	for pane in ["Wide windscreen", "Door window*"]:
		city._fit_occupant_glazing(model, pane, "Grey blue laminated cab glazing")
	var head: Vector3 = Basis(Vector3.UP, PI) * city.PLAYER_DRIVER_HEADS[city.TIPPER]
	var driver: Node3D = city._add_seated_occupant(model, "Milling truck", head, true)
	_box(model, "Driver seat cushion", Vector3(.49,.12,.43),
		Vector3(head.x, driver.position.y + .64 * driver.scale.y - .06, head.z), TIRE)
	var wheel := _pivot(model, "Driver steering wheel", Vector3(head.x,head.y-.51,head.z+.35))
	wheel.rotation.x = -.55
	var rim := TorusMesh.new()
	rim.inner_radius = .144
	rim.outer_radius = .176
	var ring := MeshInstance3D.new()
	ring.mesh = rim
	ring.material_override = city._material(TIRE)
	wheel.add_child(ring)
	_box(wheel, "Steering wheel spoke", Vector3(.29,.023,.042), Vector3.ZERO, FRAME)
	_shaft(model, "Steering column", wheel.position, wheel.position + Vector3(0,-.24,.18), .032, FRAME)
	city._add_gripping_hands(driver)
	for arm: Node3D in driver.get_meta("arms"):
		city._fit_driver_arm(arm, wheel.to_global(Vector3.LEFT * signf(arm.position.x) * .16))

func _update_milling_truck(travel: float) -> void:
	mill_truck.position.z -= travel
	var at := mill_truck.global_position
	mill_truck.position.y = city._surface_height(at.x, at.z)
	city.roadside_solids[mill_truck_obstacle] = mill_truck.global_transform * mill_truck_bounds
	city._roll_wheels(mill_truck_wheels, travel, -global_basis.z)
	mill_truck_load.visible = milled_length > 0.0
	var fill := pow(milled_length / MILL_LANE_LENGTH, 1.0/3.0)
	mill_truck_load.scale = Vector3(1.0,.48,2.20) * maxf(fill,.001)

func _build_milling_lane() -> void:
	milling_lane = _pivot(self, "Milling lane", Vector3(-14,0,-9))
	milling_lane.rotation.y = MILL_YAW
	var center := Vector3(3,-.015,MILL_LANE_START - MILL_LANE_LENGTH*.5)
	for side in [-1,1]:
		var line := _box(milling_lane, "Milling lane edge", Vector3(.075,.006,MILL_LANE_LENGTH),
			center + Vector3(side*1.35,.008,0), YELLOW)
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	milled_surface = _box(milling_lane, "Milled asphalt", Vector3(MILL_LANE_WIDTH,.006,1), center, FRAME)
	milled_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	milled_surface.material_override = city._noise_material(Color("#25272a"), Color("#414348"), 24.0, .44)
	city.ground_finishes.append(milled_surface.material_override)
	milled_surface.hide()
	resurfaced_strip = _box(milling_lane, "Fresh asphalt on milled strip",
		Vector3(MILL_LANE_WIDTH,.009,1), center + Vector3.UP*.009, FRAME)
	resurfaced_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	resurfaced_strip.material_override = city._noise_material(Color("#171a1c"), Color("#33373a"), 24.0, .20)
	city.ground_finishes.append(resurfaced_strip.material_override)
	resurfaced_strip.hide()
	compacted_strip = _box(milling_lane, "Compacted asphalt on milled strip",
		Vector3(MILL_LANE_WIDTH,.009,1), center + Vector3.UP*.012, FRAME)
	compacted_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	compacted_strip.material_override = city.paving.center.material_override
	compacted_strip.hide()
	painted_line = _box(milling_lane, "White edge marking", Vector3(.10,.003,1),
		Vector3(MILL_EDGE_LINE_X,.006,center.z), WHITE)
	painted_line.material_override = city.marking_finish
	painted_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	painted_line.hide()
	painting_guide = _pivot(milling_lane, "Marking truck alignment guide", Vector3.ZERO)
	var guide_finish: StandardMaterial3D = city._material(Color("#54cbd8"), .9, true)
	for dash in range(10):
		var guide_dash := _box(painting_guide, "Alignment dash", Vector3(.15,.005,.45),
			Vector3(0,.006,.6-dash*.95), WHITE)
		guide_dash.material_override = guide_finish
		guide_dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	painting_guide.hide()

	mill_roller = preload("res://vehicles/road_roller.glb").instantiate()
	mill_roller.name = "Resurfacing roller"
	milling_lane.add_child(mill_roller)
	mill_roller.rotation.y = PI
	mill_roller_parts = mill_roller.find_children("RearWheel*", "Node3D", true, false)
	mill_roller_parts.push_front(mill_roller.find_child("FrontDrum", true, false))
	city.paving.fit_wide_drum(mill_roller)
	mill_roller_bounds = city._model_bounds(mill_roller, mill_roller)
	city._fit_occupant_glazing(mill_roller, "* glazing*", "Glass reflection")
	city.paving.fit_roller_driver(mill_roller, "Road roller steering hub", .174)
	mill_roller_obstacle = city.roadside_solids.size()
	city.roadside_solids.append(AABB())
	restore_mill_roller(0.0)

func _mill_roller_pose(travel: float) -> Transform3D:
	# The front drum reaches the strip after one metre of approach.
	var drum_reach := absf((mill_roller_parts[0] as Node3D).position.z)
	var position_along_lane := travel if travel <= MILL_ROLLER_PASS else 2.0 * MILL_ROLLER_PASS - travel
	return Transform3D(mill_roller.basis, Vector3(3,-.018,MILL_LANE_START + drum_reach + 1.0 - position_along_lane))

func advance_mill_roller(delta: float) -> void:
	if resurfaced_length < MILL_LANE_LENGTH or mill_roller_travel >= MILL_ROLLER_FINISH:
		return
	var end := MILL_ROLLER_PASS if mill_roller_travel < MILL_ROLLER_PASS else MILL_ROLLER_FINISH
	var travel := minf(mill_roller_travel + delta * 1.55, end)
	var candidate := milling_lane.global_transform * _mill_roller_pose(travel) * mill_roller_bounds
	candidate = candidate.grow(.12)
	if city.ambulance.visible and candidate.intersects(city.ambulance.global_transform *
			AABB(Vector3(-city.player_half_size.x,-.4,-city.front_reach),
			Vector3(2.0*city.player_half_size.x,3.8,city.front_reach + city.rear_reach))):
		return
	if city.walker.visible and candidate.has_point(city.walker.global_position + Vector3.UP * .5):
		return
	for obstacle: AABB in city._visible_parked_bounds():
		if candidate.intersects(obstacle):
			return
	restore_mill_roller(travel)

func restore_mill_roller(distance: float) -> void:
	var travel := clampf(distance, 0.0, MILL_ROLLER_FINISH) if is_finite(distance) else 0.0
	if resurfaced_length < MILL_LANE_LENGTH:
		travel = 0.0
	var previous := mill_roller.transform
	mill_roller.transform = _mill_roller_pose(travel)
	if is_zero_approx(mill_roller_travel):
		previous = _mill_roller_pose(0.0)
	for axle: Node3D in mill_roller_parts:
		city.paving._roll_axle(axle, previous, mill_roller.transform, .72 if axle == mill_roller_parts[0] else .68)
	mill_roller_travel = travel
	mill_roller.visible = travel > 0.0
	city.roadside_solids[mill_roller_obstacle] = mill_roller.global_transform * mill_roller_bounds if mill_roller.visible else AABB(Vector3.DOWN * 100.0, Vector3.ZERO)
	var compacted := clampf(travel - 1.0, 0.0, MILL_LANE_LENGTH)
	compacted_strip.scale.z = maxf(compacted, .001)
	compacted_strip.position.z = MILL_LANE_START - compacted*.5
	compacted_strip.visible = compacted > 0.0

func paint_lane(previous: Vector3, current: Vector3, forward: Vector3) -> bool:
	if mill_roller_travel < MILL_ROLLER_FINISH or painted_length >= MILL_LANE_LENGTH \
			or forward.dot(Vector3.RIGHT) < .98:
		return false
	var before := milling_lane.to_local(previous)
	var now := milling_lane.to_local(current)
	var edge := MILL_LANE_START - painted_length
	if absf(before.x - MILL_EDGE_LINE_X) > .20 or absf(now.x - MILL_EDGE_LINE_X) > .20 \
			or before.z < edge - .001 or now.z >= edge:
		return false
	restore_painting(MILL_LANE_START - now.z)
	return true

func update_painting_guide(active: bool, nozzle_offset: Vector3) -> void:
	for index in parking_guides.size():
		var guide := parking_guides[index]
		guide.visible = active and parking_progress[index] < PARKING_STRIPE_LENGTH
		if guide.visible:
			guide.position = Vector3(-nozzle_offset.z,0,nozzle_offset.x)
	centerline_guide.visible = active and centerline_length < CENTERLINE_LENGTH
	if centerline_guide.visible:
		centerline_guide.position = Vector3(nozzle_offset.z,0,-nozzle_offset.x)
	painting_guide.visible = active and mill_roller_travel >= MILL_ROLLER_FINISH \
		and painted_length < MILL_LANE_LENGTH
	if painting_guide.visible:
		painting_guide.position = Vector3(MILL_EDGE_LINE_X - nozzle_offset.x, 0,
			MILL_LANE_START - nozzle_offset.z)

func restore_painting(length: float) -> void:
	painted_length = clampf(length, 0.0, MILL_LANE_LENGTH) if is_finite(length) \
		and mill_roller_travel >= MILL_ROLLER_FINISH else 0.0
	painted_line.scale.z = maxf(painted_length,.001)
	painted_line.position.z = MILL_LANE_START - painted_length*.5
	painted_line.visible = painted_length > 0.0

func resurface_lane(previous: Vector3, current: Vector3, forward: Vector3, screed: float) -> void:
	if milled_length < MILL_LANE_LENGTH or mill_truck_clearance < MILL_TRUCK_CLEARANCE_TRAVEL \
			or resurfaced_length >= MILL_LANE_LENGTH or forward.dot(Vector3.RIGHT) < .98:
		return
	var before := milling_lane.to_local(previous - forward * screed)
	var now := milling_lane.to_local(current - forward * screed)
	var edge := MILL_LANE_START - resurfaced_length
	if absf(before.x - 3.0) > .27 or absf(now.x - 3.0) > .27 or before.z < edge - .001 or now.z >= edge:
		return
	restore_resurfacing(MILL_LANE_START - now.z)

func restore_resurfacing(length: float) -> void:
	resurfaced_length = clampf(length, 0.0, milled_length) if is_finite(length) else 0.0
	resurfaced_strip.scale.z = maxf(resurfaced_length,.001)
	resurfaced_strip.position.z = MILL_LANE_START - resurfaced_length*.5
	resurfaced_strip.visible = resurfaced_length > 0.0

func mill_lane(previous: Vector3, current: Vector3, forward: Vector3) -> bool:
	if milled_length >= MILL_LANE_LENGTH or forward.dot(Vector3.RIGHT) < .98:
		return false
	var before := milling_lane.to_local(previous)
	var now := milling_lane.to_local(current)
	var edge := MILL_LANE_START - milled_length
	if absf(before.x - 3.0) > .27 or absf(now.x - 3.0) > .27 or before.z < edge - .001 or now.z >= edge:
		return false
	restore_milling(MILL_LANE_START - now.z)
	return true

func restore_milling(length: float) -> void:
	var next_length := clampf(length, 0.0, MILL_LANE_LENGTH) if is_finite(length) else 0.0
	var travel := next_length - milled_length
	milled_length = next_length
	_update_milling_truck(travel)
	milled_surface.scale.z = maxf(milled_length, .001)
	milled_surface.position.z = MILL_LANE_START - milled_length*.5
	milled_surface.visible = milled_length > 0.0

func restore_mill_truck_clearance(distance: float) -> void:
	var clearance := clampf(distance, 0.0, MILL_TRUCK_CLEARANCE_TRAVEL) if is_finite(distance) else 0.0
	if milled_length < MILL_LANE_LENGTH:
		clearance = 0.0
	var travel := clearance - mill_truck_clearance
	mill_truck_clearance = clearance
	if not is_zero_approx(travel):
		_update_milling_truck(travel)

func advance_mill_truck(delta: float) -> void:
	if milled_length < MILL_LANE_LENGTH or mill_truck_clearance >= MILL_TRUCK_CLEARANCE_TRAVEL:
		return
	restore_mill_truck_clearance(mill_truck_clearance + delta * 1.65)

func fit_milling_discharge(outlet: Node3D) -> Timer:
	var stones := SphereMesh.new()
	stones.radius = .032
	stones.height = .055
	stones.radial_segments = 5
	stones.rings = 2
	stones.material = city._material(Color("#414044"), .96)
	var flow := CPUParticles3D.new()
	flow.name = "Falling asphalt"
	flow.emitting = false
	flow.mesh = stones
	flow.amount = 140
	flow.lifetime = .44
	flow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flow.emission_box_extents = Vector3(.26,.018,.02)
	flow.direction = Vector3(0,-.8,-1)
	flow.spread = 12.0
	flow.initial_velocity_min = .7
	flow.initial_velocity_max = 1.3
	flow.gravity = Vector3.DOWN * 9.8
	flow.scale_amount_min = .5
	flow.scale_amount_max = 1.25
	flow.position = Vector3(0,.01,-.19)
	outlet.add_child(flow)
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = .09
	timer.timeout.connect(func(): flow.emitting = false)
	flow.add_child(timer)
	return timer

func _mark_parking_bay(x: float) -> void:
	for edge in [-2.4, 2.4]:
		_box(self, "Yard stall stripe", Vector3(.10,.012,12), Vector3(x+edge,-.009,3), WHITE).material_override = city.marking_finish

func _pivot(parent: Node3D, label: String, at: Vector3) -> Node3D:
	var part := Node3D.new()
	part.name = label
	part.position = at
	parent.add_child(part)
	return part

func _box(parent: Node3D, label: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	if not box_meshes.has(size):
		var mesh := BoxMesh.new()
		mesh.size = size
		box_meshes[size] = mesh
	if not box_finishes.has(tint):
		box_finishes[tint] = city._material(tint)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = box_meshes[size]
	part.material_override = box_finishes[tint]
	part.position = at
	parent.add_child(part)
	return part

func _cylinder(parent: Node3D, label: String, radius: float, length: float, at: Vector3,
		tint: Color, axis := Vector3.UP) -> MeshInstance3D:
	var dimensions := Vector2(radius, length)
	if not cylinder_meshes.has(dimensions):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = length
		mesh.radial_segments = 24
		cylinder_meshes[dimensions] = mesh
	if not cylinder_finishes.has(tint):
		cylinder_finishes[tint] = city._material(tint, .58)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = cylinder_meshes[dimensions]
	part.material_override = cylinder_finishes[tint]
	part.position = at
	part.quaternion = Quaternion(Vector3.UP, axis.normalized())
	parent.add_child(part)
	return part

func _shaft(parent: Node3D, label: String, start: Vector3, end: Vector3, radius: float, tint: Color) -> void:
	_cylinder(parent, label, radius, start.distance_to(end), (start + end)*.5, tint, end-start)

func _beam(parent: Node3D, label: String, start: Vector3, end: Vector3, width: float, depth: float, tint: Color) -> MeshInstance3D:
	var direction := end - start
	var part := _box(parent, label, Vector3(width, depth, direction.length()), (start + end)*.5, tint)
	part.basis = Basis.looking_at(direction, Vector3.BACK if absf(direction.normalized().y) > .99 else Vector3.UP)
	return part

func _wheel(parent: Node3D, at: Vector3, radius: float, side: float, container_style := false, dual := false) -> void:
	var axle := _pivot(parent, "Wheel axle", at)
	axle.rotate_y(PI)
	var wheel := _pivot(axle, "Wheel", Vector3.ZERO)
	wheel.set_meta("radius", radius)
	wheel.add_to_group("yard_wheels")
	if container_style:
		_fit_container_wheel(wheel, side, dual)
		return
	_cylinder(wheel, "Tire", radius, radius*.54, Vector3.ZERO, TIRE, Vector3.RIGHT)
	_cylinder(wheel, "Pressed rim", radius*.64, .045, Vector3(side*radius*.26,0,0), STEEL, Vector3.RIGHT)
	_cylinder(wheel, "Hub", radius*.26, .075, Vector3(side*radius*.32,0,0), FRAME, Vector3.RIGHT)
	for lug in range(6):
		var angle := TAU*lug/6.0
		_cylinder(wheel, "Lug nut", .026, .035, Vector3(side*radius*.35,cos(angle)*radius*.43,sin(angle)*radius*.43), WHITE, Vector3.RIGHT)

	for part: Node3D in wheel.get_children():
		part.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * part.transform

var container_tire_mesh: ArrayMesh
var container_rim_mesh: ArrayMesh

func _fit_container_wheel(wheel: Node3D, side: float, dual: bool) -> void:
	if not container_tire_mesh:
		container_tire_mesh = _container_wheel_profile(PackedVector2Array([
			Vector2(-.106, .285), Vector2(-.124, .382), Vector2(-.121, .445),
			Vector2(-.112, .469), Vector2(-.093, .488), Vector2(-.071, .499),
			Vector2(-.047, .500), Vector2(-.041, .491), Vector2(-.031, .491),
			Vector2(-.024, .500), Vector2(.024, .500), Vector2(.031, .491),
			Vector2(.041, .491), Vector2(.047, .500), Vector2(.071, .499),
			Vector2(.093, .488), Vector2(.112, .469), Vector2(.121, .445),
			Vector2(.124, .382), Vector2(.106, .285), Vector2(-.106, .285),
		]))
		container_rim_mesh = _container_wheel_profile(PackedVector2Array([
			Vector2(.071, .268), Vector2(.094, .286), Vector2(.095, .304),
			Vector2(.113, .303), Vector2(.116, .281), Vector2(.108, .259),
			Vector2(.060, .218), Vector2(.014, .175), Vector2(.014, .078),
		]))
	var outer := _pivot(wheel, "Outer wheel assembly", Vector3(-side * (.035 if dual else 0.0), 0, 0))
	var rim := MeshInstance3D.new()
	rim.name = "Dished ten-stud steel wheel"
	rim.mesh = container_rim_mesh
	rim.rotation.y = PI if side > 0 else 0.0
	rim.material_override = city._material(Color("#959fa4"), .48)
	outer.add_child(rim)
	var tire_offsets := [0.0, side * .265] if dual else [0.0]
	for offset: float in tire_offsets:
		var tire := MeshInstance3D.new()
		tire.name = "Rounded grooved tire" if offset == 0.0 else "Rounded grooved tire inner"
		tire.mesh = container_tire_mesh
		tire.position.x = offset
		tire.material_override = city._material(Color("#242629"), .93, false, "rubber")
		outer.add_child(tire)
	if dual:
		var inner_rim := MeshInstance3D.new()
		inner_rim.name = "Inner pressed steel wheel"
		inner_rim.mesh = container_rim_mesh
		inner_rim.position.x = side * .265
		inner_rim.rotation.y = 0.0 if side > 0 else PI
		inner_rim.material_override = rim.material_override
		outer.add_child(inner_rim)
		_cylinder(outer, "Dual wheel spacer", .087, .265, Vector3(side * .1325, 0, 0), FRAME, Vector3.RIGHT)
	_cylinder(outer, "Hub flange", .131, .043, Vector3(-side * .045, 0, 0), STEEL, Vector3.RIGHT)
	_cylinder(outer, "Drive axle cap" if dual else "Steering axle dust cap", .094 if dual else .067,
		.095 if dual else .058, Vector3(-side * (.089 if dual else .066), 0, 0), FRAME, Vector3.RIGHT)
	for index in 10:
		var angle := TAU * index / 10.0
		var radial := Vector3(0, cos(angle), sin(angle))
		_cylinder(outer, "Lug nut %s" % index, .0175, .033, radial * .111 + Vector3.LEFT * side * .079, STEEL, Vector3.RIGHT)
		var vent_normal := (Vector3.LEFT * side * .043 - radial * .046).normalized()
		_cylinder(outer, "Vent recess %s" % index, .019, .002,
			radial * .198 + Vector3.LEFT * side * .039 + vent_normal * .003, FRAME, vent_normal)


func _container_wheel_profile(profile: PackedVector2Array) -> ArrayMesh:
	const SEGMENTS := 48
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line in range(profile.size() - 1):
		var a := profile[line]
		var b := profile[line + 1]
		var direction := (b - a).normalized()
		for step in SEGMENTS:
			for corner in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1),
					Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var turn := float(step + corner.y) / SEGMENTS
				var angle := turn * TAU
				var radial := Vector3(0, cos(angle), sin(angle))
				var point := a if corner.x == 0 else b
				surface.set_normal(Vector3(-direction.y, 0, 0) + radial * direction.x)
				surface.set_uv(Vector2(turn, (point.x + .124) / .248))
				surface.add_vertex(Vector3(point.x, 0, 0) + radial * point.y)
	surface.index()
	return surface.commit()


func _cab(parent: Node3D, z: float, floor_height: float, width: float, depth: float, tint: Color, lower_edge := 0.0, clear_glass := false, has_interior := false) -> Node3D:
	var cab := _pivot(parent, "Glazed cab", Vector3(0,floor_height,z))
	if has_interior:
		_box(cab, "Cab floor", Vector3(width,.09,depth), Vector3(0,.045,0), FRAME)
		_box(cab, "Lower front cab panel", Vector3(width-.08,.49,.10), Vector3(0,.335,-depth*.5+.06), tint)
		for side in [-1,1]:
			_box(cab, "Lower door panel %s" % side, Vector3(.10,.53,depth), Vector3(side*(width*.5-.05),.315,0), tint)
	else:
		_box(cab, "Lower cab", Vector3(width,.58-lower_edge,depth), Vector3(0,(.58+lower_edge)*.5,0), tint)
	var front := -depth * .5
	var rake := .24
	var sill := .61
	var brow := 1.36
	var windshield := _box(cab, "Raked windshield", Vector3(width-.16,.77,.045),
		Vector3(0,(sill+brow)*.5,front+.10), GLASS)
	windshield.rotation.x = rake
	var glazing: StandardMaterial3D = city._material(GLASS, .23)
	if clear_glass:
		glazing.albedo_color = Color(.25,.43,.48,.33)
		glazing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	windshield.material_override = glazing
	_box(cab, "Rear cab shell", Vector3(width-.07,.82,.16), Vector3(0,1.00,depth*.5-.08), tint)
	_box(cab, "Roof cap", Vector3(width-.04,.17,depth-.14), Vector3(0,1.445,.075), tint)
	_box(cab, "Windshield brow seal", Vector3(width-.12,.063,.078), Vector3(0,brow,front+.184), FRAME)
	_box(cab, "Windshield lower seal", Vector3(width-.10,.087,.08), Vector3(0,sill,front+.015), FRAME)
	_box(cab, "Front fascia", Vector3(width-.04,.29,.15), Vector3(0,.177,front-.01), FRAME)
	_box(cab, "Lower skid lip", Vector3(width-.18,.06,.14), Vector3(0,.048,front-.012), STEEL)
	_box(cab, "Recessed grille", Vector3(width*.54,.30,.055), Vector3(0,.38,front-.062), FRAME)
	for slot in range(4):
		_box(cab, "Grille slat %s" % slot, Vector3(width*.48,.023,.02), Vector3(0,.27+slot*.068,front-.096), STEEL)
	for side in [-1,1]:
		var x: float = side*width*.5
		var window_x := x*.956
		var pane := PackedVector3Array([
			Vector3(window_x,sill,front+.021), Vector3(window_x,brow,front+.20),
			Vector3(window_x,brow,depth*.5-.14), Vector3(window_x,sill,depth*.5-.14),
		])
		if side > 0:
			pane.reverse()
		var pane_surface := SurfaceTool.new()
		pane_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		pane_surface.add_triangle_fan(pane)
		pane_surface.generate_normals()
		var door_glass := MeshInstance3D.new()
		door_glass.name = "Side door glass %s" % side
		door_glass.mesh = pane_surface.commit()
		door_glass.material_override = glazing
		cab.add_child(door_glass)
		_beam(cab, "Sloped A pillar %s" % side, Vector3(x*.95,sill,front+.012), Vector3(x*.95,brow,front+.195), .09,.09,tint)
		_box(cab, "B pillar %s" % side, Vector3(.085,.83,.09), Vector3(x*.95,.99,depth*.5-.13), tint)
		_box(cab, "Door belt seal", Vector3(.07,.08,depth-.10), Vector3(x*.95,sill,.02), FRAME)
		_box(cab, "Door handle %s" % side, Vector3(.035,.05,.19), Vector3(x,.46,.39), STEEL)
		_box(cab, "Mirror arm %s" % side, Vector3(.22,.045,.06), Vector3(x+side*.10,1.13,front+.22), FRAME)
		_box(cab, "Mirror housing %s" % side, Vector3(.12,.25,.08), Vector3(x+side*.22,1.10,front+.22), FRAME)
		_box(cab, "Headlamp bezel %s" % side, Vector3(.35,.25,.08), Vector3(x*.76,.24,front-.078), FRAME)
		_box(cab, "Headlamp lens %s" % x, Vector3(.255,.10,.04), Vector3(x*.76,.272,front-.131), WHITE)
		_box(cab, "Running light strip %s" % side, Vector3(.225,.028,.025), Vector3(x*.76,.196,front-.127), WHITE)
		_box(cab, "Corner indicator %s" % side, Vector3(.065,.065,.028), Vector3(x*.76+side*.15,.27,front-.12), AMBER)
		var lower := Vector3(x*.21,.65,front-.015)
		var upper := Vector3(x*.46,.95,front+.060)
		_beam(cab, "Wiper %s" % side, lower, upper, .029,.025,FRAME)
	return cab

func _warning_beacon(parent: Node3D, at: Vector3) -> void:
	var beacon := _pivot(parent, "Amber warning beacon %s" % at.x, at)
	_cylinder(beacon, "Fixed mounting foot", .107,.035,Vector3(0,.0175,0),FRAME)
	_cylinder(beacon, "Beacon base", .084,.034,Vector3(0,.052,0),FRAME)
	_cylinder(beacon, "Amber lens barrel", .080,.085,Vector3(0,.105,0),Color("#c77515"))
	for rib in range(3):
		_cylinder(beacon, "Lens prism band", .082,.012,Vector3(0,.076+rib*.024,0),AMBER)
	_cylinder(beacon, "Amber lens crown", .071,.024,Vector3(0,.154,0),Color("#dc8e27"))
	for side in [-1,1]:
		_cylinder(beacon, "Mount screw", .010,.010,Vector3(side*.093,.038,0),STEEL)

func _carrier(parent: Node3D, tint: Color, axles: Array[float], rear: float, has_interior := false, steering_axles := 1, lift_front := false, container_wheels := false) -> void:
	_cab(parent, -3.5, .82, 2.32, 2.03, tint, .24, has_interior, has_interior)
	for side in [-1,1]:
		_warning_beacon(parent, Vector3(side*.83,2.35,-3.22))
	_box(parent, "Cab mounting cradle", Vector3(1.38,.235,1.67), Vector3(0,.958,-3.45), FRAME)
	for side in [-1, 1]:
		_box(parent,"Chassis rail",Vector3(.17,.33,rear+4.4),Vector3(side*.53,.71,(rear-4.4)*.5),FRAME)
		if lift_front:
			_build_lift_entry_steps(parent, side)
		else:
			_box(parent,"Entry step",Vector3(.40,.11,.73),Vector3(side*.94,.65,-3.22),STEEL)
		if not container_wheels:
			_box(parent,"Tail lamp",Vector3(.25,.13,.06),Vector3(side*.91,.72,rear+.08),RED)
		for axle in axles:
			var wheel_center := Vector3(side*.97,.50,axle)
			if axles.find(axle) < steering_axles:
				var knuckle := _pivot(parent, "Front steering knuckle %s %s" % [side, axle], wheel_center)
				_wheel(knuckle, Vector3.ZERO, .50, side, container_wheels)
			else:
				_wheel(parent, wheel_center, .50, side, container_wheels, container_wheels)
			if lift_front and axle == axles[0]:
				_build_lift_wheel_arch(parent, wheel_center, side)
			else:
				var guard := _wheel_guard(parent, wheel_center)
				if container_wheels and axle != axles[0]:
					guard.position.x -= side * .11
					guard.scale.x = 1.65
		_box(parent, "Rear mud flap", Vector3(.35,.39,.032),
			Vector3(side*.97,.32,axles.back()+.56), TIRE)
	if not container_wheels:
		_box(parent,"Underrun bar",Vector3(2.24,.15,.13),Vector3(0,.51,rear+.08),STEEL)
	_build_truck_running_gear(parent, axles)

func _build_truck_running_gear(parent: Node3D, axles: Array[float]) -> void:
	var running_gear := _pivot(parent, "Axles and suspension", Vector3.ZERO)
	var previous_drive := Vector3(0,.63,-2.36)
	_box(running_gear, "Transmission housing", Vector3(.50,.36,.83), Vector3(0,.65,-2.66), FRAME)
	for index in axles.size():
		var z := axles[index]
		var axle := _pivot(running_gear, "Axle %d" % (index+1), Vector3(0,.50,z))
		_cylinder(axle, "Axle tube", .078,1.94,Vector3.ZERO,FRAME,Vector3.RIGHT)
		if index > 0:
			_cylinder(axle, "Differential housing", .176,.27,Vector3.ZERO,FRAME,Vector3.RIGHT)
			_cylinder(axle, "Differential cover", .142,.072,Vector3(0,0,.162),STEEL,Vector3.BACK)
			var input := Vector3(0,.50,z-.172)
			_shaft(running_gear, "Propeller shaft", previous_drive, input, .054,STEEL)
			_cylinder(running_gear, "Universal joint", .087,.135,input,FRAME,Vector3.RIGHT)
			previous_drive = Vector3(0,.50,z+.18)
		for side in [-1,1]:
			var x: float = side*.535
			_box(axle, "Spring saddle", Vector3(.22,.15,.25), Vector3(x,.107,0),FRAME)
			for leaf in range(3):
				var half_length := .38 - leaf*.052
				var center := Vector3(x,.164+leaf*.024,0)
				var rise := Vector3.UP*.075
				for end in [-1,1]:
					_beam(axle, "Leaf spring", center, center+rise+Vector3.BACK*(end*half_length),
						.138,.022,STEEL)
			for end in [-1,1]:
				_cylinder(axle, "Spring hanger pin", .047,.19,Vector3(x,.266,end*.394),FRAME,Vector3.RIGHT)
			_shaft(axle, "Damper", Vector3(x+side*.11,.03,.19),
				Vector3(x+side*.11,.338,-.06),.039,STEEL)

func _wheel_guard(parent: Node3D, hub: Vector3) -> MeshInstance3D:
	if not mudguard_mesh:
		mudguard_mesh = _make_mudguard_mesh()
	var guard := MeshInstance3D.new()
	guard.name = "Formed axle mudguard"
	guard.mesh = mudguard_mesh
	guard.position = hub
	parent.add_child(guard)
	return guard

func _make_mudguard_mesh() -> ArrayMesh:
	const SEGMENTS := 16
	const RADIUS := .552
	const HALF_WIDTH := .17
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(SEGMENTS):
		var start := lerpf(-1.37, 1.37, float(i)/SEGMENTS)
		var end := lerpf(-1.37, 1.37, float(i+1)/SEGMENTS)
		var a := Vector3(0,cos(start),sin(start))*RADIUS
		var b := Vector3(0,cos(end),sin(end))*RADIUS
		var edge := Vector3.RIGHT * HALF_WIDTH
		surface.add_triangle_fan(PackedVector3Array([a-edge,b-edge,b+edge,a+edge]))
	surface.generate_normals()
	var finish: StandardMaterial3D = city._material(FRAME, .78)
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(finish)
	return surface.commit()

func _build_lift_wheel_arch(parent: Node3D, hub: Vector3, side: int) -> void:
	# Cross-section in axial offset and radius. The inside edge clears the steered tyre.
	var profile := PackedVector2Array([
		Vector2(-.223,.551), Vector2(.171,.551), Vector2(.213,.572),
		Vector2(.213,.603), Vector2(.176,.623), Vector2(-.223,.607),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 26
	var previous := PackedVector3Array()
	for index in SEGMENTS+1:
		var azimuth := lerpf(-1.29,1.42,float(index)/SEGMENTS)
		var radial := Vector3(0,cos(azimuth),sin(azimuth))
		var section := PackedVector3Array()
		for point in profile:
			section.append(Vector3.RIGHT*(point.x*side)+radial*point.y)
		if index > 0:
			for corner in profile.size():
				var next := (corner+1)%profile.size()
				var quad := PackedVector3Array([previous[corner],section[corner],section[next],previous[next]])
				if side < 0:
					quad.reverse()
				surface.add_triangle_fan(quad)
		if index == 0 or index == SEGMENTS:
			var end_cap := section.duplicate()
			if (index == 0) == (side < 0):
				end_cap.reverse()
			surface.add_triangle_fan(end_cap)
		previous = section
	surface.generate_normals()
	var arch := MeshInstance3D.new()
	arch.name = "Lift front wheel arch %s" % side
	arch.mesh = surface.commit()
	arch.position = hub
	arch.material_override = city._material(Color("#333d42"), .71, false, "rubber")
	parent.add_child(arch)

func _build_lift_entry_steps(parent: Node3D, side: int) -> void:
	var steps := _pivot(parent, "Lift entry steps %s" % side, Vector3(side*.96,0,-3.91))
	var casing := _box(steps, "Moulded step backing", Vector3(.145,.53,.58), Vector3(-side*.108,.554,0), FRAME)
	_round_lift_panel(casing, .060)
	var grip_mesh := _lift_step_grip()
	var grip_finish: StandardMaterial3D = city._material(Color("#aeb6ba"), .48, false, "brushed")
	grip_finish.metallic = .68
	for level in [Vector2(.44,-.06),Vector2(.68,.023)]:
		var shelf := _box(steps, "Entry step tread", Vector3(.35,.063,.38), Vector3(0,level.x,level.y), FRAME)
		_round_lift_panel(shelf, .029)
		var grip := MeshInstance3D.new()
		grip.name = "Recessed step grip"
		grip.mesh = grip_mesh
		grip.position = Vector3(0, level.x + .038, level.y)
		grip.material_override = grip_finish
		steps.add_child(grip)
		var nosing := _box(steps, "Tread nosing", Vector3(.026,.028,.29),
			Vector3(side * .169, level.x + .024, level.y), STEEL)
		nosing.material_override = grip_finish
		_round_lift_panel(nosing, .011)
	var join := _box(steps, "Upper step door sill", Vector3(.329,.078,.50), Vector3(0,.808,.013), WHITE)
	_round_lift_panel(join, .034)

func _lift_step_grip() -> ArrayMesh:
	# Leave dark recesses between the raised ribs instead of painting them on.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rib := BoxMesh.new()
	rib.size = Vector3(.018,.014,.300)
	for column in range(-2, 3):
		surface.append_from(rib, 0, Transform3D(Basis.IDENTITY, Vector3(column * .066, 0, 0)))
	var crossbar := BoxMesh.new()
	crossbar.size = Vector3(.048,.014,.021)
	for row in range(-2, 3):
		for column in range(-2, 2):
			var center := Vector3((column + .5) * .066, 0, row * .069)
			surface.append_from(crossbar, 0, Transform3D(Basis.IDENTITY, center))
	return surface.commit()

func _outriggers(parent: Node3D, z: float, width: float, stowed := false) -> void:
	for side in [-1,1]:
		var x: float = side * (1.10 if stowed else width)
		var foot_lift := .26 if stowed else 0.0
		var support := _pivot(parent, "Outrigger %s %s" % [side, z], Vector3(x,0,z))
		_box(parent, "Outrigger receiver", Vector3(.65,.27,.32), Vector3(side*.74,.92,z), FRAME)
		_box(support, "Sliding outrigger", Vector3(width-.75,.20,.24),
			Vector3(-side*(width-.75)*.5,.92,0), STEEL)
		_box(support, "Jack housing", Vector3(.26,.41,.26), Vector3(0,.76,0), WHITE)
		_cylinder(support, "Jack barrel", .108,.35,Vector3(0,.49,0), FRAME)
		_cylinder(support, "Exposed jack rod", .068,.36,Vector3(0,.245 + foot_lift,0), STEEL)
		_cylinder(support, "Swivel foot", .12,.075,Vector3(0,.101 + foot_lift,0), STEEL)
		_box(support, "Jack pad", Vector3(.42,.075,.39), Vector3(0,.0375 + foot_lift,0), FRAME)
		for face in [-1,1]:
			for stripe in range(3):
				var marker := _box(support, "Outrigger warning stripe", Vector3(.19,.048,.01),
					Vector3(0,.64+stripe*.10,face*.133), RED)
				marker.rotation.z = side*.37

func build_lift_truck(parent: Node3D) -> void:
	var service_yellow := Color("#e6bc42")
	_carrier(parent, WHITE, [-3.05, 2.15], 3.95, true, 1, true)
	_build_work_truck_cockpit(parent, true)
	_detail_lift_truck_cab(parent)
	_box(parent, "Lift deck", Vector3(2.28,.15,5.75), Vector3(0,1.14,1.04), STEEL)
	for side in [-1,1]:
		for z in [-.16,1.32,2.80]:
			var locker := _box(parent, "Lift equipment locker", Vector3(.43,.64,1.36), Vector3(side*.87,1.51,z), FRAME)
			_round_lift_panel(locker, .028)
			var door := _box(parent, "Recessed locker door", Vector3(.035,.604,1.316), Vector3(side*1.086,1.51,z), service_yellow)
			_round_lift_panel(door, .015)
			_box(parent, "Locker flush latch", Vector3(.020,.065,.16), Vector3(side*1.103,1.60,z), FRAME)
			_box(parent, "Locker latch handle", Vector3(.022,.023,.102), Vector3(side*1.113,1.60,z), STEEL)
	_outriggers(parent, -1.36, 1.94, true)
	_outriggers(parent, 3.53, 1.94, true)
	var turret := _pivot(parent, "Lift turret", Vector3(0,1.34,-1.34))
	_cylinder(turret, "Slew bearing", .49,.24,Vector3.ZERO,FRAME)
	_box(turret, "Lift pedestal", Vector3(.64,.61,.66), Vector3(0,.35,0), service_yellow)
	var boom := _pivot(turret, "Lift boom", Vector3(0,.67,0))
	_beam(boom, "Outer boom", Vector3.ZERO, Vector3(0,0,3.54), .39,.34,service_yellow)
	_cylinder(boom, "Boom hinge pin", .115,.47,Vector3.ZERO,STEEL,Vector3.RIGHT)
	_build_lift_hydraulics(turret, boom, service_yellow)
	var extension := _pivot(boom, "Lift extension", Vector3(0,0,2.60))
	_beam(extension, "Nested boom section", Vector3(0,0,-1.45), Vector3(0,0,1.66), .305,.26,STEEL)
	var basket := _pivot(extension, "Work basket", Vector3(0,0,1.66))
	_box(basket, "Basket mounting yoke", Vector3(.57,.34,.21), Vector3(0,-.17,.09), FRAME)
	_box(basket, "Non-slip basket floor", Vector3(1.09,.095,.85), Vector3(0,-.32,.56), STEEL)
	for x in [-.50,.50]:
		for z in [.18,.94]:
			_beam(basket, "Basket rail post", Vector3(x,-.29,z), Vector3(x,.66,z), .045,.045,STEEL)
		for y in [.18,.66]:
			_beam(basket, "Basket side rail", Vector3(x,y,.18), Vector3(x,y,.94), .044,.044,STEEL)
		_box(basket, "Basket side kick plate", Vector3(.036,.16,.78), Vector3(x,-.20,.56), STEEL)
	for z in [.18,.94]:
		for y in [.18,.66]:
			_beam(basket, "Basket end rail", Vector3(-.50,y,z), Vector3(.50,y,z), .044,.044,STEEL)
	for z in range(7):
		_box(basket, "Basket grip strip", Vector3(.91,.006,.02), Vector3(0,-.269,.25+z*.105), FRAME)
	_box(basket, "Basket control enclosure", Vector3(.25,.15,.13), Vector3(-.32,.55,.18), FRAME)
	_box(basket, "Basket emergency stop", Vector3(.048,.025,.048), Vector3(-.35,.638,.18), RED)

# Retain flat centres on the stamped panels and roll the edges into the adjacent face.
func _round_lift_panel(part: MeshInstance3D, radius: float) -> void:
	var size: Vector3 = (part.mesh as BoxMesh).size
	var box := BoxMesh.new()
	box.size = size
	box.subdivide_width = 5
	box.subdivide_height = 5
	box.subdivide_depth = 5
	var arrays := box.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var half := size * .5
	var core := half - Vector3.ONE * radius
	for index in vertices.size():
		var vertex := vertices[index]
		for axis in 3:
			var ratio := vertex[axis] / half[axis]
			var edge := absf(ratio)
			if edge > .6:
				vertex[axis] = signf(ratio) * lerpf(half[axis] - radius, half[axis], (edge - .6) / .4)
			else:
				vertex[axis] = ratio * core[axis] / .6
		var nearest := vertex.clamp(-core, core)
		var normal := (vertex - nearest).normalized()
		vertices[index] = nearest + normal * radius
		normals[index] = normal
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = null
	var rounded := ArrayMesh.new()
	rounded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	part.mesh = rounded

func _lift_wheel_opening_bottom(z: float) -> float:
	var offset := z-.45
	return -.32 + sqrt(maxf(0.0, .588**2-offset**2))

func _fit_lift_wheel_wells(cab: Node3D, body_color := WHITE) -> void:
	# The cab origin is 820 mm above the road. Retain the same floor height
	# around the pedals and seats while narrowing the slab between the tyres.
	const AXLE_Z := .45
	var stations := PackedFloat32Array([-1.015, -.16, -.135])
	for index in 29:
		stations.append(lerpf(-.13, 1.015, index / 28.0))
	var floor_sections: Array[PackedVector3Array] = []
	var left_door_sections: Array[PackedVector3Array] = []
	var right_door_sections: Array[PackedVector3Array] = []
	var tunnel_sections: Array[PackedVector3Array] = []
	for z in stations:
		var gap := absf(z-AXLE_Z)
		var lower_edge := maxf(.05, _lift_wheel_opening_bottom(z))
		# The front wing transitions outside the tyre's swept length.
		var half_width := lerpf(.616, 1.142, clampf((gap-.58)/.03,0.0,1.0))
		floor_sections.append(_lift_well_section(-half_width,half_width,0,.09,z))
		var fold := smoothstep(-1.015, -.79, z) * (1.0 - smoothstep(.83, 1.015, z))
		var door := PackedVector3Array([
			Vector3(1.06,lower_edge,z), Vector3(1.16,lower_edge,z),
			Vector3(1.16,.33,z), Vector3(1.16 + .012 * fold,.41,z),
			Vector3(1.16 + .015 * fold,.47,z), Vector3(1.16,.58,z),
			Vector3(1.06,.58,z),
		])
		right_door_sections.append(door)
		var left := door.duplicate()
		for vertex in left.size():
			left[vertex].x *= -1.0
		left.reverse()
		left_door_sections.append(left)
		if z >= -.161:
			var crown := maxf(.106, lower_edge + .017)
			tunnel_sections.append(PackedVector3Array([
				Vector3(.596,.065,z), Vector3(.618,.065,z),
				Vector3(.618,crown-.027,z), Vector3(1.081,crown-.027,z),
				Vector3(1.081,crown,z), Vector3(.596,crown,z),
			]))
	var floor := cab.get_node("Cab floor") as MeshInstance3D
	_fit_lift_section_mesh(floor, floor_sections)
	floor.material_override = city._material(Color("#40454a"), .92, false, "rubber")
	_fit_lift_floor_mats(cab)
	var paint: StandardMaterial3D = city._material(body_color, .46, false, "paint")
	for side in [-1,1]:
		var door := cab.get_node("Lower door panel %s" % side) as MeshInstance3D
		_fit_lift_section_mesh(door, left_door_sections if side < 0 else right_door_sections)
		door.material_override = paint
	for side in [-1,1]:
		var sections: Array[PackedVector3Array] = []
		for section in tunnel_sections:
			var mirrored := section.duplicate()
			if side < 0:
				for index in mirrored.size():
					mirrored[index].x = -mirrored[index].x
				mirrored.reverse()
			sections.append(mirrored)
		var tunnel := MeshInstance3D.new()
		tunnel.name = "Cab wheel well %s" % side
		tunnel.material_override = city._material(Color("#424a4d"), .82, false, "rubber")
		cab.add_child(tunnel)
		_fit_lift_section_mesh(tunnel, sections)

func _fit_lift_floor_mats(cab: Node3D) -> void:
	var rubber: StandardMaterial3D = city._material(Color("#292f33"), .96, false, "rubber")
	for side in [-1,1]:
		var sections: Array[PackedVector3Array] = []
		for edge in [Vector3(-.947,.235,.806),Vector3(-.895,.210,.868),
			Vector3(-.293,.195,.862),Vector3(-.208,.249,.798)]:
			var left: float = edge.y if side > 0 else -edge.z
			var right: float = edge.z if side > 0 else -edge.y
			sections.append(_lift_well_section(left,right,.089,.092,edge.x))
		var mat := MeshInstance3D.new()
		mat.name = "Cab rubber mat %s" % side
		mat.material_override = rubber
		cab.add_child(mat)
		_fit_lift_section_mesh(mat,sections)
		for index in 12:
			_box(cab,"Drainage rib",Vector3(.51,.003,.009),
				Vector3(side*.539,.092,-.852+index*.047),Color("#343a3d"))

func _lift_well_section(left: float, right: float, bottom: float, top: float, z: float) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(left,bottom,z),Vector3(right,bottom,z),
		Vector3(right,top,z),Vector3(left,top,z),
	])

func _fit_lift_section_mesh(part: MeshInstance3D, sections: Array[PackedVector3Array]) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(1,sections.size()):
		var first := sections[index-1]
		var second := sections[index]
		for edge in first.size():
			var next := (edge+1)%first.size()
			surface.add_triangle_fan(PackedVector3Array([first[edge],second[edge],second[next],first[next]]))
	for end in [0,sections.size()-1]:
		var section := sections[end]
		var points := PackedVector2Array()
		for vertex in section:
			points.append(Vector2(vertex.x,vertex.y))
		var triangles := Geometry2D.triangulate_polygon(points)
		for index in range(0,triangles.size(),3):
			var order := [0,1,2] if end == 0 else [2,1,0]
			for column: int in order:
				surface.add_vertex(section[triangles[index+column]])
	surface.generate_normals()
	part.mesh = surface.commit()
	part.position = Vector3.ZERO

func _fit_lift_glazing(cab: Node3D, body_color := WHITE) -> void:
	var old_glass := cab.get_node("Raked windshield") as MeshInstance3D
	var tint := old_glass.material_override.duplicate() as StandardMaterial3D
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	old_glass.hide()
	cab.get_node("Windshield brow seal").hide()
	cab.get_node("Windshield lower seal").hide()
	var foot := Vector3(1.071,.627,-1.014)
	var crown := Vector3(1.035,1.367,-.833)
	var foot_left := Vector3(-foot.x,foot.y,foot.z)
	var crown_left := Vector3(-crown.x,crown.y,crown.z)
	_lift_glass_pane(cab,"Lift windscreen",PackedVector3Array([foot_left,foot,crown,crown_left]),tint)
	var upper := _beam(cab,"Lift bonded upper seal",crown_left,crown,.074,.073,TIRE)
	_round_lift_panel(upper,.024)
	var lower := _beam(cab,"Lift bonded lower seal",foot_left,foot,.086,.090,TIRE)
	_round_lift_panel(lower,.029)
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	var roof_mesh := roof.mesh.duplicate() as BoxMesh
	roof_mesh.size.z += .10
	roof.mesh = roof_mesh
	roof.position.z -= .05
	var headliner := _box(cab,"Cab fabric headliner",Vector3(2.18,.048,1.72),Vector3(0,1.381,.033),FRAME)
	_round_lift_panel(headliner,.020)
	headliner.material_override = city._material(Color("#686c6c"), .94, false, "weave")
	var cowl := _box(cab,"Cab windshield cowl",Vector3(2.14,.074,.208),Vector3(0,.595,-.935),FRAME)
	_round_lift_panel(cowl,.033)
	for side in [-1,1]:
		var suffix := " %s" % side
		cab.get_node("Sloped A pillar" + suffix).hide()
		cab.get_node("Side door glass" + suffix).hide()
		var bottom := foot if side > 0 else foot_left
		var top := crown if side > 0 else crown_left
		var direction := bottom.direction_to(top)
		var outer := _beam(cab,"Formed windscreen pillar"+suffix,bottom-direction*.045,top+direction*.039,.109,.114,body_color)
		_round_lift_panel(outer,.038)
		var liner := Vector3(-side*.029,0,.066)
		var inner := _beam(cab,"Cab pillar trim"+suffix,bottom+liner,top+liner,.073,.043,FRAME)
		_round_lift_panel(inner,.019)
		var behind_bottom := Vector3(side*1.104,.614,.880)
		var behind_top := Vector3(side*1.101,1.353,.880)
		var sides := PackedVector3Array([bottom,top,behind_top,behind_bottom])
		_lift_glass_pane(cab,"Lift cab side window"+suffix,sides,tint)
		var sash := _beam(cab,"Upper side glass sash"+suffix,top,behind_top,.070,.055,TIRE)
		_round_lift_panel(sash,.021)
		var belt := _beam(cab,"Inner window sill"+suffix,bottom,behind_bottom,.074,.059,FRAME)
		_round_lift_panel(belt,.023)
		var corner := _box(cab,"Pillar lower transition"+suffix,
			Vector3(.136,.102,.164),bottom+Vector3(side*.010,-.045,.049),body_color)
		_round_lift_panel(corner,.040)

	for wiper in cab.find_children("Wiper*", "MeshInstance3D", false, false):
		wiper.hide()
	var screen_slope := (crown.z-foot.z)/(crown.y-foot.y)
	for x in [-.83, .20]:
		var root := Vector3(x,.66,foot.z+.033*screen_slope-.018)
		var middle := root + Vector3(.20,.10,.10*screen_slope)
		var blade_half := Vector3(.28,.019,.019*screen_slope)
		_cylinder(cab, "Wiper spindle", .024,.032,root,FRAME,Vector3.FORWARD)
		_beam(cab, "Wiper linkage", root,middle,.022,.021,FRAME)
		_beam(cab, "Parked wiper blade", middle-blade_half,middle+blade_half,.025,.014,TIRE)


func _lift_glass_pane(cab: Node3D, label: String, corners: PackedVector3Array, tint: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.add_triangle_fan(corners)
	surface.generate_normals()
	var pane := MeshInstance3D.new()
	pane.name = label
	pane.mesh = surface.commit()
	pane.material_override = tint
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cab.add_child(pane)

func _fit_lift_door_equipment(cab: Node3D) -> void:
	var mirror_finish: StandardMaterial3D = city._material(Color("#a9bbc0"), .13)
	mirror_finish.metallic = .93
	var vinyl: StandardMaterial3D = city._material(Color("#383f44"), .78, false, "rubber")
	for side in [-1,1]:
		var suffix := " %s" % side
		for label in ["Door handle","Mirror arm","Mirror housing"]:
			cab.get_node(label+suffix).hide()
		var mount := _box(cab,"Mirror mounting plate"+suffix,
			Vector3(.079,.216,.13),Vector3(side*1.115,1.005,-.901),FRAME)
		_round_lift_panel(mount,.034)
		var rack := _pivot(cab,"Lift mirror assembly"+suffix,Vector3(side*1.420,1.024,-.855))
		rack.rotation.y = -side*.36
		for height in [-.11,.093]:
			_shaft(cab,"Mirror angled support",Vector3(side*1.128,1.005+height*.56,-.901),
				rack.position+Vector3(0,height,-.03),.023,FRAME)
		for glass_spec in [Vector2(.095,.237),Vector2(-.107,.143)]:
			var size := Vector3(.173,glass_spec.y,.090)
			var origin := Vector3(0,glass_spec.x,0)
			var cap := _box(rack,"Formed mirror shell",size,origin,FRAME)
			_round_lift_panel(cap,.040)
			var rim := _box(rack,"Mirror rubber surround",Vector3(size.x-.018,size.y-.016,.028),
				origin+Vector3.BACK*.041,TIRE)
			_round_lift_panel(rim,.013)
			var label := "Mirror glass main" if glass_spec.x > 0 else "Mirror glass wide"
			var face := _box(rack,label,Vector3(size.x-.035,size.y-.032,.012),
				origin+Vector3.BACK*.055,WHITE)
			_round_lift_panel(face,.005)
			face.material_override = mirror_finish
		var backing := _box(cab,"Exterior handle recess"+suffix,Vector3(.022,.067,.196),
			Vector3(side*1.175,.463,.43),FRAME)
		_round_lift_panel(backing,.010)
		var handle := _box(cab,"Exterior door handle"+suffix,Vector3(.045,.037,.157),
			Vector3(side*1.190,.463,.426),STEEL)
		_round_lift_panel(handle,.017)
		var door_sections: Array[PackedVector3Array] = []
		for index in 25:
			var z := lerpf(-.833,.677,index/24.0)
			var bottom := maxf(.150,_lift_wheel_opening_bottom(z)+.014)
			door_sections.append(_lift_well_section(side*1.066-.043,side*1.066+.043,bottom,.552,z))
		var card := MeshInstance3D.new()
		card.name = "Cab door upholstered panel"+suffix
		card.material_override = vinyl
		cab.add_child(card)
		_fit_lift_section_mesh(card,door_sections)
		var rest := _box(cab,"Moulded armrest"+suffix,Vector3(.123,.067,.547),
			Vector3(side*1.016,.479,-.148),TIRE)
		_round_lift_panel(rest,.030)
		var switches := _box(cab,"Window switch bezel"+suffix,Vector3(.079,.018,.112),
			Vector3(side*1.008,.514,-.307),FRAME)
		_round_lift_panel(switches,.008)
		for z in [-.337,-.277]:
			var rocker := _box(cab,"Window rocker",Vector3(.047,.014,.038),
				Vector3(side*1.007,.525,z),TIRE)
			rocker.rotation.x = .18
		var pocket := _box(cab,"Door storage pocket lip"+suffix,Vector3(.111,.106,.49),
			Vector3(side*.998,.212,-.23),FRAME)
		_round_lift_panel(pocket,.040)
		var release := _box(cab,"Interior latch recess"+suffix,Vector3(.023,.055,.152),
			Vector3(side*1.015,.493,.338),TIRE)
		_round_lift_panel(release,.010)
		var lever := _box(cab,"Interior latch lever"+suffix,Vector3(.027,.018,.103),
			Vector3(side*.995,.498,.343),STEEL)
		_round_lift_panel(lever,.008)
		var speaker := _cylinder(cab,"Door speaker bezel",.068,.022,
			Vector3(side*1.017,.280,-.575),TIRE,Vector3.RIGHT)
		for row in range(-2,3):
			_box(speaker,"Speaker grille slat",Vector3(.104-absf(row)*.017,.004,.024),
				Vector3(0,-side*.009,row*.021),FRAME)

func _fit_lift_lower_body(parent: Node3D, cab: Node3D, body_color := WHITE, front_only := false) -> void:
	cab.get_node("Front fascia").hide()
	cab.get_node("Lower skid lip").hide()
	var bumper := _pivot(parent,"Container front bumper" if front_only else "Lift lower bumper",Vector3.ZERO)
	# Four separate mouldings leave a recessed air inlet between the lamps.
	for rail in [Vector2(.692,.103),Vector2(.979,.124)]:
		var trim := _box(bumper,"Bumper crosspiece",Vector3(1.59,rail.y,.192),
			Vector3(0,rail.x,-4.541),body_color)
		_round_lift_panel(trim,.043)
	var backing := _box(bumper,"Recessed lower radiator",Vector3(1.43,.194,.037),
		Vector3(0,.829,-4.487),TIRE)
	_round_lift_panel(backing,.016)
	for index in 26:
		_box(bumper,"Lower grille vertical vane",Vector3(.013,.160,.016),
			Vector3(-.663+index*.053,.833,-4.511),FRAME)
	for y in [.790,.862]:
		_box(bumper,"Lower grille cross rail",Vector3(1.43,.015,.025),Vector3(0,y,-4.520),FRAME)
	var valance := _box(bumper,"Formed lower valance",Vector3(1.65,.083,.301),Vector3(0,.631,-4.432),FRAME)
	_round_lift_panel(valance,.036)
	for side in [-1,1]:
		var suffix := " %s" % side
		var sections: Array[PackedVector3Array] = []
		for edge in [Vector4(-4.633,.674,1.025,.688),Vector4(-4.588,.676,1.121,.643),
			Vector4(-4.463,.711,1.153,.628),Vector4(-4.279,.824,1.157,.665),
			Vector4(-4.111,.888,1.143,.714),Vector4(-3.999,.951,1.132,.754)]:
			var first: float = edge.y if side > 0 else -edge.z
			var last: float = edge.z if side > 0 else -edge.y
			sections.append(_lift_well_section(first,last,edge.w,1.017,edge.x))
		var wrap := MeshInstance3D.new()
		wrap.name = "Wrapped bumper corner"+suffix
		wrap.material_override = city._material(body_color,.47,false,"paint")
		bumper.add_child(wrap)
		_fit_lift_section_mesh(wrap,sections)
		var bezel := _box(bumper,"Recessed auxiliary lamp bezel",Vector3(.208,.091,.045),
			Vector3(side*.898,.773,-4.634),FRAME)
		_round_lift_panel(bezel,.021)
		var lamp_center := Vector3(side * .898,.774,-4.653)
		var seal := _box(bumper, "Lower lamp lens seal", Vector3(.177,.066,.013), lamp_center, TIRE)
		_round_lift_panel(seal, .006)
		var reflector_finish: StandardMaterial3D = city._material(Color("#aebdc3"), .24)
		reflector_finish.metallic = .88
		for offset in [-.041,.041]:
			var reflector := _cylinder(bumper, "Lower lamp reflector", .025,.010,
				lamp_center + Vector3(offset,0,-.009), STEEL, Vector3.FORWARD)
			reflector.material_override = reflector_finish
			_cylinder(bumper, "Lower lamp optic", .011,.006,
				lamp_center + Vector3(offset,.001,-.014), Color("#e0eef0"), Vector3.FORWARD)
		var lens := _box(bumper, "Auxiliary lower lamp lens", Vector3(.161,.056,.010),
			lamp_center + Vector3.FORWARD * .018, Color("#cddbe0"))
		_round_lift_panel(lens, .0045)
		var lens_finish: StandardMaterial3D = city._material(Color(.75,.87,.91,.26), .17)
		lens_finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lens.material_override = lens_finish
		lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The moulding narrows and drops from the bumper into the upper step.
		var step_sections: Array[PackedVector3Array] = []
		for edge: Vector4 in [Vector4(-4.123,.915,1.116,.746), Vector4(-4.060,.910,1.121,.721),
				Vector4(-3.992,.909,1.115,.708), Vector4(-3.902,.925,1.095,.713),
				Vector4(-3.824,.950,1.067,.729)]:
			var first := edge.y if side > 0 else -edge.z
			var last := edge.z if side > 0 else -edge.y
			var top := lerpf(.865, .795, inverse_lerp(-4.123, -3.824, edge.x))
			step_sections.append(_lift_well_section(first, last, edge.w, top, edge.x))
		var step_return := MeshInstance3D.new()
		step_return.name = "Moulded bumper step return" + suffix
		step_return.material_override = city._material(Color("#313b40"), .69, false, "rubber")
		bumper.add_child(step_return)
		_fit_lift_section_mesh(step_return, step_sections)
		if front_only:
			continue
		for span: Vector2 in [Vector2(-1.07,1.40),Vector2(2.78,3.24)]:
			var hatch_z := (span.x+span.y)*.5
			var length := span.y-span.x
			var guard := _box(parent,"Lift chassis side guard %s %s" % [side,span.x],Vector3(.312,.415,length),
				Vector3(side*.92,.855,hatch_z),FRAME)
			_round_lift_panel(guard,.058)
			var panel := _box(parent,"Lift skirt stamped panel",Vector3(.064,.285,length-.088),
				Vector3(side*1.076,.838,hatch_z),Color("#e2ba42"))
			_round_lift_panel(panel,.030)
			_box(parent,"Skirt reflector",Vector3(.017,.039,.127),
				Vector3(side*1.115,.773,span.x+.136),AMBER)
			_box(parent,"Side guard mounting cleat",Vector3(.285,.098,.16),
				Vector3(side*.747,.737,span.x+.20),FRAME)
		_box(parent,"Cab rearmost splash flap",Vector3(.26,.35,.025),
			Vector3(side*.957,.339,-2.445),TIRE)
	var tow_cover := _box(bumper,"Tow eye cover",Vector3(.137,.069,.019),
		Vector3(.556,.980,-4.642),Color("#dce4e4"))
	_round_lift_panel(tow_cover,.009)

	if front_only:
		return
	parent.get_node("Underrun bar").hide()
	var tail := _pivot(parent,"Lift lower rear apron",Vector3(0,0,4.031))
	var beam := _box(tail,"Rear underrun crossmember",Vector3(2.22,.177,.17),Vector3(0,.485,0),FRAME)
	_round_lift_panel(beam,.048)
	var tread := _box(tail,"Rear service step",Vector3(.80,.072,.260),Vector3(0,.612,.018),STEEL)
	_round_lift_panel(tread,.032)
	for stripe in range(7):
		_box(tail,"Rear step traction strip",Vector3(.63,.010,.015),Vector3(0,.650,-.077+stripe*.029),TIRE)
	for side in [-1,1]:
		var return_panel := _box(tail,"Rear lower corner return",Vector3(.305,.264,.198),
			Vector3(side*.917,.595,-.020),WHITE)
		_round_lift_panel(return_panel,.062)
		var reflector := _box(tail,"Rear bumper red reflector",Vector3(.153,.050,.020),
			Vector3(side*.899,.563,.082),RED)
		_round_lift_panel(reflector,.009)
		_beam(tail,"Crossmember mounting bracket",Vector3(side*.55,.495,-.068),
			Vector3(side*.55,.736,-.275),.092,.075,FRAME)
	_cylinder(tail,"Trailer socket cap",.046,.048,Vector3(.509,.576,.081),TIRE,Vector3.BACK)


func _detail_lift_truck_cab(parent: Node3D) -> void:
	var cab := parent.get_node("Glazed cab")
	_fit_lift_wheel_wells(cab)
	_fit_lift_glazing(cab)
	_fit_lift_door_equipment(cab)
	_round_lift_panel(cab.get_node("Roof cap"), .07)
	var rear_closure := _box(cab, "Lower rear cab closure", Vector3(2.24,.519,.139), Vector3(0,.340,.946), WHITE)
	_round_lift_panel(rear_closure, .022)
	var rear_liner := _box(cab, "Cab rear acoustic liner", Vector3(2.16,1.173,.041), Vector3(0,.693,.833), FRAME)
	_round_lift_panel(rear_liner, .018)
	rear_liner.material_override = city._material(Color("#686c6c"), .94, false, "weave")
	_fit_lift_lower_body(parent, cab)
	_round_lift_panel(cab.get_node("Recessed grille"), .024)
	for piece: MeshInstance3D in cab.find_children("Headlamp lens*", "MeshInstance3D", false, false):
		piece.hide()
	for piece: MeshInstance3D in cab.find_children("Corner indicator*", "MeshInstance3D", false, false):
		piece.hide()
	for piece: MeshInstance3D in cab.find_children("Headlamp bezel*", "MeshInstance3D", false, false):
		_round_lift_panel(piece, .023)
	var grille := cab.get_node("Recessed grille") as MeshInstance3D
	for slot in 19:
		var x := (slot - 9) * .060
		_box(grille, "Grille vertical rib", Vector3(.012,.222,.013), Vector3(x,0,-.026), Color("#32393d"))
	for side in [-1,1]:
		_build_lift_headlamp(cab, side)
		var rear := _box(parent, "Rear combination lamp surround", Vector3(.27,.146,.060), Vector3(side*.915,.72,4.049), FRAME)
		_round_lift_panel(rear, .022)
		_box(parent, "Rear brake lens", Vector3(.12,.087,.015), Vector3(side*.976,.736,4.087), RED)
		_box(parent, "Rear indicator lens %s" % side, Vector3(.072,.087,.015), Vector3(side*.868,.736,4.087), AMBER)
		_box(parent, "Rear reverse lens", Vector3(.142,.017,.015), Vector3(side*.934,.667,4.087), WHITE)
	var dashboard := parent.get_node("Dashboard") as MeshInstance3D
	var dashboard_sections: Array[PackedVector3Array] = []
	for section: Vector4 in [Vector4(-4.33,.96,1.39,1.475), Vector4(-4.30,1.01,1.36,1.509),
			Vector4(-4.24,1.025,1.352,1.515), Vector4(-4.00,1.025,1.352,1.512),
			Vector4(-3.95,.993,1.369,1.493), Vector4(-3.93,.957,1.398,1.459)]:
		dashboard_sections.append(_lift_well_section(-section.y, section.y, section.z, section.w, section.x))
	_fit_lift_section_mesh(dashboard, dashboard_sections)
	dashboard.material_override = city._material(Color("#42484d"), .78, false, "rubber")
	var cluster := parent.get_node("Instrument cluster") as MeshInstance3D
	cluster.position.y += .074
	cluster.mesh = cluster.mesh.duplicate()
	(cluster.mesh as BoxMesh).size.x = .381
	var shroud := _box(parent, "Instrument shroud base", Vector3(.35,.11,.14), Vector3(-.53,1.53,-3.995), FRAME)
	_round_lift_panel(shroud, .028)
	cluster.material_override = city._material(FRAME)
	_round_lift_panel(cluster, .026)
	parent.set_meta("lift_speed_pointer", _build_lift_gauge(parent, -.643, 120, 20))
	parent.set_meta("lift_rev_pointer", _build_lift_gauge(parent, -.417, 30, 5))
	var display := _box(parent, "Instrument display frame", Vector3(.084,.083,.019), Vector3(-.53,1.614,-3.910), TIRE)
	_round_lift_panel(display, .008)
	_box(parent, "Instrument display glass", Vector3(.067,.067,.010), Vector3(-.53,1.614,-3.899), Color("#263c40"))
	var readout := _lift_gauge_text(parent, "Speed readout", "0", Vector3(-.53,1.621,-3.892), .00077)
	parent.set_meta("lift_speed_readout", readout)
	var console := MeshInstance3D.new()
	console.name = "Centre console"
	console.material_override = dashboard.material_override
	parent.add_child(console)
	var console_sections: Array[PackedVector3Array] = []
	for section: Vector4 in [Vector4(-4.22,.195,1.175,1.418), Vector4(-4.13,.221,1.167,1.492),
			Vector4(-4.00,.225,1.176,1.500), Vector4(-3.92,.210,1.199,1.485),
			Vector4(-3.875,.193,1.222,1.459), Vector4(-3.86,.180,1.246,1.430)]:
		console_sections.append(_lift_well_section(.035 - section.y, .035 + section.y, section.z, section.w, section.x))
	_fit_lift_section_mesh(console, console_sections)
	var switch_panel := _box(parent, "Climate control surround", Vector3(.314,.062,.024),
		Vector3(.035,1.307,-3.858), TIRE)
	_round_lift_panel(switch_panel, .011)
	var pocket := _box(parent, "Console stowage recess", Vector3(.240,.025,.015),
		Vector3(.035,1.260,-3.857), TIRE)
	_round_lift_panel(pocket, .006)
	_box(parent, "Radio face", Vector3(.30,.078,.016), Vector3(.035,1.387,-3.855), TIRE)
	_box(parent, "Radio display", Vector3(.154,.036,.009), Vector3(.035,1.390,-3.843), Color("#47716c"))
	for x in [-.058,.035,.128]:
		_cylinder(parent, "Climate dial", .025,.021,Vector3(x,1.307,-3.85),STEEL,Vector3.BACK)
	for side in [-1,1]:
		var x: float = side * .53
		var vent := _box(parent, "Outer air vent", Vector3(.17,.067,.028), Vector3(x*1.50,1.484,-3.911), TIRE)
		_round_lift_panel(vent, .013)
		for blade in 3:
			_box(parent, "Vent louvre", Vector3(.128,.005,.006), Vector3(x*1.50,1.466+blade*.017,-3.894), STEEL)
	var vent_panel := _box(parent, "Centre air vent panel", Vector3(.35,.076,.042),
		Vector3(.035,1.479,-3.924), TIRE)
	_round_lift_panel(vent_panel, .018)
	for x in [-.054,.124]:
		for blade in range(3):
			_box(parent, "Centre vent louvre", Vector3(.130,.005,.009),
				Vector3(x,1.461 + blade * .017,-3.900), FRAME)
	_box(parent, "Centre vent divider", Vector3(.018,.057,.020), Vector3(.035,1.479,-3.904), FRAME)
	var lower_trim := MeshInstance3D.new()
	lower_trim.name = "Passenger lower dashboard trim"
	lower_trim.material_override = dashboard.material_override
	parent.add_child(lower_trim)
	var trim_sections: Array[PackedVector3Array] = [
		_lift_well_section(.215,.964,1.180,1.412,-4.18),
		_lift_well_section(.226,.970,1.190,1.418,-4.10),
		_lift_well_section(.236,.948,1.209,1.419,-4.02),
		_lift_well_section(.254,.921,1.250,1.418,-3.96),
		_lift_well_section(.279,.889,1.299,1.404,-3.924),
	]
	_fit_lift_section_mesh(lower_trim, trim_sections)
	var glovebox := _box(parent, "Passenger glovebox panel", Vector3(.51,.119,.047),
		Vector3(.568,1.388,-3.924), Color("#353a3f"))
	_round_lift_panel(glovebox, .019)
	var latch := _box(parent, "Glovebox latch recess", Vector3(.108,.025,.014),
		Vector3(.568,1.414,-3.896), TIRE)
	_round_lift_panel(latch, .006)
	for x in [-.61,-.43]:
		var pedal := _box(parent, "Rubber pedal", Vector3(.095,.12,.028), Vector3(x,1.04,-4.05), TIRE)
		pedal.rotation.x = -.35
		for row in 3:
			_box(pedal, "Pedal grip", Vector3(.071,.006,.007), Vector3(0,-.032+row*.032,.017), FRAME)

func _build_lift_headlamp(cab: Node3D, side: int) -> void:
	var center := Vector3(side * .883,.272,-1.162)
	var gasket := _box(cab, "Headlamp gasket", Vector3(.279,.119,.021), center, TIRE)
	_round_lift_panel(gasket, .009)
	var reflector_finish: StandardMaterial3D = city._material(Color("#9baeb7"), .23)
	reflector_finish.metallic = .88
	for optic: Vector2 in [Vector2(-.052,.043), Vector2(.051,.035)]:
		var at := center + Vector3(side * optic.x,0,-.013)
		var well := _cylinder(cab, "Headlamp reflector", optic.y,.016, at, STEEL, Vector3.FORWARD)
		well.material_override = reflector_finish
		_cylinder(cab, "Headlamp optic seat", optic.y * .73,.008,
			at + Vector3.FORWARD * .008, FRAME, Vector3.FORWARD)
		_cylinder(cab, "Headlamp projector %s %s" % [side, optic.x], optic.y * .50,.008,
			at + Vector3.FORWARD * .014, Color("#d8e6e9"), Vector3.FORWARD)
	var cover := _box(cab, "Clear headlamp cover %s" % side, Vector3(.258,.105,.009),
		center + Vector3.FORWARD * .034, WHITE)
	_round_lift_panel(cover, .004)
	var clear: StandardMaterial3D = city._material(Color(.81,.91,.94,.24), .16)
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cover.material_override = clear
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var indicator_at := center + Vector3(side * .155,0,.005)
	var indicator := _box(cab, "Front amber indicator %s" % side, Vector3(.053,.074,.025), indicator_at, AMBER)
	_round_lift_panel(indicator, .010)
	for rib in range(-1, 2):
		_box(indicator, "Indicator lens ridge", Vector3(.035,.004,.006), Vector3(0,rib * .017,-.014),
			Color("#e4a857"))

func _build_lift_gauge(parent: Node3D, x: float, maximum: int, step: int) -> Node3D:
	var centre := Vector3(x,1.614,-3.897)
	_cylinder(parent, "Instrument dial bezel", .067,.018,centre-Vector3.BACK*.018,STEEL,Vector3.BACK)
	_cylinder(parent, "Instrument dial face", .060,.020,centre-Vector3.BACK*.012,TIRE,Vector3.BACK)
	for index in 13:
		var fraction := index / 12.0
		var angle := lerpf(-2.2, 2.2, fraction)
		var radial := Vector3(sin(angle),cos(angle),0)
		var major := index % 2 == 0
		var colour := WHITE
		if maximum == 30 and fraction >= .83:
			colour = Color("#d45449")
		elif maximum == 30 and fraction >= .33 and fraction <= .67:
			colour = Color("#91b78c")
		var inner := .047 if major else .051
		_beam(parent, "Instrument dial mark", centre+radial*inner,centre+radial*.056,
			.0028 if major else .0015,.002,colour)
		if major:
			_lift_gauge_text(parent, "Scale numeral", str(roundi(fraction * 6.0) * step),
				centre+radial*.039+Vector3.BACK*.002,.00031)
	var needle := _pivot(parent, "Instrument pointer", centre+Vector3.BACK*.010)
	_box(needle, "Red needle", Vector3(.004,.045,.004), Vector3(0,.020,0), RED)
	_cylinder(needle, "Needle hub", .007,.007,Vector3.BACK*.003,FRAME,Vector3.BACK)
	needle.rotation.z = 2.2
	return needle

func _lift_gauge_text(parent: Node3D, label: String, value: String, at: Vector3, pixel_size: float) -> Label3D:
	var text := Label3D.new()
	text.name = label
	text.text = value
	text.position = at
	text.pixel_size = pixel_size
	text.font_size = 32
	text.outline_size = 0
	text.modulate = Color("#e3eee9")
	parent.add_child(text)
	return text

func _build_lift_hydraulics(turret: Node3D, boom: Node3D, paint: Color) -> void:
	for side in [-1, 1]:
		_box(turret, "Cylinder base clevis cheek", Vector3(.045, .24, .24),
			LIFT_RAM_BASE + Vector3(side * .115, -.025, -.045), paint)
		_box(boom, "Cylinder boom clevis cheek", Vector3(.047, .22, .22),
			LIFT_RAM_PIN + Vector3(side * .098, .075, 0), paint)
	_cylinder(turret, "Cylinder base pin", .058, .29, LIFT_RAM_BASE, STEEL, Vector3.RIGHT)
	_cylinder(boom, "Cylinder boom pin", .052, .26, LIFT_RAM_PIN, STEEL, Vector3.RIGHT)
	var ram := _pivot(turret, "Lift ram", LIFT_RAM_BASE)
	_cylinder(ram, "Cylinder base eye", .069, .18, Vector3.ZERO, FRAME, Vector3.RIGHT)
	_cylinder(ram, "Lift cylinder barrel", .084, LIFT_BARREL_LENGTH, Vector3.BACK * (LIFT_BARREL_LENGTH * .5), FRAME, Vector3.BACK)
	_cylinder(ram, "Cylinder gland", .098, .062, Vector3.BACK * LIFT_BARREL_LENGTH, STEEL, Vector3.BACK)
	_cylinder(ram, "Lift cylinder rod", .045, 1.0, Vector3.ZERO, STEEL, Vector3.BACK)
	_cylinder(boom, "Cylinder rod eye", .063, .14, LIFT_RAM_PIN, STEEL, Vector3.RIGHT)
	for side in [-1.0, 1.0]:
		var supply := Vector3(side * .23, 0, 0)
		var port := Vector3(side * .106, 0, .28 if side < 0 else .60)
		_cylinder(turret, "Clevis oil feed union", .031, .095, LIFT_RAM_BASE + supply * .85, STEEL, Vector3.RIGHT)
		_cylinder(ram, "Barrel oil port ferrule", .032, .073, port, STEEL, Vector3.RIGHT)
		_lift_hose(ram, supply, supply + Vector3(side * .13, 0, 0),
			port + Vector3(side * .27, 0, 0), port)
	pose_lift_hydraulics(turret, boom)

func _lift_hose(parent: Node3D, start: Vector3, bend_out: Vector3, bend_in: Vector3, end: Vector3) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS := 16
	const SIDES := 10
	for ring in RINGS + 1:
		var t := float(ring) / RINGS
		var point := start.bezier_interpolate(bend_out, bend_in, end, t)
		var tangent := start.bezier_derivative(bend_out, bend_in, end, t).normalized()
		var radial := Vector3.UP.cross(tangent)
		for edge in SIDES:
			var angle := TAU * float(edge) / SIDES
			var normal := Vector3.UP * cos(angle) + radial * sin(angle)
			surface.set_normal(normal)
			surface.add_vertex(point + normal * .018)
	for ring in RINGS:
		for edge in SIDES:
			var a := ring * SIDES + edge
			var b := ring * SIDES + ((edge + 1) % SIDES)
			for index in [a, b, a + SIDES, b, b + SIDES, a + SIDES]:
				surface.add_index(index)
	var hose := MeshInstance3D.new()
	hose.name = "Lift hydraulic hose"
	hose.mesh = surface.commit()
	hose.material_override = city._material(TIRE, .88)
	parent.add_child(hose, true)

static func pose_lift_hydraulics(turret: Node3D, boom: Node3D) -> void:
	var ram := turret.get_node("Lift ram") as Node3D
	var travel := boom.transform * LIFT_RAM_PIN - LIFT_RAM_BASE
	ram.basis = Basis.looking_at(travel, Vector3.UP, true)
	var rod := ram.get_node("Lift cylinder rod") as MeshInstance3D
	var exposed := travel.length() - LIFT_BARREL_LENGTH
	rod.position.z = LIFT_BARREL_LENGTH + exposed * .5
	# Cylinder mesh length is one metre and its local Y axis points along the ram.
	rod.scale.y = exposed

func _build_container_yard() -> void:
	var road_y := CONTAINER_PICKUP.y - .06
	var length := CONTAINER_APRON_START - AVENUE_EDGE_Z
	city._make_driving_surface("Container yard access", Vector3(CONTAINER_ENTRY_HALF_WIDTH * 2, .12, length),
		Vector3(CONTAINER_ENTRY_X - SITE.x, road_y, AVENUE_EDGE_Z + length * .5 - SITE.z),
		WHITE, false, self).material_override = city.road_finish
	var apron_center := CONTAINER_APRON.get_center()
	city._make_driving_surface("Container handling apron",
		Vector3(CONTAINER_APRON.size.x, .12, CONTAINER_APRON.size.y),
		Vector3(apron_center.x - SITE.x, road_y, apron_center.y - SITE.z),
		WHITE, false, self).material_override = city.road_finish
	for stop in [Vector3(CONTAINER_BAY.x, CONTAINER_PICKUP.y, CONTAINER_BAY.y), CONTAINER_PICKUP, CONTAINER_DROPOFF]:
		for side in [-1, 1]:
			var stripe := _box(self, "Container bay stripe", Vector3(.10, .009, 15.0),
				stop - SITE + Vector3(side * 2.45, .005, 2.0), WHITE)
			stripe.material_override = city.marking_finish


func build_container_truck(parent: Node3D) -> void:
	var cab_blue := Color("#234b73")
	_carrier(parent, cab_blue, [-3.05, 1.57, 2.77], 4.22, true, 1, true, true)
	_build_work_truck_cockpit(parent, true, false)
	_build_container_instruments(parent)
	var cab := parent.get_node("Glazed cab") as Node3D
	_fit_lift_wheel_wells(cab, cab_blue)
	_fit_container_cab_shell(parent, cab, cab_blue)
	_fit_container_front(parent, cab, cab_blue)
	var console := _box(parent, "Angled centre dashboard console", Vector3(.41, .25, .16),
		Vector3(.05, 1.45, -3.94), FRAME)
	_round_lift_panel(console, .037)
	console.rotation.x = -.20
	var fascia := _box(console, "Radio face", Vector3(.27, .075, .017), Vector3(0, .051, .082), GLASS)
	_round_lift_panel(fascia, .007)
	for i in 4:
		_box(console, "Switch rocker", Vector3(.034, .032, .022),
			Vector3(-.087 + i * .058, -.054, .083), TIRE)
	var rail_deck := CONTAINER_ROLLER_CENTER.y + CONTAINER_ROLLER_RADIUS
	var rail_cap_finish: StandardMaterial3D = city._material(Color("#9ba7ad"), .44, false, "brushed")
	rail_cap_finish.metallic = .72
	var chassis_coat: StandardMaterial3D = city._material(Color("#333d43"), .72, false, "paint")
	chassis_coat.metallic = .37
	var guard_finish: StandardMaterial3D = city._material(Color("#b2bac0"), .48, false, "brushed")
	guard_finish.metallic = .61
	_build_container_side_equipment(parent, chassis_coat, guard_finish)
	_build_container_rear(parent, chassis_coat, guard_finish)
	for rail: MeshInstance3D in parent.find_children("Chassis rail*", "MeshInstance3D", false, false):
		rail.material_override = chassis_coat
	for side in [-1, 1]:
		var rail_x: float = side * .53
		var guide := _box(parent, "Container guide rail %s" % side, Vector3(.18, .19, 5.84),
			Vector3(rail_x, rail_deck - .1175, 1.19), FRAME)
		_round_lift_panel(guide, .026)
		guide.material_override = chassis_coat
		var cap := _box(parent, "Polished guide rail cap %s" % side, Vector3(.14, .025, 5.77),
			Vector3(rail_x, rail_deck - .0125, 1.19), STEEL)
		cap.material_override = rail_cap_finish
		var roller_center := CONTAINER_ROLLER_CENTER + Vector3.RIGHT * rail_x
		var roller := _pivot(parent, "Rear guide roller pivot %s" % side, roller_center)
		_cylinder(roller, "Rear guide roller", CONTAINER_ROLLER_RADIUS, .29,
			Vector3.ZERO, FRAME, Vector3.RIGHT).material_override = chassis_coat
		_cylinder(parent, "Guide roller spindle %s" % side, .055, .34,
			roller_center, STEEL, Vector3.RIGHT).material_override = rail_cap_finish

		var lock_x: float = side * .85
		var lock_center := Vector3(lock_x, 1.235, 2.08)
		var bracket := _box(parent, "Transport lock bracket %s" % side,
			Vector3(.29, .16, .25), Vector3(side * .735, 1.14, 2.08), FRAME)
		_round_lift_panel(bracket, .024)
		bracket.material_override = chassis_coat
		var lock := _pivot(parent, "Transport lock pivot %s" % side, lock_center)
		_cylinder(parent, "Transport lock pin %s" % side, .044, .146,
			lock_center - Vector3.UP * .013, STEEL).material_override = rail_cap_finish
		_box(lock, "Forged lock shoulder", Vector3(.093, .101, .12),
			Vector3(-side * .024, .044, 0), FRAME).material_override = chassis_coat
		var jaw := _box(lock, "Forged lock jaw", Vector3(.173, .043, .117),
			Vector3(-side * .126, .099, 0), STEEL)
		_round_lift_panel(jaw, .012)
		jaw.material_override = rail_cap_finish
		lock.rotation.y = side * PI * .5
		var protection_x: float = side * 1.14
		for height in [.50, .78]:
			var guard := _box(parent, "Aluminium side guard %s %s" % [side, height], Vector3(.10, .09, 2.25),
				Vector3(protection_x, height, -.37), STEEL)
			_round_lift_panel(guard, .027)
			guard.material_override = guard_finish
		for z in [-1.34, .62]:
			_box(parent, "Side guard stanchion", Vector3(.10, .42, .102),
				Vector3(protection_x, .64, z), FRAME).material_override = chassis_coat
			_box(parent, "Side guard chassis mount", Vector3(.57, .086, .106),
				Vector3(side * .863, .70, z), FRAME).material_override = chassis_coat
		_box(parent, "Side guard amber marker", Vector3(.025, .062, .135), Vector3(side * 1.20, .79, .58), AMBER)
	var frame := _pivot(parent, "Hooklift rear hinge", Vector3(0, 1.17, 3.78))
	_cylinder(frame, "Hooklift pivot pin", .116, .71, Vector3.ZERO, STEEL, Vector3.RIGHT)
	var arm := _pivot(frame, "Hooklift arm hinge", Vector3(0, .04, -1.62))
	_beam(frame, "Tilting subframe", Vector3.ZERO, arm.position, .38, .20, FRAME)
	_beam(arm, "Sliding hook arm", Vector3.ZERO, Vector3(0, .04, -4.11), .28, .22, FRAME)
	_beam(arm, "Hook upright", Vector3(0, .04, -4.11), Vector3(0, .79, -4.11), .24, .20, FRAME)
	_beam(arm, "Hook nose", Vector3(0, .79, -4.11), Vector3(0, .79, -3.86), .17, .14, YELLOW)
	_beam(arm, "Raised hook tip", Vector3(0, .79, -3.86), Vector3(0, .92, -3.86), .17, .13, YELLOW)
	_pivot(arm, "Hook throat", Vector3(0, .83, -3.94))
	_build_container_hydraulics(parent, frame)


func _build_container_side_equipment(truck: Node3D, chassis: StandardMaterial3D,
		aluminium: StandardMaterial3D) -> void:
	var tank := _pivot(truck, "Chassis hydraulic reservoir", Vector3(.84, .662, -.42))
	var shell := _box(tank, "Welded oil tank shell", Vector3(.434, .484, 1.31),
		Vector3.ZERO, STEEL)
	_round_lift_panel(shell, .087)
	shell.material_override = aluminium
	for z in [-.40, .40]:
		var strap := _box(tank, "Rubber lined tank strap", Vector3(.456, .501, .062),
			Vector3(0, 0, z), FRAME)
		_round_lift_panel(strap, .029)
		strap.material_override = chassis
		_box(tank, "Chassis saddle", Vector3(.466, .091, .105),
			Vector3(-.082, -.233, z), FRAME).material_override = chassis
		_box(tank, "Tank saddle rail cleat", Vector3(.105, .238, .106),
			Vector3(-.263, -.131, z), FRAME).material_override = chassis
	var neck := Vector3(.105, .256, -.405)
	_cylinder(tank, "Filler neck", .052, .064, neck, STEEL).material_override = aluminium
	_cylinder(tank, "Knurled filler cap", .062, .032, neck + Vector3.UP * .036, TIRE)
	var sight := _box(tank, "Oil level sight glass", Vector3(.022, .124, .041),
		Vector3(.217, .054, .235), GLASS)
	_round_lift_panel(sight, .010)
	_box(sight, "Oil level indication", Vector3(.007, .063, .023),
		Vector3(.011, -.020, 0), AMBER)
	_cylinder(tank, "Return filter cover", .077, .035, Vector3(-.07, .249, .18), FRAME)
	var locker := _pivot(truck, "Chassis tool locker", Vector3(-.836, .662, -.36))
	var case_shell := _box(locker, "Welded locker case", Vector3(.440, .425, 1.22),
		Vector3.ZERO, FRAME)
	_round_lift_panel(case_shell, .051)
	case_shell.material_override = chassis
	var seal := _box(locker, "Rubber door seal", Vector3(.031, .375, 1.163),
		Vector3(-.209, 0, 0), TIRE)
	_round_lift_panel(seal, .014)
	var door := _box(locker, "Pressed aluminium locker door", Vector3(.046, .350, 1.135),
		Vector3(-.229, 0, 0), STEEL)
	_round_lift_panel(door, .022)
	door.material_override = aluminium
	for z in [-.40, .40]:
		_box(locker, "Locker chassis bracket", Vector3(.426, .091, .102),
			Vector3(.086, -.198, z), FRAME).material_override = chassis
		_box(locker, "Locker bracket rail cleat", Vector3(.104, .202, .106),
			Vector3(.261, -.118, z), FRAME).material_override = chassis
		_cylinder(locker, "Locker hinge barrel", .024, .142,
			Vector3(-.220, -.179, z), STEEL, Vector3.BACK).material_override = aluminium
	for z in [-.32, .32]:
		var latch := _box(locker, "Recessed paddle latch", Vector3(.023, .10, .145),
			Vector3(-.25, .048, z), TIRE)
		_round_lift_panel(latch, .011)
		_box(latch, "Paddle grip", Vector3(.008, .041, .093),
			Vector3(-.012, .008, 0), STEEL).material_override = aluminium


func _build_container_rear(truck: Node3D, chassis: StandardMaterial3D, steel: StandardMaterial3D) -> void:
	var tail := _pivot(truck, "Container rear protection", Vector3(0, 0, 4.22))
	var beam := _box(tail, "Rear underrun crossmember", Vector3(2.22, .17, .18),
		Vector3(0, .51, .045), FRAME)
	_round_lift_panel(beam, .047)
	beam.material_override = chassis
	_box(tail, "Rear chassis tie member", Vector3(1.20, .14, .16),
		Vector3(0, .825, -.121), FRAME).material_override = chassis
	for side in [-1, 1]:
		var suffix := " %s" % side
		_beam(tail, "Underrun brace" + suffix, Vector3(side * .53, .51, .018),
			Vector3(side * .53, .744, -.31), .135, .125, FRAME).material_override = chassis
		_box(tail, "Rear lamp carrier" + suffix, Vector3(.43, .082, .145),
			Vector3(side * .723, .775, -.097), FRAME).material_override = chassis
		var pod := _pivot(tail, "Rear combination lamp" + suffix, Vector3(side * .880, .75, .04))
		var housing := _box(pod, "Gasketed lamp housing", Vector3(.416, .17, .139),
			Vector3.ZERO, TIRE)
		_round_lift_panel(housing, .031)
		for index in 4:
			var size := Vector3(.073, .097, .019)
			var tint: Color = [Color("#dce6e9"), Color("#921a23"), Color("#a71b20"), Color("#cc7d20")][index]
			var label: String = ["Reversing lens", "Tail lamp brake lens", "Tail lamp position lens", "Rear indicator lens"][index]
			var glass := _box(pod, label, size, Vector3(side * ((index - 1.5) * .083), 0, .072), tint)
			_round_lift_panel(glass, .008)
			var lens: StandardMaterial3D = city._material(tint, .26)
			if index in [1, 2]:
				lens.resource_name = "Tail lamp"
			glass.mesh.surface_set_material(0, lens)
			glass.material_override = null
		for end in [-1, 1]:
			_cylinder(pod, "Lamp face screw", .010, .013, Vector3(end * .181, 0, .067),
				STEEL, Vector3.BACK).material_override = steel
		var reflector := _box(tail, "Underrun reflector" + suffix, Vector3(.192, .053, .012),
			Vector3(side * .939, .51, .136), RED)
		_round_lift_panel(reflector, .005)


const CONTAINER_RAM_BARREL := 1.04


func _build_container_hydraulics(truck: Node3D, frame: Node3D) -> void:
	for side in [-1, 1]:
		var suffix := " %s" % side
		var base := Vector3(side * .32, .57, 2.32)
		var pin := Vector3(side * .32, -.03, -.50)
		var cylinder := _pivot(truck, "Hooklift cylinder" + suffix, base)
		var rod_pin := _pivot(frame, "Hooklift rod pin" + suffix, pin)
		_box(truck, "Hooklift fixed clevis" + suffix, Vector3(.21, .22, .23), base + Vector3.DOWN * .063, FRAME)
		_cylinder(truck, "Hooklift base pin" + suffix, .055, .23, base, STEEL, Vector3.RIGHT)
		_box(frame, "Hooklift tilting clevis" + suffix, Vector3(.22, .18, .24),
			Vector3(side * .255, -.018, pin.z), FRAME)
		_cylinder(rod_pin, "Hooklift rod eye", .059, .143, Vector3.ZERO, FRAME, Vector3.RIGHT)
		_cylinder(rod_pin, "Hooklift upper pin", .036, .233, Vector3.ZERO, STEEL, Vector3.RIGHT)
		_cylinder(cylinder, "Fixed hydraulic barrel", .082, CONTAINER_RAM_BARREL,
			Vector3.BACK * (CONTAINER_RAM_BARREL * .5), FRAME, Vector3.BACK)
		_cylinder(cylinder, "Hydraulic gland", .092, .061,
			Vector3.BACK * CONTAINER_RAM_BARREL, STEEL, Vector3.BACK)
		var rod := _cylinder(cylinder, "Telescoping rod", .042, 1.0, Vector3.ZERO, STEEL, Vector3.BACK)
		rod.material_override = city._material(Color("#aebfc7"), .20).duplicate()
		(rod.material_override as StandardMaterial3D).metallic = .85
		var port := Vector3(side * .087, 0, .39)
		_cylinder(cylinder, "Cylinder hose ferrule", .027, .070, port, STEEL, Vector3.RIGHT)
		var feed := Vector3(side * .15, 0, 0)
		_lift_hose(cylinder, feed, feed + Vector3.BACK * .17,
			port + Vector3.RIGHT * side * .15, port)
	pose_container_hydraulics(truck)


static func pose_container_hydraulics(truck: Node3D) -> void:
	var frame := truck.get_node("Hooklift rear hinge") as Node3D
	for side in [-1, 1]:
		var suffix := " %s" % side
		var cylinder := truck.get_node("Hooklift cylinder" + suffix) as Node3D
		var pin := frame.get_node("Hooklift rod pin" + suffix) as Node3D
		var travel := (frame.transform * pin.position) - cylinder.position
		cylinder.basis = Basis.looking_at(travel, Vector3.UP, true)
		var rod := cylinder.get_node("Telescoping rod") as MeshInstance3D
		var end := travel.length()
		var start := CONTAINER_RAM_BARREL - .025
		rod.position.z = (start + end) * .5
		rod.scale.y = end - start


func _fit_container_front(parent: Node3D, cab: Node3D, tint: Color) -> void:
	_fit_lift_lower_body(parent, cab, tint, true)
	for mesh: MeshInstance3D in cab.find_children("*", "MeshInstance3D", false, false):
		var label := String(mesh.name)
		if label.begins_with("Headlamp lens") or label.begins_with("Corner indicator") \
				or label.begins_with("Grille slat") or label.begins_with("Running light strip") or label == "Recessed grille":
			mesh.hide()
	var grille := _pivot(cab, "Container upper grille", Vector3(0, .395, -1.102))
	var surround := _box(grille, "Upper grille surround", Vector3(1.49, .297, .092),
		Vector3(0, 0, -.014), FRAME)
	_round_lift_panel(surround, .038)
	var inlet := _box(grille, "Upper radiator recess", Vector3(1.35, .211, .025),
		Vector3(0, -.005, -.062), Color("#1b2024"))
	_round_lift_panel(inlet, .012)
	for index in 30:
		_box(grille, "Recessed radiator fin", Vector3(.012, .196, .017),
			Vector3((index - 14.5) * .043, -.005, -.078), Color("#323a40"))
	for index in 3:
		var bar := _box(grille, "Swept grille crossbar", Vector3(1.38, .032, .046),
			Vector3(0, (index - 1) * .069, -.104), FRAME)
		_round_lift_panel(bar, .014)
		_box(bar, "Satin leading edge", Vector3(1.277, .008, .004),
			Vector3(0, .005, -.024), Color("#879196"))
	for side in [-1, 1]:
		var bezel := cab.get_node("Headlamp bezel %s" % side) as MeshInstance3D
		_round_lift_panel(bezel, .031)
		_build_lift_headlamp(cab, side)


func _fit_container_cab_shell(parent: Node3D, cab: Node3D, tint: Color) -> void:
	_fit_lift_glazing(cab, tint)
	_fit_lift_door_equipment(cab)
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	roof.position = Vector3.ZERO
	roof.mesh = _container_cab_crown()
	roof.material_override = city._material(tint, .46, false, "paint")
	cab.get_node("Rear cab shell").free()
	var skirt := _box(cab, "Cab rear lower closure", Vector3(2.24, .51, .143),
		Vector3(0, .35, .944), tint)
	_round_lift_panel(skirt, .061)
	skirt.material_override = roof.material_override
	var liner := _box(cab, "Rear cab fabric trim", Vector3(2.13, 1.14, .046),
		Vector3(0, .686, .841), FRAME)
	_round_lift_panel(liner, .020)
	liner.material_override = city._material(Color("#686c6c"), .94, false, "weave")
	var visor := _box(cab, "Rounded windscreen visor", Vector3(2.12, .105, .229),
		Vector3(0, 1.411, -.919), FRAME)
	_round_lift_panel(visor, .044)
	visor.rotation.x = .18
	for side in [-1, 1]:
		var suffix := " %s" % side
		var b_pillar := cab.get_node("B pillar" + suffix) as MeshInstance3D
		_round_lift_panel(b_pillar, .032)
		b_pillar.material_override = roof.material_override
		var bracket := _box(cab, "Visor end mount" + suffix, Vector3(.087, .108, .169),
			Vector3(side * 1.005, 1.42, -.842), tint)
		_round_lift_panel(bracket, .037)
	for beacon: Node3D in parent.find_children("Amber warning beacon*", "Node3D", false, false):
		beacon.position.y = cab.position.y + roof.get_aabb().end.y


func _container_cab_crown() -> ArrayMesh:
	# A folded cross-section carries the roof around the rear corner into the back wall.
	# Profile coordinates are longitudinal distance and height in cab space.
	var profile := PackedVector2Array([
		Vector2(-.88, 1.409), Vector2(-.85, 1.49), Vector2(-.77, 1.565),
		Vector2(-.63, 1.608), Vector2(-.46, 1.62), Vector2(.51, 1.62),
		Vector2(.68, 1.605), Vector2(.82, 1.561), Vector2(.924, 1.493),
		Vector2(.981, 1.402), Vector2(1.015, 1.274), Vector2(1.015, .57),
		Vector2(.86, .57), Vector2(.86, 1.245), Vector2(.815, 1.323),
		Vector2(.75, 1.36), Vector2(-.76, 1.36), Vector2(-.85, 1.374),
	])
	var widths := [-1.14, -1.11, -1.05, -.96, .96, 1.05, 1.11, 1.14]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for strip in range(widths.size() - 1):
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			for corner in [Vector2i(0, edge), Vector2i(1, edge), Vector2i(1, next),
					Vector2i(0, edge), Vector2i(1, next), Vector2i(0, next)]:
				var x: float = widths[strip + corner.x]
				var point := profile[corner.y]
				surface.set_uv(Vector2(x, point.x + point.y))
				surface.add_vertex(_container_crown_vertex(x, point))
	var cap := Geometry2D.triangulate_polygon(profile)
	for side in [-1, 1]:
		surface.set_smooth_group(-1)
		for index in range(0, cap.size(), 3):
			for corner in ([0, 1, 2] if side > 0 else [0, 2, 1]):
				var point := profile[cap[index + corner]]
				surface.set_uv(point)
				surface.add_vertex(_container_crown_vertex(side * 1.14, point))
	surface.index()
	surface.generate_normals()
	return surface.commit()


func _container_crown_vertex(x: float, point: Vector2) -> Vector3:
	var edge := smoothstep(.96, 1.14, absf(x))
	var roof := smoothstep(1.36, 1.60, point.y)
	var rear := smoothstep(.70, 1.015, point.x)
	return Vector3(x, point.y - .068 * roof * edge, point.x - .065 * rear * edge)


func _build_container_instruments(parent: Node3D) -> void:
	var cluster := _pivot(parent, "Container instrument panel", Vector3(-.53, 1.64, -3.99))
	var mount := _box(cluster, "Instrument housing saddle", Vector3(.43, .047, .17),
		Vector3(0, -.111, -.060), FRAME)
	_round_lift_panel(mount, .018)
	var hood := _box(cluster, "Moulded instrument hood", Vector3(.552, .224, .155),
		Vector3(0, .003, -.030), FRAME)
	_round_lift_panel(hood, .047)
	var face := _box(cluster, "Recessed dial panel", Vector3(.492, .177, .031),
		Vector3(0, .006, .043), Color("#1b2328"))
	_round_lift_panel(face, .014)
	_box(cluster, "Speed display glass", Vector3(.143, .057, .008), Vector3(0, .049, .066), Color("#25383c"))
	var readout := Label3D.new()
	readout.name = "Container dashboard speed"
	readout.position = Vector3(0, .049, .071)
	readout.pixel_size = .00105
	readout.font_size = 27
	readout.outline_size = 0
	readout.modulate = Color("#d7f0ed")
	readout.text = city.tr("%d km/h") % 0
	cluster.add_child(readout)
	for side in [-1, 1]:
		var gauge := _pivot(cluster, "Speed gauge" if side < 0 else "Engine gauge",
			Vector3(side * .150, -.004, .064))
		_cylinder(gauge, "Instrument bezel", .067, .015, Vector3.ZERO, Color("#6a7479"), Vector3.BACK)
		_cylinder(gauge, "Matte dial", .061, .016, Vector3(0, 0, .004), Color("#181e23"), Vector3.BACK)
		for index in 11:
			var angle := lerpf(deg_to_rad(126), deg_to_rad(-126), index / 10.0)
			var radial := Vector2.UP.rotated(-angle)
			var tick := _box(gauge, "Dial scale tick", Vector3(.0026, .010 if index % 5 == 0 else .006, .002),
				Vector3(radial.x * .051, -radial.y * .051, .014), Color("#d0dad7"))
			tick.rotation.z = angle
		var pointer := _pivot(gauge, "Needle pivot", Vector3(0, 0, .018))
		pointer.rotation.z = deg_to_rad(126)
		_box(pointer, "Dial needle", Vector3(.0036, .046, .003), Vector3(0, .018, 0), Color("#f27954"))
		_cylinder(gauge, "Needle hub", .007, .005, Vector3(0, 0, .021), FRAME, Vector3.BACK)
	for index in 3:
		_box(cluster, "Recessed status window", Vector3(.018, .008, .004),
			Vector3((index - 1) * .029, -.023, .063), Color("#436760"))


func _container_plate_finish(tint: Color, wear: float, is_floor := false) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://environment/container_steel.gdshader")
	material.set_shader_parameter("paint", tint)
	material.set_shader_parameter("wear", wear)
	material.set_shader_parameter("floor_plate", is_floor)
	return material


static func pose_container_locks(model: Node3D, closure: float) -> void:
	for side in [-1, 1]:
		var lock := model.get_node("Transport lock pivot %s" % side) as Node3D
		lock.rotation.y = side * lerpf(PI * .5, 0.0, closure)


func build_rolloff_container(parent: Node3D, tint: Color) -> Node3D:
	var container := _pivot(parent, "Roll-off container", Vector3.ZERO)
	var sheet_finish := _container_plate_finish(tint, .68)
	var floor_finish := _container_plate_finish(Color("#67574d"), .96, true)
	var formed_finish: StandardMaterial3D = city._material(tint.darkened(.19), .68, false, "paint")
	formed_finish.metallic = .32
	var runner_finish: StandardMaterial3D = city._material(Color("#3c4246"), .65, false, "brushed")
	runner_finish.metallic = .55
	var polished_steel: StandardMaterial3D = city._material(Color("#a2adb2"), .43, false, "brushed")
	polished_steel.metallic = .70
	var floor := _box(container, "Welded steel floor", Vector3(2.26, .032, 5.48), Vector3(0, .254, 0), tint)
	floor.material_override = floor_finish
	# Place the channels above the working surfaces of the runners and lock keepers.
	for index in 12:
		var z := (index - 5.5) * .46
		var channel := _pivot(container, "Floor crossmember %d" % (index + 1), Vector3(0, 0, z))
		_box(channel, "Channel web", Vector3(2.17, .082, .019),
			Vector3(0, .205, -.027), tint).material_override = formed_finish
		_box(channel, "Lower channel flange", Vector3(2.17, .018, .075),
			Vector3(0, .174, 0), tint).material_override = formed_finish
		_box(channel, "Upper channel flange", Vector3(2.17, .018, .075),
			Vector3(0, .237, 0), tint).material_override = formed_finish
	for side in [-1, 1]:
		var suffix := " %s" % side
		var x: float = side * 1.11
		var sill := _box(container, "Welded lower sill" + suffix,
			Vector3(.098, .103, 5.48), Vector3(x, .205, 0), tint)
		_round_lift_panel(sill, .012)
		sill.material_override = formed_finish
		var panel := _box(container, "Steel side panel" + suffix,
			Vector3(.075, 1.57, 5.43), Vector3(x, 1.02, 0), tint)
		panel.material_override = sheet_finish
		for index in 8:
			var z := -2.61 + index * .745
			var rib := _box(container, "Pressed reinforcing rib",
				Vector3(.094, 1.57, .091), Vector3(side * 1.163, 1.02, z), tint)
			_round_lift_panel(rib, .024)
			rib.material_override = formed_finish
		var rim := _box(container, "Box section top rim" + suffix,
			Vector3(.135, .12, 5.55), Vector3(x, 1.845, 0), tint)
		_round_lift_panel(rim, .027)
		rim.material_override = formed_finish
		var runner := _box(container, "Container runner" + suffix,
			Vector3(.15, .16, 5.52), Vector3(side * .53, CONTAINER_RUNNER_BOTTOM + .08, 0), FRAME)
		runner.material_override = runner_finish
		var keeper := _box(container, "Transport lock keeper" + suffix,
			Vector3(.146, .055, .197), Vector3(side * .664, .068, .91), FRAME)
		_round_lift_panel(keeper, .012)
		keeper.material_override = runner_finish
		_cylinder(container, "Container landing roller" + suffix, .12, .24,
			Vector3(side * .53, .12, 2.60), FRAME, Vector3.RIGHT).material_override = runner_finish
		var door := _box(container, "Rear door leaf" + suffix,
			Vector3(1.09, 1.57, .08), Vector3(side * .553, 1.02, 2.70), tint)
		door.material_override = sheet_finish
		_cylinder(container, "Rear door locking rod" + suffix, .022, 1.39,
			Vector3(side * .32, 1.04, 2.77), STEEL).material_override = polished_steel
		var latch := _box(container, "Door latch handle" + suffix, Vector3(.18, .05, .047),
			Vector3(side * .25, .75, 2.78), FRAME)
		_round_lift_panel(latch, .017)
		latch.material_override = runner_finish
		for y in [.49, 1.54]:
			var tab := _box(container, "Welded hinge mounting plate", Vector3(.162, .145, .029),
				Vector3(side * 1.073, y, 2.753), tint)
			_round_lift_panel(tab, .013)
			tab.material_override = formed_finish
			_cylinder(container, "Rear door hinge barrel", .047, .17,
				Vector3(x, y, 2.77), FRAME).material_override = runner_finish
		var seam := _box(container, "Lower interior weld seam", Vector3(.024, .023, 5.35),
			Vector3(side * 1.06, .272, 0), tint)
		_round_lift_panel(seam, .008)
		seam.material_override = floor_finish
	var bulkhead := _box(container, "Front headboard", Vector3(2.25, 1.63, .09), Vector3(0, 1.01, -2.70), tint)
	bulkhead.material_override = sheet_finish
	_box(container, "Hook receiver reinforcement", Vector3(.53, .70, .12),
		Vector3(0, .82, -2.76), FRAME).material_override = runner_finish
	for side in [-1, 1]:
		_box(container, "Hook receiver cheek", Vector3(.10, .24, .21),
			Vector3(side * .18, .82, -2.86), STEEL).material_override = runner_finish
	_cylinder(container, "Hook pickup bar", .045, .36, Vector3(0, .83, -2.95),
		STEEL, Vector3.RIGHT).material_override = polished_steel
	return container


func build_timber_truck(parent: Node3D) -> void:
	_carrier(parent,Color("#345758"),[-3.05,1.57,2.77],4.22,true)
	_build_work_truck_cockpit(parent)
	_box(parent,"Timber bed",Vector3(2.25,.18,6.1),Vector3(0,1.14,1.12),FRAME)
	_box(parent,"Headboard",Vector3(2.16,1.08,.14),Vector3(0,1.72,-1.78),STEEL)
	for z in [-1.34,.66,2.66,3.8]:
		_box(parent,"Log bunk",Vector3(2.33,.16,.25),Vector3(0,1.31,z),STEEL)
		for side in [-1,1]:
			_beam(parent,"Bunk stake",Vector3(side*1.03,1.28,z),Vector3(side*1.09,2.65,z),.13,.14,FRAME)
	var end_grain := ShaderMaterial.new()
	end_grain.shader = preload("res://environment/timber_end_grain.gdshader")
	for layer in range(2):
		for log in range(4-layer):
			var x := (log-(3.0-layer)*.5)*.49
			var z := .91 + .09 * (log % 2)
			var radius := .23 + .012*(log%3)
			var length := 4.65 + float((log+layer*2)%4)*.073
			var stock := _pivot(parent, "Timber stock %d %d" % [layer, log], Vector3(x,1.54+layer*.40,z))
			var bark := _cylinder(stock, "Bark", radius, length, Vector3.ZERO, Color("#795237"), Vector3.BACK)
			bark.material_override = preload("res://environment/bark.tres")
			bark.rotate_object_local(Vector3.UP, log*1.17+layer*.59)
			for side in [-1,1]:
				var cut := _cylinder(stock, "Cut end %s" % side, radius*.91,.018,
					Vector3(0,0,side*(length*.5+.002)), WHITE, Vector3.BACK)
				cut.material_override = end_grain
	_outriggers(parent,3.70,1.47)
	var crane := _pivot(parent,"Crane slew pivot",Vector3(0,1.32,4.02))
	_cylinder(crane,"Slew ring",.32,.19,Vector3.ZERO,FRAME)
	_box(crane,"Pedestal",Vector3(.39,.90,.38),Vector3(0,.43,0),RED)
	var shoulder := Vector3(0,.77,0)
	var elbow := Vector3(.15,2.02,-.94)
	var tip := Vector3(.15,1.64,-2.36)
	var main_joint := _pivot(crane, "Main crane hinge", shoulder)
	var knuckle := _pivot(main_joint, "Knuckle hinge", elbow - shoulder)
	_beam(main_joint, "Main crane boom", Vector3.ZERO, elbow - shoulder, .26,.27,RED)
	_cylinder(main_joint, "Main hinge pin", .115, .34, Vector3.ZERO, STEEL, Vector3.RIGHT)
	_beam(knuckle, "Knuckle boom", Vector3.ZERO, tip - elbow, .20,.18,RED)
	_cylinder(knuckle, "Knuckle hinge pin", .089, .29, Vector3.ZERO, STEEL, Vector3.RIGHT)
	_shaft(crane,"Lift ram",Vector3(.22,.53,-.01),Vector3(.28,1.58,-.61),.065,STEEL)
	var grapple := _pivot(knuckle, "Grapple rotator", tip - elbow)
	_cylinder(grapple,"Rotator",.13,.19,Vector3.ZERO,FRAME)
	for side in [-1,1]:
		var jaw := _pivot(grapple,"Grip jaw hinge left" if side < 0 else "Grip jaw hinge right",Vector3(side*.09,-.09,0))
		_beam(jaw,"Grapple tine",Vector3.ZERO,Vector3(side*.25,-.28,0),.09,.12,YELLOW)
		_beam(jaw,"Tine hook",Vector3(side*.25,-.28,0),Vector3(side*.13,-.43,0),.09,.12,YELLOW)

func build_pump_truck(parent: Node3D) -> void:
	_carrier(parent, WHITE,[-3.1,-.72,1.62,2.85],4.45,true,2)
	_build_work_truck_cockpit(parent)
	_box(parent,"Pump deck",Vector3(2.26,.15,6.15),Vector3(0,1.18,1.25),STEEL)
	_box(parent,"Hydraulic cabinet",Vector3(1.82,.70,2.2),Vector3(0,1.57,1.9),Color("#b9c9cc"))
	_outriggers(parent,-1.56,1.8,true)
	_outriggers(parent,3.08,1.67,true)
	var hopper := _pivot(parent,"Rear concrete inlet",Vector3(0,1.31,4.02))
	_box(hopper,"Hopper basin",Vector3(1.55,.18,.96),Vector3.ZERO,FRAME)
	for side in [-1,1]:
		_box(hopper,"Hopper cheek",Vector3(.12,.34,.92),Vector3(side*.72,.22,0),STEEL)
		_box(hopper,"Hopper lip",Vector3(1.49,.33,.09),Vector3(0,.22,side*.44),STEEL)
	for x in range(-5,6):
		_box(hopper,"Inlet grating",Vector3(.023,.055,.86),Vector3(x*.126,.38,0),FRAME)
	var turret := _pivot(parent,"Pump boom turret",Vector3(0,1.41,-1.26))
	_cylinder(turret,"Slew bearing",.49,.26,Vector3.ZERO,FRAME)
	var joints := [Vector3(0,.14,0), Vector3(0,3.01,2.60), Vector3(0,3.75,4.87),
		Vector3(0,3.60,6.41), Vector3(0,2.24,6.65)]
	var previous_joint := turret
	var previous_origin := Vector3.ZERO
	var folded_pitch := [.24, PI-.20, .12, PI-.14]
	var bend := 0.0
	for i in range(1, joints.size()):
		var start: Vector3 = joints[i-1]
		var end: Vector3 = joints[i]
		var span := end - start
		var joint := _pivot(previous_joint, "Boom hinge %d" % i, start - previous_origin)
		_beam(joint, "Box section", Vector3.ZERO, span, .30-i*.036, .34-i*.034, RED)
		_shaft(joint, "Delivery pipe", Vector3(.20,0,0), span + Vector3(.20,0,0), .057, STEEL)
		_cylinder(joint, "Hinge pin", .13, .34, Vector3.ZERO, FRAME, Vector3.RIGHT)
		joint.rotation.x = atan2(span.y, span.z) - folded_pitch[i-1] - bend
		bend += joint.rotation.x
		previous_joint = joint
		previous_origin = start
	var ram_base := Vector3(-.26,.20,.63)
	var first_hinge := turret.get_node("Boom hinge 1") as Node3D
	var ram_pin := first_hinge.transform * Vector3(-.26,1.38,1.27)
	var gland := ram_base.lerp(ram_pin,.62)
	_box(turret, "Lift cylinder mounting bracket", Vector3(.38,.28,.66), Vector3(-.16,.11,.39), FRAME)
	_shaft(turret, "Boom lift cylinder", ram_base, gland,.106, STEEL)
	_shaft(turret, "Boom lift piston", gland, ram_pin,.061, STEEL)
	_cylinder(turret, "Lift cylinder pin", .128,.12, ram_base, FRAME, Vector3.RIGHT)
	_cylinder(turret, "Lift piston pin", .10,.29,ram_pin,FRAME,Vector3.RIGHT)
	var hose_mount: Vector3 = joints.back() - previous_origin + Vector3.RIGHT * .20
	var hose := _pivot(previous_joint, "End hose pivot", hose_mount)
	hose.rotation.x = PI * .5 - bend
	_shaft(hose, "End hose", Vector3.ZERO, Vector3.DOWN * 1.25, .071, TIRE)

func build_snow_blower(parent: Node3D) -> void:
	var orange := Color("#df761e")
	_box(parent,"Blower chassis",Vector3(1.77,.35,3.56),Vector3(0,.64,.26),FRAME)
	var cab := _cab(parent,-.71,.96,1.86,1.70,orange,0.0,true,true)
	_build_blower_controls(cab)
	for side in [-1,1]:
		_warning_beacon(parent, Vector3(side*.69,2.49,-.50))
	_box(parent,"Power pack",Vector3(1.79,1.14,1.88),Vector3(0,1.32,1.02),orange)
	_box(parent,"Radiator grille",Vector3(1.32,.65,.06),Vector3(0,1.35,1.98),FRAME)
	for side in [-1,1]:
		var knuckle := _pivot(parent, "Front steering knuckle %s" % side, Vector3(side*.80,.55,-1.16))
		_wheel(knuckle, Vector3.ZERO, .55, side)
		_wheel(parent, Vector3(side*.80,.55,1.34), .55, side)
	var head := _pivot(parent,"Blower head",Vector3(0,0,-2.07))
	_box(head,"Rotor backplate",Vector3(2.34,1.09,.16),Vector3(0,.59,.22),orange)
	for side in [-1,1]:
		_box(head,"Intake cheek",Vector3(.12,1.11,.75),Vector3(side*1.12,.60,-.03),orange)
	_box(head,"Intake cutting edge",Vector3(2.34,.097,.40),Vector3(0,.077,-.13),STEEL)
	var auger := _pivot(head,"Cutter auger pivot",Vector3(0,.47,-.15))
	_cylinder(auger,"Auger shaft",.13,2.07,Vector3.ZERO,STEEL,Vector3.RIGHT)
	_auger_flight(auger, "Left helical flight", -1.0)
	_auger_flight(auger, "Right helical flight", 1.0)
	_box(auger, "Central feed paddle", Vector3(.20,.61,.082), Vector3.ZERO, STEEL)
	var chute := _pivot(head,"Swivel chute",Vector3(.26,1.14,.16))
	chute.rotation.y = -PI*.4
	_cylinder(chute,"Chute turntable",.31,.16,Vector3.ZERO,FRAME)
	_shaft(chute,"Discharge column",Vector3.ZERO,Vector3(0,1.37,0),.19,orange)
	_beam(chute,"Deflector hood",Vector3(0,1.21,0),Vector3(0,1.64,-.59),.42,.34,orange)
	_box(chute,"Discharge opening",Vector3(.31,.22,.036),Vector3(0,1.63,-.61),FRAME)

func fit_blower_discharge(chute: Node3D) -> CPUParticles3D:
	var flakes := SphereMesh.new()
	flakes.radius = .046
	flakes.height = .082
	flakes.radial_segments = 5
	flakes.rings = 2
	flakes.material = city._material(Color("#e1e9ed"), .94)
	var spray := CPUParticles3D.new()
	spray.name = "Blown snow"
	spray.emitting = false
	spray.mesh = flakes
	spray.amount = 190
	spray.lifetime = .95
	spray.position = Vector3(0,1.63,-.64)
	spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	spray.emission_box_extents = Vector3(.10,.07,.02)
	spray.direction = Vector3(0,.35,-1)
	spray.spread = 11.0
	spray.initial_velocity_min = 4.2
	spray.initial_velocity_max = 6.1
	spray.gravity = Vector3.DOWN * 9.8
	spray.scale_amount_min = .38
	spray.scale_amount_max = 1.15
	chute.add_child(spray)
	return spray

func _build_blower_controls(cab: Node3D) -> void:
	var seat := _pivot(cab, "Operator seat", Vector3(-.25,.13,.21))
	_box(seat, "Seat floor mount", Vector3(.26,.21,.28), Vector3(0,.065,0), STEEL)
	_box(seat, "Seat cushion", Vector3(.41,.104,.38), Vector3(0,.222,0), FRAME)
	var back := _box(seat, "Seat backrest", Vector3(.41,.47,.084), Vector3(0,.421,.18), FRAME)
	back.rotation.x = .13
	_box(cab, "Dashboard", Vector3(1.40,.12,.27), Vector3(0,.71,-.54), FRAME)
	var column_base := Vector3(-.25,.64,-.51)
	var wheel_center := Vector3(-.25,.94,-.34)
	_shaft(cab, "Steering column", column_base, wheel_center,.046,FRAME)
	var steering := _pivot(cab, "Steering wheel", wheel_center)
	steering.rotation.x = .72
	var rim := MeshInstance3D.new()
	rim.name = "Steering wheel rim"
	var torus := TorusMesh.new()
	torus.inner_radius = .129
	torus.outer_radius = .159
	torus.rings = 24
	torus.ring_segments = 8
	rim.mesh = torus
	rim.material_override = city._material(TIRE)
	steering.add_child(rim)
	_cylinder(steering, "Steering boss", .049,.037,Vector3.ZERO,FRAME)
	for spoke in range(3):
		var angle := TAU*spoke/3.0
		_shaft(steering, "Steering spoke", Vector3.ZERO, Vector3(cos(angle),0,sin(angle))*.14,.018,FRAME)
	var console := _pivot(cab, "Blower control console", Vector3(.42,.79,.05))
	_box(console, "Console base", Vector3(.23,.18,.52), Vector3.ZERO, FRAME)
	_box(console, "Display bezel", Vector3(.18,.12,.035), Vector3(0,.137,-.18), FRAME).rotation.x = .44
	_box(console, "Display glass", Vector3(.152,.091,.012), Vector3(0,.135,-.159), GLASS).rotation.x = .44
	_shaft(console, "Joystick stem", Vector3(0,.09,.04), Vector3(0,.21,.062),.022,STEEL)
	_cylinder(console, "Joystick grip", .032,.061,Vector3(0,.225,.062),TIRE)
	for i in range(3):
		_cylinder(console, "Console button", .019,.016,Vector3((i-1)*.056,.098,.14),AMBER if i == 2 else STEEL)

func _auger_flight(auger: Node3D, label: String, side: float) -> void:
	const STEPS := 42
	const INNER := .17
	const OUTER := .35
	const HALF_THICKNESS := .016
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous := PackedVector3Array()
	for i in range(STEPS + 1):
		var fraction := float(i) / STEPS
		var angle := fraction * TAU * 1.32
		var radial := Vector3(0, cos(angle), sin(angle))
		var section := Vector3.RIGHT * side * lerpf(.12, 1.02, fraction)
		var offset := Vector3.RIGHT * HALF_THICKNESS
		var ring := PackedVector3Array([
			section + radial * INNER - offset, section + radial * OUTER - offset,
			section + radial * OUTER + offset, section + radial * INNER + offset,
		])
		if i == 0:
			var end_cap := ring.duplicate()
			if side < 0: end_cap.reverse()
			surface.add_triangle_fan(end_cap)
		else:
			for edge in range(4):
				var next := (edge + 1) % 4
				var quad := PackedVector3Array([previous[edge], previous[next], ring[next], ring[edge]])
				if side < 0: quad.reverse()
				surface.add_triangle_fan(quad)
		if i == STEPS:
			var end_cap := ring.duplicate()
			if side > 0: end_cap.reverse()
			surface.add_triangle_fan(end_cap)
		if i == 0 or i * 2 == STEPS or i == STEPS:
			_shaft(auger, "Flight support", section, section + radial * (INNER + .038), .028, STEEL)
		previous = ring
	surface.generate_normals()
	var blade := MeshInstance3D.new()
	blade.name = label
	blade.mesh = surface.commit()
	var finish: StandardMaterial3D = city._material(STEEL, .49)
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	blade.material_override = finish
	auger.add_child(blade)

func build_milling_machine(parent: Node3D) -> void:
	_box(parent,"Milling machine frame",Vector3(2.19,.43,4.95),Vector3(0,1.00,.24),FRAME)
	_box(parent,"Engine enclosure",Vector3(2.27,1.18,2.55),Vector3(0,1.72,1.01),WHITE)
	_box(parent,"Operator platform",Vector3(1.92,.17,1.42),Vector3(0,1.55,-.77),STEEL)
	_box(parent,"Sun canopy",Vector3(2.26,.13,1.88),Vector3(0,3.03,-.74),WHITE)
	# Front-only canopy lights; rear work lights must not join the light horn.
	for side in [-1,1]:
		var lamp := _pivot(parent,"Mill forward lamp %s" % side,Vector3(side*.96,2.88,-1.69))
		_box(lamp,"Mill lamp mounting foot",Vector3(.09,.07,.07),Vector3(0,.085,.025),STEEL)
		_box(lamp,"Mill lamp housing",Vector3(.23,.16,.12),Vector3.ZERO,FRAME)
		_box(lamp,"Mill lamp gasket",Vector3(.20,.13,.018),Vector3(0,0,-.061),Color("#181d20"))
		for cell in range(3):
			_box(lamp,"Mill forward lamp LED %s" % cell,Vector3(.048,.089,.012),Vector3((cell-1)*.059,0,-.075),WHITE)
	_build_mill_operator_station(parent)
	for side in [-1,1]:
		_warning_beacon(parent, Vector3(side*.91,3.095,-.05))
	for side in [-1,1]:
		for z in [-1.43,-.05]:
			_box(parent,"Canopy upright",Vector3(.074,1.42,.074),Vector3(side*.93,2.28,z),FRAME)
		for z in [-1.52,1.93]:
			var pod := WorkBeltLoop.new()
			pod.name = "Crawler unit %s %s" % [side, z]
			pod.position = Vector3(side*.89,.3175,z)
			parent.add_child(pod)
			_build_milling_track(pod, side)
		for i in range(6):
			_box(parent,"Engine vent",Vector3(.024,.043,1.70),Vector3(side*1.143,1.50+i*.10,1.02),FRAME)
	_box(parent,"Milling drum hood",Vector3(2.44,.63,1.08),Vector3(0,.69,-.02),YELLOW)
	var cutter := _pivot(parent,"Milling drum spindle",Vector3(0,.35,-.02))
	_cylinder(cutter,"Carbide drum",.30,1.99,Vector3.ZERO,FRAME,Vector3.RIGHT)
	for i in range(25):
		var angle := i*1.88
		_box(cutter,"Milling pick",Vector3(.079,.12,.08),Vector3((i-12)*.075,sin(angle)*.30,cos(angle)*.30),STEEL).rotation.x = -angle
	_build_milling_conveyor(parent)

func _build_milling_conveyor(parent: Node3D) -> void:
	var swivel := _pivot(parent, "Conveyor slew pivot", Vector3(0,1.80,-2.03))
	for side in [-1,1]:
		_beam(parent, "Conveyor pivot support", Vector3(side*.47,1.12,-1.62),
			Vector3(side*.47,1.80,-2.03), .14, .16, FRAME)
	_cylinder(swivel, "Conveyor pivot pin", .10, 1.04, Vector3.ZERO, STEEL, Vector3.RIGHT)
	var span := Vector3(0,1.60,-3.48)
	var length := span.length()
	var conveyor := WorkBeltLoop.new()
	conveyor.name = "Conveyor frame"
	conveyor.position = span*.5
	conveyor.basis = Basis.looking_at(span)
	conveyor.straight_length = length-.264
	conveyor.drum_radius = .117
	conveyor.belt_plane = .039
	conveyor.link_offset = .024
	swivel.add_child(conveyor)
	for side in [-1,1]:
		_box(conveyor, "Conveyor side channel", Vector3(.072,.24,length),
			Vector3(side*.41,.05,0), YELLOW)
		for index in range(5):
			_box(conveyor, "Reinforcement rib", Vector3(.032,.19,.038),
				Vector3(side*.452,.035,(index-2)*.73), FRAME)
	for run in [-1,1]:
		_box(conveyor, "Conveyor rubber belt", Vector3(.755,.032,length-.23),
			Vector3(0,.039+run*.106,0), TIRE)
	for i in range(37):
		conveyor.links.append(_box(conveyor, "Conveyor cleat", Vector3(.71,.035,.056), Vector3.ZERO, FRAME))
	for side in [-1,1]:
		var z: float = side*conveyor.straight_length*.5
		var roller := _pivot(conveyor, "Belt roller %s" % side, Vector3(0,conveyor.belt_plane,z))
		_cylinder(roller, "Belt end drum", conveyor.drum_radius,.755,Vector3.ZERO, TIRE, Vector3.RIGHT)
		_cylinder(roller, "Drum spindle", .039,.95,Vector3.ZERO, STEEL, Vector3.RIGHT)
		conveyor.drums.append(roller)
	conveyor.advance(0.0)
	_cylinder(conveyor, "Conveyor drive motor", .128,.17,
		Vector3(.52,.039,-length*.5+.132), FRAME, Vector3.RIGHT)
	var outlet := _pivot(conveyor, "Discharge hood", Vector3(0,.15,-length*.5))
	_box(outlet, "Discharge hood top", Vector3(.88,.054,.37), Vector3(0,.163,-.09), YELLOW)
	for side in [-1,1]:
		_box(outlet, "Discharge cheek", Vector3(.049,.30,.34), Vector3(side*.411,.019,-.09), FRAME)

func _build_mill_operator_station(parent: Node3D) -> void:
	var station := _pivot(parent, "Milling operator station", Vector3(.26,1.635,-.73))
	_box(station, "Seat pedestal", Vector3(.26,.26,.29), Vector3(0,.13,.20), FRAME)
	_box(station, "Seat cushion", Vector3(.48,.12,.43), Vector3(0,.32,.20), TIRE)
	var back := _box(station, "Seat backrest", Vector3(.45,.50,.092), Vector3(0,.59,.38), TIRE)
	back.rotation.x = .10
	_box(station, "Console post", Vector3(.12,.48,.12), Vector3(0,.24,-.47), STEEL)
	var console := _pivot(station, "Control console", Vector3(0,.50,-.47))
	console.rotation.x = .24
	_box(console, "Console housing", Vector3(.48,.12,.26), Vector3.ZERO, FRAME)
	_box(console, "Recessed display", Vector3(.237,.012,.135), Vector3(-.065,.064,-.018), GLASS)
	_cylinder(console, "Stop button", .035,.025,Vector3(.158,.069,-.055), RED)
	_shaft(console, "Joystick stem", Vector3(.155,.06,.062),Vector3(.155,.17,.082), .018, STEEL)
	_cylinder(console, "Joystick grip", .027,.07,Vector3(.155,.19,.082), TIRE)
	for level in [1.95,2.52]:
		_shaft(parent, "Front safety rail", Vector3(-.93,level,-1.43), Vector3(.93,level,-1.43), .034, STEEL)
		_shaft(parent, "Right safety rail", Vector3(.93,level,-1.43), Vector3(.93,level,-.05), .034, STEEL)
	var ladder := _pivot(parent, "Operator access ladder", Vector3(-1.06,0,-.69))
	for side in [-1,1]:
		_box(ladder, "Ladder stringer", Vector3(.067,1.17,.066), Vector3(0,1.07,side*.23), FRAME)
	for step in range(4):
		var height := .59 + step * .276
		_box(ladder, "Access step", Vector3(.25,.06,.49), Vector3(0,height,0), STEEL)
		for rib in range(3):
			_box(ladder, "Step grip rib", Vector3(.013,.012,.44), Vector3((rib-1)*.067,height+.032,0), FRAME)

func _build_milling_track(pod: WorkBeltLoop, side: float) -> void:
	const END := .61
	const SHOE := Vector3(.47,.055,.119)
	pod.straight_length = 2 * END
	pod.drum_radius = .29
	_box(pod, "Track frame", Vector3(.42,.37,1.22), Vector3.ZERO, FRAME)
	_box(pod, "Height adjustment column", Vector3(.28,.50,.30), Vector3(0,.39,0), STEEL)
	for end in [-1,1]:
		var sprocket := _pivot(pod, "Belt sprocket %s" % end, Vector3(0,0,end*END))
		_cylinder(sprocket, "Track sprocket", .265,.43,Vector3.ZERO,TIRE,Vector3.RIGHT)
		_cylinder(sprocket, "Sprocket hub", .145,.052,Vector3(side*.23,0,0),STEEL,Vector3.RIGHT)
		pod.drums.append(sprocket)
	for i in range(36):
		pod.links.append(_box(pod, "Track shoe", SHOE, Vector3.ZERO, FRAME))
	pod.support_roller_radius = .136
	for index in range(5):
		var roller := _pivot(pod, "Support roller %d" % index, Vector3(side*.215,-.128,(index-2)*.22))
		_cylinder(roller, "Lower support roller", pod.support_roller_radius,.055,Vector3.ZERO,STEEL,Vector3.RIGHT)
		pod.support_rollers.append(roller)
	pod.advance(0.0)

func build_marking_truck(parent: Node3D) -> void:
	var teal := Color("#3d7777")
	_carrier(parent, YELLOW,[-3.07,1.53,2.65],3.87,true)
	_build_work_truck_cockpit(parent)
	_box(parent,"Marking platform",Vector3(2.25,.16,5.48),Vector3(0,1.15,1.11),FRAME)
	_box(parent,"Generator enclosure",Vector3(1.86,1.07,1.53),Vector3(0,1.73,-.60),teal)
	for side in [-1,1]:
		var x: float = side*.60
		_cylinder(parent,"Paint vessel",.48,1.27,Vector3(x,1.87,1.10),WHITE)
		_cylinder(parent,"Tank access cap",.29,.10,Vector3(x,2.54,1.10),STEEL)
		_box(parent,"Tank strap",Vector3(.92,.10,.9),Vector3(x,1.81,1.10),STEEL)
		_beam(parent,"Platform side rail",Vector3(side*1.1,1.9,1.9),Vector3(side*1.1,1.9,3.62),.056,.055,STEEL)
	_box(parent,"Operator seat",Vector3(.47,.14,.48),Vector3(-.44,1.66,2.85),FRAME)
	_box(parent,"Operator backrest",Vector3(.47,.43,.09),Vector3(-.44,1.86,3.11),FRAME)
	var rail_origin := Vector3(.80,.66,3.54)
	_box(parent, "Guide rail housing", Vector3(.90,.20,.25), rail_origin-Vector3.RIGHT*.32, FRAME)
	var arm := _pivot(parent, "Spray carriage slide", rail_origin)
	_box(arm, "Slide beam", Vector3(.89,.095,.15), Vector3(.36,0,0), STEEL)
	var carriage := _pivot(arm, "Spray head carriage", Vector3(.74,0,0))
	_box(carriage, "Carriage casting", Vector3(.31,.14,.42), Vector3.ZERO, FRAME)
	_box(carriage, "Height adjustment bracket", Vector3(.14,.28,.13), Vector3(0,-.17,0), STEEL)
	_box(carriage, "Spray shield", Vector3(.42,.095,.58), Vector3(0,-.24,0), YELLOW)
	for x in [-.12,.12]:
		_cylinder(carriage, "Paint nozzle", .043,.17,Vector3(x,-.38,-.13), STEEL)
		_cylinder(carriage, "Glass bead dispenser", .049,.16,Vector3(x,-.38,.13), Color("#b19866"))
		_shaft(carriage, "Paint feed line", Vector3(x,-.025,-.11),Vector3(x,-.31,-.13),.016,TIRE)
		_shaft(carriage, "Bead feed line", Vector3(x,-.02,.09),Vector3(x,-.31,.13),.018,Color("#687957"))
	_box(carriage, "Gauge wheel fork", Vector3(.16,.30,.095), Vector3(.21,-.35,.20), STEEL)
	var gauge_axle := _pivot(carriage, "Gauge wheel axle", Vector3(.28,-.55,.20))
	gauge_axle.rotate_y(PI)
	var gauge_wheel := _pivot(gauge_axle, "Gauge wheel pivot", Vector3.ZERO)
	gauge_wheel.set_meta("radius", .11)
	gauge_wheel.set_meta("equipment_wheel", true)
	gauge_wheel.add_to_group("yard_wheels")
	_cylinder(gauge_wheel, "Gauge wheel", .11,.083,Vector3.ZERO,TIRE,Vector3.RIGHT)
	_cylinder(gauge_wheel, "Gauge wheel hub", .065,.096,Vector3.ZERO,STEEL,Vector3.RIGHT)
	_shaft(parent, "Paint hose supply", Vector3(.62,1.58,1.39), Vector3(.89,.68,3.30),.038,TIRE)
	_shaft(arm, "Flexible paint hose", Vector3(.09,.02,-.24), Vector3(.70,-.06,-.12),.027,TIRE)

func _build_lift_seats(parent: Node3D) -> void:
	var cloth: StandardMaterial3D = city._material(Color("#555b62"), .97, false, "weave")
	var bolster: StandardMaterial3D = city._material(Color("#343a40"), .92, false, "weave")
	var vinyl: StandardMaterial3D = city._material(Color("#303438"), .67, false, "rubber")
	for side in [-1, 1]:
		var seat := _pivot(parent, "Lift cab seat %s" % side, Vector3(side*.53, .91, -3.32))
		for width in [-.125, .125]:
			_box(seat, "Seat slide rail", Vector3(.064,.037,.39), Vector3(width,.023,0), STEEL)
		_box(seat, "Seat suspension bellows", Vector3(.245,.20,.25), Vector3(0,.134,0), TIRE)
		for fold in 5:
			var lip := _box(seat, "Bellows fold", Vector3(.266,.025,.271), Vector3(0,.06+fold*.038,0), FRAME)
			_round_lift_panel(lip, .011)
		var lower := _box(seat, "Seat cushion carrier", Vector3(.49,.073,.43), Vector3(0,.271,0), FRAME)
		_round_lift_panel(lower, .031)
		var cushion := _box(seat, "Seat fabric cushion", Vector3(.344,.095,.412), Vector3(0,.3025,-.006), TIRE)
		_round_lift_panel(cushion, .038)
		cushion.material_override = cloth
		for width in [-.197, .197]:
			var thigh := _box(seat, "Thigh bolster", Vector3(.101,.103,.415), Vector3(width,.315,-.003), TIRE)
			_round_lift_panel(thigh, .048)
			thigh.material_override = bolster
		var back := _pivot(seat, "Reclined upholstered back", Vector3(0,.595,.219))
		back.rotation.x = .10
		var shell := _box(back, "Backrest vinyl shell", Vector3(.458,.540,.094), Vector3(0,0,.022), FRAME)
		_round_lift_panel(shell, .042)
		shell.material_override = vinyl
		var insert := _box(back, "Backrest woven centre", Vector3(.343,.483,.076), Vector3(0,0,-.038), TIRE)
		_round_lift_panel(insert, .031)
		insert.material_override = cloth
		for width in [-.193, .193]:
			var wing := _box(back, "Backrest side bolster", Vector3(.096,.451,.114), Vector3(width,-.020,-.033), TIRE)
			_round_lift_panel(wing, .044)
			wing.material_override = bolster
		for width in [-.074, .074]:
			_cylinder(back, "Headrest support rod", .008,.075,Vector3(width,.276,.006),STEEL)
		var headrest := _box(back, "Contoured head restraint", Vector3(.284,.184,.128), Vector3(0,.380,.008), TIRE)
		_round_lift_panel(headrest, .059)
		headrest.material_override = bolster
		var trim := _box(seat, "Seat adjustment trim", Vector3(.031,.085,.224), Vector3(side*.256,.24,-.003), FRAME)
		_round_lift_panel(trim, .013)
		_cylinder(seat, "Recline adjuster", .038,.027,Vector3(side*.278,.247,.067),TIRE,Vector3.RIGHT)
		var buckle := _box(seat, "Seat belt buckle", Vector3(.048,.066,.044), Vector3(-side*.262,.37,.09), FRAME)
		_round_lift_panel(buckle, .012)
		_box(seat, "Buckle release button", Vector3(.032,.009,.027), Vector3(-side*.262,.406,.09), RED)
		_beam(seat, "Buckle stalk", Vector3(-side*.248,.244,.09),Vector3(-side*.262,.347,.09),.020,.021,FRAME)

func _build_work_truck_cockpit(parent: Node3D, lift_seats := false, shared_cluster := true) -> void:
	if lift_seats:
		_build_lift_seats(parent)
	else:
		for side in [-1,1]:
			var x: float = side*.53
			_box(parent, "Seat pedestal", Vector3(.30,.23,.33), Vector3(x,1.025,-3.32), FRAME)
			_box(parent, "Cab seat cushion %s" % side, Vector3(.49,.12,.43), Vector3(x,1.20,-3.32), TIRE)
			var back := _box(parent, "Cab seat backrest", Vector3(.47,.55,.09), Vector3(x,1.505,-3.11), TIRE)
			back.rotation.x = .10
			_box(parent, "Head restraint", Vector3(.30,.22,.11), Vector3(x,1.86,-3.06), TIRE)
	_box(parent, "Dashboard", Vector3(2.05,.17,.40), Vector3(0,1.43,-4.13), FRAME)
	if shared_cluster:
		_box(parent, "Instrument cluster", Vector3(.35,.14,.12), Vector3(-.53,1.53,-3.98), GLASS)
	var wheel := _pivot(parent, "Work truck steering wheel", Vector3(-.53,1.53,-3.70))
	wheel.rotation.x = .52
	var rim := TorusMesh.new()
	rim.inner_radius = .150
	rim.outer_radius = .181
	var ring := MeshInstance3D.new()
	ring.mesh = rim
	ring.material_override = city._material(TIRE)
	wheel.add_child(ring)
	_box(wheel, "Steering spoke", Vector3(.30,.034,.057), Vector3.ZERO, FRAME)
	_shaft(parent, "Steering column", wheel.position, Vector3(-.53,1.34,-4.00), .038, FRAME)

func fit_paint_spray(nozzle: MeshInstance3D) -> MeshInstance3D:
	var cone := CylinderMesh.new()
	cone.radial_segments = 8
	cone.top_radius = .008
	cone.bottom_radius = .049
	cone.height = .17
	var paint := StandardMaterial3D.new()
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = Color(.96,.97,.99,.69)
	paint.roughness = 1.0
	var stream := MeshInstance3D.new()
	stream.name = "Paint spray"
	stream.mesh = cone
	stream.material_override = paint
	stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stream.position.y = nozzle.get_aabb().position.y - cone.height*.5
	stream.hide()
	nozzle.add_child(stream)
	return stream

func build_vacuum_truck(parent: Node3D) -> void:
	var blue := Color("#406b87")
	_carrier(parent,blue,[-3.08,1.25,2.55],4.36,true)
	_build_work_truck_cockpit(parent)
	_cylinder(parent,"Vacuum tank",1.01,5.55,Vector3(0,2.16,1.10),WHITE,Vector3.BACK)
	_cylinder(parent, "Tank flange", 1.02, .10, Vector3(0,2.16,3.88), STEEL, Vector3.BACK)
	_cylinder(parent, "Door gasket", .965, .035, Vector3(0,2.16,3.953), FRAME, Vector3.BACK)
	var door := _pivot(parent, "Tank door hinge", Vector3(0,3.07,3.988))
	_cylinder(door, "Rear tank door", .951, .105, Vector3(0,-.91,0), WHITE, Vector3.BACK)
	for side in [-1,1]:
		_cylinder(door, "Door hinge barrel", .065, .24, Vector3(side*.44,0,0), STEEL, Vector3.RIGHT)
		_box(door, "Latch shoulder", Vector3(.13,.22,.11), Vector3(side*.75,-1.34,.04), STEEL)
		_box(door, "Latch handle", Vector3(.053,.21,.057), Vector3(side*.75,-1.35,.107), FRAME)
	for bolt in range(12):
		var angle := TAU*bolt/12.0
		_cylinder(door, "Door flange bolt", .026,.022,
			Vector3(cos(angle)*.903,-.91+sin(angle)*.903,.06), STEEL, Vector3.BACK)
	for z in [-.98,2.50]:
		_cylinder(parent,"Tank band",1.025,.12,Vector3(0,2.16,z),STEEL,Vector3.BACK)
		_box(parent,"Tank saddle",Vector3(1.74,.35,.23),Vector3(0,1.18,z),FRAME)
	for side in [-1,1]:
		_box(parent,"Side equipment locker",Vector3(.36,.44,2.03),Vector3(side*.90,1.02,1.34),blue)
		_box(parent,"Rear ladder rail",Vector3(.062,1.61,.062),Vector3(-.73+side*.16,1.65,4.02),STEEL)
	for step in range(6):
		_box(parent,"Ladder rung",Vector3(.34,.048,.095),Vector3(-.73,.92+step*.28,4.02),STEEL)
	var reel := _pivot(parent, "Hose reel spindle", Vector3(.30,1.91,4.27))
	_cylinder(reel, "Reel core", .33, .50, Vector3.ZERO, TIRE, Vector3.RIGHT)
	var strand := TorusMesh.new()
	strand.inner_radius = .327
	strand.outer_radius = .393
	strand.rings = 24
	strand.ring_segments = 8
	strand.material = city._material(Color("#485e47"), .73)
	for turn in range(8):
		var winding := MeshInstance3D.new()
		winding.name = "Jetting hose winding"
		winding.mesh = strand
		winding.position.x = (turn-3.5)*.064
		winding.rotation.z = PI*.5
		reel.add_child(winding)
	for side in [-1,1]:
		_cylinder(reel, "Reel flange", .437, .065, Vector3(side*.26,0,0),blue,Vector3.RIGHT)
		_cylinder(reel, "Spindle cap", .13, .075, Vector3(side*.29,0,0),STEEL,Vector3.RIGHT)
		_box(parent, "Reel cradle", Vector3(.095,.49,.43), Vector3(.30+side*.37,1.63,4.17),FRAME)
	_cylinder(parent, "Vacuum boom bearing", .31,.19,Vector3(0,3.23,1.75),FRAME)
	var boom := _pivot(parent, "Suction boom pivot", Vector3(0,3.35,1.75))
	var points := [Vector3.ZERO, Vector3(.25,.20,2.05), Vector3(.79,-.22,2.98), Vector3(.79,-1.49,2.98)]
	for i in range(1,3):
		_shaft(boom,"Suction hose",points[i-1],points[i],.105,TIRE)
	var drop := _pivot(boom, "Suction hose drop", points[2])
	_shaft(drop,"Suction hose",Vector3.ZERO,points[3]-points[2],.105,TIRE)
	_cylinder(drop,"Suction coupling",.139,.22,points[3]-points[2],STEEL)
	for rib in range(12):
		_cylinder(drop, "Suction hose rib", .115,.024,Vector3(0,-.10-rib*.09,0),FRAME)
