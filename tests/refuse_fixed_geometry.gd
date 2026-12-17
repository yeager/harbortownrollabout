extends SceneTree
const Fixed=preload("res://scripts/refuse_fixed_geometry.gd")
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var game=preload("res://main.tscn").instantiate();root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	var model=preload("res://vehicles/refuse_truck.glb").instantiate();root.add_child(model)
	game._fit_refuse_plate_lamps(model);game._fit_refuse_livery(model)
	var wheels:Array[Node3D]=game._rig_wheels(model);assert(wheels.size()==6)
	var originals:Array=[];var protected:=0
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):originals.append([part,part.transform,part.get_parent(),part.mesh,part.get_active_material(0),part.layers])
	var result:=Fixed.fit(model);print("REFUSE_FIXED selection ",result);assert(result.x-result.y>120)
	assert(Fixed.fit(model)==Vector2i.ZERO)
	for entry in originals:
		var part:MeshInstance3D=entry[0]
		assert([part.transform,part.get_parent(),part.mesh,part.get_active_material(0)]==entry.slice(1,5))
		if not Fixed.selected(part,model):assert(part.layers==entry[5]);protected+=1
		if part.layers==0:assert(Fixed.selected(part,model))
	var combined:=model.get_node("Batched park geometry") as MeshInstance3D
	var levels:=0
	for surface in combined.mesh.get_surface_count():levels+=Fixed.Batcher._native_lods(combined.mesh,surface).size()
	assert(levels>0)
	var comb:=model.find_child("LoadingCombPivot",true,false) as Node3D
	for degree in range(0,151,5):
		comb.rotation.x=deg_to_rad(degree)
		for part:MeshInstance3D in comb.find_children("*","MeshInstance3D",true,false):assert(part.layers==1)
	for wheel in wheels:
		var one:Array[Node3D]=[wheel];var original_angle:=wheel.rotation.x;var radius:float=wheel.get_meta("radius")
		game._roll_wheels(one,1.25,Vector3.FORWARD);assert(absf(angle_difference(original_angle-1.25/radius,wheel.rotation.x))<.0001)
		game._roll_wheels(one,-1.25,Vector3.FORWARD);assert(absf(angle_difference(original_angle,wheel.rotation.x))<.0001)
	print("PASS refuse immutable groups: ",result,"; protected=",protected,"; retained combined LOD levels=",levels,"; source parents/transforms/meshes/materials, comb and 6 wheels intact")
	model.free();game._finish_quit(false)
