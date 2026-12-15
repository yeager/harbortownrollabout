"""Build only portrait assets into an explicit staging root with Blender.

blender -b --factory-startup --python tools/build_portrait_pair.py -- --output-root /tmp/portraits
The full character generator remains tools/build_character.py.
"""
import argparse
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_portrait import build_portrait

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output-root', type=Path, required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    destination = args.output_root.resolve()
    (destination/'characters').mkdir(parents=True, exist_ok=True)
    (destination/'source_blender').mkdir(parents=True, exist_ok=True)
    for alma in (False, True):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.scene.unit_settings.system = 'METRIC'
        bpy.context.scene.unit_settings.scale_length = 1.0
        build_portrait(destination, alma)
        bpy.context.preferences.filepaths.save_version = 0
        filename = ('Alma' if alma else 'Axel') + 'Portrait.blend'
        bpy.ops.wm.save_as_mainfile(filepath=str(destination/'source_blender'/filename))
