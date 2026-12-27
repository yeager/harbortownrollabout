"""Generate the peninsula in metres. See sickla_udde_sources.md for attribution."""
import json
from pathlib import Path
import random
import subprocess
from tempfile import TemporaryDirectory

import numpy as np
from shapely import LineString, Point, Polygon, union_all
from shapely.geometry.polygon import orient
import trimesh

HERE = Path(__file__).parent
DATA = json.loads((HERE / "sickla_udde.geo.txt").read_text())
rng = random.Random(28)
scene = trimesh.Scene()
chunks = []
shells = []
cube = trimesh.creation.box()
crown = trimesh.creation.icosphere(subdivisions=1)
stone, zinc, glass, ivory = "696661", "384653", "456079", "f7efe0"


def add(mesh, colour, origin=(0, 0, 0), scale=(1, 1, 1), axes=np.eye(3), *, target=chunks):
    target.append(((mesh.vertices * scale) @ axes + origin, mesh.faces, colour))


def flush(name, rough=.78, metal=0):
    if not chunks:
        return
    vertices, faces, colours = [], [], []
    n = 0
    for v, f, c in chunks:
        vertices.append(v)
        faces.append(f + n)
        colours.extend([list(bytes.fromhex(c)) + [255]] * len(v))
        n += len(v)
    mesh = trimesh.Trimesh(np.vstack(vertices), np.vstack(faces), process=False)
    # Convert local east, south, elevation into glTF east, elevation, south.
    mesh.apply_transform(np.eye(4)[[0, 2, 1, 3]])
    mesh.visual = trimesh.visual.TextureVisuals(material=trimesh.visual.material.PBRMaterial(
        name=name, roughnessFactor=rough, metallicFactor=metal, baseColorFactor=[255]*4))
    mesh.visual.vertex_attributes["color"] = np.asarray(colours, dtype=np.uint8)
    scene.add_geometry(mesh, node_name=name, geom_name=name)
    chunks.clear()


def slab(shape, bottom, top, colour, *, target=chunks):
    if shape.is_empty:
        return
    if shape.geom_type != "Polygon":
        for p in getattr(shape, "geoms", []):
            slab(p, bottom, top, colour, target=target)
    elif shape.area > .002:
        mesh = trimesh.creation.extrude_polygon(shape, top-bottom, engine="earcut")
        add(mesh, colour, (0, 0, bottom), target=target)


def wall(a, b):
    tangent = np.subtract(b, a)
    tangent /= np.linalg.norm(tangent)
    axes = np.array([[*(-tangent), 0], [tangent[1], -tangent[0], 0], [0, 0, 1]])
    centre = np.array([*np.mean([a, b], axis=0), 0])

    def box(x, depth, h, width, thickness, height, colour, mesh=cube):
        add(mesh, colour, centre + [x, depth, h] @ axes, (width, thickness, height), axes)
    return box


