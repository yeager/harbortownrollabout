"""Build flush aircraft door seals on a curved fuselage."""

import math

from mathutils import Vector


# Flat rubber gaskets follow the skin. Miter the two edges at each corner
# and project both edges independently to keep the width through bends.
def door_seal(cabin, side, outline, seal_vertices, seal_faces):
    corners = [Vector(point) for point in outline]
    edges = [(b - a).normalized() for a, b in zip(corners, corners[1:] + corners[:1])]
    miters = []
    for i, outgoing in enumerate(edges):
        incoming = edges[i - 1]
        tangent = (incoming + outgoing) / (1 + incoming.dot(outgoing))
        miters.append(Vector((-tangent.y, tangent.x)) * .012)
    first = len(seal_vertices)
    for i, start in enumerate(corners):
        following = (i + 1) % len(corners)
        end = corners[following]
        steps = math.ceil((end - start).length / .065)
        for step in range(steps):
            t = step / steps
            center = start.lerp(end, t)
            offset = miters[i].lerp(miters[following], t)
            for y, z in (center - offset, center + offset):
                hit, contact, normal, _ = cabin.ray_cast((side * 2, y, z), (-side, 0, 0))
                if not hit:
                    raise ValueError("Cabin door seal must meet the fuselage")
                seal_vertices.append(contact + normal * .009)
    for index in range(first, len(seal_vertices), 2):
        following = index + 2 if index + 2 < len(seal_vertices) else first
        face = (index, following, following + 1, index + 1)
        seal_faces.append(face if side > 0 else face[::-1])
