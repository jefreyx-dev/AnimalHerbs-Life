"""Rigga aves e o Minhocoçu com armaduras customizadas e ações do pack de animais.

As aves (galo, avestruz) usam uma armadura bípede montada a partir de ossos com
os mesmos nomes da armadura doadora (Fox/Deer), então as ações do pack são
aplicadas diretamente. O Minhocoçu usa a cadeia de espinha/cabeça do Wolf sobre
o corpo em S; a base de terra fica presa a um osso estático.

Uso:
  blender --background --factory-startup --python tools/blender/enemies/rig_aves_verme.py
"""

import bpy
import os
from mathutils import Vector

ANIMAIS = r"C:\Users\User\Desktop\Projeto Game AI\animais\glTF"
BASE_SRC = r"C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife"
PROJECT = r"C:\Users\User\Desktop\AnimalHerbs Life"

SOURCE_GALO = os.path.join(BASE_SRC, "mobs", "galo", "8fee42613824a47e65f7816672a09ae6.glb")
SOURCE_AVESTRUZ = os.path.join(BASE_SRC, "boss", "avestruz", "9c81f8061e2b101315256cf79c3fd176.glb")
WORM_FOLDER = next(os.path.join(BASE_SRC, "boss", n) for n in os.listdir(os.path.join(BASE_SRC, "boss")) if n.startswith("minhoco"))
SOURCE_WORM = os.path.join(WORM_FOLDER, [f for f in os.listdir(WORM_FOLDER) if f.lower().endswith(".glb")][0])

ACTIONS_BASIC = {
    "Idle": "Idle",
    "Walk": "Walk",
    "Gallop": "Run",
    "Attack": "Attack",
    "Idle_HitReact1": "Damage",
    "Death": "Death",
}
ACTIONS_KICK = {
    "Idle": "Idle",
    "Walk": "Walk",
    "Gallop": "Run",
    "Attack_Kick": "Attack",
    "Idle_HitReact1": "Damage",
    "Death": "Death",
}

PREVIEW_FRACTIONS = {
    "Idle": 0.30,
    "Walk": 0.30,
    "Run": 0.25,
    "Attack": 0.40,
    "Damage": 0.35,
    "Death": 0.55,
}


def mirrored(bones):
    result = []
    for name, head, tail, parent in bones:
        result.append((name, head, tail, parent))
        if name.endswith(".L"):
            rname = name[:-2] + ".R"
            rparent = parent[:-2] + ".R" if parent and parent.endswith(".L") else parent
            result.append((rname, (-head[0], head[1], head[2]), (-tail[0], tail[1], tail[2]), rparent))
    return result