def entrance():
    box = wall((1.14, -.09), (19.13, 11.67))
    gold, oak, black = "cca169", "914b2a", "323443"
    with TemporaryDirectory() as td:
        obj = Path(td)/"canopy.obj"
        subprocess.run(["bob", "eval", "--out", str(obj), "-"], check=True, text=True,
                       input="Canopy = box(6.6,1.05,.19) | bevel(all,.035,segs=3)\n")
        box(0, .51, 3.84, 1, 1, 1, gold, trimesh.load_mesh(obj))
    for side in (-1, 1):
        x = side*5.18
        box(side*7.33, .09, 8, .105, .13, 16, "77736b")
        box(x, .05, 2.15, 3.4, .14, 1.86, gold)
        for dx, width in [(-1.25, .66), (0, 1.63), (1.25, .66)]:
            box(x+dx, .13, 2.15, width, .04, 1.64, glass)
        box(x, .16, 1.19, 3.54, .35, .08, stone)
        box(9.4*side, .07, 14.3, 1.56, .16, 1.7, gold)
        box(9.4*side, .17, 14.3, 1.4, .05, 1.52, glass)
        for level in range(3):
            y = 4 + 4*level
            box(x, .39, y+1.94, 4.12, .8, 3.89, gold)
            for k in range(5):
                box(x, .81, y+.06+k*.115, 4.15, .09, .09, "b78d59")
            for dx in [-1, 1]:
                pane = ("51677a", "65859d", "40597a")[level]
                box(x+dx, .815, y+2.42, 1.84, .075, 2.56, pane)
                if (level == 1 and dx == side) or (level == 0 and dx == -side):
                    for row in range(9 if side == 1 else 17):
                        box(x+dx, .858, y+3.26-row*.065, 1.77, .012, .053, "a9b0ad")
                box(x+dx, .873, y+1.15, 1.87, .06, .055, gold)
                box(x+dx, .82, y+.85, 1.84, .08, .5, black)
                box(x+dx, .87, y+3.36, 1.87, .04, .055, gold)
                box(x+dx*2.08, .41, y+2.4, .06, .55, 2.52, glass)
            box(x, .84, y+3.91, 4.2, .22, .09, stone)
            box(side*2.38, .08, y+2.19, 1.43, .18, 3.22, gold)
            box(side*2.38, .19, y+2.36, 1.25, .05, 2.64, glass)
            box(side*2.38, .19, y+.84, 1.25, .05, .39, black)
    box(0, .08, 1.88, 4.92, .23, 3.74, oak)
    for x in [-1.23, 1.23]:
        box(x, .21, 3.03, 2.24, .05, 1.12, glass)
    box(-1.23, .21, 1.2, 2.24, .05, 2.32, "364b50")
    box(2, .21, 1.2, .76, .05, 2.32, glass)
    box(.93, .215, 1.21, 1.28, .065, 2.37, oak)
    box(.93, .255, 1.26, .25, .06, 1.97, zinc)
    box(.39, .31, 1.14, .05, .08, .79, "d2be92")
    box(0, .24, 1.87, .38, .17, 3.74, stone)
    for x, digit in [(-.08, "abdeg"), (.08, "abcdefg")]:
        for label, dx, dy in zip("abcdefg", [0,1,1,0,-1,-1,0], [2,1,-1,-2,-1,1,0]):
            if label in digit:
                box(x+.051*dx, .34, 2.57+.055*dy, .02 if dx else .12, .025,
                    .11 if dx else .02, ivory)
    for x in [-1.6, 1.6]:
        box(x, .65, 3.735, .24, .24, .025, ivory)
    for i in range(10):
        box(.37+i*.123, .251, 1.2, .009, .008, 2.32, "773f26")
    box(0, .345, 1.24, .20, .04, .36, zinc)
    for i in range(4):
        box(0, .37, 1.32-.055*i, .14, .015, .015, stone)
    box(0, 1.5, -.028, 14.5, 3.1, .045, "c4baac")
    flush("Kanalgata entrance", .48, .12)


def block(b):
    shape = orient(Polygon(b["path"], b["holes"]))
    height = b["height"]
    custom = b["id"] == 43024387
    paint = ivory if custom or len(b["path"]) <= 15 else rng.choice(
        ["c77452", "d79267", "e4af76", "c06048", "e7d2ab"])
    if custom:
        for i, part in enumerate(DATA["wings"]):
            mesh = trimesh.creation.extrude_polygon(Polygon(part), 13, engine="earcut")
            if i == 0:
                v = mesh.vertices
                depth = (v[:, :2]-[10.12, 5.78]) @ [-.547, .837]
                v[v[:, 2] > 0, 2] = 16 + depth[v[:, 2] > 0]/7.6
            add(mesh, paint)
        entrance()
    else:
        slab(shape, 0, height-.28, paint)
        slab(shape.buffer(.16, join_style="mitre"), height-.28, height, zinc)
        # Only the shadow caster uses coarse arcs on the roof lip and plinth.
        shells.extend(chunks)
        slab(shape.buffer(-.45, quad_segs=4), height, height+.06, "737979", target=shells)
        slab(shape.buffer(.04, quad_segs=2), -.12, .84, stone, target=shells)
        slab(shape.buffer(-.45), height, height+.06, "737979")
    slab(shape.buffer(.04), -.12, .84, stone)
    if custom:
        front = wall((1.14, -.09), (19.13, 11.67))
        for sign in (-1, 1):
            for i in range(7):
                front(sign*(2.5+i*1.18), .055, .42, .022, .025, .84, zinc)
        front(0, .04, 16, 21.6, .28, .15, zinc)
    floors = b["levels"] or round(height/3.65)
    for ring in [shape.exterior, *shape.interiors]:
        for a, end in zip(ring.coords, list(ring.coords)[1:]):
            length = np.linalg.norm(np.subtract(a, end))
            if length < 2.8:
                continue
            if custom and abs((a[0]-10.12)*.547-(a[1]-5.78)*.837) < .1 and abs(
                    (end[0]-10.12)*.547-(end[1]-5.78)*.837) < .1:
                continue
            box = wall(a, end)
            count = max(1, int(length/3))
            pitch = length/count
            for col in range(count):
                x = (col-(count-1)/2)*pitch
                for level in range(floors):
                    y = (level+.57)*(13 if custom else height)/floors
                    shade = rng.choice(["374d63", "546e80", "6c8492", "425664"])
                    box(x, .05, y, 2.08, .14, 1.98, ivory if paint != ivory else "b09c80")
                    box(x, .14, y, 1.88, .07, 1.78, shade)
                    box(x+.25, .19, y, .06, .05, 1.81, ivory)
                    if col % 3 == 1 and level > 0 and length > 9:
                        box(x, .66, y-1.22, 2.68, 1.38, .16, "c4bcb0")
                        box(x, 1.30, y-.72, 2.68, .06, .91, "738b93")
                        box(x, 1.30, y-.23, 2.72, .08, .075, zinc)
                        for side in (-1.30, 1.30):
                            box(x+side, .66, y-.72, .06, 1.29, .91, "81979e")
    flush("Block %s" % b["id"])
    return shape


