extends Node3D
## A personal scooter is unfolded on foot. Local -Z is forward.
const DECK_HEIGHT := .174
const WHEELBASE := .96
const MAX_SPEED := 5.55 # 20 km/h
const WALKWAY_MESSAGE := "Fold the scooter before using the sidewalk."
var speed := 0.0
var yaw_input := 0.0
var grips: Array[Node3D] = []
var wheels: Array[Node3D] = []
var palm_stance: Array[Transform3D] = []
var elbow_stance: Array[Quaternion] = []
var stance: Array[Transform3D] = []
var turn_signals := preload("res://scripts/turn_indicators.gd").new()

var headlamp := SpotLight3D.new()
var lamp_finishes: Array[StandardMaterial3D] = []
var speed_display: Label3D
var folding_pivot: Node3D
var helmet: Node3D

func _ready() -> void:
	add_child(preload("res://vehicles/electric_kick_scooter.glb").instantiate())
	folding_pivot = find_child("FoldingPivot", true, false)
	_fit_motor_lead()
	var reflector_finish := ShaderMaterial.new()
	reflector_finish.shader = preload("res://environment/scooter_side_reflector.gdshader")
	for reflector: MeshInstance3D in find_children("Deck side reflector*", "MeshInstance3D", true, false):
		reflector.material_override = reflector_finish
	for pattern in ["Headlamp optic*", "Rear red marker"]:
		var lenses := find_children(pattern, "MeshInstance3D", true, false)
		var lens := lenses[0] as MeshInstance3D
		var finish := lens.get_active_material(0).duplicate() as StandardMaterial3D
		finish.emission_enabled = true
		lamp_finishes.append(finish)
		for part: MeshInstance3D in lenses:
			part.material_override = finish
	headlamp.name = "Scooter headlight beam"
	headlamp.position = Vector3(0, 1.273, -.457)
	headlamp.rotation.x = -.19
	headlamp.light_color = Color("#eef6ff")
	headlamp.spot_range = 11.0
	headlamp.spot_angle = 25.0
	add_child(headlamp)
	update_lights(0.0)
	var screen := MeshInstance3D.new()
	screen.name = "Scooter display glass"
	var glass := BoxMesh.new()
	glass.size = Vector3(.048, .002, .061)
	var screen_finish := StandardMaterial3D.new()
	screen_finish.albedo_color = Color("#111f24")
	screen_finish.roughness = .25
	glass.material = screen_finish
	screen.mesh = glass
	screen.position = Vector3(0, 1.303, -.385)
	add_child(screen)
	speed_display = Label3D.new()
	speed_display.name = "Scooter speed display"
	speed_display.position = screen.position + Vector3.UP * .0015
	speed_display.rotation.x = -PI * .5
	speed_display.font_size = 48
	speed_display.pixel_size = .00063
	speed_display.outline_size = 0
	speed_display.modulate = Color("#a9fbef")
	speed_display.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	speed_display.text = "0"
	add_child(speed_display)
	for part in [headlamp, screen, speed_display]:
		part.reparent(folding_pivot)
	for pattern in ["Scooter front indicator lens*", "Scooter rear indicator lens*"]:
		for lens: MeshInstance3D in find_children(pattern, "MeshInstance3D", true, false):
			turn_signals.use_existing_lens(lens, -1 if to_local(lens.global_position).x < 0.0 else 1)
	for part in ["FrontWheel","RearWheel"]:
		wheels.append(find_child(part,true,false))
	grips.assign(find_children("Handle grip*", "MeshInstance3D", true, false))
	grips.sort_custom(func(a: Node3D,b: Node3D): return to_local(a.global_position).x < to_local(b.global_position).x)
	folding_pivot.rotation.x = PI * .5
	position.y = -DECK_HEIGHT
	hide()

# The ambient rider keeps this scooter deployed. Preserve the pivot and both
# wheel assemblies, and leave the independently controlled lamps alone.
func batch_traffic_frame() -> Vector2i:
	const Batcher := preload("res://scripts/parked_vehicle_batch.gd")
	var frame: Array[MeshInstance3D] = []
	var stem: Array[MeshInstance3D] = []
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if wheels[0].is_ancestor_of(part) or wheels[1].is_ancestor_of(part):
			continue
		if "indicator" in str(part.name).to_lower():
			continue
		var finish := part.get_active_material(0)
		if not finish or finish.resource_name not in ["Graphite frame", "Folding joint powder-coated casting"]:
			continue
		if folding_pivot.is_ancestor_of(part):
			stem.append(part)
		else:
			frame.append(part)
	var total := Vector2i.ZERO
	if not frame.is_empty():
		total += Batcher.build(self, "", [], false, true, frame, "Traffic scooter frame")
	if not stem.is_empty():
		total += Batcher.build(folding_pivot, "", [], false, true, stem, "Traffic scooter stem")
	return total

