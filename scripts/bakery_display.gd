extends RefCounted

# Keep opposing windows independently culled. All eight bakeries use the same GLB.
var shelves: Dictionary[StringName, ArrayMesh] = {}
var crust := ShaderMaterial.new()
var backing := ShaderMaterial.new()
var siding := ShaderMaterial.new()
var glazing := ShaderMaterial.new()
var window_trim: ArrayMesh

func _init() -> void:
	glazing.shader = preload("res://environment/clinic_windows.gdshader")
	siding.shader = preload("res://environment/fire_station_siding.gdshader")
	siding.set_shader_parameter("ochre_red", Color("#a43b2c"))
	crust.shader = preload("res://environment/bakery_display.gdshader")
	backing.shader = preload("res://environment/bakery_backing.gdshader")

func set_night(night: float) -> void:
	glazing.set_shader_parameter("night", night)
	crust.set_shader_parameter("night",night)
	backing.set_shader_parameter("night",night)

func install(home: Node3D) -> void:
	_install_upper_windows(home)
	# Carry the same board seams through the gables and around the rear wall.
	for title in ["Timber house shell", "Bakery timber gables"]:
		var wall := home.find_child(title, true, false) as MeshInstance3D
		wall.material_override = siding
	for strip in home.find_children("*cladding course*", "MeshInstance3D", true, false):
		strip.free()
	var loaves := home.find_children("Bread in the window*", "MeshInstance3D", true, false)
	for panel: MeshInstance3D in home.find_children("Shop window recess*", "MeshInstance3D", true, false):
		panel.material_override = backing
		if not shelves.has(panel.name):
			shelves[panel.name] = _shelf_mesh(panel,loaves)
		var display := MeshInstance3D.new()
		display.name = "Bread display"
		display.mesh = shelves[panel.name]
		panel.add_child(display)
	for loaf in loaves:
		loaf.free()

func _shelf_mesh(panel: MeshInstance3D, loaves: Array[Node]) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var first := 0
	for loaf: MeshInstance3D in loaves:
		if signf(loaf.position.x) != signf(panel.position.x):
			continue
		var arrays := loaf.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var radius := loaf.get_aabb().size * .5
		var finish := Vector2(float(radius.x < .14),.78 + (radius.y - .0585) * 15.0)
		for i in vertices.size():
			# Preserve the coordinates on each individual loaf for the cuts.
			var p := vertices[i] / radius
			surface.set_uv(Vector2(p.x,p.y))
			surface.set_uv2(finish)
			surface.set_normal(normals[i])
			surface.add_vertex(vertices[i] + loaf.position - panel.position)
		for index in arrays[Mesh.ARRAY_INDEX]:
			surface.add_index(first + index)
		first += vertices.size()
	surface.set_material(crust)
	return surface.commit()

func _install_upper_windows(home: Node3D) -> void:
	var frames := home.find_children("Upper window*", "MeshInstance3D", true, false)
	var parent := frames[0].get_parent() as Node3D
	if window_trim == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for frame: MeshInstance3D in frames:
			surface.append_from(frame.mesh, 0, frame.transform)
		surface.set_material(home.find_child("Upper window surround", true, false).get_active_material(0))
		window_trim = surface.commit()
	for frame in frames:
		frame.free()
	var rear := Node3D.new()
	rear.name = "Rear bakery windows"
	rear.rotation.y = PI
	parent.add_child(rear)
	for wall in [parent, rear]:
		var trim := MeshInstance3D.new()
		trim.name = "Bakery upper trim"
		trim.mesh = window_trim
		wall.add_child(trim)
	for pane: MeshInstance3D in parent.find_children("Insulated glazing*", "MeshInstance3D", false, false):
		if pane.name.begins_with("Insulated glazing display"):
			continue
		pane.material_override = glazing
		var copy := MeshInstance3D.new()
		copy.name = "Rear pane"
		copy.mesh = pane.mesh
		copy.transform = pane.transform
		copy.material_override = glazing
		rear.add_child(copy)
