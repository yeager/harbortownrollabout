extends RefCounted
## Curved saddle webs, contact pad and open reinforcing hoop for the vacuum body.
const Frame=preload('res://vehicles/formed_work_frame.gd')
const Batcher=preload('res://scripts/fixed_vehicle_assembly.gd')
static var meshes:Dictionary={}
static var finishes:Dictionary={}

static func build(builder,parent:Node3D,z:float) -> MeshInstance3D:
	var root:=builder._pivot(parent,'Curved vacuum tank saddle %s'%z,Vector3.ZERO) as Node3D
	var painted:=_finish('Tank saddle painted steel',Color('#364148'),.70,.30)
	var rubber:=_finish('Tank saddle isolation pad',Color('#242b2d'),.94,0.0)
	var steel:=_finish('Tank reinforcement satin steel',Color('#687477'),.54,.65)
	var parts:Array[MeshInstance3D]=[]
	var base:=Frame._box(builder,root,'Tank saddle base datum',Vector3(1.84,.022,.27),Vector3(0,1.016,z),painted)
	parts.append(base)
	root.set_meta('tank_radius',1.010);root.set_meta('pad_outer_radius',1.029)
	root.set_meta('base_bottom',1.005);root.set_meta('station',z)
	var cache_key:='vacuum-saddle/'+str(z)
	if Batcher.restore_lod_cached(root,'Tank saddle grouped finishes',cache_key):
		base.layers=0
		return base
	parts.append(_extruded(builder,root,'Curved saddle bearing plate',_arc_strip(1.029,1.041),z-.115,z+.115,painted))
	parts.append(_extruded(builder,root,'Curved rubber isolation pad',_arc_strip(1.025,1.029),z-.105,z+.105,rubber))
	var web:=PackedVector2Array([Vector2(-sin(PI/3)*1.041,1.027),Vector2(sin(PI/3)*1.041,1.027)])
	for index in range(9):
		var angle:=lerpf(PI/3,-PI/3,index/8.0)
		web.append(Vector2(sin(angle)*1.041,2.16-cos(angle)*1.041))
	for offset in [-.090,.090]:
		parts.append(_extruded(builder,root,'Curved saddle supporting web',web,z+offset-.007,z+offset+.007,painted))
	# A hollow reinforcing hoop replaces the former solid cylinder through the tank.
	var hoop:=MeshInstance3D.new();hoop.name='Open tank reinforcing hoop';hoop.material_override=steel
	if not meshes.has('hoop'):meshes['hoop']=_hoop()
	hoop.mesh=meshes['hoop'];hoop.position=Vector3(0,2.16,z);root.add_child(hoop);parts.append(hoop)
	for side in [-1,1]:
		for offset in [-.120,.120]:
			var bolt:=Frame._hex(builder,root,'Saddle base hex fastener',Vector3(side*.68,1.036,z+offset),1,.013,.018,steel)
			bolt.rotation=Vector3(-PI*.5,0,0);parts.append(bolt)
	Batcher.build_lod_cached(root,parts,'Tank saddle grouped finishes',cache_key,'Tank saddle base datum')
	return base

static func _arc_strip(inner:float,outer:float) -> PackedVector2Array:
	var profile:=PackedVector2Array()
	for radius in [outer,inner]:
		for index in range(9):
			var angle:=lerpf(-PI/3,PI/3,index/8.0)*(1 if radius==outer else -1)
			profile.append(Vector2(sin(angle)*radius,2.16-cos(angle)*radius))
	return profile

static func _extruded(builder,parent:Node3D,label:String,profile:PackedVector2Array,front:float,rear:float,finish:Material) -> MeshInstance3D:
	var key:=profile.to_byte_array().hex_encode()+'/'+PackedFloat64Array([front,rear]).to_byte_array().hex_encode()
	var part:=MeshInstance3D.new();part.name=label;part.material_override=finish;parent.add_child(part)
	if meshes.has(key):part.mesh=meshes[key]
	else:
		var sections:Array[PackedVector3Array]=[]
		for z in [front,rear]:
			var section:=PackedVector3Array()
			for point in profile:section.append(Vector3(point.x,point.y,z))
			sections.append(section)
		builder._fit_lift_section_mesh(part,sections,1000.0);meshes[key]=part.mesh
	return part

static func _hoop() -> ArrayMesh:
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 24:
		var a:=TAU*index/24.0;var b:=TAU*(index+1)/24.0
		for radius in [1.010,1.025]:
			var na:=Vector3(sin(a),-cos(a),0)*(1 if radius>1.02 else -1)
			var nb:=Vector3(sin(b),-cos(b),0)*(1 if radius>1.02 else -1)
			_quad(surface,Vector3(sin(a)*radius,-cos(a)*radius,-.060),Vector3(sin(b)*radius,-cos(b)*radius,-.060),Vector3(sin(b)*radius,-cos(b)*radius,.060),Vector3(sin(a)*radius,-cos(a)*radius,.060),[na,nb,nb,na])
		for z in [-.060,.060]:
			var normal:=Vector3(0,0,signf(z))
			_quad(surface,Vector3(sin(a)*1.010,-cos(a)*1.010,z),Vector3(sin(b)*1.010,-cos(b)*1.010,z),Vector3(sin(b)*1.025,-cos(b)*1.025,z),Vector3(sin(a)*1.025,-cos(a)*1.025,z),[normal,normal,normal,normal])
	surface.index();return surface.commit()

static func _quad(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,normals:Array) -> void:
	for indices in [[0,1,2],[0,2,3]]:
		var points:=[a,b,c,d]
		if (points[indices[1]]-points[indices[0]]).cross(points[indices[2]]-points[indices[0]]).dot(normals[indices[0]]+normals[indices[1]]+normals[indices[2]])>0:indices.reverse()
		for index in indices:surface.set_normal(normals[index]);surface.add_vertex(points[index])

static func _finish(label:String,color:Color,roughness:float,metallic:float) -> StandardMaterial3D:
	if not finishes.has(label):
		var material:=StandardMaterial3D.new();material.resource_name=label;material.albedo_color=color;material.roughness=roughness;material.metallic=metallic
		finishes[label]=material
	return finishes[label]
