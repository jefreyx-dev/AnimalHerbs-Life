"""Faz o retarget das animações para o esqueleto Mixamo do arqueiro e exporta o
modelo final com todos os clipes embutidos.

Uso (Blender em background), depois de rodar build_archer.py:

    blender --background --python tools/blender/bake_animations.py -- \
        --src "C:\\...\\personagens\\1" \
        --blend "C:\\...\\personagens\\1\\build\\archer_rigged.blend" \
        --out "C:\\...\\personagens\\1\\build" \
        [--clips Idle,Walk] [--render]

O rig do personagem é o Mixamo (65 ossos, mixamorig:*). As fontes animadas são
de três famílias:

  - UAL1_Standard.glb (Quaternius, ossos pelvis/spine_01/...): locomoção, combate
    e interação;
  - os .glb de ação do pacote (53 ossos em espanhol): golpes de arma;
  - os .fbx Mixamo do pacote: idle de arco e corrida sem arma.

O retarget copia a rotação *de mundo* de cada osso, compensando a diferença de
rest pose entre a fonte e o alvo. A translação é descartada (root motion e
escala ficam no Player), exatamente como o PlayerVisual já fazia com a UAL.
"""

import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

BODY_NAME = "e04a844d9713aff1cf56b3ee1d58d48b.glb"
TARGET_BONES = "mixamorig:"

# UAL (Quaternius) -> Mixamo
UAL_MAP = {
    "pelvis": "Hips",
    "spine_01": "Spine",
    "spine_02": "Spine1",
    "spine_03": "Spine2",
    "neck_01": "Neck",
    "Head": "Head",
    "clavicle_l": "LeftShoulder",
    "upperarm_l": "LeftArm",
    "lowerarm_l": "LeftForeArm",
    "hand_l": "LeftHand",
    "clavicle_r": "RightShoulder",
    "upperarm_r": "RightArm",
    "lowerarm_r": "RightForeArm",
    "hand_r": "RightHand",
    "thigh_l": "LeftUpLeg",
    "calf_l": "LeftLeg",
    "foot_l": "LeftFoot",
    "ball_l": "LeftToeBase",
    "thigh_r": "RightUpLeg",
    "calf_r": "RightLeg",
    "foot_r": "RightFoot",
    "ball_r": "RightToeBase",
}
for _side, _mix in (("l", "Left"), ("r", "Right")):
    for _src, _dst in (("index", "Index"), ("middle", "Middle"),
                       ("ring", "Ring"), ("pinky", "Pinky"),
                       ("thumb", "Thumb")):
        for _i in (1, 2, 3):
            UAL_MAP["%s_0%d_%s" % (_src, _i, _side)] = \
                "%sHand%s%d" % (_mix, _dst, _i)

# Rig espanhol dos .glb de ação -> Mixamo
SPANISH_MAP = {
    "cadera": "Hips",
    "columna": "Spine",
    "columna2": "Spine1",
    "pecho": "Spine2",
    "cuello": "Neck",
    "cabeza": "Head",
    "clavicula.L": "LeftShoulder",
    "brazo.L": "LeftArm",
    "antebrazo.L": "LeftForeArm",
    "mano.L": "LeftHand",
    "clavicula.R": "RightShoulder",
    "brazo.R": "RightArm",
    "antebrazo.R": "RightForeArm",
    "mano.R": "RightHand",
    "muslo.L": "LeftUpLeg",
    "pierna.L": "LeftLeg",
    "pie.L": "LeftFoot",
    "dedos_pie.L": "LeftToeBase",
    "muslo.R": "RightUpLeg",
    "pierna.R": "RightLeg",
    "pie.R": "RightFoot",
    "dedos_pie.R": "RightToeBase",
}
for _side, _mix in (("L", "Left"), ("R", "Right")):
    for _src, _dst in (("indice", "Index"), ("medio", "Middle"),
                       ("anular", "Ring"), ("menique", "Pinky"),
                       ("pulgar", "Thumb")):
        for _i in (1, 2, 3):
            SPANISH_MAP["%s%d.%s" % (_src, _i, _side)] = \
                "%sHand%s%d" % (_mix, _dst, _i)

MIXAMO_MAP = {}
for _b in ("Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"):
    MIXAMO_MAP[TARGET_BONES + _b] = _b
