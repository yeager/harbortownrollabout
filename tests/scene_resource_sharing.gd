extends SceneTree
class Fixture extends Node3D:
	func _traffic_in_view(_planes, _center, _radius) -> bool: return true

func _initialize() -> void: run.call_deferred()
func run() -> void:
	var game := Fixture.new()
	root.add_child(game)
	var camera := Camera3D.new()
	game.add_child(camera)
	var mesh := BoxMesh.new()
	var finish := StandardMaterial3D.new()
	var red := finish.duplicate() as StandardMaterial3D
	red.albedo_color = Color.RED
	var textured: Array[Material] = []
	for i in 2:
		var image := Image.create(2,2,false,Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		var material := finish.duplicate() as StandardMaterial3D
		material.albedo_texture = ImageTexture.create_from_image(image)
		textured.append(material)
	var originals := {}
	for material in [finish,finish,finish.duplicate(),red,finish,textured[0],textured[1]]:
		var part := MeshInstance3D.new()
		part.mesh = BoxMesh.new() if originals.size() == 4 else mesh
		part.material_override = material
		game.add_child(part)
		originals[part] = [part.mesh, part.material_override, part.transform, part.visible, part.layers]
	var transparent := MeshInstance3D.new()
	transparent.mesh = mesh
	var glass := finish.duplicate() as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	transparent.material_override = glass
	game.add_child(transparent)
	for i in 3:
		var group := MultiMeshInstance3D.new()
		group.name = "Batch" + str(i)
		if i < 2:
			group.multimesh = MultiMesh.new()
			group.multimesh.mesh = mesh
			group.multimesh.instance_count = 4
			if i == 1:
				group.multimesh.visible_instance_count = 2
				group.hide()
		game.add_child(group)
	var report := preload("res://tools/diagnostics/scene_resource_sharing.gd").inspect(game,camera)
	assert(report.multimesh_ledger.size() == 3)
	assert(report.multimesh_ledger[0].active_instance_count == 4 and report.multimesh_ledger[0].mesh_surfaces == 1)
	assert(report.multimesh_ledger[1].active_instance_count == 2 and not report.multimesh_ledger[1].visible_in_tree)
	assert(report.multimesh_ledger[2].instance_count == 0 and report.multimesh_ledger[2].mesh_surfaces == 0)
	assert(report.summary.surfaces == 7 and report.summary.excluded_surfaces == 1)
	assert(report.source_ledger.mesh_nodes == 8 and report.source_ledger.raw_surfaces == 8)
	assert(report.source_ledger.considered == 7 and report.source_ledger.non_base_or_alpha_or_next_pass == 1)
	assert(report.summary.material_identities == 5 and report.summary.property_equivalent_materials == 4)
	assert(report.summary.native_maximum_reduction == 1 and report.summary.equivalent_maximum_reduction == 2)
	assert(report.summary.frustum_native_maximum_reduction == 1 and report.summary.frustum_equivalent_maximum_reduction == 2)
	for part in originals:
		assert([part.mesh,part.material_override,part.transform,part.visible,part.layers] == originals[part])
	game.free()
	print("PASS: identity/equivalence, source ledger, separate MultiMesh census, alpha exclusion and read-only state")
	quit()