def walking_edges(shore, bridge, paved, blocks, trees):
    """Emit planar collision segments without adding any render geometry."""
    decks = [bridge, *paved["pier"]]
    for route in DATA["routes"]:
        if route["bridge"] and route["kind"] in ("cycleway", "footway"):
            width = 1.5 if route["kind"] == "cycleway" else 1.15
            decks.append(LineString(route["path"]).buffer(width, cap_style="flat"))
    walls = [p.buffer(.2, join_style="mitre") for p in blocks]
    walls.extend(Polygon(n["path"]) for n in DATA["neighbours"])
    walls.extend(p.buffer(.21, quad_segs=2) for p in trees)
    # Merge landings before tracing edges so the shoreline cannot block a bridge.
    area = union_all([shore, *decks]).difference(union_all(walls)).simplify(.025)
    collision_resource(area, "sickla_walk")
    roads = union_all([p for k in ("tertiary", "residential", "unclassified") for p in paved[k]])
    collision_resource(roads.intersection(area).simplify(.025), "sickla_road")


def collision_resource(area, name):
    values = []
    for edge in area.boundary.geoms:
        points = list(edge.coords)
        for start, end in zip(points, points[1:]):
            if np.linalg.norm(np.subtract(start, end)) > .001:
                values.extend(f"{v:.3f}" for v in (*start, *end))
    output = HERE.parent/"environment"/f"{name}.tres"
    output.write_text('[gd_resource type="ConcavePolygonShape2D" format=3]\n\n'
                      '[resource]\nsegments = PackedVector2Array(' + ', '.join(values) + ')\n')


