"""Testa o osso do rabo: gira Tail 20 graus e renderiza para ver o que segue.

    blender --background --python tools/blender/test_tail.py -- --blend ...
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_archer import render, setup_render, world_bounds


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--blend", required=True)
    p.add_argument("--out", required=True)
    return p.parse_args(argv)


def main():
    args = parse_args()
    bpy.ops.wm.open_mainfile(filepath=args.blend)
    arm = next(ob for ob in bpy.context.scene.objects if ob.type == 'ARMATURE')
    body = next(ob for ob in bpy.context.scene.objects if ob.type == 'MESH')
    lo, hi = world_bounds([body])
    center = (lo + hi) * 0.5

    def shot(name, rotation):
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.mode_set(mode='POSE')
        pb = arm.pose.bones.get("mixamorig:Tail")
        pb.rotation_mode = 'XYZ'
        pb.rotation_euler = rotation
        bpy.ops.object.mode_set(mode='OBJECT')
        bpy.context.view_layer.update()
        setup_render(Vector((1.6, -2.2, center.z + 0.2)),
                     Vector((0.0, 0.0, center.z)), 1.0)
        render(os.path.join(args.out, name))

    shot("tail_rest.png", (0.0, 0.0, 0.0))
    shot("tail_side.png", (0.0, 0.0, math.radians(25.0)))
    shot("tail_up.png", (math.radians(20.0), 0.0, 0.0))
    print("OK")


if __name__ == "__main__":
    main()
