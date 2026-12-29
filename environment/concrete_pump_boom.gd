extends RefCounted

const RAM_BASE := Vector3(-.26,.20,.63)
const ROD_ANCHOR := Vector3(-.26,1.38,1.27)
const BARREL_LENGTH := .98
const ROD_LENGTH := .78
const POUR_BAY_SLEW := .14

var active := false
var progress := 0.0
var turret: Node3D
var joints: Array[Node3D] = []
var folded := PackedFloat32Array()
var hose: Node3D
var supports: Array[Node3D] = []
var cylinder: MeshInstance3D
var piston: MeshInstance3D
var piston_pin: Node3D
var slew := 0.0
var trim := Vector4.ZERO
var _posed_progress := -1.0
var _posed_slew := 0.0
var _posed_trim := Vector4.ZERO

func _init(model: Node3D) -> void:
	turret = model.get_node("Pump boom turret")
	var parent := turret
	for index in range(1,5):
		parent = parent.get_node("Boom hinge %d" % index)
		joints.append(parent)
		folded.append(parent.rotation.x)
	hose = parent.get_node("End hose pivot")
	supports.assign(model.find_children("Outrigger *", "Node3D", false, false).filter(
		func(part: Node3D) -> bool: return part.has_node("Jack pad")))
	cylinder = turret.get_node("Boom lift cylinder")
	piston = turret.get_node("Boom lift piston")
	piston_pin = turret.get_node("Lift piston pin")

func blocks_driving() -> bool:
	return active or progress > 0.0

func advance(delta: float, swing: float, adjustments: Vector4) -> void:
	if active and progress >= 1.0:
		slew = clampf(slew + swing * delta * .35, -.27, .27)
		for index in 4:
			trim[index] = clampf(trim[index] + adjustments[index] * delta * .35, -.16, .16)
	elif not active:
		# Return the boom to the deployment plane before folding.
		slew = move_toward(slew, 0.0, delta * .5)
		for index in 4:
			trim[index] = move_toward(trim[index], 0.0, delta * .5)
	if active or (is_zero_approx(slew) and trim.is_zero_approx()):
		progress = move_toward(progress, 1.0 if active else 0.0, delta * .42)
	# The stream advances independently while the operator holds a steady pose.
	if progress == _posed_progress and slew == _posed_slew and trim == _posed_trim:
		return
	# All jack travel finishes within the first 30 percent of deployment.
	if minf(progress, .30) != minf(_posed_progress, .30):
		_position_supports()
	_posed_progress = progress
	_posed_slew = slew
	_posed_trim = trim
	turret.rotation.y = slew
	var bend := 0.0
	for index in 4:
		var deployment := smoothstep(.30,.62,progress) if index == 0 else smoothstep(.55,1.0,progress)
		joints[index].rotation.x = lerpf(folded[index], 0.0, deployment) + trim[index]
		bend += joints[index].rotation.x
	hose.rotation.x = lerpf(PI*.5,0.0,smoothstep(.87,1.0,progress)) - bend
	var head := joints[0].transform * ROD_ANCHOR
	pose_ram(cylinder, piston, head)
	piston_pin.position = head

func _position_supports() -> void:
	var reach := smoothstep(0.0, .26, progress)
	var jacks := smoothstep(.10,.30,progress)
	for support in supports:
		var width := 1.8 if support.position.z < 0.0 else 1.67
		support.position.x = signf(support.position.x) * lerpf(1.10, width, reach)
		support.get_node("Exposed jack rod").position.y = .245 + .26 * (1.0 - jacks)
		support.get_node("Swivel foot").position.y = .101 + .26 * (1.0 - jacks)
		support.get_node("Jack pad").position.y = .0375 + .26 * (1.0 - jacks)

static func pose_ram(barrel: MeshInstance3D, rod: MeshInstance3D, head: Vector3) -> void:
	# Both parts keep their length. The hidden portion of the rod slides inside the barrel.
	var axis := (head - RAM_BASE).normalized()
	var orientation := Basis(Quaternion(Vector3.UP, axis))
	barrel.transform = Transform3D(orientation, RAM_BASE + axis * (BARREL_LENGTH * .5))
	rod.transform = Transform3D(orientation, head - axis * (ROD_LENGTH * .5))
