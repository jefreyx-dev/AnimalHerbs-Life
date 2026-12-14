"""Rigga o corpo do arqueiro no esqueleto Mixamo e gera um preview do bind.

Uso (Blender em background):

    blender --background --python tools/blender/build_archer.py -- \
        --src "C:\\...\\personagens\\1" \
        --out "C:\\...\\personagens\\1\\build"

O estágio atual faz:
  1. importa o corpo (glb, sem cabeça) e o esqueleto Mixamo (fbx);
  2. descarta a malha do manequim do fbx;
  3. escala o esqueleto para o pescoço do corpo;
  4. desce os braços para a A-pose do corpo e aplica como rest pose;
  5. gera pesos automáticos;
  6. salva o .blend e renderiza o bind em repouso e em pose de teste.

Os próximos estágios (retarget das animações e camadas 2D de rosto/cabelo)
entram neste mesmo arquivo.
"""

import argparse
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

BODY_NAME = "e04a844d9713aff1cf56b3ee1d58d48b.glb"
FBX_NAME = "2hand Idle.fbx"
BODY_MESH_HINTS = ("node_0",)
FBX_MESH_HINTS = ("Beta_Surface", "Beta_Joints", "Icosphere")


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", required=True)
    parser.add_argument("--out", required=True)
    return parser.parse_args(argv)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def import_gltf(path):
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [ob for ob in bpy.context.scene.objects if ob not in before]


def import_fbx(path):
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.fbx(filepath=path)
    return [ob for ob in bpy.context.scene.objects if ob not in before]


def apply_transforms(ob):
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def world_bounds(objects):
    lo = Vector((1e9, 1e9, 1e9))
    hi = Vector((-1e9, -1e9, -1e9))
    for ob in objects:
        if ob.type != 'MESH':
            continue
        for c in ob.bound_box:
            w = ob.matrix_world @ Vector(c)
            lo = Vector((min(lo[i], w[i]) for i in range(3)))
            hi = Vector((max(hi[i], w[i]) for i in range(3)))
    return lo, hi


def neck_top(mesh_ob):
    mw = mesh_ob.matrix_world
    verts = [mw @ v.co for v in mesh_ob.data.vertices]
    zmax = max(v.z for v in verts)
    top = [v for v in verts if v.z > zmax - 0.03]
    center = Vector((sum(v.x for v in top) / len(top),
                     sum(v.y for v in top) / len(top), zmax))
    return center


def delete_objects(objs):
    for ob in objs:
        if ob and ob.name in bpy.context.scene.objects:
            bpy.data.objects.remove(ob, do_unlink=True)


def armature_neck(arm):
    b = arm.data.bones.get("mixamorig:Neck")
    if b is None:
        return None
    return arm.matrix_world @ b.head_local


def pose_arms_down(arm, angle_deg):
    """Desce os braços do T-pose para a A-pose do corpo.

    O rig Mixamo é importado com o objeto rotacionado 90° em X, então a
    rotação precisa ser feita em coordenadas de mundo e convertida de volta
    para o espaço do armature. Girar direto no espaço local torcia os braços.
    """
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE')
    mw = arm.matrix_world.copy()
    for side, sign in (("Left", 1.0), ("Right", -1.0)):
        pb = arm.pose.bones.get("mixamorig:%sArm" % side)
        if pb is None:
            continue
        head_w = mw @ pb.matrix.translation
        rot = (Matrix.Translation(head_w)
               @ Matrix.Rotation(math.radians(angle_deg * sign), 4,
                                 Vector((0.0, 1.0, 0.0)))
               @ Matrix.Translation(-head_w))
        pb.matrix = mw.inverted() @ (rot @ (mw @ pb.matrix))
        bpy.context.view_layer.update()
    bpy.ops.pose.armature_apply()
    bpy.ops.object.mode_set(mode='OBJECT')


def _group_names(body):
    return {vg.index: vg.name for vg in body.vertex_groups}


