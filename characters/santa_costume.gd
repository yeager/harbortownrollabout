extends RefCounted

static func dress(person: Node3D, wool: Material, fur: Material, leather: Material, brass: Material) -> void:
	var face := person.get_node("Face") as Node3D
	person.get_node("Hair").hide()
	var jacket := person.get_node("Jacket") as Node3D
	oval(jacket, Vector3.ZERO, Vector3(.53,.70,.39), wool)
	oval(jacket, Vector3(0,-.21,0), Vector3(.51,.095,.38), leather)
	oval(jacket, Vector3(0,-.29,0), Vector3(.45,.095,.34), fur)
	oval(jacket, Vector3(0,.30,-.017), Vector3(.276,.11,.235), fur)
	box_detail(jacket, Vector3(0,.018,-.199), Vector3(.038,.394,.033), fur)
	for side in [-1, 1]:
		box_detail(jacket, Vector3(side*.044,-.210,-.200),Vector3(.013,.073,.022),brass)
		box_detail(jacket, Vector3(0,-.210+side*.031,-.200),Vector3(.096,.012,.022),brass)
	box_detail(jacket, Vector3(.013,-.210,-.213),Vector3(.064,.009,.010),brass)
	for arm: Node3D in person.get_meta("arms"):
		var cuff := MeshInstance3D.new()
		var band := CylinderMesh.new()
		band.top_radius = .063
		band.bottom_radius = .059
		band.height = .073
		band.radial_segments = 24
		cuff.mesh = band
		cuff.material_override = fur
		cuff.position = Vector3(0,-.617,0)
		arm.add_child(cuff)

	oval(face, Vector3(0,.105,0), Vector3(.267,.095,.26), fur)
	shaped_volume(face, "Folded cap", [
		Vector3(0,.119,0), Vector3(0,.157,.005), Vector3(.023,.203,.013),
		Vector3(.079,.229,.015), Vector3(.141,.205,.013),
		Vector3(.173,.163,.008), Vector3(.178,.137,.007),
	], [
		Vector2(.119,.116), Vector2(.115,.111), Vector2(.097,.088),
		Vector2(.070,.063), Vector2(.047,.047), Vector2(.029,.031), Vector2(.009,.010),
	], wool, true)
	oval(face, Vector3(.179,.128,.007), Vector3.ONE*.083, fur)

	shaped_volume(face, "Beard", [
		Vector3(0,-.173,-.091), Vector3(0,-.151,-.099), Vector3(0,-.114,-.106),
		Vector3(0,-.080,-.108), Vector3(0,-.054,-.105), Vector3(0,-.034,-.096),
	], [
		Vector2(.009,.008), Vector2(.041,.032), Vector2(.077,.045),
		Vector2(.096,.044), Vector2(.087,.033), Vector2(.049,.024),
	], fur)
	for side in [-1,1]:
		oval(face, Vector3(side*.082,-.055,-.085), Vector3(.046,.103,.057), fur).rotation.z = side*-.31
		oval(face, Vector3(side*.050,-.105,-.137), Vector3(.041,.090,.025), fur).rotation.z = side*-.38
		oval(face, Vector3(side*.040,-.044,-.139), Vector3(.088,.032,.031), fur).rotation.z = side*.26

static func oval(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = SphereMesh.new()
	part.material_override = material
	part.position = at
	part.scale = size
	parent.add_child(part)
	return part

static func box_detail(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> void:
	var bar := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	bar.mesh = shape
	bar.material_override = material
	bar.position = at
	parent.add_child(bar)

static func shaped_volume(parent: Node3D, label: String, centers: Array[Vector3],
		radii: Array[Vector2], material: Material, follow_curve := false) -> void:
	const SEGMENTS := 24
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in centers.size():
		var across := Vector3.RIGHT
		if follow_curve:
			var tangent := centers[maxi(0, row-1)].direction_to(centers[mini(row+1, centers.size()-1)])
			across = tangent.cross(Vector3.BACK).normalized()
		for column in SEGMENTS:
			var angle := TAU * float(column) / SEGMENTS
			surface.add_vertex(centers[row] + across*cos(angle)*radii[row].x + Vector3.BACK*sin(angle)*radii[row].y)
	for row in centers.size()-1:
		for column in SEGMENTS:
			var first := row * SEGMENTS + column
			var second := row * SEGMENTS + (column+1)%SEGMENTS
			for index in [first, second, first+SEGMENTS, second, second+SEGMENTS, first+SEGMENTS]:
				surface.add_index(index)
	surface.generate_normals()
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = surface.commit()
	part.material_override = material
	parent.add_child(part)
