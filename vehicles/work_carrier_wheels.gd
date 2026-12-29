extends RefCounted
## Imported, shared wheel resources. The native steering/rolling rig owns nodes.
const Prototypes=preload('res://vehicles/work_carrier_wheels.glb')
static var cached:Dictionary={}

static func populate(wheel:Node3D,side:float,steer:bool) -> void:
	if cached.is_empty():_load_prototypes()
	var key:=('front' if steer else 'drive')+('_left' if side<0 else '_right')
	assert(cached.has(key),'Missing commercial road-wheel prototype')
	for entry:Dictionary in cached[key]:
		var part:=MeshInstance3D.new()
		part.name=entry.label
		# Use the imported rim simplification earlier, preserving tyre and fastener detail.
		if part.name == "Pressed rim":
			part.lod_bias = .65
		part.mesh=entry.mesh
		part.transform=entry.pose
		part.cast_shadow=entry.shadow
		wheel.add_child(part)

static func _load_prototypes() -> void:
	var source:=Prototypes.instantiate() as Node3D
	for key in ['front_left','front_right','drive_left','drive_right']:
		var prototype:=source.find_child(key,true,false) as Node3D
		assert(prototype!=null)
		var pieces:Array[Dictionary]=[]
		for part:MeshInstance3D in prototype.find_children('*','MeshInstance3D',true,false):
			var pose:=Transform3D.IDENTITY
			var cursor:Node3D=part
			while cursor!=prototype:
				pose=cursor.transform*pose
				cursor=cursor.get_parent() as Node3D
				assert(cursor!=null)
			var label:='Hub and ten fasteners'
			if part.name.begins_with('Road tire'):label='Tire'
			elif part.name.begins_with('Commercial ten-vent'):label='Pressed rim'
			assert(part.material_override==null,'Prototype finishes belong to shared mesh surfaces')
			pieces.append({'label':label,'mesh':part.mesh,'pose':pose,'shadow':part.cast_shadow})
		assert(pieces.size()==3)
		cached[key]=pieces
	source.free()
