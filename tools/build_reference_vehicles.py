"""Build the outdoor and heritage vehicles with fictional model names."""
import math
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v

ROOT = Path(__file__).resolve().parents[1]
bpy = v.bpy


class Vehicle:
    def __init__(self,name,paint):
        v.clear_scene()
        self.root = bpy.data.objects.new(name,None)
        bpy.context.collection.objects.link(self.root)
        self.paint = v.material("Body enamel",paint,.22,.33)
        self.window = v.material("Glazing",(.039,.081,.099),.22,.19)
        self.red = v.material("Rear light",(.52,.018,.028),.18,.27)
        self.orange = v.material("Amber marker",(.77,.24,.029),.13,.34)
        self.brass = v.material("Warm brass",(.57,.36,.13),.79,.31)
        self.wood = v.material("Varnished wood",(.27,.115,.038),.08,.39)

    def box(self,name,at,size,mat=None,bevel=.038,parent=None):
        return v.cube(name,at,size,mat or self.paint,min(bevel,min(size)*.37),parent or self.root)

    def disc(self,name,at,r,d,mat,across=True,segments=32,parent=None):
        return v.cylinder(name,at,r,d,mat,axis_x=across,vertices=segments,root=parent or self.root)

    def wheel(self,side,x,y,r,width,style="steel",axle=None):
        parent = axle or self.root
        pivot = bpy.data.objects.new("Rolling wheel",None)
        bpy.context.collection.objects.link(pivot)
        pivot.parent = parent
        self.disc("Road tire",(0,0,0),r,width,v.RUBBER,parent=pivot)
        finish = self.wood if style == "wood" else self.paint if style == "pressed_mud" else v.METAL
        if style == "wood":
            bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
                 major_radius=r*.91,minor_radius=r*.083,rotation=(0,math.pi/2,0))
            tire=bpy.context.object
            tire.name="Narrow pneumatic tire"
            tire.data.materials.append(v.RUBBER)
            tire.parent=pivot
            bpy.data.objects.remove(next(o for o in pivot.children if o.name.startswith("Road tire")),do_unlink=True)
            bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
                 major_radius=r*.82,minor_radius=r*.072,rotation=(0,math.pi/2,0))
            felloe=bpy.context.object
            felloe.name="Wood wheel felloe"
            felloe.data.materials.append(self.wood)
            felloe.parent=pivot
            self.disc("Wood wheel hub",(0,0,0),r*.24,width*1.16,self.wood,parent=pivot)
        else:
            self.disc("Wheel rim",(side*width*.49,0,0),r*.68,width*.19,finish,parent=pivot)
            if style != "pressed_mud":
                self.disc("Inset rim",(side*width*.585,0,0),r*.57,width*.09,v.DARK,parent=pivot)
        spokes = 12 if style == "wood" else 0 if style == "pressed_mud" else 5
        for index in range(spokes):
            a=index*math.tau/spokes
            if style == "wood":
                # Keep the inner ends under the hub and clear of adjacent spokes.
                spoke=self.box("Radial spoke",(side*width*.33,r*.515*math.sin(a),r*.515*math.cos(a)),
                               (width*.23,r*.078,r*.67),finish,.008,pivot)
            else:
                spoke=self.box("Radial spoke",(side*width*.62,r*.33*math.sin(a),r*.33*math.cos(a)),
                               (width*.17,r*.117,r*.59),finish,.008,pivot)
            spoke.rotation_euler.x=-a
        self.disc("Hub cap",(side*width*.67,0,0),r*.23,width*.20,finish,parent=pivot)
        if style == "pressed_mud":
            for index in range(5):
                angle=index*math.tau/5
                self.disc("Wheel stud nut",(side*width*.60,r*.32*math.sin(angle),r*.32*math.cos(angle)),
                          .019,.020,v.METAL,segments=6,parent=pivot)
        if style in ("mud","pressed_mud"):
            for index in range(18):
                a=index*math.tau/18
                lug=self.box("Block tread lug",(0,r*.988*math.sin(a),r*.988*math.cos(a)),
                             (width*.92,.082,.070),v.RUBBER,.014,pivot)
                lug.rotation_euler.x=-a
        pivot.location=(side*x,y,r+(.026 if style in ("mud","pressed_mud") else .002))
        return pivot

    def lamp(self,at,r,metal=v.METAL):
        lamp=self.disc("Lamp bezel",at,r,.086,metal,False)
        lamp.rotation_euler.x=math.pi/2
        x,y,z=at
        lens=self.disc("Convex lamp lens",(x,y-.048,z),r*.84,.028,v.HEADLAMP,False)
        lens.rotation_euler.x=math.pi/2

    def canopy(self,stations):
        return v.mesh_from_rings("Glasshouse",stations,self.window,self.root,bevel=.021)

    def output(self,asset):
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender"/f"{asset}.blend"))
        v.export_vehicle(self.root,asset+".glb")


def jeep_axles(model):
    from mathutils import Vector

    cast = v.material("Rough cast axle steel",(.064,.074,.059),.31,.53)
    spring = v.material("Dark spring steel",(.054,.058,.053),.47,.38)
    shackle = v.material("Olive stamped suspension hardware",(.129,.151,.093),.25,.44)
    axle_height = .382

    def link(label,start,end,radius,finish,segments=16):
        a,b = Vector(start),Vector(end)
        part = model.disc(label,(a+b)*.5,radius,(b-a).length,finish,False,segments)
        part.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()

    for label,y,offset,half_span in (
        ("Front",-1.24,-.165,.438),
        ("Rear",.792,0,.512),
    ):
        for side in (-1,1):
            # The fixed housing meets each hub inside the inner tire shoulder.
            link(label+" axle tube",(offset+side*.04,y,axle_height),(side*.569,y,axle_height),.051,cast)
            model.disc(label+" inner hub drum",(side*.535,y,axle_height),.091,.082,cast,segments=24)
            x = side*.432
            for index in range(6):
                span = half_span - index*.057
                rings = []
                for step in range(17):
                    travel = span*(step/8-1)
                    center_z = .282+.146*(travel/half_span)**2-index*.008
                    half_width = .029
                    rings.append([
                        (x+dx,y+travel,center_z+dz)
                        for dx,dz in ((-half_width,-.003),(half_width,-.003),
                                      (half_width,.003),(-half_width,.003))
                    ])
                v.profile_loft(label+" spring leaf",rings,spring,model.root,unwrap=True)
            model.box(label+" spring saddle",(x,y,.307),(.086,.145,.063),cast,.008)
            model.box(label+" lower clamp plate",(x,y,.226),(.122,.157,.021),shackle,.004)
            for longitudinal in (-.048,.048):
                for transverse in (-.048,.048):
                    model.disc(label+" spring clamp stud",(x+transverse,y+longitudinal,.268),
                               .009,.102,v.METAL,False,12)
                    model.disc(label+" spring clamp nut",(x+transverse,y+longitudinal,.212),
                               .016,.020,v.METAL,False,6)
            for end in (-1,1):
                station = y + end*half_span
                model.box(label+" frame hanger",(x,station,.469),(.080,.106,.100),shackle,.009)
                model.disc(label+" spring eye pin",(x,station,.428),.023,.096,v.METAL,segments=16)

            lower = (side*.493,y+.041,.362)
            middle = (side*.476,y+.113,.461)
            upper = (side*.459,y+.189,.568)
            link(label+" shock absorber body",lower,middle,.024,shackle)
            overlap = Vector(middle).lerp(Vector(lower),.10)
            link(label+" shock piston",overlap,upper,.011,v.METAL)
            model.box(label+" shock upper mount",upper,(.083,.059,.067),cast,.009)

        housing = []
        for dx,radius,depth in ((-.143,.058,.066),(-.097,.126,.118),(-.036,.143,.138),
                                (.056,.136,.128),(.105,.092,.093),(.140,.057,.058)):
            housing.append([
                (offset+dx,y+math.cos(step*math.tau/24)*depth,
                 axle_height+math.sin(step*math.tau/24)*radius)
                for step in range(24)
            ])
        v.profile_loft(label+" cast differential housing",housing,cast,model.root,unwrap=True)
        inward = 1 if y < 0 else -1
        flange = (offset,y+inward*.148,axle_height+.014)
        link(label+" differential pinion", (offset,y,axle_height),flange,.054,cast)
        link(label+" drive shaft",flange,(-.082,-.25,.498),.029,spring)


def touring_front_axle(m):
    axle_y = -1.24
    steel = v.material("Painted suspension steel",(.066,.070,.069),.48,.36)
    beam = []
    for x,z in ((-.598,.372),(-.49,.353),(-.33,.327),(0,.317),
                (.33,.327),(.49,.353),(.598,.372)):
        beam.append([(x,axle_y+dy,z+dz) for dy,dz in (
            (-.033,-.027),(.033,-.027),(.038,-.012),(.030,.024),
            (-.030,.024),(-.038,-.012)
        )])
    v.profile_loft("Touring front forged beam",beam,steel,m.root,unwrap=True)

    for index in range(5):
        span = .50-index*.064
        leaf = []
        for step in range(19):
            x = span*(step/9-1)
            z = .438-.087*(x/.50)**2+index*.009
            leaf.append([(x,axle_y+dy,z+dz) for dy,dz in (
                (-.034,-.005),(.034,-.005),(.034,.005),(-.034,.005)
            )])
        v.profile_loft("Touring front transverse spring leaf",leaf,steel,m.root,unwrap=True)
    m.box("Touring front spring seat",(0,axle_y,.434),(.141,.117,.086),v.DARK,.012)
    for side in (-1,1):
        m.disc("Touring front kingpin",(side*.586,axle_y,.372),.036,.101,steel,False,16)
        m.disc("Touring front spindle",(side*.617,axle_y,.372),.032,.068,steel,True,16)
        m.disc("Touring front spring eye",(side*.499,axle_y,.351),.022,.083,steel,False,16).rotation_euler.x=math.pi/2
        for offset in (-.045,.045):
            m.box("Touring front shackle plate",(side*.500,axle_y+offset,.354),
                  (.055,.016,.079),steel,.008)
        atv_link(m,"Touring front radius rod",(side*.467,axle_y+.018,.349),
                 (side*.046,-.46,.397),.022,steel)
    m.box("Touring front radius joint",(0,-.46,.408),(.138,.090,.079),v.DARK,.012)


def jeep_spare_carrier(m):
    x, y, z = .341, 1.656, 1.03
    # The triangular carrier bridges the rear tub and the spare's inner face.
    triangle = [(-.124,-.103),(.124,-.103),(0,.133)]
    v.profile_loft("Spare carrier rear plate",[
        [(x+dx,depth,z+dz) for dx,dz in triangle] for depth in (1.435,1.479)
    ],m.paint,m.root,unwrap=True)
    for dx,dz in triangle:
        atv_link(m,"Spare carrier gusset",(x+dx*.79,1.467,z+dz*.79),
                 (x+dx*.55,1.612,z+dz*.55),.029,m.paint)
        m.disc("Spare carrier body bolt",(x+dx*.79,1.480,z+dz*.79),
               .016,.020,v.METAL,False,6).rotation_euler.x=math.pi/2
    m.box("Spare carrier lower brace",(x,1.499,.897),(.182,.138,.059),m.paint,.012)

    bpy.ops.mesh.primitive_torus_add(major_segments=48,minor_segments=16,
        major_radius=.264,minor_radius=.077,location=(x,y,z),rotation=(math.pi/2,0,0))
    tire = bpy.context.object
    tire.name = "Spare tire sidewalls"
    tire.parent = m.root
    tire.data.materials.append(v.RUBBER)
    for face in tire.data.polygons:
        face.use_smooth = True
    for index in range(18):
        angle = index*math.tau/18
        tread = m.box("Spare tire tread",(x+.333*math.sin(angle),y,z+.333*math.cos(angle)),
                     (.079,.127,.046),v.RUBBER,.011)
        tread.rotation_euler.y = angle
    for name,depth,radius,length,finish in (
        ("Spare wheel rim flange",y,.226,.139,m.paint),
        ("Spare wheel pressed centre",y+.074,.174,.022,m.paint),
        ("Spare wheel hub recess",y+.088,.069,.014,v.DARK),
    ):
        m.disc(name,(x,depth,z),radius,length,finish,False).rotation_euler.x=math.pi/2
    for index in range(3):
        angle = index*math.tau/3
        point = (x+.105*math.sin(angle),y+.096,z+.105*math.cos(angle))
        m.disc("Spare carrier retaining nut",point,.025,.023,v.METAL,False,6).rotation_euler.x=math.pi/2


def jeep_reserve_can(model):
    x = -.36
    paint = v.material("Olive pressed steel can", (.15,.169,.074), .18,.44)
    strap = v.material("Olive woven retaining strap", (.085,.076,.044), .0,.80)
    outline = [(-.138,-.159),(-.116,-.192),(.115,-.192),(.138,-.163),
               (.138,.125),(.108,.177),(.067,.193),(-.110,.193),(-.138,.16)]
    v.profile_loft("Reserve can pressed body", [
        [(x+dx*scale,y,.994+dz*scale) for dx,dz in outline]
        for y,scale in ((1.447,.88),(1.462,1),(1.521,1),(1.529,1.026),
                        (1.540,1.026),(1.548,1),(1.619,1),(1.634,.90))
    ],paint,model.root,unwrap=True)
    model.box("Reserve can carrier tray",(x,1.535,.800),(.304,.203,.033),model.paint,.010)
    model.box("Reserve can carrier lip",(x,1.638,.829),(.292,.030,.057),model.paint,.008)
    for side in (-1,1):
        model.box("Reserve can carrier side",(x+side*.146,1.541,.826),
                  (.024,.170,.054),model.paint,.008)
        for z in (.875,1.103):
            atv_link(model,"Reserve can pressed stiffener",(x+side*.099,1.633,z),
                     (x+side*.026,1.633,.989+(z-.989)*.23),.009,paint)
    for offset in (-.052,0,.052):
        for y in (1.480,1.585):
            model.box("Reserve can handle foot",(x+offset,y,1.193),(.024,.024,.044),paint,.007)
        model.box("Reserve can carry handle",(x+offset,1.533,1.216),(.024,.129,.027),paint,.009)
    model.disc("Reserve can cap neck",(x+.092,1.532,1.164),.033,.036,paint,False,24)
    model.disc("Reserve can cap",(x+.092,1.532,1.190),.036,.022,v.DARK,False,24)
    model.box("Reserve can strap guide",(x,1.448,1.197),(.072,.037,.053),model.paint,.008)
    v.profile_loft("Reserve can retaining strap", [
        [(x+dx,y+dy,z+dz) for dx,dy,dz in
         ((-.019,-oy,-oz),(.019,-oy,-oz),(.019,oy,oz),(-.019,oy,oz))]
        for y,z,oy,oz in ((1.638,.842,.004,0),(1.640,1.141,.004,0),
                          (1.625,1.221,.003,.003),(1.590,1.232,0,.004),
                          (1.487,1.232,0,.004),(1.453,1.215,.003,.003))
    ],strap,model.root,unwrap=True)
    model.box("Reserve can buckle frame",(x,1.647,1.062),(.060,.017,.041),v.DARK,.006)
    model.box("Reserve can buckle tongue",(x,1.656,1.062),(.042,.008,.010),v.METAL,.002)


