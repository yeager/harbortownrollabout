extends Node3D

const FLAVOURS := ["Berry Boing", "Minty Moo", "Purple Hiccup", "Lemon Comet", "Melon Wiggle", "Blue Blizzard"]

var captions: Array[Label3D] = []
var serving_task_light: SpotLight3D

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for label in captions: fit_caption(label)

func _ready() -> void:
	_fit_serving_shelf()
	add_caption("Ice cream", Vector3(0, 2.67, 1.035), .004, .92, 0)
	for side in [-1.0, 1.0]:
		add_caption("Harbor Town Ice Cream", Vector3(side * 1.08, 2.44, -1.25), .0045, 2.9, side * PI / 2)
	add_caption("Our ice creams", Vector3(0,2.32,-3.06), .0034, 1.55)
	for i in FLAVOURS.size():
		var center := Vector3(.55 - (i % 3)*.55, 1.78 - floori(i/3.0)*.47, -3.06)
		add_caption(FLAVOURS[i], center, .00145, .49)
	var diffuser := find_child("Serving light opal diffuser", true, false) as Node3D
	if diffuser:
		serving_task_light = SpotLight3D.new()
		serving_task_light.name = "Serving counter light"
		serving_task_light.position = to_local(diffuser.global_position) + Vector3(-.06,-.018,0)
		serving_task_light.rotation.x = -PI * .5
		serving_task_light.light_color = Color("#e6f4ff")
		serving_task_light.light_energy = .65
		serving_task_light.spot_range = .72
		serving_task_light.spot_angle = 67.0
		serving_task_light.hide()
		add_child(serving_task_light)

func _fit_serving_shelf() -> void:
	var shelf := find_child("Side serving shelf", true, false) as MeshInstance3D
	var edge := find_child("Serving shelf rolled edge", true, false) as MeshInstance3D
	var finish := shelf.get_active_material(0).duplicate() as StandardMaterial3D
	preload("res://art/surfaces/model_finish.gd").apply(finish, "brushed")
	finish.uv2_scale = Vector3(8.0, 8.0, 1.7)
	finish.roughness = .36
	shelf.set_surface_override_material(0, finish)
	edge.set_surface_override_material(0, finish)
	var head := CylinderMesh.new()
	head.height = .006
	head.top_radius = .008
	head.bottom_radius = .010
	head.radial_segments = 12
	head.material = finish
	var slot := BoxMesh.new()
	slot.size = Vector3(.001, .0025, .012)
	var recess := StandardMaterial3D.new()
	recess.albedo_color = Color("#353d40")
	slot.material = recess
	for bracket: MeshInstance3D in find_children("Serving shelf wall bracket*", "MeshInstance3D", true, false):
		for height in [-.038, .038]:
			var screw := MeshInstance3D.new()
			screw.name = "Shelf bracket fastener %.3f" % height
			screw.mesh = head
			screw.position = Vector3(.020, height, 0)
			screw.rotation.z = -PI * .5
			bracket.add_child(screw)
			var groove := MeshInstance3D.new()
			groove.name = "Fastener slot"
			groove.mesh = slot
			groove.position = Vector3(.0233, height, 0)
			bracket.add_child(groove)

func add_caption(words: String, center: Vector3, scale_per_pixel: float, width: float, facing: float = PI) -> void:
	var label := Label3D.new()
	label.text = words
	label.position = center
	label.rotation.y = facing
	label.font_size = 48
	label.outline_size = 0
	label.modulate = Color("#12284a")
	add_child(label)
	label.set_meta("design_scale",scale_per_pixel)
	label.set_meta("width",width)
	captions.append(label)
	fit_caption(label)

func fit_caption(label: Label3D) -> void:
	var length := ThemeDB.fallback_font.get_string_size(label.tr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x
	label.pixel_size = minf(label.get_meta("design_scale"), float(label.get_meta("width")) / maxf(length,1.0))


func set_serving_hatch_open(open: bool) -> Node3D:
	var hatch := find_child("IceServingHatch", true, false) as Node3D
	if serving_task_light:
		serving_task_light.visible = open and hatch != null
	var angle := 1.64 if open else 0.0
	if not hatch or is_equal_approx(hatch.rotation.z,angle):
		return null
	hatch.rotation.z = angle
	for index in 2:
		var body := find_child("Hatch support body bracket %d" % index, true, false) as Node3D
		var lid := hatch.find_child("Hatch support lid bracket %d" % index, true, false) as Node3D
		var barrel := find_child("Hatch support barrel %d" % index, true, false) as Node3D
		var rod := find_child("Hatch support rod %d" % index, true, false) as Node3D
		if body and lid and barrel and rod:
			var space := barrel.get_parent() as Node3D
			var start := space.to_local(body.global_position)
			var stop := space.to_local(lid.global_position)
			var axis := start.direction_to(stop)
			var alignment := Basis(Quaternion(Vector3.UP,axis))
			barrel.transform = Transform3D(alignment,start+axis*.215)
			rod.transform = Transform3D(alignment,stop-axis*.225)
	return hatch