func _fit_motor_lead() -> void:
	var route := PackedVector3Array([
		Vector3(-.052, .118, -.48), Vector3(-.064, .116, -.473),
		Vector3(-.071, .121, -.460), Vector3(-.071, .139, -.447),
		Vector3(-.068, .168, -.443), Vector3(-.063, .199, -.435),
		Vector3(-.056, .223, -.424), Vector3(-.044, .239, -.406),
		Vector3(-.033, .247, -.388),
	])
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#35393b")
	rubber.roughness = .82
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(rubber)
	const SIDES := 10
	for point in route.size():
		var tangent := (route[mini(point + 1, route.size() - 1)] - route[maxi(point - 1, 0)]).normalized()
		var radial := tangent.cross(Vector3.RIGHT).normalized()
		for side in SIDES:
			var normal := radial.rotated(tangent, TAU * float(side) / SIDES)
			surface.set_normal(normal)
			surface.add_vertex(route[point] + normal * .005)
	for point in route.size() - 1:
		for side in SIDES:
			var ring := point * SIDES
			var first := ring + side
			var next := ring + (side + 1) % SIDES
			for index in [first, first + SIDES, next, next, first + SIDES, next + SIDES]:
				surface.add_index(index)
	var lead := MeshInstance3D.new()
	lead.name = "Front hub motor lead"
	lead.mesh = surface.commit()
	add_child(lead)
	var clip := BoxMesh.new()
	clip.size = Vector3(.026, .012, .012)
	clip.material = rubber
	for position_on_fork in [Vector3(-.059, .168, -.445), Vector3(-.051, .217, -.430)]:
		var retainer := MeshInstance3D.new()
		retainer.name = "Motor lead clip"
		retainer.mesh = clip
		retainer.position = position_on_fork
		lead.add_child(retainer)

func update_lights(night: float) -> void:
	headlamp.visible = night > .02
	headlamp.light_energy = 2.3 * night
	for finish in lamp_finishes:
		finish.emission_energy_multiplier = 1.2 * night

func _fit_helmet(game: Node3D, rider: Node3D) -> void:
	helmet = Node3D.new()
	helmet.name = "Scooter helmet"
	helmet.position = rider.get_node("Face").position
	rider.add_child(helmet)
	var shell := SphereMesh.new()
	shell.radius = .158
	shell.height = .24
	shell.is_hemisphere = true
	shell.radial_segments = 24
	shell.rings = 12
	var crown := MeshInstance3D.new()
	crown.mesh = shell
	crown.scale = Vector3(.94, 1.0, 1.16)
	crown.position.y = .048
	crown.material_override = game._material(Color("#21a8a2"), .44)
	helmet.add_child(crown)
	var straps: StandardMaterial3D = game._material(Color("#242b2c"), .86)
	for side in [-1.0, 1.0]:
		var buckle := Vector3(side * .101, -.095, -.025)
		game._tube_between(helmet, Vector3(side * .142, .047, -.075), buckle, .008, straps, 6)
		game._tube_between(helmet, Vector3(side * .137, .047, .084), buckle, .008, straps, 6)
		game._tube_between(helmet, buckle, Vector3(0, -.125, -.055), .008, straps, 6)

func mount(game: Node3D, rider: Node3D) -> void:
	if visible: return
	if not is_instance_valid(helmet):
		_fit_helmet(game, rider)
	helmet.show()
	game.wardrobe.set_helmet(rider.get_node("Jacket/WeatherClothing"), true)
	folding_pivot.rotation.x = 0.0
	stance.clear()
	palm_stance.clear()
	elbow_stance.clear()
	var gait = rider.get_meta("gait")
	for limb: Node3D in rider.get_meta("legs") + rider.get_meta("arms"):
		stance.append(limb.transform)
	var legs: Array = rider.get_meta("legs")
	for i in 2:
		var side := -1 if i == 0 else 1
		legs[i].position.x = side*.063
		legs[i].position.z += side*.11
		palm_stance.append(gait.palms[i].transform)
		elbow_stance.append(gait.elbows[i].get_bone_pose_rotation(1))
		gait.reach_with_hand(i,grips[i].global_position)
	rider.position.y += DECK_HEIGHT*rider.scale.y
	speed = 0
	yaw_input = 0
	speed_display.text = "0"
	show()