def merge_fingers_into_hands(body):
    """Junta os pesos dos dedos na mão.

    O proxy de voxel funde geometria fina perto da mão e alguns vértices da
    alça/corda acabam 100% no dedinho, virando esticões ao animar. Como o jogo
    é top-down, dedos rígidos não aparecem e o resultado fica seguro.
    """
    sides = (("mixamorig:LeftHand", "Left"), ("mixamorig:RightHand", "Right"))
    for hand, side in sides:
        fingers = ["mixamorig:%sHand%s%d" % (side, f, i)
                   for f in ("Thumb", "Index", "Middle", "Ring", "Pinky")
                   for i in (1, 2, 3)]
        if hand not in body.vertex_groups:
            continue
        src = {vg.index for vg in body.vertex_groups if vg.name in fingers}
        if not src:
            continue
        add = {}
        for v in body.data.vertices:
            total = sum(g.weight for g in v.groups if g.group in src)
            if total > 0:
                add[v.index] = total
        tgt = body.vertex_groups[hand]
        for idx, w in add.items():
            tgt.add([idx], w, 'ADD')
        for name in fingers:
            if name in body.vertex_groups:
                body.vertex_groups.remove(body.vertex_groups[name])
        print("FINGERS", side, len(add), "verts ->", hand)


def fix_cloth_weights(body):
    """Move o peso das pernas para o quadril no tecido acima do joelho.

    Capa, saia de peles e tiras são peças soltas e o proxy as ligou às pernas;
    ao andar, a capa abre e estica. Acima de 0,30 m o peso migra para o
    quadril (e para a lombar no alto das costas).
    """
    names = _group_names(body)
    leg_ids = {i for i, n in names.items()
               if n in ("mixamorig:LeftUpLeg", "mixamorig:RightUpLeg",
                        "mixamorig:LeftLeg", "mixamorig:RightLeg")}
    if not leg_ids:
        return
    hips = body.vertex_groups.get("mixamorig:Hips")
    spine = body.vertex_groups.get("mixamorig:Spine")
    if hips is None:
        return
    z_start, z_end = 0.28, 0.62
    moved_total = 0
    for v in body.data.vertices:
        co = v.co
        f = (co.z - z_start) / (z_end - z_start)
        f = max(0.0, min(1.0, f))
        if co.y > 0.02 and co.z > 0.18:
            behind = min(1.0, (co.z - 0.18) / 0.20) * 0.9
            f = max(f, behind)
        if f <= 0.0:
            continue
        weights = [(g.group, g.weight) for g in v.groups]
        moved = sum(w for gi, w in weights if gi in leg_ids) * f
        if moved <= 1e-5:
            continue
        for gi, w in weights:
            if gi in leg_ids:
                body.vertex_groups[names[gi]].add(
                    [v.index], w * (1.0 - f), 'REPLACE')
        target = spine if (co.z > 0.72 and spine is not None) else hips
        target.add([v.index], moved, 'ADD')
        moved_total += 1
    print("CLOTH", moved_total, "verts -> hips/spine")


def _point_segment_distance(p, a, b):
    ab = b - a
    denom = ab.length_squared
    if denom < 1e-12:
        return (p - a).length
    t = max(0.0, min(1.0, (p - a).dot(ab) / denom))
    return (p - (a + ab * t)).length


