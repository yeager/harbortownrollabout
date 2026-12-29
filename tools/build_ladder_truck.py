"""Build the Harbor Town turntable ladder truck in its road configuration."""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (
    BLACK, BLUE_LAMP, DARK, GLASS, HEADLAMP, METAL, PAINT_RED, PAINT_WHITE, PAINT_YELLOW,
    RUBBER, TAIL_LAMP, bpy, clear_scene, cube, cylinder, export_vehicle, pipe, profile_loft, text_obj,
)
from mathutils import Vector


def add_front_bumper(root):
    def part(name, position, dimensions, finish, bevel):
        return cube(name, position, dimensions, finish, bevel, root, bevel_segments=2)

    # The apron wraps toward the entry steps and frames an open cooling duct.
    bumper_sections = (
        (-1.18, -3.668, .729, .965), (-1.14, -3.763, .704, 1.017),
        (-1.06, -3.838, .687, 1.047), (-.94, -3.883, .681, 1.057),
        (-.77, -3.908, .681, 1.062), (-.63, -3.914, .687, 1.062),
    )
    for side in (-1, 1):
        profile_loft("Front bumper wraparound cheek", [
            [(side * abs(x), y + dy, z) for dy, z in (
                (.18, bottom + .027), (.049, bottom), (.014, bottom + .011),
                (0, bottom + .043), (0, top - .041), (.025, top - .013),
                (.071, top), (.182, top - .022),
            )]
            for x, y, bottom, top in bumper_sections
        ], PAINT_RED, root, unwrap=True)
        part("Front bumper fog lamp bezel", (side * .89, -3.884, .848),
             (.266, .061, .128), DARK, .030)
        part("Front bumper fog lamp reflector", (side * .89, -3.918, .848),
             (.211, .021, .090), METAL, .009)
        part("Front bumper fog lamp lens", (side * .89, -3.932, .848),
             (.182, .015, .068), HEADLAMP, .006)
        part("Front bumper step cheek", (side * 1.023, -3.641, .692),
             (.285, .174, .259), PAINT_RED, .036)
    part("Front bumper upper bridge", (0, -3.829, 1.013),
         (1.335, .178, .10), PAINT_RED, .028)
    part("Front lower valance", (0, -3.815, .706),
         (1.352, .205, .098), DARK, .029)
    part("Front lower intake back", (0, -3.720, .851),
         (1.324, .060, .211), BLACK, .026)
    for z in (.775, .820, .865, .910):
        part("Front lower intake louvre", (0, -3.839, z),
             (1.225, .094, .023), DARK, .008)
    for x in (-.43, -.215, 0, .215, .43):
        part("Front lower intake support", (x, -3.788, .846),
             (.020, .099, .163), DARK, .005)
    part("Front registration mount", (0, -3.931, 1.005),
         (.492, .050, .100), DARK, .013)
    part("Front registration plate", (0, -3.960, 1.005),
         (.455, .013, .081), PAINT_WHITE, .006)
    front_plate = text_obj("Front registration lettering", "SJT 731",
                           (0, -3.968, .984), .064, DARK, root=root, flat=True)
    front_plate.rotation_euler = (math.pi / 2, 0, 0)
    front_plate.location.x = -(min(v.co.x for v in front_plate.data.vertices)
                               + max(v.co.x for v in front_plate.data.vertices)) / 2
    glyph_uv = front_plate.data.uv_layers.active
    if glyph_uv is None:
        glyph_uv = front_plate.data.uv_layers.new()
    for loop in front_plate.data.loops:
        point = front_plate.data.vertices[loop.vertex_index].co
        glyph_uv.data[loop.index].uv = (point.x / .455, point.y / .081)


def add_rear_camera(root):
    def mount(name, position, dimensions, finish, bevel):
        return cube(name, position, dimensions, finish, bevel, root, bevel_segments=2)

    mount("Rear camera mounting plate", (0, 3.872, 1.596), (.177, .038, .103), DARK, .014)
    mount("Rear camera weather housing", (0, 3.907, 1.595), (.121, .075, .081), DARK, .018)
    mount("Rear camera rain visor", (0, 3.928, 1.635), (.135, .083, .016), DARK, .006)
    for name, y, radius, depth, finish in (
        ("Rear camera lens surround", 3.948, .027, .015, METAL),
        ("Rear camera optical glass", 3.956, .019, .008, GLASS),
    ):
        optic = cylinder(name, (0, y, 1.594), radius, depth, finish,
                         axis_x=False, root=root, vertices=24)
        optic.rotation_euler.x = math.pi / 2
    for side in (-1, 1):
        screw = cylinder("Rear camera mounting screw", (side*.073, 3.896, 1.595), .008, .010,
                         METAL, axis_x=False, root=root, vertices=6)
        screw.rotation_euler.x = math.pi / 2


def finish_vented_wheel_disc(disc):
    # The ventilation booleans split the cylinder caps into several polygons.
    # Keep all of those polygons flat while preserving the rounded rim edge.
    mesh = disc.data
    for polygon in mesh.polygons:
        if abs(polygon.normal.z) > .999:
            polygon.use_smooth = False
    if mesh.has_custom_normals:
        mesh.normals_split_custom_set([(0, 0, 0)] * len(mesh.loops))


