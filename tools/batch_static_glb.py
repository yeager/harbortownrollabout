"""Join opaque, static, untextured GLB parts within their existing parent nodes."""

import copy
import json
from pathlib import Path
import struct

import numpy as np


def batch_static_glb(path, keep_prefixes=()):
    path = Path(path)
    data = path.read_bytes()
    if struct.unpack_from("<III", data) != (0x46546C67, 2, len(data)):
        raise ValueError("Expected a GLB 2.0 file")
    json_size = struct.unpack_from("<I", data, 12)[0]
    source = json.loads(data[20:20+json_size])
    binary = data[28+json_size:]
    if source.get("animations") or source.get("skins") or source.get("images"):
        raise ValueError("Only static, untextured assets can use this batching pass")
    if len(source["buffers"]) != 1 or "uri" in source["buffers"][0]:
        raise ValueError("Expected one embedded buffer")

    def read_accessor(index):
        accessor = source["accessors"][index]
        if "sparse" in accessor or accessor.get("normalized"):
            raise ValueError("Sparse or normalized accessors are not supported")
        view = source["bufferViews"][accessor["bufferView"]]
        dtype = {5126: "<f4", 5125: "<u4", 5123: "<u2", 5121: "u1"}[accessor["componentType"]]
        width = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[accessor["type"]]
        item_size = np.dtype(dtype).itemsize
        return np.ndarray((accessor["count"], width), dtype=dtype, buffer=binary,
                          offset=view.get("byteOffset", 0)+accessor.get("byteOffset", 0),
                          strides=(view.get("byteStride", width*item_size), item_size)).copy()

    def local_matrix(node):
        if "matrix" in node:
            return np.array(node["matrix"]).reshape(4, 4).T
        x, y, z, w = node.get("rotation", [0, 0, 0, 1])
        matrix = np.eye(4)
        matrix[:3, :3] = np.array([
            [1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)],
            [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)],
            [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)],
        ]) @ np.diag(node.get("scale", [1, 1, 1]))
        matrix[:3, 3] = node.get("translation", [0, 0, 0])
        return matrix

    nodes = copy.deepcopy(source["nodes"])
    parents = {child: parent for parent, node in enumerate(nodes) for child in node.get("children", [])}
    primitives = {}
    groups = {}
    for index, node in enumerate(nodes):
        if "mesh" not in node:
            continue
        parts = []
        for primitive in source["meshes"][node["mesh"]]["primitives"]:
            if primitive.get("mode", 4) != 4 or primitive.get("targets"):
                raise ValueError("Only ordinary triangle meshes are supported")
            if set(primitive["attributes"]) != {"POSITION", "NORMAL", "TEXCOORD_0"}:
                raise ValueError("Expected position, normal and one UV layer")
            parts.append({"arrays": {key: read_accessor(value) for key, value in primitive["attributes"].items()},
                          "indices": read_accessor(primitive["indices"]).reshape(-1),
                          "material": primitive["material"]})
        primitives[index] = parts
        if (len(parts) != 1 or node.get("children") or index not in parents
                or node.get("name", "").startswith(keep_prefixes)):
            continue
        material = parts[0]["material"]
        if source["materials"][material].get("alphaMode", "OPAQUE") != "OPAQUE":
            continue
        if np.linalg.det(local_matrix(node)[:3, :3]) <= 0:
            continue
        groups.setdefault((parents[index], material), []).append(index)

    for (parent, material), members in groups.items():
        if len(members) < 2:
            continue
        attributes = {key: [] for key in ("POSITION", "NORMAL", "TEXCOORD_0")}
        indices = []
        offset = 0
        for index in members:
            part = primitives.pop(index)[0]
            matrix = local_matrix(nodes[index])
            arrays = part["arrays"]
            positions = arrays["POSITION"] @ matrix[:3, :3].T + matrix[:3, 3]
            normals = arrays["NORMAL"] @ np.linalg.inv(matrix[:3, :3])
            normals /= np.linalg.norm(normals, axis=1)[:, None]
            attributes["POSITION"].append(positions.astype("<f4"))
            attributes["NORMAL"].append(normals.astype("<f4"))
            attributes["TEXCOORD_0"].append(arrays["TEXCOORD_0"])
            indices.append(part["indices"].astype("<u4")+offset)
            offset += len(positions)
        name = "Static_"+"".join(c if c.isalnum() else "_" for c in source["materials"][material]["name"])
        index = len(nodes)
        nodes.append({"name": name})
        primitives[index] = [{"arrays": {key: np.concatenate(value) for key, value in attributes.items()},
                              "indices": np.concatenate(indices), "material": material}]
        removed = set(members)
        nodes[parent]["children"] = [child for child in nodes[parent]["children"] if child not in removed]+[index]

    # Keep only reachable nodes, including the original wheel pivots and glass parts.
    reachable = []
    def visit(index):
        if index in reachable:
            return
        reachable.append(index)
        for child in nodes[index].get("children", []):
            visit(child)
    for scene in source["scenes"]:
        for index in scene["nodes"]:
            if index not in reachable:
                visit(index)
    remap = {old: new for new, old in enumerate(reachable)}
    result = copy.deepcopy(source)
    result["nodes"], result["meshes"] = [], []
    result["accessors"], result["bufferViews"] = [], []
    packed = bytearray()

    def write_accessor(array, kind, component, target):
        while len(packed) % 4:
            packed.append(0)
        array = np.ascontiguousarray(array)
        offset = len(packed)
        packed.extend(array.tobytes())
        view = len(result["bufferViews"])
        result["bufferViews"].append({"buffer": 0, "byteOffset": offset,
                                      "byteLength": array.nbytes, "target": target})
        accessor = {"bufferView": view, "componentType": component, "count": len(array), "type": kind}
        if target == 34962 and kind == "VEC3":
            accessor.update({"min": array.min(axis=0).tolist(), "max": array.max(axis=0).tolist()})
        index = len(result["accessors"])
        result["accessors"].append(accessor)
        return index

    for old in reachable:
        node = copy.deepcopy(nodes[old])
        node.pop("mesh", None)
        if "children" in node:
            node["children"] = [remap[child] for child in node["children"]]
        if old in primitives:
            mesh = {"name": node.get("name", "Mesh"), "primitives": []}
            for part in primitives[old]:
                attrs = {key: write_accessor(array.astype("<f4"), "VEC2" if key == "TEXCOORD_0" else "VEC3", 5126, 34962)
                         for key, array in part["arrays"].items()}
                small = int(part["indices"].max()) < 65536
                index = write_accessor(part["indices"].astype("<u2" if small else "<u4"), "SCALAR", 5123 if small else 5125, 34963)
                mesh["primitives"].append({"attributes": attrs, "indices": index, "material": part["material"]})
            node["mesh"] = len(result["meshes"])
            result["meshes"].append(mesh)
        result["nodes"].append(node)
    for scene in result["scenes"]:
        scene["nodes"] = [remap[index] for index in scene["nodes"]]
    result["buffers"] = [{"byteLength": len(packed)}]
    text = json.dumps(result, separators=(",", ":")).encode()
    text += b" "*((-len(text)) % 4)
    packed.extend(b"\0"*((-len(packed)) % 4))
    output = struct.pack("<III", 0x46546C67, 2, 28+len(text)+len(packed))
    output += struct.pack("<I4s", len(text), b"JSON")+text
    output += struct.pack("<I4s", len(packed), b"BIN\0")+packed
    temporary = path.with_suffix(path.suffix+".tmp")
    temporary.write_bytes(output)
    temporary.replace(path)
    return {"before_meshes": len(source["meshes"]), "after_meshes": len(result["meshes"]), "bytes": len(output)}


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("glb", type=Path)
    print(json.dumps(batch_static_glb(parser.parse_args().glb)))
