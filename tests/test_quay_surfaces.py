"""Small closed and damaged skins for the offline quay surface preparation."""
import json
import struct
import unittest

from tools.prepare_quay_surfaces import prepare


def tetrahedron(*, indices=None, split=False, alpha="OPAQUE"):
    # The final vertex is a UV seam copy of the origin.
    positions = [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]
    joints = [0, 1, 2, 3] * 5
    weights = [1., 0., 0., 0.] * 5
    if split:
        weights[-4:] = [0., 1., 0., 0.]
    binary = bytearray()
    views = []
    accessors = []
    for values, width, fmt, component in [
        (positions, 3, "f", 5126), (joints, 4, "B", 5121), (weights, 4, "f", 5126),
        (indices if indices is not None else [4, 2, 1, 0, 1, 3, 0, 3, 2, 1, 2, 3], 1, "H", 5123),
    ]:
        encoded = struct.pack(f"<{len(values)}{fmt}", *values)
        accessors.append(dict(bufferView=len(views), componentType=component, count=len(values)//width,
                              type="SCALAR" if width == 1 else f"VEC{width}"))
        views.append(dict(byteOffset=len(binary), byteLength=len(encoded), buffer=0))
        binary.extend(encoded)
    binary.extend(b"\0" * (-len(binary) % 4))
    primitive = dict(attributes=dict(POSITION=0, JOINTS_0=1, WEIGHTS_0=2), indices=3, material=0)
    doc = dict(asset=dict(version="2.0"), buffers=[dict(byteLength=len(binary))],
               accessors=accessors, bufferViews=views, meshes=[dict(primitives=[primitive])],
               materials=[dict(doubleSided=True, alphaMode=alpha)])
    header = json.dumps(doc).encode()
    header += b" " * (-len(header) % 4)
    return (struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(binary), len(header), b"JSON")
            + header + struct.pack("<I4s", len(binary), b"BIN\0") + binary)


class QuaySurfaces(unittest.TestCase):
    def test_only_material_flag_changes(self):
        def unpack(data):
            end = 20 + struct.unpack_from("<I", data, 12)[0]
            self.assertEqual(len(data), struct.unpack_from("<I", data, 8)[0])
            return json.loads(data[20:end]), data[end:]

        source = tetrahedron()
        doc, tail = unpack(source)
        del doc["materials"][0]["doubleSided"]
        self.assertEqual(unpack(prepare(source)), (doc, tail))

    def test_reject_unsafe_surfaces(self):
        for options in [
            dict(split=True), dict(alpha="BLEND"),
            dict(indices=[0, 2, 1, 0, 1, 3, 0, 3, 2]),
            dict(indices=[0, 1, 2, 0, 1, 3, 0, 3, 2, 1, 2, 3]),
            dict(indices=[0, 1, 2, 0, 3, 1, 0, 2, 3, 1, 3, 2]),
        ]:
            with self.subTest(options=options), self.assertRaises(ValueError):
                prepare(tetrahedron(**options))
