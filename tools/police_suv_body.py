"""Volva HT-6 patrol SUV, measured longitudinal sections in metres (-Y nose)."""
from math import cos, exp, pi, sin, sqrt, tau

import bmesh
import bpy
from mathutils import Vector

from build_track_coupe import grid, oval, profile, tube
from build_vehicles import BLUE_LAMP, RUBBER, cube, cylinder, material


# station, maximum half-width, shoulder height, bonnet/deck centre height
BODY = [(-2.24,.836,1.12,1.14),(-2.12,.889,1.17,1.205),(-1.92,.963,1.245,1.295),
        (-1.61,1.025,1.34,1.39),(-1.27,1.034,1.38,1.42),(-.90,1.019,1.39,1.42),
        (-.26,1.011,1.38,1.41),(.48,1.015,1.385,1.41),(.95,1.024,1.405,1.43),
        (1.43,1.039,1.435,1.47),(1.84,1.026,1.47,1.49),(2.09,.987,1.465,1.47),
        (2.265,.902,1.40,1.435)]
AXLES = (-1.435,1.425)
AXLE_Z = .438
TYRE = .426


def wrap(y,u,z=1.0):
    # Viewed from above, both bumpers roll around the corners of the body.
    nose=max(0,1-(y+2.24)/.42)
    tail=max(0,1-(2.265-y)/.43)
    # Pull the underside in from the bumper shoulder to give each end a rounded lower edge.
    low=max(0,min(1,(.74-z)/.41))
    return y+(.16*tail*tail-.19*nose*nose)*(1-u*u)+low*low*(.135*nose*nose-.10*tail*tail)


def arch(y):
    for axle in AXLES:
        d=abs(y-axle)
        if d<=.481:
            return AXLE_Z+sqrt(max(0,.481**2-d*d))
        if d<.515:
            t=(d-.481)/.034
            return (1-t)*AXLE_Z+t*.332
    return .332


def side_point(side,y,z,offset=0):
    # Body section: pulled-in sill, shallow swage, crisp top shoulder.
    w=profile(BODY,y,1)
    top=profile(BODY,y,2)
    # Pull in the rocker and lower doors, then flare the stamped wings around the tyres.
    door_span = exp(-((y-.09)/1.24)**4)
    wing_span = sum(exp(-((y-axle)/.53)**2) for axle in AXLES)
    d=(.049*exp(-((z-.40)/.17)**2)+(.027+.045*door_span)*exp(-((z-.74)/.25)**2)
       +.062*exp(-((z-top)/.075)**2))
    flare = .026*wing_span*exp(-((z-.92)/.17)**2)
    return (side*(w-d+flare+offset),wrap(y,side,z),z)


def face_y(y,x,z=1.0):
    side=side_point(1,y,z)[0]
    return wrap(y,x/side,z)


def face_patch(name,y,outline,depth,finish,*,crown=0.0):
    # Cross-sections follow the curvature across the full width; a large flat
    # polygon here would disappear into the centre of the rolled bumper.
    direction=-1 if y<0 else 1
    levels=sorted(set(z for x,z in outline))
    rows=[]
    inset = .0015 if crown else .0001
    for index,z0 in enumerate(levels):
        z=z0
        if index==0: z+=inset
        if index==len(levels)-1: z-=inset
        intersections=[]
        for (x1,z1),(x2,z2) in zip(outline,outline[1:]+outline[:1]):
            if min(z1,z2)<=z<max(z1,z2):
                intersections.append(x1+(x2-x1)*(z-z1)/(z2-z1))
        if len(intersections)<2:
            continue
        left,right=min(intersections),max(intersections)
        row=[]
        height_fraction=(z-levels[0])/(levels[-1]-levels[0])
        for i in range(31):
            width_fraction=i/30
            x=left+(right-left)*width_fraction
            bulge=crown*4*width_fraction*(1-width_fraction)*sin(pi*height_fraction)
            row.append((x,face_y(y,x,z)+direction*(depth+bulge),z))
        rows.append(row)
    patch=grid(name,rows,finish)
    if direction>0:
        patch.data.flip_normals()
    return patch


def face_line(name,y,points,depth,radius,finish):
    sign=-1 if y<0 else 1
    line=[]
    for (ax,az),(bx,bz) in zip(points,points[1:]):
        segments=max(1,int(abs(bx-ax)/.035))
        for i in range(segments):
            t=i/segments
            x,z=ax+(bx-ax)*t,az+(bz-az)*t
            line.append((x,face_y(y,x,z)+sign*depth,z))
    x,z=points[-1]
    line.append((x,face_y(y,x,z)+sign*depth,z))
    return tube(name,line,radius,finish)


def panel_word(name,word,center,size,angle,finish):
    data=bpy.data.curves.new(name,"FONT")
    data.body=word
    data.size=size
    data.align_x="CENTER"
    data.align_y="CENTER"
    data.materials.append(finish)
    obj=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(obj)
    obj.location=center
    obj.rotation_euler=(pi/2,0,angle)
    return obj


