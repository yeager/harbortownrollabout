extends Node3D

const Mixer := preload("res://vehicles/concrete_mixer.gd")
const SITE := Vector3(-285, 0, 53)
const MIXER_DELIVERY_STOP := SITE + Vector3(-14.5, 0, 4)
const PUMP_PAD := SITE + Vector3(-13,0,0)
const PUMP_FORM := PUMP_PAD + Vector3(.94,0,5.55)
const PUMP_POUR_TIME := 5.0
const PUMP_FEED_PITCH := .37
const MAP_STOP := SITE + Vector3(1,0,-7)
const GATE_X := Vector2(SITE.x - 2.0, SITE.x + 11.0)
const TIMBER := Color("#c69860")
const FORM := Color("#856343")
const CONCRETE := Color("#9b9890")
const STEEL := Color("#596366")
const CYCLE := 40.0
const POUR_END := 21.0
const FRESH_CONCRETE_DENSITY := 2400.0
const FRESH_CONCRETE_DEPTH := .10
const FRESH_CONCRETE_LENGTH := 8.8
const FRESH_CONCRETE_EDGE := -20.5

var city: Node3D
var mixer: Node3D
var reverse_warning: AudioStreamPlayer3D
var wet_slab: MeshInstance3D
var supplied_concrete_kg := 0.0
var worker_reflector: ShaderMaterial
var drum_sound := AudioStreamPlayer3D.new()
var pour_sound := AudioStreamPlayer3D.new()
var pour_complete := AudioStreamPlayer3D.new()
var cycle_time := 9.0
var mixer_bounds_index: int

var pump_fill := 0.0
var pump_mixer: Node3D
var pump_mixer_bounds: int
var pump_slab: MeshInstance3D
var pump_stream: MeshInstance3D
var pump_chute_opening := 0.0

func build(town: Node3D, road_edge_z: float) -> void:
	city = town
	name = "ConstructionSite"
	position = SITE
	city.add_child(self)
	var front_edge := road_edge_z - SITE.z
	var rear_edge := 23.0
	var yard: MeshInstance3D = city._make_driving_surface("Construction gravel", Vector3(63,.14,rear_edge-front_edge),
		Vector3(0,-.09,(front_edge+rear_edge)*.5), Color("#9a8067"), true, self)
	yard.material_override = city._noise_material(Color("#826b55"), Color("#ad9474"), 3.0, .13)
	city.ground_finishes.append(yard.material_override)
	# The construction yard has an open perimeter; foundations keep their own collisions.
	_build_pump_station()
	for side in [-1, 1]:
		var line := MIXER_DELIVERY_STOP - SITE + Vector3(side * 1.65, -.012, 0)
		_box("Mixer delivery bay stripe", Vector3(.075, .012, 8.9), line, Color("#efd46b"))
	_plot(Vector3(-18,0,14),0)
	_plot(Vector3(0,0,14),1)
	_plot(Vector3(18,0,14),2)
	_worker(Vector2(-19,11.2), .7, Color("#e5ed43"))
	_worker(Vector2(-13,10), -1.7, Color("#ef8132"))
	_worker(Vector2(2,12), .5, Color("#e6ee45"))
	_worker(Vector2(22,6.9), PI, Color("#ef8132"))
	_worker(Vector2(24,11.8), -1.1, Color("#e5ed43"))
	for layer in range(4):
		for board in range(5):
			_box("Stacked sawn timber", Vector3(.19,.115,3.8),
				Vector3(9+board*.21,.08+layer*.117,8.2), TIMBER)
	var compact := preload("res://environment/skid_steer.glb").instantiate() as Node3D
	compact.name = "ParkedSkidSteer"
	compact.position = Vector3(17.8, -.02, 4.7)
	add_child(compact)
	var shell := compact.get_node("SiteLoader/SkidSteer") as MeshInstance3D
	city.building_bounds.append(shell.global_transform * shell.get_aabb())
	var loader := preload("res://vehicles/wheel_loader.glb").instantiate() as Node3D
	loader.name = "ParkedWheelLoader"
	loader.position = Vector3(25,-.02,0)
	loader.rotation.y = -.82
	add_child(loader)
	city.building_bounds.append(AABB(to_global(Vector3(22.5,-.24,-2.65)),Vector3(5,3.3,5.3)))
	var handler := preload("res://vehicles/merloo_p256.glb").instantiate() as Node3D
	handler.name = "ParkedMerlooP256"
	handler.position = Vector3(27.5, -.02, 19.3)
	add_child(handler)
	# This imported model faces +Z. Rotate the rim, spokes and column about the hub.
	var hub := handler.find_child("Cab steering wheel hub", true, false) as Node3D
	var pitch := Basis(Vector3.RIGHT, -1.16)
	var adjustment := Transform3D(pitch, hub.position - pitch * hub.position)
	for pattern in ["Cab steering wheel *", "Cab steering column"]:
		for part: Node3D in handler.find_children(pattern, "MeshInstance3D", true, false):
			part.transform = adjustment * part.transform
	city.building_bounds.append(AABB(to_global(Vector3(26.47, -.14, 15.98)), Vector3(2.06, 2.15, 5.18)))
	mixer = Mixer.new()
	add_child(mixer)
	mixer.build(city)
	mixer.add_traffic_headlights(city)
	reverse_warning = city._make_reverse_warning(mixer, Vector3(0, 1.15, 3.95))
	# Keep the approach away from the end of the distance fade.
	reverse_warning.max_distance = 55.0
	pour_complete.name = "PourComplete"
	pour_complete.stream = preload("res://audio/star_pickup.wav")
	pour_complete.bus = &"Traffic and radio"
	pour_complete.position = Vector3(0, 1.8, 3.8)
	pour_complete.unit_size = 4.0
	pour_complete.max_distance = 18.0
	mixer.add_child(pour_complete)
	for sound in [drum_sound, pour_sound]:
		sound.bus = &"Engines"
		sound.unit_size = 4.0
		sound.max_distance = 24.0
	mixer.drum.add_child(drum_sound)
	mixer.add_child(pour_sound)
	mixer_bounds_index = city.building_bounds.size()
	city.building_bounds.append(AABB())
	_update_delivery(0)

