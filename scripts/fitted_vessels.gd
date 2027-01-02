extends RefCounted
## Fitted watercraft use the same local axes as their navigation and passenger rigs.

static func fit_ferry(ferry: Node3D, bodies: RefCounted) -> bool:
	var skin: Node3D = bodies._load_shell("lotten_fit")
	if not skin:
		return false
	var replacements := {
		"Hull": "Chined displacement hull",
		"Shelter": "Shelter roof",
		"Cap": "White wheelhouse roof",
		"Saloon": "Lotten lower saloon side",
		"Bridge": "Lotten wheelhouse side",
	}
	# Validate the complete set before changing any part of the passenger rig.
	for key in replacements:
		var mesh := skin.find_child(key, true, false) as MeshInstance3D
		var panel := ferry.find_child(replacements[key], true, false) as MeshInstance3D
		if not mesh or not mesh.mesh or (not panel and key not in ["Saloon", "Bridge"]):
			skin.free()
			return false
	var finish := (ferry.find_child("Main saloon", true, false) as MeshInstance3D).get_active_material(0)
	for key in replacements:
		var mesh := skin.find_child(key, true, false) as MeshInstance3D
		var panel := ferry.find_child(replacements[key], true, false) as MeshInstance3D
		if not panel:
			panel = MeshInstance3D.new()
			panel.name = replacements[key]
			ferry.add_child(panel)
		panel.mesh = mesh.mesh
		panel.material_override = finish
		panel.global_transform = ferry.global_transform
		panel.set_meta("fitted_panel", key)
	skin.free()
	return true


var exterior: Node3D
var cockpit: Array[Node3D] = []
var half_beam := 1.42
var beacon := Vector3(.79, 2.43, -.94)


func fit_patrol(boat: Node3D, bodies: RefCounted) -> void:
	var model: Node3D = bodies._load_shell("display_patrolboat")
	if not model:
		return
	var shell := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var box := shell.get_aabb()
	if box.size.distance_to(Vector3(.3345, .3163, 1.0)) > .005:
		model.free()
		return
	# Match the wake emitters at both ends and leave 11 cm at the landing.
	half_beam = 1.90
	beacon = Vector3(.79, 2.43, -.35)
	model.name = "Fitted patrol exterior"
	model.rotation.y = PI
	model.scale = Vector3(3.78 / box.size.x, 12.5, 12.5 / box.size.z)
	model.position = Vector3(0, -.70 - box.position.y * 12.5, -.35 + box.get_center().z * model.scale.z)
	# The generated glass is opaque. Use the working helm, windows, deck and
	# gauges in first person. Keep the shared light banks and radar live.
	for child in boat.get_children():
		if not child is Node3D or child is Light3D:
			continue
		if child.name == &"Roof warning bar":
			child.position.z = beacon.z
		elif child.name == &"Patrol radar":
			child.position = Vector3(0, 3.04, 2.60)
		elif not child.find_child("Flash*PatrolModule", true, false):
			cockpit.append(child)
			child.hide()
	boat.add_child(model)
	exterior = model


func show_helm(inside: bool) -> void:
	if not exterior or exterior.visible != inside:
		return
	exterior.visible = not inside
	for part in cockpit:
		part.visible = inside
