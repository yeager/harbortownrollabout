extends RefCounted

const SITE := Vector3(-111.6,0,-24)
const APRON_WIDTH := 12.8
const POST_X := 2.34
const FLOOR := -.02
const DOOR := 3.06
const STREET_OFFSET := 21.65
const PORTAL_OFFSET := 7.0
const TOO_LARGE := "Too big for the car wash. Try a smaller car!"
const HEIGHT := 4.65
const ENVELOPE := AABB(SITE + Vector3(-DOOR,-1,-7),Vector3(DOOR*2,8,14))

var hall: Node3D
var west: Node3D
var east: Node3D
var crown: Node3D
var mist := MultiMeshInstance3D.new()
var lamps := MultiMeshInstance3D.new()
var ready := StandardMaterial3D.new()
var occupied := StandardMaterial3D.new()
var moved := false
var vehicle_height := 0.0
var too_large := false

func build(city) -> void:
	hall = preload("res://environment/wash_hall.glb").instantiate()
	hall.position = SITE + Vector3.UP*FLOOR
	city.add_child(hall)
	var shell := hall.find_child("Hall and guide rails", true, false) as MeshInstance3D
	var coating := shell.get_active_material(0).duplicate() as StandardMaterial3D
	# Use the authored UV islands so the shell needs only one sample per map.
	coating.uv1_scale = Vector3(12, 12, 1)
	coating.normal_enabled = true
	coating.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	coating.normal_scale = .36
	coating.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	coating.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	coating.roughness = .49
	coating.cull_mode = BaseMaterial3D.CULL_BACK
	shell.material_override = coating
	var windows := hall.find_child("Insulated windows", true, false) as MeshInstance3D
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://environment/wash_glass.gdshader")
	windows.material_override = glass
	west = hall.find_child("West roller",true,false)
	east = hall.find_child("East roller",true,false)
	crown = hall.find_child("Crown roller",true,false)
	var textile := ShaderMaterial.new()
	textile.shader = preload("res://environment/wash_textile.gdshader")
	textile.set_shader_parameter("weave", preload("res://art/surfaces/weave.png"))
	for roller: MeshInstance3D in hall.find_children("*roller textile", "MeshInstance3D", true, false):
		roller.material_override = textile
	var half_lot: float = 24.0-city.ROAD_HALF-2.8
	city._make_driving_surface("Wash apron",Vector3(APRON_WIDTH,.12,half_lot*2),
		SITE+Vector3.DOWN*.08,Color.WHITE).material_override = city.road_finish
	city.canopy_camera_bounds.append(AABB(SITE+Vector3(-4.2,5.42,-7.03),Vector3(8.4,1.61,14.06)))
	# Both entrances share one signal surface and a single chevron batch.
	var lens := CylinderMesh.new()
	lens.radial_segments = 12
	lens.rings = 1
	lens.top_radius = .104
	lens.bottom_radius = .104
	lens.height = .016
	lamps.name = "Wash signals"
	lamps.multimesh = MultiMesh.new()
	lamps.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	lamps.multimesh.mesh = lens
	lamps.multimesh.instance_count = 4
	ready.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	occupied.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ready.albedo_color = Color("#38ff96")
	occupied.albedo_color = Color("#ff4035")
	lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hall.add_child(lamps)
	var stripes := MultiMeshInstance3D.new()
	stripes.name = "Wash chevrons"
	stripes.multimesh = MultiMesh.new()
	stripes.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var mark := BoxMesh.new()
	mark.size = Vector3(.158,.008,1.26)
	stripes.multimesh.mesh = mark
	stripes.multimesh.instance_count = 8
	stripes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hall.add_child(stripes)
	var i := 0
	for side in [-1,1]:
		for x in [-3.58,3.58]:
			lamps.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(x,0,side*7.077)))
			i += 1
	update_signals(false)
	i = 0
	for side in [-1,1]:
		var sign_text: Label3D = city._station_sign("Car wash",Vector3(0,6.32,side*7.062),
			.011,Color.WHITE,PI if side < 0 else 0.0,hall)
		sign_text.double_sided = false
		city._size_world_sign(sign_text,4.27)
		var left := -4.15 if side < 0 else DOOR
		city.building_bounds.append(AABB(SITE+Vector3(left,-1,-7),Vector3(4.15-DOOR,8,14)))
		# Include the swept space behind each soft side brush in the wall buffer.
		var flank := -DOOR if side < 0 else 2.17
		city.roadside_solids.append(AABB(SITE+Vector3(flank,-1,-2.04),Vector3(DOOR-2.17,7,1.06)))
		for distance in [9.5,12.5]:
			var arrow := Vector3(0,.01,side*distance)
			for wing in [-1,1]:
				var pose := Transform3D(Basis(Vector3.UP,side*wing*PI*.25),arrow+Vector3(wing*.44,0,0))
				stripes.multimesh.set_instance_transform(i,pose)
				i += 1

func update_signals(busy: bool) -> void:
	var stop := busy or too_large
	lamps.material_override = occupied if stop else ready
	lamps.position.y = 2.738 if stop else 2.158

