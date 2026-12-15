"""Rigga um corpo estático no esqueleto Mixamo e prepara o bind para o bake.

Generaliza `build_archer.py` para os outros heróis do jogo. O corpo vem de um
GLB sem rig (gerado por IA, 4k PBR); o esqueleto e a animação de referência vêm
do FBX Mixamo do pacote do arqueiro.

Uso (Blender em background):

    blender --background --python tools/blender/build_character.py -- \
        --src "C:\\...\\personagens\\2" \
        --model "7193f859....glb" \
        --name axe --out "C:\\...\\personagens\\2\\build" \
        [--arm-angle 12] [--tail] [--height 1.13]

Etapas:
  1. importa o corpo e o esqueleto Mixamo;
  2. descarta a malha do manequim e limpa a pose/anim do FBX;
  3. escala/posiciona o esqueleto pelo pescoço do corpo;
  4. desce os braços para a A-pose do corpo e aplica como rest pose;
  5. (opcional) cria a corrente de ossos do rabo para a cauda;
  6. gera pesos por proxy voxel e corrige tecido/dedos;
  7. salva o .blend e renderiza o bind.
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from build_archer import (  # noqa: E402
    apply_transforms,
    armature_neck,
    bind,
    delete_objects,
    import_fbx,
    import_gltf,
    neck_top,
    pose_arms_down,
    render,
    reset,
    setup_render,
    world_bounds,
)

MIXAMO_FBX = os.path.join(
    os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
    "..", "Projeto Game AI", "AnimalsHerblife", "personagens", "1",
    "animacoes", "2hand Idle.fbx")


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--src", required=True)
    p.add_argument("--model", required=True)
    p.add_argument("--name", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--arm-angle", type=float, default=12.0)
    p.add_argument("--tail", action="store_true")
    p.add_argument("--fbx", default=MIXAMO_FBX)
    return p.parse_args(argv)


def add_tail_bone(arm, body):
    """Cria Tail/Tail2 no rabo e reforça o peso dos vértices do rabo.

    O rabo do esquilo é uma massa grande atrás do quadril. Pesos automáticos o
    ligam ao quadril/lombar e ele fica duro; dois ossos ao longo dele deixam o
    modificador de vento balançar a cauda sem deformar o resto.
    """
    lo, hi = world_bounds([body])
    height = hi.z - lo.z
    # O rabo fica atrás do corpo (y > 0,10) e na altura do quadril.
    base = Vector((0.0, 0.10 * height / 0.90, 0.42 * height / 0.90))
    mid = Vector((0.0, 0.30 * height / 0.90, 0.50 * height / 0.90))
    tip = Vector((0.0, 0.46 * height / 0.90, 0.66 * height / 0.90))

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    hips = eb.get("mixamorig:Hips")
    tail = eb.get("mixamorig:Tail")
    if tail is None:
        tail = eb.new("mixamorig:Tail")
        tail.head = base
        tail.tail = mid
        tail.parent = hips
        tail.use_connect = False
    tail2 = eb.get("mixamorig:Tail2")
    if tail2 is None:
        tail2 = eb.new("mixamorig:Tail2")
        tail2.head = mid
        tail2.tail = tip
        tail2.parent = tail
        tail2.use_connect = True
    bpy.ops.object.mode_set(mode='OBJECT')
    print("TAILBONE", base, mid, tip)


def weight_tail(body, height):
    """Redistribui o peso do rabo para Tail/Tail2 conforme a posição em y."""
    names = {vg.index: vg.name for vg in body.vertex_groups}
    tail1 = body.vertex_groups.get("mixamorig:Tail")
    tail2 = body.vertex_groups.get("mixamorig:Tail2")
    if tail1 is None:
        return
    if tail2 is None:
        tail2 = body.vertex_groups.new(name="mixamorig:Tail2")
    src_ids = {i for i, n in names.items() if n.startswith("mixamorig:")}
    moved = 0
    for v in body.data.vertices:
        co = v.co
        # Ponto de partida do rabo: atrás do quadril (y positivo no corpo).
        f = (co.y - 0.11) / 0.16
        f = max(0.0, min(1.0, f))
        if f <= 0.0:
            continue
        if co.z < 0.10 or co.z > 0.85:
            continue
        # Peso atual de todos os ossos, exceto os do próprio rabo.
        total = sum(g.weight for g in v.groups
                    if names.get(g.group, "").startswith("mixamorig:")
                    and not names.get(g.group, "").startswith("mixamorig:Tail"))
        if total <= 1e-5:
            continue
        for g in list(v.groups):
            name = names.get(g.group, "")
            if name.startswith("mixamorig:") and not name.startswith("mixamorig:Tail"):
                body.vertex_groups[name].remove([v.index])
        # A ponta do rabo (y alto) vai para Tail2; a base para Tail.
        tip = max(0.0, min(1.0, (co.y - 0.28) / 0.14))
        w1 = total * (1.0 - tip) * f
        w2 = total * tip * f
        rest = total - w1 - w2
        if w1 > 1e-5:
            tail1.add([v.index], w1, 'ADD')
        if w2 > 1e-5:
            tail2.add([v.index], w2, 'ADD')
        if rest > 1e-5:
            body.vertex_groups["mixamorig:Hips"].add([v.index], rest, 'ADD')
        moved += 1
    print("TAIL", moved, "verts -> Tail/Tail2")


def fix_cloth_scaled(body, height):
    """Move peso das pernas para o quadril no tecido acima do joelho.

    Mesmo problema do arqueiro (capa/saia de peles presas às pernas), mas as
    faixas de altura acompanham a altura do corpo.
    """
    names = {vg.index: vg.name for vg in body.vertex_groups}
    leg_ids = {i for i, n in names.items()
               if n in ("mixamorig:LeftUpLeg", "mixamorig:RightUpLeg",
                        "mixamorig:LeftLeg", "mixamorig:RightLeg")}
    hips = body.vertex_groups.get("mixamorig:Hips")
    spine = body.vertex_groups.get("mixamorig:Spine")
    if not leg_ids or hips is None:
        return
    z_start, z_end = 0.25 * height, 0.55 * height
    moved = 0
    for v in body.data.vertices:
        co = v.co
        f = max(0.0, min(1.0, (co.z - z_start) / (z_end - z_start)))
        if co.y > 0.02 and co.z > 0.16 * height:
            behind = min(1.0, (co.z - 0.16 * height) / (0.18 * height)) * 0.9
            f = max(f, behind)
        if f <= 0.0:
            continue
        weights = [(g.group, g.weight) for g in v.groups]
        moved_w = sum(w for gi, w in weights if gi in leg_ids) * f
        if moved_w <= 1e-5:
            continue
        for gi, w in weights:
            if gi in leg_ids:
                body.vertex_groups[names[gi]].add([v.index], w * (1.0 - f), 'REPLACE')
        target = spine if (co.z > 0.63 * height and spine is not None) else hips
        target.add([v.index], moved_w, 'ADD')
        moved += 1
    print("CLOTH", moved, "verts -> hips/spine")


def main():
    args = parse_args()
    os.makedirs(args.out, exist_ok=True)
    reset()

    body_objs = import_gltf(os.path.join(args.src, args.model))
    body = next((ob for ob in body_objs if ob.type == 'MESH'), None)
    if body is None:
        raise RuntimeError("corpo não encontrado")
    apply_transforms(body)

    fbx_objs = import_fbx(args.fbx)
    arm = next((ob for ob in fbx_objs if ob.type == 'ARMATURE'), None)
    if arm is None:
        raise RuntimeError("armature Mixamo não encontrada")
    delete_objects([ob for ob in fbx_objs if ob.type == 'MESH'])
    if arm.animation_data is not None:
        arm.animation_data_clear()
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()

    body_lo, body_hi = world_bounds([body])
    height = body_hi.z - body_lo.z
    neck_body = neck_top(body)
    neck_arm = armature_neck(arm)
    scale = neck_body.z / neck_arm.z
    print("BODY bounds", body_lo, body_hi, "height", height, "neck", neck_body)
    print("ARM neck", neck_arm, "scale", scale)

    arm.scale = arm.scale * scale
    bpy.context.view_layer.update()
    neck_arm = armature_neck(arm)
    arm.location.x += neck_body.x - neck_arm.x
    arm.location.y += neck_body.y - neck_arm.y
    bpy.context.view_layer.update()

    pose_arms_down(arm, args.arm_angle)

    if args.tail:
        add_tail_bone(arm, body)

    bind(body, arm)

    if args.tail:
        weight_tail(body, height)
    fix_cloth_scaled(body, height)

    bpy.ops.object.vertex_group_limit_total(limit=4)
    bpy.ops.object.vertex_group_normalize_all(lock_active=False)

    bpy.ops.wm.save_as_mainfile(
        filepath=os.path.join(args.out, "%s_rigged.blend" % args.name))

    bounds_lo, bounds_hi = world_bounds([body])
    center = (bounds_lo + bounds_hi) * 0.5
    setup_render(Vector((0.9, -3.0, center.z + 0.15)),
                 Vector((0.0, 0.0, center.z)), height)
    render(os.path.join(args.out, "rig_rest.png"))

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE')
    for name, euler in (("mixamorig:LeftArm", (0.0, 0.0, -0.8)),
                        ("mixamorig:LeftForeArm", (0.0, 0.0, -1.1)),
                        ("mixamorig:RightUpLeg", (0.7, 0.0, 0.0)),
                        ("mixamorig:RightLeg", (-1.0, 0.0, 0.0))):
        pb = arm.pose.bones.get(name)
        if pb:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = euler
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()
    render(os.path.join(args.out, "rig_pose_test.png"))
    print("OK")


if __name__ == "__main__":
    main()
