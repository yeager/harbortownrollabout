extends RefCounted
## Twin door rams, dimensioned for this fictional tank's retained 0–95° service motion.
## Construction reference: RAC Germany vacuum/jetting rear-door photographs.
const Head=preload("res://vehicles/dished_tank_head.gd")
const Fixed=preload("res://scripts/fixed_vehicle_assembly.gd")
const BASE=Vector3(1.12,2.55,3.25)
const TIP=Vector3(1.12,-.44,.14)
const BARREL_END=.71
const ROD_START=.68
const EYE_OFFSET=.055
static var eye: ArrayMesh
static var pads:Dictionary={}

static func build(builder,model:Node3D,door:Node3D) -> void:
	if eye==null:eye=Head.lathe(PackedVector2Array([Vector2(.031,-.045),Vector2(.075,-.045),Vector2(.075,.045),Vector2(.031,.045),Vector2(.031,-.045)]))
	var steel:StandardMaterial3D=builder.city._material(Color("#a4afb3"),.52).duplicate();steel.metallic=.63
	var rubber:StandardMaterial3D=builder.city._material(builder.TIRE,.82)
	for side in [-1,1]:
		var suffix:=" %d"%side
		var base:=Vector3(BASE.x*side,BASE.y,BASE.z)
		var fixed:=Node3D.new();fixed.name="Door ram fixed mount"+suffix;model.add_child(fixed)
		fixed.set_meta("vacuum_hydraulic_part",true)
		if not pads.has(side):pads[side]=_pad(side)
		var pad:=MeshInstance3D.new();pad.name="Curved welded cylinder pad";pad.mesh=pads[side]
		pad.material_override=builder.city._material(Color("#b5c0c6"),.54);fixed.add_child(pad)
		builder._beam(fixed,"Base support web",Vector3(side*.94,2.55,3.25),base,.12,.12,builder.STEEL)
		for cheek in [-1,1]:
			builder._box(fixed,"Fixed clevis cheek",Vector3(.026,.17,.19),base+Vector3(cheek*.064,0,0),builder.STEEL)
		builder._cylinder(fixed,"Base hinge pin",.030,.20,base,builder.STEEL,Vector3.RIGHT)
		_group(fixed,"Grouped fixed cylinder mount","vacuum-ram-base/v1/"+str(side),steel,rubber)
		var tip:=Node3D.new();tip.name="Door ram upper mount"+suffix;tip.position=Vector3(TIP.x*side,TIP.y,TIP.z);door.add_child(tip)
		tip.set_meta("vacuum_hydraulic_part",true)
		builder._beam(tip,"Hinge extension arm",Vector3(side*.44,0,0)-tip.position,Vector3.ZERO,.06,.05,builder.STEEL)
		for cheek in [-1,1]:
			builder._box(tip,"Rod clevis cheek",Vector3(.026,.17,.16),Vector3(cheek*.064,0,0),builder.STEEL)
		builder._cylinder(tip,"Upper hinge pin",.030,.20,Vector3.ZERO,builder.STEEL,Vector3.RIGHT)
		_eye(builder,tip,"Rod bearing eye",Vector3.ZERO)
		_group(tip,"Grouped door cylinder clevis","vacuum-ram-tip/v1/"+str(side),steel,rubber)
		var ram:=Node3D.new();ram.name="Door hydraulic ram"+suffix;ram.position=base;model.add_child(ram)
		ram.set_meta("vacuum_hydraulic_part",true)
		_eye(builder,ram,"Base bearing eye",Vector3.ZERO)
		builder._cylinder(ram,"Painted hydraulic barrel",.052,.65,Vector3(0,0,.38),builder.FRAME,Vector3.BACK)
		builder._cylinder(ram,"Barrel end cap",.057,.040,Vector3(0,0,.07),builder.STEEL,Vector3.BACK)
		builder._cylinder(ram,"Rod gland",.059,.045,Vector3(0,0,BARREL_END),builder.STEEL,Vector3.BACK)
		builder._cylinder(ram,"Gland wiper seal",.030,.014,Vector3(0,0,.738),builder.TIRE,Vector3.BACK)
		for index in 2:
			var z:float=[.14,.61][index];var lane:float=[-.018,.018][index]
			var port:MeshInstance3D=builder._cylinder(ram,"Hydraulic port",.013,.045,Vector3(side*.057,0,z),builder.STEEL,Vector3.RIGHT)
			port.mesh=port.mesh.duplicate();port.mesh.radial_segments=12
			var ferrule:MeshInstance3D=builder._cylinder(ram,"Pivot feed ferrule",.011,.025,Vector3(side*.105,lane,0),builder.STEEL,Vector3.RIGHT)
			ferrule.mesh=ferrule.mesh.duplicate();ferrule.mesh.radial_segments=12
			var hose:=MeshInstance3D.new();hose.name="Flexible hydraulic feed";hose.material_override=rubber
			hose.mesh=_hose(Vector3(side*.1175,lane,0),Vector3(side*.145,lane,.04),Vector3(side*.145,lane,z),Vector3(side*.0795,0,z));ram.add_child(hose)
		_group(ram,"Grouped hydraulic barrel","vacuum-ram-barrel/v1/"+str(side),steel,rubber)
		var rod:MeshInstance3D=builder._cylinder(ram,"Sliding chrome piston rod",.026,1.0,Vector3.ZERO,builder.STEEL,Vector3.BACK)
		var chrome:StandardMaterial3D=builder.city._material(Color("#b8c5cb"),.19).duplicate();chrome.metallic=.90;rod.material_override=chrome
	pose(model)

