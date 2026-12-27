extends Node3D
## Seated limbs in rider space, fitted to the Dakota saddle, grips and footrests.

const FOOTREST_RADIUS := .020
const SOLE_CLEARANCE := .002

var grips: Array[Node3D] = []
var shoulders: Array[Node3D] = []
var arms: Array[MeshInstance3D] = []
var legs: Array[MeshInstance3D] = []
var hands: Array[MeshInstance3D] = []
var shoes: Array[MeshInstance3D] = []

func _ready() -> void:
	var rider := get_parent() as Node3D
	for i in 2:
		var sleeve: MeshInstance3D = rider.get_meta("arms")[i].get_child(0)
		var trouser: MeshInstance3D = rider.get_meta("legs")[i].get_child(0)
		for radius in [.067, .052]:
			arms.append(_segment(radius, sleeve.material_override))
		for radius in [.086, .066]:
			legs.append(_segment(radius, trouser.material_override))
		var hand := MeshInstance3D.new()
		var palm := SphereMesh.new()
		palm.radius = .052
		palm.height = .112
		hand.mesh = palm
		hand.material_override = rider.get_node("Face").material_override
		add_child(hand)
		hands.append(hand)
		var shoe: MeshInstance3D = rider.get_meta("legs")[i].get_child(1).duplicate()
		add_child(shoe)
		shoes.append(shoe)
	var helmet := MeshInstance3D.new()
	helmet.mesh = _helmet_shell()
	helmet.name = "Helmet"
	helmet.position = rider.get_node("Face").position
	add_child(helmet)

static var shared_shell: ArrayMesh

static func _helmet_shell() -> ArrayMesh:
	if shared_shell != null:
		return shared_shell
	# Rings run from the crown to the lining. The brow rises above the eyes.
	const SEGMENTS := 32
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var enamel := Color("#d4d7d4")
	var seal := Color("#252e3a")
	shell.set_color(enamel)
	shell.add_vertex(Vector3(0,.204,.004))
	var profile := [
		Vector3(.26,.199,0), Vector3(.50,.185,0), Vector3(.72,.162,0),
		Vector3(.88,.130,0), Vector3(.96,.098,0), Vector3(.995,.078,0),
		Vector3(1,.078,.28), Vector3(1,.078,.82), Vector3(.994,.078,.91),
		Vector3(.99,.078,.93), Vector3(.982,.078,1), Vector3(.83,.080,1),
		Vector3(.84,.082,.55), Vector3(.90,.082,0)]
	for row in profile.size():
		var ring: Vector3 = profile[row]
		shell.set_color(enamel if row < 9 else seal)
		for index in SEGMENTS:
			var angle := TAU*index/SEGMENTS
			var front := cos(angle)
			var dip := lerpf(.152+.025*(1.0-front*front),.017,smoothstep(.20,.76,front))
			var point := Vector3(.146*sin(angle)*ring.x,ring.y-dip*ring.z,.004-.172*front*ring.x)
			shell.add_vertex(point)
			var current := 1+row*SEGMENTS+index
			var following := 1+row*SEGMENTS+(index+1)%SEGMENTS
			if row == 0:
				for vertex in [0,current,following]: shell.add_index(vertex)
			else:
				for vertex in [current-SEGMENTS,current,following,following,following-SEGMENTS,current-SEGMENTS]:
					shell.add_index(vertex)
	shell.generate_normals()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .32
	shell.set_material(finish)
	shared_shell = shell.commit()
	return shared_shell

func _segment(radius: float, finish: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = .48
	part.mesh = mesh
	part.material_override = finish
	add_child(part)
	return part

func _fit(part: MeshInstance3D, start: Vector3, end: Vector3) -> void:
	part.position = (start + end) * .5
	part.quaternion = Quaternion(Vector3.UP, start.direction_to(end))
	part.scale.y = (start.distance_to(end) + .045) / .48

func _joint(start: Vector3, end: Vector3, bend: Vector3, length: float) -> Vector3:
	var reach := end - start
	var offset := sqrt(maxf(0.0, length * length - reach.length_squared() * .25))
	return (start + end) * .5 + bend.slide(reach.normalized()).normalized() * offset

func fit_to(model: Node3D) -> void:
	var rider := get_parent() as Node3D
	grips.clear()
	shoulders.clear()
	var saddle := model.find_child("RiderSeat", true, false) as Node3D
	rider.global_position = saddle.to_global(Vector3(0, -.004, .055)) - rider.global_basis.y * .77
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		# Character left/right correspond to physical left/right relative to travel.
		var suffix := "Left" if i == 0 else "Right"
		grips.append(model.find_child("Grip"+suffix, true, false) as Node3D)
		var peg := model.find_child("Peg"+suffix, true, false) as Node3D
		var shoulder: Node3D = rider.get_meta("arms")[i]
		var hip: Node3D = rider.get_meta("legs")[i]
		shoulders.append(shoulder)
		var shoe := shoes[i]
		var shoe_bounds := shoe.get_aabb()
		var support := to_local(peg.to_global(Vector3.UP * (FOOTREST_RADIUS + SOLE_CLEARANCE)))
		shoe.position = support - Vector3(0, shoe_bounds.position.y * shoe.scale.y,
			shoe_bounds.get_center().z * shoe.scale.z)
		var ankle := shoe.position + Vector3(0, .047, .043)
		var knee := _joint(hip.position, ankle, Vector3(side*.25,0,-1), .39)
		_fit(legs[i*2], hip.position, knee)
		_fit(legs[i*2+1], knee, ankle)
		for arm in [arms[i*2], arms[i*2+1]]:
			arm.material_override = shoulder.get_child(0).material_override
	follow_grips()

# Only the bars move relative to the rider while steering. fit_to refreshes
# the attachment points when the vehicle or rider changes.
func follow_grips() -> void:
	for i in grips.size():
		var side := -1.0 if i == 0 else 1.0
		var shoulder := shoulders[i].position
		var hand := to_local(grips[i].global_position)
		var elbow := _joint(shoulder, hand, Vector3(side*.38,-1,0), .345)
		_fit(arms[i*2], shoulder, elbow)
		_fit(arms[i*2+1], elbow, hand)
		hands[i].position = hand

# Project the swept-back grip end and its rubber rim onto the lateral axis.
# Dimensions relative to the Harly fork pivot in tools/build_harly.py.
static func cruiser_half_width(angle: float) -> float:
	const END := Vector2(.475, .520 - .230)
	const GRIP_AXIS := Vector3(.475 - .340, .312 - .230, 1.029 - 1.035)
	const RADIUS := .022
	var across := Vector2(cos(angle), absf(sin(angle)))
	var radial := GRIP_AXIS.normalized().cross(Vector3(across.x, across.y, 0)).length()
	return END.dot(across) + RADIUS * radial

static func cruiser_tip(angle: float, side: float) -> Vector3:
	return Vector3(0, 1.029, -.520) + Vector3(side * .475, 0, .290).rotated(Vector3.UP, -angle)