for _mix in ("Left", "Right"):
    for _b in ("Shoulder", "Arm", "ForeArm", "Hand", "UpLeg", "Leg",
               "Foot", "ToeBase"):
        MIXAMO_MAP[TARGET_BONES + _mix + _b] = _mix + _b
    for _finger in ("Thumb", "Index", "Middle", "Ring", "Pinky"):
        for _i in (1, 2, 3):
            _n = "%sHand%s%d" % (_mix, _finger, _i)
            MIXAMO_MAP[TARGET_BONES + _n] = _n

# Clipes da UAL que entram no jogo com nome curto.
UAL_RENAMES = {
    "Idle_Loop": "Idle",
    "Walk_Loop": "Walk",
    "Sprint_Loop": "Sprint",
    "Jog_Fwd_Loop": "Jog_Fwd",
    "Crouch_Idle_Loop": "Crouch_Idle",
    "Crouch_Fwd_Loop": "Crouch_Fwd",
    "Swim_Idle_Loop": "Swim_Idle",
    "Swim_Fwd_Loop": "Swim_Fwd",
    "Sword_Idle": "Sword_Idle",
    "Sword_Attack": "Sword_Attack",
    "Hit_Chest": "Hit_Chest",
    "Hit_Head": "Hit_Head",
    "Death01": "Death01",
    "Interact": "Interact",
    "Jump_Start": "Jump_Start",
    "Jump_Loop": "Jump_Loop",
    "Jump_Land": "Jump_Land",
    "Roll": "Roll",
}

FBX_RENAMES = {
    "2hand Idle": "Idle_2hand",
    "Unarmed Run Forward": "Run_Unarmed",
}

GLB_RENAMES = {
    "Charged Spinning Attack": "Charged_Spinning_Attack",
    "Low Lunging Strike 2": "Low_Lunging_Strike",
    "Stepping Diagonal Chop": "Stepping_Diagonal_Chop",
}


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--src", required=True)
    p.add_argument("--blend", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--clips", default="")
    p.add_argument("--render", action="store_true")
    p.add_argument("--out-name", default="archer")
    p.add_argument("--anim-dir", default="")
    p.add_argument("--fbx-dir", default="")
    return p.parse_args(argv)


def armature_of(objects):
    return next((ob for ob in objects if ob.type == 'ARMATURE'), None)


def import_file(path):
    before = set(bpy.data.objects)
    if path.lower().endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=path)
    else:
        bpy.ops.import_scene.gltf(filepath=path)
    return [ob for ob in bpy.data.objects if ob not in before]


def depth_of(bone):
    d = 0
    b = bone.parent
    while b is not None:
        d += 1
        b = b.parent
    return d


def bind_action(arm, action):
    arm.animation_data_create()
    arm.animation_data.action = action
    # Blender 4.4+ usa ações com slots; o importador cria um slot compatível.
    try:
        slots = list(getattr(action, "slots", []))
        if slots:
            arm.animation_data.action_slot = slots[0]
    except Exception:
        pass


TORSO_BONES = {
    "mixamorig:Hips", "mixamorig:Spine", "mixamorig:Spine1",
    "mixamorig:Spine2", "mixamorig:Neck", "mixamorig:Head",
    "mixamorig:LeftShoulder", "mixamorig:RightShoulder",
}
BONE_AXIS = (0.0, 1.0, 0.0)