func dismount(game: Node3D, rider: Node3D) -> void:
	if not visible: return
	helmet.hide()
	game.wardrobe.set_helmet(rider.get_node("Jacket/WeatherClothing"), false)
	var limbs: Array = rider.get_meta("legs") + rider.get_meta("arms")
	for i in limbs.size():
		limbs[i].transform = stance[i]
	var gait = rider.get_meta("gait")
	for i in 2:
		gait.palms[i].transform = palm_stance[i]
		gait.elbows[i].set_bone_pose_rotation(1,elbow_stance[i])
	rider.position.y -= DECK_HEIGHT*rider.scale.y
	speed = 0
	yaw_input = 0
	turn_signals.advance(0, 0, false)
	folding_pivot.rotation.x = PI * .5
	hide()

func riding_surface_clear(game: Node3D, ground: Vector3, yaw: float, actor_scale: float) -> bool:
	var half_span := Vector3.FORWARD.rotated(Vector3.UP, yaw) * WHEELBASE * .5 * actor_scale
	for point: Vector3 in [ground - half_span, ground, ground + half_span]:
		if game._scooter_on_walkway(point):
			return false
	return true

func can_stand(game: Node3D, ground: Vector3, yaw: float, actor_scale: float) -> bool:
	if not riding_surface_clear(game, ground, yaw, actor_scale):
		return false
	# Both wheels and the deck need support, including when turning beside a quay.
	var half_span := Vector3.FORWARD.rotated(Vector3.UP,yaw)*WHEELBASE*.5*actor_scale
	for p: Vector3 in [ground-half_span,ground,ground+half_span]:
		if not game._on_foot_clear(p): return false
		for neighbour in game.walker_data:
			var offset: Vector3 = p-neighbour.actor.position
			if Vector2(offset.x,offset.z).length_squared() < .48*.48: return false
		for i in game.shops.SHOPS.size():
			if absf(p.x-game.shops.storefront_x(i))<4 and p.z>game.shops.FRONT_Z and p.z<49.4:
				return false
	return true

func ride(game: Node3D, throttle: float, steer: float, delta: float) -> void:
	var rider: Node3D = get_parent()
	var before := global_transform
	var previous := rider.position
	var target_speed := MAX_SPEED * maxf(throttle, 0.0)
	var force := lerpf(105.0, 375.0, maxf(-throttle, 0.0))
	if speed < target_speed:
		force = 195.0 * throttle
	speed = move_toward(speed, target_speed, force * delta / preload("res://vehicles/mass.gd").SCOOTER_KG)
	yaw_input = move_toward(yaw_input,steer,delta*3.5)
	turn_signals.advance(yaw_input, delta, game.calm_mode or game.steady_player_lights)
	var steps := maxi(1,ceili(speed*delta/.12))
	var yaw_step := -yaw_input*minf(speed,2.0)*delta/steps
	for i in steps:
		var yaw := rider.rotation.y + yaw_step
		var forward := Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var next := rider.position + forward*speed*delta/steps
		next.y = game._foot_height(next.x,next.z)
		if not game.street_signals.pedestrian_may_enter(rider.position,next) or not can_stand(game,next,yaw,rider.scale.y):
			speed = 0.0
			if throttle > 0.0 and not riding_surface_clear(game, next, yaw, rider.scale.y):
				game.message = WALKWAY_MESSAGE
				game.message_timer = 3.0
			break
		rider.rotation.y = yaw
		rider.position = next + Vector3.UP*DECK_HEIGHT*rider.scale.y
	game.walk_basis = Basis(Vector3.UP,rider.rotation.y)
	game.listener.global_basis = game.walk_basis
	game.walking_velocity = (rider.position-previous)/maxf(delta,.00001)
	game.street_puddles.drive(before, global_transform, wheels, delta, null, Transform3D.IDENTITY, true)
	roll(previous.distance_to(rider.position), rider.scale.y, delta)

func roll(distance: float, actor_scale: float, delta: float) -> void:
	var reading := str(roundi(3.6 * absf(distance) / maxf(delta, .00001)))
	if speed_display.text != reading:
		speed_display.text = reading
	for wheel in wheels:
		wheel.rotate_x(-distance / (.118*actor_scale))
