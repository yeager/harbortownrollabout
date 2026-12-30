"""Write single-sided copies of the closed Rust and Green Tripo walking rigs."""
import argparse
import json
from pathlib import Path
import struct

import numpy as np


def check_skin(doc, binary):
    """Check the tightly packed Blender exports, welding only exact UV seam copies."""
    if len(doc["meshes"]) != 1 or len(doc["meshes"][0]["primitives"]) != 1:
        raise ValueError("Expected one skinned surface")
    primitive = doc["meshes"][0]["primitives"][0]
    if primitive.get("mode", 4) != 4 or primitive.get("targets"):
        raise ValueError("Expected triangles without morph targets")

    def read(index, kind):
        accessor = doc["accessors"][index]
        view = doc["bufferViews"][accessor["bufferView"]]
        if (accessor["type"] != kind or view.get("buffer", 0) != 0
                or "byteStride" in view or "sparse" in accessor):
            raise ValueError("Expected tightly packed attributes")
        width = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[kind]
        dtype = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}[accessor["componentType"]]
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        return np.frombuffer(binary, dtype, width * accessor["count"], start).reshape(-1, width)

    attributes = primitive["attributes"]
    positions = read(attributes["POSITION"], "VEC3")
    indices = read(primitive["indices"], "SCALAR").reshape(-1, 3)
    _, first, inverse = np.unique(positions, axis=0, return_index=True, return_inverse=True)
    inverse = inverse.ravel()
    if "JOINTS_1" in attributes or "WEIGHTS_1" in attributes:
        raise ValueError("Expected four bone influences")
    for name in ("JOINTS_0", "WEIGHTS_0"):
        values = read(attributes[name], "VEC4")
        if not np.array_equal(values, values[first[inverse]]):
            raise ValueError("Split skin weights could open a seam during animation")

    triangles = inverse[indices]
    edges = triangles[:, [0, 1, 1, 2, 2, 0]].reshape(-1, 2)
    directed = edges[:, 0] * len(first) + edges[:, 1]
    reverse = edges[:, 1] * len(first) + edges[:, 0]
    if (len(np.unique(directed)) != len(edges) or np.any(directed == reverse)
            or not np.array_equal(np.sort(directed), np.sort(reverse))):
        raise ValueError("Every edge must have exactly one oppositely wound neighbour")

    # Each connected shell needs outward winding, including detached details.
    parent = list(range(len(first)))

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for a, b in edges:
        parent[root(a)] = root(b)
    groups = [root(i) for i in triangles[:, 0]]
    a, b, c = positions[indices].astype(float).transpose(1, 0, 2)
    volume = np.einsum("ij,ij->i", a, np.cross(b, c))
    if np.any(np.bincount(groups, weights=volume)[np.unique(groups)] <= 0):
        raise ValueError("Shell has inward winding or no volume")


def prepare(data):
    magic, version, length, size, tag = struct.unpack_from("<4sIII4s", data)
    if (magic, version, length, tag) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError("Expected GLB 2")
    doc = json.loads(data[20:20+size])
    tail = data[20+size:]
    if struct.unpack_from("<I4s", tail) != (len(tail)-8, b"BIN\0"):
        raise ValueError("Expected one embedded binary chunk")
    check_skin(doc, tail[8:])
    material, = doc["materials"]
    if material.get("alphaMode", "OPAQUE") != "OPAQUE":
        raise ValueError("Expected an opaque resident")
    material.pop("doubleSided", None)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    return struct.pack("<4sIII4s", magic, version, 20+len(header)+len(tail), len(header), tag) + header + tail


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path, help="New directory for the four processed files")
    args = parser.parse_args()
    paths = [Path(level, coat + "-rest.glb") for level in ("Models", "Street") for coat in ("Rust", "Green")]
    copies = {path: prepare((args.source / path).read_bytes()) for path in paths}
    args.output.mkdir()
    for path, data in copies.items():
        dest = args.output / path
        dest.parent.mkdir(exist_ok=True)
        dest.write_bytes(data)
        print(dest)
