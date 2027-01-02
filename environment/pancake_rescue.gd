extends Node3D
## A café roof rescue using the actual truck ladder and its level basket.

const TITLE := "Pancake emergency"
const DRIVE := "Drive the ladder truck to the café."
const RAISE := "Raise the ladder"
const FLIP := "Flip the pancake"
const DONE := "Flippity-flop! The pancake is safely on its plate."
const STOP := Vector3(-39, 0, 37.35)
const ROOF := Vector3(-39, 3.78, 42.55)
const PLATE := Vector3(-39, .25, 41.15)
const RADIUS := 3.2
const PIVOT := Vector3(0, 3.18, -2.72)
const LADDER_PARTS := ["Main ladder chord", "Ladder web", "Nested ladder rail", "Ladder section guide", "Ladder rung"]
const BASKET_PARTS := ["Rescue basket", "Basket", "Unit designation"]
enum Stage { OFF, WAITING, RAISING, READY, FLIPPING, LOWERING, DONE }

var stage := Stage.OFF
var progress := 0.0
var pancake: Node3D
var plate: MeshInstance3D
var spatula: Node3D
var movable_ladder: Node3D
var level_basket: Node3D
var turntable: Node3D
var helper: Node3D
var movable_parts: Array[Dictionary] = []
var raised_model_transform: Transform3D
var basket_rest := Vector3.ZERO
var chime: AudioStreamPlayer3D
var sweep: AudioStreamPlayer3D
var landing: AudioStreamPlayer3D

func _stop_sounds() -> void:
	if chime:
		chime.stop()
		sweep.stop()
		landing.stop()

func active() -> bool:
	return stage not in [Stage.OFF, Stage.DONE]

func deployed() -> bool:
	return stage in [Stage.RAISING, Stage.READY, Stage.FLIPPING, Stage.LOWERING]

func start(city: Node3D) -> void:
	if pancake == null:
		_build_props(city)
	_stop_sounds()
	pancake.position = ROOF
	pancake.rotation = Vector3.ZERO
	plate.show()
	stage = Stage.WAITING
	progress = 0.0
	show()

func reset() -> void:
	_stop_sounds()
	_restore_ladder()
	stage = Stage.OFF
	hide()

func near_stop(city: Node3D) -> bool:
	var point: Vector3 = city.ambulance.position
	return Vector2(point.x - STOP.x, point.z - STOP.z).length() < RADIUS

func instruction(city: Node3D) -> String:
	match stage:
		Stage.WAITING: return RAISE if near_stop(city) else DRIVE
		Stage.READY: return FLIP
	return TITLE

const ROAD_GROUPS := &"stowed_ladder_groups"
const Instances := preload("res://scripts/static_mesh_instances.gd")
const Hardware := preload("res://scripts/mixer_hardware_instances.gd")

# Only the two large sets of identical bars have no distance-dependent geometry.
# Leave the section guides and all moving joints on their original render path.
func prepare_stowed_ladder(model: Node3D) -> void:
	var bars: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("Ladder *", "MeshInstance3D", true, false):
		if not (part.name.begins_with("Ladder rung") or part.name.begins_with("Ladder web")):
			continue
		if part.mesh is ArrayMesh and Instances._eligible(part) \
				and RenderingServer.mesh_get_surface(part.mesh.get_rid(), 0).get("lods", []).is_empty():
			bars.append(part)
	if bars.is_empty():
		return
	Hardware.share_meshes(bars)
	if Instances.build(model, Hardware.HARDWARE_FINISHES, bars, 20).y == 0:
		return
	var groups: Array[MultiMeshInstance3D] = []
	for group: MultiMeshInstance3D in model.find_children("*", "MultiMeshInstance3D", true, false):
		if group.has_meta(Instances.SOURCES_META) and group.get_meta(Instances.SOURCES_META)[0] in bars:
			groups.append(group)
	model.set_meta(ROAD_GROUPS, groups)

func set_stowed_groups(model: Node3D, stowed: bool) -> void:
	for group: MultiMeshInstance3D in model.get_meta(ROAD_GROUPS, []):
		group.visible = stowed
		for source: MeshInstance3D in group.get_meta(Instances.SOURCES_META):
			source.visible = not stowed

