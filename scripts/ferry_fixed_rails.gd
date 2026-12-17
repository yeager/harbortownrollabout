extends RefCounted
## Default-off fixed Lotten fittings. No whole-hull or passenger grouping.
const Batcher := preload("res://scripts/parked_vehicle_batch.gd")
const PREFIXES := ["Boarding deck rail","Bulwark stanchion","Promenade baluster",
	"Promenade deck bolt","Promenade rail","Promenade stanchion collar","Promenade stanchion deck plate",
	"Mooring base fastener","Mooring bitt base","Mooring bitt head","Mooring bitt post",
	"Bench back support","Bench bolted deck foot","Bench deck fastener","Bench front support"]
const META := &"ferry_fixed_rail_sources"
const CELL_LENGTH := 3.0
static func candidates(ferry:Node3D) -> Array[MeshInstance3D]:
	var result:Array[MeshInstance3D]=[]
	for part:MeshInstance3D in ferry.find_children("*","MeshInstance3D",true,false):
		if part.get_child_count()!=0 or not part.is_visible_in_tree() or part.layers!=1:continue
		if PREFIXES.any(func(prefix:String):return str(part.name).begins_with(prefix)):result.append(part)
	return result
static func fit(ferry:Node3D) -> Dictionary:
	if ferry.has_meta(META):return {"already_built":true}
	var cells:Dictionary={}
	for part in candidates(ferry):
		var pose:Transform3D=Batcher._part_transform(part,Transform3D.IDENTITY,ferry)
		var cell:=floori(pose.origin.z/CELL_LENGTH)
		if not cells.has(cell):cells[cell]=[]
		cells[cell].append(part)
	var sources:Array[MeshInstance3D]=[]
	var batches:Array[MeshInstance3D]=[]
	var replaced:=0
	var surfaces:=0
	for cell in cells:
		var selected:Array[MeshInstance3D]=[]
		selected.assign(cells[cell])
		var label:="Fixed ferry rail cell %d"%cell
		var counts:=Batcher.build(ferry,"",[],false,true,selected,label)
		if counts.x==0:continue
		var batch:=ferry.get_node(label) as MeshInstance3D
		batches.append(batch)
		for part in selected:
			if part.layers!=0:continue
			assert(part.get_child_count()==0,"Only immutable leaf fittings may be hidden")
			part.hide() # Keep source references but stop unnecessary moving-instance updates.
			sources.append(part)
		replaced+=counts.x
		surfaces+=counts.y
	ferry.set_meta(META,{"sources":sources,"batches":batches})
	return {"source_surfaces":replaced,"group_surfaces":surfaces,"groups":batches.size(),"cell_length_m":CELL_LENGTH}
static func enable(ferry:Node3D,on:bool) -> void:
	var data:Dictionary=ferry.get_meta(META)
	for part:MeshInstance3D in data.sources:
		assert(part.get_child_count()==0 and part.mesh!=null)
		part.layers=0 if on else 1
		part.visible=not on
	for batch:MeshInstance3D in data.batches:batch.visible=on
