extends RefCounted

var _cruiser_finishes := {}
var _saddle_welt: ArrayMesh

func fit(model: Node3D) -> void:
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh or part.mesh.get_surface_count() != 1:
			continue
		var source := part.get_active_material(0) as StandardMaterial3D
		if not source or source.resource_name not in ["Saddle leather", "Machined alloy", "Nickel chrome", "Graphite cast", "Tyre"]:
			continue
		if not _cruiser_finishes.has(source):
			var finish := source.duplicate() as StandardMaterial3D
			finish.resource_name = source.resource_name
			finish.cull_mode = BaseMaterial3D.CULL_BACK
			if source.resource_name == "Saddle leather":
				finish.albedo_color = Color("#713e2c")
				finish.roughness = .68
				preload("res://art/surfaces/model_finish.gd").apply(finish, "rubber")
			elif source.resource_name == "Machined alloy":
				finish.roughness = .42
				finish.metallic = .73
			_cruiser_finishes[source] = finish
		part.set_surface_override_material(0, _cruiser_finishes[source])
		if source.resource_name == "Saddle leather":
			if not _saddle_welt:
				_saddle_welt = _build_saddle_welt(part.mesh)
			var welt := MeshInstance3D.new()
			welt.name = "Saddle piping"
			welt.mesh = _saddle_welt
			welt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			welt.visibility_range_end = 12.0
			part.add_child(welt)

func _build_saddle_welt(mesh: Mesh) -> ArrayMesh:
	# The widest points of each loft section follow the leather side seam.
	var stations := {}
	for p: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if not stations.has(p.z) or p.x > stations[p.z].x:
			stations[p.z] = p
	var depths := stations.keys()
	depths.sort()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var path := PackedVector3Array()
	for z in depths:
		var point: Vector3 = stations[z]
		path.append(point)
		path.insert(0, Vector3(-point.x, point.y, point.z))
	# Keep both ends embedded in the nose beneath the tank.
	path[0] += Vector3(.003, 0, -.004)
	path[-1] += Vector3(-.003, 0, -.004)
	for row in path.size():
		var before := path[maxi(row - 1, 0)].direction_to(path[row])
		var after := path[row].direction_to(path[mini(row + 1, path.size() - 1)])
		var tangent := (before + after).normalized()
		var lateral := Vector3.UP.cross(tangent).normalized()
		var vertical := tangent.cross(lateral)
		for i in 8:
			var angle := TAU * i / 8
			var normal := lateral * cos(angle) + vertical * sin(angle)
			surface.set_normal(normal)
			surface.add_vertex(path[row] + .003 * normal)
			if row > 0:
				var a := row * 8 + i
				var b := row * 8 + (i + 1) % 8
				for j in [a-8, a, b-8, b-8, a, b]:
					surface.add_index(j)
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color("#c38b58")
	cord.roughness = .62
	surface.set_material(cord)
	return surface.commit()
