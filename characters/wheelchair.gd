extends RefCounted

const R := .31
const RIM := .265
const TRAIL := .026
# Include the footplate, swivel envelope and push rims at road level.
const BODY_BOUNDS := AABB(Vector3(-.405, -.2, -.55), Vector3(.81, 1.05, .87))
var forks: Array[Node3D] = []
var wheels: Array[Node3D] = []
var arms: Array[Dictionary] = []
var phases := [0.0, 0.0]

func ring(parent: Node3D, radius: float, thickness: float, material: Material, x := 0.0) -> void:
	var mesh := TorusMesh.new()
	mesh.outer_radius = radius + thickness
	mesh.inner_radius = radius - thickness
	mesh.rings = 36
	mesh.ring_segments = 8
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.rotation.z = PI / 2
	part.position.x = x
	parent.add_child(part)

func segment(parent: Node3D, radius: float, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = radius
	shape.height = .42
	shape.radial_segments = 14
	shape.rings = 5
	part.mesh = shape
	part.material_override = material
	parent.add_child(part)
	return part

func fit(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	part.position = (a + b) * .5
	part.basis = Basis(Quaternion(Vector3.UP, a.direction_to(b))).scaled_local(Vector3(1, (a.distance_to(b) + .09) / .42, 1))

func build(world, person: Node3D) -> void:
	for child in person.get_children():
		if child is Node3D:
			child.position += Vector3(0, -.205, .056)
	person.get_node("Hair").mesh = preload("res://characters/Hair.obj")
	person.get_node("Hair").material_override = world._material(Color("#67615d"))
	var fabric := Color("#202b38")
	var tyre: StandardMaterial3D = world._material(Color("#171a20"), .87)
	var alloy: StandardMaterial3D = world._material(Color("#b6c4cd"), .34)
	alloy.metallic = .65
	var paint: StandardMaterial3D = world._material(Color("#008b98"), .33)
	world._make_box("Seat cushion", Vector3(.43,.066,.415), Vector3(0,.419,-.046), fabric, false, person)
	world._make_box("Back sling", Vector3(.408,.37,.042), Vector3(0,.628,.193), fabric, false, person)
	world._make_box("Footplate", Vector3(.346,.026,.25), Vector3(0,.111,-.415), fabric, false, person)
	world._tube_between(person,Vector3(-.29,R,0),Vector3(.29,R,0),.021,tyre)
	for i in 2:
		var s := float(i * 2 - 1)
		var x := .211 * s
		var frame := [Vector3(x,.831,.195), Vector3(x,.393,.16), Vector3(x,.393,-.257),
			Vector3(.153*s,.10,-.395), Vector3(.153*s,.10,-.49)]
		for j in frame.size()-1:
			world._tube_between(person,frame[j],frame[j+1],.017,paint)
		world._tube_between(person,Vector3(x,.31,0),Vector3(x,.395,.002),.019,alloy)
		world._tube_between(person,Vector3(x,.31,0),Vector3(x,.393,-.24),.012,paint)
		world._tube_between(person,Vector3(x,.83,.19),Vector3(x,.84,.30),.019,tyre)
		for large in [true,false]:
			var wheel := Node3D.new()
			person.add_child(wheel)
			wheels.append(wheel)
			wheel.name = "Drive wheel" if large else "Caster"
			wheel.position = Vector3(s*.272,R,0) if large else Vector3(0,.078,TRAIL)
			ring(wheel,.291 if large else .062,.019 if large else .016,tyre)
			ring(wheel,.272 if large else .038,.008 if large else .018,alloy)
			world._tube_between(wheel,Vector3.LEFT*.035,Vector3.RIGHT*.035,.032 if large else .022,paint)
			if not large:
				var fork := Node3D.new()
				person.add_child(fork)
				forks.append(fork)
				fork.position = Vector3(s*.293,0,-.374)
				wheel.reparent(fork, false)
				var crown := Vector3.UP*.184
				for sign_x in [-1.0, 1.0]:
					var spacer: Vector3 = Vector3.RIGHT * sign_x * .029
					world._tube_between(fork,wheel.position + spacer,crown + spacer,.010,alloy)
				world._tube_between(fork,crown + Vector3.LEFT*.03,crown + Vector3.RIGHT*.03,.013,tyre)
				var socket := fork.position + Vector3.UP*.233
				world._tube_between(person,fork.position + crown,socket,.017,tyre)
				world._tube_between(person,socket,Vector3(x,.3,-.294),.019,paint)
				continue
			ring(wheel,RIM,.011,alloy,s*.049)
			# All spokes and rim mounts rotate together in wheel-local space.
			var parts := Node3D.new()
			for k in 20:
				var ray := Vector3.UP.rotated(Vector3.RIGHT, TAU*k/20)
				world._tube_between(parts,Vector3.RIGHT*(.024 if k%2 else -.024),ray*.272,.0026,alloy,6)
				if k%4 == 0:
					world._tube_between(parts,ray*RIM,ray*RIM+Vector3.RIGHT*s*.049,.005,alloy,6)
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			for tube: MeshInstance3D in parts.get_children():
				surface.append_from(tube.mesh, 0, tube.transform)
			parts.free()
			var spokes := MeshInstance3D.new()
			spokes.name = "Spokes"
			spokes.mesh = surface.commit()
			spokes.material_override = alloy
			wheel.add_child(spokes)
		var leg: Node3D = person.get_meta("legs")[i]
		var cloth: Material = leg.get_child(0).material_override
		leg.get_child(0).hide()
		var knee := Vector3(.103*s,.524,-.308)
		var ankle := Vector3(.10*s,.186,-.38)
		fit(segment(person,.094,cloth),leg.position,knee)
		fit(segment(person,.073,cloth),knee,ankle)
		leg.get_child(1).position = ankle - leg.position + Vector3(0,0,-.025)
		var arm: Node3D = person.get_meta("arms")[i]
		arm.get_child(0).hide()
		var sleeve: Material = arm.get_child(0).material_override
		var hand: MeshInstance3D = arm.get_child(1)
		hand.reparent(person)
		hand.mesh = preload("res://characters/GrippingHand.obj")
		arms.append({"shoulder":arm.position, "upper":segment(person,.065,sleeve),
			"lower":segment(person,.055,sleeve), "hand":hand, "side":s, "index":i})
	push()

func push() -> void:
	for arm in arms:
		var phase: float = phases[arm.index]
		var drive := phase < .42
		var t := phase / .42 if drive else (phase - .42) / .58
		var angle := lerpf(-.48,.96,t) if drive else lerpf(.96,-.48,smoothstep(0,1,t))
		var lift := 0.0 if drive else sin(PI*t)
		var grip := Vector3(arm.side*(.321+.052*lift),R+RIM*cos(angle)+.11*lift,-RIM*sin(angle))
		var hand: MeshInstance3D = arm.hand
		hand.rotation.x = -angle
		hand.position = grip - hand.basis * Vector3(-.024,-.027,0)
		var shoulder: Vector3 = arm.shoulder
		var wrist := hand.position + Vector3.UP*.048
		var axis := shoulder.direction_to(wrist)
		var bend := Vector3(arm.side*.48,0,1).slide(axis).normalized()
		var elbow := (shoulder+wrist)*.5 + bend*sqrt(maxf(.001,.345*.345-shoulder.distance_squared_to(wrist)*.25))
		fit(arm.upper,shoulder,elbow)
		fit(arm.lower,elbow,wrist)

func advance(distance: float, yaw: float) -> void:
	if distance == 0 and yaw == 0:
		return
	for i in forks.size():
		var rear := wheels[2*i]
		var rolling := distance + yaw * rear.position.x
		rear.rotate_x(-rolling / R)
		phases[i] = fposmod(phases[i] + rolling / (R * 1.44 / .42), 1.0)
		var fork := forks[i]
		var caster := wheels[2*i+1]
		var motion := Vector2(yaw * fork.position.z, -distance - yaw * fork.position.x)
		# The axle trails its pivot. Cancel lateral slip at the tyre, including
		# rotation of the chair itself. Subdivide long frames for stability.
		var steps := maxi(1, ceili(motion.length() / (TRAIL * .5)))
		var angle := fork.rotation.y
		var spin := 0.0
		for j in steps:
			var local := motion.rotated(angle)
			spin += local.y / steps
			angle -= (local.x / TRAIL + yaw) / steps
		fork.rotation.y = angle
		caster.rotate_x(spin / caster.position.y)
	push()

func checkpoint(entry: Dictionary) -> Array:
	var actor: Node3D = entry.actor
	var state := [actor.position.x, float(entry.direction), wrapf(actor.rotation.y, -PI, PI), phases[0], phases[1]]
	for fork in forks:
		state.append(wrapf(fork.rotation.y, -PI, PI))
	for wheel in wheels:
		var axis := wheel.basis.y
		state.append(atan2(axis.z, axis.y))
	return state

static func valid_state(state: Variant, stretch: Vector2) -> bool:
	if not state is Array or state.size() != 11:
		return false
	for value in state:
		if not value is float or not is_finite(value):
			return false
	if state[0] < stretch.x or state[0] > stretch.y or absf(state[1]) != 1.0:
		return false
	for i in range(2, 11):
		if i in [3, 4]:
			if state[i] < 0 or state[i] > 1:
				return false
		elif absf(state[i]) > PI + .00001:
			return false
	return true

func restore(entry: Dictionary, state: Array) -> void:
	var actor: Node3D = entry.actor
	actor.position.x = state[0]
	entry.direction = state[1]
	actor.rotation.y = state[2]
	for i in 2:
		phases[i] = state[3+i]
		forks[i].rotation.y = state[5+i]
	for i in 4:
		wheels[i].basis = Basis(Vector3.RIGHT, state[7+i])
	push()
