extends SceneTree
class MaterialFixture extends Node3D:
	var roughness_offset:=0.0
	func _material(color:Color,roughness:=.82,_emission:=false,_texture:="") -> StandardMaterial3D:
		var material:=StandardMaterial3D.new();material.albedo_color=color;material.roughness=clampf(roughness+roughness_offset,0,1);return material
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixtures:Array[MaterialFixture]=[]
	for offset in [0.0,.07]:
		var fixture:=MaterialFixture.new();fixture.roughness_offset=offset;root.add_child(fixture);fixtures.append(fixture)
	var report:Array=[]
	for variant in [['marking','build_marking_truck'],['vacuum','build_vacuum_truck'],['timber','build_timber_truck'],['pump','build_pump_truck'],['bucket','build_lift_truck'],['container','build_container_truck']]:
		var groups:Array=[];var builders:Array[Node3D]=[];var models:Array[Node3D]=[]
		for fixture in fixtures:
			var builder=preload('res://environment/container_truck_model.gd').new() if variant[0]=='container' else preload('res://environment/work_vehicle_yard.gd').new()
			builder.city=fixture;fixture.add_child(builder);builders.append(builder)
			var model:=Node3D.new();fixture.add_child(model);builder.call(variant[1],model);models.append(model)
			groups.append([model.get_node('Carrier fixed cab and running gear'),model.get_node('Carrier fixed cockpit trim')])
		var changed_finishes:=0;var row:Array=[]
		for index in 2:
			var first:=groups[0][index] as MeshInstance3D;var second:=groups[1][index] as MeshInstance3D
			assert(first.mesh==second.mesh,'Identical geometry must reuse the cached native LOD mesh across cities/finishes')
			assert(first.get_meta('native_lod_geometry_key')==second.get_meta('native_lod_geometry_key'))
			var levels:Array=first.mesh.get_meta('native_group_lods');var count:=0
			for surface in first.mesh.get_surface_count():
				assert(first.mesh.surface_get_material(surface)==null,'Cached geometry must not carry a previous instance finish')
				var a:=first.get_active_material(surface) as StandardMaterial3D;var b:=second.get_active_material(surface) as StandardMaterial3D
				assert(a!=null and b!=null)
				if absf(b.roughness-a.roughness-.07)<.00001:changed_finishes+=1
				count+=levels[surface]['lods'].size()
			assert(count>0,'Merged native detail needs actual distance index sets')
			row.append({'group':String(first.name),'surfaces':first.mesh.get_surface_count(),'levels':levels})
		assert(changed_finishes>0,'The second fixture finish must survive geometry-cache reuse')
		report.append({'vehicle':variant[0],'independent_finish_surfaces':changed_finishes,'groups':row})
		for model in models:model.free()
		for builder in builders:
			for property in builder.get_property_list():
				var value=builder.get(property.name)
				if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
			builder.free()
		print('PASS native cab/cockpit LOD reuse and independent finishes ',variant[0])
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify(report,'\t'));file.close()
	for fixture in fixtures:fixture.free()
	quit()
