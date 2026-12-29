extends RefCounted

const STOWED_REACH := 1.12
const STOWED_LIFT := .23
const WORK_REACH := 1.47
const CRADLE := Vector3(-2.20,.65,3.55)
const GRIP_OFFSET := Vector3(0,.29,0)
const ASSISTED_LOAD_POSES := [
	Vector4(1.405, -.835, .045, .28),
	Vector4(1.405, -.835, .045, -.25),
	Vector4(1.405, -.30, .10, -.25),
	Vector4(.22, -.30, .10, -.25),
	Vector4(.22, -.453, .32, -.25),
	Vector4(.22, -.453, .32, .27),
]

var active := false
var loaded := false
var holding := false
var stock: Node3D
var bed_slot: Vector3
var opening := 0.0
var truck: Node3D
var slew: Node3D
var boom: Node3D
var knuckle: Node3D
var grapple: Node3D
var ram: MeshInstance3D
var jaws: Array[Node3D] = []
var supports: Array[Node3D] = []
var assist_step := -1

func _init(model: Node3D) -> void:
	truck = model
	slew = truck.get_node("Crane slew pivot")
	boom = slew.get_node("Main crane hinge")
	knuckle = boom.get_node("Knuckle hinge")
	grapple = knuckle.get_node("Grapple rotator")
	ram = slew.get_node("Lift ram")
	jaws.assign(grapple.find_children("Grip jaw hinge*", "Node3D", false, false))
	supports.assign(truck.find_children("Outrigger *", "Node3D", false, false).filter(
		func(part: Node3D) -> bool: return part.has_node("Jack pad")))
	stock = truck.get_node("Timber stock 1 0")
	bed_slot = stock.position
	set_active(false)

func set_active(deployed: bool) -> void:
	active = deployed
	assist_step = -1
	holding = false
	opening = 0.0
	_show_stock()
	for support in supports:
		support.position.x = signf(support.position.x) * (WORK_REACH if active else STOWED_REACH)
		support.get_node("Exposed jack rod").position.y = .245 + (0.0 if active else STOWED_LIFT)
		support.get_node("Swivel foot").position.y = .101 + (0.0 if active else STOWED_LIFT)
		support.get_node("Jack pad").position.y = .0375 + (0.0 if active else STOWED_LIFT)
	slew.rotation.y = 1.34 if active else 0.0
	boom.rotation.x = 0.0
	knuckle.rotation.x = 0.0
	for jaw in jaws:
		jaw.rotation.z = 0.0
	_update_linkage()

func assist_loading() -> void:
	if active and not loaded:
		assist_step = 0

func advance(controls: Vector4, delta: float) -> void:
	if not controls.is_zero_approx():
		assist_step = -1
	if assist_step < 0:
		move(controls, delta)
		return
	var current := Vector4(slew.rotation.y, boom.rotation.x, knuckle.rotation.x, opening)
	var target: Vector4 = ASSISTED_LOAD_POSES[assist_step]
	var rates := Vector4(1.0, .55, .65, 1.0)
	var difference := target - current
	var input := difference / (rates * maxf(.0001, delta))
	move(input.clamp(Vector4.ONE * -1.0, Vector4.ONE), delta)
	if (target - Vector4(slew.rotation.y, boom.rotation.x, knuckle.rotation.x, opening)).length() < .001:
		assist_step += 1
		if assist_step == ASSISTED_LOAD_POSES.size():
			assist_step = -1

func move(controls: Vector4, delta: float) -> void:
	slew.rotation.y = clampf(slew.rotation.y + controls.x * delta, .22, 1.80)
	boom.rotation.x = clampf(boom.rotation.x + controls.y * delta * .55, -.93, .12)
	knuckle.rotation.x = clampf(knuckle.rotation.x + controls.z * delta * .65, -.78, .32)
	_update_linkage()
	var grip := truck.to_local(grapple.global_position) - GRIP_OFFSET
	var next_opening := clampf(opening + controls.w * delta, -.28, .42)
	if holding:
		stock.position = grip
		if next_opening > .18:
			if _near_stock(grip, bed_slot):
				loaded = true
				holding = false
			elif _near_stock(grip, CRADLE):
				holding = false
			else:
				next_opening = .18
			if not holding:
				_show_stock()
	elif not loaded and next_opening < -.17 and _near_stock(grip, CRADLE):
		holding = true
		stock.position = grip
	opening = next_opening
	for jaw in jaws:
		jaw.rotation.z = signf(jaw.position.x) * opening

func _near_stock(grip: Vector3, slot: Vector3) -> bool:
	return absf(grip.x - slot.x) < .20 and absf(grip.y - slot.y) < .19 and absf(grip.z - slot.z) < .65

func finish_delivery() -> void:
	for log in truck.find_children("Timber stock *", "Node3D", false, false):
		log.hide()

func _show_stock() -> void:
	stock.position = bed_slot if loaded else CRADLE
	stock.visible = loaded or active

func _update_linkage() -> void:
	# Keep the jaws across the log when the boom slews and pitches.
	grapple.basis = Basis(Vector3.RIGHT, -boom.rotation.x - knuckle.rotation.x) * Basis(Vector3.UP, -slew.rotation.y)
	var base := Vector3(.22,.53,-.01)
	var head := boom.transform * Vector3(.28,.81,-.61)
	var span := head - base
	ram.position = (base + head) * .5
	ram.basis = Basis(Quaternion(Vector3.UP, span.normalized()))
	ram.scale.y = span.length() / (ram.mesh as CylinderMesh).height
