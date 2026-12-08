extends "res://tools/tram_length_audit.gd"
## Pass a TramFullLength GLB after -- to check walking support through both joints.

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Expected a TramFullLength GLB path.")
		quit(1)
		return
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(args[0],state) != OK:
		quit(1)
		return
	var model := doc.generate_scene(state)
	var middle := model.find_child("Centre body",true,false) as MeshInstance3D
	var plates := model.find_children("Gangway bridge plate*","MeshInstance3D",true,false)
	if middle == null or plates.size() != 2:
		model.free()
		push_error("Missing car body or bridge plate.")
		quit(1)
		return
	var failed := false
	for part: MeshInstance3D in plates:
		var side := signf(part.position.z)
		var end_name := "Trailing cab body" if side > 0 else "Leading cab body"
		var outer := model.find_child(end_name,true,false) as MeshInstance3D
		if outer == null:
			model.free()
			push_error("Missing end car body: "+end_name)
			quit(1)
			return
		var hinge := Vector3(0,0,part.position.z)
		for angle in range(-45,46):
			var rotation := Basis(Vector3.UP,deg_to_rad(angle))
			var half_rotation := Basis.IDENTITY.slerp(rotation,.5)
			var floor_triangles := PackedVector3Array()
			append_floor(floor_triangles,middle.mesh,Transform3D.IDENTITY)
			append_floor(floor_triangles,outer.mesh,Transform3D(rotation,hinge+rotation*(outer.position-hinge)))
			append_floor(floor_triangles,part.mesh,Transform3D(preload("res://scripts/full_tram_model.gd").bridge_plate_basis(Basis.IDENTITY,rotation),part.position))
			var unsupported := 0
			for lateral: float in [-.55,-.40,0,.40,.55]:
				for step in range(-39,40):
					var point := hinge+half_rotation*Vector3(lateral,.51,step*.01)
					if not has_floor(point,floor_triangles):
						unsupported += 1
			if unsupported:
				failed = true
				push_error("%s %d°: %d unsupported samples" % [end_name,angle,unsupported])
	model.free()
	if not failed:
		print("Both gangway floors supported all sampled points from -45 to +45 degrees.")
	quit(1 if failed else 0)

func append_floor(triangles: PackedVector3Array, mesh: Mesh, pose: Transform3D) -> void:
	var faces := mesh.get_faces()
	for i in range(0,faces.size(),3):
		var a := pose*faces[i]
		var b := pose*faces[i+1]
		var c := pose*faces[i+2]
		if maxf(a.y,maxf(b.y,c.y)) < .44 or minf(a.y,minf(b.y,c.y)) > .50:
			continue
		triangles.append_array([a,b,c])

func has_floor(point: Vector3, triangles: PackedVector3Array) -> bool:
	for i in range(0,triangles.size(),3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(point,Vector3.DOWN,
			triangles[i],triangles[i+1],triangles[i+2])
		if hit != null and hit.y >= .44 and hit.y <= .50:
			return true
	return false
