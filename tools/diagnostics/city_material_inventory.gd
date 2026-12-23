extends SceneTree

# Count delivered active material slots after main-scene assembly and overrides.
# Run with pinned Godot NG and fresh absolute XDG directories.
const DEFAULT_NAMES := ["Biblioteket", "Polisstationen"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var names := DEFAULT_NAMES.duplicate()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--nodes="):
			names = Array(argument.trim_prefix("--nodes=").split(",", false))
	var game: Variant = load("res://main.tscn").instantiate()
	root.add_child(game)
	for i in 20:
		await process_frame
	game._start_game()
	for i in 10:
		await process_frame
	var failed := false
	for name: String in names:
		var matches: Array[Node] = game.find_children(name, "Node3D", true, false)
		if matches.size() != 1:
			push_error("Expected one city node named %s; found %d." % [name, matches.size()])
			failed = true
			continue
		var counts := {"meshes": 0, "surfaces": 0, "base": 0, "detail": 0,
			"normal": 0, "detail_normal": 0, "roughness": 0, "shader": 0,
			"override": 0}
		for node: MeshInstance3D in matches[0].find_children("*", "MeshInstance3D", true, false):
			if node.mesh == null:
				continue
			counts.meshes += 1
			for surface in node.mesh.get_surface_count():
				counts.surfaces += 1
				if node.material_override != null or node.get_surface_override_material(surface) != null:
					counts.override += 1
				var material := node.get_active_material(surface)
				if material is StandardMaterial3D:
					if material.albedo_texture:
						counts.base += 1
					if material.detail_albedo:
						counts.detail += 1
					if material.normal_texture:
						counts.normal += 1
					if material.detail_normal:
						counts.detail_normal += 1
					if material.roughness_texture:
						counts.roughness += 1
				elif material is ShaderMaterial:
					counts.shader += 1
		print("CITY_MATERIAL ", name, " ", JSON.stringify(counts))
	quit(1 if failed else 0)
