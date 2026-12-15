"""Molded road-truck bumper panels, in Blender metre coordinates."""
from build_vehicles import profile_loft


def wrapped_panel(name, width, front, bottom, top, depth, return_depth, finish, parent):
    sections = []
    for i in range(33):
        u = -1 + i/16
        x = width*u*.5
        t = max(0.0, min(1.0, (abs(u)-.68)/.32))
        turn = t*t*(3-2*t)
        y = front + return_depth*turn
        # Lift the outboard underside slightly, retaining the centre clearance.
        low = bottom + .018*turn
        sections.append([(x,y+dy,z) for dy,z in (
            (depth,low+.025),(.045,low),(.012,low+.014),
            (0,top-.037),(.013,top-.015),(.055,top),
            (depth,top-.018),
        )])
    from truck_pressed_panels import controlled_normals
    return controlled_normals(profile_loft(name, sections, finish, parent, unwrap=True))
