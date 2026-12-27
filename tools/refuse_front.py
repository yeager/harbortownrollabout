"""Replace only the refuse intake and green enamel in an assembled truck GLB."""
import json
import struct


def unpack(data):
    size = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20:20+size])
    if doc.get("animations") or doc.get("skins") or len(doc["buffers"]) != 1:
        raise ValueError("Expected the static refuse truck with one embedded buffer")
    return doc, data[28+size:]


def apply_front(original, generated):
    doc, old_bytes = unpack(original)
    donor, new_bytes = unpack(generated)
    if not {"Refuse instrument mount", "Door pull lock"}.issubset(n["name"] for n in doc["nodes"]):
        raise ValueError("The assembled truck must include the instrument mount and door locks")
    materials = {m["name"]: i for i, m in enumerate(doc["materials"])}
    enamel = "Leaf green enamel"
    doc["materials"][materials[enamel]] = next(m for m in donor["materials"] if m["name"] == enamel)

    def intake(node):
        return node["name"].startswith(("Grille ", "Radiator louvre"))

    # Remove obsolete intake nodes and remap the remaining parent links.
    kept = {i: n for i, n in enumerate(doc["nodes"]) if not intake(n)}
    index = {old: new for new, old in enumerate(kept)}
    doc["nodes"] = list(kept.values())
    for scene in doc["scenes"]:
        scene["nodes"] = [index[i] for i in scene["nodes"]]
    for node in doc["nodes"]:
        if "children" in node:
            node["children"] = [index[i] for i in node["children"] if i in kept]
    root = next(n for n in doc["nodes"] if n["name"] == "Harbor sanitation")
    incoming = [n for n in donor["nodes"] if intake(n)]
    if not incoming:
        raise ValueError("Missing new intake geometry")
    for node in incoming:
        root["children"].append(len(doc["nodes"]))
        doc["nodes"].append(node)

    # Repack only referenced geometry. Preserve shared meshes and the hopper texture.
    binary = bytearray()
    output = {"meshes": [], "accessors": [], "bufferViews": []}
    remap = {}

    def copy_item(kind, number, fresh):
        key = (kind, number, fresh)
        if key in remap:
            return remap[key]
        source = donor if fresh else doc
        item = source[kind][number]
        if kind == "meshes":
            for prim in item["primitives"]:
                prim["indices"] = copy_item("accessors", prim["indices"], fresh)
                prim["attributes"] = {k: copy_item("accessors", v, fresh)
                                      for k, v in prim["attributes"].items()}
                if fresh:
                    prim["material"] = materials[donor["materials"][prim["material"]]["name"]]
        elif kind == "accessors":
            item["bufferView"] = copy_item("bufferViews", item["bufferView"], fresh)
        else:
            start = item.get("byteOffset", 0)
            item["byteOffset"] = len(binary)
            binary.extend((new_bytes if fresh else old_bytes)[start:start+item["byteLength"]])
            binary.extend(bytes(-len(binary) % 4))
        remap[key] = len(output[kind])
        output[kind].append(item)
        return remap[key]

    for node in doc["nodes"]:
        if "mesh" in node:
            node["mesh"] = copy_item("meshes", node["mesh"], intake(node))
    for image in doc["images"]:
        image["bufferView"] = copy_item("bufferViews", image["bufferView"], False)
    doc.update(output)
    doc["buffers"][0]["byteLength"] = len(binary)
    header = json.dumps(doc, separators=(",", ":")).encode()
    header += b" " * (-len(header) % 4)
    return (struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(binary), len(header), b"JSON")
            + header + struct.pack("<I4s", len(binary), b"BIN\0") + binary)
