class_name LocalizedVehicleMarkings
extends Node3D
## Links mesh lettering to the same live locale as the rest of the city.

const AMBULANCE := [
	["Ambulansdekal*", "Ambulance", "AMBULANS"],
	# Separate translated halves leave the door seals exposed.
	["Bakre ambulansmärkning", "Ambulance", "AMBULANS", Vector3.FORWARD, -1],
	["Bakre ambulansmärkning", "Ambulance", "AMBULANS", Vector3.FORWARD, 1],
]
const PATROL := [
	["Door police lettering*", "Police", "POLIS", Vector3.RIGHT],
	["Bonnet police lettering", "Police", "POLIS", Vector3.UP],
	["Bakluckans märkning", "Police", "POLIS"],
]
const PATROL_SUV := [
	["Patrol door lettering*", "Police", "POLIS"],
	["Bonnet police legend", "Police", "POLIS", Vector3(0, 1, .12)],
	["Tailgate police lettering*", "Police", "POLIS"],
]
const POLICE_VAN := [
	["Sliding door police lettering*", "Police", "POLIS"],
	["Bonnet police lettering", "Police", "POLIS"],
	["Rear door police lettering", "Police", "POLIS"],
]
const POLICE_MOTORCYCLE := [["Windscreen POLIS marking", "Police", "POLIS"]]
const POLICE_HELICOPTER := [["Police fuselage lettering*", "Police", "POLIS"]]
const AMBULANCE_HELICOPTER := [["Ambulance lettering*", "Ambulance", "AMBULANS", Vector3.RIGHT]]
const DOCTOR_CAR := [
	["Doctor side marking*", "Emergency doctor", "AKUTLÄKARE"],
	["Bonnet doctor marking", "Emergency doctor", "AKUTLÄKARE", Vector3(0, 1, .18)],
]
const FIRE_ENGINE := [["Cab identity*", "Fire and rescue", "RÄDDNINGSTJÄNST"]]
const TAXI := [
	["Taxi door lettering", "Taxi", "TAXI"],
	["Taxi door lettering*002", "Taxi", "TAXI"],
	["Taxi door lettering*001", "Harbor Town", "SJÖSTAD"],
	["Taxi door lettering*003", "Harbor Town", "SJÖSTAD"],
	["Taxi roof lettering*", "Taxi", "TAXI"],
]
const FOOD_TRUCK := [
	["Roadside kitchen sign", "Street food", "STREET FOOD"],
	["Roadside name", "Quayside burgers", "KAJENS BURGARE"],
	["Serving counter lettering", "Quayside burgers", "KAJENS BURGARE"],
	["Shutter lettering KAJENS", "Quayside", "KAJENS"],
	["Shutter lettering BURGARE", "Burgers", "BURGARE"],
]
const MONSTER_TRUCK := [["Door lettering*", "Monster", "MONSTER"]]
const HEAVY_RECOVERY_KEY := "Heavy recovery truck"
const PANEL_CLIP := preload("res://vehicles/lettering_panel_clip.gdshader")

static func install_heavy_recovery(model: Node3D) -> void:
	var band := model.find_child("Recovery painted identity bands", true, false) as MeshInstance3D
	if band != null:
		band.visible = false
	# Body coordinates match the four tall leaves of the generated cabinet.
	# One text surface follows the leaves, another follows the recessed frame.
	var leaves := [Vector2(.739, 1.501), Vector2(-.151, .611),
		Vector2(-1.041, -.279), Vector2(-1.931, -1.169)]
	var frame := [Vector2(.639, .711), Vector2(-.251, -.179), Vector2(-1.141, -1.069)]
	for side: int in [-1, 1]:
		for layer in 2:
			var anchor := MeshInstance3D.new()
			anchor.name = "Heavy recovery service marking %d-%d" % [side, layer]
			var area := QuadMesh.new()
			area.size = Vector2(3.32, .40)
			anchor.mesh = area
			anchor.position = Vector3(side * (1.272 if layer == 0 else 1.2405), 2.38, -.215)
			anchor.rotation.y = side * PI * .5
			anchor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ranges: Array[Vector2] = []
			for span: Vector2 in (leaves if layer == 0 else frame):
				var a := -side * (span.x + .215)
				var b := -side * (span.y + .215)
				ranges.append(Vector2(minf(a,b), maxf(a,b)))
			anchor.set_meta("panel_ranges", ranges)
			model.add_child(anchor)
	install(model, [["Heavy recovery service marking*", HEAVY_RECOVERY_KEY, "", Vector3.RIGHT]])