func install_spray(jets: Array[CPUParticles3D]) -> void:
	# The stationary mist cone remains legible between individual moving droplets.
	var fan := CylinderMesh.new()
	fan.height = 1.38
	fan.top_radius = .184
	fan.bottom_radius = .013
	fan.radial_segments = 8
	fan.rings = 0
	fan.cap_top = false
	fan.cap_bottom = false
	var water := StandardMaterial3D.new()
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color = Color(.76,.91,1,.28)
	mist.material_override = water
	mist.name = "Nozzle mist"
	mist.multimesh = MultiMesh.new()
	mist.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mist.multimesh.mesh = fan
	mist.multimesh.instance_count = jets.size()
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in jets.size():
		var jet := jets[i]
		var along := (jet.global_basis*jet.direction).normalized()
		var base := hall.to_local(jet.global_position)
		var orientation := Basis(Quaternion(Vector3.UP,along))
		mist.multimesh.set_instance_transform(i,Transform3D(orientation,base+along*.69))
	mist.hide()
	hall.add_child(mist)

func fit_vehicle(bounds: AABB) -> void:
	vehicle_height = bounds.end.y
	too_large = vehicle_height > HEIGHT or maxf(-bounds.position.x,bounds.end.x) > 2.07
	reset()
	update_signals(false)

func reset() -> void:
	if mist.visible:
		mist.hide()
		update_signals(false)
	if not moved: return
	west.position.x = -2.684
	east.position.x = 2.684
	crown.position.y = 5.223
	moved = false
	update_signals(false)

func run(city,delta: float) -> void:
	# Leave the brushes retracted for wide loads, articulated vehicles and riders.
	var half: float = city.player_half_size.x
	var reach := maxf(city.front_reach,city.rear_reach)
	var offset: float = absf(city.ambulance.position.x-SITE.x)
	var edge: float = half+offset+absf(city.ambulance.basis.z.x)*reach
	if edge > 1.94 or reach > 4.2 or half < .78 or vehicle_height > 3.2 or vehicle_height < 1.3:
		if moved: reset()
		if not mist.visible:
			mist.show()
			update_signals(true)
		return
	if not moved:
		mist.show()
		update_signals(true)
	moved = true
	var span := move_toward(west.position.x,-edge-.55,delta*1.35)
	west.position.x = minf(span,-edge-.55)
	east.position.x = -west.position.x
	crown.position.y = move_toward(crown.position.y,vehicle_height+.56,delta*1.98)
	west.rotate_y(delta*5.5)
	east.rotate_y(-delta*5.5)
	crown.rotate_x(delta*4.8)

func turn_radius(city) -> float:
	# Match the bicycle steering model in _drive and leave room to unwind the wheel.
	var wheelbase: float = city.VEHICLE_WHEELBASES[city.vehicle_index]
	var minimum := maxf(city._road_route_left_turn_radius(),wheelbase/tan(deg_to_rad(33.0)))
	# Preserve a straight approach before the leading bumper reaches the portal.
	var budget: float = STREET_OFFSET-PORTAL_OFFSET-city.front_reach-.35
	return maxf(minimum,minf(budget,maxf(5.0,minimum+.3)))

func near_gate(at: Vector3) -> bool:
	return absf(at.x-SITE.x)<DOOR and absf(at.z-SITE.z)<19.2

func route(city,start: Vector2,heading: Vector2,live := false) -> PackedVector2Array:
	var bay := Vector2(SITE.x,SITE.z)
	var side := 1.0 if start.y>SITE.z else -1.0
	if too_large and not heading.is_zero_approx():
		bay.y += side*minf(16.0,8.0+city.front_reach)
	if absf(start.x-bay.x)<DOOR and absf(start.y-SITE.z)<19.3 and (heading.is_zero_approx() or absf(heading.x)<.09):
		return PackedVector2Array([start,bay])
	var entry := Vector2(SITE.x,SITE.z)+Vector2(0,side*STREET_OFFSET)
	if heading.is_zero_approx():
		var walk: PackedVector2Array = city.navigator.path(start,entry)
		walk.append(bay)
		return walk
	var direction := Vector2.LEFT*side
	var radius := turn_radius(city)
	var lineup := entry-direction*radius
	var bend := PackedVector2Array()
	for step in 13:
		var angle := PI*.5*step/12.0
		var sample := lineup-Vector2(sin(angle),1.0-cos(angle))*side*radius
		# A rejected bus stops before its arc would finish. Never guide it past the stop.
		if (sample.y-bay.y)*side<=0: break
		bend.append(sample)
	bend.append(bay)
	# Retain the remaining arc after the front has entered the driveway.
	var offset := (start-lineup)*side
	if offset.x>=-radius-DOOR and offset.x<.9 and offset.y<=.85 and heading.y*side<-.02:
		return city._remaining_route(start,bend)
	var path: PackedVector2Array
	if live:
		path = city.navigator.driving_path(start,lineup,heading,true,direction,city._road_route_left_turn_radius())
	else:
		path = city.navigator.path(start,lineup,heading,true,direction,city._road_route_left_turn_radius())
	path.append_array(bend.slice(1))
	return path
