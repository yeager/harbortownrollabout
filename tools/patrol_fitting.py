"""Mount adhesive livery on the evaluated patrol SUV panels."""
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def fit_panels(vehicle):
    def shell(prefix):
        points,faces=[],[]
        for obj in vehicle.children:
            if obj.name.startswith(prefix) and "holder" not in obj.name:
                start=len(points)
                points.extend(obj.matrix_world @ v.co for v in obj.data.vertices)
                faces.extend([start+i for i in p.vertices] for p in obj.data.polygons)
        assert faces, prefix
        return BVHTree.FromPolygons(points,faces)

    def transfer(prefix, backing, axis, distance=.00168):
        index = "XYZ".index(axis)
        for obj in vehicle.children:
            if not obj.name.startswith(prefix) or obj.name.startswith(("Rear registration plate", "Front registration plate")):
                continue
            world=obj.matrix_world
            local=world.inverted()
            points = [world @ v.co for v in obj.data.vertices]
            low = min(p.z for p in points)
            high = max(p.z for p in points)
            for v in obj.data.vertices:
                point=world @ v.co
                direction=Vector((0,0,0))
                direction[index] = 1 if point[index]>0 else -1
                hit,normal,_,_=backing.ray_cast(point+.06*direction,-direction,.13)
                if hit is not None:
                    gap = distance / max(.45, abs(normal[index]))
                    height = (point.z-low)/max(.001,high-low)
                    if obj.name.startswith(("Front wing blue","Rear quarter blue","Rear diffuser")):
                        gap += .006*height if axis == "X" else .006*(1-height)
                    elif obj.name.startswith("Patrol door lettering"):
                        gap += .0095*height
                    elif obj.name.startswith("Retroreflective"):
                        gap += .002*height
                    v.co=local @ (hit+gap*direction)
            obj.data.update()

    skin=shell("Pressed door skin")
    transfer(("Retroreflective Battenburg panel","Front wing blue reflector","Rear quarter blue reflector",
              "Patrol door lettering","Unit fleet identifier"),skin,"X")
    bumper=shell("Wrapped bumper stamping")
    transfer(("Fluorescent front bumper transfer","Tailgate blue identity panel",
              "Tailgate horizontal reflective band"),bumper,"Y")
    transfer(("Tailgate police lettering","Tailgate fleet marking"),shell("Tailgate blue identity panel"),"Y")
    transfer("Rear registration",shell("Rear registration plate"),"Y")
    transfer("Front registration",shell("Front registration plate"),"Y")
    transfer("Bonnet police legend",shell("Twin-ridge clamshell bonnet"),"Z")
    transfer(("Front parking sensor seal","Rear parking sensor seal","Headlamp washer cap",
              "Rear reflector surround","Rear diffuser"),bumper,"Y")
    transfer("Rear bumper reflector",shell("Rear reflector surround"),"Y")
    for end in ("Front", "Rear"):
        transfer(end+" parking sensor face",shell(end+" parking sensor seal"),"Y")