def fix_back_cloth(body):
    """Tira o peso de braço/mão das peças de tecido nas costas.

    O proxy de voxel ligou um pedaço da capa esquerda (x 0,08..0,23,
    y > 0,04, z 0,34..0,83) ao antebraço/mão. Em poses de giro e de duas mãos
    esse pedaço atravessa o corpo e abre como uma vela. Tecido atrás do torso
    passa a seguir o quadril/lombar pela altura, nunca o braço.
    """
    names = _group_names(body)
    arm_ids = {i for i, n in names.items()
               if "ForeArm" in n or "Hand" in n}
    if not arm_ids:
        return
    hips = body.vertex_groups.get("mixamorig:Hips")
    spine = body.vertex_groups.get("mixamorig:Spine")
    spine1 = body.vertex_groups.get("mixamorig:Spine1")
    spine2 = body.vertex_groups.get("mixamorig:Spine2")
    moved = 0
    for v in body.data.vertices:
        co = v.co
        if co.y <= 0.04 or abs(co.x) >= 0.28 or co.z > 1.05:
            continue
        weights = [(g.group, g.weight) for g in v.groups]
        removed = sum(w for gi, w in weights if gi in arm_ids)
        if removed <= 1e-5:
            continue
        for gi, _w in weights:
            if gi in arm_ids:
                body.vertex_groups[names[gi]].remove([v.index])
        if co.z < 0.55:
            target = hips
        elif co.z < 0.78:
            target = spine
        elif co.z < 0.95:
            target = spine1
        else:
            target = spine2
        if target is not None:
            target.add([v.index], removed, 'ADD')
        moved += 1
    print("BACKCLOTH", moved, "verts -> spine/hips")


def ensure_weighted(body, arm):
    """Dá peso aos vértices que o data transfer deixou de fora.

    Sem isso o glTF ganha um "neutral_bone" e os vértices ficam presos no
    repouso, esticando triângulos gigantes ao animar.
    """
    segments = []
    mw = arm.matrix_world
    for bone in arm.data.bones:
        head = mw @ bone.head_local
        if len(bone.children) == 1:
            tail = mw @ bone.children[0].head_local
        else:
            tail = mw @ bone.tail_local
        segments.append((bone.name, head, tail))
    filled = 0
    for v in body.data.vertices:
        if v.groups and sum(g.weight for g in v.groups) > 1e-4:
            continue
        p = body.matrix_world @ v.co
        name = min(segments, key=lambda s: _point_segment_distance(p, s[1], s[2]))[0]
        body.vertex_groups[name].add([v.index], 1.0, 'REPLACE')
        filled += 1
    print("ENSURE", filled, "vertices without weight fixed")


def bind(body, arm):
    """Bind por proxy watertight.

    O bone heat falha na malha final (roupas/capas sobrepostas) e devolve zero
    pesos. Então geramos um proxy por voxel remesh, bindamos o proxy e
    transferimos os pesos por interpolação para a malha original.
    """
    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.duplicate()
    proxy = bpy.context.active_object
    proxy.name = "WeightProxy"
    proxy.parent = None

    rem = proxy.modifiers.new("Remesh", 'REMESH')
    rem.mode = 'VOXEL'
    rem.voxel_size = 0.02
    bpy.ops.object.modifier_apply(modifier=rem.name)
    dec = proxy.modifiers.new("Decimate", 'DECIMATE')
    dec.ratio = 0.35
    bpy.ops.object.modifier_apply(modifier=dec.name)
    print("PROXY verts", len(proxy.data.vertices))

    bpy.ops.object.select_all(action='DESELECT')
    proxy.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')

    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    dt = body.modifiers.new("WeightTransfer", 'DATA_TRANSFER')
    dt.object = proxy
    dt.use_vert_data = True
    dt.data_types_verts = {'VGROUP_WEIGHTS'}
    dt.vert_mapping = 'POLYINTERP_NEAREST'
    dt.layers_vgroup_select_src = 'ALL'
    dt.layers_vgroup_select_dst = 'NAME'
    bpy.ops.object.datalayout_transfer(modifier=dt.name)
    bpy.ops.object.modifier_apply(modifier=dt.name)

    body.parent = arm
    body.matrix_parent_inverse = arm.matrix_world.inverted()
    mod = body.modifiers.new("Armature", 'ARMATURE')
    mod.object = arm

    bpy.context.view_layer.objects.active = body
    merge_fingers_into_hands(body)
    fix_cloth_weights(body)
    fix_back_cloth(body)
    ensure_weighted(body, arm)
    bpy.ops.object.vertex_group_limit_total(limit=4)
    bpy.ops.object.vertex_group_normalize_all(lock_active=False)

    bpy.data.objects.remove(proxy, do_unlink=True)

    weighted = 0
    for v in body.data.vertices:
        if v.groups and sum(g.weight for g in v.groups) > 1e-4:
            weighted += 1
    print("BIND weighted", weighted, "of", len(body.data.vertices))
    return weighted


