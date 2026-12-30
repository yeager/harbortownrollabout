extends Node3D
## The field and grain intake on the western edge of Sjöstaden.

const SITE := Vector3(-600, 0, 75)
const MAP_STOP := Vector3(-544,0,64)
const GRAIN_APRON := Rect2(18,-9,28,22)
const DELIVERY := Vector3(30, 0, -6)
const UNLOAD_PARK := Vector3(28.8, 0, -11.65)
const AUGER_OUTLET := Vector3(0, 0, -3.88)
const UNLOAD_TOLERANCE := Vector2(1.5, .65)

const COMBINE_HOME := Vector3(2, .005, -6.8)
const COMBINE_HOME_HEADING := PI * .57
const CAB_LADDER_FOOT := Vector3(-4.0, 0.0, -2.25)
const CAB_BOARD_RADIUS := 1.8
const CAB_OPEN_ANGLE := 82.0 * PI / 180.0
const CAB_SWING_SECONDS := .38
const LOAD_TARGET := 12
const AUGER_OPEN_TIME := 1.2
const GRAIN_TRANSFER_TIME := 1.0
const AUGER_SWING_ANGLE := PI * .5
const BARLEY_STEMS_PER_SLOT := 3
const BARLEY_SLOTS_PER_ROW := 160
const PATCH_ROWS := 8
const PATCH_COLUMNS := 20
const PATCHES_ACROSS := BARLEY_SLOTS_PER_ROW / PATCH_COLUMNS
const CUT_STEMS_PER_SECTION := 10 * BARLEY_STEMS_PER_SLOT
const HARVEST_AREA := Rect2(-52,-6,68,31)
const DRIVING_AREA := Rect2(-55,-15,105,42)
const CAB_LOCK := PI * .85
const REAR_LOCK := deg_to_rad(24.0)
var city: Node3D
var combine: Node3D
var wheel_pivots: Array[Node]
var rear_knuckles: Array[Node3D] = []
var reel_pivot: Node3D
var pickup_rows: Array[MultiMeshInstance3D] = []
var barley_wind_materials: Array[ShaderMaterial] = []
var barley: Array[MultiMesh] = []
var ears: Array[MultiMesh] = []
var stubble: MultiMesh
var straw: MultiMesh
var driving := false
var harvested: Dictionary = {}
var loaded := 0
var bounds_index := -1
var vehicle_bounds: AABB
var folded_vehicle_bounds: AABB
var auger_sweep_bounds: AABB
var drive_speed := 0.0
var reaping := false
var cab_view := false
var cab_hinge: Node3D
var barley_load: MeshInstance3D
var shown_fill := -1.0
var steering_wheel: Node3D
const RIM_AXIS := Vector3(0, -.441, .897)
var wheel_rest := Basis.IDENTITY
var rim_hands: Dictionary[float, ArrayMesh] = {}
var steering_wheel_angle := 0.0
var operator: Node3D
var lever_grip: MeshInstance3D
var drive_lever: Node3D
const HEEL := Vector3(0, 2.20, -2.202)
const PEDAL_PITCH := .46
var boots: Array[MeshInstance3D] = []
var brake_pedals: Array[Node3D] = []
var monitor_speed: Label3D
var monitor_load: Label3D
var monitor_fill: MeshInstance3D
var delivered := false
var grate_beacon: MeshInstance3D
var parking_marker: Node3D
var grain_stream: MeshInstance3D
var auger_pivot: Node3D
var auger_progress := 0.0
var unload_phase := 0 # 0 idle, 1 extending, 2 transferring, 3 folding.
var unload_timer := 0.0

func build(town: Node3D, plant_edge_x: float) -> void:
	city = town
	name = "Kornvik"
	position = SITE
	city.add_child(self)
	var soil := Color("#6a4b31")
	var zinc := Color("#aeb6b7")
	var blue := Color("#2c4655")
	var field: MeshInstance3D = city._make_driving_surface("Field surface", Vector3(68,.18,29),
		Vector3(-18,-.103,8), soil, true, self)
	field.material_override = city._noise_material(Color("#513724"), Color("#866449"), 3.0, .28)
	var road_start := -29.5
	var road_end := plant_edge_x - SITE.x
	var north_edge := -14.9
	var south_edge := -7.1
	for section: Rect2 in [
		Rect2(road_start,north_edge,GRAIN_APRON.position.x-road_start,south_edge-north_edge),
		Rect2(GRAIN_APRON.position.x,north_edge,GRAIN_APRON.size.x,GRAIN_APRON.position.y-north_edge),
		Rect2(GRAIN_APRON.end.x,north_edge,road_end-GRAIN_APRON.end.x,south_edge-north_edge),
	]:
		var center := section.get_center()
		city._make_driving_surface("Farm access", Vector3(section.size.x,.16,section.size.y),
			Vector3(center.x,-.10,center.y), Color("#968c78"), true, self)
	var lane_start := -36.5
	city._make_driving_surface("Farm lane to the avenue", Vector3(7.8,.16,north_edge-lane_start),
		Vector3(60,-.102,(lane_start+north_edge)*.5), Color("#968c78"), true, self)
	_add_grain_intake()
	var row_soil: Material = city._noise_material(Color("#674934"), Color("#997658"), 3.1, .24)
	for row in 16:
		var z := -5.2 + row * 1.77
		var ridge := city._make_box("Raised seed row",Vector3(65,.012,1.08),
			Vector3(-18,-.008,z),soil,false,self) as MeshInstance3D
		ridge.material_override = row_soil
		ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_barley(city)
	var hall := city._make_box("Brewery production hall",Vector3(24,7.6,13),
		Vector3(31,3.8,15.2),zinc,true,self) as MeshInstance3D
	city.building_bounds.append(hall.global_transform * hall.get_aabb())
	city._make_box("Blue roof cornice",Vector3(24.6,.41,13.4),
		Vector3(31,7.63,15.2),blue,false,self)
	var cladding := ShaderMaterial.new()
	cladding.shader = preload("res://environment/brewery_cladding.gdshader")
	cladding.set_shader_parameter("zinc", zinc)
	hall.material_override = cladding
	_add_brewery_wall_details(blue)
	_add_brewery_roof_vents(blue, zinc)
	for x in [24.0,31.0,38.0]:
		city._make_box("Loading door surround",Vector3(4.0,3.65,.18),
			Vector3(x,1.825,8.61),blue,false,self)
		for slat in 10:
			city._make_box("Loading door slat",Vector3(3.71,.31,.14),
				Vector3(x,.23+.34*slat,8.50),zinc.darkened(.25),false,self)
		_add_loading_light(x, blue)
	_add_receiving_canopy(blue)
	_add_loading_facade_details(blue)
	for x in [21.0,25.25,29.5]:
		_silo(city,Vector3(x,5.25,24.0),zinc)
	_add_silo_transfer_equipment(zinc, blue)
	var label := Label3D.new()
	label.text = "KORNVIK"
	label.font_size = 100
	label.pixel_size = .012
	label.modulate = Color("#163044")
	label.position = Vector3(31,6.38,8.53)
	label.rotation.y = PI
	add_child(label)
	grate_beacon = city._make_box("Grain delivery beacon",Vector3(.34,.21,.23),
		DELIVERY+Vector3(1.95,1.34,.0),Color("#ffce52"),false,self)
	grate_beacon.material_override = city._material(Color("#ffce52"),.6,true)
	grate_beacon.hide()
	_add_unloading_guide()
	city._make_box("Grain delivery beacon post",Vector3(.085,1.22,.085),
		DELIVERY+Vector3(1.95,.61,.0),blue,false,self)
	combine = Node3D.new()
	combine.name = "ParkedTrionn530"
	combine.position = COMBINE_HOME
	combine.rotation.y = COMBINE_HOME_HEADING
	add_child(combine)
	var model := preload("res://vehicles/trionn_530.glb").instantiate() as Node3D
	model.rotation.y = PI
	combine.add_child(model)
	_finish_body_panels(model)
	_arrange_cab(model)
	cab_hinge = model.find_child("Cab access hinge", true, false) as Node3D
	assert(cab_hinge != null, "Trionn cab door hinge missing")
	barley_load = model.find_child("Barley load", true, false) as MeshInstance3D
	assert(barley_load != null, "Trionn grain tank contents missing")
	auger_pivot = model.find_child("Discharge auger pivot", true, false) as Node3D
	assert(is_instance_valid(auger_pivot), "Trionn discharge pivot missing")
	folded_vehicle_bounds = city._model_bounds(combine, combine)
	auger_sweep_bounds = folded_vehicle_bounds
	if auger_pivot:
		for fraction in [0.25, 0.5, 0.75, 1.0]:
			auger_pivot.rotation.y = AUGER_SWING_ANGLE * fraction
			auger_sweep_bounds = auger_sweep_bounds.merge(city._model_bounds(combine, combine))
		auger_pivot.rotation.y = 0.0
		# Five samples plus margin cover the arc between the sampled poses.
		auger_sweep_bounds = auger_sweep_bounds.grow(.12)
	vehicle_bounds = folded_vehicle_bounds
	_add_cab_monitor(model)
	_mount_steering_wheel(model)
	_mount_cab_controls(model)
	_build_operator()
	wheel_pivots = combine.find_children("Rolling wheel*", "Node3D", true, false)
	# Imported front is +Z. Keep tyre height on the rolling pivot for the roll radius.
	for wheel: Node3D in wheel_pivots:
		if wheel.position.z >= 0.0:
			continue
		var knuckle := Node3D.new()
		wheel.get_parent().add_child(knuckle)
		knuckle.position = Vector3(wheel.position.x, 0, wheel.position.z)
		wheel.reparent(knuckle, false)
		wheel.position = Vector3.UP * wheel.position.y
		rear_knuckles.append(knuckle)
	reel_pivot = combine.find_child("Reel rotation pivot", true, false) as Node3D
	_mount_pickup_rows()
	bounds_index = city.building_bounds.size()
	city.building_bounds.append(combine.global_transform * vehicle_bounds)
	_add_grain_stream()