static func _pump_flow_mesh() -> CylinderMesh:
	var flow := CylinderMesh.new()
	flow.top_radius = .050
	flow.bottom_radius = .046
	flow.height = 1.0
	flow.radial_segments = 12
	flow.rings = 0
	flow.cap_bottom = false
	return flow

func _build_pump_station() -> void:
	var local_pad := PUMP_PAD - SITE
	var local_form := PUMP_FORM - SITE
	for side in [-1,1]:
		_box("Pump bay stripe",Vector3(.09,.012,8.9),local_pad+Vector3(side*2.15,-.012,0),Color("#efd46b"))
		_box("Pump form side",Vector3(.075,.35,1.30),local_form+Vector3(side*.65,.155,0),FORM)
		_box("Pump form end",Vector3(1.38,.35,.075),local_form+Vector3(0,.155,side*.65),FORM)
	pump_slab = _box("Pumped concrete", Vector3(1.22,.27,1.22),local_form,Color("#85827b"))
	pump_stream = MeshInstance3D.new()
	pump_stream.name = "Pump hose concrete stream"
	pump_stream.mesh = _pump_flow_mesh()
	pump_stream.material_override = pump_slab.material_override
	add_child(pump_stream)
	pump_mixer = Mixer.new()
	pump_mixer.name = "Pump supply mixer"
	add_child(pump_mixer)
	pump_mixer.build(city)
	pump_mixer.rotation.y = -PI*.5
	pump_mixer.position.y = -.02
	pump_mixer.update_mixer(0.0,1.0,false,0.0,0.0,PUMP_FEED_PITCH)
	var outlet: Vector3 = pump_mixer.to_local(pump_mixer.chute.to_global(Vector3(0,.065,Mixer.CHUTE_END)))
	var inlet := local_pad + Vector3(0,0,4.02)
	pump_mixer.position.x = inlet.x + outlet.z
	pump_mixer.position.z = inlet.z - outlet.x
	pump_mixer_bounds = city.building_bounds.size()
	city.building_bounds.append(AABB(to_global(pump_mixer.position + Vector3(-3.76,-.25,-1.35)),Vector3(8.11,4.4,2.7)))
	reset_pump()

