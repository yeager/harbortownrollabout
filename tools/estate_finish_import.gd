@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	var tread: StandardMaterial3D
	var surround: StandardMaterial3D
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var finish := part.mesh.surface_get_material(index) as StandardMaterial3D
			if not finish:
				continue
			match finish.resource_name:
				"Graphite trim":
					if part.name.begins_with("Wrapped tail lamp housing"):
						if not surround:
							surround = finish.duplicate()
							surround.resource_name = "Ruby rear lamp surround"
							surround.albedo_color = Color("#70101e")
							surround.roughness = .19
							surround.metallic = 0.0
						part.mesh.surface_set_material(index, surround)
				"Glacier white enamel":
					finish.albedo_color = Color("#bec1c2")
					finish.roughness = .33
					finish.metallic = .06
				"Tail lamp":
					finish.albedo_color = Color("#9e101b")
					finish.roughness = .23
				"Tire rubber":
					# Window seals and liners share the rubber but have open backs.
					if part.name.begins_with("Däck"):
						if not tread:
							tread = finish.duplicate()
							tread.resource_name = finish.resource_name
							tread.cull_mode = BaseMaterial3D.CULL_BACK
						part.mesh.surface_set_material(index, tread)
	return scene
