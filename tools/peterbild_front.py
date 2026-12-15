"""Hollow grille surround and rolled tow-aperture bumper, Blender metres."""
import math
import build_vehicles as v
from peterbild_body import shell
from peterbild_doors import subtract,clean_panel
from peterbild_cab import join
from truck_cab_glazing import contour
from truck_bumper_panels import wrapped_panel
from truck_pressed_panels import controlled_normals
from build_camping_models import unwrap_body


def build(model):
    # Closed ring cross-section: rear flange, rolled crown, opening and return.
    sections=[]
    for y,w,lo,hi,radius in [(-3.385,.590,1.235,2.245,.073),
                            (-3.520,.590,1.235,2.245,.073),
                            (-3.559,.580,1.245,2.235,.065),
                            (-3.570,.505,1.325,2.163,.044),
                            (-3.385,.505,1.325,2.163,.044)]:
        sections.append([(x,y,z) for x,z in contour(-w,w,lo,hi,radius)])
    n=len(sections[0]);faces=[]
    for row in range(len(sections)):
        for i in range(n):
            j=(i+1)%n;next_row=(row+1)%len(sections)
            faces.append((row*n+i,row*n+j,next_row*n+j,next_row*n+i))
    surround=shell('Peterbild rolled grille surround',sum(sections,[]),faces,v.METAL,model.root)
    clean_panel(surround);unwrap_body(surround);controlled_normals(surround)
    model.box('Peterbild recessed radiator',(0,-3.445,1.744),(1.04,.060,.856),v.DARK,.018)
    bars=[]
    for index in range(18):
        bars.append(model.box('Peterbild grille vertical blade',
            ((index-8.5)*.052,-3.525,1.744),(.019,.025,.820),v.METAL,.004))
    # Rear crossrails connect every blade to the surround, with no floating strips.
    for z in (1.38,2.10):
        bars.append(model.box('Peterbild grille rear crossrail',
                    (0,-3.500,z),(1.04,.030,.024),v.METAL,.004))
    join(bars,'Peterbild supported grille blades')
    bumper=wrapped_panel('Peterbild rolled front bumper',2.21,-3.65,.595,.975,
                         .12,.045,v.METAL,model.root)
    for side in (-1,1):
        edge=contour(side*.60-.070,side*.60+.070,.749,.821,.025,steps=4)
        cutter=v.profile_loft('Temporary bumper tow aperture',
            [[(x,y,z) for x,z in edge] for y in (-3.80,-3.30)],v.DARK,None)
        subtract(bumper,cutter)
    clean_panel(bumper);unwrap_body(bumper)
    # Discard the uncut loft's custom-normal layer entirely; zeroing entries
    # still leaves weighted-normal interpolation across the new Boolean edges.
    normals=bumper.data.attributes.get('custom_normal')
    if normals is not None:
        bumper.data.attributes.remove(normals)
    bumper.data.set_sharp_from_angle(angle=math.radians(50))
    for face in bumper.data.polygons:
        if abs(face.normal.y)>.90:
            face.use_smooth=False
    mounts=[]
    for side in (-1,1):
        mounts.append(model.box('Peterbild bumper chassis bracket',
                     (side*.39,-3.340,.86),(.11,.390,.130),v.DARK,.012))
        mounts.append(model.box('Peterbild grille lower carrier',
                     (side*.46,-3.250,1.160),(.10,.280,.180),v.DARK,.012))
    join(mounts,'Peterbild front chassis brackets')