func reset_pump() -> void:
	pump_chute_opening = 0.0
	pump_mixer.update_mixer(0.0,0.0,false,0.0,0.0)
	pump_stream.hide()
	set_pump_fill(0.0)

func set_pump_fill(fill: float) -> void:
	pump_fill = clampf(fill,0.0,1.0)
	pump_slab.scale.y = maxf(.001,pump_fill)
	pump_slab.position.y = -.02 + .135*pump_fill
	pump_slab.visible = pump_fill > 0.0

func update_pump(delta: float, hose_outlet: Vector3, ready: bool) -> bool:
	var supplying := ready and pump_fill < 1.0
	pump_chute_opening = move_toward(pump_chute_opening,1.0 if supplying else 0.0,delta * .9)
	var aimed := absf(hose_outlet.x-PUMP_FORM.x) < .47 and absf(hose_outlet.z-PUMP_FORM.z) < .47 and hose_outlet.y > .38
	var pouring := supplying and pump_chute_opening >= 1.0 and aimed
	pump_mixer.update_mixer(delta,pump_chute_opening,pouring,0.0,1.56,PUMP_FEED_PITCH)
	pump_stream.visible = pouring
	if not pouring:
		return false
	set_pump_fill(pump_fill + delta / PUMP_POUR_TIME)
	var floor_top := -.02 + .27*pump_fill
	pump_stream.scale.y = hose_outlet.y-floor_top
	pump_stream.global_position = Vector3(hose_outlet.x, floor_top + pump_stream.scale.y*.5,hose_outlet.z)
	return pump_fill >= 1.0

func _process(delta: float) -> void:
	if city.mode != "playing" or city.paused:
		drum_sound.stop()
		pour_sound.stop()
		pour_complete.stop()
		city.vehicle_audio.site_motor(city, mixer, city.vehicle_audio.mixer_profile, 0.0, delta)
		city._set_reverse_warning(reverse_warning, false)
		return
	var next_time := fposmod(cycle_time + delta, CYCLE)
	var current: AABB = city.building_bounds[mixer_bounds_index]
	var next := _mixer_bounds(next_time)
	var advancing := not is_equal_approx(next.position.z, current.position.z) or next.end.z > current.end.z + .0001
	if advancing and _player_blocks(current.merge(next)):
		# Keep the drum running while the driver waits for the route to clear.
		_update_delivery(delta)
		return
	var completed_pour := cycle_time < POUR_END and cycle_time + delta >= POUR_END
	cycle_time = next_time
	_update_delivery(delta)
	if completed_pour and city.vehicle_audio.in_earshot(city, pour_complete):
		pour_complete.volume_db = -12.0 - city.vehicle_audio.street_loss_db
		pour_complete.play()

func _mixer_z(time: float) -> float:
	var incoming := smoothstep(0.0, 8.0, time)
	var outgoing := smoothstep(24.0, 33.0, time)
	return lerpf(-6.0,5.0,incoming-outgoing)

func _chute_opening(time: float) -> float:
	return smoothstep(8.0,10.0,time) - smoothstep(POUR_END,24.0,time)

func _mixer_bounds(time: float) -> AABB:
	var rear_depth := lerpf(8.45, 10.2, _chute_opening(time))
	return AABB(to_global(Vector3(-19.5,-.28,_mixer_z(time)-4.14)), Vector3(3,4.37,rear_depth))

func _player_blocks(swept: AABB) -> bool:
	if city.boating or city.ferry_passenger or city.tram_mode != 0 or city.operating_excavator:
		return false
	if city.walker.visible:
		return swept.grow(.35).has_point(city.walker.global_position + Vector3.UP)
	if city.ambulance.visible:
		var extent: Vector2 = city._player_extent()
		var half_size := Vector3(extent.x+.25,0,extent.y+.25)
		var at: Vector3 = city.ambulance.global_position
		return swept.intersects(AABB(at - half_size, half_size * 2 + Vector3.UP * 2.5))
	return false

