extends Node3D

const START := Vector3(-243,0,63)
const LENGTH := 25.0
const WIDTH := 3.45
const SCREED := 2.85
const SPAWN := START + Vector3(SCREED,0,0)
const TASKS := ["Drive along the gravel lane to lay asphalt", "Drive past the cones and let the rollers compact the asphalt", "The new road is ready."]

var city: Node3D
var fresh: MeshInstance3D
var center: MeshInstance3D
var edges: Array[MeshInstance3D] = []
var large: Node3D
var small: Node3D
var large_parts: Array[Node] = []
var small_drums: Array[Node] = []
var roller_speeds := Vector2.ZERO
var roller_speed: Label3D
var roller_progress_display: Label3D
var tandem_speed: Label3D
var tandem_progress: Label3D
var roller_work_lights: Array[SpotLight3D] = []
var drum_finishes: Array[ShaderMaterial] = []
var roller_lamp_finish: StandardMaterial3D
var large_wiper: Node3D
var large_wiper_phase := 0.0
var laid := 0.0
var large_approach := 0.0
var small_approach := 0.0
var base_pass := 0.0
var edge_pass := 0.0
var other_edge_pass := 0.0
var edge_transfer := 0.0
var large_clear := 0.0
var bounds_index: int
var road_surface_index: int
var gravel_surface: AABB
var work_cones := Node3D.new()