def bake_clip(tgt_arm, src_arm, mapping, action, name, scene, fps, log):
    # As tabelas usam o nome curto do osso ("Hips"); o rig real prefixa com
    # "mixamorig:". Resolve as duas formas.
    pairs = []
    for s, t in mapping.items():
        tgt_name = t if tgt_arm.pose.bones.get(t) else TARGET_BONES + t
        if src_arm.pose.bones.get(s) and tgt_arm.pose.bones.get(tgt_name):
            pairs.append((s, tgt_name))
    pairs.sort(key=lambda p: depth_of(tgt_arm.data.bones[p[1]]))
    if not pairs:
        log.append("SEM PARES: %s" % name)
        return None

    bind_action(src_arm, action)
    start, end = (int(round(v)) for v in action.frame_range)
    if end <= start:
        end = start + 1

    tgt_anim = tgt_arm.animation_data
    if tgt_anim is None:
        tgt_arm.animation_data_create()
        tgt_anim = tgt_arm.animation_data
    baked = bpy.data.actions.new(name)
    baked.use_fake_user = True
    tgt_anim.action = baked

    scene.frame_set(start)
    tgt_world_q_inv = tgt_arm.matrix_world.to_quaternion().inverted()
    for f in range(start, end + 1):
        scene.frame_set(f)
        pose_q = {}
        for s_name, t_name in pairs:
            s_pb = src_arm.pose.bones[s_name]
            s_world = (src_arm.matrix_world @ s_pb.matrix).to_quaternion()
            s_rest = (src_arm.matrix_world
                      @ s_pb.bone.matrix_local).to_quaternion()
            t_rest = (tgt_arm.matrix_world
                      @ tgt_arm.data.bones[t_name].matrix_local).to_quaternion()

            if t_name in TORSO_BONES:
                # Tronco: transfere a rotação de mundo inteira. Os eixos do
                # tronco são verticais nos dois rigs, então isso preserva a
                # rotação do quadril e do peito (yaw) da animação.
                delta = s_world @ s_rest.inverted()
                desired_world = delta @ t_rest
            else:
                # Membros: casa a direção do osso (swing). Assim o braço/perna
                # aponta para o mesmo lugar da fonte, sem somar o offset da
                # rest pose (T-pose vs A-pose) nem torcer a mão.
                s_dir = s_world @ Vector(BONE_AXIS)
                t_dir = t_rest @ Vector(BONE_AXIS)
                swing = t_dir.rotation_difference(s_dir)
                desired_world = swing @ t_rest

            t_pb = tgt_arm.pose.bones[t_name]
            desired = tgt_world_q_inv @ desired_world
            if t_pb.parent is not None:
                parent_q = pose_q.get(
                    t_pb.parent.name,
                    tgt_arm.data.bones[t_pb.parent.name]
                    .matrix_local.to_quaternion())
                rel = (t_pb.parent.bone.matrix_local.to_quaternion().inverted()
                       @ t_pb.bone.matrix_local.to_quaternion())
            else:
                parent_q = Quaternion()
                rel = t_pb.bone.matrix_local.to_quaternion()
            t_pb.rotation_quaternion = ((parent_q @ rel).inverted()
                                        @ desired)
            pose_q[t_name] = desired
        for _, t_name in pairs:
            tgt_arm.pose.bones[t_name].keyframe_insert(
                "rotation_quaternion", frame=f)

    length = (end - start) / float(fps)
    log.append("bake %-24s %3d frames  %.2fs  %d ossos"
               % (name, end - start + 1, length, len(pairs)))
    tgt_anim.action = None
    return {"name": name, "frames": end - start + 1, "duration": round(length, 4)}


def purge_objects(objs):
    for ob in objs:
        if ob and ob.name in bpy.data.objects:
            bpy.data.objects.remove(ob, do_unlink=True)


