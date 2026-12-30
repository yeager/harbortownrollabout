extends SceneTree
## Cold construction and cache hits must retain the same inspection datums,
## metadata, rendering surfaces and retained fixed-part hierarchy.
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Batcher=preload('res://scripts/fixed_vehicle_assembly.gd')

func _initialize() -> void:verify.call_deferred()

func check_vent_hoods(deck: MeshInstance3D) -> void:
	var rows := {-1: {}, 1: {}}
	for i in deck.mesh.get_surface_count():
		var arrays := deck.mesh.surface_get_arrays(i)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for j in points.size():
			var p := points[j]
			if absf(absf(p.x) - .972) > .001 or absf(p.z + .485) > .001:
				continue
			var side := signi(roundi(p.x))
			if normals[j].x * side > .73 and normals[j].y > .55:
				rows[side][roundi(p.y * 1000)] = true
	for side in rows:
		for row in 7:
			assert(rows[side].has(1484 + row * 90), "Missing outward sloping generator hood")

func describe(node:Node,relative_root:Node) -> Array:
	var rows:Array=[]
	if node is Node3D:
		var row:Array=[String(relative_root.get_path_to(node)),node.get_class(),node.transform,node.get_meta_list().map(func(key):return [key,node.get_meta(key)])]
		if node is MeshInstance3D:
			row.append([node.visible,node.layers,node.cast_shadow])
			if node.mesh:
				var surfaces:Array=[]
				for surface in node.mesh.get_surface_count():
					var finish:=node.get_active_material(surface) as StandardMaterial3D
					surfaces.append([node.mesh.surface_get_arrays(surface),[finish.albedo_color,finish.roughness,finish.metallic,finish.metallic_specular,finish.transparency,finish.emission_enabled]])
				row.append(surfaces)
		rows.append(row)
	for child in node.get_children():rows.append_array(describe(child,relative_root))
	return rows

func assemblies(model:Node) -> Array[Node]:
	var found:Array[Node]=[]
	for node in model.find_children('*','Node3D',true,false):
		var label:=String(node.name)
		if label in ["Spray carriage hardware", "Marking platform equipment", "Stowed suction pipes and side guards", "Door bolt circle", "Jetting hose coil", "Suction hose ribs"]:
			found.append(node)
		if label=='Formed commercial frame' or label=='Supported rear wheel bodywork' or label=='Supported vacuum equipment lockers' or label.begins_with('Supported body subframe ') or label.begins_with('Curved vacuum tank saddle '):found.append(node)
	return found

