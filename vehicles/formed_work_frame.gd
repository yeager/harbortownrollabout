extends RefCounted
## Reference-inspired formed steel, fitted to the retained fictional running gear.
## Source rail profile: 270 × 90 × 9.5 mm; 850 mm outside frame envelope.
const Batcher=preload('res://scripts/fixed_vehicle_assembly.gd')
const TOP:=.845
const BOTTOM:=.575
const OUTSIDE:=.425
const FLANGE:=.090
const WALL:=.0095
static var finishes:Dictionary={}
static var channel_meshes:Dictionary={}

static func build(builder,parent:Node3D,gear:Node3D,axles:Array[float],rear:float) -> void:
	var frame:=builder._pivot(gear,'Formed commercial frame',Vector3.ZERO) as Node3D
	var steel:=_metal(Color('#30393d'),.68,.55)
	var hardware:=_metal(Color('#727d80'),.49,.72)
	var parts:Array[MeshInstance3D]=[]
	for side in [-1,1]:
		var rail:=_channel(builder,frame,'Chassis rail %s'%side,OUTSIDE-FLANGE,OUTSIDE,BOTTOM,TOP,-4.40,rear,WALL,steel)
		if side<0:rail.rotation.y=PI
		# Mirroring by rotation also swaps the longitudinal ends, so restore
		# the centre about which the retained front/rear envelope is symmetric.
		if side<0:rail.position.z=rear-4.40
		parts.append(rail)
	var dimensions:=PackedFloat64Array([rear]);dimensions.append_array(PackedFloat64Array(axles))
	var stations:Array[float]=[-4.15,-2.10]
	for index in range(axles.size()-1):
		var station:float=(axles[index]+axles[index+1])*.5
		if station>-.8:stations.append(station)
	stations.append(rear-.18)
	frame.set_meta('outside_width',OUTSIDE*2)
	frame.set_meta('profile_height',TOP-BOTTOM)
	frame.set_meta('profile_flange',FLANGE)
	frame.set_meta('profile_wall',WALL)
	frame.set_meta('crossmember_stations',stations)
	var cache_key:='frame/'+dimensions.to_byte_array().hex_encode()
	if Batcher.restore_lod_cached(frame,'Formed frame grouped steel',cache_key):
		for rail in parts:rail.layers=0
		return
	# Short, open crossmembers with bolted ends. Avoid the retained axle tubes
	# and transmission envelope rather than hiding solid beams through them.
	for station in stations:
		if axles.any(func(axle:float):return absf(axle-station)<.35):continue
		var cross:=_channel(builder,frame,'Open frame crossmember',-.045,.045,.720,.825,-.4045,.4045,.008,steel)
		cross.rotation.y=PI*.5;cross.position.z=station
		parts.append(cross)
		for side in [-1,1]:
			parts.append(_box(builder,frame,'Crossmember bolted end plate',Vector3(.012,.205,.135),Vector3(side*.4095,.72,station),steel))
			for y in [.663,.777]:
				for z in [station-.037,station+.037]:
					parts.append(_hex(builder,frame,'Frame crossmember hex fastener',Vector3(side*.431,y,z),side,.013,.012,hardware))
	# The existing springs sit outboard of the narrower frame. Formed shelf
	# brackets connect their retained hanger pins to the outer rail webs.
	for axle in axles:
		for side in [-1,1]:
			for end in [-1,1]:
				var z:float=axle+end*.394
				parts.append(_box(builder,frame,'Spring hanger frame web',Vector3(.012,.176,.135),Vector3(side*.428,.744,z),steel))
				var shelf:=_channel(builder,frame,'Spring hanger folded bracket',.420,.572,.694,.794,z-.0575,z+.0575,.010,steel)
				if side<0:
					shelf.rotation.y=PI
					shelf.position.z=2*z
				parts.append(shelf)
				for y in [.725,.763]:parts.append(_hex(builder,frame,'Spring support hex fastener',Vector3(side*.439,y,z),side,.012,.010,hardware))
	for side in [-1,1]:
		var stay=builder._beam(frame,'Rear underrun frame stay',Vector3(side*.43,.71,rear-.16),Vector3(side*.55,.51,rear+.08),.055,.055,builder.FRAME)
		stay.material_override=steel;parts.append(stay)
	Batcher.build_lod_cached(frame,parts,'Formed frame grouped steel',cache_key,'Chassis rail ')

