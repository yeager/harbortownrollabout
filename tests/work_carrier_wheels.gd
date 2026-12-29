extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new()
	builder.city=fixture;fixture.add_child(builder)
	var shared:={}
	var reviewed:=0
	for steer in [true,false]:
		for side in [-1,1]:
			var parent:=Node3D.new();parent.name='Front steering knuckle' if steer else 'Rear axle'
			fixture.add_child(parent)
			for repeat in 2:
				builder._wheel(parent,Vector3(side*.97,.5,0),.5,side)
				var axle:=parent.get_child(repeat) as Node3D
				var wheel:=axle.get_node('Wheel') as Node3D
				assert(wheel.is_in_group('yard_wheels') and wheel.get_meta('radius')==.5)
				assert(wheel.get_child_count()==3,'Imported LOD meshes must stay outside fixed-body batching')
				var tire:=wheel.get_node('Tire') as MeshInstance3D
				var points:=tire.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
				var width:=0.0;var radius:=0.0
				for point in points:
					var fitted:=tire.transform*point
					width=maxf(width,absf(fitted.x));radius=maxf(radius,Vector2(fitted.y,fitted.z).length())
				# Godot's imported vertex compression moves this 0.5 m radius by 12 µm.
				assert(absf(width-.135)<.00005 and absf(radius-.5)<.00005,'Tyre envelope width=%s radius=%s pose=%s'%[width,radius,tire.transform])
				for part:MeshInstance3D in wheel.get_children():
					assert(part.layers==1 and part.visible and part.get_active_material(0)!=null)
					assert(is_equal_approx(part.lod_bias, .65 if part.name == "Pressed rim" else 1.0))
					var key:=str(steer)+'/'+str(side)+'/'+String(part.name)
					if shared.has(key):assert(shared[key]==part.mesh,'Repeated wheels must share imported resources')
					else:shared[key]=part.mesh
				var original:=wheel.transform
				wheel.rotate_x(.73)
				assert(not wheel.transform.is_equal_approx(original))
				reviewed+=1
			parent.free()
	# The unrelated snow-blower uses the old, larger wheel construction.
	var snow:=Node3D.new();fixture.add_child(snow);builder._wheel(snow,Vector3.ZERO,.55,-1)
	assert(snow.get_node('Wheel axle/Wheel').get_child_count()==9)
	fixture.free()
	print('PASS work-carrier wheels: ',reviewed,' shared steer/drive instances, tyre envelope, native rolling pivots and unchanged snow-blower wheels')
	quit()
