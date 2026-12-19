extends Node3D
## A road-side toy that protests while being winched and celebrates aboard.

const TITLE := "The stubborn toy car"
const DRIVE := "Drive the tow truck to the toy car at the square."
const LOAD := "Winch up the toy car"
const DONE := "Toot-toot! The toy car is on the flatbed."
const STOP := Vector3(18, 0, 2.35)
const PICKUP := Vector3(18, 0, 6.4)
const RADIUS := 4.0
const TIRE_RADIUS := .26
enum Stage { READY, WAITING, PULLING, LOADED }

var stage := Stage.READY
var toy: Node3D
var horn: AudioStreamPlayer3D
var melody: AudioStreamPlayer3D
var lights := StandardMaterial3D.new()
var wheels: Array[Node3D] = []
var road_pose := Transform3D.IDENTITY
var last_toot := -1

func active() -> bool:
	return stage in [Stage.WAITING, Stage.PULLING]

func start(city: Node3D) -> void:
	if toy == null:
		_build()
	if toy.get_parent() != self:
		toy.reparent(self, false)
	var ground: float = city._foot_height(PICKUP.x, PICKUP.z)
	toy.position = Vector3(PICKUP.x, ground, PICKUP.z)
	toy.rotation = Vector3.ZERO
	for wheel in wheels:
		wheel.rotation.x = 0
	lights.emission_enabled = false
	stage = Stage.WAITING
	show()

func reset() -> void:
	stage = Stage.READY
	if is_instance_valid(toy) and toy.get_parent() != self:
		toy.reparent(self, false)
	if is_instance_valid(horn):
		horn.stop()
		melody.stop()
	hide()

func near_stop(city: Node3D) -> bool:
	var point: Vector3 = city.ambulance.position
	return Vector2(point.x - STOP.x, point.z - STOP.z).length() < RADIUS

func begin_pull() -> void:
	stage = Stage.PULLING
	road_pose = toy.global_transform
	last_toot = -1

func pose_pull(city: Node3D, ramp: Node3D, elapsed: float) -> void:
	var truck: Node3D = city.ambulance
	var entry := ramp.to_global(Vector3(0, 0, 2.74))
	entry.y = city._surface_height(entry.x, entry.z)
	var deck := truck.to_global(Vector3(0, 0, city.RECOVERY_LOAD_POINT.z))
	var alignment := smoothstep(.38, 1.12, elapsed)
	var climb := smoothstep(1.12, 2.65, elapsed)
	var point := road_pose.origin.lerp(entry, alignment).lerp(deck, climb)
	var yaw := lerp_angle(0.0, truck.rotation.y + PI, alignment)
	var heading := Vector3.BACK.rotated(Vector3.UP, yaw)
	var front: float = city._winch_support_height(ramp, point + heading * .48)
	var rear: float = city._winch_support_height(ramp, point - heading * .48)
	toy.global_position = Vector3(point.x, lerpf(road_pose.origin.y, (front + rear) * .5, alignment), point.z)
	toy.rotation = Vector3(0, yaw, 0)
	toy.rotate_object_local(Vector3.RIGHT, -atan2(front - rear, .96) * alignment)
	var travel := Vector2(entry.x - road_pose.origin.x, entry.z - road_pose.origin.z).length() * alignment \
		+ Vector2(deck.x - entry.x, deck.z - entry.z).length() * climb
	for wheel in wheels:
		wheel.rotation.x = travel / TIRE_RADIUS
	var pulse := int(maxf(0.0, elapsed - .35) / .55)
	lights.emission_enabled = elapsed > .35 and fposmod(elapsed - .35, .55) < .20
	if pulse != last_toot and elapsed > .35:
		last_toot = pulse
		horn.play()

func finish(truck: Node3D, load_point: Vector3) -> void:
	stage = Stage.LOADED
	toy.reparent(truck, false)
	toy.position = load_point
	toy.rotation = Vector3(0, PI, 0)
	lights.emission_enabled = false
	horn.stop()
	melody.play()

func _build() -> void:
	toy = Node3D.new()
	toy.name = "Wooden toy racer"
	add_child(toy)
	var red := _paint(Color("#d53245"))
	var cream := _paint(Color("#fff1cc"))
	var tire := _paint(Color("#30313a"))
	var blue := _paint(Color("#2e6782"))
	lights.albedo_color = Color("#ffee9b")
	lights.emission = Color("#ffd15f")
	lights.emission_energy_multiplier = 1.7
	_oval(toy, Vector3(0, .35, 0), Vector3(.94, .46, 1.77), red)
	_oval(toy, Vector3(0, .55, .16), Vector3(.67, .32, .91), red)
	_oval(toy, Vector3(0, .66, .16), Vector3(.48, .21, .53), blue)
	_oval(toy, Vector3(0, .545, .53), Vector3(.20, .06, .62), cream)
	for side in [-1, 1]:
		_oval(toy, Vector3(side * .25, .385, .77), Vector3(.19, .13, .14), lights)
		for axle in [-1, 1]:
			var wheel := Node3D.new()
			wheel.position = Vector3(side * .42, TIRE_RADIUS, axle * .49)
			toy.add_child(wheel)
			wheels.append(wheel)
			_disk(wheel, Vector3.ZERO, TIRE_RADIUS, .15, tire)
			_disk(wheel, Vector3(side * .079, 0, 0), .174, .020, cream)
			_disk(wheel, Vector3(side * .092, 0, 0), .073, .021, red)
			_oval(wheel, Vector3(side * .103, .11, 0), Vector3(.021, .051, .065), blue)
	horn = AudioStreamPlayer3D.new()
	horn.bus = &"Traffic and radio"
	horn.stream = preload("res://audio/horn_classic_fastback.wav")
	horn.pitch_scale = 1.65
	horn.volume_db = -11.0
	toy.add_child(horn)
	melody = AudioStreamPlayer3D.new()
	melody.bus = &"Traffic and radio"
	melody.stream = preload("res://audio/star_pickup.wav")
	melody.pitch_scale = .92
	melody.volume_db = -7.0
	toy.add_child(melody)

func _paint(color: Color) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = .36
	return finish

func _oval(parent: Node3D, at: Vector3, dimensions: Vector3, finish: Material) -> void:
	var shape := SphereMesh.new()
	shape.radial_segments = 24
	shape.rings = 12
	_part(parent, at, shape, finish).scale = dimensions

func _disk(parent: Node3D, at: Vector3, radius: float, depth: float, finish: Material) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = depth
	shape.radial_segments = 24
	_part(parent, at, shape, finish).rotation.z = PI * .5

func _part(parent: Node3D, at: Vector3, shape: Mesh, finish: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = finish
	piece.position = at
	parent.add_child(piece)
	return piece
