extends Node3D
## Parked municipal and contractor equipment. Separate tool pivots are in local model space.

const WorkBeltLoop := preload("res://environment/work_belt_loop.gd")

const SITE := Vector3(-169, 0, 60)
const TIMBER_DELIVERY := Vector3(-338,.02,59)
const SAWMILL_DRIVEWAY_X := TIMBER_DELIVERY.x + 5.85
const SAWMILL_DRIVEWAY_WIDTH := 5.3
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
	_drain_pavement("Service yard",Vector3(40,.12,22),Vector3(0,-.078,0),VACUUM_DRAIN)
	world._make_driving_surface("Service yard access", Vector3(5.5,.18,12), Vector3(11,-.024,-16),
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
	city._make_driving_surface("Snow clearing lane", Vector3(4.6,.12,6.0),
		Vector3(-3,-.078,BLOWER_LANE_START - SITE.z + lane_length * .5), WHITE, false, self).material_override = city.road_finish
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

func _wheel(parent: Node3D, at: Vector3, radius: float, side: float) -> void:
	var axle := _pivot(parent, "Wheel axle", at)
	axle.rotate_y(PI)
	var wheel := _pivot(axle, "Wheel", Vector3.ZERO)
	wheel.set_meta("radius", radius)
	wheel.add_to_group("yard_wheels")
	_cylinder(wheel, "Tire", radius, radius*.54, Vector3.ZERO, TIRE, Vector3.RIGHT)
	_cylinder(wheel, "Pressed rim", radius*.64, .045, Vector3(side*radius*.26,0,0), STEEL, Vector3.RIGHT)
	_cylinder(wheel, "Hub", radius*.26, .075, Vector3(side*radius*.32,0,0), FRAME, Vector3.RIGHT)
	for lug in range(6):
		var angle := TAU*lug/6.0
		_cylinder(wheel, "Lug nut", .026, .035, Vector3(side*radius*.35,cos(angle)*radius*.43,sin(angle)*radius*.43), WHITE, Vector3.RIGHT)

	for part: Node3D in wheel.get_children():
		part.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * part.transform

func _cab(parent: Node3D, z: float, floor_height: float, width: float, depth: float, tint: Color, lower_edge := 0.0, clear_glass := false, has_interior := false) -> Node3D:
	var cab := _pivot(parent, "Glazed cab", Vector3(0,floor_height,z))
	if has_interior:
		_box(cab, "Cab floor", Vector3(width,.09,depth), Vector3(0,.045,0), FRAME)
		_box(cab, "Lower front cab panel", Vector3(width-.08,.49,.10), Vector3(0,.335,-depth*.5+.06), tint)
		for side in [-1,1]:
			_box(cab, "Lower door panel", Vector3(.10,.53,depth), Vector3(side*(width*.5-.05),.315,0), tint)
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
		_box(cab, "Grille slat", Vector3(width*.48,.023,.02), Vector3(0,.27+slot*.068,front-.096), STEEL)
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
		door_glass.name = "Side door glass"
		door_glass.mesh = pane_surface.commit()
		door_glass.material_override = glazing
		cab.add_child(door_glass)
		_beam(cab, "Sloped A pillar", Vector3(x*.95,sill,front+.012), Vector3(x*.95,brow,front+.195), .09,.09,tint)
		_box(cab, "B pillar", Vector3(.085,.83,.09), Vector3(x*.95,.99,depth*.5-.13), tint)
		_box(cab, "Door belt seal", Vector3(.07,.08,depth-.10), Vector3(x*.95,sill,.02), FRAME)
		_box(cab, "Door handle", Vector3(.035,.05,.19), Vector3(x,.46,.39), STEEL)
		_box(cab, "Mirror arm", Vector3(.22,.045,.06), Vector3(x+side*.10,1.13,front+.22), FRAME)
		_box(cab, "Mirror housing", Vector3(.12,.25,.08), Vector3(x+side*.22,1.10,front+.22), FRAME)
		_box(cab, "Headlamp bezel", Vector3(.35,.25,.08), Vector3(x*.76,.24,front-.078), FRAME)
		_box(cab, "Headlamp lens", Vector3(.255,.10,.04), Vector3(x*.76,.272,front-.131), WHITE)
		_box(cab, "Running light strip", Vector3(.225,.028,.025), Vector3(x*.76,.196,front-.127), WHITE)
		_box(cab, "Corner indicator", Vector3(.065,.065,.028), Vector3(x*.76+side*.15,.27,front-.12), AMBER)
		var lower := Vector3(x*.21,.65,front-.015)
		var upper := Vector3(x*.46,.95,front+.060)
		_beam(cab, "Wiper", lower, upper, .029,.025,FRAME)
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

func _carrier(parent: Node3D, tint: Color, axles: Array[float], rear: float, has_interior := false, steering_axles := 1) -> void:
	_cab(parent, -3.5, .82, 2.32, 2.03, tint, .24, has_interior, has_interior)
	for side in [-1,1]:
		_warning_beacon(parent, Vector3(side*.83,2.35,-3.22))
	_box(parent, "Cab mounting cradle", Vector3(1.38,.235,1.67), Vector3(0,.958,-3.45), FRAME)
	for side in [-1, 1]:
		_box(parent,"Chassis rail",Vector3(.17,.33,rear+4.4),Vector3(side*.53,.71,(rear-4.4)*.5),FRAME)
		_box(parent,"Entry step",Vector3(.40,.11,.73),Vector3(side*.94,.65,-3.22),STEEL)
		_box(parent,"Tail lamp",Vector3(.25,.13,.06),Vector3(side*.91,.72,rear+.08),RED)
		for axle in axles:
			var wheel_center := Vector3(side*.97,.50,axle)
			if axles.find(axle) < steering_axles:
				var knuckle := _pivot(parent, "Front steering knuckle %s %s" % [side, axle], wheel_center)
				_wheel(knuckle, Vector3.ZERO, .50, side)
			else:
				_wheel(parent, wheel_center, .50, side)
			_wheel_guard(parent, wheel_center)
		_box(parent, "Rear mud flap", Vector3(.35,.39,.032),
			Vector3(side*.97,.32,axles.back()+.56), TIRE)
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

func _wheel_guard(parent: Node3D, hub: Vector3) -> void:
	if not mudguard_mesh:
		mudguard_mesh = _make_mudguard_mesh()
	var guard := MeshInstance3D.new()
	guard.name = "Formed axle mudguard"
	guard.mesh = mudguard_mesh
	guard.position = hub
	parent.add_child(guard)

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

func _build_work_truck_cockpit(parent: Node3D) -> void:
	for side in [-1,1]:
		var x: float = side*.53
		_box(parent, "Seat pedestal", Vector3(.30,.23,.33), Vector3(x,1.025,-3.32), FRAME)
		_box(parent, "Cab seat cushion %s" % side, Vector3(.49,.12,.43), Vector3(x,1.20,-3.32), TIRE)
		var back := _box(parent, "Cab seat backrest", Vector3(.47,.55,.09), Vector3(x,1.505,-3.11), TIRE)
		back.rotation.x = .10
		_box(parent, "Head restraint", Vector3(.30,.22,.11), Vector3(x,1.86,-3.06), TIRE)
	_box(parent, "Dashboard", Vector3(2.05,.17,.40), Vector3(0,1.43,-4.13), FRAME)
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
