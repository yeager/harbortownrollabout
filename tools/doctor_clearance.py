"""Run blender -b --factory-startup --python-exit-code 1 -P tools/doctor_clearance.py -- /path/to/doctor.bin after doctor_seating.gd -- --clearance."""
from collections import defaultdict
from functools import cache
from pathlib import Path
import struct
import sys

from mathutils.bvhtree import BVHTree
import numpy as np


def read_poses(path):
    with path.open('rb') as stream:
        def integer():
            return struct.unpack('<I', stream.read(4))[0]

        def string():
            return stream.read(integer()).decode()

        while stream.tell() < path.stat().st_size:
            tag = string()
            if tag == 'geometry':
                count = integer()
                vertices = np.frombuffer(stream.read(count * 12), dtype='<f4').reshape(count, 3)
                meshes.append(vertices)
            elif tag in ('driver', 'car'):
                name = string()
                pose[tag][name] = integer()
            else:
                pose = {'driver': {}, 'car': {}}
                poses.append((tag, pose))


@cache
def tree(index):
    vertices = meshes[index]
    return BVHTree.FromPolygons(vertices.tolist(), np.arange(len(vertices)).reshape(-1, 3).tolist(),
                                all_triangles=True)


@cache
def hits(a, b):
    low, high = bounds[a]
    other_low, other_high = bounds[b]
    if (high < other_low).any() or (low > other_high).any():
        return False
    return bool(tree(a).overlap(tree(b)))


def check_fire_passengers(car):
    # Cull by bounds first. Test against the other passengers as well as the cab.
    names = list(car)
    low, high = np.array([bounds[i] for i in car.values()]).transpose(1, 0, 2)
    seats = set()
    for number in range(1, 4):
        prefix = f'FreeDrivePassengers/Passenger{number}/'
        parts = {k: i for k, i in car.items() if k.startswith(prefix)}
        assert prefix + 'Face' in parts
        boots = [bounds[i] for name, i in parts.items() if name.endswith('boot')]
        assert len(boots) == 2 and all(abs(lo[1] - 1.577) < .001 for lo, _ in boots)
        for part, i in parts.items():
            lo, hi = bounds[i]
            candidates = np.flatnonzero(((lo <= high) & (hi >= low)).all(axis=1))
            for index in candidates:
                name = names[index]
                if name.startswith(prefix) or not hits(i, car[name]):
                    continue
                assert part.endswith('/TrouserSeat') and '/Crew seat cushion' in name, (part, name)
                assert name not in seats
                seats.add(name)
    assert len(seats) == 3


meshes, poses = [], []
source = Path(sys.argv[sys.argv.index('--') + 1])
read_poses(source)
ambulance = source.name == 'ambulance.bin'
patrol = source.name == 'patrol.bin'
rim = '/Patrol steering rim' if patrol else '/DoctorSteeringPivot/Static_Anthracite_seat_textile'
fire = source.name == 'fire.bin'
if fire:
    rim = '/Crew cab steering rim'
if ambulance:
    rim = "/Ambulance steering rim"
bounds = [(v.min(axis=0), v.max(axis=0)) for v in meshes]
expected = {f"{name} {turn}" for name in ("Axel", "Alma")
            for turn in (1.0, .75, .5, .25, -1.0, -.75, -.5, -.25, 0.0)}
assert len(poses) == 27 and {label for label, _ in poses} == expected
contacts = defaultdict(set)
unexpected = []
for label, pose in poses:
    assert 'Face' in pose['driver'] and len(pose['car']) > 50
    assert sum(name.endswith('boot') for name in pose['driver']) == 2
    if fire:
        car = pose['car']
        check_fire_passengers(car)
        ring = next(i for k, i in car.items() if k.endswith(rim))
        bar = next(i for k, i in car.items() if k.endswith('/Crew steering crossbar'))
        dash = next(i for k, i in car.items() if k.endswith('/Crew dashboard top'))
        column = car['Pumper steering column']
        assert hits(column, bar) and hits(column, dash) and hits(bar, ring)
        assert not any(hits(ring, i) for i in car.values() if i not in (ring, bar))
    hands = set()
    seated = False
    for part, a in pose['driver'].items():
        for trim, b in pose['car'].items():
            if hits(a, b):
                contacts[part, trim].add(label)
                if part.endswith('/Hand') and rim in trim:
                    hands.add(part)
                elif fire and '/Crew seat cushion' in trim and (
                        part == 'TrouserSeat' or part.startswith(label.split()[0] + ' fire engine legs/@MeshInstance3D')
                        or part.endswith('/Bent trouser leg')):
                    # Limit seat compression to 15 mm. Shins must clear the cushion.
                    low, high = bounds[b]
                    v = meshes[a]
                    inside = v[((v >= low) & (v <= high)).all(axis=1)]
                    assert not len(inside) or inside[:, 1].min() >= high[1] - .015
                    seated |= part == 'TrouserSeat'
                elif ambulance and '/Ambulance seat cushion' in trim and part == 'TrouserSeat':
                    seated = True
                elif patrol and trim.endswith('/Cabin slate upholstery') and part in (
                        'TrouserSeat', 'Jacket', 'Jacket/Jacket shoulder reinforcement/HemBinding'):
                    # The seat and backrest share a material with other cabin surfaces.
                    triangles = [i for i, _ in tree(a).overlap(tree(b))]
                    vertices = meshes[a].reshape(-1, 3, 3)[triangles].reshape(-1, 3)
                    assert (vertices.min(axis=0) > [-.65, .79, -.35]).all()
                    assert (vertices.max(axis=0) < [-.21, 1.15, -.06]).all()
                    seated |= part == 'TrouserSeat'
                elif not (patrol or ambulance or fire) and '/Front sculpted cushion' in trim and (
                        part == 'TrouserSeat' or part.startswith(label.split()[0] + ' doctor legs/@MeshInstance3D')
                        or part.endswith('/Bent trouser leg')):
                    seated |= part == 'TrouserSeat'
                else:
                    unexpected.append((label, part, trim))
    assert len(hands) == 2 and seated, (label, hands, seated)
for (part, trim), labels in sorted(contacts.items()):
    print(len(labels), part, trim)
print(len(poses), 'poses', len(meshes), 'meshes', len(contacts), 'contact pairs')
assert not unexpected, unexpected[:10]
