extends SceneTree
const Instances = preload("res://scripts/static_mesh_instances.gd")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var assembly := Node3D.new()
	root.add_child(assembly)
	assembly.position = Vector3(12, 2, -9)
	assembly.rotation.y = .6
	var mesh := BoxMesh.new()
	var finish := StandardMaterial3D.new()
	preload("res://art/surfaces/model_finish.gd").apply(finish, "brushed")
	var parents: Array[Node3D] = []
	for bank in 2:
		var parent := Node3D.new()
		assembly.add_child(parent)
		parent.position = Vector3(bank * 4, .3, -bank)
		parent.rotation.y = bank * .4
		parents.append(parent)
		for i in 2:
			var part := MeshInstance3D.new()
			part.mesh = mesh
			part.material_override = finish
			parent.add_child(part)
			part.position = Vector3(i * 2, i * .3, .5 * i)
			part.rotation.y = i * .2
			part.scale = Vector3.ONE * (1.0 + .2 * i)
	var private_finish := finish.duplicate() as StandardMaterial3D
	var private_part := MeshInstance3D.new()
	private_part.mesh = mesh
	private_part.material_override = private_finish
	parents[0].add_child(private_part)
	var excluded: Array[MeshInstance3D] = [private_part]
	for transparent in [false, true]:
		var special := finish.duplicate() as StandardMaterial3D
		if transparent:
			special.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		else:
			special.emission_enabled = true
		for i in 2:
			var part := MeshInstance3D.new()
			part.mesh = mesh
			part.material_override = special
			parents[0].add_child(part)
			excluded.append(part)
	var body := StaticBody3D.new()
	parents[0].add_child(body)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	body.add_child(shape)
	var body_pose := body.global_transform
	assert(Instances.build(assembly) == Vector2i(4, 2))
	assert(body.is_inside_tree() and body.global_transform == body_pose and not shape.disabled,
		"Instancing must retain the independent collision body")
	assert(Instances.build(assembly) == Vector2i.ZERO, "Registration is idempotent")
	var groups := assembly.find_children("*", "MultiMeshInstance3D", true, false)
	assert(groups.size() == 2, "Groups must stay within the original parent")
	for group: MultiMeshInstance3D in groups:
		assert(parents.has(group.get_parent()))
		assert(group.multimesh.mesh == mesh and group.material_override == finish)
		assert(is_equal_approx(group.lod_bias, 1.2))
		var sources: Array = group.get_meta(Instances.SOURCES_META)
		assert(sources.size() == 2)
		for i in sources.size():
			var source: MeshInstance3D = sources[i]
			assert(not source.visible)
			assert(source.get_parent() == group.get_parent())
			assert(group.multimesh.custom_aabb.grow(.00001).encloses(source.transform * source.get_aabb()))
			if DisplayServer.get_name() != "headless":
				assert(group.multimesh.get_instance_transform(i).is_equal_approx(source.transform))
		var parent: Node3D = group.get_parent()
		parent.position += Vector3(1, .2, -.3)
		parent.rotation.y += .4
		assert(group.global_transform.is_equal_approx(parent.global_transform), "Parent motion must carry the instances")
		parent.hide()
		assert(not group.is_visible_in_tree())
		parent.show()
		assert(group.is_visible_in_tree())
	assert(excluded.all(func(part: MeshInstance3D) -> bool: return part.visible))
	private_finish.albedo_color = Color.MAGENTA
	assert(finish.albedo_color != Color.MAGENTA, "Private finishes retain independent ownership")
	finish.albedo_color = Color.YELLOW
	for group: MultiMeshInstance3D in groups:
		assert(group.material_override.albedo_color == Color.YELLOW)
	print("Static mesh instances: native resources, parent motion/visibility, bounds, scale bias, private material ownership, excluded lamps/glass and idempotence passed")
	assembly.queue_free()
	quit()
