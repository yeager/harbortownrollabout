@tool
extends "res://tools/model_surface_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var dash := scene.find_child("Padded dashboard", true, false) as MeshInstance3D
	var door := scene.find_child("Cruiser door pleated insert", true, false) as MeshInstance3D
	if dash and door:
		# Match the padded upper dash to the door vinyl, independent of body tint.
		dash.set_surface_override_material(0, door.get_active_material(0))
	var dial := scene.find_child("Horizontal speedometer", true, false) as MeshInstance3D
	var ticks := scene.find_children("Speedometer tick*", "MeshInstance3D", true, false)
	if dial and ticks.size() == 13:
		_print_scale(dial, ticks)
	return scene

func _print_scale(dial: MeshInstance3D, ticks: Array[Node]) -> void:
	# The original bevelled bars float 1 mm in front of the instrument.
	# Print a single ivory scale just above the face, preserving both tick lengths.
	var face := (dial.transform * dial.get_aabb()).position.z
	var ink := StandardMaterial3D.new()
	ink.resource_name = "Ivory dial ink"
	ink.albedo_color = Color("#f0eee3")
	ink.roughness = .62
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tick: MeshInstance3D in ticks:
		if tick.get_parent() != dial.get_parent() or tick.get_child_count() != 0:
			return
		var bounds := tick.transform * tick.get_aabb()
		var center := bounds.get_center()
		center.z = face - .0004
		var mark := QuadMesh.new()
		mark.size = Vector2(bounds.size.x, bounds.size.y)
		surface.append_from(mark, 0, Transform3D(Basis(Vector3.UP, PI), center))
	surface.set_material(ink)
	var scale_mesh := surface.commit()
	var scale_part := ticks.front() as MeshInstance3D
	scale_part.name = "Printed speedometer scale"
	scale_part.transform = Transform3D.IDENTITY
	scale_part.mesh = scale_mesh
	scale_part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(1, ticks.size()):
		ticks[i].free()
