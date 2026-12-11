extends Node3D
## Standalone model assembly. Police markings follow the existing language catalog.
## The city selection/mission integration is intentionally a separate review gate.
var markings: Array[Label3D] = []
const TIRE_RADIUS := (19.5 * .0254 + 2.0 * .285 * .70) * .5
const LONGITUDINAL_SCALE := 5.20 / 6.23
const WIDTH_SCALE := 2.22 / 2.42
const HEIGHT_SCALE := 2.60 / 2.885
var steering_control: Node3D

func _ready() -> void:
	for side in [-1, 1]:
		_add_marking(Vector3(side * 1.065 * WIDTH_SCALE, 1.62 * HEIGHT_SCALE, -1.05 * LONGITUDINAL_SCALE), side * PI * .5)
	_add_marking(Vector3(0, 1.65 * HEIGHT_SCALE, -2.65 * LONGITUDINAL_SCALE), PI)
	_fit_controls()
	_fit_flash_overlays()
	_refresh_markings()

func _fit_controls() -> void:
	for title in ["Front_wheel_L", "Front_wheel_R", "Rear_wheel_L", "Rear_wheel_R"]:
		var wheel := find_child(title, true, false) as Node3D
		var knuckle := Node3D.new()
		wheel.get_parent().add_child(knuckle)
		knuckle.name = "Sandcat steering knuckle " + title
		knuckle.global_position = wheel.global_position
		wheel.reparent(knuckle)
		wheel.set_meta("radius", TIRE_RADIUS)
		wheel.add_to_group("yard_wheels")
	steering_control = Node3D.new()
	steering_control.name = "Sandcat steering control"
	add_child(steering_control)
	steering_control.global_position = find_child("Steering_wheel_anchor", true, false).global_position
	steering_control.rotation.x = deg_to_rad(-155)
	for title in ["Steering_rim", "Steering_hub"]:
		find_child(title, true, false).reparent(steering_control)

func _fit_flash_overlays() -> void:
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if not String(part.name).begins_with("Lightbar_blue_end") and not String(part.name).begins_with("Grille_blue_module"):
			continue
		var flash := MeshInstance3D.new()
		flash.mesh = part.mesh
		flash.name = "FlashBlueSandcat" if part.position.x < 0 else "FlashRedSandcat"
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("1965ff")
		finish.emission_enabled = true
		finish.emission = Color("075cff")
		finish.emission_energy_multiplier = 3.0
		flash.material_override = finish
		# A scaled overlay clears the molded lens without coplanar faces.
		part.add_child(flash)
		flash.scale = Vector3.ONE * 1.06
		flash.hide()

func _add_marking(at: Vector3, yaw: float) -> void:
	var label := Label3D.new()
	label.name = "Localized police marking"
	label.position = at
	label.rotation.y = yaw
	label.font_size = 96
	label.pixel_size = .0024
	label.outline_size = 0
	label.modulate = Color("f1f3ed")
	label.no_depth_test = false
	add_child(label)
	markings.append(label)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_refresh_markings()

func _refresh_markings() -> void:
	for label in markings:
		label.text = tr("Police").to_upper()
