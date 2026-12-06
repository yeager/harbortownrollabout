"""Build the patrol boat's radar and wheelhouse roof fittings in metres."""

from math import copysign, cos, sin, tau

import bpy

from build_vehicles import OUT_DIR, SOURCE_DIR, clear_scene, cube, cylinder, material, profile_loft


def build_radar():
    clear_scene()
    enamel = material("Marine ivory enamel", (.86, .88, .85), .12, .32)
    gasket = material("Graphite sealing collar", (.036, .044, .051), .18, .51)
    radome = material("Warm ceramic antenna face", (.68, .74, .74), .08, .39)

    def ring(width, depth, height):
        return [(width * copysign(abs(cos(a)) ** .65, cos(a)),
                 depth * copysign(abs(sin(a)) ** .65, sin(a)), height)
                for a in (tau * i / 24 for i in range(24))]

    profile_loft("Radar drive housing", [
        ring(width, depth, z) for z, width, depth in (
            (0, .084, .073), (.009, .098, .087), (.027, .098, .087),
            (.041, .091, .080), (.111, .071, .060), (.126, .056, .050),
        )
    ], enamel, None, unwrap=True)
    profile_loft("Radar bearing collar", [
        ring(width, depth, z) for z, width, depth in (
            (.116, .053, .049), (.127, .060, .055),
            (.151, .060, .055), (.162, .052, .047),
        )
    ], gasket, None, unwrap=True)
    antenna = profile_loft("Open-array antenna", [
        [(side * x, depth * f, .181 + height * g)
         for f, g in ((-.72, -1), (.59, -1), (.96, -.56), (1, .48),
                      (.68, 1), (-.55, 1), (-.94, .64), (-1, -.50))]
        for side, x, depth, height in (
            (-1, .516, .036, .021), (-1, .499, .051, .027),
            (-1, .422, .057, .033), (-1, .074, .063, .040),
            (1, .074, .063, .040), (1, .422, .057, .033),
            (1, .499, .051, .027), (1, .516, .036, .021),
        )
    ], enamel, None, unwrap=True)
    antenna.data.materials.append(radome)
    for face in antenna.data.polygons[:-2]:
        if face.index % 8 in (5, 6, 7):
            face.material_index = 1

    # The scene attaches this assembly at the height of the radar drive.
    # Negative Z here reaches the wheelhouse roof below the drive.
    hardware = material("Brushed marine hardware", (.35,.39,.41), .65,.30)
    lens = material("Searchlight optical glass", (.73,.82,.86), .22,.16)
    profile_loft("Flanged radar pedestal", [
        ring(width, depth, z) for z, width, depth in (
            (-.603,.151,.117), (-.584,.151,.117), (-.574,.140,.106),
            (-.556,.096,.073), (-.515,.071,.061), (-.062,.056,.049),
            (-.044,.076,.064), (-.009,.076,.064), (.002,.069,.059),
        )
    ], enamel, None, unwrap=True)
    for x in (-.11,.11):
        for y in (-.074,.074):
            cylinder("Radar flange hex bolt", (x,y,-.572), .013,.013,hardware,False,6)

    for side in (-1,1):
        antenna_x = side*.84
        antenna_y = -.54
        profile_loft("VHF antenna deck gland", [
            [(antenna_x+x, antenna_y+y, z) for x,y,z in ring(radius,radius,z)]
            for z,radius in ((-.602,.045),(-.582,.045),(-.571,.036),
                             (-.556,.028),(-.514,.028),(-.505,.021))
        ], hardware, None, unwrap=True)
        sections = [
            (0,-.514,.017), (.008,-.458,.014), (.023,-.302,.011),
            (.070,.020,.008), (.118,.333,.0045), (.126,.375,.003),
        ]
        whip = []
        for lean, z, radius in sections:
            whip.append([
                (antenna_x + side*lean + radius*cos(angle),
                 antenna_y - .16*lean + radius*sin(angle), z)
                for angle in (tau*i/10 for i in range(10))
            ])
        profile_loft("Tapered VHF whip",whip,gasket,None,unwrap=True)

    lamp_y = 1.53
    cube("Searchlight swivel foot", (0,lamp_y,-.584), (.195,.172,.041), hardware,.009)
    cylinder("Searchlight swivel", (0,lamp_y,-.550), .049,.037,gasket,False,24)
    cube("Searchlight yoke bridge", (0,lamp_y,-.526), (.174,.083,.027), hardware,.006)
    for side in (-1,1):
        cube("Searchlight yoke arm", (side*.076,lamp_y,-.484), (.023,.062,.076), hardware,.007)
        cylinder("Searchlight tilt pivot", (side*.088,lamp_y,-.451), .017,.012,hardware,True,16)
    light_profile = [
        (-.090,.035), (-.078,.050), (-.052,.063), (.040,.062),
        (.057,.068), (.076,.068), (.084,.058), (.084,.049),
    ]
    reflector = profile_loft("Searchlight housing and bezel", [
        [(radius*cos(angle),lamp_y+y,-.451+radius*sin(angle))
         for angle in (tau*i/32 for i in range(32))]
        for y,radius in light_profile
    ], enamel, None, unwrap=True)
    reflector.data.materials.append(hardware)
    reflector.data.materials.append(lens)
    for face in reflector.data.polygons:
        if len(face.vertices) == 32:
            face.use_smooth = False
            if face.center.y > lamp_y:
                face.material_index = 2
        elif face.center.y > lamp_y+.040:
            face.material_index = 1

    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=f"{SOURCE_DIR}/PatrolRadar.blend", compress=True)
    bpy.ops.export_scene.gltf(filepath=f"{OUT_DIR}/PatrolRadar.glb", export_format="GLB")


if __name__ == "__main__":
    build_radar()
