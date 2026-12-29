extends RefCounted

const SHOE_COUNT := 44
const SPROCKET_TEETH := 12
const TRACK_CENTER := 1.17
const RETURN_ORIENTATION := Basis(Vector3.RIGHT, Vector3.DOWN, Vector3.FORWARD)

var circuit := Curve3D.new()
var belts: Array[MultiMeshInstance3D] = []
var offsets := Vector2.ZERO
var sprockets: Array[Node3D] = []
var dozer_rollers: Array[Node3D] = []
var paver_rollers: Array[Node] = []
var lower_run := Vector2.ZERO
var upper_run := Vector2.ZERO
var shoe_count := SHOE_COUNT
var track_center := TRACK_CENTER

func fit(model: Node3D) -> void:
	circuit.bake_interval = .025
	circuit.up_vector_enabled = false
	var corners := model.find_children("TrackCorner*", "Node3D", true, false)
	corners.sort_custom(func(a: Node, b: Node) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)
	for corner: Node3D in corners:
		circuit.add_point(model.to_local(corner.global_position))
	circuit.add_point(circuit.get_point_position(0))
	var template := model.find_child("TrackShoeTemplate", true, false) as MeshInstance3D
	template.hide()
	for suffix in ["Negative", "Positive"]:
		sprockets.append(model.find_child("DriveSprocketPivot" + suffix, true, false) as Node3D)
		var static_name: String = "TrackBelt" + suffix
		var static_belt := model.find_child(static_name, true, false) as MeshInstance3D
		static_belt.hide()
		_add_belt(static_name + "Animated", model, template.mesh)
	_fit_dozer_rollers(model)
	_update_belts()

func _fit_dozer_rollers(model: Node3D) -> void:
	var hubs := model.find_children("Machined wheel hub*", "MeshInstance3D", true, false)
	hubs.append_array(model.find_children("Hub cap*", "MeshInstance3D", true, false))
	for tyre: MeshInstance3D in model.find_children("Steel road wheel*", "MeshInstance3D", true, false):
		var carrier := tyre.get_parent() as Node3D
		if carrier in sprockets:
			continue
		var bounds := tyre.transform * tyre.get_aabb()
		var pivot := Node3D.new()
		pivot.name = "Track road wheel pivot"
		carrier.add_child(pivot)
		pivot.position = bounds.get_center()
		pivot.set_meta("radius", bounds.size.y * .5)
		tyre.reparent(pivot)
		for hub: MeshInstance3D in hubs:
			if hub.get_parent() == carrier and signf(hub.position.x) == signf(pivot.position.x) \
					and Vector2(hub.position.y, hub.position.z).is_equal_approx(Vector2(pivot.position.y, pivot.position.z)):
				hub.reparent(pivot)
		dozer_rollers.append(pivot)

func fit_paver(model: Node3D) -> void:
	paver_rollers = model.find_children("PaverTrackRoller*", "Node3D", true, false)
	track_center = 1.07
	circuit.bake_interval = .025
	circuit.up_vector_enabled = false
	# Match the paver's two equal-radius end rollers and flat upper and lower runs.
	for end in [1,-1]:
		for i in range(13):
			var angle := PI * i / 12.0
			circuit.add_point(Vector3(0,.375+end*.28*cos(angle),-.05+end*(1.12+.28*sin(angle))))
	circuit.add_point(circuit.get_point_position(0))
	shoe_count = roundi(circuit.get_baked_length()/.145)
	var template := model.find_child("Track shoe detailed template",true,false) as MeshInstance3D
	for pattern in ["Track shoe*","End track shoe*"]:
		for part: MeshInstance3D in model.find_children(pattern,"MeshInstance3D",true,false):
			part.hide()
	for side in ["Left","Right"]:
		_add_belt("PaverTrack"+side,model,template.mesh)
	_update_belts()

static var sled_shoe: ArrayMesh


static func _sled_shoe() -> ArrayMesh:
	if sled_shoe:
		return sled_shoe
	# Local negative Y points away from the closed track. The wider roots
	# tuck into the rubber belt and the shoulders sweep back from the centre.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for lane: int in [-1,0,1]:
		var corners := PackedVector3Array()
		for tip in [false,true]:
			var width := .059 if tip else .066
			var depth := .009 if tip else .017
			for corner: Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				var x := lane*.146 + corner.x*width
				var z := corner.y*depth + (.01 if lane == 0 else -.006 - lane*corner.x*.009)
				corners.append(Vector3(x,-.019 if tip else .016,z))
		for face in [[0,1,2,3],[7,6,5,4],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]:
			for index in [0,1,2,0,2,3]:
				surface.add_vertex(corners[face[index]])
	surface.generate_normals()
	surface.index()
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#35393b")
	rubber.roughness = .83
	surface.set_material(rubber)
	sled_shoe = surface.commit()
	return sled_shoe


static var sled_roller: Mesh