func raise(model: Node3D, driver: Node3D) -> bool:
	var floor_part := model.find_child("Rescue basket floor", true, false) as Node3D
	if floor_part == null:
		return false
	set_stowed_groups(model, false)
	basket_rest = model.to_local(floor_part.global_position)
	movable_ladder = Node3D.new()
	level_basket = Node3D.new()
	turntable = Node3D.new()
	model.add_child(turntable)
	turntable.position = Vector3(0, 1.85, PIVOT.z)
	model.add_child(movable_ladder)
	model.add_child(level_basket)
	movable_ladder.position = PIVOT
	level_basket.position = basket_rest
	for part: Node3D in model.find_children("*", "GeometryInstance3D", true, false):
		if not (part is MeshInstance3D or part is MultiMeshInstance3D):
			continue
		if movable_ladder.is_ancestor_of(part) or level_basket.is_ancestor_of(part) or turntable.is_ancestor_of(part):
			continue
		var target := _section(String(part.name))
		if target == null:
			continue
		movable_parts.append({"part": part, "parent": part.get_parent(), "pose": part.transform})
		part.reparent(target, true)
	helper = driver.duplicate(0) as Node3D
	level_basket.add_child(helper)
	helper.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, .08, 0))
	helper.hide()
	stage = Stage.RAISING
	progress = 0.0
	return true

func begin_flip() -> void:
	stage = Stage.FLIPPING
	progress = 0.0

func advance(city: Node3D, delta: float) -> void:
	if stage == Stage.RAISING:
		progress = minf(progress + delta / 2.8, 1.0)
		_pose_ladder(smoothstep(0.0, 1.0, progress))
		if progress == 1.0:
			stage = Stage.READY
			city._refresh_dispatch()
	elif stage == Stage.FLIPPING:
		var previous := progress
		progress = minf(progress + delta / 1.9, 1.0)
		# The basket stays at the roof during the flip. Re-aim if the truck moved.
		if movable_ladder.get_parent_node_3d().global_transform != raised_model_transform:
			_pose_ladder(1.0)
		_pose_spatula(lerpf(-.22, .45, progress))
		var blade_progress := smoothstep(0.0, .28, progress)
		spatula.position.z += blade_progress * .48
		var flight := clampf((progress - .28) / .72, 0.0, 1.0)
		pancake.position = ROOF.lerp(PLATE + Vector3.UP * .12, flight)
		pancake.position.y += sin(flight * PI) * 1.35
		pancake.rotation.x = flight * TAU
		if progress == 1.0:
			sweep.stop()
			landing.play()
			chime.play()
			stage = Stage.LOWERING
			progress = 0.0
		elif previous < .28 and progress >= .28:
			sweep.play((progress - .28) * 1.9)
	elif stage == Stage.LOWERING:
		progress = minf(progress + delta / 2.35, 1.0)
		_pose_ladder(1.0 - smoothstep(0.0, 1.0, progress))
		if progress == 1.0:
			_restore_ladder()
			stage = Stage.DONE
			city.phone.receive(DONE)
			city.message = tr(DONE)
			city.message_timer = 8.0
			city._refresh_ui()

const TURNTABLE_PARTS := ["Turntable housing", "Ladder pivot cheek", "Ladder lift"]
const SUPPORT_PARTS := ["Slew ring", "Ladder transport", "Transport cradle"]

static func _matches(label: String, prefixes: Array) -> bool:
	for prefix: String in prefixes:
		if label.begins_with(prefix):
			return true
	return false

static func is_aerial_part(label: String) -> bool:
	return _matches(label, LADDER_PARTS) or _matches(label, BASKET_PARTS) \
		or _matches(label, TURNTABLE_PARTS) or _matches(label, SUPPORT_PARTS)

func _section(label: String) -> Node3D:
	if _matches(label, TURNTABLE_PARTS):
		return turntable
	if _matches(label, LADDER_PARTS):
		return movable_ladder
	if _matches(label, BASKET_PARTS):
		return level_basket
	return null