func build(town: Node3D) -> void:
	city = town
	name = "PavingSite"
	position = START
	city.add_child(self)
	var gravel: MeshInstance3D = city._make_driving_surface("New road gravel base", Vector3(37,.12,7),
		Vector3(11,-.078,0),Color("#a19684"),true,self)
	gravel_surface = gravel.global_transform * gravel.get_aabb()
	road_surface_index = city.driving_surfaces.size()
	city.driving_surfaces.append(AABB(gravel_surface.position, Vector3.ZERO))
	gravel.material_override = city._noise_material(Color("#827968"),Color("#b7ad96"),7,.23)
	city.ground_finishes.append(gravel.material_override)
	var asphalt: ShaderMaterial = city._noise_material(Color("#27282a"),Color("#47474a"),17,.32)
	var compacted: ShaderMaterial = city._noise_material(Color("#303235"),Color("#393a3c"),21,.10)
	city.ground_finishes.append_array([asphalt,compacted])
	fresh = _strip(WIDTH,0.0,.01,asphalt)
	center = _strip(2.28,0.0,.016,compacted)
	edges.append(_strip(.585,-1.4325,.017,compacted))
	edges.append(_strip(.585,1.4325,.017,compacted))
	work_cones.name = "Work zone cones"
	add_child(work_cones)
	var cone_rubber: StandardMaterial3D = city._material(Color("#292925"),.88,false,"rubber")
	var cone_orange: StandardMaterial3D = city._material(Color("#ef8629"))
	var cone_reflector := ShaderMaterial.new()
	cone_reflector.shader = preload("res://environment/retroreflective_sheet.gdshader")
	cone_reflector.set_shader_parameter("tint",Color("#ebe8d3"))
	cone_reflector.set_shader_parameter("vertex_tint",false)
	for x in range(0,26,5):
		for side in [-1,1]:
			# Leave the exit at the far end open for the rollers.
			var cone_x := 28.5 if x == 25 and side > 0 else float(x)
			var at := Vector3(cone_x,0,side*2.65)
			var base: MeshInstance3D = city._make_box("Cone base",Vector3(.36,.039,.36),
				at+Vector3.UP*.022,Color.WHITE,false,work_cones)
			base.material_override = cone_rubber
			_cone_band(at,.044,.166,.151,.027,cone_rubber)
			for offset in [Vector2(-.144,-.144),Vector2(-.144,.144),Vector2(.144,-.144),Vector2(.144,.144)]:
				var pad: MeshInstance3D = city._make_box("Cone base corner pad",Vector3(.049,.013,.049),
					at+Vector3(offset.x,.046,offset.y),Color.WHITE,false,work_cones)
				pad.material_override = cone_rubber
			_cone_band(at,.24,.15,.038,.38,cone_orange)
			_cone_band(at,.223,.110,.091,.065,cone_reflector)
			_cone_band(at,.337,.077,.055,.075,cone_reflector)
	large = preload("res://vehicles/road_roller.glb").instantiate()
	small = preload("res://vehicles/tandem_roller.glb").instantiate()
	for machine in [large,small]:
		add_child(machine)
		machine.rotation.y = PI*.5
	large_parts = large.find_children("RearWheel*", "Node3D", true, false)
	large_parts.push_front(large.find_child("FrontDrum",true,false))
	small_drums.assign([small.find_child("FrontDrum",true,false),small.find_child("RearDrum",true,false)])
	var drum_steel := ShaderMaterial.new()
	drum_steel.shader = preload("res://environment/roller_drum_steel.gdshader")
	drum_steel.set_shader_parameter("steel_grain", preload("res://art/surfaces/brushed.png"))
	drum_finishes.append(drum_steel)
	for shell: MeshInstance3D in small.find_children("Drum shell*", "MeshInstance3D", true, false):
		shell.set_surface_override_material(0, drum_steel)
	var spray_steel: StandardMaterial3D = city._material(Color("#737f85"), .44, false, "brushed")
	spray_steel.metallic = .68
	var nozzle_polymer: StandardMaterial3D = city._material(Color("#a8462d"), .70)
	var nozzle_brass: StandardMaterial3D = city._material(Color("#bc9a56"), .40)
	nozzle_brass.metallic = .62
	for pattern in ["* spray bar", "* spray nozzle union*", "* spray hose coupling*"]:
		for part: MeshInstance3D in small.find_children(pattern, "MeshInstance3D", true, false):
			part.set_surface_override_material(0, spray_steel)
	for part: MeshInstance3D in small.find_children("* spray nozzle*", "MeshInstance3D", true, false):
		if " union" not in part.name:
			part.set_surface_override_material(0, nozzle_brass if " tip" in part.name else nozzle_polymer)
	fit_wide_drum(large)
	var spindle := large.find_child("Windscreen wiper spindle",true,false) as Node3D
	large_wiper = Node3D.new()
	large_wiper.name = "Roller wiper pivot"
	large.add_child(large_wiper)
	large_wiper.global_position = spindle.global_position
	for part_name in ["Windscreen wiper arm","Windscreen wiper blade frame","Windscreen wiper rubber edge"]:
		large.find_child(part_name,true,false).reparent(large_wiper)
	_build_roller_work_lights()
	city._fit_occupant_glazing(large,"* glazing*","Glass reflection")
	fit_roller_driver(large, "Road roller steering hub", .174)
	fit_roller_driver(small, "Steering wheel hub", .175)
	_build_roller_readouts()
	_build_tandem_readouts()
	bounds_index = city.building_bounds.size()
	city.building_bounds.append(AABB())
	city.building_bounds.append(AABB())
	restore(0, false)

