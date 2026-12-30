extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_lift_truck(model)
	for label in ['Carrier fixed cab and running gear','Carrier fixed cockpit trim']:
		var group:=model.get_node(label) as MeshInstance3D
		assert(group.layers==1 and group.mesh.has_meta('native_group_lods'))
		assert(group.get_meta('source_surfaces_replaced')>20)
		var count:=0
		for surface in group.mesh.get_meta('native_group_lods'):count+=surface['lods'].size()
		assert(count>0)
	var lockers := model.get_node("Utility lockers/Locker panels and hardware") as MeshInstance3D
	assert(lockers.get_meta("fixed_source_meshes") == 68 and lockers.mesh.get_surface_count() == 5)
	var cab := model.get_node("Glazed cab") as Node3D
	var paint_tint := Color("#a2a3a9") if RenderingServer.get_current_rendering_method() == "gl_compatibility" else builder.WHITE
	for panel in ["Lower door panel -1", "Lower door panel 1", "Roof cap", "Lower rear cab closure"]:
		var finish := cab.get_node(panel).get_active_material(0) as StandardMaterial3D
		assert(finish.albedo_color.is_equal_approx(paint_tint), panel)
		assert(cab.get_node(panel).layers == 0)
	var enamel := cab.get_node("Roof cap").get_active_material(0) as StandardMaterial3D
	assert(enamel.normal_enabled and enamel.normal_texture and enamel.roughness_texture)
	assert(enamel.vertex_color_use_as_albedo and not enamel.uv2_triplanar)
	var fixed := model.get_node("Carrier fixed cab and running gear") as MeshInstance3D
	var painted := 0
	for slot in fixed.mesh.get_surface_count():
		if fixed.get_active_material(slot) != enamel: continue
		painted += 1
		var data := fixed.mesh.surface_get_arrays(slot)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var tint: PackedColorArray = data[Mesh.ARRAY_COLOR]
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		assert(uv.size() == points.size() and data[Mesh.ARRAY_TANGENT].size() == points.size()*4)
		assert(tint.size() == points.size())
		for i in range(0,indices.size(),3):
			var a := indices[i]
			var b := indices[i+1]
			var c := indices[i+2]
			var area := (points[b]-points[a]).cross(points[c]-points[a]).length()
			assert(absf((uv[b]-uv[a]).cross(uv[c]-uv[a])) >= 14.0*area)
	assert(painted == 1)
	for side in [-1,1]:
		var pull := cab.get_node("Exterior door handle %s" % side) as MeshInstance3D
		var plate := cab.get_node("Exterior handle recess %s" % side) as MeshInstance3D
		var bounds := plate.transform * plate.get_aabb()
		var ends := {}
		var gap := INF
		for point: Vector3 in pull.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var offset := point.z - bounds.get_center().z
			if absf(offset) < .065:
				gap = minf(gap,absf(point.x) - absf(bounds.get_center().x) - bounds.size.x*.5)
			elif bounds.has_point(point):
				ends[signf(offset)] = true
		assert(pull.layers == 0 and ends.size() == 2 and gap >= .026 and gap < .04)
	var seams := cab.get_node("Cab door seams") as MeshInstance3D
	assert(seams.layers == 0, "Door seams must join the fixed cab batch")
	var faces := seams.mesh.get_faces()
	assert(faces.size() == 32 * 3)
	for i in range(0, faces.size(), 3):
		var a := faces[i]
		var normal := (faces[i + 2] - a).cross(faces[i + 1] - a)
		assert(normal.x * a.x > 0, "Door seams must face out on both sides")
		assert(absf(a.x) > 1.16 and absf(a.x) < 1.18)
		assert(a.y >= builder._lift_wheel_opening_bottom(a.z) - .001)
	for slot in [2, 3]:
		var bar := cab.get_node("Grille slat %d" % slot) as MeshInstance3D
		var bounds := bar.transform * bar.get_aabb()
		assert(bar.layers == 0 and bounds.size.x > 1.47 and bounds.size.y > .075)
		assert(bounds.end.y < .54, "Swept grille must clear the windscreen cowl")
	var visor := cab.get_node("Sun visor") as MeshInstance3D
	assert(visor.layers == 0 and cab.get_node("Formed lamp carrier").layers == 0)
	assert(model.find_children("Amber warning beacon*", "Node3D", false, false).size() == 2)
	for beacon: Node3D in model.find_children("Amber warning beacon*", "Node3D", false, false):
		for step in 16:
			var rim := Vector2.from_angle(step * TAU / 16) * .107
			var contact := builder._carrier_roof_height(model, beacon.position.x + rim.x, beacon.position.z + rim.y)
			assert(absf(contact - beacon.position.y) < .001, "Entire beacon foot must sit flush")
	assert(builder._carrier_roof_height(model, 0, -3.22) > builder._carrier_roof_height(model, .83, -3.22) + .02)
	var paint := model.get_node("Lift turret/Lift boom/Outer boom").material_override as StandardMaterial3D
	var pipes := model.get_node("Lift turret/Lift boom/Boom plumbing") as MeshInstance3D
	assert(pipes.get_meta("fixed_source_meshes") == 22 and pipes.mesh.get_surface_count() == 3)
	assert(pipes.layers == 1 and pipes.mesh.has_meta("native_group_lods"))
	var rails := model.get_node("Lift turret/Lift boom/Lift extension/Work basket/Basket rails and treads") as MeshInstance3D
	assert(rails.get_meta("fixed_source_meshes") == 21 and rails.mesh.get_surface_count() == 2)
	assert(rails.layers == 1 and rails.transform == Transform3D.IDENTITY)
	assert(pipes.get_aabb().end.z < 3.41, "Feed lines must clear the extension collar")
	assert(pipes.get_aabb().size.x > .56, "Both return elbows must project outside the boom")
	assert(paint.detail_enabled and paint.detail_normal and paint.roughness_texture)
	assert(model.find_children("Basket diagonal brace*", "MeshInstance3D", true, false).size() == 2)
	var protected_meshes:=0
	for part:MeshInstance3D in model.find_children('*','MeshInstance3D',true,false):
		var moving:=false;var cursor:Node=part
		while cursor!=model:
			var label:=String(cursor.name)
			if cursor.has_meta('moving_instrument') or label=='Work truck steering wheel' or label=='Lift turret' or label.begins_with('Front steering knuckle') or label.begins_with('Wheel axle') or label.begins_with('Outrigger'):moving=true
			cursor=cursor.get_parent()
		var label:=String(part.name)
		var optical:=label.begins_with('Mirror glass') or label.begins_with('Headlamp projector') or label.begins_with('Front amber indicator') or label.begins_with('Clear headlamp cover')
		if moving or optical:
			assert(part.layers==1,'A moving or illuminated part was absorbed into a fixed assembly')
			protected_meshes+=1
	assert(protected_meshes>80)
	print('PASS bucket fixed LODs and ',protected_meshes,' separate moving/optical meshes')
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
	fixture.free();quit()