def bird_bones(galo):
    if galo:
        spine = [
            ("Body", (0, 0.07, 0.30), (0, 0.07, 0.48), None),
            ("Back", (0, 0.07, 0.48), (0, 0.02, 0.56), "Body"),
            ("Torso", (0, 0.02, 0.56), (0, -0.04, 0.60), "Back"),
            ("Torso2", (0, -0.04, 0.60), (0, -0.12, 0.63), "Torso"),
            ("Torso3", (0, -0.12, 0.63), (0, -0.20, 0.66), "Torso2"),
            ("Neck1", (0, -0.20, 0.66), (0, -0.24, 0.76), "Torso3"),
            ("Neck2", (0, -0.24, 0.76), (0, -0.25, 0.86), "Neck1"),
            ("Neck3", (0, -0.25, 0.86), (0, -0.24, 0.94), "Neck2"),
            ("Head", (0, -0.24, 0.94), (0, -0.34, 0.94), "Neck3"),
            ("Tail1", (0, 0.10, 0.50), (0, 0.26, 0.55), "Back"),
            ("Tail2", (0, 0.26, 0.55), (0, 0.40, 0.57), "Tail1"),
            ("Tail3", (0, 0.40, 0.57), (0, 0.52, 0.53), "Tail2"),
            ("BackShoulder.L", (0.10, 0.07, 0.48), (0.14, 0.10, 0.43), "Back"),
            ("BackLeg.L", (0.14, 0.10, 0.43), (0.15, 0.16, 0.31), "BackShoulder.L"),
            ("BackUpperLeg.L", (0.15, 0.16, 0.31), (0.14, 0.05, 0.17), "BackLeg.L"),
            ("BackLowerLeg.L", (0.14, 0.05, 0.17), (0.14, 0.02, 0.01), "BackUpperLeg.L"),
            ("FrontShoulder.L", (0.10, -0.04, 0.60), (0.16, 0.02, 0.58), "Torso2"),
            ("FrontUpperLeg.L", (0.16, 0.02, 0.58), (0.22, 0.12, 0.54), "FrontShoulder.L"),
            ("FrontLowerLeg.L", (0.22, 0.12, 0.54), (0.24, 0.27, 0.50), "FrontUpperLeg.L"),
        ]
    else:
        spine = [
            ("Body", (0, 0.04, 0.30), (0, 0.04, 0.46), None),
            ("Back", (0, 0.04, 0.46), (0, 0.00, 0.55), "Body"),
            ("Torso", (0, 0.00, 0.55), (0, -0.06, 0.59), "Back"),
            ("Torso2", (0, -0.06, 0.59), (0, -0.11, 0.62), "Torso"),
            ("Torso3", (0, -0.11, 0.62), (0, -0.16, 0.65), "Torso2"),
            ("Neck1", (0, -0.16, 0.65), (0, -0.23, 0.77), "Torso3"),
            ("Neck2", (0, -0.23, 0.77), (0, -0.29, 0.88), "Neck1"),
            ("Neck3", (0, -0.29, 0.88), (0, -0.31, 0.95), "Neck2"),
            ("Head", (0, -0.31, 0.95), (0, -0.43, 0.95), "Neck3"),
            ("Tail1", (0, 0.08, 0.48), (0, 0.22, 0.57), "Back"),
            ("Tail2", (0, 0.22, 0.57), (0, 0.34, 0.63), "Tail1"),
            ("Tail3", (0, 0.34, 0.63), (0, 0.44, 0.60), "Tail2"),
            ("BackShoulder.L", (0.09, 0.04, 0.46), (0.11, 0.07, 0.41), "Back"),
            ("BackLeg.L", (0.11, 0.07, 0.41), (0.11, 0.13, 0.31), "BackShoulder.L"),
            ("BackUpperLeg.L", (0.11, 0.13, 0.31), (0.11, 0.03, 0.16), "BackLeg.L"),
            ("BackLowerLeg.L", (0.11, 0.03, 0.16), (0.105, 0.00, 0.01), "BackUpperLeg.L"),
            ("FrontShoulder.L", (0.10, -0.03, 0.57), (0.15, 0.03, 0.56), "Torso2"),
            ("FrontUpperLeg.L", (0.15, 0.03, 0.56), (0.20, 0.14, 0.54), "FrontShoulder.L"),
            ("FrontLowerLeg.L", (0.20, 0.14, 0.54), (0.22, 0.28, 0.50), "FrontUpperLeg.L"),
        ]
    return mirrored(spine)


WORM_BONES = [
    ("Base", (0, 0, 0.00), (0, 0, 0.20), None),
    ("Body", (0, 0.02, 0.18), (0, 0.12, 0.33), None),
    ("Back", (0, 0.12, 0.33), (0, 0.22, 0.47), "Body"),
    ("Torso", (0, 0.22, 0.47), (0, 0.26, 0.60), "Back"),
    ("Torso2", (0, 0.26, 0.60), (0, 0.20, 0.71), "Torso"),
    ("Torso3", (0, 0.20, 0.71), (0, 0.08, 0.79), "Torso2"),
    ("Neck1", (0, 0.08, 0.79), (0, -0.05, 0.84), "Torso3"),
    ("Neck2", (0, -0.05, 0.84), (0, -0.18, 0.87), "Neck1"),
    ("Neck3", (0, -0.18, 0.87), (0, -0.29, 0.86), "Neck2"),
    ("Head", (0, -0.29, 0.86), (0, -0.38, 0.84), "Neck3"),
    ("Jaw", (0, -0.30, 0.78), (0, -0.42, 0.74), "Head"),
]