func fit_wide_drum(machine: Node3D) -> void:
	var steel := ShaderMaterial.new()
	steel.shader = preload("res://environment/roller_drum_steel.gdshader")
	steel.set_shader_parameter("steel_grain", preload("res://art/surfaces/brushed.png"))
	var shell := machine.find_child("Drum shell", true, false) as MeshInstance3D
	steel.set_shader_parameter("drum_half_width", shell.get_aabb().size.y * .5)
	shell.set_surface_override_material(0, steel)
	drum_finishes.append(steel)

	var bearings := Node3D.new()
	bearings.name = "Stationary drum bearing covers"
	machine.add_child(bearings)
	var housing: StandardMaterial3D = city._material(Color("#41494c"), .63, false, "brushed")
	housing.metallic = .44
	var fastener: StandardMaterial3D = city._material(Color("#999b96"), .45)
	fastener.metallic = .66
	for side in [-1.0, 1.0]:
		var outward := Vector3.RIGHT * float(side)
		var center := Vector3(side * 1.370, .88, 1.40)
		var flange: MeshInstance3D = city._add_moored_round_fitting(bearings, "Bearing flange %s" % side,
			center - outward * .008, center + outward * .014, .124, housing)
		(flange.mesh as CylinderMesh).height = .022
		var cap: MeshInstance3D = city._add_moored_round_fitting(bearings, "Bearing dust cap %s" % side,
			center + outward * .012, center + outward * .033, .079, housing)
		(cap.mesh as CylinderMesh).height = .021
		for index in 6:
			var angle := TAU * index / 6
			var seat := center + Vector3(0, sin(angle), cos(angle)) * .108
			var bolt: MeshInstance3D = city._add_moored_round_fitting(bearings, "Bearing cover fastener",
				seat + outward * .013, seat + outward * .025, .014, fastener)
			(bolt.mesh as CylinderMesh).radial_segments = 6
			(bolt.mesh as CylinderMesh).height = .012

func update_drum_weather(wet: float) -> void:
	for finish in drum_finishes:
		finish.set_shader_parameter("wet", wet)

func fit_roller_driver(machine: Node3D, hub_name: String, rim_radius: float) -> void:
	var cushion := machine.find_child("Seat cushion",true,false) as MeshInstance3D
	var seat_back := machine.find_child("Seat back", true, false) as MeshInstance3D
	var upholstery: StandardMaterial3D = city._material(Color("#585d61"), .88, false, "wool_boucle")
	upholstery.uv2_scale = Vector3.ONE * 6.0
	cushion.set_surface_override_material(0, upholstery)
	seat_back.set_surface_override_material(0, upholstery)
	var driver: Node3D = city._add_seated_occupant(machine,"Road roller",Vector3.ZERO,true)
	driver.position = machine.to_local(cushion.to_global(Vector3.UP * cushion.get_aabb().end.y))
	driver.position.y -= .64 * driver.scale.y + .012
	var steering := machine.find_child(hub_name,true,false) as Node3D
	city._add_gripping_hands(driver)
	for arm: Node3D in driver.get_meta("arms"):
		var grip := steering.to_global(Vector3.LEFT * signf(arm.position.x) * rim_radius)
		city._fit_driver_arm(arm,grip)

func _build_roller_work_lights() -> void:
	roller_lamp_finish = StandardMaterial3D.new()
	roller_lamp_finish.albedo_color = Color("#e6ebe7")
	roller_lamp_finish.emission_enabled = true
	roller_lamp_finish.emission = Color("#fff4d8")
	var lamps := small.find_children("* work lamp*", "Node3D", true, false)
	lamps.append_array(large.find_children("* work lamp*", "Node3D", true, false))
	for lamp: Node3D in lamps:
		var lens := lamp.find_child("Lamp lens*", false, false) as MeshInstance3D
		if lens == null:
			continue
		lens.material_override = roller_lamp_finish
		var forward := lamp.name.begins_with("Front")
		var light := SpotLight3D.new()
		light.name = "Roller work beam"
		light.position.z = .073 if forward else -.073
		light.rotation.y = PI if forward else 0.0
		light.rotation.x = deg_to_rad(-26.0)
		light.light_color = Color("#fff4d8")
		light.spot_range = 8.0 if lamp.get_parent() == large else 6.0
		light.spot_angle = 33.0
		light.distance_fade_enabled = true
		light.distance_fade_begin = 30.0
		light.distance_fade_length = 10.0
		lamp.add_child(light)
		roller_work_lights.append(light)
	update_work_lights(0.0)

func update_work_lights(night: float) -> void:
	var work_darkness := 0.0 if stage() == 2 else night
	roller_lamp_finish.emission_energy_multiplier = 1.8*work_darkness
	for light in roller_work_lights:
		light.visible = work_darkness > .05
		light.light_energy = 1.6*work_darkness

