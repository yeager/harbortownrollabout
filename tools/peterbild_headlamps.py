"""Dual rectangular sealed-beam assemblies for the fictional long-nose truck."""
import bmesh
import build_vehicles as v
from truck_cab_glazing import contour, frame, glazing
from peterbild_doors import subtract, clean_panel
from peterbild_cab import join
from truck_pressed_panels import controlled_normals
from build_camping_models import unwrap_body


def build(model):
    filament=v.material('Peterbild halogen filament',(.83,.71,.46),.08,.24)
    glass=v.material('Peterbild sealed beam glass',(.55,.65,.67),.02,.16)
    glass.diffuse_color=(.55,.65,.67,.30)
    glass.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value=.30
    glass.surface_render_method='DITHERED'
    for side in (-1,1):
        x=side*.827;z=1.23
        def face(u,h,d):return (x+u,d,z+h)
        # Rolled nose, almost straight sides, and a rounded closed rear cap.
        rings=[]
        for depth,w,h,r in [(-3.263,.194,.085,.023),(-3.250,.202,.094,.028),
                            (-3.015,.198,.090,.030),(-2.961,.166,.070,.040)]:
            rings.append([face(u,h0,depth) for u,h0 in contour(-w,w,-h,h,r)])
        housing=v.profile_loft('Peterbild chrome lamp housing',rings,v.METAL,model.root)
        rims=[];seals=[];reflectors=[]
        for offset in (-.086,.086):
            def optic(u,h,d):return (x+offset+u,d,z+h)
            opening=contour(-.0765,.0765,-.052,.052,.013)
            subtract(housing,v.profile_loft('Temporary rectangular lamp recess',
                [[optic(u,h,d) for u,h in opening] for d in (-3.30,-3.015)],v.DARK,None))
            outer=contour(-.083,.083,-.059,.059,.019)
            edge=contour(-.073,.073,-.049,.049,.011)
            rims.append(frame('Peterbild lamp retaining rim',outer,edge,optic,-3.269,-3.248,v.METAL,model.root))
            seals.append(frame('Peterbild lamp weather seal',edge,
                contour(-.070,.070,-.046,.046,.010),optic,-3.261,-3.239,v.RUBBER,model.root))
            # Hollow bowl with a closed return, not a bright flat tile.
            sections=[]
            for depth,w,h,r in [(-3.247,.070,.046,.010),(-3.220,.064,.041,.012),
                               (-3.185,.045,.027,.014),(-3.168,.021,.014,.009),
                               (-3.163,.021,.014,.009),(-3.181,.049,.031,.015),
                               (-3.217,.069,.046,.014),(-3.244,.074,.050,.012),
                               (-3.247,.070,.046,.010)]:
                sections.append([optic(u,h,depth) for u,h in contour(-w,w,-h,h,r)])
            # Last ring closes onto the first; avoid duplicate coincident end caps.
            bowl=v.profile_loft('Peterbild lamp reflector',sections[:-1],v.METAL,model.root,False)
            n=len(sections[0]);mesh=bowl.data
            # Bridge last to first using the same profile count and recalc below.
            bm=bmesh.new();bm.from_mesh(mesh);bm.verts.ensure_lookup_table()
            for i in range(n):
                j=(i+1)%n;bm.faces.new((bm.verts[(len(sections)-2)*n+i],bm.verts[(len(sections)-2)*n+j],bm.verts[j],bm.verts[i]))
            bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
            reflectors.append(bowl)
            outer_lamp=offset*side>0
            # Glass has a shallow convex face; the recess remains visible behind it.
            def curved(u,h,d):return optic(u,h,d-.007*max(0,1-(u/.070)**2)*max(0,1-(h/.046)**2))
            glazing('Peterbild dipped beam lens' if outer_lamp else 'Peterbild main beam lens',
                    contour(-.070,.070,-.046,.046,.010),curved,-3.263,glass,model.root)
            model.box('Peterbild dipped filament' if outer_lamp else 'Peterbild main filament',
                      (x+offset,-3.206,z),(.026,.012,.008),filament,.003)
            seals.append(model.box('Peterbild lamp bulb holder',
                         (x+offset,-3.108,z),(.009,.196,.009),v.RUBBER,.002))
        clean_panel(housing);unwrap_body(housing);controlled_normals(housing)
        for parts,name in [(rims,'Peterbild lamp retaining rims'),(seals,'Peterbild lamp seals'),
                           (reflectors,'Peterbild lamp reflectors')]:
            for part in parts:clean_panel(part);unwrap_body(part);controlled_normals(part)
            join(parts,name)