def setup_render(camera_loc, look_at, size):
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_WORKBENCH'
    sc.render.resolution_x = 700
    sc.render.resolution_y = 800
    sc.render.film_transparent = False
    sc.display.shading.light = 'STUDIO'
    sc.display.shading.color_type = 'TEXTURE'
    sc.display.shading.show_shadows = True
    sc.display.shading.show_cavity = True
    if sc.world is None:
        sc.world = bpy.data.worlds.new("World")
    sc.world.color = (0.16, 0.16, 0.16)

    cam_data = bpy.data.cameras.new("Cam")
    cam_data.lens = 60
    cam = bpy.data.objects.new("Cam", cam_data)
    sc.collection.objects.link(cam)
    cam.location = camera_loc
    direction = look_at - cam.location
    cam.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
    sc.camera = cam

    key = bpy.data.lights.new("Key", 'AREA')
    key.energy = 900
    key.size = 4
    key_ob = bpy.data.objects.new("Key", key)
    sc.collection.objects.link(key_ob)
    key_ob.location = (2.5, -3.5, 3.5)
    key_ob.rotation_euler = (math.radians(45), 0, math.radians(35))


def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("RENDER", path)


def main():
    args = parse_args()
    src, out = args.src, args.out
    os.makedirs(out, exist_ok=True)

    reset()
    body_objs = import_gltf(os.path.join(src, "modelos", BODY_NAME))
    body = next((ob for ob in body_objs if ob.type == 'MESH'), None)
    if body is None:
        raise RuntimeError("corpo não encontrado")
    apply_transforms(body)

    fbx_objs = import_fbx(os.path.join(src, "animacoes", FBX_NAME))
    arm = next((ob for ob in fbx_objs if ob.type == 'ARMATURE'), None)
    if arm is None:
        raise RuntimeError("armature Mixamo não encontrada")
    delete_objects([ob for ob in fbx_objs if ob.type == 'MESH'])
    # O FBX traz uma ação de idle; ela sobrescreveria o pose de teste e o bind.
    if arm.animation_data is not None:
        arm.animation_data_clear()
    # Limpar a animação não zera a pose: os ossos continuam no frame avaliado
    # (idle). Sem isso o A-pose é aplicado em cima do idle e vira rest pose.
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()

    body_lo, body_hi = world_bounds([body])
    neck_body = neck_top(body)
    neck_arm = armature_neck(arm)
    scale = neck_body.z / neck_arm.z
    print("BODY bounds", body_lo, body_hi, "neck", neck_body)
    print("ARM neck", neck_arm, "scale", scale)

    # Não aplicar transform no armature: o FBX importa com escala 0.01 e aplicar
    # scale/location no armature corrompe a posição dos ossos. Só ajustamos o
    # transform do objeto, que o modificador e o export respeitam.
    arm.scale = arm.scale * scale
    bpy.context.view_layer.update()
    neck_arm = armature_neck(arm)
    arm.location.x += neck_body.x - neck_arm.x
    arm.location.y += neck_body.y - neck_arm.y
    bpy.context.view_layer.update()

    # A-pose do corpo: braços ~25 graus abaixo da horizontal.
    pose_arms_down(arm, 25.0)

    bind(body, arm)

    bpy.ops.wm.save_as_mainfile(
        filepath=os.path.join(out, "archer_rigged.blend"))

    bounds_lo, bounds_hi = world_bounds([body])
    center = (bounds_lo + bounds_hi) * 0.5
    height = bounds_hi.z - bounds_lo.z
    setup_render(Vector((0.9, -3.0, center.z + 0.15)),
                 Vector((0.0, 0.0, center.z)), height)
    render(os.path.join(out, "rig_rest.png"))

    # Pose de teste: braço e perna dobrados para expor problemas de peso.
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
    render(os.path.join(out, "rig_pose_test.png"))

    print("OK")


if __name__ == "__main__":
    main()