func _update_delivery(delta: float) -> void:
	var previous_z: float = mixer.position.z
	mixer.position = Vector3(-18,-.02,_mixer_z(cycle_time))
	var travel: float = mixer.position.z - previous_z if delta > 0.0 else 0.0
	city.vehicle_audio.site_motor(city, mixer, city.vehicle_audio.mixer_profile, travel, delta)
	city.vehicle_audio.site_warning(city, reverse_warning, travel > .0001)
	var discharging := cycle_time >= 10.0 and cycle_time < POUR_END
	var surface_y := wet_slab.position.y + wet_slab.get_aabb().end.y - mixer.position.y
	mixer.update_mixer(delta, _chute_opening(cycle_time), discharging, travel, surface_y)
	if delta > 0.0:
		drum_sound.volume_db = -19.0 - city.vehicle_audio.street_loss_db
		drum_sound.pitch_scale = 1.28 if discharging else .84
		_work_loop(drum_sound, "res://audio/mixer_drum.wav")
		if discharging:
			pour_sound.volume_db = -16.0 - city.vehicle_audio.street_loss_db
			pour_sound.position = mixer.falling_concrete.position
			_work_loop(pour_sound, "res://audio/concrete_flow.wav")
		elif pour_sound.playing:
			pour_sound.stop()
	city.replace_building_bound(mixer_bounds_index, _mixer_bounds(cycle_time))
	_update_foundation_fill()

func _work_loop(sound: AudioStreamPlayer3D, path: String) -> void:
	if not city.vehicle_audio.in_earshot(city, sound):
		if sound.playing:
			sound.stop()
	elif not sound.playing:
		if not sound.stream:
			sound.stream = city.vehicle_audio.loop(path)
		sound.play()

func set_foundation_supply(kg: float) -> void:
	if not is_equal_approx(supplied_concrete_kg, kg):
		supplied_concrete_kg = kg
		_update_foundation_fill()

func _update_foundation_fill() -> void:
	var automatic_width := lerpf(2.8, 6.6, smoothstep(10.0, POUR_END, cycle_time))
	var added_width := supplied_concrete_kg / (FRESH_CONCRETE_DENSITY * FRESH_CONCRETE_LENGTH * FRESH_CONCRETE_DEPTH)
	wet_slab.scale.x = automatic_width + added_width
	# Extend into the unfilled strip on the other side of the automatic pour.
	wet_slab.position.x = FRESH_CONCRETE_EDGE + (automatic_width - added_width) * .5

