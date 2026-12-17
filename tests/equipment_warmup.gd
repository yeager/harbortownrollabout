extends SceneTree

# Run with Compatibility and a fresh user directory, including default shadows.
const Warmup := preload("res://scripts/equipment_warmup.gd")

var sampled_finishes := {}
var shader_counts := {
	"library_brick.gdshader": 0,
	"library_granite.gdshader": 0,
	"scooter_side_reflector.gdshader": 0,
	"shepherd_coat.gdshader": 0,
}
var sampled_line := false
var sampled_equipment := false

func _initialize() -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		printerr("This test needs a Compatibility window.")
		quit(2)
		return
	node_added.connect(_observe)
	change_scene_to_file("res://branding/splash.tscn")
	_check.call_deferred()

func _observe(node: Node) -> void:
	if node is Warmup:
		for sample in node.get_children():
			if sample is MeshInstance3D and sample.material_override:
				var material := sample.material_override as ShaderMaterial
				if material and material.shader:
					var file := material.shader.resource_path.get_file()
					if shader_counts.has(file):
						shader_counts[file] += 1
						continue
				var van := current_scene.game.get_node("Polisstationen/PoliceVehicleYard/PoliceMinibus") as Node3D
				for pattern in ["Headlight projector optic*", "Rear door reflective panel*"]:
					var part := van.find_child(pattern, true, false) as MeshInstance3D
					if part and part.get_surface_override_material(0) == sample.material_override:
						sampled_finishes[pattern] = true
			if sample is MultiMeshInstance3D:
				sampled_equipment = true
			if sample is MeshInstance3D and sample.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				var line := current_scene.game.get_node("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
				sampled_line = sample.mesh == line.mesh and line.is_inside_tree()

func _check() -> void:
	while not current_scene or current_scene.scene_file_path != "res://main.tscn":
		await process_frame
	node_added.disconnect(_observe)
	await RenderingServer.frame_post_draw
	var remaining := root.find_children("*", "SubViewport", true, false).filter(func(v): return v is Warmup)
	print("Warmup equipment=", sampled_equipment, " line=", sampled_line, " remaining=", remaining.size())
	if "--capture-menu" in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_png("user://warmup-menu.png")
	print("Minibus finishes ", sampled_finishes.keys())
	var passed := sampled_finishes.size() == 2 and sampled_line and sampled_equipment and remaining.is_empty()
	print("Street samples ", shader_counts)
	for file in shader_counts:
		passed = passed and shader_counts[file] == (1 if file == "shepherd_coat.gdshader" else 2)
	current_scene._finish_quit(false, 0 if passed else 1)
