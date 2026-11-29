extends Node3D

const Mixer := preload("res://vehicles/concrete_mixer.gd")
const SITE := Vector3(-285, 0, 53)
const MAP_STOP := SITE + Vector3(1,0,-7)
const TIMBER := Color("#c69860")
const FORM := Color("#856343")
const CONCRETE := Color("#9b9890")
const STEEL := Color("#596366")
const CYCLE := 40.0

var city: Node3D
var mixer: Node3D
var wet_slab: MeshInstance3D
var cycle_time := 9.0
var mixer_bounds_index: int

func build(town: Node3D) -> void:
	city = town
	name = "ConstructionSite"
	position = SITE
	city.add_child(self)
	var yard: MeshInstance3D = city._make_driving_surface("Construction gravel", Vector3(63,.14,34),
		Vector3(0,-.09,6), Color("#9a8067"), true, self)
	yard.material_override = city._noise_material(Color("#826b55"), Color("#ad9474"), 3.0, .13)
	for x in [-31.2, 31.2]:
		_fence(Vector3(x,0,7.4),31.2, true)
	_fence(Vector3(0,0,22.8),62, false)
	for x in [-27, -6, 21]:
		_fence(Vector3(x,0,-8.15),8 if x != 21 else 20, false)
	_plot(Vector3(-18,0,14),0)
	_plot(Vector3(0,0,14),1)
	_plot(Vector3(18,0,14),2)
	_worker(Vector3(-19,.20,11.2), .7, Color("#e5ed43"))
	_worker(Vector3(-13,-.02,10), -1.7, Color("#ef8132"))
	_worker(Vector3(2,.4,12), .5, Color("#e6ee45"))
	_worker(Vector3(20,-.02,6.9), PI, Color("#ef8132"))
	_worker(Vector3(24,-.02,11.8), -1.1, Color("#e5ed43"))
	for layer in range(4):
		for board in range(5):
			_box("Stacked sawn timber", Vector3(.19,.115,3.8),
				Vector3(9+board*.21,.08+layer*.117,8.2), TIMBER)
	var loader := preload("res://vehicles/wheel_loader.glb").instantiate() as Node3D
	loader.name = "ParkedWheelLoader"
	loader.position = Vector3(25,-.02,0)
	loader.rotation.y = -.82
	add_child(loader)
	city.building_bounds.append(AABB(to_global(Vector3(22.5,-.24,-2.65)),Vector3(5,3.3,5.3)))
	mixer = Mixer.new()
	add_child(mixer)
	mixer.build(city)
	mixer_bounds_index = city.building_bounds.size()
	city.building_bounds.append(AABB())
	_update_delivery(0)

func _process(delta: float) -> void:
	if city.mode != "playing" or city.paused:
		return
	var next_time := fposmod(cycle_time + delta, CYCLE)
	var current: AABB = city.building_bounds[mixer_bounds_index]
	var next := _mixer_bounds(next_time)
	var advancing := not is_equal_approx(next.position.z, current.position.z) or next.end.z > current.end.z + .0001
	if advancing and _player_blocks(current.merge(next)):
		# Keep the drum running while the driver waits for the route to clear.
		_update_delivery(delta)
		return
	cycle_time = next_time
	_update_delivery(delta)

func _mixer_z(time: float) -> float:
	var incoming := smoothstep(0.0, 8.0, time)
	var outgoing := smoothstep(24.0, 33.0, time)
	return lerpf(-6.0,5.0,incoming-outgoing)

func _chute_opening(time: float) -> float:
	return smoothstep(8.0,10.0,time) - smoothstep(21.0,24.0,time)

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
	var discharging := cycle_time >= 10.0 and cycle_time < 21.0
	var surface_y := wet_slab.position.y + wet_slab.get_aabb().end.y - mixer.position.y
	mixer.update_mixer(delta, _chute_opening(cycle_time), discharging, travel, surface_y)
	city.building_bounds[mixer_bounds_index] = _mixer_bounds(cycle_time)
	var poured_width := lerpf(2.8,6.6,smoothstep(10.0,21.0,cycle_time))
	wet_slab.scale.x = poured_width
	wet_slab.position.x = -18.5 + poured_width*.5 - 2.0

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
		wet_slab = _box("Fresh concrete", Vector3(1,.10,8.8),at+Vector3(-3.4,.235,0),Color("#85827b"))
		return
	var eave := 3.25
	var tall := phase == 2
	var studs: Array[Transform3D] = []
	for side in [-1, 1]:
		for i in range(15):
			var x := -4.9 + i*.7
			if side == -1 and absf(x) < 1.1:
				continue
			studs.append(Transform3D(Basis().scaled(Vector3(.13,2.85,.16)),at+Vector3(x,1.825,side*4.38)))
		_box("Wall top plate", Vector3(10,.16,.19), at+Vector3(0,eave,side*4.38),TIMBER)
		_box("Wall top plate", Vector3(.19,.16,8.8), at+Vector3(side*4.9,eave,0),TIMBER)
		for i in range(1,13):
			studs.append(Transform3D(Basis().scaled(Vector3(.16,2.85,.13)),at+Vector3(side*4.9,1.825,-4.4+i*.68)))
		_wall(at+Vector3(side*4.9,1.83,0),Vector3(.22,2.85,8.8))
	_wall(at+Vector3(0,1.83,4.38),Vector3(10,2.85,.22))
	for side in [-1, 1]:
		_wall(at+Vector3(side*3.05,1.83,-4.38),Vector3(3.9,2.85,.22))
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
	_box("Scaffold deck",Vector3(10.0,.12,.76),Vector3(18,2.36,8.70),FORM)
	_beam("Scaffold side brace",Vector3(13,.35,8.34),Vector3(16.3,3.48,8.34),.072,STEEL)

func _worker(at: Vector3, yaw: float, colour: Color) -> void:
	city._make_walker("ConstructionWorker",0,0,1,colour,Color("#353c41"))
	var person: Node3D = city.walker_data.pop_back().actor
	person.reparent(self,false)
	person.position = at
	person.rotation.y = yaw
	_box("Reflective waist band", Vector3(.365,.055,.233),Vector3(0,1.11,0),Color("#e7ede6"),person)
	var helmet := MeshInstance3D.new()
	var shell := SphereMesh.new()
	shell.radius = .127
	shell.height = .136
	shell.radial_segments = 12
	shell.rings = 6
	helmet.mesh = shell
	helmet.material_override = city._material(Color("#ffe05d") if colour.r > .9 else Color("#fffaf0"))
	helmet.position = Vector3(0,1.74,0)
	person.add_child(helmet)
	_box("Helmet brim",Vector3(.24,.026,.26),Vector3(0,1.71,.022),Color("#e8c845"),person)
	for arm: Node3D in person.get_meta("arms"):
		arm.rotation.x = .44

func _fence(at: Vector3, span: float, along_z: bool) -> void:
	var parts: Array[Transform3D] = []
	for i in range(ceili(span/.32)+1):
		var offset := minf(i*.32,span) - span*.5
		parts.append(Transform3D(Basis().scaled(Vector3(.027,1.54,.027)),
			at+Vector3(0 if along_z else offset,.88,offset if along_z else 0)))
	for height in [.16,.58,1.17,1.62]:
		parts.append(Transform3D(Basis().scaled(Vector3(.055 if along_z else span,.045,span if along_z else .055)),
			at+Vector3.UP*height))
	_batch("Temporary site fence",parts,STEEL)
	_wall(at+Vector3.UP*.9,Vector3(.10 if along_z else span,1.8,span if along_z else .10))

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