# A cam keeps the pickup fingers pitched down as the bars orbit the spindle.
# Share a single imported row across all six bars, retaining the original spacing.
func _mount_pickup_rows() -> void:
	var fingers: Array[MeshInstance3D] = []
	var slots: Dictionary[float, bool] = {}
	var bars: Array[Node3D] = []
	for part in reel_pivot.get_children():
		if part.name.begins_with("Reel tine bar"):
			bars.append(part)
		elif part.name.begins_with("Reel tine"):
			fingers.append(part)
			slots[part.position.x] = true
	if bars.size() != 6 or fingers.size() != 90 or slots.size() != 15:
		return
	var row := MultiMesh.new()
	row.transform_format = MultiMesh.TRANSFORM_3D
	row.mesh = fingers[0].mesh
	row.instance_count = slots.size()
	var rake := Basis(Vector3.RIGHT, -.51) * Basis.from_scale(Vector3(.76, .78, .76))
	var half_length := row.mesh.get_aabb().size.y * .5
	var index := 0
	for x: float in slots:
		var root := Vector3.RIGHT * x
		row.set_instance_transform(index, Transform3D(rake, root - rake.y * half_length))
		index += 1
	for finger in fingers:
		finger.free()
	for bar in bars:
		var pickup := MultiMeshInstance3D.new()
		pickup.name = "Pickup row"
		pickup.multimesh = row
		pickup.position = bar.position
		reel_pivot.add_child(pickup, true)
		pickup_rows.append(pickup)

func _advance_reel(angle: float) -> void:
	reel_pivot.rotate_x(angle)
	var counter_rotation := reel_pivot.basis.transposed()
	for row in pickup_rows:
		row.basis = counter_rotation

static func _finish_body_panels(model: Node3D) -> void:
	var finishes: Dictionary[Material, ShaderMaterial] = {}
	for label in ["Leaf panel", "Upper side cover", "Threshing housing", "Rear hood", "Hood crown"]:
		var panel := model.find_child(label, true, false) as MeshInstance3D
		var source := panel.mesh.surface_get_material(0) as StandardMaterial3D
		if not finishes.has(source):
			var paint := ShaderMaterial.new()
			paint.shader = preload("res://environment/refuse_body_enamel.gdshader")
			paint.set_shader_parameter("enamel", source.albedo_color * Color(.93, .93, .93))
			paint.set_shader_parameter("wear_height", Vector2(1.54, 2.64))
			paint.set_shader_parameter("finish_grain", preload("res://art/surfaces/mineral.png"))
			paint.set_shader_parameter("fine_normal", preload("res://art/surfaces/fine_grain_normal.png"))
			finishes[source] = paint
		panel.set_surface_override_material(0, finishes[source])

func _arrange_cab(model: Node3D) -> void:
	# The imported model faces +Z. Negative X puts the console on the driver's right.
	for pattern in ["Cab armrest*", "Cab *joystick*", "Cab monitor*"]:
		for part in model.find_children(pattern, "MeshInstance3D", true, false):
			part.position.x = -part.position.x + .05
	# Leave room between the armrest and instructor seat.
	for part in model.find_children("Cab seat*", "MeshInstance3D", true, false):
		if part.position.x < -.6:
			part.position += Vector3(-.125, 0, -.07)

func _mount_steering_wheel(model: Node3D) -> void:
	steering_wheel = Node3D.new()
	steering_wheel.name = "Cab steering wheel pivot"
	model.add_child(steering_wheel)
	var hub := model.find_child("Cab steering wheel hub", true, false) as Node3D
	steering_wheel.global_position = hub.global_position
	for part in model.find_children("Cab steering wheel*", "MeshInstance3D", true, false):
		part.reparent(steering_wheel)
	var shaft := model.find_child("Cab steering shaft", true, false) as Node3D
	var axis := model.global_basis.inverse() * -shaft.global_basis.y
	wheel_rest = Basis(Quaternion(RIM_AXIS.normalized(), axis.normalized()))
	steering_wheel.basis = wheel_rest

func _set_steering_wheel_angle(angle: float) -> void:
	if angle == steering_wheel_angle:
		return
	steering_wheel_angle = angle
	# Positive cab input turns right, so the rear tyres point left.
	for knuckle in rear_knuckles:
		knuckle.rotation.y = angle / CAB_LOCK * REAR_LOCK
	# Rotate around the inclined shaft, keeping the rim in its original plane.
	steering_wheel.basis = wheel_rest * Basis(RIM_AXIS.normalized(), angle)

func _build_operator() -> void:
	city._make_walker("Combine driver", 0, 0, 1, Color("#648faa"), Color("#30414d"))
	operator = city.walker_data.pop_back().actor
	operator.reparent(combine, false)
	operator.rotation = Vector3.ZERO
	city._add_gripping_hands(operator)
	for arm: Node3D in operator.get_meta("arms"):
		arm.get_child(1).hide()
	for leg: Node3D in operator.get_meta("legs"):
		leg.hide()
	operator.hide()

