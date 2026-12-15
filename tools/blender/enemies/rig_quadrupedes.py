"""Rigga e anima os quadrúpedes estáticos (Meshy) com as armaduras do pack de animais.

Cada modelo tem sua própria pasta em assets/enemies/{mobs,boss}/<id>/ com
models/, textures/, images/ e animations/. O script encaixa a armadura do rig
fonte pela altura, cria pesos por distância aos ossos deformáveis, reduz as
texturas para 1024, renomeia os clipes para Idle/Walk/Run/Attack/Damage/Death
e exporta GLB + blend + previews.

Uso:
  blender --background --factory-startup --python tools/blender/enemies/rig_quadrupedes.py
"""

import bpy
import os
from mathutils import Vector

BASE_SRC = r"C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife"
ANIMAIS = r"C:\Users\User\Desktop\Projeto Game AI\animais\glTF"
PROJECT = r"C:\Users\User\Desktop\AnimalHerbs Life"

SPECS = [
    {
        "id": "cao_raivoso",
        "folder": "assets/enemies/mobs/cao_raivoso",
        "source": os.path.join(BASE_SRC, "mobs", "cao raivoso", "cao raivoso.glb"),
        "rig": "Wolf",
        "fit": 0.98,
        "actions": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Run",
                    "Attack": "Attack", "Idle_HitReact1": "Damage", "Death": "Death"},
    },
    {
        "id": "rato",
        "folder": "assets/enemies/mobs/rato",
        "source": os.path.join(BASE_SRC, "mobs", "rato", "a5018f34abe9230814992dbfef0a0b3e.glb"),
        "rig": "Fox",
        "fit": 0.98,
        "actions": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Run",
                    "Attack": "Attack", "Idle_HitReact1": "Damage", "Death": "Death"},
    },
    {
        "id": "cervo",
        "folder": "assets/enemies/boss/cervo",
        "source": os.path.join(BASE_SRC, "boss", "cervo", "bce7c948557eb3bbeec83f4f892cfb63.glb"),
        "rig": "Deer",
        "fit": 0.98,
        "actions": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Run",
                    "Attack_Headbutt": "Attack", "Idle_HitReact1": "Damage", "Death": "Death"},
    },
    {
        "id": "iena",
        "folder": "assets/enemies/boss/iena",
        "source": os.path.join(BASE_SRC, "boss", "iena", "207592dafc115aab1315920a3d0e80e8.glb"),
        "rig": "Wolf",
        "fit": 0.98,
        "actions": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Run",
                    "Attack": "Attack", "Idle_HitReact1": "Damage", "Death": "Death"},
    },
    {
        "id": "elefante",
        "folder": "assets/enemies/boss/elefante",
        "source": os.path.join(BASE_SRC, "boss", "elefante", "3071facc243d78ac7a4e105baedb4e64.glb"),
        "rig": "Bull",
        "fit": 0.97,
        "actions": {"Idle": "Idle", "Walk": "Walk", "Gallop": "Run",
                    "Attack_Headbutt": "Attack", "Idle_HitReact1": "Damage", "Death": "Death"},
    },
]

PREVIEW_FRACTIONS = {
    "Idle": 0.30,
    "Walk": 0.30,
    "Run": 0.25,
    "Attack": 0.40,
    "Damage": 0.35,
    "Death": 0.55,
}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def world_bounds(obj):
    mins = Vector((1e9, 1e9, 1e9))
    maxs = Vector((-1e9, -1e9, -1e9))
    for corner in obj.bound_box:
        point = obj.matrix_world @ Vector(corner)
        for i in range(3):
            mins[i] = min(mins[i], point[i])
            maxs[i] = max(maxs[i], point[i])
    return mins, maxs


def fcurves(action):
    if hasattr(action, "fcurves"):
        return list(action.fcurves)
    result = []
    for layer in action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                result.extend(bag.fcurves)
    return result


def select_only(objects, active=None):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    if active is not None:
        bpy.context.view_layer.objects.active = active