func _fit_sled_rollers(model: Node3D) -> void:
	if not sled_roller:
		var source := preload("res://vehicles/snowmobile_bogie.glb").instantiate()
		var wheel := source.find_child("Bogie", true, false) as MeshInstance3D
		sled_roller = wheel.mesh.duplicate()
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("#353b40")
		finish.roughness = .69
		sled_roller.surface_set_material(0, finish)
		source.free()
	for tyre: MeshInstance3D in model.find_children("Bogie tyre*", "MeshInstance3D", true, false):
		tyre.mesh = sled_roller
	for disc in model.find_children("Wheel face*", "MeshInstance3D", true, false):
		disc.free()
	# Seat the rails behind the rotating spokes at hub height.
	for rail: MeshInstance3D in model.find_children("Slide rail*", "MeshInstance3D", true, false):
		rail.position.x = signf(rail.position.x) * .068
		rail.position.y = .23


func fit_snowmobile(model: Node3D) -> void:
	_fit_sled_rollers(model)
	track_center = 0.0
	circuit.bake_interval = .02
	circuit.up_vector_enabled = false
	for end in [1,-1]:
		for i in range(13):
			var angle := PI * i / 12.0
			circuit.add_point(Vector3(0,.23+end*.209*cos(angle),-.52+end*(.62+.209*sin(angle))))
	circuit.add_point(circuit.get_point_position(0))
	shoe_count = roundi(circuit.get_baked_length()/.072)
	for pattern in ["Track cleat*","Return cleat*"]:
		for part: MeshInstance3D in model.find_children(pattern,"MeshInstance3D",true,false):
			part.free()
	_add_belt("Snowmobile cleats",model,_sled_shoe())
	_update_belts()

func _add_belt(label: String, model: Node3D, shoe: Mesh) -> void:
	if belts.is_empty():
		for i in range(1, circuit.point_count):
			var a := circuit.get_point_position(i-1)
			var b := circuit.get_point_position(i)
			if a.y != b.y or a.x != b.x or absf(a.z-b.z) < .1:
				continue
			if circuit.get_point_out(i-1) != Vector3.ZERO or circuit.get_point_in(i) != Vector3.ZERO:
				continue
			# Keep both tangent samples clear of the end rollers.
			var run := Vector2(circuit.get_closest_offset(a)+.046, circuit.get_closest_offset(b)-.046)
			if b.z < a.z:
				lower_run = run
			else:
				upper_run = run
	var belt := MultiMeshInstance3D.new()
	belt.name = label
	belt.multimesh = MultiMesh.new()
	belt.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	belt.multimesh.mesh = shoe
	belt.multimesh.instance_count = shoe_count
	model.add_child(belt)
	belts.append(belt)

func advance(distance: float, yaw: float) -> void:
	if is_zero_approx(distance) and is_zero_approx(yaw):
		return
	var travel := Vector2(distance - yaw * track_center, distance + yaw * track_center)
	offsets += travel
	var radians_per_meter := TAU * SHOE_COUNT / (SPROCKET_TEETH * circuit.get_baked_length())
	for side in sprockets.size():
		var sprocket := sprockets[side]
		sprocket.rotation.x = wrapf(sprocket.rotation.x + travel[side] * radians_per_meter, -PI, PI)
	for roller in dozer_rollers:
		var side := 0 if roller.position.x < 0.0 else 1
		roller.rotation.x = wrapf(roller.rotation.x + travel[side] / float(roller.get_meta("radius")), -PI, PI)
	for roller: Node3D in paver_rollers:
		var side := 0 if roller.position.x < 0.0 else 1
		roller.rotation.x = wrapf(roller.rotation.x + travel[side]/.255, -PI, PI)
	_update_belts()

func _update_belts() -> void:
	var length := circuit.get_baked_length()
	for side in belts.size():
		offsets[side] = fposmod(offsets[side], length)
	# Both belts follow the same path when their phases match.
	var paired := belts.size() == 2 and offsets.x == offsets.y
	var right := belts[1].multimesh if paired else null
	var lateral := Vector3.RIGHT * track_center
	for side in (1 if paired else belts.size()):
		var shift := -lateral if side == 0 else lateral
		var phase := offsets[side]
		var multimesh := belts[side].multimesh
		for index: int in shoe_count:
			var along := fposmod(index * length / shoe_count + phase, length)
			var position := circuit.sample_baked(along)
			var orientation := Basis.IDENTITY
			if along >= upper_run.x and along < upper_run.y:
				orientation = RETURN_ORIENTATION
			elif along < lower_run.x or along >= lower_run.y:
				var before := circuit.sample_baked(fposmod(along - .045, length))
				var after := circuit.sample_baked(fposmod(along + .045, length))
				var back := after.direction_to(before)
				orientation = Basis(Vector3.RIGHT, back.cross(Vector3.RIGHT), back)
			multimesh.set_instance_transform(index, Transform3D(orientation, position + shift))
			if paired:
				right.set_instance_transform(index, Transform3D(orientation, position + lateral))
