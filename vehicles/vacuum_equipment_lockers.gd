extends RefCounted
## Fitted sealed side cabinets, raised clear of the rear wing envelope.
const Frame=preload('res://vehicles/formed_work_frame.gd')
const Panels=preload('res://vehicles/rounded_vehicle_panel.gd')
const Batcher=preload('res://scripts/fixed_vehicle_assembly.gd')
static var finishes:Dictionary={}
static func build(builder,parent:Node3D) -> void:
	var root:=builder._pivot(parent,'Supported vacuum equipment lockers',Vector3.ZERO) as Node3D
	root.set_meta('cabinet_bottom',1.07);root.set_meta('cabinet_top',1.49)
	if Batcher.restore_lod_cached(root,'Vacuum cabinet grouped finishes','vacuum-cabinets/v1'):return
	var paint:=_finish('Vacuum cabinet enamel',Color('#406b87'),.49,.22)
	var seal:=_finish('Cabinet weather seal',Color('#252d30'),.92,0)
	var metal:=_finish('Cabinet satin stainless hardware',Color('#687477'),.45,.78)
	var parts:Array[MeshInstance3D]=[]
	for side in [-1,1]:
		parts.append(_panel(root,'Raised equipment cabinet',Vector3(.30,.42,2.03),Vector3(side*.93,1.28,1.34),.018,paint))
		parts.append(_panel(root,'Cabinet door weather seal',Vector3(.008,.366,1.98),Vector3(side*1.083,1.28,1.34),.003,seal))
		parts.append(_panel(root,'Recessed cabinet door',Vector3(.012,.33,1.94),Vector3(side*1.091,1.28,1.34),.004,paint))
		for z in [.55,2.13]:
			parts.append(Frame._box(builder,root,'Cabinet frame mounting plate',Vector3(.012,.080,.090),Vector3(side*.431,.80,z),metal))
			parts.append(Frame._box(builder,root,'Cabinet bearer',Vector3(.60,.024,.070),Vector3(side*.730,1.058,z),metal))
			var a:=Vector3(side*.430,.80,z);var b:=Vector3(side*.840,1.058,z)
			var brace=builder._cylinder(root,'Cabinet diagonal bearer',.015,a.distance_to(b),(a+b)*.5,Color.WHITE,b-a) as MeshInstance3D
			brace.material_override=metal;parts.append(brace)
			parts.append(Frame._hex(builder,root,'Cabinet mounting fastener',Vector3(side*.443,.80,z),side,.012,.012,metal))
		# Two separate compression handles and a low continuous hinge line.
		for z in [.76,1.92]:
			parts.append(_panel(root,'Latch mounting surround',Vector3(.009,.096,.112),Vector3(side*1.1015,1.29,z),.004,metal))
			parts.append(_panel(root,'Latch recessed dark pan',Vector3(.003,.071,.085),Vector3(side*1.107,1.29,z),.001,seal))
			parts.append(_panel(root,'Compression T-handle',Vector3(.013,.014,.060),Vector3(side*1.115,1.279,z),.005,metal))
			var stem=builder._cylinder(root,'Compression handle spindle',.008,.021,Vector3(side*1.1135,1.300,z),Color.WHITE,Vector3.RIGHT) as MeshInstance3D
			stem.material_override=metal;parts.append(stem)
			parts.append(Frame._box(builder,root,'Compression handle neck',Vector3(.008,.021,.012),Vector3(side*1.114,1.288,z),metal))
		for z in [.55,1.08,1.60,2.13]:
			var hinge=builder._cylinder(root,'Cabinet hinge barrel',.010,.20,Vector3(side*1.101,1.117,z),Color.WHITE,Vector3.BACK) as MeshInstance3D
			hinge.material_override=metal;parts.append(hinge)
	Batcher.build_lod_cached(root,parts,'Vacuum cabinet grouped finishes','vacuum-cabinets/v1')

static func _panel(parent:Node3D,label:String,size:Vector3,at:Vector3,radius:float,finish:Material) -> MeshInstance3D:
	var part:=MeshInstance3D.new();part.name=label;part.mesh=Panels.build(size,radius);part.material_override=finish;part.position=at;parent.add_child(part);return part
static func _finish(label:String,color:Color,roughness:float,metallic:float) -> StandardMaterial3D:
	if not finishes.has(label):
		var material:=StandardMaterial3D.new();material.resource_name=label;material.albedo_color=color;material.roughness=roughness;material.metallic=metallic;finishes[label]=material
	return finishes[label]