def setup_render(extent, center):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.display.shading.show_shadows = True
    scene.display.shading.show_cavity = True
    scene.render.film_transparent = False
    if scene.world is None:
        scene.world = bpy.data.worlds.new("World")
    scene.world.color = (0.07, 0.07, 0.07)

    camera_data = bpy.data.cameras.new("PreviewCam")
    camera = bpy.data.objects.new("PreviewCam", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = extent * 1.55
    return scene, camera


def render_view(scene, camera, path, location, target):
    camera.location = location
    camera.rotation_euler = (Vector(target) - Vector(location)).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def process(spec, previews=True):
    model_id = spec["id"]
    root = os.path.join(PROJECT, *spec["folder"].split("/"))
    models = os.path.join(root, "models")
    images = os.path.join(root, "images")
    textures = os.path.join(root, "textures")
    animations = os.path.join(root, "animations")
    for folder in (models, images, textures, animations):
        os.makedirs(folder, exist_ok=True)

    image_names = {
        "texture_pbr_20250901": model_id + "_basecolor",
        "texture_pbr_20250901_normal": model_id + "_normal",
        "texture_pbr_20250901_metallic-texture_pbr_20250901_roughness": model_id + "_orm",
    }

    # --- rig fonte ---------------------------------------------------------
    reset()
    bpy.ops.import_scene.gltf(filepath=os.path.join(ANIMAIS, spec["rig"] + ".gltf"))
    armature = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    rig_meshes = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    animal = next(obj for obj in rig_meshes if any(m.type == "ARMATURE" for m in obj.modifiers))
    rig_min, rig_max = world_bounds(animal)
    for obj in rig_meshes:
        bpy.data.objects.remove(obj, do_unlink=True)

    # --- malha estática ----------------------------------------------------
    bpy.ops.import_scene.gltf(filepath=spec["source"])
    mesh = next(obj for obj in bpy.data.objects if obj.type == "MESH")
    select_only([mesh], mesh)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    mesh_min, mesh_max = world_bounds(mesh)

    scale = ((mesh_max.z - mesh_min.z) / (rig_max.z - rig_min.z)) * spec["fit"]
    armature.scale = (scale, scale, scale)
    rig_center = (rig_min + rig_max) * 0.5
    mesh_center = (mesh_min + mesh_max) * 0.5
    armature.location = Vector((
        mesh_center.x - rig_center.x * scale,
        mesh_center.y - rig_center.y * scale,
        -rig_min.z * scale,
    ))
    select_only([armature], armature)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    for action in bpy.data.actions:
        for curve in fcurves(action):
            if curve.data_path.endswith(".location"):
                for point in curve.keyframe_points:
                    point.co.y *= scale
                    point.handle_left.y *= scale
                    point.handle_right.y *= scale
                curve.update()

    # --- pesos por distância ----------------------------------------------
    mesh.parent = None
    for modifier in list(mesh.modifiers):
        if modifier.type == "ARMATURE":
            mesh.modifiers.remove(modifier)
    for group in list(mesh.vertex_groups):
        mesh.vertex_groups.remove(group)

    skip_tags = ("IK", "PoleTarget", "FF")
    deform_bones = [
        bone for bone in armature.data.bones
        if bone.use_deform and not any(tag in bone.name for tag in skip_tags)
    ]
    groups = {bone.name: mesh.vertex_groups.new(name=bone.name) for bone in deform_bones}
    segments = [(bone.name, bone.head_local.copy(), bone.tail_local.copy()) for bone in deform_bones]

    for vertex in mesh.data.vertices:
        point = vertex.co
        scored = []
        for name, head, tail in segments:
            segment = tail - head
            length_sq = segment.length_squared
            t = 0.0 if length_sq < 1e-9 else max(0.0, min(1.0, (point - head).dot(segment) / length_sq))
            closest = head + segment * t
            scored.append(((point - closest).length, name))
        scored.sort(key=lambda item: item[0])
        best = scored[:3]
        nearest = best[0][0]
        kept = [(distance, name) for distance, name in best if distance <= nearest * 2.2 + 0.02]
        total = 0.0
        weighted = []
        for distance, name in kept:
            weight = 1.0 / max(distance, 0.015) ** 3
            weighted.append((name, weight))
            total += weight
        for name, weight in weighted:
            groups[name].add([vertex.index], weight / total, "REPLACE")

    mesh.parent = armature
    modifier = mesh.modifiers.new("Armature", "ARMATURE")
    modifier.object = armature

    # --- texturas 1024 -----------------------------------------------------
    for image in list(bpy.data.images):
        base_name = image_names.get(image.name)
        if base_name is None:
            continue
        if image.size[0] > 1024 or image.size[1] > 1024:
            image.scale(1024, 1024)
        path = os.path.join(textures, base_name + ".png")
        image.filepath_raw = path
        image.file_format = "PNG"
        image.save()

    for old_name, base_name in image_names.items():
        old = bpy.data.images.get(old_name)
        if old is None:
            continue
        path = os.path.join(textures, base_name + ".png")
        colorspace = old.colorspace_settings.name
        alpha_mode = old.alpha_mode
        fresh = bpy.data.images.load(path, check_existing=False)
        fresh.name = base_name
        fresh.colorspace_settings.name = colorspace
        fresh.alpha_mode = alpha_mode
        old.user_remap(fresh)
        bpy.data.images.remove(old)

    # --- ações -------------------------------------------------------------
    armature.animation_data_create()
    keep = spec["actions"]
    for action in list(bpy.data.actions):
        if action.name not in keep:
            bpy.data.actions.remove(action)
    for old_name in keep:
        action = bpy.data.actions.get(old_name)
        if action is not None:
            action.name = keep[old_name]

    size = mesh_max - mesh_min
    center = (mesh_min + mesh_max) * 0.5
    extent = max(size)

    # --- previews ----------------------------------------------------------
    scene, camera = setup_render(extent, center)
    if previews:
        scene.render.resolution_x = 512
        scene.render.resolution_y = 512
        preview_dir = os.path.join(images, "previews")
        os.makedirs(preview_dir, exist_ok=True)
        cam_dir = Vector((2.2, 2.7, 1.25))
        for action_name, fraction in PREVIEW_FRACTIONS.items():
            action = bpy.data.actions.get(action_name)
            if action is None:
                print("MISSING_ACTION", model_id, action_name)
                continue
            armature.animation_data.action = action
            if hasattr(armature.animation_data, "action_slot") and action.slots:
                armature.animation_data.action_slot = action.slots[0]
            f0, f1 = action.frame_range
            scene.frame_set(int(round(f0 + (f1 - f0) * fraction)))
            bpy.context.view_layer.update()
            render_view(scene, camera, os.path.join(preview_dir, action_name.lower() + ".png"),
                        center + cam_dir * extent, center)
        scene.render.resolution_x = 768
        scene.render.resolution_y = 768
        armature.animation_data.action = bpy.data.actions.get("Idle")
        if hasattr(armature.animation_data, "action_slot") and armature.animation_data.action.slots:
            armature.animation_data.action_slot = armature.animation_data.action.slots[0]
        scene.frame_set(int(round(armature.animation_data.action.frame_range[0] +
                                   (armature.animation_data.action.frame_range[1] -
                                    armature.animation_data.action.frame_range[0]) * 0.3)))
        bpy.context.view_layer.update()
        render_view(scene, camera, os.path.join(images, model_id + "_preview_3q.png"),
                    center + cam_dir * extent, center)
        render_view(scene, camera, os.path.join(images, model_id + "_preview_top.png"),
                    center + Vector((0.0, 0.001, 1.0)) * extent * 3.0, center)
        # A câmera de preview não vai para o .blend/GLB.
        bpy.data.objects.remove(camera, do_unlink=True)

    # --- salvar e exportar -------------------------------------------------
    blend_path = os.path.join(models, model_id + ".blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)

    main_glb = os.path.join(models, model_id + ".glb")
    select_only([armature, mesh], armature)
    bpy.ops.export_scene.gltf(
        filepath=main_glb, export_format="GLB", use_selection=True, export_apply=False,
        export_animations=True, export_animation_mode="ACTIONS", export_yup=True,
        export_materials="EXPORT", export_image_format="AUTO",
    )

    anim_glb = os.path.join(animations, model_id + "_animations.glb")
    select_only([armature], armature)
    bpy.ops.export_scene.gltf(
        filepath=anim_glb, export_format="GLB", use_selection=True, export_apply=False,
        export_animations=True, export_animation_mode="ACTIONS", export_yup=True,
    )
    print("DONE", model_id, "scale", round(scale, 4),
          "size", tuple(round(v, 3) for v in size),
          "actions", sorted(a.name for a in bpy.data.actions))


for spec in SPECS:
    try:
        process(spec)
    except Exception as exc:
        import traceback
        print("FAILED", spec["id"], exc)
        traceback.print_exc()
