extends SceneTree
## Isolated native carrier export. Baseline/after outputs stay outside res://.
class Fixture extends Node3D:
	func _material(color:Color, roughness:=.82, _emission:=false, _texture:="") -> StandardMaterial3D:
		var material:=StandardMaterial3D.new()
		material.albedo_color=color
		material.roughness=roughness
		return material
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var output:=""
	var builder_path:="res://environment/work_vehicle_yard.gd"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--output-dir='):output=arg.trim_prefix('--output-dir=')
		if arg.begins_with('--builder='):builder_path=arg.trim_prefix('--builder=')
	assert(output.is_absolute_path())
	DirAccess.make_dir_recursive_absolute(output)
	var fixture:=Fixture.new();root.add_child(fixture)
	var variants=[['timber',Color('#345758'),[-3.05,1.57,2.77],4.22],
		['vacuum',Color('#406b87'),[-3.08,1.25,2.55],4.36],
		['pump',Color.WHITE,[-3.1,-.72,1.62,2.85],4.45],
		['marking',Color('#e5b72d'),[-3.07,1.53,2.65],3.87]]
	for variant in variants:
		var builder=load(builder_path).new();builder.city=fixture;fixture.add_child(builder)
		var model:=Node3D.new();model.name=variant[0];fixture.add_child(model)
		var axles:Array[float]=[]
		for axle in variant[2]:axles.append(float(axle))
		if variant[0] == "marking" and builder.has_method("_build_marking_carrier"):
			builder._build_marking_carrier(model)
		else:
			builder._carrier(model,variant[1],axles,float(variant[3]),true,2 if variant[0]=='pump' else 1)
		builder._build_work_truck_cockpit(model)
		if builder.has_method("_fit_lift_instruments"):builder._fit_lift_instruments(model,true)
		var copy:=model.duplicate() as Node3D
		fixture.add_child(copy)
		var meshes:=copy.find_children('*','MeshInstance3D',true,false)
		meshes.reverse() # Remove children before a hidden mesh parent.
		for item in meshes:
			if is_instance_valid(item) and (not item.is_visible_in_tree() or item.layers==0):
				# Render layers do not hide children. Preserve unbatched lamp/glass
				# descendants when stripping only the diagnostic source mesh.
				if item.is_visible_in_tree():
					for child:Node in item.get_children():
						if child is Node3D:child.reparent(item.get_parent(),true)
				item.free()
		var document:=GLTFDocument.new();var state:=GLTFState.new()
		assert(document.append_from_scene(copy,state)==OK)
		assert(document.write_to_filesystem(state,output.path_join(variant[0]+'.glb'))==OK)
		print('CARRIER_EXPORT ',variant[0])
		copy.free();model.free()
		for property in builder.get_property_list():
			var value=builder.get(property.name)
			if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
		builder.free()
	fixture.free();quit()
