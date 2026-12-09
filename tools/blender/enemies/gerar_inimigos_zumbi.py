# -*- coding: utf-8 -*-
# Gera a primeira leva de animais zumbis low-poly do AnimalHerbs Life.
# Uso:
#   & "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" ^
#     --background --factory-startup --python "tools\blender\enemies\gerar_inimigos_zumbi.py"

import bpy
import math
import os
from mathutils import Vector

PROJECT = r"C:\Users\User\Desktop\AnimalHerbs Life"
ASSET_ROOT = os.path.join(PROJECT, "assets", "enemies", "zombie")
TOOL_DIR = os.path.join(PROJECT, "tools", "blender", "enemies")
BLENDER = r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"


# ---------------------------------------------------------------------------
# utilidades
# ---------------------------------------------------------------------------

def srgb_to_linear(c: float) -> float:
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


def hex_rgba(value: str, alpha: float = 1.0):
    value = value.lstrip("#")
    return (
        srgb_to_linear(int(value[0:2], 16) / 255.0),
        srgb_to_linear(int(value[2:4], 16) / 255.0),
        srgb_to_linear(int(value[4:6], 16) / 255.0),
        alpha,
    )


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0
    scene.render.engine = "BLENDER_WORKBENCH"


def make_mat(name: str, hex_color: str, emission_hex: str = "", strength: float = 4.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    color = hex_rgba(hex_color)
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 1.0
        bsdf.inputs["Metallic"].default_value = 0.0
        if emission_hex:
            emission = hex_rgba(emission_hex)
            for key in ("Emission Color", "Emission"):
                if key in bsdf.inputs:
                    bsdf.inputs[key].default_value = emission
                    break
            if "Emission Strength" in bsdf.inputs:
                bsdf.inputs["Emission Strength"].default_value = strength
    # Workbench usa diffuse_color; o glTF usa o Principled.
    mat.diffuse_color = color
    return mat


def apply_transform(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.select_set(False)


def flat(obj):
    for poly in obj.data.polygons:
        poly.use_smooth = False


def add_ico(name, location, scale, material, subdiv=1, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(
        subdivisions=subdiv, radius=1.0, location=location
    )
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.rotation_euler = rotation
    apply_transform(obj)
    obj.data.materials.append(material)
    flat(obj)
    return obj


def add_cube(name, location, scale, material, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.rotation_euler = rotation
    apply_transform(obj)
    obj.data.materials.append(material)
    flat(obj)
    return obj


def add_cone_between(name, p1, p2, radius1, radius2, material, vertices=5):
    p1 = Vector(p1)
    p2 = Vector(p2)
    direction = p2 - p1
    length = direction.length
    if length < 0.0001:
        length = 0.0001
    mid = (p1 + p2) * 0.5
    bpy.ops.mesh.primitive_cone_add(
        vertices=vertices,
        radius1=max(radius1, 0.0005),
        radius2=max(radius2, 0.0005),
        depth=length,
        location=mid,
    )
    obj = bpy.context.object
    obj.name = name
    obj.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
    apply_transform(obj)
    obj.data.materials.append(material)
    flat(obj)
    return obj


def join_objs(objects, name):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    result = bpy.context.object
    result.name = name
    result.data.name = name
    return result


def set_origin(obj, pivot):
    bpy.context.scene.cursor.location = Vector(pivot)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    obj.select_set(False)


def parent_keep(child, parent):
    child.parent = parent
    child.matrix_parent_inverse = parent.matrix_world.inverted()


def root_empty(name):
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=(0, 0, 0))
    root = bpy.context.object
    root.name = name
    return root


def make_leg(name, hip, knee, foot, r_hip, r_knee, r_foot, mat, joint_mat):
    parts = [
        add_cone_between(name + "_upper", hip, knee, r_hip, r_knee, mat, 5),
        add_cone_between(name + "_lower", knee, foot, r_knee, r_foot, mat, 5),
        add_ico(name + "_joint", knee, (r_knee * 1.3,) * 3, joint_mat, 1),
        add_cube(
            name + "_foot",
            (foot[0], foot[1] - 0.035, 0.035),
            (r_foot * 2.2, r_foot * 3.2, r_foot * 1.1),
            mat,
        ),
    ]
    obj = join_objs(parts, name)
    set_origin(obj, hip)
    return obj


def model_stats(root):
    mins = Vector((1e9, 1e9, 1e9))
    maxs = Vector((-1e9, -1e9, -1e9))
    tris = 0
    parts = []
    mats = set()
    for obj in root.children_recursive:
        if obj.type != "MESH":
            continue
        parts.append(obj.name)
        obj.data.calc_loop_triangles()
        tris += len(obj.data.loop_triangles)
        for mat in obj.data.materials:
            if mat:
                mats.add(mat.name)
        for corner in obj.bound_box:
            world = obj.matrix_world @ Vector(corner)
            mins.x = min(mins.x, world.x)
            mins.y = min(mins.y, world.y)
            mins.z = min(mins.z, world.z)
            maxs.x = max(maxs.x, world.x)
            maxs.y = max(maxs.y, world.y)
            maxs.z = max(maxs.z, world.z)
    return {
        "parts": sorted(parts),
        "materials": sorted(mats),
        "tris": tris,
        "dims": (maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z),
        "min": mins,
        "max": maxs,
    }


# ---------------------------------------------------------------------------
# preview
# ---------------------------------------------------------------------------

def setup_preview(root, max_dim):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    shading = scene.display.shading
    shading.light = "STUDIO"
    shading.color_type = "MATERIAL"
    shading.show_shadows = True
    shading.show_cavity = True
    shading.cavity_type = "BOTH"
    shading.curvature_ridge_factor = 1.0
    shading.curvature_valley_factor = 1.0
    shading.background_type = "VIEWPORT"
    shading.background_color = (0.82, 0.82, 0.82)
    scene.render.resolution_x = 768
    scene.render.resolution_y = 768
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.5

    bpy.ops.mesh.primitive_plane_add(size=20, location=(0, 0, -0.002))
    ground = bpy.context.object
    ground.name = "PreviewGround"
    ground.data.materials.append(make_mat("PreviewGroundMat", "C9C9C9"))

    bpy.ops.object.camera_add()
    cam = bpy.context.object
    cam.name = "PreviewCamera"
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(0.55, max_dim * 1.4)
    cam.data.clip_start = 0.05
    cam.data.clip_end = 100.0
    scene.camera = cam
    return cam, ground


def point_camera(cam, location, target):
    cam.location = Vector(location)
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def render_previews(root, stats, out_dir, model_id):
    width, length, height = stats["dims"]
    max_dim = max(width, length, height)
    center = Vector((0, 0, height * 0.48))
    cam, ground = setup_preview(root, max_dim)

    # 3/4
    cam.data.ortho_scale = max(0.55, max_dim * 1.4)
    point_camera(
        cam,
        center + Vector((1.0, -1.25, 0.85)).normalized() * (max_dim * 3.0 + 2.0),
        center,
    )
    scene = bpy.context.scene
    scene.render.filepath = os.path.join(out_dir, "preview.png")
    bpy.ops.render.render(write_still=True)

    # topo
    cam.data.ortho_scale = max(0.55, max(width, length) * 1.15)
    point_camera(cam, center + Vector((0, 0, max_dim * 3.0 + 2.0)), center)
    scene.render.filepath = os.path.join(out_dir, "preview_top.png")
    bpy.ops.render.render(write_still=True)

    # esconde o chão para exportar só o modelo
    ground.hide_viewport = True
    ground.hide_render = True
    return cam, ground


# ---------------------------------------------------------------------------
# modelos
# ---------------------------------------------------------------------------

def build_hound():
    clear_scene()
    hide = make_mat("ZH_Hide", "6A5444")
    flesh = make_mat("ZH_Flesh", "9A4F4F")
    bone = make_mat("ZH_Bone", "E0D0B0")
    eye = make_mat("ZH_Eye", "D94A2A", "D94A2A", 6.0)

    root = root_empty("ZombieHound")

    body_parts = [
        add_ico("body_chest", (0, -0.24, 0.64), (0.33, 0.35, 0.31), hide, 2),
        add_ico("body_mid", (0, 0.02, 0.62), (0.31, 0.38, 0.28), hide, 2),
        add_ico("body_hip", (0, 0.26, 0.60), (0.28, 0.30, 0.26), hide, 2),
        add_cone_between("neck", (0, -0.40, 0.72), (0, -0.64, 0.78), 0.15, 0.12, hide, 5),
        add_ico("shoulder_l", (-0.24, -0.32, 0.64), (0.11, 0.13, 0.11), hide, 1),
        add_ico("shoulder_r", (0.24, -0.32, 0.64), (0.11, 0.13, 0.11), hide, 1),
        add_ico("hip_l", (-0.23, 0.28, 0.62), (0.11, 0.12, 0.10), hide, 1),
        add_ico("hip_r", (0.23, 0.28, 0.62), (0.11, 0.12, 0.10), hide, 1),
    ]
    # carne exposta
    body_parts += [
        add_ico("flesh_l1", (-0.27, -0.18, 0.67), (0.07, 0.13, 0.09), flesh, 1),
        add_ico("flesh_r1", (0.27, -0.18, 0.67), (0.07, 0.13, 0.09), flesh, 1),
        add_ico("flesh_l2", (-0.26, 0.10, 0.65), (0.06, 0.11, 0.08), flesh, 1),
        add_ico("flesh_r2", (0.26, 0.10, 0.65), (0.06, 0.11, 0.08), flesh, 1),
        add_ico("flesh_belly", (0, 0.02, 0.40), (0.16, 0.24, 0.06), flesh, 1),
    ]
    # costelas expostas
    for i, y in enumerate((-0.26, -0.06, 0.14)):
        for side in (-1.0, 1.0):
            p0 = (0, y, 0.82)
            p1 = (side * 0.24, y, 0.65)
            p2 = (side * 0.33, y + 0.02, 0.52)
            body_parts.append(
                add_cone_between("rib_%d_%s_a" % (i, side), p0, p1, 0.024, 0.020, bone, 4)
            )
            body_parts.append(
                add_cone_between("rib_%d_%s_b" % (i, side), p1, p2, 0.020, 0.012, bone, 4)
            )
    # espinhos da coluna
    for i, y in enumerate((-0.24, -0.06, 0.12, 0.28)):
        body_parts.append(
            add_cone_between(
                "spike_%d" % i, (0, y, 0.84), (0, y + 0.02, 0.96), 0.028, 0.005, bone, 4
            )
        )
    body = join_objs(body_parts, "body")
    set_origin(body, (0, 0, 0.62))
    parent_keep(body, root)

    # cabeça
    head_parts = [
        add_ico("head_main", (0, -0.78, 0.84), (0.25, 0.30, 0.23), hide, 2),
        add_cone_between("snout", (0, -0.98, 0.78), (0, -1.14, 0.70), 0.10, 0.045, hide, 5),
        add_cone_between("ear_l", (-0.14, -0.70, 0.96), (-0.19, -0.66, 1.12), 0.05, 0.005, hide, 4),
        add_cone_between("ear_r", (0.14, -0.70, 0.96), (0.19, -0.66, 1.12), 0.05, 0.005, hide, 4),
        add_ico("socket_l", (-0.12, -1.02, 0.87), (0.065, 0.05, 0.06), flesh, 1),
        add_ico("socket_r", (0.12, -1.02, 0.87), (0.065, 0.05, 0.06), flesh, 1),
        add_ico("eye_l", (-0.12, -1.045, 0.87), (0.042, 0.038, 0.042), eye, 1),
        add_ico("eye_r", (0.12, -1.045, 0.87), (0.042, 0.038, 0.042), eye, 1),
        add_ico("nose", (0, -1.15, 0.71), (0.04, 0.035, 0.028), bone, 1),
    ]
    head = join_objs(head_parts, "head")
    set_origin(head, (0, -0.56, 0.76))
    parent_keep(head, root)

    # mandíbula
    jaw_parts = [
        add_cone_between("jaw_main", (0, -0.72, 0.70), (0, -1.10, 0.58), 0.10, 0.04, flesh, 5),
    ]
    for i, y in enumerate((-0.92, -0.99, -1.06)):
        jaw_parts.append(
            add_cone_between("tooth_%d" % i, (0, y, 0.64), (0, y, 0.53), 0.020, 0.004, bone, 4)
        )
    jaw = join_objs(jaw_parts, "jaw")
    set_origin(jaw, (0, -0.72, 0.70))
    parent_keep(jaw, root)

    # pernas
    for tag, hip in (
        ("leg_fl", (-0.27, -0.34, 0.62)),
        ("leg_fr", (0.27, -0.34, 0.62)),
        ("leg_bl", (-0.26, 0.30, 0.60)),
        ("leg_br", (0.26, 0.30, 0.60)),
    ):
        knee = (hip[0] * 1.15, hip[1] - 0.02, 0.31)
        foot = (hip[0] * 1.10, hip[1] + 0.02, 0.06)
        leg = make_leg(tag, hip, knee, foot, 0.07, 0.052, 0.045, hide, bone)
        parent_keep(leg, root)

    # cauda
    tail_parts = [
        add_cone_between("tail_main", (0, 0.54, 0.68), (0, 0.94, 0.76), 0.055, 0.012, hide, 5),
        add_ico("tail_tip", (0, 0.94, 0.76), (0.03, 0.03, 0.03), bone, 1),
    ]
    tail = join_objs(tail_parts, "tail")
    set_origin(tail, (0, 0.54, 0.68))
    parent_keep(tail, root)

    return root


def build_moss_wolf():
    clear_scene()
    bark = make_mat("MW_Bark", "4A4033")
    moss = make_mat("MW_Moss", "6A7F3A")
    frond = make_mat("MW_Frond", "B8D18A")
    eye = make_mat("MW_Eye", "F2C14E", "F2C14E", 6.0)

    root = root_empty("MossWolf")

    body_parts = [
        add_ico("body_chest", (0, -0.34, 0.82), (0.38, 0.36, 0.36), bark, 2),
        add_ico("body_mid", (0, 0.02, 0.80), (0.36, 0.38, 0.33), bark, 2),
        add_ico("body_hip", (0, 0.36, 0.78), (0.32, 0.30, 0.29), bark, 2),
    ]
    # tufos de musgo no dorso e ombros
    moss_parts = []
    for i, (x, y, z, s) in enumerate(
        (
            (-0.18, -0.32, 1.06, 0.16),
            (0.16, -0.20, 1.10, 0.18),
            (-0.10, 0.02, 1.12, 0.15),
            (0.20, 0.18, 1.04, 0.14),
            (-0.22, 0.28, 1.00, 0.13),
            (0.02, 0.42, 0.98, 0.12),
        )
    ):
        moss_parts.append(add_ico("moss_clump_%d" % i, (x, y, z), (s, s * 1.2, s * 0.75), moss, 1))
    # samambaias
    frond_parts = []
    for i, (x, y, z) in enumerate(((-0.16, -0.20, 1.14), (0.12, 0.08, 1.16), (-0.02, 0.34, 1.06))):
        frond_parts.append(
            add_cone_between(
                "frond_%d" % i, (x, y, z), (x * 1.8, y + 0.18, z + 0.28), 0.045, 0.005, frond, 4
            )
        )
    body_parts += moss_parts + frond_parts
    body = join_objs(body_parts, "body")
    set_origin(body, (0, 0, 0.78))
    parent_keep(body, root)

    # cabeça
    head_parts = [
        add_ico("head_main", (0, -0.86, 1.02), (0.30, 0.34, 0.27), bark, 2),
        add_cone_between("snout", (0, -1.04, 0.94), (0, -1.24, 0.84), 0.12, 0.055, bark, 5),
        add_cone_between("ear_l", (-0.17, -0.78, 1.14), (-0.23, -0.72, 1.32), 0.055, 0.005, bark, 4),
        add_cone_between("ear_r", (0.17, -0.78, 1.14), (0.23, -0.72, 1.32), 0.055, 0.005, bark, 4),
        add_ico("socket_l", (-0.16, -1.10, 1.06), (0.075, 0.05, 0.07), moss, 1),
        add_ico("socket_r", (0.16, -1.10, 1.06), (0.075, 0.05, 0.07), moss, 1),
        add_ico("eye_l", (-0.16, -1.125, 1.06), (0.046, 0.040, 0.046), eye, 1),
        add_ico("eye_r", (0.16, -1.125, 1.06), (0.046, 0.040, 0.046), eye, 1),
        add_ico("nose", (0, -1.25, 0.85), (0.04, 0.035, 0.03), moss, 1),
    ]
    head = join_objs(head_parts, "head")
    set_origin(head, (0, -0.62, 0.92))
    parent_keep(head, root)

    # mandíbula
    jaw_parts = [
        add_cone_between("jaw_main", (0, -0.80, 0.88), (0, -1.20, 0.76), 0.10, 0.04, bark, 5),
    ]
    for i, y in enumerate((-1.02, -1.10, -1.17)):
        jaw_parts.append(
            add_cone_between("tooth_%d" % i, (0, y, 0.80), (0, y, 0.70), 0.02, 0.004, eye, 4)
        )
    jaw = join_objs(jaw_parts, "jaw")
    set_origin(jaw, (0, -0.80, 0.88))
    parent_keep(jaw, root)

    # pernas
    for tag, hip in (
        ("leg_fl", (-0.30, -0.38, 0.78)),
        ("leg_fr", (0.30, -0.38, 0.78)),
        ("leg_bl", (-0.30, 0.38, 0.76)),
        ("leg_br", (0.30, 0.38, 0.76)),
    ):
        knee = (hip[0] * 1.10, hip[1] - 0.02, 0.38)
        foot = (hip[0] * 1.06, hip[1] + 0.02, 0.065)
        leg = make_leg(tag, hip, knee, foot, 0.075, 0.055, 0.045, bark, moss)
        parent_keep(leg, root)

    # cauda
    tail_parts = [
        add_cone_between("tail_main", (0, 0.62, 0.88), (0, 1.08, 0.92), 0.08, 0.015, bark, 5),
        add_ico("tail_moss", (0, 1.02, 0.94), (0.10, 0.13, 0.08), moss, 1),
    ]
    tail = join_objs(tail_parts, "tail")
    set_origin(tail, (0, 0.62, 0.88))
    parent_keep(tail, root)

    return root


def build_rabbit():
    clear_scene()
    skin = make_mat("ZR_Skin", "5A3A55")
    flesh = make_mat("ZR_Flesh", "A05A6A")
    bone = make_mat("ZR_Bone", "E0CBB0")
    eye = make_mat("ZR_Eye", "FF3B2F", "FF3B2F", 6.0)

    root = root_empty("ZombieRabbit")

    body_parts = [
        add_ico("body_main", (0, 0.02, 0.23), (0.22, 0.27, 0.20), skin, 2),
        add_ico("body_belly", (0, -0.05, 0.18), (0.20, 0.20, 0.17), flesh, 1),
        add_ico("flesh_l", (-0.18, 0.02, 0.28), (0.06, 0.10, 0.07), flesh, 1),
        add_ico("flesh_r", (0.18, 0.02, 0.28), (0.06, 0.10, 0.07), flesh, 1),
    ]
    for i, y in enumerate((-0.10, 0.04, 0.16)):
        body_parts.append(
            add_cone_between(
                "bone_spike_%d" % i, (0, y, 0.38), (0, y, 0.47), 0.022, 0.004, bone, 4
            )
        )
    body = join_objs(body_parts, "body")
    set_origin(body, (0, 0, 0.22))
    parent_keep(body, root)

    # cabeça
    head_parts = [
        add_ico("head_main", (0, -0.25, 0.36), (0.17, 0.18, 0.16), skin, 2),
        add_cone_between("snout", (0, -0.34, 0.33), (0, -0.44, 0.29), 0.07, 0.025, flesh, 5),
        add_ico("eye_l", (-0.08, -0.38, 0.39), (0.028, 0.028, 0.028), eye, 1),
        add_ico("eye_r", (0.08, -0.38, 0.39), (0.028, 0.028, 0.028), eye, 1),
        add_ico("nose", (0, -0.45, 0.30), (0.022, 0.018, 0.016), bone, 1),
    ]
    head = join_objs(head_parts, "head")
    set_origin(head, (0, -0.14, 0.32))
    parent_keep(head, root)

    # orelhas compridas, pivô na base
    for tag, x, tipx in (("ear_l", -0.07, -0.11), ("ear_r", 0.07, 0.11)):
        ear_parts = [
            add_cone_between(tag + "_outer", (x, -0.25, 0.44), (tipx, -0.18, 0.78), 0.045, 0.008, skin, 4),
            add_cone_between(tag + "_inner", (x, -0.29, 0.45), (tipx * 0.9, -0.24, 0.72), 0.025, 0.004, flesh, 4),
        ]
        ear = join_objs(ear_parts, tag)
        set_origin(ear, (x, -0.25, 0.44))
        parent_keep(ear, head)

    # pernas
    for tag, hip in (
        ("leg_fl", (-0.12, -0.12, 0.20)),
        ("leg_fr", (0.12, -0.12, 0.20)),
        ("leg_bl", (-0.12, 0.15, 0.20)),
        ("leg_br", (0.12, 0.15, 0.20)),
    ):
        knee = (hip[0] * 1.15, hip[1], 0.10)
        foot = (hip[0] * 1.12, hip[1] + 0.02, 0.03)
        leg = make_leg(tag, hip, knee, foot, 0.035, 0.028, 0.022, skin, bone)
        parent_keep(leg, root)

    # cauda
    tail_parts = [
        add_ico("tail_puff", (0, 0.30, 0.25), (0.07, 0.07, 0.07), flesh, 1),
    ]
    tail = join_objs(tail_parts, "tail")
    set_origin(tail, (0, 0.25, 0.25))
    parent_keep(tail, root)

    return root


def build_spider():
    clear_scene()
    carapace = make_mat("ZS_Carapace", "B8A88A")
    rot = make_mat("ZS_Rot", "4A3A55")
    sac = make_mat("ZS_Sac", "6A7A3A")
    eye = make_mat("ZS_Eye", "D94A2A", "D94A2A", 6.0)

    root = root_empty("ZombieSpider")

    # cefalotórax
    cephalo_parts = [
        add_ico("cephalo_main", (0, -0.12, 0.26), (0.22, 0.25, 0.16), carapace, 2),
        add_ico("cephalo_rot", (0.08, -0.04, 0.34), (0.10, 0.11, 0.05), rot, 1),
        add_ico("face_rot", (0, -0.34, 0.28), (0.16, 0.06, 0.12), rot, 1),
        add_ico("eye_1", (-0.07, -0.395, 0.31), (0.034, 0.034, 0.034), eye, 1),
        add_ico("eye_2", (0.07, -0.395, 0.31), (0.034, 0.034, 0.034), eye, 1),
        add_ico("eye_3", (-0.13, -0.375, 0.27), (0.024, 0.024, 0.024), eye, 1),
        add_ico("eye_4", (0.13, -0.375, 0.27), (0.024, 0.024, 0.024), eye, 1),
    ]
    cephalo = join_objs(cephalo_parts, "cephalothorax")
    set_origin(cephalo, (0, -0.12, 0.26))
    parent_keep(cephalo, root)

    # abdômen
    abdomen_parts = [
        add_ico("abdomen_main", (0, 0.24, 0.30), (0.28, 0.34, 0.26), carapace, 2),
        add_ico("abdomen_rot_1", (-0.10, 0.18, 0.42), (0.10, 0.12, 0.06), rot, 1),
        add_ico("abdomen_rot_2", (0.12, 0.34, 0.38), (0.09, 0.10, 0.05), rot, 1),
    ]
    abdomen = join_objs(abdomen_parts, "abdomen")
    set_origin(abdomen, (0, 0.24, 0.30))
    parent_keep(abdomen, root)

    # saco de ovos
    egg_parts = [
        add_ico("egg_sac_main", (0, 0.44, 0.22), (0.14, 0.16, 0.14), sac, 1),
    ]
    egg = join_objs(egg_parts, "egg_sac")
    set_origin(egg, (0, 0.36, 0.24))
    parent_keep(egg, abdomen)

    # 8 pernas, 4 por lado, com joelho alto e três segmentos
    spreads = (-0.12, -0.05, 0.05, 0.12)
    for side, label in ((-1.0, "l"), (1.0, "r")):
        for i in range(4):
            y = -0.24 + i * 0.16
            spread = spreads[i]
            attach = (side * 0.16, y, 0.28)
            knee = (side * 0.46, y + spread, 0.50)
            ankle = (side * 0.60, y + spread * 1.6, 0.15)
            foot = (side * 0.54, y + spread * 2.2, 0.03)
            index = i + 1 if side < 0 else i + 5
            tag = "leg_%d" % index
            parts = [
                add_cone_between(tag + "_upper", attach, knee, 0.045, 0.032, carapace, 4),
                add_cone_between(tag + "_mid", knee, ankle, 0.032, 0.022, carapace, 4),
                add_cone_between(tag + "_lower", ankle, foot, 0.022, 0.010, carapace, 4),
                add_ico(tag + "_knee", knee, (0.04, 0.04, 0.04), rot, 1),
                add_ico(tag + "_ankle", ankle, (0.03, 0.03, 0.03), rot, 1),
            ]
            leg = join_objs(parts, tag)
            set_origin(leg, attach)
            parent_keep(leg, root)

    # presas
    for tag, x in (("fang_l", -0.05), ("fang_r", 0.05)):
        fang = add_cone_between(tag, (x, -0.32, 0.22), (x, -0.34, 0.10), 0.025, 0.004, rot, 4)
        set_origin(fang, (x, -0.32, 0.22))
        parent_keep(fang, root)

    return root


# ---------------------------------------------------------------------------
# exportação
# ---------------------------------------------------------------------------

def select_tree(root):
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    for obj in root.children_recursive:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = root


def export_model(root, out_dir, model_id):
    os.makedirs(out_dir, exist_ok=True)
    blend_path = os.path.join(out_dir, model_id + ".blend")
    glb_path = os.path.join(out_dir, model_id + ".glb")

    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    select_tree(root)
    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_animations=False,
        export_cameras=False,
        export_lights=False,
    )
    return blend_path, glb_path


def verify_glb(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    tris = 0
    names = []
    mins = Vector((1e9, 1e9, 1e9))
    maxs = Vector((-1e9, -1e9, -1e9))
    for obj in bpy.context.scene.objects:
        if obj.type != "MESH":
            continue
        names.append(obj.name)
        obj.data.calc_loop_triangles()
        tris += len(obj.data.loop_triangles)
        for corner in obj.bound_box:
            world = obj.matrix_world @ Vector(corner)
            mins.x = min(mins.x, world.x)
            mins.y = min(mins.y, world.y)
            mins.z = min(mins.z, world.z)
            maxs.x = max(maxs.x, world.x)
            maxs.y = max(maxs.y, world.y)
            maxs.z = max(maxs.z, world.z)
    dims = (maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z)
    return sorted(names), tris, dims


def write_readme(out_dir, model_id, stats, root_name):
    width, length, height = stats["dims"]
    lines = [
        "# " + model_id,
        "",
        "- **Dimensões (L x C x A):** %.2f x %.2f x %.2f m" % (width, length, height),
        "- **Triângulos:** %d" % stats["tris"],
        "- **Materiais:** %s" % ", ".join(stats["materials"]),
        "- **Partes:** %s" % ", ".join(stats["parts"]),
        "- **Fonte:** `%s.blend`" % model_id,
        "- **Preview:** `preview.png` (3/4) e `preview_top.png` (topo)",
        "",
        "Gerado por `tools/blender/enemies/gerar_inimigos_zumbi.py`.",
        "",
        "Comando:",
        "```powershell",
        "& \"C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe\" --background --factory-startup --python \"tools\\blender\\enemies\\gerar_inimigos_zumbi.py\"",
        "```",
    ]
    readme_path = os.path.join(out_dir, "README.md")
    # Preserva READMEs detalhados escritos à mão (coelho/aranha) ao regenerar.
    if os.path.exists(readme_path) and os.path.getsize(readme_path) > 1000:
        return
    with open(readme_path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")


def process(model_id, builder):
    root = builder()
    root_name = root.name
    stats = model_stats(root)
    out_dir = os.path.join(ASSET_ROOT, model_id_short(model_id))
    os.makedirs(out_dir, exist_ok=True)
    render_previews(root, stats, out_dir, model_id)
    blend_path, glb_path = export_model(root, out_dir, model_id)
    names, tris, dims = verify_glb(glb_path)
    write_readme(out_dir, model_id, stats, root_name)
    print(
        "MODEL_OK %s tris=%d dims=%.2fx%.2fx%.2f parts=%d size=%d"
        % (
            model_id,
            stats["tris"],
            stats["dims"][0],
            stats["dims"][1],
            stats["dims"][2],
            len(stats["parts"]),
            os.path.getsize(glb_path),
        )
    )
    print("  GLB parts:", ", ".join(names))
    print("  GLB tris:", tris, "dims:", "%.2fx%.2fx%.2f" % dims)
    print("  files:", blend_path, glb_path)


def model_id_short(model_id):
    return {
        "zombie_hound": "hound",
        "moss_wolf": "moss_wolf",
        "zombie_rabbit": "rabbit",
        "zombie_spider": "spider",
    }[model_id]


def write_tool_readme():
    os.makedirs(TOOL_DIR, exist_ok=True)
    text = """# Gerador de inimigos zumbis

Um script gera os quatro GLBs da primeira leva. Ele reconstrói tudo do zero,
salva o `.blend` fonte, exporta o `.glb` e renderiza os previews 3/4 e topo.

```powershell
& "C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe" ^
  --background --factory-startup --python "tools\\blender\\enemies\\gerar_inimigos_zumbi.py"
```

Saída:

```
assets/enemies/zombie/hound/zombie_hound.glb
assets/enemies/zombie/moss_wolf/moss_wolf.glb
assets/enemies/zombie/rabbit/zombie_rabbit.glb
assets/enemies/zombie/spider/zombie_spider.glb
```
"""
    with open(os.path.join(TOOL_DIR, "README.md"), "w", encoding="utf-8") as handle:
        handle.write(text)


def main():
    os.makedirs(ASSET_ROOT, exist_ok=True)
    os.makedirs(TOOL_DIR, exist_ok=True)
    process("zombie_hound", build_hound)
    process("moss_wolf", build_moss_wolf)
    process("zombie_rabbit", build_rabbit)
    process("zombie_spider", build_spider)
    write_tool_readme()
    print("ALL_DONE")


if __name__ == "__main__":
    main()