def build():
    clear_scene()
    root = bpy.data.objects.new("Harbor Town ladder truck", None)
    bpy.context.collection.objects.link(root)

    def part(name, pos, size, finish, bevel=.035):
        return cube(name, pos, size, finish, bevel, root, bevel_segments=2)

    def beam(name, start, end, width, finish=METAL):
        a, b = Vector(start), Vector(end)
        bar = part(name, (a + b) / 2, (width, width, (b - a).length), finish, 0)
        bar.rotation_euler = (b - a).to_track_quat('Z', 'Y').to_euler()

    # Separate longitudinal rails leave visible space for the drivetrain.
    for side in (-1, 1):
        x = side * .56
        part("Chassis rail web", (x, .08, .74), (.105, 7.25, .26), DARK, .014)
        for z in (.611, .869):
            part("Chassis rail flange", (x, .08, z), (.192, 7.25, .047), DARK, .012)
    for y in (-3.46, -2.04, -.12, 1.03, 3.46):
        part("Chassis crossmember", (0, y, .75), (1.23, .18, .16), DARK, .024)
    for y in (-1.03, 3.38):
        part("Outrigger transverse cassette", (0, y, .86), (2.10, .29, .22), DARK, .027)
        for side in (-1, 1):
            part("Outrigger sleeve collar", (side*.91, y, .86),
                 (.123, .34, .27), METAL, .020)
    for y in (-2.58, 1.62, 2.69):
        cylinder("Carrier axle beam", (0, y, .49), .087, 1.90, DARK, root=root, vertices=24)
        for side in (-1, 1):
            for leaf in range(3):
                length = .58 - .084*leaf
                part("Leaf spring pack", (side*.56, y, .528 + .021*leaf),
                     (.132, length, .027), DARK, .010)
            for offset in (-.13, .13):
                part("Axle spring hanger", (side*.56, y+offset, .584),
                     (.145, .068, .155), METAL, .014)
            axle_label = "Tandem" if y > 0 else "Front"
            spring_x = side*.56
            part(f"{axle_label} spring upper saddle", (spring_x,y,.589),
                 (.207,.224,.029), METAL, .009)
            part(f"{axle_label} axle lower clamp plate", (spring_x,y,.402),
                 (.230,.253,.034), DARK, .014)
            for x in (spring_x-.092, spring_x+.092):
                pipe(f"{axle_label} spring U-bolt", [
                    (x,y-.101,.377), (x,y-.101,.585),
                    (x,y-.082,.609), (x,y-.049,.619),
                    (x,y+.049,.619), (x,y+.082,.609),
                    (x,y+.101,.585), (x,y+.101,.377),
                ], .011, METAL, root)
                for offset in (-.101,.101):
                    cylinder(f"{axle_label} spring locknut", (x,y+offset,.377), .022,.027,
                             METAL,axis_x=False,root=root,vertices=6)
            brake_x = side * .76
            for name, offset, radius, length, finish in (
                ("Axle brake chamber", -.120, .090, .106, DARK),
                ("Brake chamber clamp", -.163, .096, .022, METAL),
                ("Brake chamber pushrod", -.033, .018, .112, METAL),
            ):
                chamber = cylinder(name, (brake_x, y+offset, .565),
                                   radius, length, finish, axis_x=False, root=root, vertices=20)
                chamber.rotation_euler.x = math.pi/2
        if y > 0:
            part("Differential housing", (0, y, .492), (.43, .39, .31), DARK, .10)
            for name, offset, radius, depth, finish in (
                ("Differential cover flange", .188, .139, .032, DARK),
                ("Differential cover", .210, .122, .025, METAL),
            ):
                cylinder(name, (0,y+offset,.492), radius, depth, finish,
                         axis_x=False, root=root).rotation_euler.x = math.pi/2
            for bolt in range(10):
                angle = math.tau * bolt / 10
                cylinder("Differential cover bolt", (.128*math.cos(angle),y+.207,.492+.128*math.sin(angle)),
                         .011,.015,METAL,axis_x=False,root=root,vertices=6).rotation_euler.x = math.pi/2
            cylinder("Differential fill plug", (0,y+.23,.525), .022,.021,
                     DARK,axis_x=False,root=root,vertices=6).rotation_euler.x = math.pi/2
            cylinder("Differential drain plug", (0,y+.063,.331), .024,.027,
                     METAL,axis_x=False,root=root,vertices=6)
    def damper(label, lower, upper):
        lower, upper = Vector(lower), Vector(upper)
        collar = lower.lerp(upper,.66)
        for suffix, start, end, radius, finish in (
            ("body",lower,collar,.054,DARK),
            ("piston rod",collar,upper,.025,METAL),
        ):
            direction = end-start
            segment = cylinder(f"{label} {suffix}",(start+end)*.5,radius,direction.length,finish,
                               axis_x=False,root=root,vertices=20)
            segment.rotation_euler = direction.to_track_quat("Z","Y").to_euler()
        for eye in (lower,upper):
            cylinder("Damper eye bushing",eye,.055,.092,RUBBER,root=root,vertices=20)
            cylinder("Damper eye bolt",eye,.032,.119,METAL,root=root,vertices=12)

    for side in (-1, 1):
        damper("Front damper", (side*.70,-2.548,.505), (side*.637,-2.374,.84))
        part("Damper upper chassis bracket", (side*.615,-2.374,.848),
             (.135,.116,.13),DARK,.018)
        for y in (1.62, 2.69):
            damper("Rear damper", (side*.714,y+.052,.487), (side*.653,y+.31,.813))
            part("Rear damper lower axle bracket", (side*.691,y+.049,.488),
                 (.141,.161,.116), DARK, .014)
            part("Rear damper upper frame bracket", (side*.614,y+.31,.809),
                 (.169,.132,.137), DARK, .017)
    pipe("Front anti-roll bar", [
        (-.75,-2.61,.522),(-.74,-2.77,.55),(-.68,-2.89,.576),(-.58,-2.94,.584),
        (.58,-2.94,.584),(.68,-2.89,.576),(.74,-2.77,.55),(.75,-2.61,.522),
    ], .031, DARK, root)
    for side in (-1, 1):
        cylinder("Anti-roll bar rubber bush", (side*.555,-2.94,.584),
                 .055,.093,RUBBER,root=root,vertices=18)
        part("Anti-roll bar clamp", (side*.555,-2.94,.632),
             (.111,.133,.079),METAL,.013)
        part("Anti-roll bar axle bracket", (side*.751,-2.58,.503),
             (.105,.121,.113),DARK,.018)
        cylinder("Anti-roll bar link bolt", (side*.75,-2.598,.522),
                 .028,.123,METAL,root=root,vertices=12)
    pipe("Front steering tie rod", [
        (-.885,-2.46,.465),(-.82,-2.39,.454),(-.72,-2.35,.446),
        (.72,-2.35,.446),(.82,-2.39,.454),(.885,-2.46,.465),
    ], .026, METAL, root)
    for side in (-1, 1):
        part("Tie rod end socket", (side*.885,-2.461,.465), (.097,.129,.082),DARK,.023)
        cylinder("Steering arm ball stud", (side*.885,-2.49,.493),
                 .023,.090,METAL,axis_x=False,root=root,vertices=12)
    part("Steering gear housing", (-.657,-3.058,.768), (.226,.291,.229), DARK, .033)
    part("Steering gear frame mount", (-.613,-3.055,.758), (.166,.305,.247), METAL, .017)
    cylinder("Steering gear sector shaft", (-.778,-3.058,.714), .047,.083,
             METAL,root=root,vertices=24)
    beam("Steering pitman arm", (-.813,-3.058,.714), (-.815,-3.028,.585), .072, DARK)
    part("Pitman drag link socket", (-.815,-3.028,.585), (.094,.106,.085), METAL, .025)
    pipe("Longitudinal steering drag link", [
        (-.815,-3.028,.585), (-.824,-2.927,.595),
        (-.853,-2.687,.564), (-.878,-2.515,.531),
    ], .024, METAL, root)
    part("Drag link steering arm socket", (-.878,-2.515,.531), (.093,.101,.084), DARK, .024)
    for side in (-1, 1):
        rail_x = side * .53
        part("Front brake hose frame bracket", (rail_x,-2.945,.684),
             (.093,.091,.073), METAL, .012)
        pipe("Front brake chamber air hose", [
            (rail_x,-2.945,.688), (side*.582,-2.953,.681),
            (side*.662,-2.947,.653), (side*.723,-2.910,.622),
            (side*.758,-2.866,.587), (side*.76,-2.765,.565),
        ], .014, RUBBER, root)
        front_union = cylinder("Front brake chamber hose union", (side*.76,-2.755,.565),
                               .025,.038,METAL,axis_x=False,root=root,vertices=8)
        front_union.rotation_euler.x = math.pi/2
        part("Rear brake air manifold", (rail_x, .98, .603), (.15, .12, .092), METAL, .013)
        pipe("Brake air feed along chassis", [
            (rail_x,.93,.603), (rail_x,.66,.599),
            (rail_x,.46,.599), (rail_x,.32,.646),
        ], .013, DARK, root)
        for axle_y, outlet in ((1.62, .99), (2.69, 1.032)):
            chamber_y = axle_y-.175
            pipe("Rear brake chamber air hose", [
                (rail_x,outlet,.592), (rail_x,1.14,.568 if axle_y < 2 else .543),
                (rail_x,chamber_y-.20,.568 if axle_y < 2 else .543),
                (side*.585,chamber_y-.11,.584), (side*.662,chamber_y-.07,.605),
                (side*.728,chamber_y-.041,.588), (side*.76,chamber_y-.009,.565),
            ], .014, RUBBER, root)
            union = cylinder("Brake chamber hose union", (side*.76,chamber_y,.565),
                             .025,.038,METAL,axis_x=False,root=root,vertices=8)
            union.rotation_euler.x = math.pi/2
    midship_y = .057
    for start, end in (((0,-1.92,.58),(0,1.43,.49)), ((0,1.82,.49),(0,2.50,.49))):
        a, b = Vector(start), Vector(end)
        axis = (b-a).normalized()
        shaft_rotation = axis.to_track_quat("Z", "Y").to_euler()
        sections = [(a+axis*.06, b-axis*.06)]
        if a.y < midship_y < b.y:
            flange_center = a + axis * ((midship_y-a.y) / axis.y)
            sections = [(a+axis*.06, flange_center-axis*.043),
                        (flange_center+axis*.043, b-axis*.06)]
            for side in (-1, 1):
                flange = cylinder("Midship coupling flange", flange_center+axis*(side*.022),
                                  .105,.043,METAL,axis_x=False,root=root,vertices=32)
                flange.rotation_euler = shaft_rotation
            for index in range(6):
                angle = math.tau * index / 6
                position = flange_center+axis*.05 + Vector((.079*math.cos(angle),0,.079*math.sin(angle)))
                bolt = cylinder("Midship flange bolt head", position, .014,.016,
                                DARK,axis_x=False,root=root,vertices=6)
                bolt.rotation_euler = shaft_rotation
        for tube_start, tube_end in sections:
            shaft = cylinder("Tubular propeller shaft", (tube_start+tube_end)/2, .058,
                             (tube_end-tube_start).length, METAL, axis_x=False, root=root, vertices=24)
            shaft.rotation_euler = shaft_rotation
        for joint in (a, b):
            for side in (-1, 1):
                part("Propeller shaft yoke ear", joint+Vector((side*.057,0,0)),
                     (.047,.112,.127), DARK, .019)
            cylinder("Universal joint bearing pin", joint, .037, .172,
                     METAL, root=root, vertices=20)
        for rib in range(5):
            boot = cylinder("Sliding shaft boot rib", a+axis*(.12+rib*.029),
                            .070, .024, RUBBER, axis_x=False, root=root, vertices=20)
            boot.rotation_euler = shaft_rotation
    # The long shaft passes through a rubber-isolated bearing under the crossmember.
    bearing_y = -.12
    bearing_z = .58 + (.49 - .58) * (bearing_y + 1.92) / (1.43 + 1.92)
    bearing = cylinder("Driveshaft support bearing", (0, bearing_y, bearing_z),
                       .107, .103, RUBBER, axis_x=False, root=root, vertices=24)
    bearing.rotation_euler.x = math.pi / 2
    for offset in (-.053, .053):
        collar = cylinder("Support bearing face ring", (0, bearing_y+offset, bearing_z),
                          .087, .016, METAL, axis_x=False, root=root, vertices=24)
        collar.rotation_euler.x = math.pi / 2
    for side in (-1, 1):
        beam("Support bearing hanger", (side*.091,bearing_y,bearing_z+.016),
             (side*.154,bearing_y,.678), .056, METAL)
        part("Support bearing mounting foot", (side*.154,bearing_y,.663),
             (.095,.145,.029), METAL, .008)
        cylinder("Support bearing mounting bolt", (side*.169,bearing_y,.642), .020,.025,
                 DARK, axis_x=False, root=root, vertices=6)
    for x, y, length in ((-.81,-.24,1.00),(.79,.48,.54)):
        profile_loft("Underbody reservoir", [
            [(x+radius*math.cos(angle), y+offset, .785+radius*math.sin(angle))
             for angle in (math.tau*i/32 for i in range(32))]
            for offset, radius in (
                (-length*.50,.098), (-length*.485,.142), (-length*.45,.168),
                (-length*.40,.175), (length*.40,.175), (length*.45,.168),
                (length*.485,.142), (length*.50,.098),
            )
        ], METAL, root)
        cylinder("Reservoir drain hex", (x,y,.602), .031,.028,
                 METAL, axis_x=False, root=root, vertices=6)
        cylinder("Reservoir drain button", (x,y,.582), .019,.018,
                 DARK, axis_x=False, root=root, vertices=16)
        outlet = y+length*.50
        fitting = cylinder("Air line union", (x,outlet+.017,.785), .039,.047,
                           DARK, axis_x=False, root=root, vertices=6)
        fitting.rotation_euler.x = math.pi/2
        pipe("Reservoir air line", [
            (x,outlet+.030,.785), (x,outlet+.083,.785),
            (x*.85,outlet+.138,.832), (x*.71,outlet+.145,.851),
        ], .012, DARK, root)
        for offset in (-length*.31,length*.31):
            strap = cylinder("Reservoir retaining band", (x,y+offset,.785), .181,.063,
                             DARK, axis_x=False, root=root)
            strap.rotation_euler.x = math.pi/2
            part("Reservoir mounting bracket", (x*.84,y+offset,.855),
                 (.22,.095,.13), DARK, .018)
    # Front-mounted aftertreatment keeps the exhaust away from the tandem axles.
    part("Aftertreatment silencer shell", (.85,-1.62,.685), (.42,.73,.32), DARK, .085)
    part("Exhaust heat shield", (1.071,-1.62,.714), (.056,.65,.284), METAL, .020)
    for y in (-1.89,-1.35):
        part("Heat shield flanged bracket", (.81,y,.835), (.49,.065,.09), DARK, .014)
        for z in (.61,.81):
            cylinder("Heat shield fastener", (1.106,y,z), .020,.013,
                     DARK, root=root, vertices=6)
    for z in (.69,.75,.80):
        part("Heat shield pressed rib", (1.105,-1.62,z), (.022,.48,.019), METAL, .007)
    pipe("Exhaust feed pipe", [
        (.40,-2.27,.85),(.53,-2.23,.84),(.68,-2.16,.77),(.76,-2.04,.71),(.77,-1.96,.695)
    ], .046, METAL, root)
    pipe("Downturned side exhaust", [
        (.81,-1.26,.68),(.84,-1.19,.67),(.93,-1.14,.63),(1.08,-1.12,.60),(1.15,-1.12,.60)
    ], .048, METAL, root)
    cylinder("Recessed exhaust bore", (1.156,-1.12,.60), .040,.012, BLACK, root=root, vertices=24)
    profile_loft("Rolled exhaust outlet lip", [
        [(x,-1.12+r*math.cos(math.tau*j/24),.60+r*math.sin(math.tau*j/24)) for j in range(24)]
        for x,r in ((1.142,.052),(1.164,.052),(1.169,.045),(1.162,.039))
    ], METAL, root, close_ends=False)
    cab = part("Cab lower shell", (0, -2.63, 1.42), (2.36, 2.32, .85), PAINT_RED, .16)
    part("Cab roof", (0, -2.53, 2.75), (2.33, 2.18, .19), PAINT_RED, .09)
    part("Cab rear wall", (0, -1.53, 2.23), (2.3, .19, .98), PAINT_RED)
    part("Windscreen rubber gasket", (0, -3.636, 2.28), (2.225, .115, .758), RUBBER, .082)
    part("Windscreen", (0, -3.64, 2.28), (2.18, .12, .71), GLASS, .07)
    for pivot_x in (-.76, .14):
        boot = part("Wiper pivot boot", (pivot_x, -3.689, 1.963), (.068, .047, .063), RUBBER, .013)
        beam("Parked wiper arm", boot.location, (pivot_x + .255, -3.725, 2.052), .026, DARK)
        beam("Windscreen wiper blade", (pivot_x + .064, -3.716, 2.049),
             (pivot_x + .63, -3.716, 2.063), .030, RUBBER)
    opening = part("Grille opening tool", (0, -3.79, 1.39), (1.67, .40, .51), DARK, .051)
    bpy.context.view_layer.objects.active = cab
    cut = cab.modifiers.new("Recessed grille opening", "BOOLEAN")
    cut.operation = "DIFFERENCE"
    cut.object = opening
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(opening, do_unlink=True)
    part("Grille recess", (0, -3.637, 1.39), (1.64, .069, .49), BLACK, .044)
    for index in range(5):
        z = 1.216 + index * .084
        part("Grille slat", (0, -3.747, z), (1.56, .10, .038), DARK, .012)
    for x in (-.57, -.285, 0, .285, .57):
        part("Grille upright", (x, -3.696, 1.39), (.023, .053, .395), DARK, .005)
    add_front_bumper(root)
    part("Equipment deck", (0, 1.21, 1.64), (2.37, 5.22, .23), METAL)
    part("Rear apron", (0, 3.73, 1.3), (2.34, .27, .7), PAINT_RED)
    part("Rear access platform", (0, 3.92, .950), (1.64, .32, .065), METAL, .018)
    part("Rear towing crossmember", (0, 3.72, .695), (1.24, .20, .176), DARK, .025)
    for side in (-1, 1):
        part("Towing crossmember gusset", (side*.53, 3.55, .708),
             (.141, .29, .164), DARK, .019)
    part("Tow coupling mounting plate", (0, 3.845, .694), (.376, .079, .241), DARK, .033)
    for x in (-.126, .126):
        for z in (.620, .768):
            fastener = cylinder("Tow plate bolt", (x, 3.896, z), .018, .020,
                                METAL, axis_x=False, root=root, vertices=6)
            fastener.rotation_euler.x = math.pi/2
    for z in (.625, .765):
        part("Tow coupling jaw", (0, 3.948, z), (.175, .194, .065), DARK, .028)
    cylinder("Vertical coupling pin", (0, 3.982, .698), .028, .186,
             METAL, axis_x=False, root=root, vertices=20)
    cylinder("Tow pin cap", (0, 3.982, .796), .040, .028,
             DARK, axis_x=False, root=root, vertices=20)
    pipe("Tow pin lifting loop", [
        (-.027,3.982,.802),(-.035,3.982,.833),(-.025,3.982,.856),
        (0,3.982,.866),(.025,3.982,.856),(.035,3.982,.833),(.027,3.982,.802),
    ], .008, METAL, root)
    pipe("Tow pin retaining clip", [
        (-.052,3.981,.605),(.047,3.981,.605),(.062,3.997,.605),
        (.057,4.016,.605),(.027,4.022,.605),(-.023,4.009,.605),
    ], .006, METAL, root)
    for index in range(16):
        center = (index - 7.5) * .094
        part("Rear platform anti-slip rib", (center, 3.941, .985), (.028, .239, .012), DARK, .003)
    for side in (-1, 1):
        part("Rear platform bracket", (side * .67, 3.78, .853), (.10, .23, .17), DARK, .012)
        x = side * 1.081
        pipe("Rear access grab rail", [(x, 3.872, 1.375), (x, 3.975, 1.406),
                                      (x, 3.975, 1.585), (x, 3.871, 1.617)],
             .019, METAL, root)
    for column in range(10):
        center = (column - 4.5) * .199
        height = 1.503 if column % 2 == 0 else 1.415
        part("Rear warning checker", (center, 3.868, height), (.194, .010, .086), PAINT_YELLOW, .002)
    add_rear_camera(root)
    part("Rear registration plate holder", (0, 3.876, 1.177), (.511, .029, .120), DARK, .012)
    part("Rear registration plate", (0, 3.895, 1.177), (.478, .016, .098), PAINT_WHITE, .006)
    plate_text = text_obj("Rear registration lettering", "SJT 731", (.199, 3.907, 1.149),
                          .074, DARK, root=root, flat=True)
    plate_text.rotation_euler = (math.pi / 2, 0, math.pi)
    plate_text.location.x = (min(v[0] for v in plate_text.bound_box) + max(v[0] for v in plate_text.bound_box)) / 2
    for side in (-1, 1):
        part("Rear plate lamp housing", (side * .152, 3.885, 1.247), (.065, .039, .028), DARK, .005)
        part("Rear plate lamp diffuser", (side * .152, 3.894, 1.232),
             (.051, .031, .008), HEADLAMP, .003)
    for side in (-1, 1):
        x = side * 1.17
        part("Cab side glazing", (x, -2.64, 2.28), (.075, 1.87, .64), GLASS)
        for y in (-3.61, -2.47, -1.67):
            part("Cab pillar", (x, y, 2.29), (.1, .105, .83), PAINT_RED)
        for height in (2.12, 2.45):
            part("Mirror mounting foot", (side * 1.224, -3.584, height),
                 (.055, .155, .112), DARK, .019)
            pipe("Swept mirror support arm", [
                (side * 1.239, -3.591, height),
                (side * 1.355, -3.567, height),
                (side * 1.423, -3.472, height),
            ], .025, DARK, root)
            for offset in (-.032, .032):
                cylinder("Mirror bracket bolt", (side * 1.254, -3.584 + offset, height),
                         .012, .012, METAL, root=root, vertices=6)
        part("Mirror housing", (side * 1.43, -3.46, 2.30),
             (.12, .21, .416), DARK, .043)
        for label, height, pane_height in (("Main", 2.363, .246), ("Wide angle", 2.160, .095)):
            part(f"{label} mirror gasket", (side * 1.43, -3.360, height),
                 (.104, .022, pane_height + .018), RUBBER, .011)
            part(f"{label} mirror glass", (side * 1.43, -3.347, height),
                 (.087, .013, pane_height), METAL, .010)
        part("Reflective cab stripe", (x, -2.58, 1.71), (.045, 2.05, .10), PAINT_YELLOW)
        part("Cab door handle recess", (side * 1.184, -1.93, 1.61), (.023, .208, .083), DARK, .018)
        part("Cab door pull", (side * 1.203, -1.93, 1.614), (.028, .151, .035), PAINT_RED, .011)
        part("Cab step carrier", (side * .957, -3.35, .74), (.23, .39, .48), DARK, .04)
        pipe("Cab entry grab handle", [
            (side*1.181,-3.18,1.204), (side*1.224,-3.18,1.244),
            (side*1.224,-3.18,1.495), (side*1.183,-3.18,1.535),
        ], .018, METAL, root)
        for height in (.527, .792):
            part("Cab entry tread", (side * 1.112, -3.35, height), (.335, .422, .053), METAL, .013)
            for ridge in (-.139, -.07, 0, .07, .139):
                part("Cab step anti-slip ridge", (side * 1.113, -3.35 + ridge, height + .027),
                     (.281, .023, .015), DARK, .003)
        part("Headlamp housing", (side * .99, -3.754, 1.195), (.32, .112, .235), DARK, .041)
        part("Headlamp reflector surround", (side * .99, -3.810, 1.20), (.264, .028, .177), METAL, .029)
        part("Headlamp projector lens", (side * .944, -3.826, 1.222), (.102, .019, .081), HEADLAMP, .020)
        part("Headlamp running strip", (side * .99, -3.826, 1.149), (.224, .016, .018), HEADLAMP, .006)
        part("Headlamp indicator lens", (side * 1.062, -3.827, 1.222), (.084, .018, .075), PAINT_YELLOW, .016)
        part("Roof blue light", (side * .83, -3.35, 2.88), (.51, .23, .11), BLUE_LAMP)
        part("Rear lamp sealing gasket", (side * .958, 3.849, 1.19),
             (.374, .055, .221), RUBBER, .025)
        part("Rear lamp housing", (side * .958, 3.875, 1.19), (.36, .088, .21), DARK, .023)
        part("Rear position lens", (side * .958, 3.926, 1.253), (.302, .024, .049), TAIL_LAMP, .009)
        part("Rear brake lens", (side * 1.079, 3.926, 1.166), (.059, .024, .085), PAINT_RED, .009)
        part("Rear indicator lens", (side * .969, 3.926, 1.166), (.130, .024, .085), PAINT_YELLOW, .009)
        part("Rear reversing lens", (side * .849, 3.926, 1.166), (.083, .024, .085), PAINT_WHITE, .009)
        for offset in (-.019, .019):
            part("Rear reversing lens flute", (side * (.849 + offset), 3.94, 1.166),
                 (.007, .006, .061), METAL, .002)
        for lens_name, center_x, lens_width, lens_z, lens_height, finish, count in (
            ("Position", .958, .288, 1.253, .036, TAIL_LAMP, 12),
            ("Brake", 1.079, .047, 1.166, .068, TAIL_LAMP, 3),
            ("Indicator", .969, .114, 1.166, .068, PAINT_YELLOW, 6),
        ):
            for column in range(count):
                x_rib = center_x + lens_width*((column+.5)/count-.5)
                part(f"Rear {lens_name.lower()} lens optic", (side*x_rib, 3.939, lens_z),
                     (.006, .005, lens_height), finish, .002)
        for screw_x in (.799, 1.117):
            screw = cylinder("Rear lamp housing fastener", (side*screw_x, 3.922, 1.269),
                             .008, .010, METAL, axis_x=False, root=root, vertices=12)
            screw.rotation_euler.x = math.pi/2
        part("Deck reflective stripe", (x, 1.20, 1.57), (.055, 5.10, .095), PAINT_YELLOW)
        for y, width in ((-.54, 1.15), (.60, .94), (3.31, .61)):
            part("Locker surround", (side * .93, y, 1.28), (.47, width, .64), PAINT_RED)
            shutter_half_width = (width - .10) / 2
            shutter_profile = [(1.149, 1.016), (1.149, 1.544)]
            for index in range(11):
                z = 1.544 - index * .048
                shutter_profile.extend(((1.184, z), (1.198, z - .009), (1.198, z - .035)))
            shutter_profile.append((1.184, 1.016))
            shutter = profile_loft("Ribbed aluminium locker shutter", [
                [(side * offset, edge, height) for offset, height in shutter_profile]
                for edge in (y - shutter_half_width, y + shutter_half_width)
            ], METAL, root)
            for face in shutter.data.polygons:
                face.use_smooth = False
            for edge in (-1, 1):
                part("Locker guide rail", (side * 1.191, y + edge * shutter_half_width, 1.28),
                     (.052, .038, .552), DARK, .008)
            part("Locker handle insert", (side * 1.207, y, 1.071), (.030, .237, .055), DARK, .009)
            part("Locker handle grip", (side * 1.225, y, 1.071), (.018, .171, .023), METAL, .006)
        for y in (-1.03, 3.38):
            part("Stowed outrigger jack", (side * 1.02, y, .94), (.29, .24, .57), PAINT_RED)
            part("Outrigger foot", (side * 1.03, y, .64), (.33, .29, .065), DARK)
            # Keep the gasket above the foot and below the shutter guide.
            apron = .054 if y > 0 else 0.0
            part("Outrigger cover gasket", (side * (1.175 + apron), y, .838), (.028, .345, .310), DARK, .012)
            part("Outrigger cover", (side * (1.194 + apron), y, .838), (.036, .318, .284), PAINT_RED, .012)
            part("Outrigger cover reflector", (side * (1.214 + apron), y, .765), (.012, .246, .067), PAINT_YELLOW, .005)
            part("Outrigger cover recessed latch", (side * (1.212 + apron), y, .900), (.014, .098, .045), DARK, .005)
            part("Outrigger cover latch grip", (side * (1.218 + apron), y, .900), (.012, .065, .017), METAL, .003)
        for axle_y in (-2.58, 1.62, 2.69):
            axle_label = "Front" if axle_y < 0 else "Rear"
            # The arc clears the tyre at full radius and stays inside the mirror width.
            arch_angles = [math.radians(18 + step * 6) for step in range(25)]
            for label, section, finish in (
                (f"{axle_label} wheelhouse liner", ((.795,.520), (1.205,.520), (1.205,.550), (.795,.550)), DARK),
                (f"{axle_label} fender rolled edge", ((1.190,.521), (1.227,.521), (1.230,.539),
                                            (1.216,.559), (1.190,.551)), RUBBER),
            ):
                profile_loft(label, [
                    [(side*x, axle_y+radius*math.cos(angle), .49+radius*math.sin(angle))
                     for x, radius in section]
                    for angle in arch_angles
                ], finish, root)
            for offset in (-.34, .34):
                beam(f"{axle_label} wheelhouse stay", (side*.624, axle_y+offset, .844),
                     (side*.855, axle_y+offset, .909), .052, METAL)
        # Close the body above the tandem without covering either wheel opening.
        panel_sections = []
        for step in range(81):
            y = 1.035 + step * .025
            nearest_axle = min(abs(y - 1.62), abs(y - 2.69))
            arch_height = .49 + math.sqrt(max(0, .548**2 - nearest_axle**2))
            bottom = max(.685, arch_height)
            panel_sections.append([
                (side * 1.140, y, bottom + .018), (side * 1.164, y, bottom),
                (side * 1.185, y, bottom + .028), (side * 1.185, y, 1.548),
                (side * 1.163, y, 1.585), (side * 1.140, y, 1.585),
            ])
        profile_loft("Tandem wheel arch body panel", panel_sections, PAINT_RED, root)
        for axle_label, flap_y in (("Front", -2.035), ("Rear", 3.238)):
            part(f"{axle_label} mudflap hanger", (side * .997, flap_y, .622),
                 (.408, .096, .064), DARK, .014)
            part(f"{axle_label} rubber mudflap", (side * .997, flap_y + .032, .410),
                 (.365, .037, .367), RUBBER, .022)
            part(f"{axle_label} mudflap clamp", (side * .997, flap_y + .054, .561),
                 (.338, .026, .038), METAL, .005)
            for offset in (-.122, 0, .122):
                fastener = cylinder(f"{axle_label} mudflap clamp bolt",
                                     (side * .997 + offset, flap_y + .072, .561),
                                     .011, .015, DARK, axis_x=False, root=root, vertices=6)
                fastener.rotation_euler.x = math.pi/2
        tyre_profile = [
            (-.157,.295), (-.164,.387), (-.152,.444), (-.128,.474), (-.105,.490),
            (-.084,.490), (-.080,.481), (-.074,.481), (-.070,.490),
            (-.026,.490), (-.022,.480), (-.015,.480), (-.011,.490),
            (.011,.490), (.015,.480), (.022,.480), (.026,.490),
            (.070,.490), (.074,.481), (.080,.481), (.084,.490),
            (.105,.490), (.128,.474), (.152,.444), (.164,.387), (.157,.295),
        ]
        for y in (-2.58, 1.62, 2.69):
            profile_loft("Road tire", [
                [(side * (1.01 + offset), y + radius*math.cos(angle), .49 + radius*math.sin(angle))
                 for angle in (math.tau*i/48 for i in range(48))]
                for offset, radius in tyre_profile
            ], RUBBER, root, close_ends=False)
            cylinder("Rim bead lip", (side * 1.169, y, .49), .297, .061, METAL, root=root)
            cylinder("Wheel recess backing", (side * 1.200, y, .49), .264, .012, DARK, root=root)
            face = cylinder("Vented wheel disc", (side * 1.218, y, .49), .268, .027, METAL, root=root)
            for index in range(10):
                angle = math.tau * index / 10
                dy, dz = math.cos(angle), math.sin(angle)
                cutter = cylinder("Rim vent tool", (side * 1.220, y + .225 * dy, .49 + .225 * dz),
                                  .030, .052, DARK, root=root, vertices=12)
                bpy.context.view_layer.objects.active = face
                cut = face.modifiers.new("Wheel ventilation opening", "BOOLEAN")
                cut.operation = "DIFFERENCE"
                cut.object = cutter
                bpy.ops.object.modifier_apply(modifier=cut.name)
                bpy.data.objects.remove(cutter, do_unlink=True)
                nut_angle = angle + math.pi / 10
                cylinder("Wheel hex nut", (side * 1.237, y + .159 * math.cos(nut_angle),
                                           .49 + .159 * math.sin(nut_angle)),
                         .022, .032, METAL, root=root, vertices=6)
            finish_vented_wheel_disc(face)
            cylinder("Wheel hub flange", (side * 1.235, y, .49), .116, .032, DARK, root=root)
            cylinder("Wheel hub cap", (side * 1.251, y, .49), .083, .044, METAL, root=root)

    # The stowed ladder rests on a deck-mounted cradle behind the cab.
    part("Ladder transport cradle base", (0, -1.17, 1.77),
         (1.29, .41, .105), DARK, .025)
    part("Ladder transport cradle crosshead", (0, -1.20, 2.862),
         (1.29, .204, .125), PAINT_RED, .025)
    for side in (-1, 1):
        x = side*.51
        part("Ladder transport cradle upright", (x, -1.20, 2.29),
             (.142, .168, 1.06), PAINT_RED, .027)
        beam("Transport cradle diagonal stay", (x,-.74,1.81), (x,-1.20,2.54), .081, PAINT_RED)
        part("Transport cradle stay foot", (x, -.74, 1.777),
             (.173, .179, .053), DARK, .014)
        part("Ladder transport saddle steel", (x, -1.20, 2.927),
             (.237, .208, .055), DARK, .018)
        part("Ladder transport saddle rubber", (x, -1.20, 2.954),
             (.13, .179, .027), RUBBER, .008)
        for offset in (-.139,.139):
            cylinder("Transport cradle foot fastener", (x, -1.17+offset, 1.83),
                     .024, .023, METAL, axis_x=False, root=root, vertices=6)
    cylinder("Slew ring", (0, 2.48, 1.85), .80, .23, DARK, axis_x=False, root=root)
    part("Turntable housing", (0, 2.62, 2.07), (1.66, 1.56, .29), PAINT_RED)
    for side in (-1, 1):
        x = side * .51
        part("Ladder pivot cheek", (x, 2.72, 2.50), (.20, .72, .88), PAINT_RED, .075)
        base = Vector((x,1.92,2.13))
        tip = Vector((x,.55,2.98))
        lift_direction = (tip-base).normalized()
        for name,start,end,radius,finish in [
            ("barrel",.05,.72,.084,PAINT_RED),
            ("gland",.70,.755,.093,DARK),
            ("polished rod",.735,.97,.042,METAL),
        ]:
            tube = cylinder("Ladder lift "+name,base.lerp(tip,(start+end)/2),
                radius,(end-start)*(tip-base).length,finish,axis_x=False,root=root)
            tube.rotation_euler = lift_direction.to_track_quat("Z","Y").to_euler()
        for point,radius in [(base,.091),(tip,.075)]:
            cylinder("Ladder lift clevis eye",point,radius,.14,PAINT_RED,root=root,vertices=24)
            cylinder("Ladder lift clevis pin",point,.034,.203,METAL,root=root,vertices=16)
            for sign in (-1,1):
                retainer = point + Vector((sign*.106,0,0))
                cylinder("Ladder lift pin retainer",retainer,.043,.018,DARK,root=root,vertices=6)
        for z in (3.0, 3.42):
            beam("Main ladder chord", (x, -3.35, z), (x, 2.92, z), .075)
        for i in range(12):
            y = -3.35 + i * .52
            beam("Ladder web", (x, y, 3.0), (x, y + .26, 3.42), .047)
            beam("Ladder web", (x, y + .26, 3.42), (x, y + .52, 3.0), .047)
        beam("Nested ladder rail", (side * .37, -3.42, 3.19), (side * .37, 2.69, 3.19), .075)
        # The guide rollers sit just beneath the inner rail on transverse pins.
        for y in (-2.83, 2.37):
            part("Ladder section guide bracket", (x, y, 3.083),
                 (.099, .155, .211), METAL, .017)
            part("Ladder section guide carrier", (side * .445, y, 3.104),
                 (.138, .128, .102), DARK, .014)
            cylinder("Ladder section guide roller", (side * .376, y, 3.103),
                     .052, .063, RUBBER, root=root, vertices=24)
            cylinder("Ladder section guide axle", (side * .447, y, 3.103),
                     .019, .219, METAL, root=root, vertices=16)
            cylinder("Ladder section guide pin cap", (side * .563, y, 3.103),
                     .031, .022, DARK, root=root, vertices=12)
    for i in range(20):
        y = -3.3 + i * .31
        beam("Ladder rung", (-.51, y, 3.05), (.51, y, 3.05), .047)

    part("Rescue basket floor", (0, -3.79, 3.03), (1.77, .89, .12), METAL)
    part("Basket rear mounting crossbar", (0, -3.382, 3.095), (1.13, .12, .13), DARK, .024)
    cylinder("Basket hinge through pin", (0, -3.35, 3.21), .044, 1.22, METAL, root=root)
    for side in (-1, 1):
        x = side * .51
        part("Basket ladder-end hinge plate", (x, -3.285, 3.21),
             (.105, .21, .46), PAINT_RED, .041)
        part("Basket hinge clevis ear", (side * .583, -3.407, 3.19),
             (.072, .17, .27), DARK, .030)
        cylinder("Basket hinge bearing cap", (side * .623, -3.35, 3.21),
                 .071, .040, METAL, root=root, vertices=24)
        cylinder("Basket hinge pin retainer", (side * .646, -3.35, 3.21),
                 .034, .020, DARK, root=root, vertices=6)
    # Put the control stand to the right of the access path from the ladder.
    part("Basket control base", (.43, -4.01, 3.11), (.248, .23, .052), METAL, .011)
    part("Basket control pedestal", (.43, -4.01, 3.267), (.116, .132, .29), DARK, .014)
    part("Basket control housing", (.43, -4.01, 3.454), (.356, .225, .110), DARK, .023)
    part("Basket control faceplate", (.43, -4.01, 3.509), (.318, .184, .018), METAL, .007)
    part("Basket control display bezel", (.381, -4.065, 3.525), (.163, .067, .022), DARK, .008)
    part("Basket control display glass", (.381, -4.066, 3.537), (.129, .043, .011), GLASS, .003)
    for name, x, y, z, radius, depth, finish in (
        ("Joystick boot", .537, -3.987, 3.532, .034, .032, RUBBER),
        ("Joystick stem", .537, -3.987, 3.563, .010, .041, METAL),
        ("Joystick grip", .537, -3.987, 3.591, .020, .025, DARK),
        ("Stop button collar", .338, -3.964, 3.526, .026, .024, PAINT_YELLOW),
        ("Stop button", .338, -3.964, 3.545, .018, .020, PAINT_RED),
    ):
        cylinder("Basket control " + name, (x, y, z), radius, depth, finish,
                 axis_x=False, root=root, vertices=20)
    part("Rescue basket front panel", (0, -4.23, 3.23), (1.77, .075, .39), METAL)
    for side in (-1, 1):
        x = side * .86
        for y in (-4.22, -3.38):
            beam("Basket upright", (x, y, 3.05), (x, y, 3.65), .055)
        beam("Basket side rail", (x, -4.23, 3.65), (x, -3.38, 3.65), .055)
        vertices = []
        for index in range(4):
            bottom = .390 + index * .088
            top = bottom + .095
            vertices.extend((side * x, -4.272, z) for x, z in (
                (bottom, 3.077), (bottom + .088, 3.077),
                (top + .088, 3.384), (top, 3.384),
            ))
        faces = [tuple(range(i, i + 4)) for i in range(0, len(vertices), 4)]
        if side < 0:
            faces = [face[::-1] for face in faces]
        mesh = bpy.data.meshes.new("Diagonal basket markings")
        mesh.from_pydata(vertices, [], faces)
        mesh.materials.append(PAINT_RED)
        mesh.materials.append(PAINT_WHITE)
        for face in mesh.polygons:
            face.material_index = face.index % 2
        marking = bpy.data.objects.new("Rescue basket hazard markings", mesh)
        bpy.context.collection.objects.link(marking)
        marking.parent = root
    beam("Basket front guardrail", (-.86, -4.23, 3.65), (.86, -4.23, 3.65), .055)
    part("Basket designation plate", (0, -4.273, 3.23), (.43, .012, .235), PAINT_WHITE, .009)
    designation = text_obj("Unit designation", "112", (-.145, -4.283, 3.161), .17, DARK, root=root)
    designation.rotation_euler = (math.pi / 2, 0, 0)
    export_vehicle(root, "ladder_truck.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(
        filepath=str(Path(__file__).resolve().parents[1] / "source_blender/ladder_truck.blend")
    )


if __name__ == "__main__":
    build()
