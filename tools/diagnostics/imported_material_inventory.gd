extends SceneTree

# Usage: git ls-files '*.glb' > /tmp/harbortown-glbs.txt
# godot-4.8 --headless --path . --script res://tools/diagnostics/imported_material_inventory.gd -- --paths=/tmp/harbortown-glbs.txt
func _initialize() -> void:
	var paths_file := ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--paths="):
			paths_file = argument.trim_prefix("--paths=")
	if paths_file.is_empty() or not FileAccess.file_exists(paths_file):
		push_error("Pass --paths=<absolute newline-separated GLB file list>.")
		quit(2)
		return
	var totals := {}
	var paths := FileAccess.get_file_as_string(paths_file).split("\n", false)
	var skipped := 0
	var failed := 0
	for relative: String in paths:
		var path := "res://" + relative
		var group := relative.get_slice("/", 0)
		if group not in ["vehicles", "environment", "characters"]:
			print("SKIPPED source-only ", path)
			skipped += 1
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			print("FAILED ", path)
			failed += 1
			continue
		var scene := packed.instantiate()
		var counts := {"meshes": 0, "surfaces": 0, "standard": 0, "shader": 0, "base": 0, "detail": 0, "normal": 0, "detail_normal": 0, "roughness": 0, "override": 0}
		var nodes: Array[Node] = [scene]
		while not nodes.is_empty():
			var node: Node = nodes.pop_back()
			for child in node.get_children():
				nodes.append(child)
			if not node is MeshInstance3D:
				continue
			var mesh := node as MeshInstance3D
			if mesh.mesh == null:
				continue
			counts.meshes += 1
			for i in mesh.mesh.get_surface_count():
				counts.surfaces += 1
				if mesh.get_surface_override_material(i) != null:
					counts.override += 1
				var material := mesh.get_active_material(i)
				if material is StandardMaterial3D:
					var mat := material as StandardMaterial3D
					counts.standard += 1
					if mat.albedo_texture: counts.base += 1
					if mat.detail_albedo: counts.detail += 1
					if mat.normal_texture: counts.normal += 1
					if mat.detail_normal: counts.detail_normal += 1
					if mat.roughness_texture: counts.roughness += 1
				elif material is ShaderMaterial:
					counts.shader += 1
		print(path, " ", JSON.stringify(counts))
		if not totals.has(group):
			totals[group] = {"files": 0, "meshes": 0, "surfaces": 0, "standard": 0, "shader": 0, "base": 0, "detail": 0, "normal": 0, "detail_normal": 0, "roughness": 0, "override": 0}
		totals[group].files += 1
		for key: String in counts:
			totals[group][key] += counts[key]
		scene.free()
	for group: String in totals:
		print("TOTAL ", group, " ", JSON.stringify(totals[group]))
	print("SKIPPED source-only files ", skipped)
	quit(1 if failed > 0 else 0)