func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var report:Array=[]
	var cold_only:bool=OS.get_cmdline_user_args().has('--cold-only')
	if not cold_only:
		var miss:=Node3D.new()
		# Dynamic lookup lets --cold-only snapshot the pre-restore source too.
		var restored:bool=Callable(Batcher,'restore_lod_cached').call(miss,'Missing assembly','test/absent')
		assert(not restored and miss.get_child_count()==0,'A cache miss must leave its root untouched')
		miss.free()
	for variant in [['marking','build_marking_truck'],['vacuum','build_vacuum_truck'],['timber','build_timber_truck'],['pump','build_pump_truck'],['bucket','build_lift_truck']]:
		Batcher.lod_meshes.clear()
		var cold:=Node3D.new();fixture.add_child(cold);builder.call(variant[1],cold)
		var expected:=assemblies(cold)
		for screen in ["Instrument display glass", "Radio display"]:
			assert(cold.get_node(screen).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		for key in ["lift_speed_pointer", "lift_rev_pointer"]:
			for part in cold.get_meta(key).get_children():
				assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(cold.get_node("Carrier fixed cockpit trim").cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
		if variant[0] == "marking":
			var deck := cold.get_node("Marking platform equipment") as MeshInstance3D
			check_vent_hoods(deck)
			assert(deck.mesh.get_surface_count() == 5)
			assert(deck.get_meta("fixed_source_meshes") >= 90)
			for index in deck.mesh.get_surface_count():
				var material := deck.get_active_material(index) as StandardMaterial3D
				assert(material.normal_enabled and material.normal_texture and material.roughness_texture)
				assert(material.albedo_texture and not material.uv2_triplanar)
				if material.metallic > 0:
					assert(material.metallic_texture)
			var carriage := cold.get_node("Spray carriage slide/Spray head carriage") as Node3D
			var origin := carriage.get_node("Paint nozzle") as Node3D
			assert(origin.position.is_equal_approx(Vector3(-.12,-.38,-.13)))
			assert(not origin is GeometryInstance3D)
			assert(carriage.get_node("Gauge wheel axle/Gauge wheel pivot").is_in_group("yard_wheels"))
			var hardware := carriage.get_node("Spray carriage hardware") as MeshInstance3D
			assert(hardware.get_meta("fixed_source_meshes") >= 20)
			var tyre := carriage.get_node("Gauge wheel axle/Gauge wheel pivot/Gauge wheel") as MeshInstance3D
			var faces: PackedVector3Array = tyre.global_transform.affine_inverse() * hardware.global_transform * hardware.mesh.get_faces()
			assert(tyre.mesh.get_surface_count() == 1)
			assert(tyre.get_aabb().size.is_equal_approx(Vector3(.096, .22, .22)))
			for point: Vector3 in tyre.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var radius := Vector2(point.y, point.z).length()
				assert(radius <= .11001)
				assert(absf(point.x) <= .04151 or radius <= .06101)
			# Test the original tyre envelope in the clearance helper’s Y-axis frame.
			faces = Transform3D(Basis(Vector3.BACK, PI * .5), Vector3.ZERO) * faces
			for i in range(0, faces.size(), 3):
				assert(not preload("res://tests/helpers/tyre_clearance.gd").intersects(
					faces.slice(i, i + 3), builder.GAUGE_RADIUS, .0415, .005),
					"Spray hardware overlaps the gauge tyre")
			assert(not deck.get_aabb().has_point(deck.to_local(carriage.global_position)))
			if not cold_only:
				assert(deck.mesh.has_meta("fixed_vehicle_lods"))
		assert(expected.size()>=3)
		assert(not Batcher.lod_meshes.is_empty())
		var warm:=Node3D.new();fixture.add_child(warm)
		if not cold_only:builder.call(variant[1],warm)
		var actual:=expected if cold_only else assemblies(warm);assert(expected.size()==actual.size())
		var hashes:={}
		for index in expected.size():
			assert(expected[index].name==actual[index].name)
			if expected[index] is MeshInstance3D:
				assert(expected[index].mesh == actual[index].mesh)
			for part in expected[index].find_children('*','MeshInstance3D',true,false):
				if part.mesh.has_meta('fixed_vehicle_lods'):
					var cached:=actual[index].get_node(expected[index].get_path_to(part)) as MeshInstance3D
					assert(part.mesh==cached.mesh,'Warm assembly must reuse its existing LOD resource')
			var a:=describe(expected[index],expected[index]);var b:=describe(actual[index],actual[index])
			if a!=b:
				print('MISMATCH ',expected[index].name,' rows ',a.size(),'/',b.size())
				for row in mini(a.size(),b.size()):
					if a[row]!=b[row]:
						for field in mini(a[row].size(),b[row].size()):
							if a[row][field]!=b[row][field]:print(' row ',row,' field ',field,' ',str(a[row][field]).left(240),' / ',str(b[row][field]).left(240))
			assert(a==b,'Cache restore changed geometry, materials, metadata or inspection nodes')
			var digest:=HashingContext.new();digest.start(HashingContext.HASH_SHA256);digest.update(var_to_bytes(a))
			hashes[String(expected[index].name)]=digest.finish().hex_encode()
		print('PASS cold snapshot ' if cold_only else 'PASS cold/warm assembly identity ',variant[0],' assemblies=',expected.size())
		report.append({'vehicle':variant[0],'assemblies':hashes})
		cold.free();warm.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify(report,'\t'));file.close()
	fixture.free();quit()
