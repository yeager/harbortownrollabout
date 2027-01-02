"""Write smaller copies of fitted GLBs with dedicated, dense index buffer views."""
import argparse
from pathlib import Path
import struct

from dedupe_glb_meshes import read_glb, write_glb


def compact(source, output):
    doc, data = read_glb(source)
    if len(doc["buffers"]) != 1 or "uri" in doc["buffers"][0] or doc.get("extensionsUsed"):
        raise ValueError(f"{source} requires a plain embedded GLB")
    indices = {part["indices"] for mesh in doc["meshes"] for part in mesh["primitives"]
               if "indices" in part}
    groups = {}
    for i, accessor in enumerate(doc["accessors"]):
        if "sparse" in accessor:
            raise ValueError(f"{source} contains sparse data")
        groups.setdefault(accessor.get("bufferView"), []).append(i)
    images = {image.get("bufferView") for image in doc.get("images", [])}
    result = bytearray()
    changed = False
    for j, view in enumerate(doc["bufferViews"]):
        start = view.get("byteOffset", 0)
        chunk = data[start:start + view["byteLength"]]
        ids = groups.get(j, [])
        if ids and indices.issuperset(ids) and j not in images and "byteStride" not in view:
            entries = sorted((doc["accessors"][i] for i in ids), key=lambda a: a.get("byteOffset", 0))
            packed = bytearray()
            for item in entries:
                if item["type"] != "SCALAR":
                    raise ValueError(f"{source} has non-scalar indices")
                fmt = {5121: "B", 5123: "H", 5125: "I"}[item["componentType"]]
                values = struct.unpack_from(f"<{item['count']}{fmt}", chunk, item.get("byteOffset", 0))
                # All ones is reserved for primitive restart.
                if fmt == "I" and max(values) < 65535:
                    fmt = "H"
                    item["componentType"] = 5123
                    changed = True
                item["byteOffset"] = len(packed)
                packed.extend(struct.pack(f"<{len(values)}{fmt}", *values))
                packed.extend(bytes(-len(packed) % 4))
            chunk = packed
        view["byteOffset"] = len(result)
        view["byteLength"] = len(chunk)
        result.extend(chunk)
        result.extend(bytes(-len(result) % 4))
    if changed:
        doc["buffers"][0]["byteLength"] = len(result)
        write_glb(output / source.name, doc, result)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="New directory for changed models only")
    parser.add_argument("models", nargs="+", type=Path)
    args = parser.parse_args()
    args.output.mkdir()
    for model in args.models:
        compact(model, args.output)
