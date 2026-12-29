@tool
extends EditorScenePostImport

const SIZE := 128

func _post_import(scene: Node) -> Object:
	var lenses := scene.find_children("Lower headlight lens*", "MeshInstance3D", true, false)
	var ribs := scene.find_children("Lower headlamp optical flute*", "MeshInstance3D", true, false)
	if lenses.size() != 2 or ribs.size() != 10:
		return scene
	var glass := (lenses.front() as MeshInstance3D).get_active_material(0).duplicate() as StandardMaterial3D
	var tint := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	var transmission := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			# Match the five authored flutes at 0.30 radius intervals.
			var p := (Vector2(x, y) + Vector2(.5, .5)) * (2.0 / SIZE) - Vector2.ONE
			var radius := p.length()
			var offset := p.x - clampf(roundf(p.x / .30), -2, 2) * .30
			var flute := (1.0 - smoothstep(.006, .020, absf(offset))) * (1.0 - smoothstep(.77, .80, radius))
			var rim := smoothstep(.82, .96, radius)
			var base := Color(.89, .94, 1.0).lerp(Color(.53, .69, .79), flute)
			tint.set_pixel(x, y, base * (1.0 - rim * .39))
			var light := lerpf(.44, .23, smoothstep(.18, .90, radius)) * (1.0 - .41 * flute - .55 * rim)
			transmission.set_pixel(x, y, Color(light, light, light))
	tint.generate_mipmaps()
	transmission.generate_mipmaps()
	glass.albedo_texture = ImageTexture.create_from_image(tint)
	glass.emission_texture = ImageTexture.create_from_image(transmission)
	glass.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	glass.texture_repeat = false
	for lens: MeshInstance3D in lenses:
		var bounds := lens.get_aabb()
		var arrays := lens.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv := PackedVector2Array()
		for point in points:
			var local := (point - bounds.position) / bounds.size
			uv.append(Vector2(local.x, local.y))
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var lods := preload("res://scripts/native_mesh_lods.gd").decode(lens.mesh, 0)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
		mesh.surface_set_material(0, glass)
		mesh.shadow_mesh = lens.mesh.shadow_mesh
		lens.mesh = mesh
	for rib in ribs:
		rib.free()
	return scene
