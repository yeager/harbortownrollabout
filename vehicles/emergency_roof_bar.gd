extends RefCounted

const BAR_PATH := "res://vehicles/emergency_roof_bar.glb"
const FRONT_MODULE_PATH := "res://vehicles/emergency_front_module.glb"
## Light recesses in imported model space. Each entry is x, y, z and outward yaw.
const FRONT_MODULES := {
	"ambulance": [Vector4(.30, 1.08, 3.193, .10), Vector4(.45, .95, 3.209, .13)],
	"polisbil": [Vector4(.30, .98, 2.382, .14), Vector4(.61, .78, 2.275, .38)],
	"brandbil": [Vector4(.35, 1.36, 3.431, .11), Vector4(.60, .95, 3.527, .10)],
	"police_suv": [Vector4(.22, .96, 2.420, .12), Vector4(.60, .80, 2.338, .38)],
	"ladder_truck": [Vector4(.30, 1.432, 3.690, 0), Vector4(.78, .95, 3.906, .17)],
	"doctor_suv": [Vector4(.30, 1.10, 2.472, .07), Vector4(.60, .95, 2.452, .17)],
	"police_minibus": [Vector4(.30, .95, 2.648, 0), Vector4(.60, .80, 2.642, .10)],
}
# Positions sampled on the imported body panels in metres, before road rotation.
# A second blue pair sits in the upper grille, separate from white scene optics.
const UPPER_GRILLE_MODULES := {
	"brandbil": Vector3(.52, 1.37, 3.494),
	"ladder_truck": Vector3(.49, 1.49, 3.690),
}
const LOW_SIDE := {
	"ambulance": Vector3(1.012, 1.08, 2.52),
	"brandbil": Vector3(1.18, 1.28, 2.45),
	"ladder_truck": Vector3(1.18, 1.64, 2.74),
}
const SIDE_MODULES := {
	"polisbil": [Vector3(.945, .96, 1.83), Vector3(.886, .96, -1.99)],
	"police_suv": [Vector3(.992, .96, 1.84), Vector3(1.014, .96, -1.98)],
	"doctor_suv": [Vector3(.952, .97, 1.83), Vector3(.953, .97, -2.02)],
	"police_minibus": [Vector3(1.024, 1.08, 1.78), Vector3(1.024, 1.08, -2.14)],
	"sandcat": [Vector3(.939, 1.25, 1.35), Vector3(1.073, 1.25, -1.84)],
	"police_motorcycle": [Vector3(.295, .91, .57), Vector3(.406, .91, -.72)],
	"ambulance": [Vector3(1.114, 2.46, -.38), Vector3(1.114, 2.46, -2.60)],
	"brandbil": [Vector3(1.052, 2.96, 2.55), Vector3(1.114, 2.98, -2.65)],
	"ladder_truck": [Vector3(1.159, 2.73, 2.74), Vector3(1.185, 1.64, -2.72)],
}
const REAR_MODULES := {
	"polisbil": Vector3(.67, 1.02, -2.454),
	"police_suv": Vector3(.65, 1.02, -2.341),
	"doctor_suv": Vector3(.63, 1.04, -2.477),
	"police_minibus": Vector3(.72, 1.16, -2.57),
	"sandcat": Vector3(.77, 1.53, -2.199),
	"police_motorcycle": Vector3(.29, .71, -.864),
	"ambulance": Vector3(.91, 2.32, -3.095),
	"brandbil": Vector3(1.055, 2.82, -3.39),
	"ladder_truck": Vector3(.91, 1.45, -3.873),
}
const BLUE_GRILLE_MODULES := {
	"brandbil": Vector3(.48, 1.10, 3.451),
	"ladder_truck": Vector3(.48, 1.32, 3.690),
}
const FITTINGS := {
	"ambulance": [
		["Beacon mounting foot", "Cobalt polycarbonate casing", "FlashBlue_RoofBeacon", "FlashRed_RoofBeacon"],
		[Vector3(0, 2.658, -.06), Vector3(0, 2.658, -2.77)], 1.28],
	"polisbil": [
		["Patrol lightbar", "Lightbar mounting tab", "Lightbar foot fastener", "Blue lens surround",
			"FlashBlue_Left", "FlashRed_Right"],
		[Vector3(0, 1.801, .08)], .85],
	"brandbil": [
		["Beacon mounting", "Blue beacon lens", "Blue optic bezel", "LED reflector",
			"FlashBlue_Left", "FlashRed_Right", "Forward scene lamp"],
		[Vector3(0, 3.245, 2.73)], 1.15],
	"police_suv": [
		["Lightbar mounting foot", "Roof lightbar mounting rail", "Emergency bar blue polycarbonate",
			"Aluminium lightbar end cap", "Clear centre work light lens", "Lightbar central optic",
			"FlashBlue_Left", "FlashRed_Right"],
		[Vector3(0, 1.845, .23)], .83],
	"ladder_truck": [
		["Roof blue light"], [Vector3(0, 2.892, 3.475)], 1.44],
	"police_minibus": [
		["Blue lightbar module"],
		[Vector3(0, 2.396, .91), Vector3(0, 2.396, -1.83)], .98],
	"doctor_suv": [
		["Blue lightbar", "Low-profile lightbar housing", "Lightbar LED cell"],
		[Vector3(0, 1.808, .165)], .90],
}