# Open the curled hand around the combine's 32 mm rim once per driver size.
func _rim_hand(size: float) -> ArrayMesh:
	if rim_hands.has(size):
		return rim_hands[size]
	var data := preload("res://characters/GrippingHand.obj").surface_get_arrays(0)
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var p := points[i]
		var offset := (p - Vector3(-.035, -.033, 0)) * size
		var radius := Vector2(.162 + offset.x, offset.z).length()
		var section := Vector2(radius - .162, offset.y)
		var distance := section.length()
		if distance > 0.0 and distance < .031:
			# Preserve some fingertip thickness at the inner surface.
			var fitted := section * (1.0 + .015 * pow(1.0 - distance / .031, 2) / distance)
			offset.x = sqrt(pow(.162 + fitted.x, 2) - offset.z * offset.z) - .162
			offset.y = fitted.y
		var weight := 1.0 - smoothstep(.01, .06, p.y)
		points[i] = p.lerp(city.PALM_GRIP + offset / size, weight)
	data[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var builder := SurfaceTool.new()
	builder.create_from(mesh, 0)
	builder.generate_normals()
	rim_hands[size] = builder.commit()
	return rim_hands[size]

func _seat_operator() -> void:
	var size := .64 if city.play_as_alma else .70
	operator.scale = Vector3.ONE * size
	operator.get_meta("arms")[0].get_node("Hand").mesh = _rim_hand(size)
	operator.position = Vector3(0, 2.548 - .66 * size, -1.952)
	var old_pose := operator.get_node_or_null("Combine driving legs")
	if old_pose:
		operator.remove_child(old_pose)
		old_pose.queue_free()
	# Fit the shin to the ankle halfway through the stroke.
	var ankle := (HEEL - operator.position) / size + Vector3(.14 / size, .099, -.05).rotated(Vector3.RIGHT, PEDAL_PITCH - .13)
	city._build_driving_legs(operator, "Combine driving legs",
		Vector3(ankle.x,.69,-.39), ankle)
	var legs := operator.get_node("Combine driving legs")
	legs.show()
	boots.assign([legs.get_node("Left boot"), legs.get_node("Right boot")])
	_pose_boots(brake_pedals[0].rotation.x)
	_pose_operator_hands()
	operator.show()

func driver_eye() -> Vector3:
	return operator.position + Vector3(0,1.67,-.23) * operator.scale.x

func _pose_operator_hands() -> void:
	var arms: Array = operator.get_meta("arms")
	# The rim slides through the hand when a larger turn would twist the arm.
	var grip := Vector3(.15,.053,.025).rotated(RIM_AXIS.normalized(),
		clampf(steering_wheel_angle, -.35, .35) - steering_wheel_angle)
	var rim := steering_wheel.to_global(grip)
	var arm: Node3D = arms[0]
	var hand := arm.get_node("Hand") as MeshInstance3D
	var local := arm.global_basis.orthonormalized().inverse() * steering_wheel.global_basis
	var up := local * -RIM_AXIS.normalized()
	var radial := (local * grip).slide(up).normalized()
	hand.basis = Basis(radial, up, -radial.cross(up))
	city._fit_driver_arm(arm, rim, Vector3.UP * .060)
	# Rest the palm across the cap with curled fingers over the front lip.
	var right_arm: Node3D = arms[1]
	var right_hand := right_arm.get_node("Hand") as MeshInstance3D
	var lever_local := right_arm.global_basis.orthonormalized().inverse() * lever_grip.global_basis
	right_hand.basis = lever_local * Basis(Vector3.UP, Vector3.FORWARD, Vector3.LEFT)
	var target := lever_grip.to_global(Vector3(.020, .042, .040))
	city._fit_driver_arm(right_arm, target, Vector3.UP * .060)

func _mount_cab_controls(model: Node3D) -> void:
	drive_lever = Node3D.new()
	drive_lever.name = "Cab drive lever pivot"
	drive_lever.position = Vector3(-.516, 2.698, 2.058)
	model.add_child(drive_lever)
	lever_grip = model.find_child("Cab multifunction joystick grip", true, false) as MeshInstance3D
	for part in model.find_children("Cab *joystick*", "MeshInstance3D", true, false):
		part.reparent(drive_lever)
	for pedal in model.find_children("Cab brake pedal*", "MeshInstance3D", true, false):
		var hinge := Node3D.new()
		hinge.name = "Cab brake pedal hinge"
		model.add_child(hinge, true)
		hinge.position = Vector3(signf(pedal.position.x) * .14, HEEL.y, -HEEL.z)
		pedal.reparent(hinge, false)
		pedal.scale.y = .5
		pedal.rotation.x = -PEDAL_PITCH
		pedal.position = Vector3(0, -.009, .143).rotated(Vector3.RIGHT, -PEDAL_PITCH)
		var link: MeshInstance3D = city._make_box("Brake pedal arm", Vector3(.034,.009,.112),
			Vector3(0,-.007,.056).rotated(Vector3.RIGHT, -PEDAL_PITCH), Color("45494b"), false, hinge)
		link.rotation.x = -PEDAL_PITCH
		link.visibility_range_end = 10.0
		link.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		brake_pedals.append(hinge)

func _pose_boots(stroke: float) -> void:
	var pitch := PEDAL_PITCH - stroke
	var heel := (HEEL - operator.position) / operator.scale.x
	for boot in boots:
		boot.rotation.x = pitch
		boot.position = heel + Vector3(signf(boot.position.x) * .14 / operator.scale.x, .0539, -.10).rotated(Vector3.RIGHT, pitch)

func _update_cab_controls(throttle: float, braking: bool, max_step: float) -> void:
	drive_lever.rotation.x = move_toward(drive_lever.rotation.x, throttle * .24, max_step)
	var previous := brake_pedals[0].rotation.x
	var stroke := move_toward(previous, .26 if braking else 0.0, max_step)
	if is_equal_approx(previous, stroke):
		return
	for pedal in brake_pedals:
		pedal.rotation.x = stroke
	_pose_boots(stroke)

func _add_cab_monitor(model: Node3D) -> void:
	var mount := Node3D.new()
	mount.position = Vector3(-.762, 2.901, 2.231)
	model.add_child(mount)
	for part_name in ["Cab monitor case", "Cab monitor display"]:
		var part := model.find_child(part_name, true, false) as Node3D
		part.reparent(mount)
	mount.rotation.y = -.88
	var panel := Node3D.new()
	panel.name = "Harvest instruments"
	panel.position.z = -.05
	panel.rotation.y = PI
	mount.add_child(panel)
	monitor_speed = city._station_sign("", Vector3(0,.036,.001), .00056, Color("#f1faff"), 0, panel)
	monitor_load = city._station_sign("", Vector3(0,-.009,.001), .00053, Color("#fff1b1"), 0, panel)
	for readout in [monitor_speed, monitor_load]:
		readout.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	city._make_box("Grain gauge track", Vector3(.18,.014,.001), Vector3(0,-.05,0),
		Color("#243640"), false, panel)
	monitor_fill = city._make_box("Grain gauge fill", Vector3(.18,.01,.001),
		Vector3(0,-.05,.001), Color("#ffd15c"), false, panel)
	monitor_fill.material_override = city._material(Color("#ffd15c"), .6, true)
	_update_cab_monitor(0.0)

func _update_cab_monitor(speed: float) -> void:
	# Cargo stays committed until transfer completes. Only its appearance
	# drains during discharge, including a transfer resumed from a checkpoint.
	var fill := float(loaded) / LOAD_TARGET
	if unload_phase == 2:
		fill *= clampf(1.0 - unload_timer / GRAIN_TRANSFER_TIME, 0.0, 1.0)
	if fill != shown_fill:
		shown_fill = fill
		barley_load.visible = fill > 0.0
		if barley_load.visible:
			# Keep the base nested in the flared wall at every fill level.
			barley_load.scale.y = maxf(.001, fill)
	var speed_text := tr("%d km/h") % roundi(absf(speed) * 3.6)
	var load_text := "%d/%d" % [loaded, LOAD_TARGET]
	if monitor_speed.text != speed_text:
		monitor_speed.text = speed_text
	if monitor_load.text != load_text:
		monitor_load.text = load_text
		var share := float(loaded) / LOAD_TARGET
		monitor_fill.visible = loaded > 0
		monitor_fill.scale.x = maxf(.001, share)
		monitor_fill.position.x = -.09 * (1.0 - share)

func _add_grain_intake() -> void:
	var concrete := Color("#8d9493")
	var apron := GRAIN_APRON
	var opening := Rect2(DELIVERY.x-1.82, DELIVERY.z-.86, 3.64, 1.72)
	var apron_finish: ShaderMaterial = city._noise_material(Color("#777d79"), Color("#a3a6a0"), 5.2, .15)
	apron_finish.set_shader_parameter("paving_size", Vector2(3.5, 3.8))
	city.ground_finishes.append(apron_finish)
	# The continuous driving surface supports tyres and walkers across the narrow slots.
	city._make_driving_surface("Grain receiving apron", Vector3(28,.16,22),
		Vector3(32,-.10,2), concrete, true, self).hide()
	var slabs: Array[Rect2] = [
		Rect2(apron.position.x,apron.position.y,apron.size.x,opening.position.y-apron.position.y),
		Rect2(apron.position.x,opening.end.y,apron.size.x,apron.end.y-opening.end.y),
		Rect2(apron.position.x,opening.position.y,opening.position.x-apron.position.x,opening.size.y),
		Rect2(opening.end.x,opening.position.y,apron.end.x-opening.end.x,opening.size.y),
	]
	for index in slabs.size():
		var slab := slabs[index]
		var center := slab.get_center()
		var part: MeshInstance3D = city._make_box("Grain receiving paving slab %d" % index,
			Vector3(slab.size.x,.16,slab.size.y),Vector3(center.x,-.10,center.y),concrete,false,self)
		part.material_override = apron_finish
	var frame := Color("#455357")
	var grate := Color("#626d6e")
	var wear := Color("#89928e")
	city._make_box("Grain intake recessed bed",Vector3(opening.size.x,.02,opening.size.y),
		DELIVERY+Vector3(0,-.165,0),Color("#252c2e"),false,self)
	for side in [-1,1]:
		city._make_box("Intake frame side rail",Vector3(3.64,.13,.11),
			DELIVERY+Vector3(0,-.086,side*.805),frame,false,self)
		city._make_box("Intake frame end rail",Vector3(.12,.13,1.50),
			DELIVERY+Vector3(side*1.76,-.086,0),frame,false,self)
		for x in [-1.50,-.76,0.0,.76,1.50]:
			city._make_box("Intake frame anchor head",Vector3(.067,.009,.061),
				DELIVERY+Vector3(x,-.018,side*.805),wear,false,self)
	for x in [-1.13,0.0,1.13]:
		city._make_box("Intake grate support",Vector3(.077,.085,1.52),
			DELIVERY+Vector3(x,-.104,0),frame,false,self)
	for index in 12:
		var z := (index-5.5)*.122
		city._make_box("Intake grate bar",Vector3(3.40,.053,.046),
			DELIVERY+Vector3(0,-.049,z),grate,false,self)
		city._make_box("Intake polished bar crest",Vector3(3.34,.005,.028),
			DELIVERY+Vector3(0,-.021,z),wear,false,self)

func _add_brewery_roof_vents(blue: Color, zinc: Color) -> void:
	var vents := Node3D.new()
	vents.name = "Brewery roof ventilation"
	add_child(vents)
	var galvanised: StandardMaterial3D = city._material(zinc, .46)
	galvanised.metallic = .34
	var opening := Color("#272f34")
	for x in [34.0, 39.0]:
		var base := Vector3(x, 7.835, 13.55)
		city._make_box("Vent curb flashing", Vector3(1.92,.075,1.52),
			base+Vector3.UP*.035, blue, false, vents)
		city._make_box("Raised vent curb", Vector3(1.68,.34,1.28),
			base+Vector3.UP*.205, zinc, false, vents).material_override = galvanised
		city._make_box("Recessed air plenum", Vector3(1.73,.40,1.20),
			base+Vector3.UP*.545, opening, false, vents)
		for side in [-1, 1]:
			for row in 4:
				var slat: MeshInstance3D = city._make_box("Rooftop vent louvre", Vector3(1.78,.036,.13),
					base+Vector3(0,.413+row*.085,side*.608), zinc, false, vents)
				slat.rotation.x = side * .32
				slat.material_override = galvanised
			var hood: MeshInstance3D = city._make_box("Sloped vent hood", Vector3(2.06,.075,.79),
				base+Vector3(0,.82,side*.38), zinc, false, vents)
			hood.rotation.x = side * .17
			hood.material_override = galvanised
		city._make_box("Vent hood ridge cap", Vector3(2.08,.055,.16),
			base+Vector3.UP*.892, zinc, false, vents).material_override = galvanised

func _add_brewery_wall_details(blue: Color) -> void:
	var concrete: Material = city._noise_material(Color("#73746e"), Color("#a4a39a"), 2.8, .26)
	var flashing := blue.lightened(.20)
	for x in [19.0, 43.0]:
		var curb := city._make_box("Brewery side concrete plinth", Vector3(.16,.56,12.79),
			Vector3(x,.28,15.2), Color("#888981"), false, self) as MeshInstance3D
		curb.material_override = concrete
		for z in [8.70,21.70]:
			city._make_box("Brewery folded corner flashing", Vector3(.22,7.10,.22),
				Vector3(x,4.05,z), flashing, false, self)
	for interval in [Vector2(19.10,21.78),Vector2(26.22,28.78),Vector2(33.22,35.78),Vector2(40.22,41.83)]:
		var width: float = interval.y - interval.x
		var x: float = (interval.x + interval.y) * .5
		var curb := city._make_box("Brewery front concrete plinth", Vector3(width,.56,.14),
			Vector3(x,.28,8.66), Color("#888981"), false, self) as MeshInstance3D
		curb.material_override = concrete
		city._make_box("Brewery plinth flashing", Vector3(width,.050,.16),
			Vector3(x,.57,8.65), flashing, false, self)
	city._make_box("Brewery service door frame", Vector3(.94,2.24,.13),
		Vector3(42.38,1.12,8.65), blue, false, self)
	city._make_box("Brewery service door leaf", Vector3(.82,2.10,.053),
		Vector3(42.38,1.075,8.562), flashing, false, self)
	city._make_box("Brewery service door latch", Vector3(.16,.043,.061),
		Vector3(42.59,1.06,8.521), Color("#333b3d"), false, self)
	for z in [12.10,16.10]:
		city._make_box("Brewery louver frame", Vector3(.19,1.28,2.34),
			Vector3(18.96,4.99,z), flashing, false, self)
		city._make_box("Brewery louver shadow box", Vector3(.07,1.10,2.13),
			Vector3(18.838,4.99,z), Color("#353d3e"), false, self)
		for index in 9:
			var slat := city._make_box("Brewery ventilation louver", Vector3(.17,.067,2.13),
				Vector3(18.80,4.49 + index * .124,z), flashing, false, self) as MeshInstance3D
			slat.rotation.z = .29

func _add_loading_light(x: float, blue: Color) -> void:
	var fixture := Node3D.new()
	fixture.name = "Loading dock wall light %d" % int(x)
	fixture.position = Vector3(x, 3.93, 8.70)
	add_child(fixture)
	city._make_box("Wall light mounting plate", Vector3(.43,.27,.11),
		Vector3(0,0,-.045), blue.lightened(.12), false, fixture)
	city._make_box("Wall light housing", Vector3(.48,.22,.33),
		Vector3(0,0,-.20), blue.darkened(.37), false, fixture)
	for side in [-1, 1]:
		city._make_box("Wall light cooling fin", Vector3(.038,.038,.23),
			Vector3(side * .15,.124,-.18), blue.darkened(.29), false, fixture)
	var beam: SpotLight3D = city._add_entry_light(Vector3(0,-.118,-.245),
		Vector3(.396,.029,.215), 9.0, fixture)
	beam.name = "Loading dock beam"
	beam.basis = Basis.looking_at(Vector3(0, -1, -.57), Vector3.UP)
	beam.spot_angle = 51.0
	beam.light_color = Color("#ffdfb4")
	beam.distance_fade_enabled = true
	beam.distance_fade_begin = 45.0

func _add_receiving_canopy(blue: Color) -> void:
	var steel := blue.darkened(.17)
	var zinc: StandardMaterial3D = city._material(Color("#8d9796"), .44)
	zinc.metallic = .62
	city._make_box("Receiving canopy roof sheet", Vector3(8.70, .075, 3.40),
		Vector3(31, 4.30, 7.16), blue, false, self)
	city._make_box("Receiving canopy front beam", Vector3(8.58, .215, .13),
		Vector3(31, 4.167, 5.57), steel, false, self)
	city._make_box("Receiving canopy wall flashing", Vector3(8.70, .18, .13),
		Vector3(31, 4.37, 8.67), blue, false, self)
	for z in [6.37, 7.13, 7.90]:
		city._make_box("Receiving canopy purlin", Vector3(8.51, .082, .09),
			Vector3(31, 4.224, z), steel, false, self)
	for x in [26.83, 31.0, 35.17]:
		city._make_box("Receiving canopy rafter", Vector3(.105, .17, 3.14),
			Vector3(x, 4.146, 7.17), steel, false, self)
		city._make_box("Receiving canopy wall plate", Vector3(.265, .36, .12),
			Vector3(x, 5.48, 8.65), steel, false, self)
		for y in [5.36, 5.60]:
			for offset in [-.084, .084]:
				var bolt: MeshInstance3D = city._make_box("Receiving canopy anchor", Vector3(.044, .044, .028),
					Vector3(x + offset, y, 8.577), Color.WHITE, false, self)
				bolt.rotation.z = PI / 4.0
				bolt.material_override = zinc
		var wall_eye := Vector3(x, 5.47, 8.48)
		var beam_eye := Vector3(x, 4.41, 5.66)
		city._make_box("Receiving canopy tie lug", Vector3(.105, .17, .15),
			Vector3(x, 4.35, 5.66), steel, false, self)
		city._make_box("Receiving canopy wall clevis", Vector3(.10, .12, .17),
			Vector3(x, 5.47, 8.53), steel, false, self)
		city._tube_between(self, wall_eye, beam_eye, .028, zinc).name = "Receiving canopy diagonal tie"
		var axis := beam_eye.direction_to(wall_eye)
		city._tube_between(self, beam_eye + axis * .165, beam_eye + axis * .37,
			.045, zinc).name = "Receiving canopy turnbuckle sleeve"


func _add_loading_facade_details(blue: Color) -> void:
	var gutter := blue.lightened(.20)
	city._make_box("Rain gutter bed", Vector3(24.4,.045,.29),
		Vector3(31,7.41,8.38), gutter, false, self)
	for z in [8.24, 8.52]:
		city._make_box("Rain gutter lip", Vector3(24.4,.145,.045),
			Vector3(31,7.48,z), gutter, false, self)
	for x in [18.82, 43.18]:
		city._make_box("Rain gutter end cap", Vector3(.045,.15,.29),
			Vector3(x,7.47,8.38), gutter, false, self)
	for x in [20.3, 41.7]:
		_add_downpipe(x, gutter)
	var backing := Color("#65716f")
	var rubber := Color("#282d2e")
	for door in [24.0,31.0,38.0]:
		for side in [-1,1]:
			var x: float = door + 1.98 * side
			city._make_box("Dock bumper mount", Vector3(.29,.64,.07),
				Vector3(x,.46,8.46), backing, false, self)
			for pad in 3:
				city._make_box("Dock bumper rubber pad", Vector3(.22,.15,.16),
					Vector3(x,.28 + .175 * pad,8.36), rubber, false, self)

func _add_downpipe(x: float, color: Color) -> void:
	var pipe := SurfaceTool.new()
	pipe.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Follow the gutter outlet, the offset toward the wall and the lower shoe.
	var path := PackedVector3Array([
		Vector3(x,7.43,8.38), Vector3(x,7.17,8.38), Vector3(x,7.04,8.39),
		Vector3(x,6.91,8.45), Vector3(x,6.78,8.47), Vector3(x,.42,8.47),
		Vector3(x,.29,8.44), Vector3(x,.20,8.36), Vector3(x,.16,8.24),
	])
	var rings: Array[PackedVector3Array] = []
	for index in path.size():
		var before := path[maxi(index - 1, 0)]
		var after := path[mini(index + 1, path.size() - 1)]
		var tangent := (after - before).normalized()
		var across := tangent.cross(Vector3.RIGHT)
		var ring := PackedVector3Array()
		for section in 12:
			var angle := TAU * section / 12.0
			ring.append(path[index] + .076 * (cos(angle) * Vector3.RIGHT + sin(angle) * across))
		rings.append(ring)
	for index in rings.size() - 1:
		for section in 12:
			var following := (section + 1) % 12
			var a := rings[index][section]
			var b := rings[index][following]
			var c := rings[index+1][section]
			var d := rings[index+1][following]
			for vertex in [a,c,b,b,c,d]:
				pipe.add_vertex(vertex)
	pipe.generate_normals()
	pipe.set_material(city._material(color,.54))
	var part := MeshInstance3D.new()
	part.name = "Rainwater downpipe"
	part.mesh = pipe.commit()
	add_child(part)
	for y in [1.12,3.1,5.08,6.53]:
		city._make_box("Downpipe wall clamp", Vector3(.19,.064,.21),
			Vector3(x,y,8.51), color.darkened(.21), false, self)

func _silo(town: Node3D, at: Vector3, color: Color) -> void:
	for segment in 2:
		var shape := CylinderMesh.new()
		shape.top_radius = 1.74 if segment == 0 else .30
		shape.bottom_radius = 1.74
		shape.height = 10.5 if segment == 0 else 1.1
		if segment == 0:shape.rings = 0 # Preserve the cone roof tessellation.
		var silo := MeshInstance3D.new()
		silo.name = "Grain silo shell" if segment == 0 else "Silo cone roof"
		silo.mesh = shape
		silo.position = at + Vector3.UP*(.16 + 5.8*segment)
		silo.material_override = town._material(color,.36)
		add_child(silo)
	var base := at - Vector3.UP * 5.25
	_silo_round_detail("Silo concrete plinth", base + Vector3.UP * .065,
		2.03, .17, 64, town._material(Color("#97938a"), .92))
	_silo_round_detail("Silo foundation flange", base + Vector3.UP * .171,
		1.90, .042, 64, town._material(color.darkened(.26), .52))
	var rim_material: Material = town._material(color.darkened(.14), .48)
	for ring in 10:
		_silo_round_detail("Silo shell seam", base + Vector3.UP * (1.21 + ring * 1.05),
			1.758, .034, 64, rim_material)
	var washer_material: Material = town._material(color.darkened(.33), .55)
	var nut_material: Material = town._material(color.lightened(.18), .42)
	for anchor in 8:
		var angle := anchor * TAU / 8.0
		var radial := Vector3(cos(angle), 0, sin(angle))
		var stiffener := town._make_box("Silo wall stiffener", Vector3(.11, 10.1, .10),
			base + radial * 1.745 + Vector3.UP * 5.24, color.darkened(.10), false, self) as Node3D
		stiffener.rotation.y = -angle
		var foot := town._make_box("Silo anchor plate", Vector3(.26, .032, .21),
			base + radial * 1.82 + Vector3.UP * .211, color.darkened(.20), false, self) as Node3D
		foot.rotation.y = -angle
		_silo_round_detail("Silo anchor washer", base + radial * 1.895 + Vector3.UP * .235,
			.047, .016, 12, washer_material)
		_silo_round_detail("Silo anchor nut", base + radial * 1.895 + Vector3.UP * .256,
			.031, .028, 6, nut_material)
	town.building_bounds.append(AABB(to_global(base-Vector3(1.74,0,1.74)),Vector3(3.48,11.76,3.48)))

func _add_silo_transfer_equipment(zinc: Color, blue: Color) -> void:
	var tower_x := 17.1
	var silo_z := 24.0
	var dark_zinc := zinc.darkened(.22)
	var plinth: MeshInstance3D = city._make_box("Elevator concrete foundation",Vector3(1.75,.27,1.58),
		Vector3(tower_x,.125,silo_z),Color("#8d8980"),true,self)
	city.building_bounds.append(plinth.global_transform * plinth.get_aabb())
	var boot: MeshInstance3D = city._make_box("Grain elevator boot",Vector3(1.36,1.23,1.08),
		Vector3(tower_x,.858,silo_z),dark_zinc,true,self)
	city.building_bounds.append(boot.global_transform * boot.get_aabb())
	for x in [tower_x-.295,tower_x+.295]:
		city._make_box("Grain elevator belt leg",Vector3(.34,11.42,.51),
			Vector3(x,6.70,silo_z),zinc,false,self)
		for height in [2.4,4.4,6.4,8.4,10.4]:
			city._make_box("Grain elevator flange",Vector3(.41,.058,.61),
				Vector3(x,height,silo_z),dark_zinc,false,self)
	city._make_box("Grain elevator head casing",Vector3(1.12,1.29,.89),
		Vector3(tower_x,12.58,silo_z),dark_zinc,false,self)
	city._make_box("Grain elevator drive cover",Vector3(.40,.47,.47),
		Vector3(tower_x-.69,12.58,silo_z),blue,false,self)
	city._make_box("Silo distribution conveyor",Vector3(12.64,.42,.49),
		Vector3(23.41,12.25,silo_z),zinc,false,self)
	city._make_box("Silo conveyor weather cover",Vector3(12.70,.072,.59),
		Vector3(23.41,12.487,silo_z),dark_zinc,false,self)
	var chute_material: Material = city._material(dark_zinc,.48)
	for x in [21.0,25.25,29.5]:
		_silo_round_detail("Silo conveyor drop chute",Vector3(x,11.83,silo_z),
			.23,.59,24,chute_material)
		city._make_box("Silo conveyor support saddle",Vector3(.28,.64,.65),
			Vector3(x,11.91,silo_z),blue,false,self)
	city._make_box("Elevator service platform",Vector3(1.61,.14,1.18),
		Vector3(tower_x,11.05,24.53),blue,false,self)
	for x in [16.34,17.86]:
		city._make_box("Elevator platform rail post",Vector3(.05,1.04,.05),
			Vector3(x,11.62,25.07),blue,false,self)
		city._make_box("Elevator platform end rail",Vector3(.048,.051,1.03),
			Vector3(x,12.10,24.58),blue,false,self)
	for height in [11.63,12.10]:
		for x in [16.54,17.66]:
			city._make_box("Elevator platform rail",Vector3(.43,.05,.05),
				Vector3(x,height,25.07),blue,false,self)
	for x in [16.91,17.29]:
		city._make_box("Elevator ladder upright",Vector3(.046,11.5,.046),
			Vector3(x,6.30,25.09),blue,false,self)
	for rung in 30:
		city._make_box("Elevator ladder rung",Vector3(.41,.035,.038),
			Vector3(tower_x,.80+rung*.36,25.09),dark_zinc,false,self)
	for height in [1.35,4.7,8.0,10.85]:
		city._make_box("Elevator ladder mounting bracket",Vector3(.45,.065,.84),
			Vector3(tower_x,height,24.67),blue,false,self)

func _silo_round_detail(part_name: String, center: Vector3, radius: float,
		height: float, segments: int, material: Material) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = segments
	shape.rings = 0 # Straight flange/pipe walls retain radial profiles and caps.
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = shape
	part.material_override = material
	part.position = center
	add_child(part)

func _barley_finish(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://environment/barley_wind.gdshader")
	material.set_shader_parameter("plant_color", color)
	material.set_shader_parameter("field_ground", global_position.y)
	barley_wind_materials.append(material)
	material.set_shader_parameter("wind_strength", 0.0 if city.calm_mode else 1.0)
	return material

func set_calm_mode(enabled: bool) -> void:
	for material in barley_wind_materials:
		material.set_shader_parameter("wind_strength", 0.0 if enabled else 1.0)

func _add_barley(town: Node3D) -> void:
	var stalk := CylinderMesh.new()
	stalk.bottom_radius = .016
	stalk.top_radius = .011
	stalk.height = .65
	stalk.radial_segments = 5
	stalk.rings = 0
	# The stem base is buried even at maximum lean. Share one wind surface with the leaves.
	stalk.cap_bottom = false
	var stem_mesh := _barley_stem_mesh(stalk)
	var ear_mesh := _barley_ear_mesh()
	for patch in PATCHES_ACROSS * (16 / PATCH_ROWS):
		ears.append(_crop_patch("Barley ears %d" % patch, ear_mesh))
		barley.append(_crop_patch("Barley rows %d" % patch, stem_mesh))
	var cut_stalk := _cut_barley_stalk(town)
	var cut_plants := MultiMeshInstance3D.new()
	cut_plants.name = "Barley stubble"
	cut_plants.multimesh = MultiMesh.new()
	cut_plants.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	cut_plants.multimesh.mesh = cut_stalk
	cut_plants.multimesh.instance_count = LOAD_TARGET * CUT_STEMS_PER_SECTION
	cut_plants.multimesh.visible_instance_count = 0
	cut_plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stubble = cut_plants.multimesh
	add_child(cut_plants)
	var fragment := _loose_straw_mesh(town)
	var fragments := MultiMeshInstance3D.new()
	fragments.name = "Loose cut straw"
	fragments.multimesh = MultiMesh.new()
	fragments.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	fragments.multimesh.use_colors = true
	fragments.multimesh.mesh = fragment
	fragments.multimesh.instance_count = LOAD_TARGET * CUT_STEMS_PER_SECTION
	fragments.multimesh.visible_instance_count = 0
	fragments.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	straw = fragments.multimesh
	add_child(fragments)
	for row in 16:
		for column in BARLEY_SLOTS_PER_ROW:
			_pose_barley(row, column)

func _crop_patch(label: String, mesh: Mesh) -> MultiMesh:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = mesh
	batch.instance_count = PATCH_ROWS * PATCH_COLUMNS * BARLEY_STEMS_PER_SLOT
	var plants := MultiMeshInstance3D.new()
	plants.name = label
	plants.multimesh = batch
	plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Allow for the wind shader moving the tips outside the static bounds.
	plants.extra_cull_margin = .2
	add_child(plants)
	return batch

func _loose_straw_mesh(town: Node3D) -> ArrayMesh:
	# Two strips meet along the curled center of a split piece of straw.
	var cross_sections := [
		Vector3(-.011, -.002, -.092), Vector3(-.006, .001, -.035),
		Vector3(.006, .003, .031), Vector3(.019, .007, .091),
	]
	var widths := [.006, .010, .007, .002]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in cross_sections.size():
		var center: Vector3 = cross_sections[row]
		var width: float = widths[row]
		surface.set_color(Color("#b39665"))
		surface.add_vertex(center + Vector3(-width, -.003, 0))
		surface.set_color(Color("#e1c28a"))
		surface.add_vertex(center)
		surface.set_color(Color("#ceb27a"))
		surface.add_vertex(center + Vector3(width, -.004, 0))
	for row in cross_sections.size() - 1:
		for band in 2:
			var corner := row * 3 + band
			for vertex in [corner, corner + 1, corner + 3, corner + 1, corner + 4, corner + 3]:
				surface.add_index(vertex)
	surface.generate_normals()
	var finish: StandardMaterial3D = town._material(Color.WHITE, .94)
	finish.vertex_color_use_as_albedo = true
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(finish)
	return surface.commit()


func _cut_barley_stalk(town: Node3D) -> ArrayMesh:
	const SIDES := 8
	# Lower outside, cut rim, inside of the rim, then down into the hollow.
	var profile := PackedVector2Array([
		Vector2(-.075,.012), Vector2(.075,.009),
		Vector2(.075,.0055), Vector2(.032,.0055),
	])
	var pale_edge := Color("#e6cb87")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 3:
		for side in SIDES:
			for corner in [Vector2i(0,0), Vector2i(0,1), Vector2i(1,1),
					Vector2i(0,0), Vector2i(1,1), Vector2i(1,0)]:
				var station: int = band + corner.x
				var ring := profile[station]
				var angle := TAU * posmod(side + corner.y, SIDES) / SIDES
				var radial := Vector3(cos(angle),0,sin(angle))
				var slant: float = radial.x * ring.y * .24 if station in [1,2] else 0.0
				var normal := radial if band == 0 else (Vector3(-.24,1,0).normalized() if band == 1 else -radial)
				var tint := Color("#ab8846").lerp(Color("#caac64"), float(corner.x)) if band == 0 else pale_edge
				if band == 2:
					tint = pale_edge.lerp(Color("#4b3b20"), float(corner.x))
				surface.set_normal(normal)
				surface.set_color(tint)
				surface.add_vertex(radial * ring.y + Vector3.UP * (ring.x + slant))
	var finish: StandardMaterial3D = town._material(Color.WHITE, .9)
	finish.vertex_color_use_as_albedo = true
	surface.set_material(finish)
	surface.index()
	return surface.commit()

func _barley_stem_mesh(stalk: CylinderMesh) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SECTIONS := 4
	for leaf in 2:
		var side := -1.0 if leaf == 0 else 1.0
		var root_height := -.08 if leaf == 0 else .109
		var reach := .295 if leaf == 0 else .233
		var rise := .135 if leaf == 0 else .116
		var first := leaf * (3 * SECTIONS + 1)
		for section in SECTIONS:
			var t := float(section) / SECTIONS
			var center := Vector3(side * (.007 + t * reach),
				root_height + rise * sin(t * PI) - .020 * t, side * .058 * t * t)
			var width := lerpf(.009, .030, sin(t * PI)) * (1.0 - .34 * t)
			var fold := sin(t * PI) * .014
			surface.set_color(Color("#a98f4a").lerp(Color("#c8ad67"), t))
			surface.add_vertex(center + Vector3(0,-fold,-width))
			surface.set_color(Color("#beaa5d").lerp(Color("#dcc384"), t))
			surface.add_vertex(center)
			surface.set_color(Color("#998143").lerp(Color("#bba05e"), t))
			surface.add_vertex(center + Vector3(0,-fold * .55,width))
		surface.set_color(Color("#cfb77d"))
		surface.add_vertex(Vector3(side * (.007 + reach),root_height - .020,side * .058))
		for row in SECTIONS - 1:
			var a := first + row * 3
			for band in 2:
				var left := a + band
				_add_leaf_triangle(surface,left,left + 3,left + 1,side)
				_add_leaf_triangle(surface,left + 1,left + 3,left + 4,side)
		var last := first + (SECTIONS - 1) * 3
		_add_leaf_triangle(surface,last,last + 3,last + 1,side)
		_add_leaf_triangle(surface,last + 1,last + 3,last + 2,side)
	surface.set_material(_barley_finish(Color.WHITE))
	surface.generate_normals()
	surface.index()
	var stem := stalk.surface_get_arrays(0)
	var positions: PackedVector3Array = stem[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = stem[Mesh.ARRAY_NORMAL]
	var offset: int = surface.commit_to_arrays()[Mesh.ARRAY_VERTEX].size()
	surface.set_color(Color("#bba052"))
	for i in positions.size():
		surface.set_normal(normals[i])
		surface.add_vertex(positions[i])
	for index in stem[Mesh.ARRAY_INDEX]:
		surface.add_index(offset + index)
	return surface.commit()

func _add_leaf_triangle(surface: SurfaceTool, a: int, b: int, c: int, side: float) -> void:
	surface.add_index(a)
	surface.add_index(b if side > 0 else c)
	surface.add_index(c if side > 0 else b)

func _barley_ear_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The tapered rachis links the grains to the stalk along the full ear.
	surface.set_color(Color("#b98c46"))
	for edge in 4:
		var step := Vector3.RIGHT.rotated(Vector3.UP, edge*PI*.5)
		var next := step.rotated(Vector3.UP, PI*.5)
		var lower := Vector3.DOWN * .084
		var upper := Vector3.UP * .104
		for point in [lower+step*.006, lower+next*.006, upper+step*.003,
				upper+step*.003, lower+next*.006, upper+next*.003]:
			surface.add_vertex(point)
	# One grain per node, alternating sides on a two-row barley ear.
	for index in 10:
		var side := 1.0 if index % 2 == 0 else -1.0
		var y := -.064 + index * .016
		var base := Vector3(0, y - .018, 0)
		var tip := Vector3(side * .032, y + .021, 0)
		var width := .014 - index * .00061
		var ring := PackedVector3Array([
			Vector3(side * .005, y, 0),
			Vector3(side * .018, y, width),
			Vector3(side * .033, y, 0),
			Vector3(side * .018, y, -width),
		])
		for edge in 4:
			var grain_color := Color("#d2a350") if edge % 2 == 0 else Color("#ebc878")
			surface.set_color(grain_color)
			var next := (edge + 1) % 4
			var first := ring[edge] if side > 0 else ring[next]
			var second := ring[next] if side > 0 else ring[edge]
			for point in [base, first, second, tip, second, first]:
				surface.add_vertex(point)
		# A darker root blends into a long, pale, pointed awn.
		var awn_offset := 1.0 if index % 4 < 2 else -1.0
		surface.set_color(Color("#caa15c"))
		surface.add_vertex(tip - Vector3.BACK*.0015)
		surface.add_vertex(tip + Vector3.BACK*.0015)
		surface.set_color(Color("#efd59b"))
		surface.add_vertex(tip + Vector3(side*(.037-index*.002), .126+index*.002, awn_offset*.019))
	surface.set_material(_barley_finish(Color.WHITE))
	surface.generate_normals()
	surface.index()
	return surface.commit()

# Standing plants have stable field indices. Only harvested sections need debris.
func _append_cut_section(key: Vector2i) -> void:
	var start := stubble.visible_instance_count
	for column in 10:
		_pose_barley(key.y, key.x * 10 + column, start + column * BARLEY_STEMS_PER_SLOT)
	stubble.visible_instance_count = start + CUT_STEMS_PER_SECTION
	straw.visible_instance_count = stubble.visible_instance_count

func _pose_barley(row: int, column: int, cut_start := -1) -> void:
	var x := -50.2+column*.408 + .12*sin(column*5.31+row*.88)
	var z := -5.2+row*1.77 + .13*cos(column*14.37+row)
	@warning_ignore("integer_division")
	var patch := (row / PATCH_ROWS) * PATCHES_ACROSS + column / PATCH_COLUMNS
	var first := ((row % PATCH_ROWS) * PATCH_COLUMNS + column % PATCH_COLUMNS) * BARLEY_STEMS_PER_SLOT
	var ripening_patch := .53 + .24 * sin(x * .19 + z * .13) + .18 * cos(x * .31 - z * .37)
	for stem in BARLEY_STEMS_PER_SLOT:
		var phase := column * 18.62 + row * .74 + stem * 2.07
		var height := .88 + .18 * sin(phase)
		var offset := stem - 1
		var root_point := Vector3(x + offset * .10, 0, z + offset * .32 + .09 * cos(phase))
		var basis := Basis.from_scale(Vector3(.76,height,.76))
		basis = basis.rotated(Vector3.UP, column * 2.4 + row + stem * 1.46)
		var lean := basis.rotated(Vector3.RIGHT, .115 * sin(phase * 1.23))
		lean = lean.rotated(Vector3.BACK, .16 * cos(phase * .73))
		var stem_center := root_point + lean.y * .31
		var maturity := clampf(ripening_patch + .11 * sin(phase * 2.3), 0.0, 1.0)
		var ear_basis := lean.rotated(lean.x.normalized(), lerpf(.04, .69, maturity))
		# Keep the pivot at the base of the ear so nodding cannot pull it off the stalk.
		var ear_base := root_point + lean.y * .601
		var ear_center := ear_base + ear_basis.y * .084
		if cut_start >= 0:
			stem_center.y = -1.0
			ear_center.y = -1.0
		barley[patch].set_instance_transform(first + stem,Transform3D(lean,stem_center))
		ears[patch].set_instance_transform(first + stem, Transform3D(ear_basis, ear_center))
		ears[patch].set_instance_color(first + stem, Color("#c7c394").lerp(Color("#fff0d4"), maturity))
		barley[patch].set_instance_color(first + stem, Color("#abb286").lerp(Color("#fff2da"), maturity))
		if cut_start < 0:
			continue
		var point := root_point
		point.y = .065 * height
		stubble.set_instance_transform(cut_start + stem,Transform3D(basis,point))
		var scatter := Vector3(.16 * sin(phase * 2.71),0,.20 * cos(phase * 1.61))
		point += scatter
		point.y = .016 + .005 * sin(phase)
		var fragment_scale := Vector3(.68 + absf(cos(phase)) * .45,1.0,.62 + absf(sin(phase)) * .61)
		var fragment_basis := Basis(Vector3.UP,phase * 1.32).scaled_local(fragment_scale)
		straw.set_instance_transform(cut_start + stem,Transform3D(fragment_basis,point))
		var field_index := (row * BARLEY_SLOTS_PER_ROW + column) * BARLEY_STEMS_PER_SLOT + stem
		var shade := .83 + .17 * cos(field_index * 3.13)
		straw.set_instance_color(cut_start + stem, Color(shade, shade, shade))

func checkpoint() -> Dictionary:
	return {
		"position": combine.position, "heading": combine.rotation.y,
		"cut": harvested.keys(), "delivered": delivered,
		"driving": driving, "cab_view": cab_view,
		"auger_progress": auger_progress, "unload_phase": unload_phase,
		"unload_timer": unload_timer,
	}

func restore(saved: Dictionary, resume_driver := true) -> void:
	var position: Variant = saved.get("position", COMBINE_HOME)
	var heading: Variant = saved.get("heading", COMBINE_HOME_HEADING)
	var cut: Variant = saved.get("cut", [])
	if not position is Vector3 or not position.is_finite() or not heading is float or not is_finite(heading) \
			or not cut is Array or cut.size() > LOAD_TARGET:
		return
	if not DRIVING_AREA.has_point(Vector2(position.x, position.z)) or (position.x > 18 and position.z > 3.8):
		return
	for key in cut:
		if not key is Vector2i or key.x < 0 or key.x > 15 or key.y < 0 or key.y > 15:
			return
	var restored := {}
	for key: Vector2i in cut:
		restored[key] = true
	if restored.size() != cut.size():
		return
	var saved_phase: Variant = saved.get("unload_phase", 0)
	var saved_progress: Variant = saved.get("auger_progress", 0.0)
	var saved_timer: Variant = saved.get("unload_timer", 0.0)
	if not saved_phase is int or saved_phase < 0 or saved_phase > 3 \
			or not saved_progress is float or not is_finite(saved_progress) or saved_progress < 0.0 or saved_progress > 1.0 \
			or not saved_timer is float or not is_finite(saved_timer) or saved_timer < 0.0 or saved_timer > GRAIN_TRANSFER_TIME:
		return
	for flag in ["driving", "delivered", "cab_view"]:
		if not saved.get(flag, false) is bool:
			return
	var was_delivered: bool = saved.get("delivered", false)
	if (was_delivered or saved_phase != 0) and restored.size() != LOAD_TARGET:
		return
	if (saved_phase in [1, 2] and was_delivered) or (saved_phase == 3 and not was_delivered):
		return

	# A profile change can interrupt unloading. Validate first, then use the
	# recovery exit so a failed landing leaves the current session intact.
	if driving and not leave(true):
		return
	var resume_cab: bool = resume_driver and saved.get("driving", false) and city.walker.visible and not city.scooter.visible
	for key: Vector2i in harvested:
		if not restored.has(key):
			for column in 10:
				_pose_barley(key.y, key.x * 10 + column)
	harvested = restored
	stubble.visible_instance_count = 0
	straw.visible_instance_count = 0
	for key: Vector2i in harvested:
		_append_cut_section(key)
	combine.position = Vector3(position.x, combine.position.y, position.z)
	combine.rotation.y = heading
	city.replace_building_bound(bounds_index, combine.global_transform * vehicle_bounds)
	delivered = was_delivered
	loaded = 0 if delivered else harvested.size()
	unload_phase = saved_phase if resume_cab else 0
	auger_progress = saved_progress if unload_phase != 0 else 0.0
	unload_timer = saved_timer if unload_phase == 2 else 0.0
	_pose_auger()
	cab_hinge.rotation.y = 0.0
	grate_beacon.visible = loaded == LOAD_TARGET
	parking_marker.visible = loaded == LOAD_TARGET
	_pose_grain_stream()
	if resume_cab:
		driving = true
		cab_view = saved.get("cab_view", false) == true
		_seat_operator()
		city.walker.hide()
	_update_cab_monitor(0.0)

func _process(delta: float) -> void:
	if not is_instance_valid(cab_hinge) or city.paused:
		return
	# Derive the target from current occupancy. No delayed callback can open
	# the door after a profile change, and boarding never waits on the hinge.
	var target := CAB_OPEN_ANGLE if city.mode == "playing" and can_board() else 0.0
	if not is_equal_approx(cab_hinge.rotation.y, target):
		cab_hinge.rotation.y = move_toward(cab_hinge.rotation.y, target, delta * CAB_OPEN_ANGLE / CAB_SWING_SECONDS)

func can_board() -> bool:
	return not driving and is_instance_valid(combine) and combine.is_visible_in_tree() \
		and is_instance_valid(city.walker) and city.walker.is_visible_in_tree() and not city.scooter.visible \
		and city.walker.global_position.distance_to(combine.to_global(CAB_LADDER_FOOT)) < CAB_BOARD_RADIUS

func board() -> void:
	if delivered:
		for key: Vector2i in harvested:
			for column in 10:
				_pose_barley(key.y, key.x * 10 + column)
		harvested.clear()
		stubble.visible_instance_count = 0
		straw.visible_instance_count = 0
		delivered = false
	driving = true
	_seat_operator()
	city.walker.hide()
	drive_speed = 0.0
	city.phone.receive("Stop beside the grain grate to unload." if loaded == LOAD_TARGET else "Harvest barley with the combine.")

func leave(recovery := false) -> bool:
	var landing := Vector3.ZERO
	var clear := false
	for offset in [CAB_LADDER_FOOT, Vector3(-4.4, 0, -2.25),
			Vector3(-4.4, 0, -3.0), Vector3(-4.4, 0, -1.5), Vector3(-5.0, 0, -2.25)]:
		landing = combine.to_global(offset)
		landing.y = city._foot_height(landing.x, landing.z)
		if city._on_foot_clear(landing):
			clear = true
			break
	if recovery and not clear:
		for site in [Vector2(20, 6.8), Vector2(-23, -6.8), Vector2(90, -24)]:
			landing = Vector3(site.x, city._foot_height(site.x, site.y), site.y)
			if city._on_foot_clear(landing):
				clear = true
				break
	if not clear or (unload_phase != 0 and not recovery):
		return false
	if recovery:
		unload_phase = 0
		auger_progress = 0.0
		unload_timer = 0.0
		_pose_grain_stream()
		_pose_auger()
	reaping = false
	driving = false
	operator.hide()
	city.walker.show()
	cab_view = false
	_set_steering_wheel_angle(0.0)
	_update_cab_controls(0.0, false, 1.0)
	drive_speed = 0.0
	_update_cab_monitor(0.0)
	city.walker.global_position = landing
	return true

func hint() -> String:
	if delivered:
		return tr("Barley delivered to Kornvik.")
	if loaded < LOAD_TARGET:
		return tr("Harvest barley with the combine.") + "  %d/%d" % [loaded,LOAD_TARGET]
	return tr("Stop beside the grain grate to unload.")

func _add_unloading_guide() -> void:
	parking_marker = Node3D.new()
	parking_marker.name = "Combine unloading stop guide"
	add_child(parking_marker)
	var yellow := Color("#ffce52")
	for x in [-1.4, 1.4]:
		city._make_box("Stop guide side", Vector3(.10,.012,3.8),
			UNLOAD_PARK + Vector3(x,-.008,0), yellow, false, parking_marker)
	for z in [-1.9, 1.9]:
		city._make_box("Stop guide end", Vector3(2.9,.012,.10),
			UNLOAD_PARK + Vector3(0,-.008,z), yellow, false, parking_marker)
	parking_marker.hide()

func _add_grain_stream() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = .038
	mesh.bottom_radius = .11
	mesh.height = 1.0
	mesh.radial_segments = 8
	grain_stream = MeshInstance3D.new()
	grain_stream.name = "Unloading barley stream"
	grain_stream.mesh = mesh
	grain_stream.material_override = city._material(Color("#e9c565"), .88)
	grain_stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grain_stream)
	grain_stream.hide()

func _extended_outlet() -> Vector3:
	var hinge := auger_pivot.global_position
	var extended_basis := auger_pivot.global_basis * Basis(Vector3.UP, AUGER_SWING_ANGLE - auger_pivot.rotation.y)
	return to_local(hinge + extended_basis * AUGER_OUTLET)

func _ready_to_unload() -> bool:
	if loaded != LOAD_TARGET or delivered or absf(drive_speed) > .20:
		return false
	var outlet := _extended_outlet()
	return absf(outlet.x - DELIVERY.x) <= UNLOAD_TOLERANCE.x \
		and absf(outlet.z - DELIVERY.z) <= UNLOAD_TOLERANCE.y

func _pose_grain_stream() -> void:
	if unload_phase != 2:
		grain_stream.hide()
		return
	var top := to_local(auger_pivot.to_global(AUGER_OUTLET))
	var bottom := DELIVERY + Vector3(0, .04, 0)
	var direction := bottom - top
	grain_stream.position = (top + bottom) * .5
	grain_stream.quaternion = Quaternion(Vector3.UP, direction.normalized())
	grain_stream.scale = Vector3(1, direction.length(), 1)
	grain_stream.show()

func advance(keys: Vector2, delta: float) -> void:
	reaping = false
	if unload_phase != 0:
		_advance_unload(delta)
		return
	if _ready_to_unload():
		drive_speed = 0.0
		unload_phase = 1
		unload_timer = 0.0
		_advance_unload(delta)
		city._save_checkpoint()
		return
	# A shorter visual lock than the real hydraulic steering suits digital controls.
	var previous_angle := steering_wheel_angle
	var previous_lever := drive_lever.rotation.x
	var steering := clampf(keys.x, -1.0, 1.0)
	_set_steering_wheel_angle(move_toward(steering_wheel_angle, steering * CAB_LOCK, delta * 8.0))
	var throttle := clampf(-keys.y, -1.0, 1.0)
	var braking := absf(drive_speed) > .05 and throttle * drive_speed < 0.0
	_update_cab_controls(0.0 if braking else throttle, braking, delta * 2.1)
	# Both hands and controls move with the cab. Seating always refits both arms.
	if previous_angle != steering_wheel_angle or previous_lever != drive_lever.rotation.x:
		_pose_operator_hands()
	drive_speed = move_toward(drive_speed, -keys.y * (3.4 if keys.y < 0 else 1.65), delta * 5.2)
	combine.rotate_y(-keys.x * delta * .91 * signf(drive_speed))
	var movement := -combine.basis.z * drive_speed * delta
	var next := combine.position + movement
	var point := Vector2(next.x,next.z)
	if not DRIVING_AREA.has_point(point) or (next.x > 18 and next.z > 3.8):
		_update_cab_monitor(0.0)
		return
	combine.position = next
	city.replace_building_bound(bounds_index, combine.global_transform * vehicle_bounds)
	for wheel: Node3D in wheel_pivots:
		wheel.rotate_x(drive_speed * delta / maxf(.2,wheel.position.y))
	if drive_speed > .05 and not delivered and loaded < LOAD_TARGET:
		for sample in [-1.8, 0.0, 1.8]:
			if loaded == LOAD_TARGET:
				break
			var header := to_local(combine.to_global(Vector3(sample,0,-3.55)))
			var crop := Vector2(header.x,header.z)
			if HARVEST_AREA.has_point(crop):
				reaping = true
				_cut_barley(crop)
		if reaping:
			_advance_reel(delta * drive_speed / .349)
	if _ready_to_unload():
		drive_speed = 0.0
		unload_phase = 1
		unload_timer = 0.0
		_advance_unload(delta)
		city._save_checkpoint()
		return
	_update_cab_monitor(drive_speed)

func _pose_auger() -> void:
	if not is_instance_valid(auger_pivot):
		return
	auger_pivot.rotation.y = AUGER_SWING_ANGLE * auger_progress
	vehicle_bounds = auger_sweep_bounds if unload_phase != 0 else folded_vehicle_bounds
	city.replace_building_bound(bounds_index, combine.global_transform * vehicle_bounds)

func _advance_unload(delta: float) -> void:
	if unload_phase == 1:
		auger_progress = move_toward(auger_progress, 1.0, maxf(delta, 0.0) / AUGER_OPEN_TIME)
		if auger_progress >= 1.0:
			unload_phase = 2
			unload_timer = 0.0
	elif unload_phase == 2:
		unload_timer += maxf(delta, 0.0)
		if unload_timer >= GRAIN_TRANSFER_TIME and not delivered:
			city.vehicle_audio.play_grain_delivery(self)
			city._reward_delivery(15)
			city.phone.record_delivery("Barley delivered to Kornvik.", "")
			city.phone.receive("Barley delivered to Kornvik.")
			loaded = 0
			delivered = true
			grate_beacon.hide()
			parking_marker.hide()
			unload_phase = 3
			unload_timer = 0.0
			city._save_checkpoint()
	elif unload_phase == 3:
		auger_progress = move_toward(auger_progress, 0.0, maxf(delta, 0.0) / AUGER_OPEN_TIME)
		if auger_progress <= 0.0:
			unload_phase = 0
			city._save_checkpoint()
	_pose_auger()
	_pose_grain_stream()
	_update_cab_monitor(0.0)

func _cut_barley(point: Vector2) -> void:
	if not HARVEST_AREA.has_point(point):
		return
	var row := clampi(roundi((point.y+5.2)/1.77),0,15)
	var section := clampi(floori((point.x+50.2)/4.08),0,15)
	var key := Vector2i(section,row)
	if harvested.has(key) or harvested.size() >= LOAD_TARGET:
		return
	harvested[key] = true
	loaded += 1
	_append_cut_section(key)
	if loaded == LOAD_TARGET:
		grate_beacon.show()
		parking_marker.show()
		city.phone.receive("Stop beside the grain grate to unload.")
