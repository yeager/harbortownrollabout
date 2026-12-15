"""Hollow raised sleeper, sealed side glazing and a simple fitted bunk."""
import math
import bpy
from mathutils import Vector
import build_vehicles as v
from peterbild_doors import subtract,clean_panel
from peterbild_cab import join
from truck_cab_glazing import contour,frame
from truck_pressed_panels import controlled_normals
from build_camping_models import unwrap_body


def interior_void():
    sections=[]
    for y,width,top in ((.10,1.04,3.32),(.28,1.095,3.395),(1.70,1.095,3.395),(1.82,1.06,3.34)):
        bottom=1.405
        half=[(0,top),(.60*width,top-.009),(.86*width,top-.039),
              (.97*width,top-.116),(width,top-.235),(width,bottom+.14),
              (.97*width,bottom+.044),(.86*width,bottom)]
        section=[(x,y,z) for x,z in half]
        section += [(-x,y,z) for x,z in reversed(half[1:])]
        sections.append(section)
    return v.profile_loft('Temporary sleeper void',sections,v.DARK,None)


def fit(model,cab,sleeper):
    # Meet at one interface instead of retaining the old overlapping solid volumes.
    subtract(cab,v.cube('Temporary cab rear trim',(0,2.5,2.2),(10,5,10),v.DARK,0))
    subtract(sleeper,v.cube('Temporary sleeper front trim',(0,-2.5,2.2),(10,5,10),v.DARK,0))
    subtract(sleeper,interior_void())
    # Aligned opening through both overlapping shells, ending in the free interior.
    inner=contour(-.70,.70,1.410,2.985,.070)
    aperture=contour(-.715,.715,1.385,3.000,.085)
    def portal(u,z,d):return (u,d,z)
    for shell in (cab,sleeper):
        cutter=v.profile_loft('Temporary cab sleeper passage',
            [[portal(u,z,d) for u,z in aperture] for d in (-.30,.45)],v.DARK,None)
        subtract(shell,cutter)
    dark=[frame('Peterbild walkthrough trim',contour(-.74,.74,1.365,3.025,.10),
                inner,portal,-.005,.17,v.DARK,model.root)]
    glass=bpy.data.materials['Peterbild laminated cab glass']
    seals=[]
    for side in (-1,1):
        def lateral(u,z,d):return (side*(1.164-d),u,z)
        opening=contour(.485,1.055,2.495,2.945,.045)
        subtract(sleeper,v.profile_loft('Temporary sleeper window aperture',
            [[lateral(u,z,d) for u,z in opening] for d in (-.20,.20)],v.DARK,None))
        outside=contour(.460,1.080,2.470,2.970,.055)
        edge=contour(.500,1.040,2.510,2.930,.030)
        seals.append(frame('Peterbild sleeper window seal',outside,edge,lateral,0,.075,v.RUBBER,model.root))
        pane=v.profile_loft('Sleeper side window',
            [[lateral(u,z,d) for u,z in edge] for d in (.008,.026)],glass,model.root,unwrap=True)
        clean_panel(pane);unwrap_body(pane)
        pane.data.set_sharp_from_angle(angle=math.radians(35))
    join(seals,'Peterbild sleeper window seals')
    for shell in (cab,sleeper):
        clean_panel(shell);unwrap_body(shell);controlled_normals(shell)
    linen=v.material('Peterbild sleeper textile',(.48,.46,.42),0,.88)
    sleeper.data.materials.append(linen)
    middle=Vector((0,.96,2.36))
    for face in sleeper.data.polygons:
        p=face.center
        in_lining=abs(p.x)<1.115 and .075<p.y<1.845 and 1.39<p.z<3.405
        if in_lining and face.normal.dot(middle-p)>0:
            face.material_index=1
    dark.append(model.box('Peterbild bunk plinth',(0,1.39,1.5325),(1.84,.70,.255),v.DARK,.025))
    dark.append(model.box('Peterbild bunk support deck',(0,1.39,1.67),(2.0,.73,.02),v.DARK,.007))
    join(dark,'Peterbild sleeper dark fittings')
    model.box('Peterbild bunk mattress',(0,1.39,1.75),(1.98,.70,.14),
              bpy.data.materials['Peterbild woven seat fabric'],.055)
    model.box('Peterbild bunk pillow',(-.65,1.39,1.87),(.46,.52,.12),linen,.050)