def build():
    root=bpy.data.objects.new("Volva HT-6 patrol",None)
    bpy.context.collection.objects.link(root)
    white=material("XC60 ceramic white",(.89,.91,.89),.26,.25)
    glass=material("XC60 solar glass",(.028,.057,.074),.31,.15)
    black=material("XC60 grille basalt",(.018,.022,.025),.23,.32)
    trim=material("Grained lower cladding",(.032,.038,.043),.09,.55)
    chrome=material("Satin silver mouldings",(.50,.57,.59),.80,.24)
    alloy=material("XC60 machined wheel faces",(.38,.41,.43),.76,.25)
    blue=material("Polis ultramarine",(.014,.092,.455),.11,.31)
    yellow=material("Polis fluorescent lime",(.80,.94,.015),.09,.35,.065)
    ruby=material("Tail lamp XC60 red blade",(.61,.006,.012),.09,.20,.36)
    reflector=material("Bumper reflector red acrylic",(.45,.009,.014),.24,.19)
    reverse=material("Reverse lamp XC60",(.79,.85,.83),.14,.20)
    mirror_lens=material("Mirror indicator frosted lens",(.72,.79,.78),.20,.12)
    plate_diffuser=material("XC60 plate lamp frosted diffuser",(.79,.85,.83),.14,.20)
    led=material("XC60 crystalline DRL",(.85,.94,1),.14,.17,.43)
    amber=material("XC60 amber side repeater",(.96,.39,.03),.14,.19)
    optic=material("Patrol headlamp projector glass",(.24,.34,.41),.09,.16)
    optic_barrel=material("Patrol headlamp graphite barrel",(.036,.049,.058),.32,.29)
    cover=material("Patrol headlamp clear polycarbonate",(.79,.88,.92),.0,.085)
    cover_shader=next(node for node in cover.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    cover_shader.inputs["Alpha"].default_value=.16
    body_ys=sorted({-2.24+(2.265+2.24)*i/155 for i in range(156)}|
                   {axle+s*r for axle in AXLES for s in [-1,1] for r in [.481,.515]})
    for side in [-1,1]:
        rows=[]
        for y in body_ys:
            lower,upper=arch(y),profile(BODY,y,2)
            rows.append([side_point(side,y,lower+(upper-lower)*i/16) for i in range(17)])
        skin=grid("Pressed door skin and quarter panels",rows,white)
        if side>0:
            skin.data.flip_normals()
        for axle in AXLES:
            rows=[]
            for i in range(61):
                a=-.19+(pi+.38)*i/60
                row=[]
                for r,dx in [(.449,-.023),(.454,.009),(.470,.022),(.488,.013),(.497,-.002)]:
                    y=axle+r*cos(a)
                    row.append(side_point(side,y,AXLE_Z+r*sin(a),dx))
                rows.append(row)
            border = grid("Wheel arch protection",rows,trim)
            if side < 0:
                border.data.flip_normals()
            liner_rows = []
            for index in range(49):
                angle = pi * index / 48
                outer_y = axle + .475*cos(angle)
                outer_z = AXLE_Z + .475*sin(angle)
                liner_rows.append([
                    side_point(side,outer_y,outer_z,-.010),
                    (side*.90,axle+.510*cos(angle),AXLE_Z+.510*sin(angle)),
                    (side*.73,axle+.528*cos(angle),AXLE_Z+.528*sin(angle)),
                ])
                if axle > 0:
                    liner_rows[-1].append((side*.73,axle+.365*cos(angle),AXLE_Z+.365*sin(angle)))
            liner = grid("Recessed wheelhouse liner",liner_rows,RUBBER)
            if side > 0:
                liner.data.flip_normals()
        cube("Rear wheelhouse lower closure", (side*.853,1.937,.331),
             (.260,.068,.296), RUBBER, .015)
        cube("Rear wheelhouse inboard return", (side*.762,1.821,.315),
             (.085,.267,.291), RUBBER, .012)
        flap = cube("Rear wheel splash guard", (side*.927,1.947,.299),
                    (.171,.071,.203), trim, .023)
        flap.rotation_euler.x = .18
        cube("Splash guard upper attachment", (side*.935,1.944,.389),
             (.164,.066,.059), trim, .014)
        # Long scalloped side sill below the actual door cut lines.
        rocker = grid("Sculpted rocker cladding",[[side_point(side,y,z,dx) for z,dx in [
            (.339,.004),(.364,.020),(.417,.032),(.453,.019),(.469,.003)]]
            for y in [-.907,-.84,-.64,-.4,-.14,.12,.38,.65,.84,.905]],trim)
        if side > 0:
            rocker.data.flip_normals()
        tube("Satin rocker edge",[side_point(side,y,.452,.024)
             for y in [-.84,-.64,-.40,-.14,.12,.38,.65,.84]],.009,chrome)
        for path in [[(-.90,1.32),(-.97,1.19),(-.985,.86),(-.896,.55),
                      (-.81,.468),(-.15,.45),(.145,.466),(.168,.62),(.158,1.065),(.15,1.335)],
                     [(.168,.466),(.63,.473),(.795,.518),(.905,.68),(1.019,.939),
                      (1.115,1.09),(1.137,1.26),(1.164,1.353)]]:
            tube("Door reveal",[side_point(side,y,z,.012) for y,z in path],.0035,trim)
        for y in [.011,.971]:
            at=side_point(side,y,1.240,.009)
            oval("Door handle recess",at,(.010,.111,.034),trim)
            oval("Flush painted handle",(at[0]+side*.013,y-.005,1.25),(.018,.091,.019),white)
        # Apply transfers to the compound side shape, not to flat boards.
        for column in range(6):
            begin=-1.007+.337*column
            for row in range(2):
                z=.75+.153*row
                points=[[side_point(side,begin+.334*k/16,z+.150*h/6,.0065)
                         for h in range(7)] for k in range(17)]
                panel = grid("Retroreflective Battenburg panel",points,blue if (row+column)%2==0 else yellow)
                if side > 0:
                    panel.data.flip_normals()
        for name,start,end,floor in [
            ("Front wing blue reflector",-2.13,-1.035,.91),
            ("Rear quarter blue reflector",1.184,2.095,.94),
        ]:
            points=[]
            for column in range(25):
                t=column/24
                y=start+(end-start)*t
                top=profile(BODY,y,2)-.026
                edge_taper=.055*abs(2*t-1)**8
                low=min(top-.038,max(floor,arch(y)+.095)+edge_taper)
                points.append([side_point(side,y,low+(top-low)*row/4,.008)
                               for row in range(5)])
            transfer=grid(name,points,blue)
            uv=transfer.data.uv_layers.new(name="Reflector UV")
            for loop in transfer.data.loops:
                column,row=divmod(loop.vertex_index,5)
                uv.data[loop.index].uv=(column/24,row/4)
            if side>0:
                transfer.data.flip_normals()
        at=side_point(side,-.41,1.154,.022)
        panel_word("Patrol door lettering","POLIS",at,.230,side*pi/2,blue)
        at=side_point(side,.68,1.168,.018)
        panel_word("Unit fleet identifier","31-5130",at,.065,side*pi/2,blue)

    # Two end caps share the stamped sides and rolled edges of the hood and rear deck.
    def deck(y,u):
        w=side_point(1,y,profile(BODY,y,2))[0]
        shoulder=profile(BODY,y,2)
        center=profile(BODY,y,3)
        value=shoulder+(center-shoulder)*(1-u**4)
        if y<-.885:
            # The crease follows the bonnet cut line and broadens into the wings at the cowl.
            travel = (y + 2.24) / 1.355
            span = abs(u)
            crease = .60 + .20 * travel
            crown = .068 * exp(-((span - crease) / .16)**2)
            centre_dish = .014 * exp(-(span / .36)**2)
            value += (crown - centre_dish) * sin(pi * travel) * (1 - span**6)
        return (w*u,wrap(y,u),value)

    for start,end,label in [(-2.24,-.885,"Twin-ridge clamshell bonnet"),(1.875,2.265,"Tailgate shoulder")]:
        grid(label,[[deck(start+(end-start)*i/34,j/20) for j in range(-20,21)]
                    for i in range(35)],white)
    for y in [BODY[0][0],BODY[-1][0]]:
        rows=[]
        for j in range(-24,25):
            u=j/24
            row=[]
            for i in range(15):
                t=i/14
                z=.332+t*(profile(BODY,y,2)-.332)
                p=side_point(1,y,z)
                row.append((u*p[0],wrap(y,u,z),z+t**5*(deck(y,u)[2]-profile(BODY,y,2))))
            rows.append(row)
        cap=grid("Wrapped bumper stamping",rows,white)
        if y<0:
            cap.data.flip_normals()
    for side in [-1,1]:
        points=[]
        for i in range(31):
            t=i/30
            x,y,z=deck(-2.21+1.29*t,side*(.60+.20*t))
            points.append((x,y,z+.003))
        tube("Bonnet shutline",points,.0048,trim)

    # Follow the stamped bonnet rather than bridging it with flat decals.
    for side in [-1,1]:
        rows=[]
        for i in range(25):
            t=i/24
            y=-2.185+.92*t
            inner=.49-.07*t
            outer=.78+.10*t
            row=[]
            for j in range(9):
                x,dy,z=deck(y,side*(inner+(outer-inner)*j/8))
                row.append((x,dy,z+.006))
            rows.append(row)
        decal=grid("Blue bonnet shoulder transfer",rows,blue)
        if side<0:
            decal.data.flip_normals()
    hood_font = panel_word("Bonnet police legend source","POLIS",(0,0,0),.245,0,blue)
    mesh = bpy.data.meshes.new_from_object(hood_font.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    legend = bpy.data.objects.new("Bonnet police legend",mesh)
    bpy.context.collection.objects.link(legend)
    for vertex in mesh.vertices:
        x = vertex.co.x
        y = -1.86 + vertex.co.y
        width = deck(y,1)[0]
        vertex.co = deck(y,x/width)
        vertex.co.z += .009
    bpy.data.objects.remove(hood_font,do_unlink=True)

    # A continuous cabin skin follows the narrowing roof, swept screen and rear spoiler.
    # Each row carries a curved windscreen, a different rear rake, and flush side glass.
    cabin_rows=[(1.32,.950,-1.14,2.115),(1.395,.932,-1.105,2.105),
                (1.448,.908,-1.050,2.08),(1.605,.866,-.927,2.017),
                (1.800,.818,-.738,1.896),(1.884,.773,-.641,1.819),
                (1.918,.742,-.586,1.769),(1.940,.684,-.509,1.703)]
    def outline(row):
        z,w,yf,yr=row
        return [(w*u,y,z+h) for u,y,h in [(-1,yf+.145,0),(-.92,yf+.025,.01),
              (-.60,yf-.05,.019),(0,yf-.087,.030),(.60,yf-.05,.019),(.92,yf+.025,.01),
              (1,yf+.145,0),(1,yr-.17,0),(.88,yr-.028,.01),(0,yr+.028,.02),
              (-.88,yr-.028,.01),(-1,yr-.17,0)]]
    from build_vehicles import profile_loft
    canopy=profile_loft("Curved glazing and pressed roof",[outline(row) for row in cabin_rows],white,None,unwrap=True)
    canopy["xc_batch"]=canopy.name
    cabin_glass=material("Laminated blue grey windshield",(.092,.18,.21),.11,.22)
    cabin_glass.diffuse_color=(.092,.18,.21,.26)
    next(node for node in cabin_glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.26
    cabin_glass.surface_render_method="DITHERED"
    canopy.data.materials.append(cabin_glass)
    for poly in canopy.data.polygons:
        row,col=divmod(poly.index,12)
        if 2<=row<=4 and col in (0,1,2,3,4,6,8,9,11):
            poly.material_index=1
    # Keep the roof cap and open the underside of the glazing to the footwells.
    cabin_mesh = bmesh.new()
    cabin_mesh.from_mesh(canopy.data)
    lower_cap = next(face for face in cabin_mesh.faces
                     if len(face.verts) == 12 and face.calc_center_median().z < 1.4)
    cabin_mesh.faces.remove(lower_cap)
    cabin_mesh.to_mesh(canopy.data)
    cabin_mesh.free()
    # Project the rounded rear glazing seal onto the swept tailgate glass.
    seal_corners = [(-.699,1.479),(-.715,1.496),(-.624,1.868),(-.605,1.884),
                    (.605,1.884),(.624,1.868),(.715,1.496),(.699,1.479)]
    seal_path = []
    for (x0,z0),(x1,z1) in zip(seal_corners,seal_corners[1:]+seal_corners[:1]):
        samples = max(2,round(Vector((x1-x0,z1-z0)).length/.044))
        for sample in range(samples):
            alpha = sample/samples
            x,z = x0+alpha*(x1-x0), z0+alpha*(z1-z0)
            hit,point,_,_ = canopy.ray_cast((x,3,z),(0,-1,0))
            if not hit:
                raise ValueError("Rear window seal missed the tailgate")
            seal_path.append((point.x,point.y+.004,point.z))
    rear_window_seal = tube("Rear window perimeter seal",seal_path,.009,RUBBER)
    rear_window_seal.data.splines[0].use_cyclic_u = True
    def cabin_point(side,u,i,dx=0):
        z,w,f,a=cabin_rows[i]
        return (side*(w+dx),f+.145+u*(a-.17-f-.145),z)
    def window_reflector(name, rows, flip):
        panel = grid(name, rows, yellow)
        uv = panel.data.uv_layers.new(name="Reflector UV")
        width = len(rows[0])
        for loop in panel.data.loops:
            row, column = divmod(loop.vertex_index, width)
            uv.data[loop.index].uv = (column/(width-1), row/(len(rows)-1))
        if flip:
            panel.data.flip_normals()
        return panel

    # Tuck the shoulder up to the sill underneath the windows.
    for side in [-1,1]:
        rows=[]
        for i in range(61):
            y=-1.10+3.09*i/60
            z=profile(BODY,y,2)
            rows.append([side_point(side,y,z), (side*.936,y,z+.008),
                         (side*.895,y,1.46)])
        grid("Shoulder ledge below daylight opening",rows,white)
        for title,u,half_width,finish in [("B pillar",.431,.038,black),
                            ("Rear door divider",.762,.022,black),("Rear pillar",.952,.049,white)]:
            grid(title,[[cabin_point(side,u-half_width,i,.007),cabin_point(side,u+half_width,i,.007)]
                        for i in range(2,6)],finish)
        # Keep a narrow dark gap over the door seam between the two transfers.
        for start,end in [(.401,.426),(.437,.461),(.747,.777),(.919,.964)]:
            window_reflector("Pillar reflector", [[cabin_point(side,u,i,.010)
                for u in (start,end)] for i in range(2,6)],side<0)
        window_reflector("Roof edge reflector", [
            [cabin_point(side,u,5,.010),cabin_point(side,u,6,.010)]
            for u in (.025,.20,.41,.62,.82,.966)],side>0)
        for level in [2,5]:
            tube("Daylight opening bright edge",[cabin_point(side,u/28,level,.006)
                                                 for u in range(29)],.009,chrome)
        tube("Mirror pedestal",[(side*.922,-.759,1.39),(side*.987,-.770,1.443),
                                (side*1.045,-.761,1.471)],.029,black)
        # Dark housing carries a separate painted cap and a glazed rear face.
        barrel=[(-.901,1.060,.047,.047),(-.873,1.074,.089,.065),
                (-.815,1.081,.109,.075),(-.737,1.081,.109,.076),
                (-.663,1.079,.103,.071),(-.648,1.079,.097,.065)]
        def mirror_ring(row, angles, lift=0):
            y,x,rx,rz=row
            return [(side*(x+(rx+lift)*cos(angle)),y,1.505+(rz+lift)*sin(angle))
                    for angle in angles]
        grid("Mirror dark housing",[mirror_ring(row,[tau*i/24 for i in range(24)])
                                    for row in barrel],trim,closed=True)
        angles=[(.06+i*(pi-.12)/12) for i in range(13)]
        if side > 0:
            angles.reverse()
        grid("Mirror painted cap",[mirror_ring(row,angles,.0025) for row in barrel[1:5]],white)
        oval("Mirror glass seal",(side*1.079,-.647,1.505),(.094,.009,.061),black)
        oval("Mirror glass",(side*1.079,-.637,1.505),(.087,.004,.054),glass)
        tube("Mirror indicator optic",[(side*1.169,-.851,1.510),(side*1.191,-.807,1.508),
                                      (side*1.192,-.759,1.508),(side*1.182,-.719,1.507)],.008,mirror_lens)
        oval("Mirror camera mount",(side*1.086,-.765,1.433),(.026,.020,.013),black)
        oval("Mirror camera lens",(side*1.087,-.762,1.422),(.010,.010,.004),glass)
    for side in [-1,1]:
        x = side*.37
        oval("Front wiper pivot",(x,-1.129,1.421),(.025,.020,.023),trim)
        tube("Front wiper arm",[(x,-1.141,1.433),(x+.092,-1.128,1.475),
                                (x+.18,-1.101,1.505)],.009,black)
        tube("Front wiper blade",[(x+.025,-1.123,1.441),(x+.18,-1.087,1.505),
                                  (x+.32,-1.025,1.588)],.007,trim)
        tube("Roof luggage rail",[(side*.651,-.487,1.979),(side*.66,-.368,2.014),
                                  (side*.663,1.489,2.018),(side*.65,1.633,1.969)],.019,chrome)
    grid("Tailgate roof spoiler",[[ (u*w,y,z+.015*(1-u*u)) for u in [-1,-.7,0,.7,1]]
                                  for w,y,z in [(.686,1.63,1.96),(.731,1.79,1.949),
                                                (.752,1.937,1.924),(.72,1.945,1.891)]],white)

    # Return the trailing lip toward the glass and seat the washer below it.
    grid("Roof spoiler lower return", [[(u*w,y,z+.015*(1-u*u)) for u in [-1,-.7,0,.7,1]]
                                      for w,y,z in [(.72,1.945,1.891),(.714,1.911,1.877),
                                                    (.695,1.830,1.855),(.657,1.766,1.854)]],trim)
    cube("Rear washer mount",(.055,1.877,1.875),(.035,.034,.013),black,.004)
    oval("Rear washer jet",(.055,1.891,1.867),(.008,.010,.006),black)
    oval("Rear washer nozzle recess",(.055,1.898,1.865),(.003,.003,.002),trim)

    # Keep the footwells below the seat runners, with room for the center tunnel.
    cabin_floor=material("Cabin charcoal carpet",(.052,.057,.061),0.0,.91)
    upholstery=material("Cabin slate upholstery",(.115,.124,.135),0.0,.67)
    cube("Cabin floor",(0,.38,.468),(1.65,2.81,.104),cabin_floor,.047)
    cube("Cabin center tunnel",(0,.19,.573),(.23,1.71,.13),trim,.045)
    cube("Rear bench cushion",(0,.75,.755),(1.47,.60,.16),upholstery,.061)
    cube("Dashboard cowl",(0,-.906,1.386),(1.70,.37,.14),trim,.067)
    cube("Patrol lower dashboard fascia",(0,-.725,1.203),(1.61,.14,.245),trim,.041)
    cube("Patrol footwell bulkhead",(0,-.856,.820),(1.72,.13,.79),cabin_floor,.047)
    display = material("Patrol dashboard smoked display",(.019,.032,.044),.16,.27)
    satin = material("Patrol dashboard satin trim",(.27,.29,.31),.64,.38)
    cube("Patrol instrument hood",(.43,-.806,1.468),(.44,.195,.114),trim,.042)
    cube("Patrol instrument bezel",(.43,-.710,1.465),(.372,.030,.091),black,.010)
    cube("Patrol instrument glass",(.43,-.691,1.465),(.337,.012,.066),display,.004)
    cube("Patrol center stack",(0,-.743,1.310),(.357,.132,.276),trim,.034)
    cube("Patrol center display bezel",(0,-.671,1.333),(.207,.026,.228),black,.009)
    cube("Patrol center display glass",(0,-.654,1.337),(.174,.012,.198),display,.004)
    for side in (-1,1):
        x = side*.145
        cube("Patrol vertical vent surround",(x,-.674,1.355),(.063,.028,.176),satin,.010)
        cube("Patrol vertical vent recess",(x,-.656,1.355),(.046,.016,.155),black,.005)
        for offset in (-.012,0,.012):
            cube("Patrol vertical vent blade",(x+offset,-.646,1.355),
                 (.004,.010,.135),trim,.0015)
        cube("Patrol vent adjustment tab",(x,-.638,1.355),(.026,.010,.010),satin,.003)
    for x,width in ((-.477,.52),(.478,.54)):
        cube("Patrol satin dash inlay",(x,-.725,1.353),(width,.030,.021),satin,.006)
    # The imported driver anchor is at positive X, with the bonnet along -Y.
    steering_center = Vector((.43,-.487,1.336))
    rake = .37
    bpy.ops.mesh.primitive_torus_add(major_radius=.157,minor_radius=.017,
        major_segments=48,minor_segments=12,location=steering_center,
        rotation=(pi/2+rake,0,0))
    rim = bpy.context.object
    rim.name = "Patrol steering rim"
    rim["xc_batch"] = rim.name
    rim.data.materials.append(trim)
    for face in rim.data.polygons:
        face.use_smooth = True
    column = cube("Patrol steering column",(.43,-.592,1.327),(.081,.222,.074),black,.025)
    column.rotation_euler.x = .085
    hub = cube("Patrol steering hub",steering_center,(.119,.043,.082),trim,.016)
    hub.rotation_euler.x = rake
    for side in (-1,1):
        cube("Patrol lateral steering spoke",(.43+side*.095,-.487,1.336),
             (.109,.035,.038),satin,.012)
        controls = cube("Patrol steering control bank",
                        (.43+side*.085,-.464,1.343),(.049,.016,.029),black,.006)
        controls.rotation_euler.x = rake
    lower_spoke = cube("Patrol lower steering spoke",
        (.43,-.487+.087*sin(rake),1.336-.087*cos(rake)),(.042,.038,.123),satin,.013)
    lower_spoke.rotation_euler.x = rake
    for x in [-.430,.430]:
        for offset in [-.145,.145]:
            cube("Front seat floor pedestal",(x+offset,-.265,.588),(.065,.36,.15),black,.014)
        cube("Front seat runner",(x,-.265,.678),(.374,.39,.11),black,.025)
        cube("Front seat cushion",(x,-.265,.753),(.51,.52,.13),upholstery,.052)
        for side in [-1,1]:
            cube("Front seat side bolster",(x+side*.218,-.265,.797),
                 (.080,.456,.072),upholstery,.033)
        for y in [-.03,1.06]:
            seatback=cube("Upholstered backrest",(x,y,1.131),(.61,.163,.63),upholstery,.073)
            seatback.rotation_euler.x=-.12
            cube("Cabin head restraint",(x,y+.040,1.504),(.284,.129,.185),trim,.062)
    unlit_blue=material("Emergency bar blue polycarbonate",(.017,.087,.25),.13,.24)
    front=BODY[0][0]
    # Sixteen sided rounded trapezoid, gently bowed back to meet the side intakes.
    grille=[(-.460,1.126),(-.410,1.151),(.410,1.151),(.460,1.126),(.468,1.08),
            (.421,.826),(.38,.789),(-.38,.789),(-.421,.826),(-.468,1.08)]
    face_patch("Grille intake cavity",front,grille,.021,black)
    face_line("Grille satin edge",front,grille+[grille[0]],.032,.012,chrome)
    vane_finish=material("Patrol grille graphite",(.033,.039,.045),.23,.42)
    for k in range(-9,10):
        center=k*.043
        vertices=[]
        # A shallow waist and satin leading edge catch the light on each vane.
        for z,spread,tip in [(.812,.95,.038),(.858,.97,.040),
                             (.994,1.0,.030),(1.112,1.025,.043),(1.136,1.03,.044)]:
            x=center*spread
            for offset,depth in [(-.007,.019),(.007,.019),(.008,tip-.006),
                                 (.004,tip),(-.004,tip),(-.008,tip-.006)]:
                vx=x+offset
                vertices.append((vx,face_y(front,vx,z)-depth,z))
        faces=[tuple(range(6))]
        for row in range(4):
            for i in range(6):
                j=(i+1)%6
                faces.append((6*row+i,6*(row+1)+i,6*(row+1)+j,6*row+j))
        faces.append(tuple(reversed(range(24,30))))
        mesh=bpy.data.meshes.new("Patrol grille vane")
        mesh.from_pydata(vertices,[],faces)
        mesh.update()
        uv=mesh.uv_layers.new(name="Vane UV")
        for polygon in mesh.polygons:
            for loop_index in polygon.loop_indices:
                row,corner=divmod(mesh.loops[loop_index].vertex_index,6)
                if len(polygon.vertices)==6:
                    uv.data[loop_index].uv=(.5+.45*cos(tau*corner/6),.5+.45*sin(tau*corner/6))
                else:
                    seam=polygon.index%6==0 and corner==0
                    uv.data[loop_index].uv=((6 if seam else corner)/6,row/4)
        mesh.materials.append(vane_finish)
        vane=bpy.data.objects.new("Patrol grille vane",mesh)
        bpy.context.collection.objects.link(vane)
    face_line("Diagonal grille brace",front,[(-.37,.845),(-.19,.905),
              (.19,1.036),(.414,1.119)],.052,.011,chrome)
    face_patch("Circular grille badge backing",front,
               [(cos(tau*i/32)*.073,.978+sin(tau*i/32)*.073) for i in range(32)],.068,black)
    face_line("Circular badge rim",front,
              [(cos(tau*i/32)*.075,.978+sin(tau*i/32)*.075) for i in range(33)],.079,.007,chrome)
    face_line("Volva grille chevron",front,[(-.039,1.002),(0,.953),(.039,1.002)],
              .081,.006,chrome)
    face_patch("Lower bumper intake",front,[(-.706,.532),(-.641,.694),(-.549,.723),
              (.549,.723),(.641,.694),(.706,.532),(.657,.498),(-.657,.498)],.023,trim)
    for z in [.553,.604,.654]:
        face_line("Air intake slat",front,[(-.598,z),(-.28,z),(.28,z),(.598,z)],.035,.007,black)
    face_line("Skid plate satin edge",front,[(-.558,.461),(-.378,.437),(.378,.437),(.558,.461)],.017,.015,chrome)
    for x in [-.45,-.27,-.09,.09,.27,.45]:
        face_line("Lower grille vertical separator",front,[(x,.527),(x,.692)],.037,.005,trim)
    def parking_sensor(label,y,x,z,depth):
        for part, radius, offset, finish in (
            ("seal",.019,0,black),
            ("face",.013,.004,white),
        ):
            circle = [(x+radius*cos(k*tau/16),z+radius*sin(k*tau/16)) for k in range(16)]
            face_patch(f"{label} parking sensor {part}",y,circle,depth+offset,finish)

    for side in [-1,1]:
        def mirror(points):
            return [(side*x,z) for x,z in points]
        for sensor_x, sensor_z in ((.528,.755),(.747,.588)):
            parking_sensor("Front",front,side*sensor_x,sensor_z,.019)
        # The outboard air pockets turn up toward the lamps at the bumper corners.
        pocket = mirror([(.665,.704),(.716,.855),(.786,.887),(.822,.861),
                         (.825,.741),(.803,.525),(.718,.505),(.692,.631)])
        face_patch("Corner intake recess",front,pocket,.024,trim)
        face_line("Intake return lip",front,pocket[1:6],.036,.009,white)
        for z in (.716,.766,.816):
            face_line("Corner intake vane",front,mirror([(.717,z),(.757,z+.007),(.789,z+.016)]),
                      .038,.006,black)
        face_patch("Fluorescent front bumper transfer",front,mirror([
            (.487,.887),(.666,.875),(.786,.914),(.792,.878),(.723,.806),(.492,.791)]),
            .014,yellow)
        face_patch("Headlamp washer cap",front,mirror([
            (.602,.919),(.651,.927),(.653,.902),(.604,.894)]),.02,white)
        outline_pts=mirror([(.471,1.113),(.528,1.157),(.693,1.169),(.758,1.165),(.800,1.127),
                            (.783,1.035),(.696,1.015),(.539,1.041),(.476,1.071)])
        face_patch("Headlight swept recess",front,outline_pts,.035,black)
        face_patch("Headlight lower chrome reflector",front,mirror([
            (.525,1.068),(.650,1.060),(.744,1.075),(.750,1.052),(.683,1.031),(.531,1.054)]),.043,chrome)
        face_line("Headlamp weather seal",front,outline_pts+[outline_pts[0]],.052,.007,black)
        face_line("Thor horizontal light guide",front,mirror([(.487,1.091),(.61,1.099),(.73,1.110),(.782,1.118)]),.046,.009,led)
        face_line("Thor light upper prong",front,mirror([(.587,1.096),(.610,1.114),(.623,1.141)]),.046,.009,led)
        face_line("Thor light lower prong",front,mirror([(.589,1.097),(.604,1.078),(.607,1.057)]),.046,.009,led)
        # The dark outer lens and amber repeater wrap onto the front wing.
        corner=[(side*.762,face_y(front,.762,1.105)-.042,1.105)]
        for k in range(9):
            y=front+.255*k/8
            z=1.107+.045*k/8
            corner.append(side_point(side,y,z,.007))
        grid("Headlamp outer wing lens",[[ (x,y,z-.040*(1-k/10)),(x,y,z+.030*(1-k/10))]
            for k,(x,y,z) in enumerate(corner)],glass)
        tube("Front amber indicator",corner[6:],.006,amber)
        for x,z,radius in [(.666,1.077,.025),(.720,1.087,.028)]:
            face=face_y(front,x,z)
            barrel_part=oval("Patrol projector barrel",(side*x,face-.045,z),
                            (radius*1.14,.014,radius*.81),optic_barrel,segments=24,rings=12)
            collar_part=oval("Patrol projector collar",(side*x,face-.054,z),
                            (radius,.010,radius*.71),chrome,segments=24,rings=12)
            optic_part=oval("Patrol projector lens",(side*x,face-.061,z),
                           (radius*.65,.009,radius*.52),optic,segments=24,rings=12)
            for part in (barrel_part, collar_part, optic_part):
                for vertex in part.data.vertices:
                    vertex.co = Vector(component * scale for component, scale in zip(vertex.co, part.scale))
                part.scale = (1, 1, 1)
        clear_outline=mirror([(.480,1.112),(.532,1.151),(.691,1.163),(.754,1.159),
                              (.791,1.124),(.775,1.041),(.696,1.022),(.543,1.047),(.483,1.074)])
        lens=face_patch("Patrol headlamp molded cover",front,clear_outline,.055,cover,crown=.066)
        uv=lens.data.uv_layers.new(name="Cover UV")
        for loop in lens.data.loops:
            point=lens.data.vertices[loop.vertex_index].co
            uv.data[loop.index].uv=((abs(point.x)-.47)/.33,(point.z-1.0)/.18)
        solid=lens.modifiers.new("Polycarbonate thickness","SOLIDIFY")
        solid.thickness=.0025
        solid.offset=0.0
        face_line("Corner intake bright return",front,mirror([(.718,.517),(.79,.536),(.802,.643)]),.031,.006,chrome)
    cube("Front registration plate holder",(0,front-.220,.719),(.489,.023,.115),black,.009)
    cube("Front registration plate",(0,front-.235,.719),(.469,.018,.098),white,.005)
    panel_word("Front registration","AXL 060",(0,front-.246,.719),.062,0,black)
    cube("Front plate country field",(-.212,front-.245,.719),(.028,.003,.081),blue,.002)
    panel_word("Front plate country code","S",(-.212,front-.248,.700),.024,0,white)
    for x in [-.172,.172]:
        oval("Front plate screw head",(x,front-.246,.750),(.007,.004,.007),chrome)
        cube("Front plate screw slot",(x,front-.250,.750),(.009,.001,.0015),trim,.0004)

    rear=BODY[-1][0]
    for side in [-1,1]:
        # One continuous L-shaped blade across the D pillar, shoulder and the tailgate.
        spine=[]
        for i in range(6,1,-1):
            z,w,f,a=cabin_rows[i]
            spine.append((side*w*.971,a-.068,z))
        spine += [(side*.913,2.134,1.435),(side*.929,2.211,1.381),
                  (side*.891,2.270,1.350)]
        for x in [.854,.79,.72,.623,.496]:
            spine.append((side*x,face_y(rear,x)+.018,1.347+.014*(x-.5)/.35))
        # Reflective flashes on the inside of the rear lamp lens.
        border = []
        for row in cabin_rows[2:6]:
            ring = outline(row)
            center, shoulder, corner = (Vector(ring[k]) for k in (9,8,7))
            inside = center.lerp(shoulder,.82/.88)
            outside = shoulder.lerp(corner,(.90-.88)/.12)
            border.append([(side*point.x,point.y+.005,point.z) for point in (inside,shoulder,outside)])
        window_reflector("Rear glass reflector",border,side>0)
        sections=[[(x+side*dx,y+dy,z+dz) for dx,dy,dz in [
            (-.026,-.013,-.024),(.020,-.014,-.032),(.023,.018,-.009),
            (.012,.023,.029),(-.025,.010,.032)]] for x,y,z in spine]
        profile_loft("Tail lamp shoulder and pillar",sections,ruby,None)
        face_patch("Tailgate combination lens",rear,[(side*x,z) for x,z in [
            (.51,1.315),(.81,1.326),(.858,1.295),(.811,1.229),(.660,1.244),(.52,1.265)]],.020,trim)
        face_line("Tail lamp lower light guide",rear,[(side*.53,1.288),(side*.70,1.282),
                  (side*.807,1.269)],.034,.010,ruby)
        face_line("Reversing light",rear,[(side*.70,1.257),(side*.785,1.251)],.037,.009,reverse)
        face_line("Rear indicator lens",rear,[(side*.56,1.268),(side*.618,1.263),
                  (side*.674,1.258)],.041,.007,amber)
        face_line("Liftgate shut line",rear,[(side*.573,1.405),(side*.585,1.366),(side*.504,1.312),
                  (side*.505,1.25),(side*.708,1.194),(side*.716,.882),(side*.64,.785),
                  (side*.48,.763)],.008,.005,trim)
        bezel=[(.635,.659),(.773,.664),(.842,.682),(.822,.706),(.638,.691)]
        lens=[(.646,.665),(.773,.670),(.831,.685),(.817,.700),(.648,.686)]
        face_patch("Rear reflector surround",rear,[(side*x,z) for x,z in bezel],.025,trim)
        face_patch("Rear bumper reflector",rear,[(side*x,z) for x,z in lens],.029,reflector)
    oval("Rear wiper spindle gasket",(.205,2.102,1.495),(.037,.017,.031),black)
    oval("Rear wiper pivot cap",(.205,2.122,1.495),(.029,.020,.023),trim)
    tube("Rear wiper arm",[(.205,2.136,1.495),(.146,2.151,1.514),
                         (-.160,2.134,1.518)],.011,trim)
    tube("Rear wiper blade carrier",[(.087,2.118,1.512),(-.160,2.116,1.518),
                                   (-.421,2.088,1.524)],.009,trim)
    tube("Rear wiper rubber edge",[(.087,2.110,1.506),(-.160,2.108,1.512),
                                 (-.421,2.080,1.518)],.005,black)
    cube("High brake lamp seal",(0,1.940,1.906),(.563,.020,.034),black,.008)
    cube("Centre brake lamp",(0,1.952,1.906),(.54,.017,.024),ruby,.006)
    panel_word("Volva tailgate lettering","V O L V A",(0,rear+.173,1.316),.066,pi,chrome)
    for side, legend in [(1,"POLIS"),(-1,"31-5130")]:
        face_patch("Tailgate blue identity panel",rear,[(side*x,z) for x,z in [
            (.284,1.317),(.484,1.317),(.535,1.269),(.48,1.231),(.287,1.242)]],.023,blue)
        x=side*.395
        panel_word("Tailgate police lettering" if legend=="POLIS" else "Tailgate fleet marking",legend,(x,face_y(rear,x,1.275)+.039,1.275),
                   .046 if legend=="POLIS" else .039,pi,white)
    for lo,hi,finish in [(-.68,-.305,blue),(-.305,.305,yellow),(.305,.68,blue)]:
        face_patch("Tailgate horizontal reflective band",rear,[
            (lo, .887),(hi,.887),(hi,.792),(lo,.792)],.014,finish)
    # The release and plate lights sit underneath the shallow tailgate brow.
    cube("Tailgate release garnish",(0,rear+.157,1.084),(.414,.079,.065),trim,.018)
    cube("Tailgate release switch bezel",(-.092,rear+.194,1.068),(.096,.018,.030),black,.007)
    cube("Tailgate rubber release pad",(-.092,rear+.204,1.068),(.074,.006,.017),trim,.0025)
    oval("Reversing camera housing",(0,rear+.187,1.086),(.044,.018,.019),trim)
    oval("Reversing camera lens",(0,rear+.205,1.086),(.012,.006,.010),glass)
    face_patch("Plate recess",rear,[(-.315,1.059),(.315,1.059),(.29,.889),(-.29,.889)],.013,trim)
    cube("Rear registration plate holder",(0,rear+.175,.977),(.532,.021,.124),black,.011)
    cube("Rear registration plate",(0,rear+.189,.977),(.510,.020,.107),white,.009)
    panel_word("Rear registration","AXL 060",(0,rear+.201,.977),.069,pi,black)
    cube("Rear plate country field",(.230,rear+.200,.977),(.030,.003,.086),blue,.002)
    panel_word("Rear plate country code","S",(.230,rear+.203,.957),.027,pi,white)
    for x in [-.189,.189]:
        oval("Rear plate screw head",(x,rear+.201,1.012),(.007,.004,.007),chrome)
        cube("Rear plate screw slot",(x,rear+.205,1.012),(.009,.001,.0015),trim,.0004)
    for x in [-.143,.143]:
        cube("Rear plate lamp housing",(x,rear+.181,1.052),(.064,.046,.023),trim,.006)
        cube("Rear plate lamp diffuser",(x,rear+.194,1.043),(.048,.020,.006),plate_diffuser,.002)
    face_patch("Rear diffuser",rear,[(-.85,.49),(-.75,.586),(-.43,.57),(.43,.57),(.75,.586),
              (.85,.49),(.75,.374),(-.75,.374)],.026,trim)
    face_line("Rear satin sill protector",rear,[(-.73,.557),(-.46,.526),(.46,.526),(.73,.557)],.039,.008,chrome)
    for side in [-1,1]:
        x=side*.575
        outlet=[(x-.126,.465),(x-.107,.493),(x+.108,.493),(x+.126,.470),
                (x+.103,.414),(x-.104,.414),(x-.126,.465)]
        face_patch("Recessed exhaust surround",rear,outlet,.042,black)
        face_line("Exhaust satin bezel",rear,outlet,.050,.007,chrome)
        for x in (.31,.59):
            parking_sensor("Rear",rear,side*x,.686,.015)
    for side in [-1,1]:
        for y in AXLES:
            before=set(bpy.context.scene.objects)
            def ring(profile_points,finish,label):
                rings=[[(side*x,y+r*cos(tau*i/56),AXLE_Z+r*sin(tau*i/56))
                       for i in range(56)] for x,r in profile_points]
                profile_loft(label,rings+[rings[0]],finish,None,close_ends=False)
            tread_profile = [(.851,.29),(.84,.346),(.854,.392),(.879,.418),(.908,TYRE)]
            for center in (.927,.951,.975):
                tread_profile.extend([(center-.006,TYRE),(center-.004,TYRE-.008),
                                      (center+.004,TYRE-.008),(center+.006,TYRE)])
            tread_profile.extend([(.993,TYRE),(1.024,.413),(1.049,.378),(1.051,.337),(1.035,.287)])
            ring(tread_profile,RUBBER,"Touring tire with three rain grooves")
            ring([(1.035,.276),(1.050,.285),(1.058,.290),(1.060,.272),(1.039,.255)],alloy,"Rolled rim")
            cylinder("Brake rotor",(side*1.001,y,AXLE_Z),.238,.022,chrome,vertices=36)
            for k in range(5):
                a=tau*k/5
                for branch in [-1,1]:
                    outline2=[(.059,.011),(.091,.012+branch*.002),(.244,.041+branch*.044),
                              (.279,.042+branch*.050),(.273,.019+branch*.053),(.106,-.013)]
                    points=[]
                    for x in [1.045,1.065]:
                        points.append([(side*x,y+r*cos(a)-d*sin(a),AXLE_Z+r*sin(a)+d*cos(a))
                                       for r,d in outline2])
                    profile_loft("Bifurcated wheel spoke",points,alloy,None)
            cylinder("Centre cap",(side*1.064,y,AXLE_Z),.061,.032,black,vertices=24)
            cylinder("Wheel bolt carrier",(side*1.044,y,AXLE_Z),.125,.025,alloy,vertices=40)
            for k in range(5):
                angle = tau*(k+.5)/5
                bolt_y = y + .090*cos(angle)
                bolt_z = AXLE_Z + .090*sin(angle)
                cylinder("Wheel bolt seat",(side*1.059,bolt_y,bolt_z),.021,.009,black,vertices=16)
                cylinder("Wheel hex bolt",(side*1.067,bolt_y,bolt_z),.014,.016,chrome,vertices=6)
            for part in set(bpy.context.scene.objects)-before:
                part["xc_batch"]="Performance tire XC60 "+("front" if y<0 else "rear")+(" left" if side<0 else " right")

    cylinder("Dispatch aerial base",(0,-.23,2.16),.043,.040,black,axis_x=False)
    cylinder("Dispatch aerial",(0,-.23,2.32),.007,.30,black,axis_x=False)
    for x in [-.39,.39]:
        cube("Lightbar mounting foot",(x,-.23,2.010),(.121,.188,.071),black,.022)
    cube("Roof lightbar mounting rail",(0,-.23,2.059),(1.20,.24,.040),chrome,.018)
    cube("Permanent blue lightbar casing",(0,-.23,2.102),(1.177,.202,.052),unlit_blue,.023)
    for side in [-1,1]:
        cube("Aluminium lightbar end cap",(side*.613,-.23,2.106),(.031,.209,.06),chrome,.012)
    for i in range(12):
        x=(i-5.5)*.099
        if abs(x) < .10:
            cube("Clear centre work light lens",(x,-.23,2.115),(.094,.213,.058),plate_diffuser,.016)
            for rail_y in [-.340,-.120]:
                for optic in range(3):
                    cube("Lightbar central optic",(x+(optic-1)*.025,rail_y,2.114),
                         (.016,.012,.026),chrome,.004)
        else:
            cube("FlashBlue_Left" if x<0 else "FlashRed_Right",(x,-.23,2.109),
                 (.094,.216,.068),BLUE_LAMP,.022)
    for side in [-1,1]:
        cube("FlashBlue_Grille" if side<0 else "FlashRed_Grille",
             (side*.259,face_y(front,.259)-.043,.865),(.081,.019,.035),BLUE_LAMP,.009)
    for obj in list(bpy.context.scene.objects):
        if obj!=root:
            obj.parent=root
    return root
