extends Node3D
## First-person electric cart. Local forward is -Z, as in the authored cab.
const START := Vector2(13.45, -.83)
const FORWARD := Vector2(-56.77, -38.56)
const RADIUS := 1.56
const WHEELBASE := 1.77

const MOTOR := preload("res://audio/golf_cart_drive.wav")

var body := CharacterBody2D.new()
var wheel: Node3D
var wheel_axis := Vector3(0, .698, .716).normalized()
var tyres: Array[Node]
var hands: Array[MeshInstance3D] = []
var sleeves: Array[MeshInstance3D] = []
var grips: Array[Node3D] = []
var motor := AudioStreamPlayer.new()
var speed := 0.0
var steer := 0.0
var visual_steer := 0.0
var roll := 0.0
var heading := 0.0
var look := Vector2.ZERO

func _ready() -> void:
	var road := StaticBody2D.new()
	road.collision_layer = 2
	road.collision_mask = 2
	var wall := CollisionShape2D.new()
	wall.shape = preload("res://environment/sickla_road.tres")
	road.add_child(wall)
	add_child(road)
	body.collision_layer = 2
	body.collision_mask = 2
	body.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	body.safe_margin = .015
	var shape := CollisionShape2D.new()
	var disc := CircleShape2D.new()
	disc.radius = RADIUS
	shape.shape = disc
	body.add_child(shape)
	add_child(body)
	var model := preload("res://vehicles/golf_cart.glb").instantiate()
	add_child(model)
	model.get_node("Golf cart").rotation = Vector3.ZERO
	wheel = model.find_child("Steering wheel", true, false)
	tyres = model.find_children("Rolling wheel *", "Node3D", true, false)
	grips = [wheel.get_node("Left grip"), wheel.get_node("Right grip")]
	_add_arms()
	motor.stream = MOTOR
	motor.bus = &"Engines"
	add_child(motor)

func _add_arms() -> void:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("225b78")
	for side in [-1, 1]:
		var hand := MeshInstance3D.new()
		hand.mesh = preload("res://characters/GrippingHand.obj")
		add_child(hand)
		hands.append(hand)
		for mesh in [preload("res://characters/UpperSleeve.obj"), preload("res://characters/CuffSleeve.obj")]:
			var sleeve := MeshInstance3D.new()
			sleeve.mesh = mesh
			sleeve.material_override = cloth
			add_child(sleeve)
			sleeves.append(sleeve)

func _pose_arms() -> void:
	# The hand mesh uses the same finger channel as the road driver.
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var grip := wheel.transform * grips[i].position
		var across := (grip - wheel.position).normalized()
		var hand := hands[i]
		hand.basis = Basis(across, wheel_axis, across.cross(wheel_axis) * side)
		hand.position = grip - hand.basis * Vector3(-.024, -.027, 0)
		var wrist := hand.position + wheel_axis * .056
		var shoulder := Vector3(-.331 + side * .175, 1.34, .23)
		var reach := wrist - shoulder
		var bend := Vector3(side * .22, -1, 0).slide(reach.normalized()).normalized()
		var elbow := shoulder + .5 * reach + bend * sqrt(maxf(0, .37 ** 2 - reach.length_squared() * .25))
		_fit(sleeves[i*2], shoulder, elbow)
		_fit(sleeves[i*2+1], elbow, wrist)

func _fit(sleeve: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	sleeve.position = (a + b) * .5
	sleeve.quaternion = Quaternion(Vector3.DOWN, a.direction_to(b))
	sleeve.scale = Vector3(.82, (a.distance_to(b) + .045) / .65, .82)

func reset() -> void:
	motor.stop()
	show()
	body.position = START
	body.velocity = Vector2.ZERO
	heading = FORWARD.angle() + PI * .5
	steer = 0.0
	visual_steer = 0.0
	speed = 0.0
	roll = 0.0
	look = Vector2.ZERO
	_pose()

func park() -> void:
	motor.stop()
	hide()

func drive(throttle: float, turn: float, delta: float) -> void:
	if throttle == 0.0 and speed == 0.0 and steer == turn and visual_steer == steer:
		return
	var previous_steer := visual_steer
	var target := throttle * (5.5 if throttle > 0 else 1.65)
	var braking := is_zero_approx(throttle) or throttle * speed < 0
	speed = move_toward(speed, target, delta * (6.0 if braking else 2.7))
	steer = move_toward(steer, turn, delta * 3.8)
	heading += speed * tan(steer * deg_to_rad(33)) / WHEELBASE * delta
	var direction := Vector2.UP.rotated(heading)
	var previous := body.position
	body.velocity = direction * speed
	body.move_and_slide()
	var requested_heading := heading
	if body.get_slide_collision_count():
		# Ease along the kerb and let the driver steer away even at a dead end.
		var normal := body.get_slide_collision(0).get_normal()
		var travel := direction * signf(speed)
		var tangent := travel.slide(normal)
		if tangent.length_squared() > .04:
			heading = rotate_toward(heading, (tangent.normalized() + normal * .18).angle()
				+ signf(speed) * PI * .5, delta * 2.8)
		else:
			body.move_and_collide(normal * .3)
			heading += delta * 2.5 * (turn if absf(turn) > .1 else 1.0)
		speed *= .78
	# Show the kerb assist without feeding its turn back into the next physics step.
	var correction := angle_difference(requested_heading, heading) * signf(speed)
	if not is_zero_approx(correction):
		visual_steer = move_toward(visual_steer, signf(correction), absf(correction) * 4.0)
	else:
		visual_steer = move_toward(visual_steer, steer, delta * 3.8)
	roll -= (body.position - previous).dot(direction) / .252
	if absf(speed) > .1:
		motor.pitch_scale = .68 + .1 * absf(speed)
		motor.volume_db = -25.0 + absf(speed) * 1.7
		if not motor.playing:
			motor.play()
	else:
		motor.stop()
	_pose(previous_steer != visual_steer)

func _pose(update_grips := true) -> void:
	position = Vector3(body.position.x, .006, body.position.y)
	rotation.y = -heading
	# Hands and sleeves are in cart-local space and follow the wheel alone.
	if update_grips:
		wheel.basis = Basis(wheel_axis, -visual_steer * 1.18)
		_pose_arms()
	for tyre: Node3D in tyres:
		var yaw := -visual_steer * deg_to_rad(33) if tyre.position.z < 0 else 0.0
		tyre.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, roll)

func view(camera: Camera3D) -> void:
	camera.position = to_global(Vector3(-.331, 1.56, .19))
	camera.basis = basis * Basis(Vector3.UP, look.x) * Basis(Vector3.RIGHT, look.y - .125)