def landscape():
    land = Polygon(DATA["outline"])
    slab(land, -2, -.09, "82955c")
    banks = union_all([Polygon(p) for p in DATA["context"]])
    slab(banks, -2, -.09, "909d75")
    shore = banks.union(land)
    slab(shore.difference(shore.buffer(-1)), -1.6, -.04, stone)
    for i, neighbour in enumerate(DATA["neighbours"]):
        footprint = Polygon(neighbour["path"])
        h = neighbour["height"]
        slab(footprint, -.1, h, ("d3cabe", "b87657", "e5dfd1")[i % 3])
        slab(footprint, h, h + .24, "636974")
    flush("Opposite banks")
    flush("Shore")
    widths = dict(tertiary=3.55, residential=3.4, unclassified=3, rail=1.6,
                  steps=1, footway=1.15, cycleway=1.5, pier=1.45)
    paved = {}
    bridge = Polygon([(77,76),(102,92),(58,160),(31,143)])
    slab(bridge, -.85, -.082, "9a968d")
    lookout = next(Polygon(r["path"]).centroid for r in DATA["routes"] if r["id"] == 43024379)
    for route in DATA["routes"]:
        path = LineString(route["path"])
        k = route["kind"]
        if route["id"] == 484310249:
            # The mapped centreline ends at a tangent to the circular platform.
            # Continue the deck into the platform for a full-width landing.
            path = LineString([*path.coords, lookout.coords[0]])
        strip = path.buffer(widths[k], cap_style="flat")
        if k == "pier" and path.is_ring:
            strip = Polygon(path)
        paved.setdefault(k, []).append(strip)
        if route["bridge"]:
            slab(strip, -.86, -.08, stone)
            for s in np.arange(8, path.length, 16):
                add(cube, stone, (*path.interpolate(s).coords[0], -1), (1, 1, 1.9))
        if k == "rail":
            for sign in (-1, 1):
                slab(path.offset_curve(.72*sign).buffer(.065), .04, .1, "bfc2bd")
        elif k in ("tertiary", "residential"):
            for side in (-1, 1):
                slab(path.offset_curve(side*(widths[k]-.22)).buffer(.06), .006, .018, ivory)
    roads = union_all([p for k in ("tertiary", "residential", "unclassified") for p in paved[k]])
    slab(roads.buffer(2.1).intersection(land), -.085, -.05, "bcb4a7")
    for n, (k, parts) in enumerate(paved.items()):
        y = dict(footway=-.04, steps=-.03, cycleway=-.02, rail=.035, pier=.06).get(k, 0)
        colour = dict(footway="ccc3b2", steps="aaa497", cycleway="a66b59",
                      rail="85847c", pier="ad8259").get(k, "555862")
        slab(union_all(parts), -1 if k == "pier" else -.075, y+n*.0006, colour)
    flush("Streets and bridges")
    # Low parapets and regular uprights along the two bridge approaches.
    for route in DATA["routes"]:
        if not route["bridge"] or route["kind"] not in ("cycleway", "footway"):
            continue
        path = LineString(route["path"])
        for side in (-1, 1):
            if route["kind"] == "footway" and side != (-1 if path.bounds[0] < 40 else 1):
                continue
            edge = path.offset_curve(side*(widths[route["kind"]]-.09))
            for y in (.45, 1.04):
                slab(edge.buffer(.045), y, y+.075, zinc)
            for s in np.linspace(0, edge.length, int(edge.length/2.1)+2):
                add(cube, zinc, (*edge.interpolate(s).coords[0], .52), (.08, .08, 1.16))
    # Pale timber seams and a low perimeter rail on the round observation pier.
    for path in paved["pier"]:
        if path.area < 175 or not path.is_valid:
            continue
        x, z = path.centroid.coords[0]
        if path.length**2/path.area > 16:
            continue
        for dz in np.arange(-8, 8, .36):
            seam = LineString([(x-9, z+dz), (x+9, z+dz)]).buffer(.015)
            slab(seam.intersection(path), .066, .075, "825d41")
        ring = path.buffer(-.2).exterior
        approach = union_all([p for p in paved["pier"] if p is not path]).buffer(.3)
        slab(ring.buffer(.055).difference(approach), .98, 1.07, "705544")
        for s in np.arange(0, ring.length, 1.25):
            p = ring.interpolate(s)
            if not approach.contains(p):
                add(cube, "775542", (*p.coords[0], .55), (.095, .095, 1))
    flush("Waterside details")
    # Keep reeds away from pier decks and the open channel.
    walkways = union_all(paved["pier"]).buffer(.28)
    reed = trimesh.creation.cone(radius=.23, height=2.1, sections=5)
    wetlands = random.Random(671)
    for _ in range(1650):
        x, z = wetlands.uniform(-120, -91), wetlands.uniform(-99, -41)
        point = Point(x, z)
        if land.contains(point) or walkways.contains(point) or land.distance(point) > 18:
            continue
        colour = wetlands.choice(["999542", "a6a55c", "879242", "b3a767"])
        add(reed, colour, (x, z, -1.32), (1.5, 1.5, wetlands.uniform(.69, 1.22)))
    flush("Vassparken")
    blocks = [block(b) for b in DATA["buildings"]]
    chunks.extend(shells)
    flush("Block silhouettes")
    clear = land.buffer(-2).difference(union_all(blocks).buffer(3.5)).difference(
        union_all([p for parts in paved.values() for p in parts]).buffer(2.6))
    trees = []
    for _ in range(1200):
        p = Point(rng.uniform(-105, 212), rng.uniform(-184, 97))
        if not clear.contains(p) or any(t.distance(p) < 5 for t in trees):
            continue
        trees.append(p)
        h = rng.uniform(4.5, 8)
        add(cube, "765137", (p.x, p.y, h*.32-.1), (.31, .31, h*.65))
        add(crown, rng.choice(["42673b","75934a","577d47","91a654"]),
            (p.x, p.y, h*.73), (h*.28, h*.29, h*.4))
    flush("Park and courtyard trees")
    walking_edges(shore, bridge, paved, blocks, trees)
    print(len(blocks), "blocks,", len(trees), "trees")


if __name__ == "__main__":
    landscape()
    scene.export(HERE.parent/"environment/sickla_udde.glb", include_normals=False)