static var white_finish: StandardMaterial3D

static func install(model: Node3D, model_key: String) -> void:
	if not SIDE_MODULES.has(model_key):
		return
	# The motorcycle and Sandcat already include their own front and upper optics.
	var fitting: Array = FITTINGS.get(model_key, [[], [], 1.0])
	for prefix: String in fitting[0]:
		for part: Node in model.find_children(prefix + "*", "MeshInstance3D", true, false):
			part.get_parent().remove_child(part)
			part.queue_free()
	for position: Vector3 in fitting[1]:
		add_bar(model, position, fitting[2])
	var scene := load(FRONT_MODULE_PATH) as PackedScene
	var front: Array = FRONT_MODULES.get(model_key, [])
	var size := .52 if model_key == "police_motorcycle" else 1.0
	for side in [-1, 1]:
		for index in front.size():
			var socket: Vector4 = front[index]
			_add_warning_module(model, scene, Vector3(side * socket.x, socket.y, socket.z),
				side * socket.w, "Front", (side < 0) == (index == 1), index == 0)
		if BLUE_GRILLE_MODULES.has(model_key):
			var grille: Vector3 = BLUE_GRILLE_MODULES[model_key] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, grille, 0, "Grille", side < 0)
		if UPPER_GRILLE_MODULES.has(model_key):
			var upper: Vector3 = UPPER_GRILLE_MODULES[model_key] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, upper, 0, "UpperGrille", side > 0, false, .86)
		if LOW_SIDE.has(model_key):
			var low: Vector3 = LOW_SIDE[model_key] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, low, side * PI * .5, "Corner", side > 0)
		var positions: Array = SIDE_MODULES[model_key]
		for index in positions.size():
			var position: Vector3 = positions[index] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, position, side * PI * .5, "Side",
				(side < 0) == (index == 0), false, size)
		var rear: Vector3 = REAR_MODULES[model_key] * Vector3(side, 1, 1)
		_add_warning_module(model, scene, rear, PI, "Rear", side < 0, false, size)
		if model_key == "police_suv":
			_add_warning_module(model, scene, Vector3(side * 1.15, 1.375, .872),
				side * .27, "Mirror", side < 0, false, .49)

static func _add_warning_module(model: Node3D, scene: PackedScene, position: Vector3,
		yaw: float, mount: String, first_bank: bool, white := false, size := 1.0) -> MeshInstance3D:
	var module := scene.instantiate() as Node3D
	module.position = position
	module.rotation.y = yaw
	module.scale = Vector3(size, size * 1.25, size)
	model.add_child(module, true)
	var lamp := module.find_child("Warning emitters", true, false) as MeshInstance3D
	# The legacy Blue/Red names select alternating banks, regardless of LED colour.
	lamp.name = ("FlashBlue" if first_bank else "FlashRed") + mount + "Module"
	lamp.set_meta(&"warning_module", true)
	if white:
		if not white_finish:
			white_finish = lamp.get_active_material(0).duplicate() as StandardMaterial3D
			white_finish.albedo_color = Color("#e8f4ff")
			white_finish.emission = Color("#f0f7ff")
		lamp.material_override = white_finish
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.hide()
	return lamp

static func add_patrol_modules(boat: Node3D, side: int, lens: StandardMaterial3D) -> void:
	var scene := load(FRONT_MODULE_PATH) as PackedScene
	# The boat points down -Z. Pair opposite corners on the same roof bank.
	for socket in [Vector4(side * .87, 2.27, -1.50, PI),
			Vector4(side * 1.15, 2.27, -1.23, side * PI * .5),
			Vector4(-side * 1.15, 2.27, 1.34, -side * PI * .5),
			Vector4(-side * .87, 2.27, 1.60, 0)]:
		var lamp := _add_warning_module(boat, scene, Vector3(socket.x, socket.y, socket.z),
			socket.w, "Patrol", side < 0)
		lamp.material_override = lens
		lamp.show()

static func add_bar(model: Node3D, position: Vector3, width_scale: float) -> Node3D:
	var bar := (load(BAR_PATH) as PackedScene).instantiate() as Node3D
	bar.name = "Roof warning bar"
	bar.position = position
	bar.scale.x = width_scale
	model.add_child(bar, true)
	for lamp: MeshInstance3D in bar.find_children("Flash*", "MeshInstance3D", true, false):
		lamp.hide()
	return bar
