"""Portrait geometry in Blender coordinates. Positive Y faces the viewer."""
import bpy
from math import cos, exp, pi, sin, sqrt, tau

def build_portrait(root, alma=False, *, quay_faces=False, hair_only=False, resident_crop=False, resident_bob=False, trim_only=False, trim_output=None):
    if resident_bob and (not hair_only or resident_crop or trim_only):
        raise ValueError("Build the resident bob separately with hair_only=True")
    if resident_crop and not hair_only:
        raise ValueError("Build the resident crop separately with hair_only=True")
    if hair_only and alma:
        raise ValueError("The targeted hair export builds the short hairstyle")
    portrait = bpy.data.collections.new("Alma portrait" if alma else "Portrait details")
    bpy.context.scene.collection.children.link(portrait)

    def mesh(name, vertices, faces, material=None):
        data = bpy.data.meshes.new(name)
        data.from_pydata(vertices, [], faces)
        data.update()
        obj = bpy.data.objects.new(name, data)
        portrait.objects.link(obj)
        for poly in data.polygons:
            poly.use_smooth = True
        if material:
            data.materials.append(material)
        return obj

    def material(name, rgb):
        mat = bpy.data.materials.new(name)
        mat.diffuse_color = (*rgb, 1)
        mat.use_nodes = True
        shader = mat.node_tree.nodes.get('Principled BSDF')
        shader.inputs['Base Color'].default_value = (*rgb, 1)
        shader.inputs['Roughness'].default_value = .65
        return mat

    def unwrap(obj):
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(island_margin=.004)
        bpy.ops.object.mode_set(mode='OBJECT')

    def obj_export(obj, export_materials=True):
        if not obj.data.uv_layers:
            unwrap(obj)
        bpy.ops.object.select_all(action='DESELECT')
        obj.select_set(True)
        bpy.ops.wm.obj_export(filepath=str(root/'characters'/(obj.name+'.obj')),
                              export_selected_objects=True, export_materials=export_materials)

    def export_jacket_trim():
        # A folded standing collar opens at the throat above the front closure.
        trim=material('Collar lining',(.081,.092,.104))
        tape=material('Zipper tape',(.105,.119,.120))
        metal=material('Brushed zip',(.33,.35,.34))
        before=set(bpy.context.scene.objects)
        verts=[]
        segments=60
        for i in range(segments+1):
            angle=pi*.5+.24+(tau-.48)*i/segments
            fold=sin(pi*i/segments)**.5
            for w,d,z in [(.105,.094,.310),(.086,.080,.350),(.078,.070,.348),(.080,.076,.312)]:
                verts.append((w*cos(angle),d*sin(angle),z+.022*fold))
        quads=[]
        for i in range(segments):
            for j in range(4):
                k=(j+1)%4
                quads.append((4*i+j,4*(i+1)+j,4*(i+1)+k,4*i+k))
        quads.extend([(3,2,1,0),tuple(range(4*segments,4*segments+4))])
        collar=mesh('Collar',verts,quads,trim)
        path=[(-.335,.130),(-.30,.132),(-.18,.129),(.03,.142),(.16,.141),(.20,.135),(.25,.118),(.29,.107),(.319,.092)]
        verts=[(x,y+.002,z) for z,y in path for x in (-.006,.006)]
        quads=[(2*i,2*i+2,2*i+3,2*i+1) for i in range(len(path)-1)]
        tape_mesh=mesh('Front zipper tape',verts,quads,tape)
        for part in (collar,tape_mesh):
            bpy.ops.object.select_all(action='DESELECT')
            part.select_set(True)
            bpy.context.view_layer.objects.active=part
            bpy.ops.object.mode_set(mode='EDIT')
            bpy.ops.mesh.select_all(action='SELECT')
            bpy.ops.uv.smart_project(island_margin=.025)
            bpy.ops.object.mode_set(mode='OBJECT')

        from build_vehicles import cube, profile_loft

        def front_depth(z):
            for (lower,y0),(upper,y1) in zip(path,path[1:]):
                if lower <= z <= upper:
                    return y0 + (y1-y0)*(z-lower)/(upper-lower)
            raise ValueError(f'Zipper station outside jacket profile: {z}')

        # Each link shares the continuous chain so the zipper stays a single part.
        rings=[]
        for link in range(90):
            for fraction, width in ((.05,.00165),(.27,.00255),(.78,.00255),(.95,.00165)):
                z=-.330+.007*(link+fraction)
                y=front_depth(z)
                shift=.00045*(-1)**link
                rings.append([(shift-width,y+.0008,z),(shift+width,y+.0008,z),
                              (shift+width,y+.004,z),(shift-width,y+.004,z)])
        profile_loft('Front zipper chain',rings,metal,None,unwrap=True)
        for name,z,dimensions,offset in [
            ('Front zipper slider',.299,(.014,.009,.016),.006),
            ('Front zipper pull',.280,(.009,.006,.026),.011),
            ('Front zipper bottom stop',-.332,(.010,.006,.010),.004),
        ]:
            part=cube(name,(0,front_depth(z)+offset,z),dimensions,metal,.002)
            if name == 'Front zipper pull':
                part.rotation_euler.x = -.35
        bpy.ops.object.select_all(action='DESELECT')
        for obj in set(bpy.context.scene.objects)-before:
            obj.select_set(True)
        bpy.context.view_layer.objects.active=collar
        bpy.ops.object.join()
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.select_all(action='SELECT')
        bpy.ops.uv.pack_islands(merge_overlap=False,margin=.008)
        bpy.ops.object.mode_set(mode='OBJECT')
        bpy.context.object.name='Jacket trim'
        bpy.ops.export_scene.gltf(filepath=str(trim_output or root/'characters'/'JacketTrim.glb'),
                                  export_format='GLB',use_selection=True)

    if trim_only:
        export_jacket_trim()
        return

    # Horizontal sections through chin, mandible, cheeks, temples and crown.
    rings = [(-.127,.011,.021,.065),(-.123,.032,.044,.045),(-.114,.050,.064,.027),
             (-.099,.070,.084,.013),(-.080,.082,.096,.006),(-.058,.092,.107,.002),
             (-.032,.100,.115,-.001),(-.007,.104,.119,-.003),(.018,.105,.122,-.004),
             (.057,.104,.125,-.010),(.094,.100,.121,-.011),(.120,.089,.111,-.013),
             (.141,.064,.084,-.015),(.155,.031,.042,-.016),(.159,.002,.003,-.016)]

    if alma:
        # Rounded cheek and chin over the same cap, spectacles and neck anchors.
        rings = [(z + .005 * max(0, -z/.127)**2,
                  w * (1 + .040 * exp(-((z+.045)/.035)**2)
                         - .055 * exp(-((z+.101)/.027)**2)), d, c)
                 for z, w, d, c in rings]

    # Shape-preserving Hermite sections remove the visible horizontal corners
    # without overshooting the measured jaw/temple widths or moving landmarks.
    heights = [ring[0] for ring in rings]
    intervals = [b-a for a,b in zip(heights, heights[1:])]
    slopes = []
    for component in range(1, 4):
        secants = [(b[component]-a[component])/h
                   for a,b,h in zip(rings, rings[1:], intervals)]
        tangent = [secants[0]]
        for i in range(1, len(rings)-1):
            previous, following = secants[i-1:i+1]
            if previous * following <= 0:
                tangent.append(0.0)
            else:
                w1 = 2*intervals[i] + intervals[i-1]
                w2 = intervals[i] + 2*intervals[i-1]
                tangent.append((w1+w2)/(w1/previous+w2/following))
        tangent.append(secants[-1])
        slopes.append(tangent)

    def section(z):
        for i, (lower, upper) in enumerate(zip(rings, rings[1:])):
            if z <= upper[0]:
                h = intervals[i]
                t = max(0.0, (z-lower[0])/h)
                return tuple((2*t**3-3*t**2+1)*lower[c+1]
                             +(t**3-2*t**2+t)*h*slopes[c][i]
                             +(-2*t**3+3*t**2)*upper[c+1]
                             +(t**3-t**2)*h*slopes[c][i+1]
                             for c in range(3))
        return rings[-1][1:]

    def displacement(x,z):
        def bump(cx, cz, wx, wz):
            return exp(-((abs(x)-cx)/wx)**2 - ((z-cz)/wz)**2)
        # Soft cheek pads taper into the muzzle. Blend the tip into two
        # alar wings, with a depression behind each wing and below the lip.
        return (.012*bump(.056,-.023,.033,.031) - .007*bump(.042,.013,.024,.016)
                + .005*bump(.044,.036,.032,.015) + .002*bump(.047,-.001,.023,.009)
                + .013*bump(0,.002,.014,.042)
                + (.017 if alma else .020)*bump(0,-.021,.016,.014)
                + .010*bump(.015,-.026,.009,.009) - .0025*bump(.022,-.032,.007,.008)
                + .002*bump(.006,-.043,.005,.009) - .0015*bump(0,-.043,.004,.008)
                + .007*bump(0,-.056,.045,.025) - .002*bump(0,-.074,.022,.008)
                + .005*bump(0,-.096,.037,.021) - .002*bump(.031,-.052,.008,.009))

    def surface(x,z):
        w,d,c = section(z)
        f = sqrt(max(0,1-(x/w)**2))
        return c+d*f+displacement(x,z)*f**3

    def shell(name, rows, cols, vertex):
        verts=[vertex(j/rows,tau*i/cols) for j in range(rows+1) for i in range(cols)]
        faces=[]
        for j in range(rows):
            for i in range(cols):
                a=j*cols+i
                b=j*cols+(i+1)%cols
                faces.append((a,b,b+cols,a+cols))
        # A nonplanar hair hem needs an inward fan. An n-gon triangulates
        # across the face and folds through the outer hair at the temples.
        for ring in (0,rows):
            center = len(verts)
            edge = verts[ring*cols:(ring+1)*cols]
            mid = tuple(sum(p[j] for p in edge)/cols for j in range(3))
            if name in ('Bob', 'ResidentBob') and ring == 0:
                mid = (0,-.012,.041)
            verts.append(mid)
            for i in range(cols):
                a, b = ring*cols+i, ring*cols+(i+1)%cols
                faces.append((center,a,b) if ring else (center,b,a))
        return mesh(name,verts,faces)

    def face_point(t,a):
        z=rings[0][0]+t*(rings[-1][0]-rings[0][0])
        w,d,c=section(z)
        x=w*cos(a)
        return (x,c+d*sin(a)+displacement(x,z)*max(0,sin(a))**3,z)

    if quay_faces:
        # Keep the original cap, ear, eye and lip seats. Move the lateral
        # cheek pads and lower jaw independently of the central features.
        def resident_point(t, angle):
            # Concentrate samples around the front and the feature line.
            angle += .32*cos(angle)
            t -= .019*(sin(tau*(t-.37)) - sin(-tau*.37))
            x, y, z = face_point(t, angle)
            lateral = min(1., max(0., (abs(x)-.033)/.038))
            lateral = lateral*lateral*(3-2*lateral)
            cheek = exp(-((z+.037)/.026)**2)*lateral
            jaw = exp(-((z+.092)/.028)**2)
            chin = max(0., min(1., (-z-.069)/.058))
            chin = chin*chin*(3-2*chin)
            width = 1 + cheek*cheek_width + jaw*jaw_width*(lateral + (1-lateral)*chin)
            depth = cheek*cheek_depth + chin*chin_depth
            # Seat the pinched mouth corners above the coarser triangle grid.
            depth -= .00035*exp(-((abs(x)-.030)/.008)**2 - ((z+.052)/.007)**2)
            return (x*width, y + depth*max(0., sin(angle)), z + chin*chin_lift)

        # Blue has a tapered jaw, Rust a rounded cheek and shorter chin,
        # Green a squarer jaw and stronger chin in profile.
        for name, cheek_width, cheek_depth, jaw_width, chin_depth, chin_lift in (
            ('QuayBlueFace', -.018, .003, -.090, .001, .003),
            ('QuayRustFace', .041, .005, -.035, -.004, .008),
            ('QuayGreenFace', -.026, -.002, .097, .006, -.004),
        ):
            obj_export(shell(name, 64, 72, resident_point), export_materials=False)
        return

    head = None
    if not hair_only:
        head = shell('AlmaFace' if alma else 'Face', 80, 96, face_point)
        head.data.materials.append(material('Portrait skin',(.55,.32,.20)))
        obj_export(head)

    def hair_point(t,a, long_cut=False):
        # The side part sweeps across the forehead and the nape follows the skull.
        front=max(0,sin(a))
        part = cos(a) * front
        hairline = -.047 + .116*front**.9 + .014*part + .003*sin(7*a)
        if not long_cut:
            ear_arch = exp(-(front / .32)**2) * exp(-(sin(a) / .31)**2)
            nape = max(0, -sin(a))
            hairline += (.019 * ear_arch - .010 * nape**2
                         + .005 * sin(7*a+.7) * front + .002 * sin(17*a)
                         + .003 * nape * sin(11*a))
        # Cut around the ears and leave clearance for Alma's temples.
        if long_cut:
            hairline += .027*front**1.8 + .016*exp(-((front-.69)/.20)**2)
        else:
            hairline += (.009*sin(3*a+.9) + .004*sin(13*a))*front
            hairline += .039*exp(-((sin(a)+.045)/.30)**2)
        if resident_crop:
            # Keep the ear clearance and nape, blending into a swept fringe.
            blend = min(1., front / .72)
            blend = blend**2 * (3 - 2*blend)
            fringe = -.035 + .111*front**.8 + .012*part + .004*sin(5*a+.6)
            hairline += blend * (fringe - hairline)
            # Break up the fringe into unequal tips and taper the back.
            tips = .006*cos(14*a+.5) + .003*sin(33*a)
            hairline += blend*(tips - .008*exp(-((cos(a)+.31)/.36)**2))
            hairline += .007*nape**2 + .0025*sin(23*a)*nape
        z=hairline+(.159-hairline)*t
        fall=(1-t)**2*(1-front**.72) if long_cut else 0
        if resident_bob:
            fall = (1-t)**2 * (1-front**1.65)
        w,d,c=section(z)
        # Sweep locks around the side part and vary their width towards the crown.
        flow = a + .21*sin(pi*t) + .08*t*cos(a) + .022*sin(4*a)
        strand = (.008 + .003*cos(13*flow+1.2*t) + .0017*cos(31*flow)
                  + .001*cos(52*flow-2*t))*(1-.45*t)
        # A broader lock sweeps away from the part, with a shallower ridge below it.
        sweep = a + .31*sin(pi*t)
        strand += (.010*exp(-((cos(sweep)+.46)/.34)**2)
                   + .004*exp(-((cos(sweep)-.42)/.26)**2))*front*sin(pi*t)**2
        strand += .007*(1-t)*max(0, -part)
        strand += (.0035*cos(17*sweep+t) + .002*cos(9*flow))*front*(1-t)**2
        if not long_cut:
            # Close-set at the scalp along the temples and nape, wider swept
            # locks near the part. Keep the existing maximum crown height.
            edge = (1-t)**4
            strand *= 1 - .68 * edge * (1-front)**2
            strand += .0028 * sin(19*(a + .36*t + .08*sin(a)) + 3*t) * sin(pi*t)**2
            strand += .0035 * exp(-((cos(a)+.32)/.37)**2) * front * sin(pi*t)**2
            strand = max(strand, .0055 + .002 * (1-front) * sin(pi*t)**2)
            if resident_crop:
                strand += (.006 - strand) * front * edge
                # Reduce the shelf of exposed hair at the neckline.
                strand *= 1 - .61 * edge * (1-front)**2
                strand += .004 * cos(13*sweep) * front * sin(pi*t)**2
        depth = c+(d+strand+.008*fall)*sin(a)
        height = z+.010*t-.094*fall
        if resident_bob:
            # Keep the crown cap convex where the locks converge.
            if t == 1:
                return (.005*cos(a)-.003, .016+.006*sin(a), .169)
            # Follow the cheek to the jaw, then turn the ends under the chin.
            edge = (1 - front**.72)
            height += (.023 + .004*sin(5*a) + .002*sin(17*a)) * edge * (1-t)**5
            depth += .005 * front**3 * (1-t)**3
            curve = .009*exp(-((height+.062)/.084)**2) - .009*exp(-(t/.059)**2)
            radius = w + .009 + .009*fall + curve + .38*(strand-.008)
            return (radius*cos(a)-.003*t, depth + curve*sin(a), height)
        # Gather longer locks behind the helix, clearing the spectacle temples.
        tuck = .018*exp(-((depth+.010)/.026)**4 - ((height+.006)/.044)**4) if long_cut else 0
        return ((w+strand+.009*fall-tuck)*cos(a)-.003*t,depth,height)
    if resident_bob:
        rows, columns = 17, 88
        style = shell('ResidentBob', rows, columns, lambda t, a: hair_point(t, a, True))
        data = style.data
        uv = data.uv_layers.new(name="Strand flow")
        for face in data.polygons:
            row, col = divmod(face.index, columns)
            if row < rows:
                for corner, loop in enumerate(face.loop_indices):
                    uv.data[loop].uv = ((col + int(corner in (1, 2))) / columns,
                                        .04 + .92*(row + int(corner >= 2)) / rows)
            else:
                face.use_smooth = row > rows
                for loop in face.loop_indices:
                    point = data.vertices[data.loops[loop].vertex_index].co
                    uv.data[loop].uv = (.5 + point.x, (.98 if row > rows else .02) + point.y*.1)
        obj_export(style, export_materials=False)
        return
    hair = bob = None
    if not alma:
        rows, columns = (15, 96) if resident_crop else (23, 96)
        vertices = [hair_point(row/rows, tau*column/columns)
                    for row in range(rows+1) for column in range(columns)]
        faces = []
        for row in range(rows):
            for column in range(columns):
                a = row*columns+column
                b = row*columns+(column+1)%columns
                faces.append((a, b, b+columns, a+columns))
        # Close the irregular hairline inside the head and close the small
        # crown ring with a triangle fan.
        bottom_center = len(vertices)
        vertices.extend([(0, -.013, .035), (-.003, -.016, .169)])
        for column in range(columns):
            next_column = (column+1)%columns
            faces.append((bottom_center, next_column, column))
            faces.append((bottom_center+1, rows*columns+column, rows*columns+next_column))
        hair = mesh('ResidentCrop' if resident_crop else 'Hair', vertices, faces, material('Brown hair', (.065, .039, .030)))
        data = hair.data
        uv = data.uv_layers.new(name="Hair UV")
        for face in data.polygons:
            row, column = divmod(face.index, columns)
            if row < rows:
                for corner, loop in enumerate(face.loop_indices):
                    u = (column + int(corner in (1, 2))) / columns
                    v = (row + int(corner >= 2)) / rows
                    uv.data[loop].uv = (u, .24 + .74*v)
            else:
                face.use_smooth = (face.index-rows*columns)%2 == 1
                center, scale = (.72, 10.0) if face.use_smooth else (.25, .75)
                for loop in face.loop_indices:
                    point = data.vertices[data.loops[loop].vertex_index].co
                    uv.data[loop].uv = (center + scale*point.x,
                                        .12 + scale*(point.y + (.016 if face.use_smooth else 0)))
        obj_export(hair, export_materials=True)
        if hair_only:
            return
        bob=shell('Bob',23,120,lambda t,a: hair_point(t,a,True))
        bob.data.materials.append(material('Chestnut',(.075,.043,.027)))
        obj_export(bob)

    # One curved surface and one painted iris replace the stacked patches.
    sclera = material('Hazel eyes', (1,1,1))
    canvas = bpy.data.images.new('HazelIris', width=256, height=128)
    pixels = []
    for row in range(128):
        for col in range(256):
            x = ((col+.5)/256-.5)*.043
            y = ((row+.5)/128-.5)*.0215
            r = sqrt(x*x+y*y)
            iris = (.104,.081,.039)
            if r < .00435:
                tone = (.009,.006,.005)
            elif r < .0077:
                ray = sin(61*x/max(r,.0001)+3*y/.0077)*.10+.9
                ring = .35 if r>.00715 else ray*(1+.27*cos(2500*r))
                tone = tuple(v*ring for v in iris)
            else:
                tone = (.53,.50,.455)
            if (x+.0024)**2 + (y-.0029)**2 < .00158**2:
                tone = (.97,.91,.79)
            # Blender packs byte textures in sRGB for Godot's albedo sampler.
            encoded = tuple(1.055*v**(1/2.4)-.055 for v in tone)
            pixels.extend((*encoded,1))
    canvas.pixels.foreach_set(pixels)
    canvas.pack()
    tree = sclera.node_tree
    pigment = tree.nodes.new('ShaderNodeTexImage')
    pigment.image = canvas
    tree.links.new(pigment.outputs['Color'],tree.nodes.get('Principled BSDF').inputs['Base Color'])
    pupil = bpy.data.materials.get('Pupil')
    if not pupil:
        pupil = sclera.copy()
        pupil.name = 'Pupil'
    brow=material('Brows',(.074,.043,.030))
    lip=material('Lips',(.40,.155,.116))
    crease=material('Lip seam',(.155,.056,.046))

    def patch(name,side,center,halfwidth,upper,lower,lift,mat,tilt=0,curve=0,taper=0):
        verts=[]
        n=26
        for k in range(n+1):
            u=-1+2*k/n
            x=side*(center[0]+halfwidth*u)
            arch=max(.004,1-u*u)**.72*(1-taper*u)
            for q in range(5):
                v=q/4
                z=center[1]+tilt*u+curve*(1-u*u)+arch*(v*(upper+lower)-lower)
                verts.append((x,surface(x,z)+lift+.0018*arch*sin(pi*v),z))
        faces=[(i*5+j,(i+1)*5+j,(i+1)*5+j+1,i*5+j+1) for i in range(n) for j in range(4)]
        if side==1: faces=[f[::-1] for f in faces]
        piece = mesh(name,verts,faces,mat)
        unwrap(piece)
        return piece

    lash = material("Lid rim", (.13, .075, .051))
    lower_lid = material("Alma lower lid" if alma else "Lower eyelid skin", (.32, .159, .122))
    lids = []

    def eyelid(side, upper):
        rings, sides = 26, 8
        vertices = []
        faces = []
        for ring in range(rings + 1):
            u = -1 + 2*ring/rings
            arch = max(.004, 1-u*u)**.72
            # The lower rim ends inside the corners so its caps clear the upper rim.
            span = .019 if not upper else .020
            x = side*(.042+span*u)
            lower_edge = .00065 if not upper else 0
            z = .013 + .0012*u + (.0080 if upper else -.0059)*arch - lower_edge
            center_y = surface(x, z) + .0013 + .0016*arch
            for edge in range(sides):
                angle = tau*edge/sides
                vertices.append((x, center_y + (.00048 + .00140*arch)*cos(angle),
                                 z + (.00021 + (.00150 if upper else .00096)*arch)*sin(angle)))
        for ring in range(rings):
            for edge in range(sides):
                a = ring*sides + edge
                b = ring*sides + (edge+1)%sides
                faces.append((a, b, b+sides, a+sides))
        faces += [tuple(reversed(range(sides))), tuple(range(rings*sides, (rings+1)*sides))]
        if side < 0:
            faces = [tuple(reversed(face)) for face in faces]
        rim = mesh("Upper eyelid" if upper else "Lower eyelid", vertices, faces, lash if upper else lower_lid)
        uv = rim.data.uv_layers.new()
        column, band = int(side > 0), int(upper)
        for face in rim.data.polygons:
            ring, edge = divmod(face.index, sides)
            for corner, loop in enumerate(face.loop_indices):
                if ring < rings:
                    u = .025 + .45 * (ring + int(corner >= 2)) / rings
                    v = .15 + .32 * (edge + int(corner in (1, 2))) / sides
                else:
                    face.use_smooth = False
                    angle = tau*rim.data.loops[loop].vertex_index/sides
                    u = .14 + .19*(face.index-rings*sides) + .045*cos(angle)
                    v = .075 + .048*sin(angle)
                uv.data[loop].uv = (column*.5 + u, band*.5 + v)
        lids.append(rim)

    def eye(side):
        points, coords = [], []
        for i in range(33):
            u = i/16-1
            arch = max(.004,1-u*u)**.72
            for j in range(11):
                x = side*(.042+.020*u)
                z = .013+.0012*u+arch*(-.0055+.0133*j/10)
                height = (z-.0145-.0012*u)/.009
                depth = .00125+.004*max(0,1-u*u-height*height)
                points.append((x,surface(x,z)+depth,z))
                coords.append((.5+.020*u/.043,.5+(z-.014)/.0215))
        faces = [(i*11+j,i*11+j+1,i*11+j+12,i*11+j+11) for i in range(32) for j in range(10)]
        lens = mesh('Eye',points,faces if side==1 else [f[::-1] for f in faces],sclera)
        # Keep the actual pupil patch addressable for vehicle sightline
        # measurement without a second layer over the eye.
        lens.data.materials.append(pupil)
        for face in lens.data.polygons:
            x, _, z = face.center
            if (abs(x)-.042)**2 + (z-.014)**2 < .00435**2:
                face.material_index = 1
        uv = lens.data.uv_layers.new(name='UVMap')
        for index, loop in enumerate(lens.data.loops):
            uv.data[index].uv = coords[loop.vertex_index]

    for s in (-1, 1):
        eyelid(s, True)
        eyelid(s, False)

        eye(s)
        if alma:
            patch('Eyebrow',s,(.045,.037),.024,.0036,.0025,.0017,brow,-.002,curve=.0025,taper=.24)
        else:
            patch('Eyebrow',s,(.045,.034),.024,.0036,.0025,.0017,brow,
                  tilt=-.001,curve=.004,taper=.42)
        patch('Nostril',s,(.011,-.030),.0042,.0014,.0017,.00145,crease,.0011)
    # Two peaks of the cupid's bow above a softly curved mouth opening.
    for upper in (False, True):
        verts = []
        for i in range(33):
            u = (i-16)/16
            x = .030*u
            arch = max(.004, 1-u*u)**.7
            seam = -.0575 + .0052*u*u
            height = (.0031 + .0024*exp(-((abs(u)-.25)/.18)**2)) if upper else -.0063
            for j in range(5):
                t = j/4
                z = seam + (.0007 if upper else -.0007) * arch + height*arch*t
                verts.append((x, surface(x,z) + arch*(.0024+.0026*sin(pi*t)), z))
        quads = [(i*5+j,i*5+j+1,(i+1)*5+j+1,(i+1)*5+j) for i in range(32) for j in range(4)]
        unwrap(mesh('Upper lip' if upper else 'Lower lip', verts, quads if upper else [q[::-1] for q in quads], lip))
    patch('Mouth',1,(0,-.0523),.030,.00064,.00072,.0026,crease,curve=-.0052)
    if alma:
        from mathutils import Vector
        acetate = material("Dark plum acetate", (.064,.029,.035))

        def frame_tube(name, points, radius, closed=False):
            verts, faces = [], []
            path = [Vector(p) for p in points]
            for i, point in enumerate(path):
                before = path[i-1] if i or closed else point
                after = path[(i+1)%len(path)] if closed or i+1<len(path) else point
                tangent = (after-before).normalized()
                normal = tangent.cross(Vector((0,1,0))).normalized()
                if normal.length_squared<.01:
                    normal = Vector((1,0,0))
                across = tangent.cross(normal)
                for k in range(8):
                    angle = tau*k/8
                    verts.append(point + radius*(normal*cos(angle)+across*sin(angle)))
            for i in range(len(path) if closed else len(path)-1):
                for k in range(8):
                    j = (i+1)%len(path)
                    faces.append((i*8+k,i*8+(k+1)%8,j*8+(k+1)%8,j*8+k))
            tube = mesh(name,verts,faces,acetate)
            unwrap(tube)
            return tube

        front_y = surface(0,.025)+.012
        for side in (-1,1):
            ring = []
            for k in range(48):
                a = tau*k/48
                x = .044+.037*cos(a)
                ring.append((side*x,front_y-.020*(x/.081)**2,.012+.033*sin(a)))
            frame_tube("Rounded spectacle rim",ring,.0033,True)
            frame_tube("Temple",[(side*.079,front_y-.019,.021),
                                  (side*.099,.062,.025),(side*.11,.006,.023),
                                  (side*.109,-.025,.012)],.0033)
        frame_tube("Arched bridge",[(-.012,front_y,.022),(0,front_y+.003,.028),
                                     (.012,front_y,.022)],.0032)

        before_cap = set(portrait.objects)
        canvas = material("Raspberry cotton", (.69,.045,.22))
        stitching = material("Rose seam", (.40,.029,.105))
        binding = material("Dark raspberry binding", (.31, .018, .078))
        thread = material("Rose visor thread", (.83, .14, .30))
        segments, rows = 96, 22
        vertices = []
        for row in range(rows + 1):
            t = row / rows
            for index in range(segments):
                angle = tau * index / segments
                front = sin(angle)
                latitude = t * pi * .48
                panel_groove = .0008 * max(0, cos(6 * angle))**12 * sin(pi*t)
                taper = cos(latitude)
                hair_clearance = .012 * max(0, -front)**.8 * sin(pi*t)**2
                vertices.append((
                    (.121*taper + hair_clearance - panel_groove)*cos(angle),
                    -.011 + (.149*taper + hair_clearance - panel_groove)*front,
                    .057 + .132*sin(latitude) + .015*front*taper,
                ))
        cap_base = len(vertices)
        vertices.extend([(0, -.011, .057), (0, -.011, .191)])
        faces = []
        for row in range(rows):
            for index in range(segments):
                a = row * segments + index
                b = row * segments + (index + 1) % segments
                faces.append((a, b, b + segments, a + segments))
        for index in range(segments):
            next_index = (index + 1) % segments
            faces.append((cap_base, next_index, index))
            faces.append((cap_base + 1, rows*segments + index, rows*segments + next_index))
        crown = mesh("Six-panel cap", vertices, faces, canvas)
        crown.data.materials.append(stitching)
        crown.data.materials.append(binding)
        uv = crown.data.uv_layers.new()
        for polygon in crown.data.polygons:
            row, index = divmod(polygon.index, segments)
            if row < rows:
                if row == 0:
                    polygon.material_index = 2
                elif index % (segments//6) == 0:
                    polygon.material_index = 1
                for corner, loop in enumerate(polygon.loop_indices):
                    u = (index + int(corner in (1, 2))) / segments
                    v = (row + int(corner >= 2)) / rows
                    uv.data[loop].uv = (u, .33 + .65*v)
            else:
                is_top = (polygon.index - rows*segments) % 2 == 1
                polygon.use_smooth = is_top
                for loop in polygon.loop_indices:
                    x, y, _ = vertices[crown.data.loops[loop].vertex_index]
                    u, factor = (.72, 10.0) if is_top else (.25, .92)
                    uv.data[loop].uv = (u + x*factor, .16 + (y+.011)*factor)

        # Build the visor as one closed part. The cloth seams occupy shallow
        # bands in the top surface, and the rim and underside share a binding.
        spans = (0, .61, .65, .81, .855, 1)
        columns = 49
        layer_size = len(spans) * columns
        vertices = []
        for layer in (0, 1):
            for span in spans:
                for index in range(columns):
                    angle = .015 + (pi - .030) * index / (columns - 1)
                    x = .117*cos(angle)
                    y = .004 + (.129 + .067*span)*sin(angle)
                    z = .057 + (.017 - .020*span)*sin(angle) - .0036*layer
                    vertices.append((x, y, z))
        faces = []
        finishes = []
        for row in range(len(spans)-1):
            for index in range(columns-1):
                a = row*columns+index
                quad = (a, a+columns, a+columns+1, a+1)
                faces.append(quad)
                finishes.append(2 if row in (1, 3) else 0)
                faces.append(tuple(index + layer_size for index in reversed(quad)))
                finishes.append(1)
        edge = list(range(columns))
        edge += [row*columns+columns-1 for row in range(1,len(spans))]
        edge += [(len(spans)-1)*columns+index for index in reversed(range(columns-1))]
        edge += [row*columns for row in reversed(range(1,len(spans)-1))]
        for a,b in zip(edge, edge[1:] + edge[:1]):
            faces.append((b, b+layer_size, a+layer_size, a))
            finishes.append(1)
        brim = mesh("Curved cap brim", vertices, faces, canvas)
        brim.data.materials.append(binding)
        brim.data.materials.append(thread)
        uv = brim.data.uv_layers.new()
        face_count = 2*(len(spans)-1)*(columns-1)
        for polygon, finish in zip(brim.data.polygons, finishes):
            polygon.material_index = finish
            polygon.use_smooth = polygon.index < face_count
            for loop in polygon.loop_indices:
                index = brim.data.loops[loop].vertex_index
                lattice = index % layer_size
                if polygon.index < face_count:
                    u = .03 + .49*(index//layer_size) + .44*(lattice % columns)/(columns-1)
                    v = .17 + .81*spans[lattice//columns]
                else:
                    perimeter = polygon.index-face_count
                    next_edge = lattice == edge[(perimeter+1) % len(edge)]
                    u = (perimeter + int(next_edge))/len(edge)
                    v = .04+.07*(index//layer_size)
                uv.data[loop].uv = (u,v)

        # The crown and visor are exported as one mesh, so keep their UV
        # islands in separate halves of its texture space.
        for part, offset in ((crown, .01), (brim, .51)):
            for corner in part.data.uv_layers.active.data:
                corner.uv.x = offset + .48*corner.uv.x

        cap_parts = set(portrait.objects) - before_cap
        bpy.ops.object.select_all(action="DESELECT")
        for part in cap_parts:
            part.select_set(True)
        bpy.context.view_layer.objects.active = crown
        bpy.ops.object.join()
        crown.name = "SummerCap"

        hair_tones = [material("Chestnut lock", (.091, .043, .020)),
                      material("Brown lock", (.073, .034, .017)),
                      material("Sunlit lock", (.106, .052, .024))]
        woven_finish = material("Woven hair with root shading", (.091, .043, .020))
        woven_shader = next(n for n in woven_finish.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        hair_colours = woven_finish.node_tree.nodes.new("ShaderNodeVertexColor")
        hair_colours.layer_name = "Root shading"
        woven_finish.node_tree.links.new(hair_colours.outputs["Color"], woven_shader.inputs["Base Color"])
        elastic = material("Braided elastic", (.42, .037, .115))
        elastic_thread = material("Rose elastic edging", (.63, .095, .20))
        braid_parts = []

        def hair_loft(name, sections, finish, *, groove_turns=0.0):
            sides = 20 if groove_turns else 10
            vertices = []
            faces = []
            for row, (x, y, z, width, depth) in enumerate(sections):
                t = row / (len(sections) - 1)
                # The grooves follow each lock and fade into its closed ends.
                relief = .095 * sin(pi * t)**.65 if groove_turns else 0.0
                for edge in range(sides):
                    angle = tau * edge / sides
                    ridge = 1 + relief * cos(5 * angle - tau * groove_turns * t)
                    vertices.append((x + width * ridge * cos(angle),
                                     y + depth * ridge * sin(angle), z))
            for row in range(len(sections)-1):
                for edge in range(sides):
                    a = row*sides + edge
                    b = row*sides + (edge+1) % sides
                    faces.append((a, a+sides, b+sides, b))
            first_cap = len(faces)
            faces += [tuple(range(sides)), tuple(reversed(range(len(vertices)-sides, len(vertices))))]
            bundle = mesh(name, vertices, faces, finish)
            uv = bundle.data.uv_layers.new()
            column, band = len(braid_parts) % 5, len(braid_parts) // 5
            for face in bundle.data.polygons:
                row, edge = divmod(face.index, sides)
                for corner, loop in enumerate(face.loop_indices):
                    if face.index < first_cap:
                        u = .01 + .175 * (edge + int(corner >= 2)) / sides
                        v = .13 + .35 * (row + int(corner in (1, 2))) / (len(sections)-1)
                    else:
                        face.use_smooth = False
                        cap = face.index - first_cap
                        angle = tau * bundle.data.loops[loop].vertex_index / sides
                        u, v = .055 + .08*cap + .03*cos(angle), .065 + .038*sin(angle)
                    uv.data[loop].uv = (column*.2 + u, band*.5 + v)
            braid_parts.append(bundle)
            return bundle

        for side in (-1, 1):
            for strand, tone in enumerate(hair_tones):
                sections = []
                for step in range(65):
                    t = step / 64
                    phase = tau*(3.25*t + strand/3)
                    spread = (1 - .52*t) * (1 - .42*max(0, (t-.88)/.12))
                    x = .085 + .031*sin(pi*t) + .0125*spread*cos(phase)
                    y = .014 + .130*sin(t*pi/2) + .0076*spread*sin(2*phase)
                    width = (.012 - .0038*t) * (1 + .09*cos(2*phase))
                    sections.append((side*x, y, -.0486 - .004*strand - .320*t, width, width*.92))
                # Extend each lock into the hair above the ear and sweep it
                # forward before the first crossing of the braid.
                root_x, root_y, root_z, width, depth = sections[0]
                sections[:0] = [
                    (root_x*.63 + side*.034, root_y-.041, root_z+.059, width*.46, depth*.47),
                    (root_x*.80 + side*.015, root_y-.029, root_z+.045, width*.63, depth*.65),
                    (root_x*.89 + side*.009, root_y-.015, root_z+.026, width*.79, depth*.84),
                    (root_x*.96 + side*.004, root_y-.004, root_z+.010, width*.94, depth*.95),
                ]
                strand_mesh = hair_loft("Braided strand", sections, woven_finish, groove_turns=2.75 * side)
                tint = strand_mesh.data.color_attributes.new(name="Root shading", type="FLOAT_COLOR", domain="POINT")
                tip_colour = tone.diffuse_color[:3]
                root_colour = (.053, .032, .023)
                for vertex in strand_mesh.data.vertices:
                    # Fade gathered roots into each strand across the first crossing.
                    blend = max(0.0, min(1.0, (-vertex.co.z - .042) / .074))
                    blend = blend * blend * (3 - 2 * blend)
                    # The game's import preset treats these vertex colours as sRGB.
                    linear = (root + (tip - root) * blend for root, tip in zip(root_colour, tip_colour))
                    tint.data[vertex.index].color = tuple(1.055 * value**(1 / 2.4) - .055 for value in linear) + (1.0,)
            tie = hair_loft("Hair elastic", [
                (side*.085,.144,-.362,.0108,.0094),
                (side*.085,.144,-.364,.0131,.0113),
                (side*.085,.144,-.366,.0134,.0115),
                (side*.0847,.1444,-.368,.0121,.0106),
                (side*.0845,.1447,-.371,.0120,.0105),
                (side*.0843,.145,-.373,.0131,.0113),
                (side*.0841,.145,-.375,.0128,.0109),
                (side*.084,.145,-.379,.0104,.009),
            ], elastic)
            tie.data.materials.append(elastic_thread)
            for face in tie.data.polygons:
                if face.index // 10 in (1,5):
                    face.material_index = 1
            hair_loft("Tapered braid end", [(side*.084, .145, -.371, .0095, .0085),
                                          (side*.083, .147, -.381, .013, .010),
                                          (side*.081, .148, -.387, .0121, .0095),
                                          (side*.080, .149, -.393, .0105, .0086),
                                          (side*.078, .151, -.401, .0084, .0069),
                                          (side*.076, .152, -.407, .0057, .0047),
                                          (side*.074, .152, -.413, .0037, .0035),
                                          (side*.073, .151, -.416, .0017, .0018)], hair_tones[0])

        bpy.ops.object.select_all(action="DESELECT")
        for part in braid_parts:
            part.select_set(True)
        bpy.context.view_layer.objects.active = braid_parts[0]
        bpy.ops.object.join()
        braids = bpy.context.object
        braids.name = "Alma braids"
    bpy.ops.object.select_all(action="DESELECT")
    for lid in lids:
        lid.select_set(True)
    bpy.context.view_layer.objects.active = lids[0]
    bpy.ops.object.join()
    eye_rims = bpy.context.object
    eye_rims.name = "EyelidRims"
    bpy.ops.object.select_all(action='DESELECT')
    for obj in portrait.objects:
        obj.select_set(obj not in (head,hair,bob,eye_rims) and (not alma or obj not in (crown, braids)))
    bpy.context.view_layer.objects.active = next(obj for obj in portrait.objects if obj.select_get())
    bpy.ops.object.join()
    bpy.context.object.name = 'Facial features'

    if alma:
        crown.select_set(True)
        braids.select_set(True)
    eye_rims.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(root/'characters'/('AlmaPortrait.glb' if alma else 'Portrait.glb')),
                              export_format='GLB',use_selection=True)

    if alma:
        return

    export_jacket_trim()
