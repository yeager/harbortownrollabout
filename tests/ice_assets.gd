extends SceneTree
## Asset contract for the outdoor rink and the electric resurfacer.
const RINK := preload("res://environment/hockey_rink.glb")
const MACHINE := preload("res://vehicles/ice_resurfacer.glb")

func _initialize() -> void:
	check_assets.call_deferred()

func point(model: Node3D, label: String) -> Vector3:
	var child := model.find_child(label, true, false) as Node3D
	assert(child != null, label)
	return model.to_local(child.global_position)

func check_assets() -> void:
	var rink := RINK.instantiate() as Node3D
	var machine := MACHINE.instantiate() as Node3D
	root.add_child(rink)
	root.add_child(machine)
	var ice := rink.find_child("Rink ice", true, false) as MeshInstance3D
	assert(ice != null and ice.transform.is_equal_approx(Transform3D.IDENTITY))
	var slab := ice.get_aabb()
	assert(absf(slab.end.y)<.0001 and absf(slab.size.x-60)<.001 and absf(slab.size.z-30)<.001)
	assert(ice.mesh.get_surface_count()==1)
	for side in ["East","West"]:
		assert(absf(absf(point(rink,side+" goal").x)-26.0)<.0001)
		assert(point(rink,side+" goal storage").x>32.0)
	var gate_a := rink.find_child("Service gate A",true,false) as Node3D
	var gate_b := rink.find_child("Service gate B",true,false) as Node3D
	gate_a.rotation.y=PI*.5
	gate_b.rotation.y=-PI*.5
	var a := gate_a.get_child(0) as MeshInstance3D
	var b := gate_b.get_child(0) as MeshInstance3D
	var near_edge := (a.global_transform*a.get_aabb()).end.z
	var far_edge := (b.global_transform*b.get_aabb()).position.z
	assert(near_edge<=1.93 and far_edge>=6.07)
	var home := point(rink,"Resurfacer home")
	assert(home.is_equal_approx(Vector3(36,0,4)))
	for axle in ["Front","Rear"]:
		for side in ["left","right"]:
			var wheel := machine.find_child(axle+" "+side+" wheel",true,false) as Node3D
			var tyre := wheel.get_child(0) as MeshInstance3D
			assert(absf((tyre.global_transform*tyre.get_aabb()).position.y)<.0001)
			assert(absf(wheel.global_position.y-.32)<.0001)
			assert(absf(absf(wheel.global_position.z)-.98)<.0001)
	var center := point(machine,"Water centre")
	var wet_left := point(machine,"Edge left")
	var wet_right := point(machine,"Edge right")
	assert(absf(point(machine,"Water left").distance_to(point(machine,"Water right"))-1.956)<.0001)
	assert(center.is_equal_approx(Vector3(0,.004,2.958)))
	assert(absf(wet_left.distance_to(wet_right)-2.22)<.0001)
	var decking := point(machine,"Operator deck")
	var seat := point(machine,"Operator seat")
	assert(absf(seat.y-decking.y-.447)<.0001)
	assert(point(machine,"Boarding point").x< -1.35)
	for joint in ["Lever grip","Left grip","Right grip","Board brush","Snow bin hinge"]:
		assert(point(machine,joint).is_finite())
	var lift := machine.find_child("Conditioner lift",true,false) as Node3D
	lift.rotation.x=-.16
	assert(point(machine,"Water centre").y>.175)
	# Test the corner's radial reach using the measured felt offset. The
	# ice is a 32-segment quadrant, the mission mask uses a circular edge.
	var radius := 7.03
	var reach := Vector2(radius+wet_right.x,wet_right.z-.514).length()
	var outermost := 0.0
	for x in 34:
		for z in 34:
			var r := Vector2((x+.5)*.25,(z+.5)*.25).length()
			if r<=8.5: outermost=maxf(outermost,r)
	assert(reach>outermost and outermost<8.5*cos(PI/128.0))
	# Inspect the actual imported board chords. Import compression can
	# otherwise shift an inside face farther than the clearance available.
	var boards := rink.find_child("Dasher boards", true, false) as MeshInstance3D
	var data := boards.mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var minimum := INF
	var samples := 0
	for triangle in range(0, indices.size(), 3):
		for edge in 3:
			var a3 := boards.to_global(positions[indices[triangle + edge]])
			var b3 := boards.to_global(positions[indices[triangle + (edge+1)%3]])
			if maxf(a3.y, b3.y) > .27 or minf(a3.y, b3.y) < 0.0:
				continue
			var first := Vector2(absf(a3.x)-21.5, absf(a3.z)-6.5)
			var last := Vector2(absf(b3.x)-21.5, absf(b3.z)-6.5)
			if minf(minf(first.x, first.y), minf(last.x, last.y)) < -.001:
				continue
			if maxf(first.length(), last.length()) > 8.555 or first.distance_to(last) < .10:
				continue
			samples += 1
			minimum = minf(minimum, Geometry2D.get_closest_point_to_segment(Vector2.ZERO, first, last).length())
	assert(samples >= 256 and minimum >= 8.54935)
	var equipment := preload("res://environment/hockey_rink.gd").new()
	equipment.lift = lift
	equipment.water = machine.find_child("Water centre", true, false)
	equipment.cross_shaft_z = lift.position.z
	var head := lift.get_child(0) as MeshInstance3D
	var actual := 0.0
	for sample in 33:
		equipment._set_lift(-.005 * sample)
		for vertex: Vector3 in head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p := head.to_global(vertex)
			actual = maxf(actual, Vector2(radius+absf(p.x), p.z-.514).length())
	equipment.free()
	assert(actual < minimum and absf(actual-reach) < .00004)
	print("Imported board minimum ", minimum, " maximum tool reach ", actual)
	print("ICE_ASSETS_OK gate=",far_edge-near_edge," edge radius=",reach," outer cell=",outermost)
	quit()