var patterns: Array
var markings: Array[Dictionary] = []

static func install(model: Node3D, definitions: Array) -> void:
	var localizer := LocalizedVehicleMarkings.new()
	localizer.name = "Localized vehicle markings"
	localizer.patterns = definitions
	model.add_child(localizer)

func _ready() -> void:
	var model := get_parent() as Node3D
	for entry: Array in patterns:
		for original: MeshInstance3D in model.find_children(entry[0], "MeshInstance3D", true, false):
			_add_marking(original, entry)
	_refresh()

func _add_marking(original: MeshInstance3D, entry: Array) -> void:
	var fit := Basis.IDENTITY
	var box := original.get_aabb()
	var position := box.get_center()
	var normal := Vector3.UP
	var width := box.size.x
	var height := box.size.z
	if entry.size() == 3:
		fit = Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
		position.y = box.end.y
	else:
		var parent_space: Vector3 = entry[3].normalized()
		if absf(parent_space.x) > .9:
			parent_space *= signf((original.transform * position).x)
		normal = (original.basis.inverse() * parent_space).normalized()
		var up := Vector3.FORWARD if absf(parent_space.y) > .9 else Vector3.UP
		up = (original.basis.inverse() * up).slide(normal).normalized()
		fit = Basis(up.cross(normal), up, normal)
		var projected := Transform3D(fit.inverse(), Vector3.ZERO) * box
		width = projected.size.x
		height = projected.size.y
		position = fit * Vector3(projected.get_center().x, projected.get_center().y, projected.end.z)
	var text_mesh := TextMesh.new()
	text_mesh.font = ThemeDB.fallback_font
	text_mesh.font_size = 64
	# Painted markings need only a front face. Keep its original height
	# above the panel, including the former half millimetre of extrusion.
	text_mesh.depth = 0.0
	var clearance := .0015
	if entry[1] == "Harbor Town":
		# The taxi door has space beyond the original seven-letter city name.
		width = .49
		clearance = .001
	var overlay := MeshInstance3D.new()
	overlay.name = "Translated marking"
	overlay.mesh = text_mesh
	overlay.material_override = original.get_active_material(0)
	if original.has_meta("panel_ranges"):
		clearance = .001
		var ink := ShaderMaterial.new()
		ink.shader = PANEL_CLIP
		var ranges: Array = original.get_meta("panel_ranges")
		for index in ranges.size():
			ink.set_shader_parameter("panel_%d" % index, ranges[index])
		overlay.material_override = ink
	overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(overlay)
	overlay.transform = global_transform.affine_inverse() * original.global_transform * Transform3D(fit, position + normal * clearance)
	markings.append({"original": original, "overlay": overlay, "mesh": text_mesh,
		"key": entry[1], "source": entry[2], "width": width, "height": height,
		"rest": overlay.transform, "door": entry[4] if entry.size() > 4 else 0})
	overlay.set_meta("message_key", entry[1])

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_refresh()

func _refresh() -> void:
	for marking in markings:
		var word := tr(marking.key).to_upper()
		var native: bool = word == marking.source
		marking.original.visible = native
		marking.overlay.visible = not native
		if native:
			continue
		var text: TextMesh = marking.mesh
		var door: int = marking.door
		if door != 0:
			var split := word.length() / 2
			word = word.left(split) if door < 0 else word.substr(split)
		text.text = word
		var bounds := text.get_aabb()
		var uniform: float = marking.height / maxf(.001, bounds.size.y)
		var available: float = marking.width if door == 0 else .70
		var width := minf(uniform, available / maxf(.001, bounds.size.x))
		if marking.key == "Harbor Town":
			uniform = width
		if marking.original.has_meta("panel_ranges"):
			var ink := marking.overlay.material_override as ShaderMaterial
			ink.set_shader_parameter("glyph_center", bounds.get_center().x)
			ink.set_shader_parameter("glyph_scale", width)
		var rest: Transform3D = marking.rest
		if door != 0:
			var centre: float = marking.original.get_aabb().get_center().x
			rest.origin += rest.basis.x * (centre + door * (.046 + bounds.size.x * width * .5))
		var scale := Vector3(width, uniform, 1)
		marking.overlay.transform = rest * Transform3D(Basis.from_scale(scale), -bounds.get_center() * scale)
