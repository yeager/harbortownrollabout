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
const SIDE_MODULES := {
	"ambulance": [Vector3(1.111, 2.46, -.38), Vector3(1.111, 2.46, -2.60)],
	"brandbil": [Vector3(1.052, 2.96, 2.55), Vector3(1.114, 2.98, -2.65)],
	"ladder_truck": [Vector3(1.159, 2.73, 2.74), Vector3(1.185, 1.64, -2.72)],
}
const REAR_MODULES := {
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
	if not FITTINGS.has(model_key):
		return
	var fitting: Array = FITTINGS[model_key]
	for prefix: String in fitting[0]:
		for part: Node in model.find_children(prefix + "*", "MeshInstance3D", true, false):
			part.get_parent().remove_child(part)
			part.queue_free()
	for position: Vector3 in fitting[1]:
		add_bar(model, position, fitting[2])
	var scene := load(FRONT_MODULE_PATH) as PackedScene
	var front: Array = FRONT_MODULES[model_key]
	for side in [-1, 1]:
		for index in front.size():
			var socket: Vector4 = front[index]
			_add_warning_module(model, scene, Vector3(side * socket.x, socket.y, socket.z),
				side * socket.w, "Front", (side < 0) == (index == 1), index == 0)
		if BLUE_GRILLE_MODULES.has(model_key):
			var grille: Vector3 = BLUE_GRILLE_MODULES[model_key] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, grille, 0, "Grille", side < 0)
		if SIDE_MODULES.has(model_key):
			var positions: Array = SIDE_MODULES[model_key]
			for index in positions.size():
				var position: Vector3 = positions[index] * Vector3(side, 1, 1)
				_add_warning_module(model, scene, position, side * PI * .5, "Side",
					(side < 0) == (index == 0))
			var rear: Vector3 = REAR_MODULES[model_key] * Vector3(side, 1, 1)
			_add_warning_module(model, scene, rear, PI, "Rear", side < 0)
		if model_key == "police_suv":
			_add_warning_module(model, scene, Vector3(side * 1.15, 1.375, .872),
				side * .27, "Mirror", side < 0, false, .49)

static func _add_warning_module(model: Node3D, scene: PackedScene, position: Vector3,
		yaw: float, mount: String, first_bank: bool, white := false, size := 1.0) -> void:
	var module := scene.instantiate() as Node3D
	module.position = position
	module.rotation.y = yaw
	module.scale = Vector3.ONE * size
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
	lamp.hide()

static func add_bar(model: Node3D, position: Vector3, width_scale: float) -> Node3D:
	var bar := (load(BAR_PATH) as PackedScene).instantiate() as Node3D
	bar.name = "Roof warning bar"
	bar.position = position
	bar.scale.x = width_scale
	model.add_child(bar, true)
	for lamp: MeshInstance3D in bar.find_children("Flash*", "MeshInstance3D", true, false):
		lamp.hide()
	return bar