func _plot(at: Vector3, phase: int) -> void:
	var slab_top := .40 if phase else .20
	var slab_size := Vector3(10.0, slab_top+.02, 9)
	var center := at + Vector3(0,slab_top - slab_size.y*.5,0)
	city._make_driving_surface("House foundation %d" % (phase+1), slab_size, center, CONCRETE, true, self)
	if phase == 0:
		for side in [-1, 1]:
			_box("Formwork", Vector3(.14,.36,9.26), at+Vector3(side*5.02,.14,0), FORM)
			_box("Formwork", Vector3(10.23,.36,.14), at+Vector3(0,.14,side*4.53), FORM)
		var bars: Array[Transform3D] = []
		for i in range(25):
			bars.append(Transform3D(Basis().scaled(Vector3(.034,.026,8.8)), at+Vector3(-4.8+i*.40,.235,0)))
		for i in range(23):
			bars.append(Transform3D(Basis().scaled(Vector3(9.6,.026,.034)), at+Vector3(0,.244,-4.4+i*.40)))
		_batch("Rebar grid", bars, Color("#774939"))
		wet_slab = _box("Fresh concrete", Vector3(1,FRESH_CONCRETE_DEPTH,FRESH_CONCRETE_LENGTH),at+Vector3(-3.4,.235,0),Color("#85827b"))
		return
	var eave := 3.25
	var tall := phase == 2
	var studs: Array[Transform3D] = []
	const SIDE_X := 4.9
	const END_Z := 4.38
	const PLATE_DEPTH := .19
	const WALL_THICKNESS := .22
	const SIDE_INNER := SIDE_X - WALL_THICKNESS * .5
	const DOOR_HALF_WIDTH := 1.10
	for side in [-1, 1]:
		for i in range(15):
			var x := -4.9 + i*.7
			if side == -1 and absf(x) < 1.1:
				continue
			studs.append(Transform3D(Basis().scaled(Vector3(.13,2.85,.16)),at+Vector3(x,1.825,side*4.38)))
		_box("Wall top plate", Vector3(SIDE_X * 2.0 - PLATE_DEPTH,.16,PLATE_DEPTH),
			at + Vector3(0, eave, side * END_Z), TIMBER)
		_box("Wall top plate", Vector3(PLATE_DEPTH,.16,END_Z * 2.0 + PLATE_DEPTH),
			at + Vector3(side * SIDE_X, eave, 0), TIMBER)
		for i in range(1,13):
			studs.append(Transform3D(Basis().scaled(Vector3(.16,2.85,.13)),at+Vector3(side*4.9,1.825,-4.4+i*.68)))
		_wall(at + Vector3(side * SIDE_X, 1.83, 0), Vector3(WALL_THICKNESS,2.85,END_Z * 2.0 + WALL_THICKNESS))
	_wall(at + Vector3(0, 1.83, END_Z), Vector3(SIDE_INNER * 2.0,2.85,WALL_THICKNESS))
	for side in [-1, 1]:
		_wall(at + Vector3(side * (SIDE_INNER + DOOR_HALF_WIDTH) * .5, 1.83, -END_Z),
			Vector3(SIDE_INNER - DOOR_HALF_WIDTH,2.85,WALL_THICKNESS))
	_batch("Wall studs", studs, TIMBER)
	_box("Door header", Vector3(2.15,.25,.18),at+Vector3(0,2.70,-4.38),TIMBER)
	if not tall:
		_box("Temporary diagonal brace",Vector3(.14,3.5,.15),at+Vector3(-4.6,1.8,2.3),FORM).rotation.x = .62
		return
	for i in range(8):
		var z := -4.4+i*1.25
		var ridge := at+Vector3(0,5.72,z)
		for side in [-1,1]:
			_beam("Rafter", at+Vector3(side*5.16,eave,z), ridge,.16,TIMBER)
			_beam("Truss web", at+Vector3(side*2.5,eave,z), ridge,.11,TIMBER)
		_box("Truss tie",Vector3(10.2,.16,.16),at+Vector3(0,eave,z),TIMBER)
	for i in range(4):
		_box("Partial sheathing",Vector3(.12,2.80,1.07),at+Vector3(5.02,1.83,3.72-i*1.07),Color("#b28b5a"))
	for x in [13.0,16.3,19.7,23.0]:
		_box("Scaffold standard",Vector3(.095,3.7,.095),Vector3(x,1.85,8.34),STEEL)
	for height in [.6,2.4,3.48]:
		_box("Scaffold rail",Vector3(10.2,.072,.074),Vector3(18,height,8.34),STEEL)
	# Keep the collision on the rail line. The raised deck leaves the ground clear.
	_wall(Vector3(18,.9,8.34), Vector3(10.2,1.8,.095))
	_box("Scaffold deck",Vector3(10.0,.12,.76),Vector3(18,2.36,8.70),FORM)
	_beam("Scaffold side brace",Vector3(13,.35,8.34),Vector3(16.3,3.48,8.34),.072,STEEL)

