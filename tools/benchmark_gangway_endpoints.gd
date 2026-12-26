extends SceneTree
const Candidate := preload("res://scripts/tram.gd")
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var baseline_path := OS.get_environment("TRAM_BASELINE_SCRIPT")
	if baseline_path.is_empty():
		printerr("Set TRAM_BASELINE_SCRIPT to the extracted baseline script.")
		quit(1)
		return
	var baseline_script = load(baseline_path)
	if baseline_script == null:
		quit(1)
		return
	var a = baseline_script.new()
	var b = Candidate.new()
	var am := ArrayMesh.new()
	var bm := ArrayMesh.new()
	# Warm both paths and compare complete packed surfaces before timing.
	for i in 32:
		var angle := sin(i * .51) * .23
		var lead := Transform3D(Basis(Vector3.UP, angle), Vector3(i*.07,0,0))
		var tail := Transform3D(Basis(Vector3.UP, angle*.8), Vector3(i*.07,0,5))
		a._shape_gangway(am, lead, tail)
		b._shape_gangway(bm, lead, tail)
		for surface in 2:
			var aa := am.surface_get_arrays(surface)
			var ba := bm.surface_get_arrays(surface)
			for slot in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]:
				if aa[slot] != ba[slot]:
					printerr("Mismatch ", i, " ", surface, " ", slot)
					quit(1)
					return
	for mode in [0,1,1,0]:
		var start := Time.get_ticks_usec()
		for i in 240:
			var angle := sin(i*.51)*.23
			var lead := Transform3D(Basis(Vector3.UP,angle),Vector3(i*.07,0,0))
			var tail := Transform3D(Basis(Vector3.UP,angle*.8),Vector3(i*.07,0,5))
			if mode == 0: a._shape_gangway(am,lead,tail)
			else: b._shape_gangway(bm,lead,tail)
		print("ENDPOINT_BENCH mode=", mode, " us=", Time.get_ticks_usec()-start)
	a.door_chime.free()
	b.door_chime.free()
	a.free()
	b.free()
	quit()
