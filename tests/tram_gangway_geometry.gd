extends SceneTree

const TramScript := preload("res://scripts/tram.gd")

func _initialize() -> void:
	run.call_deferred()

func reference(mesh: ImmediateMesh, tram: TramScript, leading: Transform3D, trailing: Transform3D) -> void:
	# Each fold spans matching points on the two moving saloon end frames.
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, tram.bellows_finish)
	var previous := PackedVector3Array()
	# Four pleats with broad crests and recessed valleys, each sampled
	# between the same points on the two saloon frames.
	var pleat_profile := PackedFloat32Array([1.0, .989, .932, .989])
	var ring_count := 4 * pleat_profile.size()
	for ridge in range(ring_count + 1):
		var ring := PackedVector3Array()
		var inset := pleat_profile[ridge % pleat_profile.size()]
		for point in tram.gangway_contour:
			var x := point.x*inset
			var y := 1.5+(point.y-1.5)*inset
			var start := leading * Vector3(x,y,2.19)
			var end := trailing * Vector3(x,y,-2.19)
			ring.append(start.lerp(end,float(ridge)/ring_count))
		if ridge > 0:
			for k in tram.gangway_contour.size():
				var j := (k+1)%tram.gangway_contour.size()
				var normal := (previous[j]-previous[k]).cross(ring[k]-previous[k]).normalized()
				for vertex in [previous[k],ring[k],previous[j],previous[j],ring[k],ring[j]]:
					mesh.surface_set_normal(normal)
					mesh.surface_add_vertex(vertex)
		previous = ring
	mesh.surface_end()
	# Span the whole joint at the sill height. Each end follows its own car,
	# so the floor covers the opening even when the thresholds swing apart.
	var lead_left := leading * Vector3(-.83, .505, 2.19)
	var lead_right := leading * Vector3(.83, .505, 2.19)
	var trail_left := trailing * Vector3(-.83, .505, -2.19)
	var trail_right := trailing * Vector3(.83, .505, -2.19)
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, tram.gangway_floor_finish)
	var up := (leading.basis.y + trailing.basis.y).normalized()
	for vertex in [lead_left, lead_right, trail_left, lead_right, trail_right, trail_left]:
		mesh.surface_set_normal(up)
		mesh.surface_add_vertex(vertex)
	mesh.surface_end()


func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var tram = game.tram
	var original := ImmediateMesh.new()
	var candidate := ArrayMesh.new()
	for i in 12:
		var angle := sin(i*.51)*.23
		var leading := Transform3D(Basis(Vector3.UP,angle),Vector3(i*.07,0,0))
		var trailing := Transform3D(Basis(Vector3.UP,angle*.8),Vector3(i*.07,0,5))
		reference(original,tram,leading,trailing)
		tram._shape_gangway(candidate,leading,trailing)
		for surface in 2:
			var a := original.surface_get_arrays(surface)
			var b := candidate.surface_get_arrays(surface)
			var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var an: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var bv: PackedVector3Array = b[Mesh.ARRAY_VERTEX]
			var bn: PackedVector3Array = b[Mesh.ARRAY_NORMAL]
			var indices: PackedInt32Array = b[Mesh.ARRAY_INDEX] if b[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			for k in av.size():
				var j := indices[k] if not indices.is_empty() else k
				if av[k].distance_to(bv[j]) > .00001 or an[k].distance_to(bn[j]) > .0001:
					printerr("Gangway mismatch ",i," surface ",surface," vertex ",k)
					quit(1)
					return
			assert(original.surface_get_material(surface) == candidate.surface_get_material(surface))
	print("Gangway geometry and materials match across 12 poses")
	game.queue_free()
	await process_frame
	quit()
