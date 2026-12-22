extends SceneTree
## Local-chain and broken-inheritance contract for ferry private colliders.
const Walk = preload("res://scripts/ferry_walk.gd")
func _initialize() -> void: call_deferred("probe")
func probe() -> void:
	var owner := Node3D.new()
	root.add_child(owner)
	owner.transform = Transform3D(Basis.from_euler(Vector3(.023,.7,-.018)),Vector3(68,-.95,-80))
	var nav := Walk.new()
	nav.owner_ferry = owner
	var middle := Node3D.new()
	owner.add_child(middle)
	middle.transform = Transform3D(Basis.from_euler(Vector3(.2,.3,-.1)).scaled_local(Vector3(1.2,.9,1.1)),Vector3(.34,2.1,-.8))
	var leaf := Node3D.new()
	middle.add_child(leaf)
	leaf.transform = Transform3D(Basis.from_euler(Vector3(.12,-.4,.15)),Vector3(-.84,0,-6.06))
	var expected := middle.transform*leaf.transform
	assert(nav._boat_transform(leaf)==expected,"Nested local multiplication order changed")
	var reference: Transform3D = nav._boat_transform(leaf)
	for frame in 1500:
		var t := frame/60.0
		owner.transform = Transform3D(Basis.from_euler(Vector3(.015*sin(t),.1*cos(t*.7),.009*cos(t*.5))),Vector3(68,-.95+.02*sin(t*.4),-80))
		assert(nav._boat_transform(leaf)==reference,"Carrier waves changed exact local hierarchy")
	leaf.rotation.y += .4
	assert(nav._boat_transform(leaf)!=reference,"Actual gate rotation ignored")
	assert(nav._boat_transform(leaf).is_equal_approx(owner.global_transform.affine_inverse()*leaf.global_transform),"Ordinary chain lost world equivalence")
	leaf.top_level = true
	assert(nav._boat_transform(leaf)==owner.global_transform.affine_inverse()*leaf.global_transform,"Top-level leaf must use world-relative fallback")
	leaf.top_level = false
	middle.top_level = true
	assert(nav._boat_transform(leaf)==owner.global_transform.affine_inverse()*leaf.global_transform,"Top-level ancestor must use world-relative fallback")
	middle.top_level = false
	owner.top_level = true
	assert(nav._boat_transform(leaf)==middle.transform*leaf.transform,"Top-level owner still owns inheriting descendants")
	var separator := Node.new()
	owner.add_child(separator)
	leaf.reparent(separator,false)
	assert(leaf.get_parent_node_3d()==null,"Non-3D separator unexpectedly inherits")
	assert(nav._boat_transform(leaf)==owner.global_transform.affine_inverse()*leaf.global_transform,"Non-3D separator must use world-relative fallback")
	leaf.reparent(root,false)
	assert(nav._boat_transform(leaf)==owner.global_transform.affine_inverse()*leaf.global_transform,"Unrelated node must use world-relative fallback")
	print("FERRY_LOCAL_GEOMETRY_PASS waves=1500 nested_nonuniform_scale=true rotated_gate=true top_level_leaf=true top_level_ancestor=true top_level_owner=true non3d_separator=true unrelated_node=true")
	leaf.queue_free()
	owner.queue_free()
	quit()