def touring_upholstery(model):
    leather = v.material("Black grained leather upholstery", (.038,.031,.026), .0, .48)
    base = v.material("Painted bench seat base", (.035,.045,.039), .18, .52)

    def tufted_pad(label, y, z, width, length, thickness, backrest):
        rings = []
        # Diagonal channels converge into depressions at the diamond corners.
        for column in range(49):
            x = column / 48
            end_rounding = 1 - .09 * abs(2*x-1)**14
            top = []
            for row in range(25):
                along = row / 24
                fade = min(1, x*12, (1-x)*12, along*8, (1-along)*8)
                lines = [(.5+.5*math.cos(math.tau*(x*5+sign*along*1.6)))**5
                         for sign in (-1,1)]
                height = thickness + .014*math.sin(math.pi*along) - .018*fade*max(lines)
                top.append(((x-.5)*width, (along-.5)*length*end_rounding, height))
            section = [(top[0][0], top[0][1]+.018, 0), *top,
                       (top[0][0], top[-1][1]-.018, 0)]
            if backrest:
                rings.append([(x, y-height+.14*along, z+along)
                              for x,along,height in section])
            else:
                rings.append([(x,y+along,z+height) for x,along,height in section])
        v.profile_loft(label, rings, leather, model.root, unwrap=True)

    for y in (-.24,.67):
        model.box("Touring seat riser", (0,y+.031,.750), (1.0,.41,.098), base,.026)
        tufted_pad("Touring seat cushion",y,.782,1.034,.444,.133,False)
        tufted_pad("Touring seat backrest",y+.263,1.042,1.045,.410,.146,True)


def touring_rear_lantern(model):
    bracket = v.material("Painted lantern bracket",(.030,.035,.029),.25,.52)
    enamel = v.material("Black registration enamel",(.024,.026,.023),.18,.38)
    ivory = v.material("Ivory registration lettering",(.80,.75,.61),0,.41)
    x,y = -.455,1.51
    model.box("Rear lantern body bracket",(x,1.451,.837),(.112,.051,.137),bracket,.012)
    model.box("Rear lantern mounting arm",(x,1.510,.817),(.052,.109,.030),bracket,.008)
    for z in (.795,.889):
        bolt = model.disc("Rear lantern bracket screw",(x+.038,1.481,z),.009,.013,
                           model.brass,False,12)
        bolt.rotation_euler.x = math.pi/2
    v.profile_loft("Rear lantern turned brass reservoir", [
        [(x+radius*math.cos(angle),y+radius*math.sin(angle),z)
         for angle in (step*math.tau/32 for step in range(32))]
        for z,radius in ((.827,.041),(.836,.052),(.856,.053),
                         (.879,.038),(.892,.033))
    ],model.brass,model.root,unwrap=True)
    model.box("Rear lantern blackened case",(x,y,.947),(.118,.108,.125),bracket,.013)
    model.disc("Rear lantern chimney lip",(x,y,1.024),.036,.022,model.brass,False,24)
    model.disc("Rear lantern vent cap",(x,y,1.044),.026,.025,bracket,False,24)
    for name,depth,radius,thickness,finish in (
        ("Rear lantern red lens bezel",.057,.046,.023,model.brass),
        ("Rear lantern ruby glass",.072,.035,.018,model.red),
    ):
        disc = model.disc(name,(x,y+depth,.949),radius,thickness,finish,False,32)
        disc.rotation_euler.x = math.pi/2
    for px in (-.356,-.130):
        model.box("Rear registration hanger",(px,1.46,.708),(.023,.055,.167),bracket,.004)
    model.box("Rear enamel registration plate",(-.243,1.495,.689),(.293,.024,.098),enamel,.009)
    legend = v.text_obj("Touring registration characters","S 1913",(-.243,1.509,.688),
                        .055,ivory,root=model.root,flat=True)
    legend.location.x += (min(p[0] for p in legend.bound_box)+max(p[0] for p in legend.bound_box))*.5
    legend.location.z -= (min(p[1] for p in legend.bound_box)+max(p[1] for p in legend.bound_box))*.5
    legend.rotation_euler = (math.pi/2,0,math.pi)
    uv = legend.data.uv_layers.active or legend.data.uv_layers.new()
    for loop in legend.data.loops:
        point = legend.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (point.x/.293,point.y/.098)
    for px in (-.364,-.122):
        bolt = model.disc("Rear registration brass fastener",(px,1.510,.718),
                           .006,.009,model.brass,False,12)
        bolt.rotation_euler.x = math.pi/2


def jeep_cabin(model):
    canvas = v.material("Olive woven seat canvas", (.205,.185,.110), 0, .94)
    binding = v.material("Seat edge binding", (.132,.118,.071), 0, .91)
    for x in (-.34,.34):
        for side in (-1,1):
            rail_x = x + side*.142
            model.box("Jeep seat floor rail", (rail_x,.136,.731),
                      (.042,.414,.038), model.paint,.008)
            atv_link(model,"Jeep seat frame upright",(rail_x,.271,.737),
                     (rail_x,.357,1.147),.017,model.paint)
        model.box("Jeep seat steel pan", (x,.148,.766),(.370,.403,.043),model.paint,.018)
        model.box("Jeep front canvas cushion", (x,.141,.815),
                  (.384,.426,.100),canvas,.043)
        back = model.box("Jeep front canvas backrest", (x,.329,1.020),
                         (.366,.100,.315),canvas,.036)
        back.rotation_euler.x = -.20
        for edge in (-1,1):
            v.pipe("Jeep cushion edge piping", [
                (x+edge*.171,-.029,.827),(x+edge*.183,.012,.823),
                (x+edge*.183,.284,.823),(x+edge*.160,.334,.827),
            ], .0035,binding,model.root)
    for name,x,y,knob,lean in (
        ("Gearshift",-.013,-.092,.998,.086),
        ("Front axle selector",.064,-.112,.891,.049),
        ("Low range selector",.125,-.096,.864,.062),
    ):
        model.disc(name+" floor collar",(x,y,.724),.027,.023,model.paint,False,20)
        v.pipe(name+" bent steel lever", [
            (x,y,.727),(x,y,.779),(x-.009,y+lean*.57,knob-.047),
            (x-.012,y+lean,knob),
        ],.0085,v.DARK,model.root)
        model.box(name+" phenolic knob", (x-.012,y+lean,knob),
                  (.037,.037,.031),v.RUBBER,.014)


