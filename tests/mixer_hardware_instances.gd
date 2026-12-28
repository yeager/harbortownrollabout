extends SceneTree
const Instances := preload("res://scripts/static_mesh_instances.gd")
const MixerHardware := preload("res://scripts/mixer_hardware_instances.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	await process_frame
	var site = game.get_node("ConstructionSite")
	var shared_trim: ArrayMesh
	for mixer: Node3D in [site.mixer, site.pump_mixer]:
		var counts: Vector2i = mixer.get_meta("hardware_instance_counts", Vector2i.ZERO)
		# Six wheels now replace 120 imported nuts and vents before chassis batching.
		assert(counts == Vector2i(122, 34), "Both construction mixers need the imported hardware groups")
		assert(MixerHardware.build(mixer) == Vector2i.ZERO, "Build must be idempotent")
		var assembly := mixer.get_node("tipper/Harbor Town tipper") as Node3D
		var groups := assembly.find_children("Static detail instances*", "MultiMeshInstance3D", true, false)
		assert(groups.size() == counts.y)
		for group: MultiMeshInstance3D in groups:
			var sources: Array = group.get_meta(Instances.SOURCES_META)
			assert(sources.size() == group.multimesh.instance_count)
			for source: MeshInstance3D in sources:
				assert(not source.visible and source.get_parent() == group.get_parent())
				assert(String(source.get_active_material(0).resource_name) in MixerHardware.HARDWARE_FINISHES,
					"Tires, lamps and body finishes must remain separate")
		assert(mixer.wheels.size() == 6)
		assert(assembly.find_children("Wheel lug nut*", "MeshInstance3D", true, false).size() == 6)
		assert(assembly.find_children("Fälghål skuggficka*", "MeshInstance3D", true, false).is_empty())
		var poses := {}
		for wheel: Node3D in mixer.wheels:
			var trim := wheel.get_node("Wheel lug nut assembly") as MeshInstance3D
			assert(trim.visible and trim.mesh is ArrayMesh)
			if not shared_trim:
				shared_trim = trim.mesh
				assert(shared_trim.get_surface_count() == 2)
				assert(trim.get_active_material(0) != trim.get_active_material(1))
				for surface in 2:
					assert(trim.get_active_material(surface) != null)
					assert(shared_trim.surface_get_array_index_len(surface) > 0)
			assert(trim.mesh == shared_trim)
			poses[trim] = trim.global_transform
		assert(poses.size() == 6)
		mixer.update_mixer(0.1, 0.0, false, 0.5, 0.0)
		for trim: MeshInstance3D in poses:
			var before: Transform3D = poses[trim]
			assert(not before.basis.is_equal_approx(trim.global_basis), "Wheel hardware must rotate")
			assert(before.origin.is_equal_approx(trim.global_position), "Trim must remain centred")
	print("Both mixers grouped 122 chassis parts into 34 groups and rotated all six shared wheel assemblies")
	game._finish_quit(false)
