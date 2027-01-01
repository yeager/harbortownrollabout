#!/usr/bin/env python3
"""Share byte-identical meshes inside a GLB.

Nodes that reference a mesh whose primitives, materials, weights and extras equal
an earlier mesh are pointed at that earlier mesh. Unreferenced meshes, accessors
and buffer views are then dropped and the binary chunk is repacked. Node names,
transforms, hierarchy, materials and all kept vertex data are unchanged.
"""
import hashlib
import json
import struct
import sys

COMPONENT_SIZE = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4}
TYPE_COUNT = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT2": 4, "MAT3": 9, "MAT4": 16}


def read_glb(path):
    data = open(path, "rb").read()
    magic, version, _length = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67 and version == 2, "not a GLB 2.0 file"
    json_length, json_type = struct.unpack_from("<II", data, 12)
    assert json_type == 0x4E4F534A
    document = json.loads(data[20:20 + json_length])
    offset = 20 + json_length
    binary = b""
    if offset < len(data):
        bin_length, bin_type = struct.unpack_from("<II", data, offset)
        assert bin_type == 0x004E4942
        binary = data[offset + 8:offset + 8 + bin_length]
    return document, binary


def write_glb(path, document, binary):
    text = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode()
    text += b" " * (-len(text) % 4)
    binary += b"\0" * (-len(binary) % 4)
    with open(path, "wb") as out:
        out.write(struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(binary)))
        out.write(struct.pack("<II", len(text), 0x4E4F534A) + text)
        out.write(struct.pack("<II", len(binary), 0x004E4942) + binary)


def accessor_digest(document, binary, index, cache):
    if index not in cache:
        accessor = document["accessors"][index]
        assert "sparse" not in accessor, "sparse accessors are not supported"
        view = document["bufferViews"][accessor["bufferView"]]
        size = COMPONENT_SIZE[accessor["componentType"]] * TYPE_COUNT[accessor["type"]]
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        stride = view.get("byteStride", 0) or size
        if stride == size:
            raw = binary[start:start + size * accessor["count"]]
        else:
            raw = b"".join(binary[start + i * stride:start + i * stride + size] for i in range(accessor["count"]))
        header = json.dumps([accessor["componentType"], accessor["type"], accessor["count"],
                             accessor.get("normalized", False)])
        cache[index] = hashlib.sha256(header.encode() + raw).hexdigest()
    return cache[index]


def mesh_signature(document, binary, mesh, cache):
    primitives = []
    for primitive in mesh["primitives"]:
        digest = lambda i: accessor_digest(document, binary, i, cache)
        primitives.append([
            sorted((name, digest(i)) for name, i in primitive["attributes"].items()),
            digest(primitive["indices"]) if "indices" in primitive else None,
            primitive.get("material"), primitive.get("mode", 4),
            [sorted((name, digest(i)) for name, i in target.items()) for target in primitive.get("targets", [])],
            primitive.get("extras"), primitive.get("extensions"),
        ])
    return json.dumps([primitives, mesh.get("weights"), mesh.get("extras"), mesh.get("extensions")], sort_keys=True)


def dedupe(document, binary):
    assert len(document.get("buffers", [])) <= 1, "expected one embedded buffer"
    meshes = document.get("meshes", [])
    skinned = {node["mesh"] for node in document.get("nodes", []) if "mesh" in node and "skin" in node}
    cache, first, remap = {}, {}, {}
    for index, mesh in enumerate(meshes):
        if index in skinned:
            continue
        signature = mesh_signature(document, binary, mesh, cache)
        remap[index] = first.setdefault(signature, index)
    shared = sum(1 for old, new in remap.items() if old != new)
    for node in document.get("nodes", []):
        if "mesh" in node and "skin" not in node:
            node["mesh"] = remap.get(node["mesh"], node["mesh"])

    # Drop meshes no node uses any more.
    used = sorted({node["mesh"] for node in document.get("nodes", []) if "mesh" in node})
    mesh_index = {old: new for new, old in enumerate(used)}
    document["meshes"] = [meshes[old] for old in used]
    for node in document.get("nodes", []):
        if "mesh" in node:
            node["mesh"] = mesh_index[node["mesh"]]

    # Drop accessors nothing references.
    keep = set()
    for mesh in document["meshes"]:
        for primitive in mesh["primitives"]:
            keep.update(primitive["attributes"].values())
            if "indices" in primitive:
                keep.add(primitive["indices"])
            for target in primitive.get("targets", []):
                keep.update(target.values())
    for skin in document.get("skins", []):
        if "inverseBindMatrices" in skin:
            keep.add(skin["inverseBindMatrices"])
    for animation in document.get("animations", []):
        for sampler in animation["samplers"]:
            keep.update((sampler["input"], sampler["output"]))
    order = sorted(keep)
    accessor_index = {old: new for new, old in enumerate(order)}
    accessors = document.get("accessors", [])
    document["accessors"] = [accessors[old] for old in order]
    for mesh in document["meshes"]:
        for primitive in mesh["primitives"]:
            primitive["attributes"] = {name: accessor_index[i] for name, i in primitive["attributes"].items()}
            if "indices" in primitive:
                primitive["indices"] = accessor_index[primitive["indices"]]
            for target in primitive.get("targets", []):
                for name in target:
                    target[name] = accessor_index[target[name]]
    for skin in document.get("skins", []):
        if "inverseBindMatrices" in skin:
            skin["inverseBindMatrices"] = accessor_index[skin["inverseBindMatrices"]]
    for animation in document.get("animations", []):
        for sampler in animation["samplers"]:
            sampler["input"] = accessor_index[sampler["input"]]
            sampler["output"] = accessor_index[sampler["output"]]

    # Drop unused buffer views and repack the binary chunk.
    views = document.get("bufferViews", [])
    keep_views = {a["bufferView"] for a in document["accessors"] if "bufferView" in a}
    keep_views.update(image["bufferView"] for image in document.get("images", []) if "bufferView" in image)
    order = sorted(keep_views)
    view_index = {old: new for new, old in enumerate(order)}
    packed = bytearray()
    new_views = []
    for old in order:
        view = dict(views[old])
        start = view.get("byteOffset", 0)
        packed += b"\0" * (-len(packed) % 4)
        view["byteOffset"] = len(packed)
        packed += binary[start:start + view["byteLength"]]
        new_views.append(view)
    document["bufferViews"] = new_views
    for accessor in document["accessors"]:
        if "bufferView" in accessor:
            accessor["bufferView"] = view_index[accessor["bufferView"]]
    for image in document.get("images", []):
        if "bufferView" in image:
            image["bufferView"] = view_index[image["bufferView"]]
    if document.get("buffers"):
        document["buffers"][0]["byteLength"] = len(packed) + (-len(packed) % 4)
    return bytes(packed), shared


def main():
    for path in sys.argv[1:]:
        document, binary = read_glb(path)
        before = len(document.get("meshes", []))
        binary, shared = dedupe(document, binary)
        if shared:
            write_glb(path, document, binary)
        print(f"{path}: {before} meshes, {shared} shared, {len(document['meshes'])} kept")


if __name__ == "__main__":
    main()