def main():
    args = parse_args()
    clip_filter = {c.strip() for c in args.clips.split(",") if c.strip()}
    log = []

    bpy.ops.wm.open_mainfile(filepath=args.blend)
    scene = bpy.context.scene
    fps = scene.render.fps / scene.render.fps_base
    tgt_arm = armature_of(list(scene.objects))
    if tgt_arm is None:
        raise RuntimeError("armature alvo não encontrada no .blend")

    # A cena guardada pode ter restos de animação da execução anterior.
    tgt_arm.animation_data_clear()
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    bpy.context.preferences.edit.keyframe_new_interpolation_type = 'LINEAR'

    body = next((ob for ob in scene.objects if ob.type == 'MESH'), None)

    # --- fontes ---------------------------------------------------------
    src_dir = args.src
    anim_dir = args.anim_dir or os.path.join(src_dir, "animacoes")
    fbx_dir = args.fbx_dir or anim_dir
    repo = os.path.dirname(os.path.dirname(os.path.dirname(
        os.path.abspath(__file__))))
    sources = [
        ("ual", os.path.join(repo, "assets", "animations", "UAL1_Standard.glb"),
         UAL_MAP, UAL_RENAMES),
        ("glb", os.path.join(anim_dir, "charged-spinning-attack.glb"),
         SPANISH_MAP, GLB_RENAMES),
        ("glb", os.path.join(anim_dir, "low-lunging-strike-2.glb"),
         SPANISH_MAP, GLB_RENAMES),
        ("glb", os.path.join(anim_dir, "stepping-diagonal-chop.glb"),
         SPANISH_MAP, GLB_RENAMES),
        ("fbx", os.path.join(fbx_dir, "2hand Idle.fbx"),
         MIXAMO_MAP, FBX_RENAMES),
        ("fbx", os.path.join(fbx_dir, "Unarmed Run Forward.fbx"),
         MIXAMO_MAP, FBX_RENAMES),
    ]

    baked = []
    for kind, path, mapping, renames in sources:
        if not os.path.exists(path):
            log.append("FALTA: %s" % path)
            continue
        before_actions = set(bpy.data.actions)
        objs = import_file(path)
        src_arm = armature_of(objs)
        if src_arm is None:
            log.append("SEM ARMATURE: %s" % path)
            purge_objects(objs)
            continue
        new_actions = [a for a in bpy.data.actions if a not in before_actions]
        stem = os.path.splitext(os.path.basename(path))[0]
        for action in new_actions:
            if kind == "fbx":
                # O FBX do Mixamo nomeia a ação como "Armature|mixamo.com|Layer0";
                # o nome útil vem do arquivo ("2hand Idle" -> Idle_2hand).
                final = renames.get(stem, stem).replace(" ", "_")
            else:
                if "|" in action.name or "mixamo.com" in action.name:
                    continue
                final = renames.get(action.name, action.name).replace(" ", "_")
            # Libera o nome final antes de criar a ação assada; sem isso o
            # Blender cria "Sword_Attack.001" e o clipe some do jogo.
            action.name = "__src__" + action.name
            if clip_filter and final not in clip_filter:
                continue
            info = bake_clip(tgt_arm, src_arm, mapping, action,
                             final, scene, fps, log)
            if info:
                baked.append(info)
        purge_objects(objs)
        for action in new_actions:
            if action.name in bpy.data.actions:
                bpy.data.actions.remove(action)

    # --- texturas: 4096 é exagero para o tamanho do personagem em tela ----
    for image in bpy.data.images:
        if image.size[0] > 1024 or image.size[1] > 1024:
            image.scale(1024, 1024)
            log.append("texture %-45s -> 1024" % image.name)

    # --- estado de repouso antes de exportar -----------------------------
    print("DBG animdata", tgt_arm.name, tgt_arm.animation_data,
          "objects", len(bpy.data.objects))
    tgt_arm.animation_data_create()
    tgt_arm.animation_data.action = None
    for pb in tgt_arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    scene.frame_set(1)
    bpy.context.view_layer.update()

    out_glb = os.path.join(args.out, "%s.glb" % args.out_name)
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format='GLB',
        export_animations=True,
        export_animation_mode='ACTIONS',
        export_nla_strips=False,
        export_force_sampling=True,
        export_frame_range=False,
        export_apply=False,
        export_yup=True,
    )
    log.append("EXPORT %s (%.1f MB)" % (out_glb,
                                       os.path.getsize(out_glb) / 1048576.0))

    with open(os.path.join(args.out, "clips.json"), "w") as fh:
        json.dump(baked, fh, indent=2)

    if args.render:
        from build_archer import render, setup_render
        from mathutils import Vector
        lo = Vector((1e9, 1e9, 1e9))
        hi = Vector((-1e9, -1e9, -1e9))
        for c in body.bound_box:
            w = body.matrix_world @ Vector(c)
            lo = Vector((min(lo[i], w[i]) for i in range(3)))
            hi = Vector((max(hi[i], w[i]) for i in range(3)))
        center = (lo + hi) * 0.5
        setup_render(Vector((0.85, -2.9, center.z + 0.2)),
                     Vector((0.0, 0.0, center.z)), hi.z - lo.z)
        shots = {"Walk": 0.25, "Sword_Attack": 0.45,
                 "Crouch_Fwd": 0.3, "Charged_Spinning_Attack": 0.5}
        for name, frac in shots.items():
            action = bpy.data.actions.get(name)
            if action is None:
                continue
            bind_action(tgt_arm, action)
            start, end = action.frame_range
            scene.frame_set(int(start + (end - start) * frac))
            bpy.context.view_layer.update()
            render(os.path.join(args.out, "anim_%s.png" % name))

    for line in log:
        print("LOG", line)
    print("OK")


if __name__ == "__main__":
    main()
