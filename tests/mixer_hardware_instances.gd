extends SceneTree
const Instances := preload("res://scripts/static_mesh_instances.gd")
const MixerHardware := preload("res://scripts/mixer_hardware_instances.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	await process_frame
	var site = game.get_node("ConstructionSite")
	for mixer: Node3D in [site.mixer, site.pump_mixer]:
		var counts: Vector2i = mixer.get_meta("hardware_instance_counts", Vector2i.ZERO)
		# Current tipper GLB: legacy/new helper differential both produce 242/46.
		assert(counts == Vector2i(242, 46), "Both construction mixers need the imported hardware groups")
		assert(MixerHardware.build(mixer) == Vector2i.ZERO, "Build must be idempotent")
		var assembly := mixer.get_node("tipper/Harbor Town tipper") as Node3D
		var groups := assembly.find_children("Static detail instances*", "MultiMeshInstance3D", true, false)
		assert(groups.size() == counts.y)
		var wheel_groups := 0
		var moving_group: MultiMeshInstance3D
		for group: MultiMeshInstance3D in groups:
			var sources: Array = group.get_meta(Instances.SOURCES_META)
			assert(sources.size() == group.multimesh.instance_count)
			for source: MeshInstance3D in sources:
				assert(not source.visible and source.get_parent() == group.get_parent())
				assert(String(source.get_active_material(0).resource_name) in MixerHardware.HARDWARE_FINISHES,
					"Tires, lamps and body finishes must remain separate")
			if String(group.get_parent().name).begins_with("Wheel"):
				wheel_groups += 1
				moving_group = group
		assert(wheel_groups > 0, "Hardware on the rotating wheels must stay under each wheel")
		var before: Transform3D = moving_group.global_transform
		mixer.update_mixer(0.1, 0.0, false, 0.5, 0.0)
		assert(not moving_group.global_transform.is_equal_approx(before),
			"Instanced wheel hardware must follow wheel rotation")
	print("Mixer hardware: both mixers grouped 242 sources into 46 local instances, preserved wheel parents and idempotence")
	game._finish_quit(false)