static func pose(model:Node3D) -> void:
	var door:=model.get_node("Tank door hinge") as Node3D
	for side in [-1,1]:
		var ram:=model.get_node("Door hydraulic ram %d"%side) as Node3D
		var pin:=door.get_node("Door ram upper mount %d"%side) as Node3D
		var travel:Vector3=door.transform*pin.position-ram.position
		ram.basis=Basis.looking_at(travel,Vector3.UP,true)
		var end:=travel.length()-EYE_OFFSET
		var rod:=ram.get_node("Sliding chrome piston rod") as MeshInstance3D
		rod.position.z=(ROD_START+end)*.5;rod.scale.y=end-ROD_START
		assert(rod.scale.y>.05 and rod.scale.y<.76,"Door ram exceeds retained bore/stroke envelope")

static func _eye(builder,parent:Node3D,label:String,at:Vector3) -> void:
	var part:=MeshInstance3D.new();part.name=label;part.mesh=eye;part.rotation.y=PI*.5;part.position=at
	part.material_override=builder.city._material(Color("#b5c0c6"),.54);parent.add_child(part)

static func _group(parent:Node3D,label:String,key:String,steel:StandardMaterial3D,rubber:StandardMaterial3D) -> void:
	var parts:Array[MeshInstance3D]=[]
	for child in parent.get_children():
		if child is MeshInstance3D:
			var material:=child.get_active_material(0) as StandardMaterial3D
			if material.albedo_color in [Color("#b5c0c6"),Color("#89969a")]:child.material_override=steel
			elif material.albedo_color==rubber.albedo_color:child.material_override=rubber
			parts.append(child)
	Fixed.build_lod_cached(parent,parts,label,key)

static func _pad(side:int) -> ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centre:=atan2(.94,.39)
	for i in 8:
		var a:=centre-.16+.32*i/8;var b:=centre-.16+.32*(i+1)/8
		var ia:=Vector3(side*sin(a)*1.005,2.16+cos(a)*1.005,3.08)
		var ib:=Vector3(side*sin(b)*1.005,2.16+cos(b)*1.005,3.08)
		var oa:=Vector3(side*sin(a)*1.045,2.16+cos(a)*1.045,3.08)
		var ob:=Vector3(side*sin(b)*1.045,2.16+cos(b)*1.045,3.08)
		var dz:=Vector3(0,0,.34);var normal:=Vector3(side*sin((a+b)*.5),cos((a+b)*.5),0)
		_quad(st,oa,ob,ob+dz,oa+dz,normal);_quad(st,ia,ib,ib+dz,ia+dz,-normal)
		_quad(st,ia,ib,ob,oa,Vector3.FORWARD);_quad(st,ia+dz,ib+dz,ob+dz,oa+dz,Vector3.BACK)
		if i==0:_quad(st,ia,oa,oa+dz,ia+dz,Vector3(-side*cos(a),sin(a),0))
		if i==7:_quad(st,ib,ob,ob+dz,ib+dz,Vector3(side*cos(b),-sin(b),0))
	st.index();return st.commit()

static func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3) -> void:
	Head._triangle(st,a,b,c,n,n,n);Head._triangle(st,a,c,d,n,n,n)

static func _hose(start:Vector3,c1:Vector3,c2:Vector3,end:Vector3) -> ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points:PackedVector3Array=[];var normals:PackedVector3Array=[]
	for ring in 9:
		var t:=float(ring)/8;var point:=start.bezier_interpolate(c1,c2,end,t)
		var tangent:=start.bezier_derivative(c1,c2,end,t).normalized()
		var u:=tangent.cross(Vector3.UP).normalized();var v:=tangent.cross(u).normalized()
		for sector in 12:
			var a:=TAU*sector/12;var n:=u*cos(a)+v*sin(a)
			points.append(point+n*.008);normals.append(n)
	for ring in 8:
		for sector in 12:
			var a:=ring*12+sector;var b:=ring*12+(sector+1)%12
			Head._triangle(st,points[a],points[b],points[b+12],normals[a],normals[b],normals[b+12])
			Head._triangle(st,points[a],points[b+12],points[a+12],normals[a],normals[b+12],normals[a+12])
	for sector in 12:
		var b:=(sector+1)%12;var n:=-(c1-start).normalized();Head._triangle(st,start,points[sector],points[b],n,n,n)
		n=(end-c2).normalized();Head._triangle(st,end,points[96+sector],points[96+b],n,n,n)
	st.index();return st.commit()