func _worker(at: Vector2, yaw: float, colour: Color) -> void:
	var worker_index := find_children("ConstructionWorker*", "Node3D", false, false).size()
	city._make_walker("ConstructionWorker%d" % worker_index,0,0,1,colour,Color("#353c41"))
	var person: Node3D = city.walker_data.pop_back().actor
	person.reparent(self,false)
	var feet := to_global(Vector3(at.x, 0, at.y))
	feet.y = city._foot_height(feet.x, feet.z)
	person.global_position = feet
	person.rotation.y = yaw
	if worker_reflector == null:
		worker_reflector = ShaderMaterial.new()
		worker_reflector.shader = preload("res://characters/jacket_reflector.gdshader")
	var reflective := Color("#e7ede6")
	var sleeves: Material = city._material(Color("#303d4b"), .92, false, "cotton_jersey")
	var waist_band := MeshInstance3D.new()
	waist_band.name = "Reflective waist band"
	var waist_shape := CylinderMesh.new()
	waist_shape.top_radius = .188
	waist_shape.bottom_radius = .181
	waist_shape.height = .035
	waist_shape.radial_segments = 24
	waist_band.mesh = waist_shape
	waist_band.material_override = worker_reflector
	waist_band.position = Vector3(0,1.115,-.009)
	waist_band.scale.z = .76
	person.add_child(waist_band)
	for side in [-1, 1]:
		for face in [-1, 1]:
			var strip := _box("Reflective shoulder strip", Vector3(.029,.247,.018),
				Vector3(side*.096,1.249,face*.137),reflective,person)
			strip.rotation.z = side*.12
			strip.material_override = worker_reflector
		var arm: Node3D = person.get_meta("arms")[0 if side < 0 else 1]
		(arm.get_child(0) as MeshInstance3D).material_override = sleeves
		arm.rotation.x = .18 + .19 * float((worker_index + side + 1) % 3)
	_worker_helmet(person, Color("#ffe05d") if worker_index % 3 != 1 else Color("#fffaf0"))

func _worker_helmet(person: Node3D, colour: Color) -> void:
	var face := person.get_node("Face") as MeshInstance3D
	var finish: Material = city._material(colour, .35)
	var helmet := MeshInstance3D.new()
	helmet.name = "Helmet shell"
	var shell := SphereMesh.new()
	shell.radius = .131
	shell.height = .26
	shell.is_hemisphere = true
	shell.radial_segments = 24
	shell.rings = 10
	helmet.mesh = shell
	helmet.material_override = finish
	helmet.position = face.position + Vector3(0,.091,.002)
	helmet.scale = Vector3(face.scale.x, .74, face.scale.z)
	person.add_child(helmet)
	var brim := MeshInstance3D.new()
	brim.name = "Helmet brim"
	var rim := CylinderMesh.new()
	rim.top_radius = .131
	rim.bottom_radius = .128
	rim.height = .016
	rim.radial_segments = 28
	brim.mesh = rim
	brim.material_override = finish
	brim.position = helmet.position + Vector3(0,-.006,-.025)
	brim.scale = Vector3(face.scale.x, 1, 1.24*face.scale.z)
	person.add_child(brim)
	for side in [-1, 1]:
		_box("Helmet accessory slot", Vector3(.018,.021,.046),
			helmet.position + Vector3(side*.120*face.scale.x,.007,.024),colour.darkened(.44),person)

func _wall(at: Vector3, size: Vector3) -> void:
	var start := to_global(at-size*.5)
	start.y = -.22
	city.building_bounds.append(AABB(start,Vector3(size.x,at.y+size.y*.5+.22,size.z)))

func _box(label: String, size: Vector3, at: Vector3, colour: Color, parent: Node3D = self) -> MeshInstance3D:
	return city._make_box(label,size,at,colour,false,parent)

func _beam(label: String, start: Vector3, end: Vector3, width: float, colour: Color) -> void:
	var direction := end-start
	var beam := _box(label,Vector3(width,direction.length(),width),(start+end)*.5,colour)
	beam.quaternion = Quaternion(Vector3.UP,direction.normalized())

func _batch(label: String, parts: Array[Transform3D], colour: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	mesh.material = city._material(colour)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = parts.size()
	for i in parts.size():
		batch.set_instance_transform(i,parts[i])
	var objects := MultiMeshInstance3D.new()
	objects.name = label
	objects.multimesh = batch
	add_child(objects)
