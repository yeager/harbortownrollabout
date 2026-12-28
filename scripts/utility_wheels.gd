extends RefCounted

# One continuous centre rib with alternating shoulders, shared by all five tyres.
static func _tread() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lug := BoxMesh.new()
	lug.size = Vector3(.105, .042, .046)
	for i in 48:
		var angle := TAU * i / 48.0
		var side := 1 if i % 2 else -1
		var turn := Basis(Vector3.RIGHT, angle)
		var center := turn * Vector3(side * .044, .361, 0)
		st.append_from(lug, 0, Transform3D(turn, center))
	return st.commit()


# Radial distance and outward offset from the pivot. The dish clears the tyre
# face at 97.5 mm and meets the backs of the existing five studs at 117 mm.
static func _rim(side: int) -> ArrayMesh:
	var profile := PackedVector2Array([
		Vector2(0, .116), Vector2(.122, .118), Vector2(.139, .114),
		Vector2(.159, .101), Vector2(.177, .100), Vector2(.188, .105),
		Vector2(.199, .118), Vector2(.207, .12), Vector2(.212, .115),
		Vector2(.215, .09)
	])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fan := [0, 3, 2] if side > 0 else [0, 2, 3]
	var strip := [0, 3, 2, 0, 1, 3] if side > 0 else [0, 2, 3, 0, 3, 1]
	# Baked occlusion in the rolled channel keeps the dish legible in shade.
	var occlusion := PackedFloat32Array([1., 1., .86, .48, .46, .71, .98, 1., .83, .55])
	for i in 40:
		var a := Vector3(0, cos(TAU * i / 40.), sin(TAU * i / 40.))
		var b := Vector3(0, cos(TAU * (i + 1) / 40.), sin(TAU * (i + 1) / 40.))
		for j in range(1, profile.size()):
			var p := profile[j - 1]
			var q := profile[j]
			for corner in (fan if j == 1 else strip):
				var shade := occlusion[j - 1 if corner < 2 else j]
				st.set_color(Color(shade, shade, shade))
				var r := p if corner < 2 else q
				var radial := a if corner % 2 == 0 else b
				st.set_normal((Vector3.RIGHT * side * (q.x - p.x) + radial * (p.y - q.y)).normalized())
				st.add_vertex(Vector3.RIGHT * side * r.y + radial * r.x)
	st.index()
	return st.commit()


static func _replace_blocks(blocks: Array[Node], mesh: Mesh, pose: Transform3D) -> void:
	var tread := blocks.pop_back() as MeshInstance3D
	var rubber := tread.get_active_material(0)
	tread.mesh = mesh
	tread.transform = pose
	tread.material_override = rubber
	for block in blocks:
		block.free()


static func fit(model: Node3D) -> void:
	var tread := _tread()
	var rims := {-1: _rim(-1), 1: _rim(1)}
	var paint := StandardMaterial3D.new()
	paint.resource_name = "Body enamel"
	paint.albedo_color = Color("64634c")
	paint.roughness = .62
	paint.metallic = .09
	var steel := paint.duplicate() as StandardMaterial3D
	steel.vertex_color_use_as_albedo = true
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if part.get_active_material(0).resource_name == "Body enamel":
			part.material_override = paint
	for rim: MeshInstance3D in model.find_children("Wheel rim*", "MeshInstance3D", true, false):
		var pivot := rim.get_parent() as Node3D
		rim.mesh = rims[1 if pivot.position.x > 0 else -1]
		rim.material_override = steel
		rim.transform = Transform3D.IDENTITY
		_replace_blocks(pivot.find_children("Block tread lug*", "MeshInstance3D", false, false), tread, Transform3D.IDENTITY)
	var mount := Basis(Vector3.UP, PI / 2).scaled(Vector3(.94, .94, .76))
	_replace_blocks(model.find_children("Spare tire tread*", "MeshInstance3D", true, false),
		tread, Transform3D(mount, Vector3(.341, 1.03, -1.656)))