SPECS = [
    {
        "id": "galo",
        "folder": "assets/enemies/mobs/galo",
        "source": SOURCE_GALO,
        "rig": "Fox",
        "bones": bird_bones(True),
        "actions": ACTIONS_BASIC,
        "fit": 0.98,
        "worm": False,
    },
    {
        "id": "avestruz",
        "folder": "assets/enemies/boss/avestruz",
        "source": SOURCE_AVESTRUZ,
        "rig": "Deer",
        "bones": bird_bones(False),
        "actions": ACTIONS_KICK,
        "fit": 0.98,
        "worm": False,
    },
    {
        "id": "minhocucu",
        "folder": "assets/enemies/boss/minhocucu",
        "source": SOURCE_WORM,
        "rig": "Wolf",
        "bones": WORM_BONES,
        "actions": ACTIONS_BASIC,
        "fit": 0.98,
        "worm": True,
    },
]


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


def process(spec):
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

    # --- doador: medidas, rolls e ações ------------------------------------
    reset()
    bpy.ops.import_scene.gltf(filepath=os.path.join(ANIMAIS, spec["rig"] + ".gltf"))
    donor_arm = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    donor_mesh = next(obj for obj in bpy.data.objects
                      if obj.type == "MESH" and any(m.type == "ARMATURE" for m in obj.modifiers))
    rig_min, rig_max = world_bounds(donor_mesh)
    rig_height = rig_max.z - rig_min.z
    select_only([donor_arm], donor_arm)
    bpy.ops.object.mode_set(mode="EDIT")
    rolls = {bone.name: bone.roll for bone in donor_arm.data.edit_bones}
    bpy.ops.object.mode_set(mode="OBJECT")
    keep = spec["actions"]
    for action in list(bpy.data.actions):
        if action.name not in keep:
            bpy.data.actions.remove(action)
        else:
            action.use_fake_user = True
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)

    # --- malha --------------------------------------------------------------
    bpy.ops.import_scene.gltf(filepath=spec["source"])
    mesh = next(obj for obj in bpy.data.objects if obj.type == "MESH")
    select_only([mesh], mesh)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    mesh_min, mesh_max = world_bounds(mesh)
    size = mesh_max - mesh_min
    center = (mesh_min + mesh_max) * 0.5
    extent = max(size)
    fit_scale = (size.z / rig_height) * spec["fit"]
    print("MODEL", model_id, "bounds", tuple(round(v, 3) for v in mesh_min),
          tuple(round(v, 3) for v in mesh_max), "fit_scale", round(fit_scale, 4))

    # --- armadura customizada ---------------------------------------------
    arm_data = bpy.data.armatures.new("AnimalArmature")
    armature = bpy.data.objects.new("AnimalArmature", arm_data)
    bpy.context.scene.collection.objects.link(armature)
    bpy.context.view_layer.objects.active = armature
    armature.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    edit_bones = arm_data.edit_bones
    for bone in list(edit_bones):
        edit_bones.remove(bone)
    for name, head, tail, parent in spec["bones"]:
        bone = edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        bone.roll = rolls.get(name, 0.0)
        bone.use_deform = True
        if parent:
            bone.parent = edit_bones[parent]
            bone.use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    deformed = [bone.name for bone in arm_data.bones]

    # --- pesos --------------------------------------------------------------
    for group in list(mesh.vertex_groups):
        mesh.vertex_groups.remove(group)
    groups = {name: mesh.vertex_groups.new(name=name) for name in deformed}
    segments = []
    for name in deformed:
        bone = arm_data.bones[name]
        segments.append((name, bone.head_local.copy(), bone.tail_local.copy()))

    chain_bones = [name for name in deformed if name not in ("Base", "Jaw")]
    chain_segments = [s for s in segments if s[0] in chain_bones]
    for vertex in mesh.data.vertices:
        point = vertex.co
        if spec["worm"]:
            radial = (point.x ** 2 + point.y ** 2) ** 0.5
            if point.z < 0.205 or (point.z < 0.29 and radial > 0.225):
                groups["Base"].add([vertex.index], 1.0, "REPLACE")
                continue
            candidates = chain_segments
            if point.z > 0.66 and point.y < -0.25:
                candidates = [s for s in segments if s[0] in chain_bones + ["Jaw"]]
        else:
            candidates = segments

        scored = []
        for name, head, tail in candidates:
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

    # --- texturas 1024 ------------------------------------------------------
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
        print("TEXTURE", path, image.size[0], image.size[1])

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

    # --- ações --------------------------------------------------------------
    armature.animation_data_create()
    for old_name, new_name in spec["actions"].items():
        action = bpy.data.actions.get(old_name)
        if action is None:
            print("MISSING_ACTION", model_id, old_name)
            continue
        action.name = new_name
        for curve in fcurves(action):
            if curve.data_path.endswith(".location"):
                for point in curve.keyframe_points:
                    point.co.y *= fit_scale
                    point.handle_left.y *= fit_scale
                    point.handle_right.y *= fit_scale
                curve.update()
    print("ACTIONS", model_id, sorted(action.name for action in bpy.data.actions))

    # --- previews -----------------------------------------------------------
    scene, camera = setup_render(extent, center)
    scene.render.resolution_x = 512
    scene.render.resolution_y = 512
    preview_dir = os.path.join(images, "previews")
    os.makedirs(preview_dir, exist_ok=True)
    cam_dir = Vector((2.2, 2.7, 1.25))
    for action_name, fraction in PREVIEW_FRACTIONS.items():
        action = bpy.data.actions.get(action_name)
        if action is None:
            continue
        armature.animation_data.action = action
        if hasattr(armature.animation_data, "action_slot") and action.slots:
            armature.animation_data.action_slot = action.slots[0]
        f0, f1 = action.frame_range
        scene.frame_set(int(round(f0 + (f1 - f0) * fraction)))
        bpy.context.view_layer.update()
        render_view(scene, camera, os.path.join(preview_dir, action_name.lower() + ".png"),
                    center + cam_dir * extent, center)

    armature.animation_data.action = bpy.data.actions.get("Idle")
    if hasattr(armature.animation_data, "action_slot") and armature.animation_data.action.slots:
        armature.animation_data.action_slot = armature.animation_data.action.slots[0]
    idle = armature.animation_data.action
    scene.frame_set(int(round(idle.frame_range[0] + (idle.frame_range[1] - idle.frame_range[0]) * 0.3)))
    bpy.context.view_layer.update()
    scene.render.resolution_x = 768
    scene.render.resolution_y = 768
    render_view(scene, camera, os.path.join(images, model_id + "_preview_3q.png"),
                center + cam_dir * extent, center)
    render_view(scene, camera, os.path.join(images, model_id + "_preview_top.png"),
                center + Vector((0.0, 0.001, 1.0)) * extent * 3.0, center)
    bpy.data.objects.remove(camera, do_unlink=True)

    # --- salvar e exportar --------------------------------------------------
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
    print("DONE", model_id, "bones", len(deformed), "scale", round(fit_scale, 4))


for spec in SPECS:
    try:
        process(spec)
    except Exception as exc:
        import traceback
        print("FAILED", spec["id"], exc)
        traceback.print_exc()
