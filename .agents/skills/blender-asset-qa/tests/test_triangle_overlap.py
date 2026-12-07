"""Run with Python; isolate the geometry predicate without importing Blender."""
import ast
from pathlib import Path
import unittest

script = Path(__file__).resolve().parents[1] / 'scripts/qa_check.py'
tree = ast.parse(script.read_text())
function = next(node for node in tree.body if isinstance(node, ast.FunctionDef)
                and node.name == '_positive_triangle_overlap')
namespace = {}
exec(compile(ast.Module(body=[function], type_ignores=[]), str(script), 'exec'), namespace)
overlap = namespace['_positive_triangle_overlap']


class TriangleOverlapTests(unittest.TestCase):
    def test_exported_shared_edge_is_not_overlap(self):
        self.assertFalse(overlap([(0,0,0),(1,0,0),(0,1,0)],
                                 [(1,0,0),(1,1,0),(0,1,0)], (0,0,1)))

    def test_shared_corner_is_not_overlap(self):
        self.assertFalse(overlap([(0,0,0),(1,0,0),(0,1,0)],
                                 [(1,0,0),(2,0,0),(1,1,0)], (0,0,1)))

    def test_small_separation_does_not_become_overlap(self):
        self.assertFalse(overlap([(0,0,0),(.00001,0,0),(0,.00001,0)],
                                 [(.000010001,0,0),(.00002,0,0),(.000010001,.00001,0)], (0,0,1)))

    def test_coincident_faces_are_overlap(self):
        triangle = [(0,0,0),(1,0,0),(0,1,0)]
        self.assertTrue(overlap(triangle, triangle, (0,0,1)))

    def test_partial_overlap_at_multiple_scales(self):
        for scale in (1e-5, .001, 1, 100):
            a = [(0,0,0),(scale,0,0),(0,scale,0)]
            b = [(scale*.1,scale*.1,.0005),(scale*.6,scale*.1,.0005),
                 (scale*.1,scale*.6,.0005)]
            self.assertTrue(overlap(a,b,(0,0,1)))
            self.assertTrue(overlap(a,list(reversed(b)),(0,0,-1)))

    def test_translation_and_vertical_plane(self):
        a = [(1200,2400,500),(1200,2401,500),(1200,2400,501)]
        b = [(1200,2400.1,500.1),(1200,2400.6,500.1),(1200,2400.1,500.6)]
        self.assertTrue(overlap(a,b,(1,0,0)))

    def test_all_reported_vehicle_pairs_have_no_area(self):
        import json
        fixture = Path(__file__).with_name('export_seam_pairs.json')
        for pair in json.loads(fixture.read_text()):
            first, second = pair['triangles']
            u = [second[1][i]-second[0][i] for i in range(3)]
            v = [second[2][i]-second[0][i] for i in range(3)]
            normal = (u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0])
            self.assertFalse(overlap(first,second,normal))


if __name__ == '__main__':
    unittest.main()
