extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var actor := Node3D.new()
	root.add_child(actor)
	var model = load("res://vehicles/heavy_recovery.glb").instantiate()
	actor.add_child(model)
	var lenses: Array[Node] = model.find_children("Heavy front indicator lens*","MeshInstance3D",true,false)
	lenses.append_array(model.find_children("Heavy rear indicator lens*","MeshInstance3D",true,false))
	assert(lenses.size()==4)
	var original: Array = []
	for lens in lenses: original.append(lens.get_active_material(0))
	var signals = load("res://scripts/turn_indicators.gd").new()
	signals.fit(actor,model,AABB(Vector3(-2,0,-6),Vector3(4,4,12)))
	assert(signals.left.size()==2 and signals.right.size()==2)
	for i in lenses.size():
		assert(lenses[i].material_override==null,"Preserve authored amber")
		assert(lenses[i].get_active_material(0)==original[i])
		var color: Color = original[i].albedo_color
		assert(color.r>color.g*1.5 and color.g>color.b*3,"Unlit lens should remain amber")
		var lit = lenses[i].get_node("Amber flash")
		assert(lit.to_global(lit.get_aabb().get_center()).distance_to(lenses[i].to_global(lenses[i].get_aabb().get_center()))<.0001,"Flash must remain centered on lens")
	for side in [-1,1]:
		signals.advance(side,.01,false)
		for lit in signals.left: assert(lit.visible==(side<0))
		for lit in signals.right: assert(lit.visible==(side>0))
		signals.advance(side,.4,false)
		for lit in signals.left+signals.right: assert(not lit.visible)
	print("PASS: four authored amber lenses, centered flashes and both turn directions")
	actor.free()
	quit()