def classic(touring):
    m=Vehicle("Foord Modell T" if touring else "Willis Jip",(.058,.093,.058) if touring else (.22,.249,.109))
    m.box("Ladder chassis",(0,0,.49),(1.15,3.05,.17),v.DARK)
    hood_z=1.008 if touring else .96
    if touring:
        hood = []
        for y, width, shoulder, crown in (
            (-1.516,.289,1.161,1.244),(-1.466,.301,1.173,1.252),
            (-1.205,.317,1.174,1.254),(-.855,.350,1.173,1.249),
            (-.572,.377,1.167,1.237),
        ):
            contour = [(-.93,.781),(-1,.812),(-1,shoulder-.034),
                       (-.978,shoulder),(-.80,crown-.035),(-.46,crown-.009),
                       (0,crown),(.46,crown-.009),(.80,crown-.035),
                       (.978,shoulder),(1,shoulder-.034),(1,.812),(.93,.781)]
            hood.append([(x*width,y,z) for x,z in contour])
        v.profile_loft("Touring hood tapered steel shell",
                       list(interpolated_sections(hood,4)),m.paint,m.root,unwrap=True)
        for start,end in (
            ((0,-1.509,1.253),(0,-1.221,1.263)),
            ((0,-1.214,1.263),(0,-.856,1.258)),
            ((0,-.849,1.258),(0,-.575,1.246)),
        ):
            atv_link(m,"Touring hood rolled center hinge",start,end,.010,v.DARK)
        for side in (-1,1):
            # Two stand-offs support the pull handle above the side panel.
            a, b = -.947, -.838
            for y,x in ((a,.342),(b,.352)):
                atv_link(m,"Touring hood handle foot",(side*(x-.006),y,.885),
                         (side*(x+.022),y,.885),.010,m.brass)
            atv_link(m,"Touring hood lifting handle",(side*.364,a,.885),
                     (side*.374,b,.885),.008,m.brass)

    else:
        hood = []
        for y, width, shoulder, crown in (
            (-1.57,.465,1.109,1.148),(-1.54,.487,1.135,1.175),
            (-1.47,.509,1.160,1.195),(-1.32,.522,1.171,1.205),
            (-1.13,.533,1.177,1.209),(-.94,.546,1.182,1.211),
            (-.75,.559,1.190,1.215),(-.55,.569,1.191,1.217),
        ):
            contour=[(-.86,.735),(-1,.778),(-1,shoulder-.034),
                     (-.95,shoulder),(-.82,shoulder+.018),(-.56,crown-.006),
                     (0,crown),(.56,crown-.006),(.82,shoulder+.018),
                     (.95,shoulder),(1,shoulder-.034),(1,.778),(.86,.735)]
            hood.append([(x*width,y,z) for x,z in contour])
        v.profile_loft("Pressed tapered engine hood",list(interpolated_sections(hood,4)),
                       m.paint,m.root,unwrap=True)
    m.box("Radiator frame",(0,-1.56,hood_z),(.62 if touring else 1.14,.11,.52),m.brass if touring else m.paint)
    m.box("Radiator mesh",(0,-1.626,hood_z),(.48 if touring else .88,.024,.396),v.DARK)
    if touring:
        core_finish = v.material("Dark oxidized radiator lattice",(.080,.067,.042),.38,.51)
        for index in range(17):
            m.box("Radiator vertical core rib",((index-8)*.026,-1.642,hood_z),
                  (.008,.013,.375),core_finish,.001)
        for index in range(13):
            m.box("Radiator horizontal core rib",(0,-1.646,hood_z+(index-6)*.028),
                  (.432,.008,.007),core_finish,.001)
        for name, z, radius, depth in (
            ("Radiator filler neck",1.276,.028,.039),
            ("Radiator cap threaded skirt",1.304,.039,.020),
            ("Radiator cap crown",1.320,.032,.016),
        ):
            m.disc(name,(0,-1.567,z),radius,depth,m.brass,False,32)
        m.box("Radiator cap finger grip",(0,-1.567,1.329),(.086,.024,.016),m.brass,.006)
    else:
        for index in range(9):
            m.box("Radiator grille slat",((index-4)*.09,-1.645,hood_z),
                  (.031,.017,.383),m.paint)
    for side in (-1,1):
        m.lamp((side*(.455 if touring else .48),-1.56,hood_z+.17),.129 if touring else .102,m.brass if touring else m.paint)
        for y in (-1.24,1.30 if touring else .792):
            m.wheel(side,.66,y,.372 if touring else .356,.096 if touring else .195,"wood" if touring else "pressed_mud")
            if not touring:
                profiles=[]
                for offset, outer, crown in (
                    (-.479,.655,.718),(-.436,.718,.766),(-.342,.774,.803),
                    (-.221,.793,.822),(0,.793,.831),(.186,.788,.818),
                    (.321,.775,.781),(.432,.741,.694),(.513,.705,.566),
                ):
                    # The front wing curves into the sill, while the rear follows the open tub.
                    station = offset if y < 0 else -offset
                    inner=.474 if y < 0 else .525
                    profile = [(inner,crown+.015),(inner+.045,crown+.021),
                               (outer-.062,crown+.008),(outer-.024,crown),
                               (outer,crown-.023),(outer-.020,crown-.053),
                               (inner+.032,crown-.039),(inner,crown-.027)]
                    profiles.append([(side*x,y+station,z) for x,z in profile])
                v.profile_loft("Rolled wing edge and splash panel",
                               list(interpolated_sections(profiles,4)),m.paint,m.root,
                               unwrap=True)
        if touring:
            finish = v.material("Black fender enamel " + str(side),(.025,.027,.026),.14,.31)
            stations = [
                (-1.669,.620,.620,.114),(-1.591,.648,.723,.135),
                (-1.445,.660,.788,.151),(-1.240,.662,.813,.155),
                (-1.041,.659,.789,.154),(-.882,.650,.696,.155),
                (-.758,.648,.500,.164),(-.620,.647,.500,.167),
                (-.45,.647,.500,.167),(-.28,.647,.500,.167),(-.11,.647,.500,.167),
                (.06,.647,.500,.167),(.23,.647,.500,.167),(.40,.647,.500,.167),
                (.57,.647,.500,.167),(.70,.647,.500,.167),(.809,.650,.502,.159),
                (.924,.654,.656,.151),(1.095,.661,.782,.146),
                (1.289,.663,.812,.148),(1.495,.658,.791,.143),
                (1.675,.648,.716,.137),(1.759,.635,.613,.120),
            ]
            profiles = []
            for y, x, z, width in stations:
                pressed = .023 if y < -.78 or y > .83 else .006
                profile = [(-1,-pressed),(-.91,0),(-.62,.009),(.56,.007),
                           (.89,-pressed*.26),(1,-pressed),
                           (.87,-pressed-.018),(-.89,-pressed-.018)]
                profiles.append([(side*(x+width*offset),y,z+dz) for offset,dz in profile])
            v.profile_loft("Pressed touring fenders and running board",
                           list(interpolated_sections(profiles,4)),finish,m.root,unwrap=True)
            for x in (.551,.614,.677,.740):
                m.box("Running board grip rib",(side*x,.016,.512),(.025,1.25,.011),v.DARK,.003)
            for y in (-.55,.55):
                m.box("Running board support",(side*.547,y,.455),(.456,.062,.059),v.DARK)
        else:
            m.box("Running board",(side*.61,-.20,.47),(.39,1.06,.083),v.DARK)
        for y in (-.03,.82):
            m.box("Open tub side",(side*.559,y,.78),(.104,.86,.37),m.paint,.05)
    if touring:
        touring_upholstery(m)
    m.box("Floor pan",(0,.36,.62),(1.10,1.93,.19),m.paint)
    m.box("Rear tub",(0,1.34,.83),(1.18,.22,.48),m.paint,.062)
    m.box("Dashboard",(0,-.52,1.03),(1.15,.095,.34),m.wood if touring else m.paint)
    transparent=v.material("Clear windscreen",(.34,.48,.54),.0,.24)
    next(n for n in transparent.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.21
    if touring:
        screen_frame = v.material("Windscreen satin steel",(.075,.079,.081),.72,.34)
        for side in (-1, 1):
            m.box("Windscreen upright",(side*.551,-.55,1.456),(.038,.041,.59),screen_frame)
            m.box("Windscreen hinge knuckle",(side*.566,-.545,1.427),(.046,.060,.047),screen_frame,.010)
            m.disc("Windscreen hinge pin",(side*.594,-.545,1.427),.014,.016,m.brass,segments=12)
            m.box("Scuttle lantern bracket",(side*.554,-.58,1.189),(.128,.061,.041),screen_frame,.009)
            m.box("Scuttle lantern case",(side*.603,-.588,1.24),(.088,.091,.099),screen_frame,.012)
            m.box("Scuttle lantern glass",(side*.603,-.637,1.241),(.061,.015,.065),v.HEADLAMP,.005)
            m.disc("Scuttle lantern chimney",(side*.603,-.586,1.298),.032,.029,screen_frame,False,16)
        m.box("Windscreen top rail",(0,-.55,1.750),(1.14,.043,.039),screen_frame)
        m.box("Windscreen hinge rail",(0,-.55,1.427),(1.11,.042,.032),screen_frame)
        m.box("Windscreen lower sill",(0,-.55,1.196),(1.12,.044,.032),screen_frame)
        m.box("Upper windscreen glass",(0,-.550,1.588),(1.075,.012,.293),transparent,.003)
        m.box("Lower windscreen glass",(0,-.550,1.312),(1.075,.012,.212),transparent,.003)
    else:
        seal = v.material("Windscreen glazing rubber",(.024,.031,.023),0,.76)
        for x in (-.55,0,.55):
            m.box("Windscreen upright",(x,-.55,1.48),(.037,.045,.55),m.paint,.010)
        m.box("Windscreen top rail",(0,-.55,1.75),(1.132,.05,.049),m.paint,.013)
        m.box("Windscreen lower sill",(0,-.55,1.205),(1.132,.05,.047),m.paint,.012)
        for side in (-1,1):
            x = side*.275
            m.box("Split windscreen glass",(x,-.55,1.477),(.522,.014,.512),transparent,.006)
            for offset in (-.255,.255):
                m.box("Windscreen vertical glazing seal",(x+offset,-.560,1.477),
                      (.011,.010,.490),seal,.003)
            for z in (1.226,1.728):
                m.box("Windscreen horizontal glazing seal",(x,-.560,z),
                      (.521,.010,.011),seal,.003)
            spindle = m.disc("Windscreen wiper spindle",(x,-.579,1.743),
                             .016,.021,v.METAL,False,16)
            spindle.rotation_euler.x = math.pi/2
            arm = m.box("Windscreen wiper arm",(x-.048,-.589,1.623),
                        (.014,.016,.259),v.DARK,.004)
            arm.rotation_euler.y = .38
            blade = m.box("Windscreen wiper blade",(x-.096,-.575,1.503),
                          (.018,.020,.222),seal,.005)
            blade.rotation_euler.y = .19
    wheel_x, wheel_y, wheel_z = (-.28, -.46, 1.27) if touring else (.34, -.25, 1.21)
    wheel = [(wheel_x+.18*math.cos(angle), wheel_y-.063*math.sin(angle),
              wheel_z+.169*math.sin(angle))
             for angle in (a*math.tau/28 for a in range(29))]
    v.pipe("Steering wheel rim",wheel,.015,m.wood if touring else v.DARK,m.root)
    from build_camping_models import unwrap_body

    bpy.ops.object.select_all(action="DESELECT")
    steering_rim = bpy.data.objects["Steering wheel rim"]
    steering_rim.select_set(True)
    bpy.context.view_layer.objects.active = steering_rim
    bpy.ops.object.convert(target="MESH")
    unwrap_body(bpy.context.object)
    if touring:
        m.box("Steering wheel crossbar",(-.28,-.462,1.27),(.35,.023,.024),v.DARK)
    else:
        hub = (wheel_x, wheel_y, wheel_z)
        atv_link(m, "Jeep steering column", (wheel_x,-.535,.924), hub, .019, v.DARK)
        cap = m.disc("Steering wheel horn cap", hub, .039, .030, v.DARK, False, 24)
        cap.rotation_euler.x = 1.93
        for spoke in range(3):
            angle = math.pi/2 + spoke * math.tau/3
            end = (wheel_x+.168*math.cos(angle), wheel_y-.059*math.sin(angle),
                   wheel_z+.158*math.sin(angle))
            atv_link(m, "Steering wheel spoke", hub, end, .009, v.DARK)
    m.box("Front bumper",(0,-1.681,.55),(1.32,.128,.116),v.DARK)
    if not touring:
        jeep_cabin(m)
        # Curve end caps need their own UV islands after conversion.
        for part in m.root.children:
            if part.type != "CURVE" or not part.name.startswith((
                    "Jeep cushion edge piping", "Gearshift bent",
                    "Front axle selector bent", "Low range selector bent")):
                continue
            bpy.ops.object.select_all(action="DESELECT")
            part.select_set(True)
            bpy.context.view_layer.objects.active = part
            bpy.ops.object.convert(target="MESH")
            unwrap_body(bpy.context.object)
        jeep_axles(m)
        jeep_spare_carrier(m)
        jeep_reserve_can(m)
    else:
        touring_front_axle(m)
        touring_rear_lantern(m)
        for index in range(3):
            m.box("Folded canvas roof",(0,1.31+index*.077,1.16-index*.029),(1.21-index*.027,.19,.12),v.DARK,.039)
    m.output("foord_t" if touring else "willis_jip")


def atv_link(m,label,start,end,radius,finish):
    from mathutils import Vector
    a,b=Vector(start),Vector(end)
    obj=m.disc(label,(a+b)*.5,radius,(b-a).length,finish,False,16)
    obj.rotation_euler=(b-a).to_track_quat("Z","Y").to_euler()

def atv_coilover(m,label,lower,upper,steel,springs):
    from mathutils import Vector

    travel=upper-lower
    axis=travel.normalized()
    normal=axis.cross(Vector((0,1,0))).normalized()
    tangent=axis.cross(normal)
    atv_link(m,label+" damper body",lower+travel*.22,upper,.030,v.DARK)
    atv_link(m,label+" damper rod",lower,lower+travel*.35,.016,v.METAL)
    for along in (.20,.84):
        anchor=lower+travel*along
        atv_link(m,label+" spring seat",anchor-axis*.010,anchor+axis*.010,.052,steel)
    rings=[]
    for sample in range(73):
        t=sample/72
        angle=t*math.tau*6
        radial=math.cos(angle)*normal+math.sin(angle)*tangent
        helix=lower+travel*(.225+.59*t)+radial*.043
        rings.append([tuple(helix+.008*(math.cos(k*math.tau/8)*radial+
                                        math.sin(k*math.tau/8)*axis))
                      for k in range(8)])
    v.profile_loft(label+" coil spring",rings,springs,m.root,unwrap=True)


def atv_front_suspension(m):
    from mathutils import Vector

    steel=v.material("ATV suspension enamel",(.105,.118,.112),.34,.40)
    springs=v.material("ATV powder coat spring",(.53,.57,.53),.25,.48)

    for side in (-1,1):
        hub=Vector((side*.382,-.66,.301))
        ball_low=hub+Vector((0,0,-.091))
        ball_high=hub+Vector((0,0,.112))
        for ball,height,label in ((ball_low,.241,"lower"),(ball_high,.405,"upper")):
            for y in (-.793,-.516):
                inner=(side*.205,y,height)
                atv_link(m,f"Front suspension {label} control arm",inner,ball,
                     .023 if label=="lower" else .019,steel)
                m.box("Front suspension chassis tab",(side*.223,y,height),
                      (.093,.063,.078),v.DARK,.009)
        atv_link(m,"Front suspension upright",ball_low,ball_high,.041,steel)
        atv_link(m,"Front suspension drive axle",(side*.12,-.66,.301),hub,.026,v.METAL)
        atv_link(m,"Front suspension tie rod",(side*.134,-.794,.333),
             hub+Vector((0,-.078,.035)),.015,v.METAL)
        atv_link(m,"Front suspension steering arm",hub,hub+Vector((0,-.078,.035)),.029,steel)

        lower=Vector((side*.339,-.675,.242))
        upper=Vector((side*.231,-.631,.574))
        m.box("Front suspension upper damper bracket",(side*.225,-.631,.535),
              (.115,.112,.100),steel,.013)
        atv_coilover(m,"Front suspension",lower,upper,steel,springs)


def atv_rear_suspension(m):
    from mathutils import Vector

    steel=v.material("Rear suspension charcoal steel",(.091,.103,.096),.37,.42)
    cast=v.material("Rear differential cast alloy",(.26,.28,.266),.69,.42)
    springs=v.material("Rear coil powder coat",(.50,.54,.51),.30,.42)

    m.box("Rear suspension forward crossmember",(0,.418,.359),(.505,.083,.158),steel,.014)
    atv_link(m,"Rear suspension aft crossmember",(-.227,.824,.427),
             (.227,.824,.427),.034,steel)
    for side in (-1,1):
        m.box("Rear suspension aft pivot tower",(side*.207,.805,.353),
              (.054,.094,.170),steel,.010)
        m.box("Rear suspension frame rail",(side*.118,.601,.494),(.083,.531,.209),v.DARK,.013)
        carrier_x=side*.350
        hub=Vector((carrier_x,.68,.324))
        for kind,height in (("lower",.247),("upper",.397)):
            knuckle=(carrier_x,.68,height)
            radius=.024 if kind=="lower" else .019
            for y in (.450,.807):
                pivot=(side*.203,y,height+.014)
                atv_link(m,f"Rear suspension {kind} control arm",pivot,knuckle,radius,steel)
                m.box("Rear suspension bushing bracket",pivot,(.082,.064,.073),v.DARK,.009)
        atv_link(m,"Rear suspension hub carrier",(carrier_x,.68,.234),
                 (carrier_x,.68,.416),.028,cast)
        m.disc("Rear axle stub",(side*.375,.68,.324),.035,.051,cast,segments=20)
        atv_link(m,"Rear suspension half shaft",(side*.093,.68,.331),hub+Vector((side*.008,0,0)),.018,v.METAL)
        for x in (.127,.320):
            for segment in range(3):
                m.disc("Rear suspension CV boot",(side*(x+segment*.013),.68,.328),
                       .027-segment*.002,.010,v.RUBBER,segments=16)
        m.box("Rear suspension upper damper tab",(side*.242,.735,.573),
              (.103,.115,.118),steel,.012)
        lower=Vector((side*.309,.705,.239))
        upper=Vector((side*.241,.735,.593))
        atv_coilover(m,"Rear suspension",lower,upper,steel,springs)

    housing=[]
    for x,radius,depth in ((-.137,.056,.069),(-.088,.101,.098),(-.028,.116,.111),
                          (.040,.112,.103),(.094,.088,.085),(.137,.055,.064)):
        housing.append([(x,.68+depth*math.cos(step*math.tau/24),
                         .331+radius*math.sin(step*math.tau/24)) for step in range(24)])
    v.profile_loft("Rear suspension cast differential housing",housing,cast,m.root,unwrap=True)
    atv_link(m,"Rear suspension propeller shaft",(0,.601,.332),(.035,.21,.418),.024,v.METAL)
    m.box("Rear suspension differential mount",(0,.700,.449),(.186,.205,.069),steel,.010)


def atv_controls(model):
    rubber = v.material("Textured grip rubber",(.042,.039,.037),0,.76)
    alloy = v.material("Cast brake lever alloy",(.36,.39,.39),.72,.38)
    for side in (-1,1):
        rings = []
        for index in range(21):
            x = .324+index*.007
            y = -.38+(x-.23)*(.10/.23)
            z = 1.13+(x-.23)*(.01/.23)
            radius = .034 if index in (0,1,19,20) else .030 + .0025*(index%2)
            rings.append([(side*(x-.399*radius*math.cos(step*math.tau/24)),
                           y+.917*radius*math.cos(step*math.tau/24),
                           z+radius*math.sin(step*math.tau/24))
                          for step in range(24)])
        v.profile_loft("ATV control grip",rings,rubber,model.root,unwrap=True)
        model.box("ATV control lever clamp",(side*.305,-.348,1.135),
                  (.052,.077,.071),v.DARK,.013)
        lever = []
        for x,y,z,height,depth in (
            (.303,-.374,1.154,.013,.011),(.331,-.403,1.152,.012,.010),
            (.369,-.425,1.149,.010,.008),(.412,-.432,1.146,.008,.007),
            (.451,-.423,1.145,.009,.009),(.466,-.418,1.145,.006,.006),
        ):
            lever.append([(side*x,y+dy,z+dz) for dy,dz in (
                (-depth,0),(-depth*.7,-height),(depth*.7,-height),
                (depth,0),(depth*.7,height),(-depth*.7,height)
            )])
        v.profile_loft("ATV control brake lever",lever,alloy,model.root,unwrap=True)
        model.disc("ATV control pivot screw",(side*.306,-.370,1.172),
                   .010,.010,alloy,False,12)
        atv_link(model,"ATV control hand guard mount",(side*.458,-.281,1.14),
                 (side*.493,-.464,1.151),.014,alloy)
    model.box("ATV control throttle housing",(.287,-.326,1.112),(.060,.067,.053),v.DARK,.011)
    paddle = model.box("ATV control throttle paddle",(.301,-.277,1.083),
                       (.056,.062,.025),rubber,.008)
    paddle.rotation_euler.x = -.52
    model.box("ATV control switch housing",(-.279,-.333,1.125),(.063,.082,.067),v.DARK,.012)
    model.box("ATV control stop switch",(-.281,-.300,1.143),(.031,.024,.021),model.red,.006)
    model.box("ATV control display pod",(0,-.441,1.063),(.219,.156,.064),v.DARK,.021)
    display = model.box("ATV control display lens",(0,-.432,1.099),
                        (.165,.104,.015),model.window,.008)
    display.rotation_euler.x = -.10


def atv_winch(model):
    steel = v.material("Winch roller zinc steel",(.39,.42,.45),.70,.30)
    housing = v.material("Winch powder-coat steel",(.031,.035,.037),.33,.55)
    strap = v.material("Red winch handling strap",(.53,.037,.020),0,.87)
    model.box("Winch mounting cradle",(0,-.887,.416),(.302,.195,.037),housing,.010)
    model.box("Winch motor housing",(.087,-.908,.479),(.112,.147,.122),housing,.020)
    model.box("Winch gearbox housing",(-.091,-.908,.479),(.099,.156,.132),housing,.016)
    model.disc("Winch cable drum",(0,-.911,.479),.045,.111,steel,True,28)
    for x in (-.060,.060):
        model.disc("Winch drum flange",(x,-.911,.479),.054,.015,housing,True,28)
    for z in (.440,.518):
        model.box("Winch fairlead frame rail",(0,-.991,z),(.198,.024,.021),housing,.006)
        model.disc("Winch horizontal fairlead roller",(0,-1.020,z),.015,.169,steel,True,24)
    for side in (-1,1):
        x = side*.103
        model.box("Winch fairlead frame ear",(x,-.999,.479),(.035,.044,.099),housing,.009)
        model.disc("Winch vertical fairlead roller",(x,-1.025,.479),.016,.072,steel,False,24)
        bolt = model.disc("Winch fairlead bolt",(side*.110,-1.035,.518),.008,.012,
                          steel,False,6)
        bolt.rotation_euler.x = math.pi/2
    v.pipe("Winch cable",[(.021,-.932,.482),(.018,-1.018,.478),
                         (.016,-1.071,.470),(.016,-1.082,.453)],.0045,v.DARK,model.root)
    v.pipe("Winch stowed hook",[
        (.016,-1.082,.455),(.016,-1.096,.431),(.016,-1.077,.415),
        (.016,-1.051,.419),(.016,-1.051,.439),(.016,-1.064,.444),
    ],.008,steel,model.root)
    atv_link(model,"Winch hook safety latch",(.016,-1.064,.444),
             (.016,-1.087,.443),.0035,housing)
    v.profile_loft("Winch red handling strap", [
        [(x,y+offset,z) for x,offset in ((.003,-.002),(.028,-.002),
                                       (.028,.002),(.003,.002))]
        for y,z in ((-1.071,.419),(-1.087,.390),(-1.078,.360),(-1.061,.342))
    ],strap,model.root,unwrap=True)


def atv():
    m=Vehicle("Viarello Huntsman 350 Pro 4x4",(.18,.193,.19))
    m.box("Tubular underframe",(0,-.055,.405),(.76,.899,.31),v.DARK)
    m.box("Front suspension cradle",(0,-.663,.371),(.473,.435,.242),v.DARK)
    atv_front_suspension(m)
    atv_rear_suspension(m)
    m.box("Engine block",(0,-.04,.55),(.39,.54,.35),v.METAL)
    m.box("Padded two-up seat",(0,.37,.87),(.45,.94,.18),v.DARK,.079)
    backrest_vinyl = v.material("Grained passenger backrest vinyl",(.026,.030,.029),0,.64)
    bracket_finish = v.material("Powder coated backrest brackets",(.061,.070,.067),.26,.43)
    m.box("Passenger backrest cushion",(0,.747,1.111),(.43,.147,.31),backrest_vinyl,.065)
    m.box("Passenger backrest molded backing",(0,.821,1.111),(.362,.039,.249),v.DARK,.027)
    for side in (-1,1):
        x = side*.139
        m.box("Backrest rack saddle",(x,.855,.936),(.089,.075,.023),bracket_finish,.004)
        atv_link(m,"Backrest support upright",(x,.855,.941),(x,.861,1.177),.016,bracket_finish)
        m.box("Backrest upper mounting tab",(x,.849,1.164),(.067,.029,.064),bracket_finish,.009)
        for z in (1.145,1.181):
            bolt = m.disc("Backrest tab fastener",(x,.867,z),.008,.008,v.METAL,False,6)
            bolt.rotation_euler.x = math.pi/2
        for offset in (-.028,.028):
            m.disc("Backrest rack saddle bolt",(x+offset,.855,.950),.010,.009,v.METAL,False,6)
    m.box("Front console",(0,-.46,.86),(.59,.67,.38),bevel=.11)
    plastic = v.material("Satin charcoal body plastic",(.073,.086,.084),0,.46)
    for side in (-1,1):
        for y in (-.66,.68):
            m.wheel(side,.487,y,.298,.207,"mud")
            # The inner edge rises into the centre body while the lip turns down.
            direction = -1 if y < 0 else 1
            profiles = []
            for offset, outer, crown in (
                (-.415,.439,.440),(-.356,.537,.510),(-.270,.584,.615),
                (-.155,.619,.680),(0,.642,.711),(.150,.631,.701),
                (.256,.604,.649),(.340,.556,.554),(.384,.480,.498),
            ):
                z = crown
                lip = .046 if -.35 < offset < .34 else .021
                inner = .251 + .055*abs(offset)/.415
                span = outer-inner
                profile = [(inner,z+.035),(inner+.24*span,z+.052),
                           (inner+.63*span,z+.022),(outer-.024,z),
                           (outer,z-lip),(outer-.018,z-lip-.022),
                           (inner+.14*span,z-.022),(inner,z+.016)]
                profiles.append([(side*x,y+direction*offset,height) for x,height in profile])
            v.profile_loft("Molded ATV wheel arch",list(interpolated_sections(profiles,4)),
                           plastic,m.root,unwrap=True)
        board_sections = [
            [(side*x,y,z+rise) for x,z in (
                (.224,.373),(.247,.423),(.486,.423),(.515,.445),
                (.533,.419),(.517,.372),(.485,.364),(.234,.364),
            )]
            for y,rise in ((-.36,.037),(-.30,0),(-.22,0),(.23,0),(.31,0),(.37,.037))
        ]
        v.profile_loft("Molded footboard",list(interpolated_sections(board_sections,4)),
                       plastic,m.root,unwrap=True)
        for y in (-.23,-.145,-.06,.025,.11,.195,.28):
            m.box("Raised footboard traction rib",(side*.383,y,.429),(.226,.035,.025),v.DARK,.008)
        m.lamp((side*.218,-.789,.79),.092)
        v.pipe("Handlebar",[(0,-.38,1.02),(side*.23,-.38,1.13),(side*.46,-.28,1.14)],.026,v.DARK,m.root)
        m.box("ATV control hand guard",(side*.408,-.479,1.151),(.204,.057,.077),m.paint)
    atv_controls(m)
    for side in (-1,1):
        m.box("Rear rack and mudguard mount",(side*.28,.73,.752),(.118,.26,.282),v.DARK,.03)
    m.box("Rear lamp carrier",(0,.854,.790),(.638,.074,.110),v.DARK,.018)
    tail_lens = v.material("Glossy dark red tail lens",(.45,.018,.023),.03,.22)
    tail_optic = v.material("Red tail lamp optical strip",(.73,.035,.038),.02,.29)
    for side in (-1,1):
        x = side*.235
        m.box("Rear lamp sealed housing",(x,.907,.790),(.177,.065,.093),v.DARK,.021)
        m.box("Rear lamp red lens",(x,.942,.796),(.148,.022,.059),tail_lens,.013)
        m.box("Rear lamp optical strip",(x,.953,.801),(.109,.006,.010),tail_optic,.002)
        m.box("Rear indicator amber lens",(side*.309,.941,.782),
              (.031,.020,.022),m.orange,.006)
    for y,z in ((-.69,.998),(.925,.905)):
        for side in (-1,1):
            m.box("Rack perimeter",(side*.377,y,z),(.047,.43,.045),v.DARK)
        for offset in (-.19,-.067,.067,.19):
            m.box("Rack crossbar",(0,y+offset,z),(.77,.042,.044),v.DARK)
    v.pipe("Front protection hoop",[(-.39,-.77,.49),(-.39,-.94,.60),(.39,-.94,.60),(.39,-.77,.49)],.043,v.DARK,m.root)
    atv_winch(m)
    from build_camping_models import unwrap_body

    pipes = [obj for obj in m.root.children if obj.type == "CURVE"]
    for pipe in pipes:
        bpy.ops.object.select_all(action="DESELECT")
        pipe.select_set(True)
        bpy.context.view_layer.objects.active = pipe
        bpy.ops.object.convert(target="MESH")
        unwrap_body(bpy.context.object)
    m.output("viarello_huntsman")


def interpolated_sections(stations, samples):
    """Sample a spline through matching cross-section points."""
    from mathutils import Vector

    rings = [[Vector(point) for point in ring] for ring in stations]
    for index, (start, end) in enumerate(zip(rings, rings[1:])):
        previous = rings[max(0,index-1)]
        following = rings[min(len(rings)-1,index+2)]
        for sample in range(samples):
            t = sample / samples
            yield [tuple(.5*((2*b) + (-a+c)*t +
                              (2*a-5*b+4*c-d)*t*t + (-a+3*b-3*c+d)*t*t*t))
                   for a,b,c,d in zip(previous,start,end,following)]
    yield stations[-1]


def coupe_shell(m, name, profiles, is_cabin=False):
    sections = []
    for y, width, bottom, shoulder, centre in profiles:
        if is_cabin:
            outline = [(.99,bottom),(.94,bottom+.025),(.79,shoulder-.039),
                       (.66,shoulder),(.46,centre-.013),(.24,centre-.002),(0,centre)]
        else:
            outline = [(.78,bottom),(.92,bottom+.024),(.99,bottom+.085),(1.0,shoulder-.13),
                       (.97,shoulder-.048),(.89,shoulder),(.74,shoulder+.016),
                       (.54,.6*centre+.4*shoulder),(.31,centre+.007),(0,centre)]
        sections.append([(factor*width,y,z) for factor,z in outline] +
                        [(-factor*width,y,z) for factor,z in reversed(outline[:-1])])
    return v.profile_loft(name,list(interpolated_sections(sections,5)),
                          m.window if is_cabin else m.paint,m.root,unwrap=True)


def turbo_spoiler(m):
    tray=[]
    for y,width,lower,top in (
        (1.225,.49,.801,.855),(1.28,.55,.797,.873),(1.38,.602,.799,.901),
        (1.54,.663,.797,.920),(1.70,.727,.803,.935),(1.84,.737,.809,.937),
        (1.91,.713,.813,.926),(1.94,.665,.820,.915),
    ):
        outline=[(-.86,lower),(-1,lower+.027),(-1,top-.026),(-.96,top),
                 (-.79,top-.023),(0,top-.034),(.79,top-.023),(.96,top),
                 (1,top-.026),(1,lower+.027),(.86,lower)]
        tray.append([(x*width,y,z) for x,z in outline])
    v.profile_loft("Turbo painted spoiler tray",list(interpolated_sections(tray,3)),
                   m.paint,m.root,unwrap=True)

    left=[(-.523,1.312,.878),(-.583,1.397,.903),(-.632,1.50,.926),
          (-.695,1.66,.951),(-.713,1.79,.970),(-.699,1.875,.981),
          (-.653,1.935,.992),(-.559,1.959,.994)]
    perimeter=left+[(0,1.965,.995)]+[(-x,y,z) for x,y,z in reversed(left)]
    lip=[]
    for index,(x,y,z) in enumerate(perimeter):
        ax,ay,_=perimeter[max(0,index-1)]
        bx,by,_=perimeter[min(index+1,len(perimeter)-1)]
        dx,dy=bx-ax,by-ay
        length=math.hypot(dx,dy)
        edge=min(index,len(perimeter)-1-index)
        taper=min(1.0,.38+edge*.30)
        lip.append([(x+dy/length*u*taper,y-dx/length*u*taper,z+h*taper)
                    for u,h in ((-.058,-.065),(-.050,-.017),(-.029,.025),
                                (.031,.025),(.062,.005),(.061,-.036),(.026,-.074))])
    v.profile_loft("Turbo swept rubber spoiler rim",list(interpolated_sections(lip,3)),
                   v.RUBBER,m.root,unwrap=True)

    panel=m.box("Turbo engine grille recess",(0,1.457,.900),
                (1.045,.305,.031),v.RUBBER,.009)
    panel.rotation_euler.x=.15
    for index in range(9):
        y=1.327+index*.031
        m.box("Turbo engine grille louvre",(0,y,.918+(y-1.457)*.15),
              (1.01,.018,.016),v.DARK,.004)


def continentale_grille(m):
    import bmesh
    from build_camping_models import unwrap_body

    def contour(half_width,half_height,radius):
        points=[]
        for quadrant in range(4):
            corner=(math.cos((quadrant+.5)*math.pi/2),math.sin((quadrant+.5)*math.pi/2))
            for step in range(7):
                angle=(quadrant+step/6)*math.pi/2
                x=math.copysign(half_width-radius,corner[0])+radius*math.cos(angle)
                z=math.copysign(half_height-radius,corner[1])+radius*math.sin(angle)
                points.append((x*(.96+.04*z/half_height),z))
        return points

    def position(x,z,depth):
        return (x,-2.490+.107*x*x+depth,.601+z)

    aperture=contour(.441,.137,.060)
    outer=contour(.504,.176,.083)
    housing=[
        [position(x,z,.032) for x,z in outer],
        [(x*.99,-2.391,.599+z*.94) for x,z in outer],
        [(x*.94,-2.288,.580+z*.66) for x,z in outer],
        [(x*.91,-2.166,.558+z*.55) for x,z in outer],
    ]
    v.profile_loft("Grille sculpted body surround",housing,m.paint,m.root,unwrap=True)

    # Closed chrome ring, with rounded corners and a shallow step at the aperture.
    rings=[
        [position(x,z,.029) for x,z in outer],
        [position(x*.99,z*.986,.005) for x,z in outer],
        [position(x*1.05,z*1.11,-.009) for x,z in aperture],
        [position(x,z,.002) for x,z in aperture],
        [position(x,z,.038) for x,z in aperture],
    ]
    count=len(aperture)
    faces=[]
    for row in range(len(rings)):
        current=row*count
        following=((row+1)%len(rings))*count
        for index in range(count):
            next_index=(index+1)%count
            faces.append((current+index,current+next_index,following+next_index,following+index))
    mesh=bpy.data.meshes.new("Grille chrome surround")
    mesh.from_pydata([point for ring in rings for point in ring],[],faces)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(v.METAL)
    surround=bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(surround)
    surround.parent=m.root
    for face in mesh.polygons:
        face.use_smooth=True
    unwrap_body(surround)
    backing=contour(.446,.141,.064)
    v.profile_loft("Grille recessed radiator backing",
                   [[position(x,z,depth) for x,z in backing] for depth in (.028,.052)],
                   v.RUBBER,m.root,unwrap=True)

    # Clip each diagonal to the actual aperture, including its rounded corners.
    lattice=contour(.446,.142,.065)
    for direction in (-1,1):
        slope=direction*.90
        for index in range(-9,10):
            intercept=index*.053
            hits=[]
            for (ax,az),(bx,bz) in zip(lattice,lattice[1:]+lattice[:1]):
                da=az-slope*ax-intercept
                db=bz-slope*bx-intercept
                if (da <= 0 < db) or (db <= 0 < da):
                    hits.append(ax+(bx-ax)*da/(da-db))
            if len(hits)!=2:
                continue
            left,right=sorted(hits)
            station=[]
            depth=.014+direction*.003
            for sample in range(5):
                x=left+(right-left)*sample/4
                z=slope*x+intercept
                station.append([position(x+slope*across,z-across,depth+offset)
                                for across,offset in ((-.005,-.004),(.005,-.004),
                                                      (.005,.004),(-.005,.004))])
            v.profile_loft("Grille clipped diamond bar",station,v.METAL,m.root,unwrap=True)


def continentale_lower_intakes(model):
    dark_mesh = v.material("Lower grille charcoal lattice",(.112,.118,.123),.53,.39)
    # The leading edge rolls back where the bumper wraps around the front wheels.
    def face_y(x):
        return -2.498+.092*x*x

    v.profile_loft("Front bumper", [
        [(x,face_y(x)+dy,z) for dy,z in (
            (.214,.330),(.047,.285),(.017,.308),(.009,.405),
            (.045,.457),(.205,.464),
        )] for x in (-.897,-.861,-.738,-.514,0,.514,.738,.861,.897)
    ],model.paint,model.root,unwrap=True)

    for center,half_width,height in ((-.647,.191,.072),(0,.370,.086),(.647,.191,.072)):
        edge = [(-half_width+.027,-height*.5),(half_width-.027,-height*.5),
                (half_width,-height*.15),(half_width-.012,height*.25),
                (half_width-.040,height*.5),(-half_width+.026,height*.5),
                (-half_width,height*.18),(-half_width,-height*.25)]

        def position(x,z,depth):
            # Fit each grille to the bumper tangent so the bars seat evenly.
            return (center+x,face_y(center)+.184*center*x+depth,.360+z)

        v.profile_loft("Lower intake satin bezel", [
            [position(x,z,depth) for x,z in edge]
            for depth in (.039,-.008)
        ],v.METAL,model.root,unwrap=True)
        inlet = [(x*.955,z*.80) for x,z in edge]
        v.profile_loft("Lower intake dark backing", [
            [position(x,z,depth) for x,z in inlet]
            for depth in (-.003,-.017)
        ],v.DARK,model.root,unwrap=True)
        for direction in (-1,1):
            slope = direction*.76
            for index in range(-10,11):
                intercept = index*.031
                hits = []
                for (ax,az),(bx,bz) in zip(inlet,inlet[1:]+inlet[:1]):
                    da, db = az-slope*ax-intercept, bz-slope*bx-intercept
                    if (da <= 0 < db) or (db <= 0 < da):
                        hits.append(ax+(bx-ax)*da/(da-db))
                if len(hits)!=2:
                    continue
                left,right = sorted(hits)
                # Keep the bar end caps inside the perimeter of the backing.
                inset = min(.0025, (right-left)*.15)
                left += inset
                right -= inset
                depth = -.025-direction*.002
                v.profile_loft("Lower intake clipped diamond bar", [
                    [position(x+slope*across,slope*x+intercept-across,depth+offset)
                     for across,offset in ((-.0017,-.002),(.0017,-.002),(.0017,.014),(-.0017,.014))]
                    for x in (left,(left+right)*.5,right)
                ],dark_mesh,model.root,unwrap=True)


def continentale_rear_lamps(model, body):
    smoked = v.material("Smoked ruby lamp edge",(.16,.008,.016),.16,.27)
    optic = v.material("Satin red reflector facets",(.43,.025,.038),.22,.31)
    clear = v.material("Pale reverse lamp optic",(.62,.67,.67),.15,.22)

    def skin(side,x,z):
        hit, point, _, _ = body.ray_cast((side*x,3.0,z),(0,-1,0))
        if not hit:
            raise ValueError(f"Rear lamp misses shell at x={x:.3f}, z={z:.3f}")
        return point.y

    def lamp_section(side, label, center, size, stations, finish):
        rings=[]
        for scale,depth in stations:
            ring=[]
            for step in range(32):
                angle=step*math.tau/32
                u,w=math.cos(angle),math.sin(angle)
                x=center[0]+size[0]*scale*u
                z=center[1]+scale*(size[1]*w+.025*u)
                ring.append((side*x,skin(side,x,z)+depth,z))
            rings.append(ring)
        return v.profile_loft(label,rings,finish,model.root,unwrap=True)

    for side in (-1,1):
        lamp_section(side,"Rear lamp seal",(.670,.665),(.192,.078),
                     [(1,-.027),(1,-.006),(.987,.010),(.96,.012)],v.DARK)
        lamp_section(side,"Rear lamp smoked rim",(.670,.665),(.184,.072),
                     [(1,-.007),(.995,.016),(.93,.025)],smoked)
        lens = lamp_section(side,"Rear lamp curved ruby lens",(.670,.665),(.174,.065),
                     [(1,.013),(.98,.026),(.84,.034),(.62,.041),(.30,.044),(.07,.045)],model.red)
        lens.data.materials.append(optic)
        # Alternate slightly lighter optical facets along the lower reflector area.
        for face in lens.data.polygons:
            row,column=divmod(face.index,32)
            if 1 <= row <= 3 and 18 <= column <= 29 and column%2 == 0:
                face.material_index=1
        lamp_section(side,"Rear reverse lamp insert",(.619,.646),(.065,.012),
                     [(1,.036),(.98,.047),(.87,.051),(.24,.053)],clear)


def continentale_registration(model, bumper):
    from build_camping_models import unwrap_body

    cutter = model.box("Registration recess tool", (0, 2.490, .433),
                       (.588, .121, .159), v.DARK, .018)
    bpy.context.view_layer.objects.active = bumper
    pocket = bumper.modifiers.new("Recessed registration pocket", "BOOLEAN")
    pocket.operation = "DIFFERENCE"
    pocket.object = cutter
    bpy.ops.object.modifier_apply(modifier=pocket.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
    unwrap_body(bumper)
    plate_finish = v.material("Warm white reflective registration", (.76, .77, .70), .13, .46)
    lamp_finish = v.material("Clear fluted registration lens", (.74, .79, .76), .10, .31)
    model.box("Continentale registration backing", (0, 2.432, .420),
              (.535, .014, .124), v.DARK, .005)
    model.box("Continentale rear plate", (0, 2.445, .420),
              (.511, .011, .108), plate_finish, .003)
    legend = v.text_obj("Continentale registration characters", "SJO 604", (0, 2.452, .421),
                        .062, v.DARK, root=model.root, flat=True)
    legend.location.x += (min(p[0] for p in legend.bound_box) + max(p[0] for p in legend.bound_box)) * .5
    legend.location.z -= (min(p[1] for p in legend.bound_box) + max(p[1] for p in legend.bound_box)) * .5
    legend.rotation_euler = (math.pi / 2, 0, math.pi)
    uv = legend.data.uv_layers.active or legend.data.uv_layers.new()
    for loop in legend.data.loops:
        point = legend.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (point.x / .511, point.y / .108)
    for x in (-.162, .162):
        model.box("Continentale plate lamp carrier", (x, 2.462, .507),
                  (.074, .034, .020), v.DARK, .004)
        model.box("Continentale plate lamp lens", (x, 2.463, .496),
                  (.058, .026, .007), lamp_finish, .002)
    for x in (-.230, .230):
        fixing = model.disc("Continentale plate fixing", (x, 2.452, .453),
                            .004, .005, v.METAL, False, 12)
        fixing.rotation_euler.x = math.pi / 2


def continentale_exhaust(model):
    for side in (-1,1):
        rings=[]
        for y,scale in ((2.34,.83),(2.445,.99),(2.488,1),(2.503,.965),
                        (2.503,.79),(2.497,.75),(2.488,.70)):
            rings.append([
                (side*.655+.125*scale*math.cos(step*math.tau/32),y,
                 .336+.047*scale*math.sin(step*math.tau/32))
                for step in range(32)
            ])
        outlet=v.profile_loft("Oval polished exhaust tip",rings,v.METAL,model.root,unwrap=True)
        outlet.data.materials.append(v.DARK)
        for face in outlet.data.polygons:
            if face.index >= 4*32:
                face.material_index=1


def turbo_rear_bumper(model):
    rubber = v.material("Rear bumper satin rubber", (.026,.027,.027), 0,.58)
    for side in (-1,1):
        outline = ((-.077,.335),(.076,.335),(.095,.364),(.095,.527),
                   (.077,.554),(-.079,.554),(-.093,.527),(-.093,.364))
        v.profile_loft("Turbo rear bumper guard", [
            [(side*.518+x*scale,y,.444+(z-.444)*scale) for x,z in outline]
            for y,scale in ((2.156,.91),(2.201,1),(2.267,.91),(2.288,.76))
        ],rubber,model.root,unwrap=True)
    model.box("Turbo rear rub strip",(0,2.211,.481),(1.49,.045,.054),rubber,.015)
    model.box("Turbo rear plate surround",(0,2.219,.418),(.494,.039,.159),v.DARK,.013)
    plate = v.material("Warm white reflective plate", (.61,.63,.61), .19,.37)
    model.box("Turbo rear plate",(0,2.242,.418),(.453,.014,.120),plate,.005)
    for x in (-.202,.202):
        fastener = model.disc("Turbo rear plate fixing",(x,2.250,.443),
                              .008,.009,v.DARK,False,12)
        fastener.rotation_euler.x = math.pi/2

    rings = []
    for y,scale in ((2.008,.84),(2.169,.96),(2.235,1.0),(2.252,.95),
                    (2.252,.78),(2.242,.72),(2.217,.69)):
        rings.append([(-.587+.069*scale*math.cos(step*math.tau/24),y,
                       .264+.042*scale*math.sin(step*math.tau/24))
                      for step in range(24)])
    outlet = v.profile_loft("Turbo rear exhaust outlet",rings,v.METAL,model.root,unwrap=True)
    outlet.data.materials.append(v.DARK)
    for face in outlet.data.polygons:
        if face.index >= 4*24:
            face.material_index = 1


def turbo_front(model):
    angle = 1.06
    lens_finish = v.material("Pale smoky headlight glass",(.64,.69,.70),.26,.19)
    lens_rib = v.material("Frosted glass optical ribs",(.52,.56,.58),.16,.27)
    fog_finish = v.material("Warm fog light glass",(.75,.72,.56),.20,.27)

    def lamp_rings(side, profiles):
        rings=[]
        for radius,depth in profiles:
            ring=[]
            for index in range(40):
                azimuth=index*math.tau/40
                u,w=radius*math.cos(azimuth),radius*math.sin(azimuth)
                ring.append((side*.605+u,-1.879+w*math.cos(angle)-depth*math.sin(angle),
                             .730+w*math.sin(angle)+depth*math.cos(angle)))
            rings.append(ring)
        return rings

    for side in (-1,1):
        v.profile_loft("Turbo painted headlamp bucket",lamp_rings(side,[
            (.131,-.152),(.156,-.091),(.163,-.026),(.157,.012),
        ]),model.paint,model.root,unwrap=True)
        v.profile_loft("Turbo satin headlamp rim",lamp_rings(side,[
            (.157,.006),(.157,.021),(.151,.035),(.138,.037),
            (.136,.021),(.140,.010),
        ]),v.METAL,model.root,unwrap=True)
        lens=v.profile_loft("Turbo domed headlamp glass",lamp_rings(side,[
            (.140,.024),(.139,.038),(.126,.047),(.103,.058),(.070,.069),(.022,.076),
        ]),lens_finish,model.root,unwrap=True)
        lens.data.materials.append(lens_rib)
        for face in lens.data.polygons:
            row,column=divmod(face.index,40)
            if 1 <= row <= 3 and column in (4,8,12,16,24,28,32,36):
                face.material_index=1
        model.box("Turbo amber indicator gasket",(side*.628,-2.188,.493),
                  (.275,.061,.079),v.DARK,.013)
        model.box("Turbo ribbed amber indicator",(side*.628,-2.222,.494),
                  (.235,.031,.053),model.orange,.010)
        for slot in range(-4,5):
            model.box("Turbo amber optical rib",(side*.628+slot*.024,-2.238,.494),
                      (.006,.007,.039),model.orange,.0015)
        model.box("Turbo fog lamp housing",(side*.569,-2.160,.358),
                  (.248,.093,.090),v.DARK,.017)
        model.box("Turbo fog lamp glass",(side*.569,-2.210,.358),
                  (.211,.027,.059),fog_finish,.009)
        for rib in (-.016,-.005,.006,.017):
            model.box("Turbo fog optical flute",(side*.569,-2.224,.358+rib),
                      (.175,.006,.004),lens_rib,.001)
    model.box("Turbo front bumper rubber strip",(0,-2.196,.506),(1.00,.047,.048),v.DARK,.010)
    sections=[]
    for x,y,z in ((-.787,-2.008,.284),(-.744,-2.080,.263),(-.610,-2.147,.248),
                  (-.320,-2.160,.244),(0,-2.162,.244),(.320,-2.160,.244),
                  (.610,-2.147,.248),(.744,-2.080,.263),(.787,-2.008,.284)):
        sections.append([(x,y+.107,z+.006),(x,y+.009,z),(x,y-.008,z+.023),
                         (x,y+.012,z+.066),(x,y+.111,z+.084)])
    v.profile_loft("Turbo front rubber valance",sections,v.DARK,model.root,unwrap=True)


def turbo_headliner(m, canopy, openings):
    """Unroll the canopy around the belt line and cut out the four window seals."""
    import subprocess
    import tempfile
    from mathutils import Vector, geometry
    from build_camping_models import unwrap_body

    def flat(p):
        return Vector((math.atan2(p.x, p.z - .68), p.y))

    points, loops = [], []
    for seal in openings:
        loops.append(list(range(len(points), len(points) + len(seal))))
        points.extend(flat(p) for p in seal)
        # Blender classifies only counterclockwise face loops as openings.
        ring = loops[-1]
        if sum(points[a].cross(points[b]) for a, b in zip(ring, ring[1:] + ring[:1])) < 0:
            ring.reverse()
    # Follow the stamped roof creases and stop the side trim inside the door cards.
    for vertex in canopy.data.vertices:
        point = flat(vertex.co)
        if abs(point.x) < 1.43 and -.949 < point.y < 1.22:
            points.append(point)
    boundary = [(1.43, -.949), (1.43, 1.22), (-1.43, 1.22), (-1.43, -.949)]
    rim = len(points)
    points.extend(map(Vector, boundary))
    edges = [(rim + i, rim + (i + 1) % 4) for i in range(4)]
    coords, _, faces, _, _, owners = geometry.delaunay_2d_cdt(points, edges, loops, 1, .00001)
    vertices = []
    for angle, y in coords:
        normal = Vector((math.sin(angle), 0, math.cos(angle)))
        hit, surface, outward, _ = canopy.ray_cast(Vector((0, y, .68)) + normal * 2, -normal)
        if not hit:
            raise ValueError(f"Missing headliner support at {angle}, {y}")
        # Allow extra clearance where the rear quarters roll into the deck.
        inset = .0055 + .009 * min(1., max(0., (y - 1.02) / .13))
        vertices.append(surface - outward * inset)
    mesh = bpy.data.meshes.new("Turbo fitted headliner")
    mesh.from_pydata(vertices, [], [face for face, owner in zip(faces, owners) if not owner])
    liner = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(liner)
    liner.parent = m.root
    mesh.materials.append(v.material("Turbo charcoal fabric headliner", (.032, .030, .029), 0, .86))
    for face in mesh.polygons:
        face.use_smooth = True
    unwrap_body(liner)

    with tempfile.TemporaryDirectory() as folder:
        visor_path = Path(folder) / "visor.obj"
        subprocess.run(["bob", "eval", "--out", str(visor_path),
                        str(Path(__file__).with_name("turbo_visor.pipe"))], check=True)
        bpy.ops.wm.obj_import(filepath=str(visor_path), forward_axis="Y", up_axis="Z")
    visor = bpy.context.object
    visor.name = "Turbo padded sun visor"
    visor.parent = m.root
    visor.data.materials.clear()
    visor.data.materials.append(v.material("Turbo visor vinyl", (.021, .020, .019), 0, .61))
    unwrap_body(visor)
    # Bend the padded panels to the roof and seat their clips against the lining.
    def ceiling(x, y):
        hit, point, _, _ = liner.ray_cast((x, y, 1.), (0, 0, 1))
        if not hit:
            raise ValueError("Sun visor misses the roof lining")
        return point.z

    for vert in visor.data.vertices:
        vert.co.x += .244
        vert.co.y -= .396
        vert.co.z += ceiling(vert.co.x, vert.co.y) - .014
    visor.data.update()
    passenger = visor.copy()
    bpy.context.collection.objects.link(passenger)
    passenger.scale.x = -1
    pieces = [visor, passenger]
    for side in (-1, 1):
        for x in (.081, .397):
            mount = (side * x, -.436, ceiling(side * x, -.436) - .013)
            pieces.append(m.box("Visor retaining clip", mount, (.016, .014, .029),
                                visor.data.materials[0], .003))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in [liner] + pieces:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = liner
    bpy.ops.object.join()


def turbo_glazing_trim(m, canopy):
    from build_camping_models import unwrap_body
    from mathutils import Vector

    rubber = v.material("Window seal rubber",(.018,.021,.022),.05,.51)
    anodized = v.material("Black anodized window trim",(.037,.042,.044),.43,.34)

    openings = []

    def fitted_strip(name, corners, ray, direction, radius, finish, closed=True):
        stations = []
        segments = list(zip(corners,corners[1:]))
        if closed:
            segments.append((corners[-1],corners[0]))
        for start,end in segments:
            for index in range(10):
                u,w = Vector(start).lerp(Vector(end),index/10)
                hit, point, normal, _ = canopy.ray_cast(ray(u,w),direction)
                if not hit:
                    raise ValueError(f"{name} misses canopy at {u:.3f}, {w:.3f}")
                stations.append(point+normal*radius*.23)
        if not closed:
            hit, point, normal, _ = canopy.ray_cast(ray(*corners[-1]),direction)
            if not hit:
                raise ValueError(f"{name} misses canopy at the final station")
            stations.append(point+normal*radius*.23)
        if closed:
            openings.append(stations)
        v.pipe(name, stations, radius, finish, m.root)
        strip = bpy.data.objects[name]
        strip.data.bevel_resolution = 1
        strip.data.splines[0].use_cyclic_u = closed
        bpy.ops.object.select_all(action="DESELECT")
        strip.select_set(True)
        bpy.context.view_layer.objects.active = strip
        bpy.ops.object.convert(target="MESH")
        unwrap_body(bpy.context.object)

    def overhead(x,y):
        return (x,y,2)

    fitted_strip("Turbo windscreen rubber seal",
                 [(-.572,-.931),(.572,-.931),(.468,-.475),(-.468,-.475)],
                 overhead,(0,0,-1),.012,rubber)
    fitted_strip("Turbo rear window rubber seal",
                 [(-.46,.57),(.46,.57),(.545,1.205),(-.545,1.205)],
                 overhead,(0,0,-1),.012,rubber)
    for side in (-1,1):
        side_label = "left" if side < 0 else "right"
        def side_ray(y,z):
            return (side*2,y,z)
        fitted_strip(f"Turbo side window anodized frame {side_label}",
                     [(-.834,.802),(-.496,1.108),(-.21,1.183),
                      (.36,1.158),(.677,1.068),(.959,.795)],
                     side_ray,(-side,0,0),.010,anodized)
        fitted_strip(f"Turbo side window divider {side_label}",[(.357,.798),(.329,1.155)],
                     side_ray,(-side,0,0),.012,rubber,closed=False)

    turbo_headliner(m, canopy, openings)


def turbo_wipers(model, canopy):
    from mathutils import Vector

    def surface(x,y):
        hit, point, normal, _ = canopy.ray_cast((x,y,2),(0,0,-1))
        if not hit:
            raise ValueError(f"Wiper misses windshield at {x:.3f}, {y:.3f}")
        return point,normal

    for start_x,end_x,pivot_x,start_y,end_y in (
        (-.524,-.065,-.121,-.861,-.834),
        (.003,.474,.424,-.850,-.803),
    ):
        blade = []
        for t in (0,.05,.22,.50,.78,.95,1):
            x = start_x+(end_x-start_x)*t
            y = start_y+(end_y-start_y)*t
            opening = .006+.004*math.sin(math.pi*t)
            ring = []
            for offset,depth in ((-.004,-.001),(.004,-.001),(.006,opening),
                                 (0,opening+.004),(-.006,opening)):
                point,normal = surface(x,y+offset)
                ring.append(point+normal*depth)
            blade.append(ring)
        v.profile_loft("Turbo parked wiper blade",blade,v.RUBBER,model.root,unwrap=True)

        pivot,normal = surface(pivot_x,-.965)
        pivot_cap = model.disc("Turbo wiper spindle collar",pivot+normal*.002,
                               .017,.021,v.DARK,False,20)
        pivot_cap.rotation_euler = normal.to_track_quat("Z","Y").to_euler()
        joint,normal = surface((start_x+end_x)*.5,(start_y+end_y)*.5)
        joint += normal*.016
        base = pivot+Vector((0,-.002,.015))
        elbow = base.lerp(joint,.40)+Vector((.008,0,.012))
        for index,(start,end) in enumerate(((base,elbow),(elbow,joint))):
            arm = model.box("Turbo parked wiper arm",(start+end)*.5,
                            (.017 if index==0 else .009,.009,(end-start).length+.006),
                            v.DARK,.003)
            arm.rotation_euler = (end-start).to_track_quat("Z","Y").to_euler()
        model.box("Turbo wiper blade saddle",joint,(.024,.018,.012),v.DARK,.004)


def continentale_doors(m, body):
    import bmesh
    from build_camping_models import unwrap_body
    from mathutils import Vector

    seam_finish = v.material("Painted door shut line",(.015,.021,.027),.15,.42)
    contour = [(-.68,.710),(-.78,.642),(-.745,.335),(-.644,.255),
               (.581,.263),(.732,.332),(.777,.482),(.698,.733)]
    handle_y, handle_z = .523, .675
    for side,label in ((-1,"left"),(1,"right")):
        def surface(y,z):
            hit,point,normal,_ = body.ray_cast((2*side,y,z),(-side,0,0))
            if not hit:
                raise ValueError(f"Door detail misses body at {y:.3f}, {z:.3f}")
            return point,normal

        stations = []
        for start,end in zip(contour,contour[1:]+contour[:1]):
            for sample in range(12):
                y,z = Vector(start).lerp(Vector(end),sample/12)
                point,normal = surface(y,z)
                stations.append(point-normal*.0018)
        name = f"Continentale door shut line {label}"
        v.pipe(name,stations,.0045,seam_finish,m.root)
        seam = bpy.data.objects[name]
        seam.data.bevel_resolution = 0
        seam.data.splines[0].use_cyclic_u = True
        bpy.ops.object.select_all(action="DESELECT")
        seam.select_set(True)
        bpy.context.view_layer.objects.active = seam
        bpy.ops.object.convert(target="MESH")
        unwrap_body(bpy.context.object)

        # Sample the original panel before cutting its shallow handle recess.
        pocket = []
        for step in range(32):
            angle = step*math.tau/32
            y = handle_y+.124*math.cos(angle)
            z = handle_z+.038*math.sin(angle)
            point,_ = surface(y,z)
            pocket.append(point)
        cutter = v.profile_loft("Door handle pocket cutter",[
            [(point.x+side*depth,point.y,point.z) for point in pocket]
            for depth in (-.033,.045)
        ],seam_finish,m.root)
        opening = body.modifiers.new("Recessed door handle pocket","BOOLEAN")
        opening.object = cutter
        opening.material_mode = "TRANSFER"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=opening.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

        shank = []
        for y in (handle_y-.108,handle_y-.081,handle_y+.081,handle_y+.108):
            point = min(pocket,key=lambda point: abs(point.y-y)+abs(point.z-handle_z))
            reach = .022 if abs(y-handle_y)<.09 else -.021
            shank.append([(point.x+side*dx,y,handle_z+dz) for dx,dz in (
                (reach-.017,-.011),(reach+.002,-.009),(reach+.006,0),
                (reach+.002,.010),(reach-.017,.011)
            )])
        v.profile_loft(f"Continentale door pull {label}",shank,v.METAL,m.root,unwrap=True)

    # The pocket walls must not bend the shading normals on the painted skin.
    mesh = bmesh.new()
    mesh.from_mesh(body.data)
    for edge in mesh.edges:
        if len(edge.link_faces) == 2:
            first, second = edge.link_faces
            if first.material_index != second.material_index:
                edge.smooth = False
    mesh.to_mesh(body.data)
    mesh.free()


def turbo_rear_lamps(model, rear):
    clear = v.material("Smoked clear reversing lens",(.55,.57,.53),.14,.24)
    reflector = v.material("Dark red rear reflector",(.31,.013,.022),.14,.29)
    model.box("Rear reflector band backing",(0,rear+.004,.663),(.847,.067,.095),v.DARK,.015)
    model.box("Rear reflector band",(0,rear+.043,.667),(.820,.023,.068),reflector,.010)
    for side in (-1,1):
        x = side*.602
        angle = -side*.16
        housing = model.box("Rear combination lamp surround",(x,rear+.004,.663),
                            (.376,.098,.101),v.DARK,.026)
        housing.rotation_euler.z = angle
        for label, offset, width, finish in (
            ("Reversing lens",-.118,.098,clear),
            ("Stop and tail lens",.002,.132,model.red),
            ("Rear turn signal lens",.120,.094,model.orange),
        ):
            u, v_depth = side*offset, .050
            lens = model.box(label,
                             (x+u*math.cos(angle)-v_depth*math.sin(angle),
                              rear+.004+u*math.sin(angle)+v_depth*math.cos(angle),.666),
                             (width,.024,.073),finish,.010)
            lens.rotation_euler.z = angle


def turbo_cockpit(m, canopy):
    import bmesh

    leather = v.material("Turbo black leather", (.039, .033, .031), .0, .56)
    carpet = v.material("Turbo charcoal carpet", (.028, .028, .027), .0, .92)
    vinyl = v.material("Turbo textured dashboard vinyl", (.047, .044, .041), .0, .71)
    bezel = v.material("Turbo satin instrument bezels", (.11, .117, .121), .68, .39)
    dial = v.material("Turbo black instrument faces", (.014, .016, .017), .0, .67)
    ink = v.material("Turbo ivory instrument printing", (.77, .77, .68), .0, .76)

    glass = next(node for node in m.window.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    glass.inputs["Alpha"].default_value = .32
    m.window.use_backface_culling = True
    canopy_mesh = bmesh.new()
    canopy_mesh.from_mesh(canopy.data)
    # Thirteen vertices per section. The closing strip and caps are below the glass.
    underside = [face for face in canopy_mesh.faces
                 if len(face.verts) != 4 or face.index % 13 == 12]
    bmesh.ops.delete(canopy_mesh, geom=underside, context="FACES")
    canopy_mesh.to_mesh(canopy.data)
    canopy_mesh.free()

    m.box("Turbo carpet floor", (0, .097, .287), (1.32, 1.75, .032), carpet)
    for x in (-.34, .34):
        m.box("Turbo seat rail base", (x, .12, .344), (.30, .42, .075), bezel)
        m.box("Turbo front seat cushion", (x, .12, .448), (.43, .46, .10), leather, .045)
        for side in (-1, 1):
            m.box("Turbo cushion bolster", (x+side*.171, .115, .491),
                  (.087, .40, .074), leather, .027)
        seat_back = m.box("Turbo reclining front seat back", (x, .355, .704),
                          (.422, .113, .511), leather, .055)
        seat_back.rotation_euler.x = -.20
        m.box("Turbo integral head restraint", (x, .414, .960),
              (.239, .105, .159), leather, .038)
        m.box("Turbo folding rear seat cushion", (x, .695, .459),
              (.394, .281, .089), leather, .032)
        rear_back = m.box("Turbo folding rear seat back", (x, .850, .630),
                          (.397, .104, .337), leather, .033)
        rear_back.rotation_euler.x = -.24
        door = m.box("Turbo interior door card", (x*1.91, .034, .631),
                     (.069, 1.06, .298), vinyl, .027)
        door.rotation_euler.z = -.035 if x > 0 else .035
        m.box("Turbo padded door pull", (x*1.84, .012, .712), (.105, .32, .058), leather, .021)

    m.box("Turbo padded dashboard", (0, -.622, .819), (1.30, .287, .155), vinyl, .049)
    m.box("Turbo dashboard fascia", (0, -.483, .775), (1.25, .085, .104), vinyl, .020)
    for x, radius in ((.111, .041), (.217, .049), (.330, .058), (.441, .050), (.543, .041)):
        for name, y, size, material in (
            ("Turbo gauge bezel", -.469, radius, bezel),
            ("Turbo gauge face", -.455, radius*.89, dial),
        ):
            gauge = m.disc(name, (x, y, .871), size, .017, material, False)
            gauge.rotation_euler.x = -math.pi / 2
        for tick in range(9):
            angle = -.72*math.pi + tick*.18*math.pi
            marker = m.box("Turbo dial tick", (x + .72*radius*math.sin(angle), -.445,
                                              .871 + .72*radius*math.cos(angle)),
                           (.002, .002, .007), ink, .0005)
            marker.rotation_euler.y = angle
        needle = m.box("Turbo analog needle", (x-.012, -.442, .884),
                       (.003, .002, radius*.67), m.orange, .0005)
        needle.rotation_euler.y = -.72

    m.box("Turbo transmission tunnel", (0, -.06, .366), (.203, 1.10, .161), carpet, .035)
    m.box("Turbo gear lever boot", (0, -.202, .484), (.139, .144, .122), leather, .032)
    m.disc("Turbo manual gear lever", (0, -.202, .564), .012, .15, bezel, False)
    m.box("Turbo shift knob", (0, -.202, .642), (.058, .060, .055), leather, .018)
    for x in (.238, .344, .446):
        pedal = m.box("Turbo ribbed pedal", (x, -.615, .382), (.063, .023, .112), v.RUBBER, .007)
        pedal.rotation_euler.x = -.30
    centre = (.34, -.168, .779)
    rim = []
    for step in range(48):
        angle = step*math.tau/48
        rise = .158*math.sin(angle)
        rim.append((centre[0]+.163*math.cos(angle), centre[1]-.34*rise, centre[2]+rise))
    v.pipe("Steering wheel rim", rim, .014, leather, m.root, closed=True)
    m.box("Steering wheel horn pad", centre, (.172, .043, .098), vinyl, .021)
    for side in (-1, 1):
        m.box("Steering wheel upper spoke", (.34+side*.111, -.168, .779),
              (.106, .027, .028), vinyl, .007)
        m.box("Steering wheel lower spoke", (.34+side*.096, -.147, .721),
              (.095, .029, .028), vinyl, .007)
    m.box("Turbo fixed steering column", (.34, -.315, .742), (.080, .285, .067), vinyl, .019)


def continentale_window_trim(m, canopy):
    from build_camping_models import unwrap_body
    from mathutils import Vector

    bright = v.material("Continentale polished window surround", (.56, .58, .60), .84, .23)
    rubber = v.material("Continentale bonded glazing seal", (.023, .026, .030), .04, .63)
    contour = [(-.925, .760), (-.80, .910), (-.62, 1.073),
               (-.40, 1.163), (-.17, 1.204), (.13, 1.194),
               (.39, 1.147), (.63, 1.047), (.89, .945),
               (1.14, .808), (1.05, .775), (.55, .760),
               (.05, .753), (-.50, .747)]

    lining = v.material("Continentale charcoal pillar lining", (.041, .038, .035), .0, .85)

    def fit(name, side, outline, radius, finish, closed=False, inner_finish=None):
        points = []
        segments = list(zip(outline, outline[1:] + (outline[:1] if closed else [])))
        samples = [Vector(start).lerp(Vector(end), sample / 10)
                   for start, end in segments for sample in range(10)]
        if not closed:
            samples.append(Vector(outline[-1]))
        for offset, height in samples:
            if inner_finish is None:
                origin, direction = (1.5 * side, offset, height), (-side, 0, 0)
            else:
                origin, direction = (offset * side, -1.5, height), (0, 1, 0)
            hit, point, normal, _ = canopy.ray_cast(origin, direction)
            if not hit:
                raise ValueError(f"{name} misses the glazing at {offset:.3f}, {height:.3f}")
            points.append(point + normal * radius * .24)
        if closed:
            # Round the closed surround in three dimensions. Set it outward
            # against the glass so only the glazing seal shows from the cabin.
            for _ in range(12):
                points = [
                    (points[index - 1] + 2 * centre + points[(index + 1) % len(points)]) / 4
                    for index, centre in enumerate(points)
                ]
            points = [point + Vector((side * .005, 0, 0)) for point in points]
        if inner_finish is not None:
            # Remove the abrupt changes in slope where the side projection crosses
            # individual loft faces. Preserve the cowl and roof attachment points.
            for _ in range(12):
                points = [points[0]] + [
                    (before + 2 * centre + after) / 4
                    for before, centre, after in zip(points, points[1:], points[2:])
                ] + [points[-1]]

        v.pipe(name, points, radius, finish, m.root, closed=closed)
        strip = bpy.data.objects[name]
        strip.data.bevel_resolution = 2 if closed else int(inner_finish is not None)
        bpy.ops.object.select_all(action="DESELECT")
        strip.select_set(True)
        bpy.context.view_layer.objects.active = strip
        bpy.ops.object.convert(target="MESH")
        if inner_finish is not None:
            import bmesh

            mesh = strip.data
            topology = bmesh.new()
            topology.from_mesh(mesh)
            bmesh.ops.remove_doubles(topology, verts=list(topology.verts), dist=.00001)
            bmesh.ops.recalc_face_normals(topology, faces=list(topology.faces))
            mesh.materials.append(inner_finish)
            for face in topology.faces:
                if face.normal.x * side < -.22:
                    face.material_index = 1
            topology.to_mesh(mesh)
            topology.free()
        if finish == m.paint:
            # Flatten the pillar across the glazing normal. Ease the cap
            # beneath the painted crown before the rail ends.
            for vertex in strip.data.vertices:
                hit, surface, normal, _ = canopy.closest_point_on_mesh(vertex.co)
                if not hit:
                    raise ValueError(f"{name} misses canopy")
                distance = (vertex.co - surface).dot(normal)
                run = vertex.co.y + .44 if inner_finish is not None else .54 - vertex.co.y
                t = min(1., max(0., run / .22))
                recess = radius * .55 * t * t * (3 - 2 * t)
                vertex.co -= normal * (.63 * distance + recess)
            strip.data.update()
        unwrap_body(strip)
        raise_glass(strip)
        return points

    def raise_glass(part):
        # Lift the coupe crown and its fitted trim together about the belt line.
        for vertex in part.data.vertices:
            vertex.co.z += .22 * (vertex.co.z - .75)
        part.data.update()

    for side, label in ((-1, "left"), (1, "right")):
        surround = fit(f"Continentale window surround {label}", side, contour, .007, bright, True)
        fit(f"Continentale windscreen pillar {label}", side,
            [(.778, .746), (.707, .859), (.623, .999), (.542, 1.126), (.475, 1.220)],
            .024, m.paint, inner_finish=lining)
        fit(f"Continentale rear quarter pillar {label}", side,
            [(.12, 1.218), (.43, 1.156), (.69, 1.051), (.96, .948), (1.23, .793)],
            .031, m.paint)
        fit(f"Continentale glass junction seal {label}", side,
            [(.279, .759), (.241, .975), (.210, 1.176)], .008, rubber)
    # Slide the two paint boundaries of each 13-point loft row along the
    # existing glazing slope to the fitted upper rail. Mirror the right rail.
    vertices = canopy.data.vertices
    for row in range(0, len(vertices), 13):
        y = vertices[row].co.y
        if not -.45 < y < .54:
            continue
        a, b = next((a, b) for a, b in zip(surround, surround[1:]) if a.y <= y < b.y)
        width = a.lerp(b, (y - a.y) / (b.y - a.y)).x
        for edge, outer in ((3, 2), (9, 10)):
            start = vertices[row + edge].co
            end = vertices[row + outer].co
            fraction = (width - abs(start.x)) / (abs(end.x) - abs(start.x))
            if not 0 < fraction < 1:
                raise ValueError(f"Roof rail outside the glazing slope at {y:.3f}")
            vertices[row + edge].co = start.lerp(end, fraction)
    raise_glass(canopy)


def continentale_cockpit(m, canopy):
    import bmesh

    leather = v.material("Continentale warm ivory leather", (.50, .36, .25), .02, .53)
    trim = v.material("Continentale dark leather", (.046, .044, .051), .02, .57)
    veneer = v.material("Continentale walnut veneer", (.20, .083, .033), .11, .33)
    glass = next(node for node in m.window.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    glass.inputs["Alpha"].default_value = .30
    m.window.use_backface_culling = True
    canopy_mesh = bmesh.new()
    canopy_mesh.from_mesh(canopy.data)
    underside = [face for face in canopy_mesh.faces
                 if len(face.verts) != 4 or face.index % 13 == 12]
    bmesh.ops.delete(canopy_mesh, geom=underside, context="FACES")
    canopy_mesh.to_mesh(canopy.data)
    canopy_mesh.free()

    m.box("Continentale carpet floor", (0, .13, .295), (1.42, 2.03, .038), trim, .008)
    for x in (-.365, .365):
        m.box("Continentale front seat rail", (x, .10, .358), (.33, .39, .09), v.DARK, .012)
        m.box("Continentale front seat cushion", (x, .10, .456), (.46, .46, .105), leather, .045)
        for side in (-1, 1):
            m.box("Continentale front cushion bolster", (x+side*.182, .095, .484),
                  (.087, .39, .071), leather, .031)
        back = m.box("Continentale front seat backrest", (x, .343, .704),
                     (.45, .123, .468), leather, .054)
        back.rotation_euler.x = -.16
        m.box("Continentale front head restraint", (x, .389, .967),
              (.267, .112, .166), trim, .044)
        m.box("Continentale rear seat riser", (x, .73, .369),
              (.377, .334, .121), trim, .018)
        m.box("Continentale rear seat cushion", (x, .705, .474),
              (.414, .33, .112), leather, .041)
        m.box("Continentale rear seat backrest", (x, .845, .655),
              (.419, .116, .321), leather, .044)
        m.box("Continentale door card", (x*1.94, .106, .568),
              (.079, 1.21, .29), trim, .030)
        m.box("Continentale door veneer", (x*1.85, .106, .691),
              (.033, .88, .041), veneer, .009)
    m.box("Continentale dashboard", (0, -.655, .752), (1.46, .271, .194), trim, .055)
    m.box("Continentale dashboard veneer", (0, -.514, .745), (1.23, .052, .081), veneer, .011)
    m.box("Continentale display glass", (0, -.483, .794), (.328, .016, .102), v.BLACK, .012)
    m.box("Continentale instrument hood", (.365, -.617, .875), (.362, .184, .154), trim, .040)
    m.box("Continentale instrument glass", (.365, -.526, .895), (.304, .018, .092), v.BLACK, .012)
    m.box("Continentale centre console", (0, -.037, .537), (.275, .73, .22), trim, .048)
    m.box("Continentale centre console veneer", (0, -.044, .650), (.213, .56, .022), veneer, .009)
    m.box("Continentale selector", (0, -.191, .694), (.056, .085, .083), v.METAL, .020)


def coupe(turbo):
    m=Vehicle("Porsje 911 Turbå 86" if turbo else "Bentli Continentale GT",
              (.46,.033,.031) if turbo else (.021,.139,.225))
    x=.89 if turbo else .972
    length=4.29 if turbo else 4.85
    axle=1.135 if turbo else 1.425
    body=coupe_shell(m,"Pressed coupe body",[
        (-length*.500,x*.74,.22,.585,.614),(-length*.477,x*.87,.18,.636,.657),
        (-length*.426,x*.95,.18,.732 if turbo else .738,.687),
        (-axle,x*.987,.17,.804 if turbo else .821,.739),
        (-.58,x*.91,.18,.749,.775),(.34,x*.919,.18,.761,.793),
        (.88,x*.969,.18,.803 if turbo else .855,.825),
        (axle,x,.19,.834 if turbo else .927,.833),
        (length*.446,x*.967,.21,.797,.807),
        (length*.483,x*.894,.23,.747,.761),(length*.50,x*.79,.28,.674,.722),
    ])
    for side in (-1,1):
        for station in (-axle,axle):
            radius=.309 if turbo else .355
            # Allow the inner tyre shoulder to sweep inward at 33 degrees of lock.
            depth = (.80 if turbo else .86) if station < 0 else .49
            bpy.ops.mesh.primitive_cylinder_add(vertices=40,radius=radius+.028,depth=depth,
                                               location=(side*x,station,radius),rotation=(0,math.pi/2,0))
            cutter=bpy.context.object
            modifier=body.modifiers.new("Wheel clearance","BOOLEAN")
            modifier.object=cutter
            bpy.context.view_layer.objects.active=body
            bpy.ops.object.modifier_apply(modifier=modifier.name)
            bpy.data.objects.remove(cutter,do_unlink=True)
            m.wheel(side,x-.11,station,radius,.21 if turbo else .25)
        if not turbo:
            for x_lamp,y_lamp,z_lamp,radius in (
                (side*.656,-length*.438,.730,.133),(side*.824,-length*.426,.712,.080),
            ):
                bezel=m.disc("Inset headlamp bezel",(x_lamp,y_lamp,z_lamp),radius,.105,v.METAL,False)
                bezel.rotation_euler.x = 1.06
                lens=m.disc("Headlamp lens",(x_lamp,y_lamp-.052,z_lamp+.028),
                            radius*.88,.029,v.HEADLAMP,False)
                lens.rotation_euler.x = 1.06
        arm=m.box("Mirror mount",(side*(x-.158),-.53,.879),(.27,.071,.062),v.DARK,.016)
        arm.rotation_euler.y=-side*.31
        m.box("Door mirror",(side*x,-.53,.945),(.23,.14,.12),m.paint,.048)
    if not turbo:
        continentale_doors(m,body)
    # Open a footwell and passenger compartment inside the pressed shell.
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, .10 if turbo else .14, .710))
    cutter = bpy.context.object
    cutter.scale = (1.30, 1.77, .82) if turbo else (1.48, 2.06, .82)
    modifier = body.modifiers.new("Cabin and footwell opening", "BOOLEAN")
    modifier.object = cutter
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
    for layer in list(body.data.uv_layers):
        body.data.uv_layers.remove(layer)
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    canopy = coupe_shell(m,"Curved roof and glazing",[
        (-.99,x*.85,.732,.796,.805),(-.83,x*.859,.731,.944,1.005),
        (-.59,x*.831,.733,1.115,1.179),(-.33,x*.81,.741,1.188,1.257),
        (.03,x*.81,.744,1.209,1.276),(.34,x*.813,.748,1.174,1.238),
        (.67,x*.805,.752,1.095 if turbo else 1.072,1.153),
        (.96,x*.784,.757,.960,.997),(1.28,x*.74,.767,.808,.827),
    ],is_cabin=True)
    canopy.data.materials.append(m.paint)
    for face in canopy.data.polygons:
        if all(abs(canopy.data.vertices[index].co.x) < x*.54 and
               -.45 < canopy.data.vertices[index].co.y < .54
               for index in face.vertices):
            face.material_index = 1
    if turbo:
        turbo_glazing_trim(m,canopy)
        turbo_wipers(m,canopy)
        turbo_cockpit(m,canopy)
        m.box("Front bumper",(0,-length*.489,.455),(1.58,.205,.172),m.paint,.044)
    else:
        continentale_window_trim(m, canopy)
        continentale_cockpit(m, canopy)
        continentale_lower_intakes(m)
    bumper = m.box("Rear bumper",(0,length*.491,.445),(1.59 if turbo else 1.78,.201,.165),m.paint,.045)
    if turbo:
        turbo_rear_lamps(m,length*.50)
        turbo_spoiler(m)
        turbo_rear_bumper(m)
        turbo_front(m)
    else:
        continentale_rear_lamps(m,body)
        continentale_exhaust(m)
        continentale_registration(m, bumper)
        continentale_grille(m)
    m.output("porsje_911_turbo86" if turbo else "bentli_continentale")


def fifth_wheel(m, hitch_y):
    import bmesh

    cast=v.material("Fifth wheel graphite casting",(.060,.068,.071),.24,.62)
    mount=v.material("Fifth wheel frame steel",(.098,.108,.107),.32,.56)
    # The rear opening guides the trailer pin into the throat of the casting.
    outline=[
        (-.44,-.45),(-.32,-.53),(.32,-.53),(.44,-.45),(.554,-.306),
        (.593,-.142),(.593,.235),(.532,.397),(.444,.49),(.301,.51),
        (.247,.45),(.080,.088),(.064,-.010),(.038,-.046),
        (-.038,-.046),(-.064,-.010),(-.080,.088),(-.247,.45),
        (-.301,.51),(-.444,.49),(-.532,.397),(-.593,.235),(-.593,-.142),
        (-.554,-.306),
    ]
    sections=[]
    for spread,level in ((.967,-.071),(1.0,-.055),(1.0,-.017),(.981,0)):
        sections.append([(spread*x,hitch_y+spread*y,1.278+level)
                         for x,y in outline])
    plate=v.profile_loft("Fifth wheel cast top plate",sections,cast,m.root,unwrap=True)
    bm=bmesh.new()
    bm.from_mesh(plate.data)
    # Split the flat casting across the point where its rear ramps begin.
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                          dist=.00001,plane_co=(0,hitch_y+.20,0),plane_no=(0,1,0))
    for vertex in bm.verts:
        vertex.co.z-=.19*max(0.0,vertex.co.y-hitch_y-.20)
    bm.normal_update()
    for face in bm.faces:
        if abs(face.normal.z)>.96:
            face.smooth=False
    bm.to_mesh(plate.data)
    bm.free()
    for side in (-1,1):
        x=side*.516
        m.box("Fifth wheel mounting rail",(x,hitch_y,1.093),(.199,1.14,.083),mount,.013)
        m.box("Fifth wheel pivot bracket",(x,hitch_y-.095,1.162),
              (.151,.297,.119),mount,.019)
        m.disc("Fifth wheel transverse pivot",(side*.581,hitch_y-.095,1.187),
               .045,.076,v.METAL,segments=16)
        for offset in (-.43,-.29,.29,.43):
            m.disc("Fifth wheel mounting bolt",(x,hitch_y+offset,1.142),
                   .023,.021,v.METAL,False,segments=6)
    m.box("Fifth wheel lock jaw housing",(0,hitch_y+.007,1.191),(.198,.215,.091),mount,.015)
    m.disc("Fifth wheel release shaft",(-.644,hitch_y-.26,1.180),
           .016,.312,v.METAL,segments=12)
    m.box("Fifth wheel release grip",(-.790,hitch_y-.26,1.179),(.065,.106,.045),cast,.011)


def trailer_landing_gear(model, trailer):
    from mathutils import Vector

    housing = v.material("Landing gear powder-coated steel",(.066,.081,.086),.32,.46)
    foot = v.material("Landing gear galvanised steel",(.25,.28,.287),.54,.50)
    y = 4.55
    def box(name, at, size, material, bevel=.012):
        return model.box("Trailer landing "+name,at,size,material,bevel,trailer)

    def bar(name, start, end, size, material):
        a,b = Vector(start),Vector(end)
        part = box(name,(a+b)*.5,(*size,(b-a).length),material,.007)
        part.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()

    for side in (-1,1):
        x = side*.932
        box("mounting plate",(x,y,1.237),(.199,.394,.153),housing)
        box("outer leg",(x,y,.899),(.163,.180,.637),housing)
        box("retracted inner leg",(x,y,.513),(.117,.133,.294),foot)
        box("foot swivel block",(x,y,.373),(.132,.157,.109),housing)
        box("foot shoe",(x,y,.325),(.244,.296,.057),foot,.022)
        for offset in (-.122,.122):
            model.disc("Trailer landing mounting bolt",(x+side*.100,y+offset,1.257),
                       .019,.020,foot,True,6,trailer)
        model.disc("Trailer landing shoe hinge pin",(x,y,.381),.025,.155,
                   foot,True,18,trailer)
        bar("diagonal brace",(x,y+.067,.713),(x,y+.739,1.163),(.052,.060),housing)
        box("brace attachment",(x,y+.739,1.184),(.144,.174,.075),housing)
    model.disc("Trailer landing cross shaft",(0,y,1.035),
               .022,1.806,foot,True,16,trailer)
    box("crank gearbox",(1.028,y,1.034),(.108,.214,.239),housing,.019)
    bar("crank spindle",(1.043,y,1.045),(1.205,y,1.045),(.032,.032),foot)
    bar("folded crank arm",(1.197,y,1.052),(1.197,y+.252,.931),(.038,.037),foot)
    bar("crank grip",(1.197,y+.246,.936),(1.092,y+.246,.936),(.043,.043),v.RUBBER)


def peterbild_mirrors(model):
    steel = v.material("Mirror bracket polished stainless",(.59,.62,.65),.86,.24)
    mirror = v.material("Rear-facing mirror glass",(.56,.65,.71),.91,.145)
    for side in (-1,1):
        for height,bend in ((2.301,.116),(3.027,-.116)):
            model.box("Door mirror mounting plate",(side*1.059,-.855,height),
                      (.035,.139,.092),v.DARK,.013)
            for y in (-.897,-.812):
                model.disc("Door mirror mounting bolt",(side*1.080,y,height),
                           .010,.010,steel,True,6)
            # Round tubing curves outboard from each of the two door anchors.
            sections = []
            for x,y,z in ((1.071,-.855,height),(1.151,-.855,height),
                          (1.225,-.838,height+bend*.23),(1.302,-.796,height+bend*.80),
                          (1.394,-.770,height+bend)):
                sections.append([(side*x,y+.017*math.cos(angle),z+.017*math.sin(angle))
                                 for angle in (step*math.tau/16 for step in range(16))])
            v.profile_loft("Door mirror bent tubular bracket",sections,steel,model.root,unwrap=True)

        x,y = side*1.396,-.770
        atv_link(model,"Door mirror swivel spindle",(x,y,2.411),(x,y,2.916),.018,steel)
        model.box("West Coast mirror stainless housing",(x,y,2.694),
                  (.203,.095,.395),steel,.033)
        model.box("West Coast mirror gasket",(x,y+.047,2.694),
                  (.185,.017,.372),v.RUBBER,.021)
        model.box("West Coast rear-facing glass",(x,y+.055,2.694),
                  (.166,.013,.349),mirror,.018)
        for label,offset,radius,depth,finish in (
            ("Convex mirror shell",.016,.087,.042,steel),
            ("Convex mirror surround",.039,.078,.018,v.RUBBER),
            ("Convex rear-facing mirror glass",.049,.070,.013,mirror),
        ):
            part=model.disc(label,(x,y+offset,2.403),radius,depth,finish,False,32)
            part.rotation_euler.x = math.pi/2


def tractor_fuel_tanks(model):
    aluminum = v.material("Polished diesel tank aluminum", (.61,.64,.65), .81,.24)
    strap_steel = v.material("Satin fuel tank straps", (.36,.39,.41), .65,.37)
    for side in (-1, 1):
        x, z = side*.98, .91
        tank = model.disc("Polished diesel tank", (x,.75,z), .286,1.24,aluminum,False,48)
        tank.rotation_euler.x = math.pi/2
        for y in (.35,1.15):
            rings = []
            for step in range(41):
                angle = math.radians(-156+312*step/40)
                rings.append([
                    (x+side*radius*math.cos(angle),y+offset,z+radius*math.sin(angle))
                    for radius, offset in ((.283,-.039),(.301,-.039),(.301,.039),(.283,.039))
                ])
            v.profile_loft("Diesel tank retaining strap", rings, strap_steel,
                           model.root, unwrap=True)
            for height in (.79,1.03):
                model.box("Diesel tank frame cradle", (side*.684,y,height),
                          (.151,.103,.071),v.DARK,.013)
        # Angle the filler outward so the cap clears the sleeper and is visible at the step.
        for name, distance, radius, depth, finish, segments in (
            ("Diesel filler neck", .302,.043,.075,aluminum,32),
            ("Diesel filler gasket", .345,.048,.018,v.DARK,32),
            ("Diesel filler cap", .360,.056,.025,strap_steel,24),
        ):
            cap = model.disc(name,(x+side*.50*distance,.57,z+math.sqrt(.75)*distance),
                             radius,depth,finish,False,segments)
            cap.rotation_euler.y = side*math.pi/6


def tractor_trailer():
    m=Vehicle("Peterbild 379",(.25,.029,.045))
    m.box("Tractor ladder frame",(0,.54,.91),(1.3,7.44,.34),v.DARK)
    from peterbild_body import hood, fender, cab_roof, lower_sills, sleeper
    hood(m)
    from peterbild_front import build as build_front
    build_front(m)
    berth = sleeper(m)
    from peterbild_cab import build as build_cab
    cab = build_cab(m)
    from peterbild_sleeper import fit as fit_sleeper
    fit_sleeper(m, cab, berth)
    roof = cab_roof(m)
    lower_sills(m)
    intake_chrome = v.material("Polished intake stainless steel",(.64,.68,.71),.88,.21)
    from peterbild_headlamps import build as build_headlamps
    build_headlamps(m)
    for side in (-1,1):
        fender(m, side)
        # Headlamp pods sit on formed supports above the new wheel brow.
        for y in (-3.09, -2.99):
            base = .502 + math.sqrt(.666**2 - (y+2.54)**2) - .012
            m.box("Headlamp support",(side*.827,y,(base+1.17)*.5),
                  (.13,.055,1.17-base),v.METAL,.012)
        m.box("Cab step plate",(side*1.08,-.62,.92),(.42,1.05,.14),v.METAL,.037)
        intake_x, intake_y = side*1.155, -1.151
        for z in (1.66,2.13):
            m.box("Air cleaner cab bracket",(side*1.035,-1.075,z),
                  (.167,.23,.09),v.DARK,.015)
            m.disc("Air cleaner retaining band",(intake_x,intake_y,z),
                   .193,.051,intake_chrome,False,40)
            m.box("Air cleaner band latch",(side*1.352,intake_y,z),
                  (.034,.052,.049),v.METAL,.007)
        m.disc("Air cleaner polished shell",(intake_x,intake_y,1.880),
               .185,.728,intake_chrome,False,40)
        m.disc("Air cleaner inlet screen",(intake_x,intake_y,2.343),
               .177,.211,v.DARK,False,40)
        ribs = []
        for sample in range(24):
            angle = sample*math.tau/24
            rib = m.box("Air cleaner inlet grille rib",
                        (intake_x+.181*math.cos(angle),intake_y+.181*math.sin(angle),2.349),
                        (.021,.018,.193),intake_chrome,0)
            rib.rotation_euler.z = angle
            ribs.append(rib)
        bpy.ops.object.select_all(action="DESELECT")
        for rib in ribs:
            rib.select_set(True)
        bpy.context.view_layer.objects.active = ribs[0]
        bpy.ops.object.join()
        bpy.context.object.name = "Air cleaner inlet grille"

        m.disc("Air cleaner rounded top cap",(intake_x,intake_y,2.472),
               .201,.068,intake_chrome,False,40)
        m.disc("Vertical chrome exhaust",(side*1.17,.019,2.68),.094,2.76,v.METAL,False)
        m.disc("Exhaust heat shield",(side*1.17,.019,2.0),.122,1.13,v.METAL,False)
        m.disc("Dark exhaust outlet",(side*1.17,.019,4.066),.064,.024,v.DARK,False)
        for index,y in enumerate((-2.54,2.19,3.54)):
            m.wheel(side,1.00,y,.50,.285,"steel")
            if index:
                m.wheel(side,.69,y,.50,.284,"steel")
    tractor_fuel_tanks(m)
    peterbild_mirrors(m)
    for x in (-.8,-.4,0,.4,.8):
        hit, point, _, _ = roof.ray_cast((x,-.99,4),(0,0,-1))
        if not hit:
            raise ValueError('Clearance lamp outside crowned cab roof')
        m.box("Roof clearance light",(x,-.99,point.z+.032),(.098,.106,.064),m.orange)

    hitch_y=2.93
    fifth_wheel(m,hitch_y)
    trailer=bpy.data.objects.new("Trailer articulation",None)
    bpy.context.collection.objects.link(trailer)
    trailer.parent=m.root
    m.box("Box trailer frame",(0,8.35,1.28),(2.25,12.67,.31),v.DARK,parent=trailer)
    body = v.material("Trailer silver enamel",(.64,.66,.65),.37,.37)
    m.box("Riveted cargo box",(0,8.35,2.78),(2.53,12.72,2.89),body,.075,trailer)
    for side in (-1,1):
        for z in (1.43,4.16):
            m.box("Trailer edge rail",(side*1.277,8.35,z),(.068,12.67,.087),v.METAL,parent=trailer)
        for index in range(29):
            m.box("Pressed side seam",(side*1.271,2.22+index*.435,2.79),(.021,.023,2.58),v.METAL,parent=trailer)
        for y in (11.72,13.07):
            m.wheel(side,1.03,y,.478,.264,axle=trailer)
            m.wheel(side,.742,y,.478,.257,axle=trailer)
        m.box("Swing door",(side*.58,14.742,2.78),(1.13,.08,2.67),body,parent=trailer)
        m.disc("Vertical locking rod",(side*.36,14.81,2.79),.031,2.65,v.METAL,False,parent=trailer)
        for z in (1.66, 2.71, 3.80):
            m.box("Door hinge strap",(side*1.073,14.794,z),(.32,.048,.095),v.METAL,.012,trailer)
            m.box("Door hinge bracket",(side*1.231,14.729,z),(.092,.16,.17),v.METAL,.012,trailer)
            m.disc("Door hinge barrel",(side*1.218,14.816,z),.043,.125,v.METAL,False,16,trailer)
            m.disc("Door hinge pin",(side*1.218,14.816,z+.073),.025,.028,v.DARK,False,16,trailer)
            for x in (.96, 1.075):
                bolt = m.disc("Door hinge bolt",(side*x,14.820,z),.019,.013,v.DARK,False,6,trailer)
                bolt.rotation_euler.x = math.pi/2
        for z in (1.49, 2.35, 3.25, 4.09):
            m.box("Door lock rod guide",(side*.36,14.806,z),(.135,.099,.085),v.METAL,.014,trailer)
        m.box("Door lock handle",(side*.527,14.848,2.01),(.38,.035,.063),v.METAL,.014,trailer)
        m.box("Door lock handle retainer",(side*.70,14.825,2.01),(.09,.112,.123),v.DARK,.014,trailer)
        m.box("Trailer lamp support",(side*.94,14.723,1.005),(.31,.094,.55),v.DARK,.018,trailer)
        m.box("Trailer tail lamps",(side*.94,14.76,.99),(.246,.102,.127),m.red,parent=trailer)
    m.box("Rear underrun bar",(0,14.77,.67),(2.40,.17,.164),v.METAL,parent=trailer)
    tape_red = v.material("Trailer red reflective film", (.58,.028,.035), .08, .32)
    tape_white = v.material("Trailer white reflective film", (.79,.82,.79), .12, .29)
    for side in (-1, 1):
        for section in range(7):
            for offset, finish in ((0, tape_red), (.30, tape_white)):
                m.box("Side rail reflective film", (side*1.3115, 2.64+section*1.83+offset, 1.43),
                      (.003,.29,.052), finish, .0005, trailer)
        m.box("Rear upper corner reflective film", (side*.874, 14.7825, 4.076),
              (.30,.003,.052), tape_white, .0005, trailer)
        m.box("Rear outer corner reflective film", (side*1.006, 14.7825, 3.91),
              (.052,.003,.268), tape_white, .0005, trailer)
    for section in range(8):
        finish = tape_red if section % 2 == 0 else tape_white
        m.box("Rear underrun reflective film", (-1.015+section*.29, 14.8555, .67),
              (.284,.003,.052), finish, .0005, trailer)
    # Mount rigid fittings to each body so the trailer can articulate independently.
    for face, direction, parent in ((1.91, 1, None), (1.99, -1, trailer)):
        m.box("Trailer service mounting plate",(0,face,2.03),(.61,.053,.19),v.METAL,.016,parent)
        for x, finish in ((-.205, m.red), (.205, v.material("Service air blue",(.025,.19,.64),.33)), (0, v.DARK)):
            m.box("Trailer service connector body",(x,face+direction*.044,2.03),
                  (.131,.055,.121),finish,.018,parent)
            seal = m.disc("Trailer service connector seal",(x,face+direction*.074,2.03),
                          .037,.019,v.DARK,False,20,parent)
            seal.rotation_euler.x = math.pi/2
    trailer_landing_gear(m,trailer)
    # Leave the wheels on the ground while lifting the trailer floor to the plate.
    for part in trailer.children:
        part.location.y += .42-hitch_y
        if not part.name.startswith("Rolling wheel"):
            part.location.z += .16
    m.box("Trailer kingpin wear plate",(0,0,1.288),(1.24,.92,.026),v.METAL,.006,trailer)
    m.disc("Trailer kingpin neck",(0,0,1.250),.041,.079,v.METAL,False,24,trailer)
    trailer.location.y=hitch_y
    m.output("peterbild_379")


if __name__=="__main__":
    atv()
    classic(True)
    classic(False)
    coupe(True)
    coupe(False)
    tractor_trailer()
