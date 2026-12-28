extends RefCounted

const TRIM := ["Clinic window surround", "Clinic window mullion", "Clinic window sill",
		"Rear window reveal", "Rear window mullion", "Rear window drip cap", "Clinic side window surround"]

var plaster := ShaderMaterial.new()
var glass := ShaderMaterial.new()

func _init() -> void:
	plaster.shader = preload("res://environment/clinic_plaster.gdshader")
	glass.shader = preload("res://environment/clinic_windows.gdshader")

func install(home: Node3D) -> void:
	home.find_child("Clinic facade", true, false).material_override = plaster
	_group(home.find_children("Tactile paving rib*", "MeshInstance3D", true, false), "Clinic tactile paving")
	# The four elevations have different pane dimensions and visibility bounds.
	var groups := {"Front": [], "Rear": [], "Left": [], "Right": []}
	groups.Front = home.find_children("Clinic window pane*", "MeshInstance3D", true, false)
	groups.Rear = home.find_children("Rear courtyard glazing*", "MeshInstance3D", true, false)
	for pane: MeshInstance3D in home.find_children("Clinic side window pane*", "MeshInstance3D", true, false):
		groups["Left" if pane.position.x < 0 else "Right"].append(pane)
	for side in groups:
		_group(groups[side], "Clinic windows " + side, glass)
	for title in TRIM:
		var pieces := home.find_children(title + "*", "MeshInstance3D", true, false)
		if title == "Clinic side window surround":
			var left := pieces.filter(func(p): return p.position.x < 0)
			var right := pieces.filter(func(p): return p.position.x > 0)
			_group(left, "Clinic trim left")
			_group(right, "Clinic trim right")
		else:
			_group(pieces, "Clinic trim " + title)

func _group(panes: Array, label: String, finish: Material = null) -> void:
	if panes.is_empty():
		return
	var first: MeshInstance3D = panes[0]
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = first.mesh
	batch.instance_count = panes.size()
	var windows := MultiMeshInstance3D.new()
	windows.name = label
	windows.multimesh = batch
	windows.material_override = finish
	first.get_parent().add_child(windows)
	for index in panes.size():
		var pane: MeshInstance3D = panes[index]
		batch.set_instance_transform(index, pane.transform)
		pane.free()
