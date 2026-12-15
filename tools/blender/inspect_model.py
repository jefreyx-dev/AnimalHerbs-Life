"""Renderiza vistas de um GLB estático para inspeção (frente, costas, lado).

    blender --background --python tools/blender/inspect_model.py -- \
        --glb "C:\\...\\model.glb" --out "C:\\...\\build" --name hero
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Vector


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--glb", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--name", default="model")
    return p.parse_args(argv)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def bounds(objects):
    lo = Vector((1e9, 1e9, 1e9))
    hi = Vector((-1e9, -1e9, -1e9))
    for ob in objects:
        if ob.type != 'MESH':
            continue
        mw = ob.matrix_world
        for v in ob.data.vertices:
            w = mw @ v.co
            lo = Vector((min(lo[i], w[i]) for i in range(3)))
            hi = Vector((max(hi[i], w[i]) for i in range(3)))
    return lo, hi


def setup_world():
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_WORKBENCH'
    sc.render.resolution_x = 640
    sc.render.resolution_y = 760
    sc.render.film_transparent = False
    sc.display.shading.light = 'STUDIO'
    sc.display.shading.color_type = 'TEXTURE'
    sc.display.shading.show_shadows = True
    sc.display.shading.show_cavity = True
    if sc.world is None:
        sc.world = bpy.data.worlds.new("World")
    sc.world.color = (0.10, 0.10, 0.11)

    cam_data = bpy.data.cameras.new("Cam")
    cam_data.lens = 60
    cam = bpy.data.objects.new("Cam", cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam
    return cam


def main():
    args = parse_args()
    os.makedirs(args.out, exist_ok=True)
    reset()
    bpy.ops.import_scene.gltf(filepath=args.glb)
    meshes = [ob for ob in bpy.context.scene.objects if ob.type == 'MESH']
    lo, hi = bounds(meshes)
    print("BOUNDS", lo, hi, "size", hi - lo)
    total = sum(len(ob.data.vertices) for ob in meshes)
    print("MESHES", [(ob.name, len(ob.data.vertices)) for ob in meshes], "TOTAL", total)

    # Escala/eixo: glTF Y-up importa com -Z frente; o corpo pode vir deitado.
    cam = setup_world()
    center = (lo + hi) * 0.5
    height = max(hi.z - lo.z, 0.1)
    dist = height * 2.1
    shots = {
        "front": Vector((center.x, center.y - dist, center.z)),
        "back": Vector((center.x, center.y + dist, center.z)),
        "side": Vector((center.x + dist, center.y, center.z)),
        "three": Vector((center.x + dist * 0.7, center.y - dist * 0.7, center.z + height * 0.25)),
    }
    for name, pos in shots.items():
        cam.location = pos
        d = center - cam.location
        cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
        bpy.context.scene.render.filepath = os.path.join(args.out, "%s_%s.png" % (args.name, name))
        bpy.ops.render.render(write_still=True)
        print("RENDER", bpy.context.scene.render.filepath)
    print("OK")


if __name__ == "__main__":
    main()