func _pose_ladder(amount: float) -> void:
	var model := movable_ladder.get_parent() as Node3D
	var aim := model.to_local(ROOF + Vector3(0, -.28, -1.65))
	var rest := basket_rest - PIVOT
	var endpoint := rest.lerp(aim - PIVOT, amount)
	# Keep the platform level while the ladder rotates and extends.
	var direction := endpoint.normalized()
	movable_ladder.basis = Basis.looking_at(direction, Vector3.UP, true) \
		.scaled_local(Vector3(1, 1, endpoint.length() / rest.length()))
	level_basket.position = PIVOT + endpoint
	var horizontal := Vector3(direction.x, 0.0, direction.z).normalized()
	level_basket.basis = Basis.looking_at(horizontal, Vector3.UP, true)
	turntable.basis = level_basket.basis
	helper.visible = amount > .55
	spatula.visible = amount > .83
	if amount == 1.0:
		raised_model_transform = model.global_transform
	if stage != Stage.FLIPPING:
		_pose_spatula(-.22)

func _pose_spatula(angle: float) -> void:
	spatula.position = level_basket.global_position + Vector3(0, .54, 1.02)
	spatula.rotation.x = angle

func _restore_ladder() -> void:
	for held in movable_parts:
		if is_instance_valid(held.part) and is_instance_valid(held.parent):
			held.part.reparent(held.parent, false)
			held.part.transform = held.pose
	movable_parts.clear()
	if is_instance_valid(movable_ladder) and movable_ladder.get_parent_node_3d():
		set_stowed_groups(movable_ladder.get_parent_node_3d(), true)
	for section in [movable_ladder, level_basket, turntable]:
		if is_instance_valid(section):
			section.queue_free()
	movable_ladder = null
	level_basket = null
	turntable = null
	if is_instance_valid(spatula):
		spatula.hide()

func _build_props(city: Node3D) -> void:
	pancake = Node3D.new()
	add_child(pancake)
	_disc(pancake, Vector3.ZERO, 1.06, .18, Color("#cf8339"))
	_disc(pancake, Vector3(0, .088, .02), .97, .035, Color("#e8a747"))
	_disc(pancake, Vector3(-.25, .115, -.10), .39, .022, Color("#a65c31"))
	_disc(pancake, Vector3(.21, .116, .14), .31, .024, Color("#b96c34"))
	var butter: MeshInstance3D = city._make_box("Butter pat", Vector3(.36, .12, .31),
		Vector3(0, .176, 0), Color("#fff09a"), false, pancake)
	butter.rotation.y = .34
	plate = _disc(self, PLATE, 1.21, .085, Color("#f0fbff"))
	_disc(plate, Vector3(0, .047, 0), 1.16, .025, Color("#87c8de"))
	_disc(plate, Vector3(0, .064, 0), 1.07, .020, Color("#f2fbff"))
	spatula = Node3D.new()
	add_child(spatula)
	city._make_box("Turner grip", Vector3(.23, .21, 1.47), Vector3(0, 0, -.51),
		Color("#c53655"), false, spatula)
	city._make_box("Turner shank", Vector3(.20, .09, .90), Vector3(0, -.056, .28),
		Color("#bfc8d0"), false, spatula)
	_disc(spatula, Vector3(0, -.078, .90), .59, .08, Color("#42414e")).scale.z = 1.13
	spatula.hide()
	chime = AudioStreamPlayer3D.new()
	chime.stream = preload("res://audio/star_pickup.wav")
	chime.position = PLATE
	chime.volume_db = -12
	add_child(chime)
	sweep = AudioStreamPlayer3D.new()
	sweep.stream = preload("res://audio/pancake_flip.wav")
	sweep.volume_db = -10
	pancake.add_child(sweep)
	landing = AudioStreamPlayer3D.new()
	landing.stream = preload("res://audio/pancake_plate.wav")
	landing.volume_db = -9
	plate.add_child(landing)
	for cue in [sweep, landing, chime]:
		cue.bus = &"Traffic and radio"
		cue.unit_size = 6.0
		cue.max_distance = 30.0
		cue.max_db = -8.0

func _disc(parent: Node3D, at: Vector3, radius: float, depth: float, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius * .97
	shape.height = depth
	shape.radial_segments = 48
	var finish := StandardMaterial3D.new()
	finish.albedo_color = tint
	finish.roughness = .67
	part.mesh = shape
	part.material_override = finish
	part.position = at
	parent.add_child(part)
	return part