func _strip(width: float, z: float, y: float, finish: Material) -> MeshInstance3D:
	var strip: MeshInstance3D = city._make_box("Asphalt surface",Vector3(1,.014,width),Vector3(0,y,z),Color.WHITE,false,self)
	strip.material_override = finish
	return strip

func _cone_band(at: Vector3, y: float, lower: float, upper: float, height: float, finish: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = lower
	mesh.top_radius = upper
	mesh.height = height
	mesh.radial_segments = 12
	var band := MeshInstance3D.new()
	band.mesh = mesh
	band.material_override = finish
	band.position = at + Vector3.UP*y
	work_cones.add_child(band)

func _cover(strip: MeshInstance3D, length: float, from_end := false) -> void:
	strip.visible = length > .005
	strip.scale.x = maxf(length,.001)
	strip.position.x = LENGTH - length*.5 if from_end else length*.5

func _finite_roller_values(passes: PackedFloat64Array) -> bool:
	for progress in passes:
		if not is_finite(progress):
			return false
	return true

func roller_progress() -> PackedFloat64Array:
	return PackedFloat64Array([large_approach, base_pass, large_clear, small_approach, edge_pass, edge_transfer, other_edge_pass])

func roller_wheel_angles() -> PackedFloat64Array:
	var angles := PackedFloat64Array()
	for axle: Node3D in large_parts + small_drums:
		angles.append(axle.rotation.x)
	return angles

func _build_roller_readouts() -> void:
	var display := large.find_child("Road roller display active area", true, false) as MeshInstance3D
	for decoration: MeshInstance3D in large.find_children("Display *", "MeshInstance3D", true, false):
		if not decoration.name.begins_with("Display soft key"):
			decoration.hide()
	roller_speed = _roller_readout(display, .013, .00038, Color("#e5f8ee"))
	roller_progress_display = _roller_readout(display, -.013, .00035, Color("#ffe39a"))

func _roller_readout(display: MeshInstance3D, row: float, size: float, tint: Color) -> Label3D:
	var surface := display.get_aabb()
	var center := surface.get_center()
	var at := Vector3(center.x, surface.end.y + .001, center.z + row)
	var readout: Label3D = city._station_sign("", at, size, tint, PI, display)
	readout.rotation.x = -PI * .5
	readout.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return readout

func _show_roller_readouts(speed_label: Label3D, progress_label: Label3D, speed: float, progress: float) -> void:
	var speed_text := tr("%d km/h") % roundi(speed * 3.6)
	var progress_text := "%d%%" % floori(progress * 100.0)
	if speed_label.text != speed_text:
		speed_label.text = speed_text
	if progress_label.text != progress_text:
		progress_label.text = progress_text

func _build_tandem_readouts() -> void:
	# Place the instrument ahead of the wheel so its rim does not cover the digits.
	for pattern in ["Dashboard *", "Tandem LCD*"]:
		for part: MeshInstance3D in small.find_children(pattern, "MeshInstance3D", true, false):
			part.position.z += .14
	var display := small.find_child("Dashboard status display", true, false) as MeshInstance3D
	display.material_override = city._material(Color("#18272a"), .78)
	for decoration: MeshInstance3D in small.find_children("Tandem LCD*", "MeshInstance3D", true, false):
		if not decoration.name.begins_with("Tandem LCD soft key"):
			decoration.hide()
	tandem_speed = _roller_readout(display, .011, .00032, Color("#e5f8ee"))
	tandem_progress = _roller_readout(display, -.012, .00030, Color("#ffe39a"))

func _update_roller_readouts(large_speed: float, small_speed: float) -> void:
	roller_speeds = Vector2(large_speed, small_speed)
	_show_roller_readouts(roller_speed, roller_progress_display, large_speed, base_pass / LENGTH)
	_show_roller_readouts(tandem_speed, tandem_progress, small_speed, (edge_pass + other_edge_pass) / (2.0 * LENGTH))

func restore(length: float, complete: bool, passes := PackedFloat64Array(), wheel_angles := PackedFloat64Array()) -> void:
	laid = clampf(length,0,LENGTH)
	large_approach = 1.0 if complete else 0.0
	small_approach = large_approach
	base_pass = LENGTH if complete else 0.0
	edge_pass = base_pass
	other_edge_pass = base_pass
	edge_transfer = 1.0 if complete else 0.0
	large_clear = 1.0 if complete else 0.0
	if not complete and laid >= LENGTH and passes.size() == 7 and _finite_roller_values(passes):
		large_approach = clampf(passes[0], 0, 1)
		base_pass = clampf(passes[1], 0, LENGTH)
		large_clear = clampf(passes[2], 0, 1)
		small_approach = clampf(passes[3], 0, 1)
		edge_pass = clampf(passes[4], 0, LENGTH)
		edge_transfer = clampf(passes[5], 0, 1)
		other_edge_pass = clampf(passes[6], 0, LENGTH)
	_pose_crew()
	var axles := large_parts + small_drums
	var valid_angles := laid >= LENGTH and wheel_angles.size() == axles.size() and _finite_roller_values(wheel_angles)
	for index in axles.size():
		var axle := axles[index] as Node3D
		axle.rotation.x = wrapf(wheel_angles[index], -PI, PI) if valid_angles else 0.0
	_display_surface()
	_update_roller_readouts(0.0, 0.0)
	update_work_lights(maxf(city.last_night, 0.0))

func stage() -> int:
	if other_edge_pass >= LENGTH: return 2
	return 1 if laid >= LENGTH else 0

func road_grip_at(world_position: Vector3) -> float:
	var at := Vector3(world_position.x, gravel_surface.get_center().y, world_position.z)
	if not gravel_surface.has_point(at):
		return 1.0
	var local := to_local(world_position)
	var on_finished_lane := stage() == 2 and local.x >= 0.0 and local.x <= LENGTH and absf(local.z) <= WIDTH * .5
	return 1.0 if on_finished_lane else .84

func pave(previous: Vector3, current: Vector3, forward: Vector3) -> void:
	if stage() != 0 or forward.x < .965 or current.x <= previous.x:
		return
	var tail := current - forward * SCREED
	var previous_tail := previous - forward * SCREED
	if absf(tail.z-START.z) > .36 or previous_tail.x > START.x+laid+.18:
		return
	var next := clampf(tail.x-START.x,0,LENGTH)
	if next > laid:
		laid = next
		_cover(fresh,laid)

func advance(delta: float) -> void:
	if laid < LENGTH or stage() == 2:
		return
	var old_large := large.transform
	var old_small := small.transform
	var previous_large_approach := large_approach
	var previous_base_pass := base_pass
	var previous_large_clear := large_clear
	var previous_small_approach := small_approach
	var previous_edge_pass := edge_pass
	var previous_edge_transfer := edge_transfer
	var previous_other_edge_pass := other_edge_pass
	if large_approach < 1.0:
		large_approach = move_toward(large_approach,1.0,delta*.45)
	elif base_pass < LENGTH:
		base_pass = move_toward(base_pass,LENGTH,delta*2.1)
	elif large_clear < 1.0:
		large_clear = move_toward(large_clear,1.0,delta*.36)
	elif small_approach < 1.0:
		small_approach = move_toward(small_approach,1.0,delta*.50)
	elif edge_pass < LENGTH:
		edge_pass = move_toward(edge_pass,LENGTH,delta*2.6)
	elif edge_transfer < 1.0:
		edge_transfer = move_toward(edge_transfer,1.0,delta*.65)
	else:
		other_edge_pass = move_toward(other_edge_pass,LENGTH,delta*2.6)
	_pose_crew()
	if _player_blocks(old_large,large,Vector3(2.7,3.4,5.1)):
		large_approach = previous_large_approach
		base_pass = previous_base_pass
		large_clear = previous_large_clear
	if _player_blocks(old_small,small,Vector3(1.45,2.9,3.1)):
		small_approach = previous_small_approach
		edge_pass = previous_edge_pass
		edge_transfer = previous_edge_transfer
		other_edge_pass = previous_other_edge_pass
	_pose_crew()
	for axle: Node3D in large_parts:
		_roll_axle(axle,old_large,large.transform,.72 if axle == large_parts[0] else .68)
	for axle: Node3D in small_drums:
		_roll_axle(axle,old_small,small.transform,.415)
	_display_surface()
	var speed_scale := 1.0 / delta if delta > 0.0 and stage() < 2 else 0.0
	_update_roller_readouts(large.position.distance_to(old_large.origin) * speed_scale,
		small.position.distance_to(old_small.origin) * speed_scale)
	if stage() == 2:
		update_work_lights(0.0)
		city._finish_paving_job()

func _roll_axle(axle: Node3D, from: Transform3D, to: Transform3D, radius: float) -> void:
	var direction := (from.basis.z + to.basis.z).normalized()
	var travel := ((to * axle.position) - (from * axle.position)).dot(direction)
	axle.rotate_object_local(Vector3.RIGHT,travel/radius)

func _pose_crew() -> void:
	large.position = Vector3(lerpf(-5.0,-1.40,large_approach)+base_pass+sin(large_clear*PI*.5)*1.6,
		0,(1.0-cos(large_clear*PI*.5))*4.55)
	large.rotation.y = (1.0-large_clear)*PI*.5
	var turn := edge_transfer*PI
	var exit_offset := smoothstep(LENGTH-3.0,LENGTH,other_edge_pass) * 1.12
	small.position = Vector3(lerpf(-5.0,-.97,small_approach)+edge_pass+sin(turn)*1.17-other_edge_pass-exit_offset,
		0,lerpf(-3.0,-1.14,small_approach)+(1.0-cos(turn))*1.14)
	small.rotation.y = PI*.5-turn
	city.replace_building_bound(bounds_index, _bounds(large,large.position,Vector3(2.7,3.4,5.1)))
	city.replace_building_bound(bounds_index+1, _bounds(small,small.position,Vector3(1.45,2.9,3.1)))

func _bounds(machine: Node3D, at: Vector3, dimensions: Vector3) -> AABB:
	var pose := Transform3D(machine.basis,to_global(at))
	return pose*AABB(Vector3(-dimensions.x*.5,-.15,-dimensions.z*.5),dimensions)

func _player_blocks(from: Transform3D, machine: Node3D, dimensions: Vector3) -> bool:
	if from.is_equal_approx(machine.transform):
		return false
	var footprint := AABB(Vector3(-dimensions.x*.5,-.15,-dimensions.z*.5),dimensions)
	var area := (global_transform * from * footprint).merge(_bounds(machine,machine.position,dimensions))
	if city.walker.visible:
		return area.grow(.26).has_point(city.walker.global_position+Vector3.UP)
	if city.ambulance.visible:
		var half_size: Vector2 = city._player_extent()
		var at: Vector3 = city.ambulance.global_position
		return area.intersects(AABB(at-Vector3(half_size.x,0,half_size.y),Vector3(half_size.x*2,3,half_size.y*2)))
	return false

func _display_surface() -> void:
	_cover(fresh,laid)
	_cover(center,base_pass)
	_cover(edges[0],edge_pass)
	_cover(edges[1],other_edge_pass,true)
	# The finished lane supports wheels at the rendered asphalt height.
	var asphalt_top := center.position.y + center.get_aabb().end.y
	var paved_lane := AABB(Vector3(0,0,-WIDTH*.5), Vector3(LENGTH,asphalt_top,WIDTH))
	var complete := stage() == 2
	# Keep the reserved index stable while the original gravel supports the unfinished lane.
	city.replace_driving_surface(road_surface_index,
		global_transform * paved_lane if complete else AABB(gravel_surface.position, Vector3.ZERO))
	work_cones.visible = not complete