static func support_deck(builder,parent:Node3D,deck:MeshInstance3D) -> void:
	var bounds: AABB=deck.transform*deck.get_aabb()
	assert(bounds.position.y>TOP+.02)
	var root:=builder._pivot(parent,'Supported body subframe '+String(deck.name),Vector3.ZERO) as Node3D
	root.set_meta('body_node',String(parent.get_path_to(deck)))
	var dimensions:=PackedFloat64Array([bounds.position.x,bounds.position.y,bounds.position.z,bounds.size.x,bounds.size.y,bounds.size.z])
	var cache_key:='body/'+dimensions.to_byte_array().hex_encode()
	if Batcher.restore_lod_cached(root,'Body support grouped steel',cache_key):return
	var finish:=_metal(Color('#3c464a'),.71,.45)
	var parts:Array[MeshInstance3D]=[]
	for side in [-1,1]:
		var support:=_channel(builder,root,'Body support formed channel %s'%side,.344,.419,TOP-.001,bounds.position.y+.002,bounds.position.z+.012,bounds.end.z-.012,.006,finish)
		if side<0:
			support.rotation.y=PI;support.position.z=bounds.position.z+bounds.end.z
		parts.append(support)
	Batcher.build_lod_cached(root,parts,'Body support grouped steel',cache_key)

static func _channel(builder,parent:Node3D,label:String,left:float,right:float,bottom:float,top:float,front:float,rear:float,wall:float,finish:Material) -> MeshInstance3D:
	assert(right-left>wall*2 and top-bottom>wall*2 and rear>front)
	var key:='channel/'+PackedFloat64Array([left,right,bottom,top,front,rear,wall]).to_byte_array().hex_encode()
	var part:=MeshInstance3D.new();part.name=label;part.material_override=finish;parent.add_child(part)
	if channel_meshes.has(key):
		part.mesh=channel_meshes[key];return part
	var outline:=_rounded_outline(PackedVector2Array([Vector2(left,bottom),Vector2(right,bottom),Vector2(right,top),Vector2(left,top),Vector2(left,top-wall),Vector2(right-wall,top-wall),Vector2(right-wall,bottom+wall),Vector2(left,bottom+wall)]),minf(wall*.40,.004))
	var sections:Array[PackedVector3Array]=[]
	for z in [front,rear]:
		var section:=PackedVector3Array()
		for point in outline:section.append(Vector3(point.x,point.y,z))
		sections.append(section)
	builder._fit_lift_section_mesh(part,sections,1000.0)
	channel_meshes[key]=part.mesh
	return part

static func _box(builder,parent:Node3D,label:String,size:Vector3,at:Vector3,finish:Material) -> MeshInstance3D:
	var part=builder._box(parent,label,size,at,Color.WHITE) as MeshInstance3D
	part.material_override=finish
	return part

static func _hex(builder,parent:Node3D,label:String,at:Vector3,side:float,radius:float,depth:float,finish:Material) -> MeshInstance3D:
	var key:='hex/'+PackedFloat64Array([radius,depth]).to_byte_array().hex_encode()
	var part:=MeshInstance3D.new();part.name=label;part.material_override=finish;parent.add_child(part)
	if channel_meshes.has(key):part.mesh=channel_meshes[key]
	else:
		var sections:Array[PackedVector3Array]=[]
		for z in [-depth*.5,depth*.5]:
			var section:=PackedVector3Array()
			for index in 6:
				var angle:=TAU*index/6.0;section.append(Vector3(cos(angle)*radius,sin(angle)*radius,z))
			sections.append(section)
		builder._fit_lift_section_mesh(part,sections,1000.0)
		channel_meshes[key]=part.mesh
	part.rotation.y=side*PI*.5;part.position=at
	return part


static func _metal(color:Color,roughness:float,metallic:float) -> StandardMaterial3D:
	var key:=str(color)+'/'+str(roughness)+'/'+str(metallic)
	if not finishes.has(key):
		var finish:=StandardMaterial3D.new()
		finish.albedo_color=color;finish.roughness=roughness;finish.metallic=metallic
		finishes[key]=finish
	return finishes[key]

static func _rounded_outline(points:PackedVector2Array,requested:float) -> PackedVector2Array:
	var result:=PackedVector2Array()
	for index in points.size():
		var corner:=points[index]
		var previous:=points[(index+points.size()-1)%points.size()]
		var following:=points[(index+1)%points.size()]
		var distance:=minf(requested,minf(corner.distance_to(previous),corner.distance_to(following))*.25)
		var a:=corner+corner.direction_to(previous)*distance
		var b:=corner+corner.direction_to(following)*distance
		for step in range(5):
			var t:=step/4.0
			result.append(a.lerp(corner,t).lerp(corner.lerp(b,t),t))
	return result
