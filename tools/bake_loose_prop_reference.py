"""Bake vertical reference trajectories for loose props with Physika 0.6.0."""
import argparse
import csv
from pathlib import Path

import physika as pk


def bake(directory, distance):
    # Isolate gravity and rebound from steering, friction and decorative tilt.
    duration = .42 + .12 * distance
    transfer = .49
    speed = 9.81 * duration / (2 * (1 + transfer))
    scene = pk.Scene(fps=60, gravity=(0, 0, -9.81))
    ground = pk.Material(friction=0, restitution=1)
    body = pk.Material(friction=0, restitution=transfer, linear_damping=0, angular_damping=0)
    scene.box("Pavement", size=(10, 4, .1), position=(0, 0, -.05), static=True, material=ground)
    scene.box("Bin", size=(.68, .64, 1), position=(0, 0, .5),
              velocity=(distance / duration, 0, speed), material=body, mass=12)
    take = scene.bake(directory / "take", frames=61, threads=1)
    take.export(directory / "reference.glb")
    with (directory / "heights.csv").open("w", newline="") as output:
        writer = csv.writer(output)
        writer.writerow(["frame", "lift_m"])
        for frame in range(61):
            # The only dynamic body is above the floor at every tick.
            z = max(position[2] for position, rotation in take.poses(frame).values())
            writer.writerow([frame, float(z) - .5])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    for metres in (.5, 1.7, 2.5, 3.2):
        folder = args.output.resolve() / str(metres)
        folder.mkdir(parents=True)
        bake(folder, metres)
