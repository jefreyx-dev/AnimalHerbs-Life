"""Rigga e anima o javali cogumelo para o Godot (Blender 5.3, headless).

Fonte:
  malha:  boss/javali/*.glb (Meshy, malha estatica)
  rig:    animais/glTF/Bull.gltf (armadura + clipes de quadrupede)
  clipes: Idle, Walk, Gallop, Attack_Headbutt, Idle_HitReact1, Death

O script encaixa a armadura do touro no javali, cria pesos por distancia aos
ossos deformaveis (o Automatic Weights falha silenciosamente nessa malha),
reduz as texturas para 1024, salva o .blend e exporta o GLB principal e um GLB
so de animacoes.

Uso:
  blender --background --factory-startup --python tools/blender/enemies/rig_javali.py
"""

import bpy
import os
from mathutils import Vector

BULL = r"C:\Users\User\Desktop\Projeto Game AI\animais\glTF\Bull.gltf"
BOAR = r"C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\boss\javali\44e623e5c244db1d9ac5273de2ba9f95 javali.glb"

PROJECT = r"C:\Users\User\Desktop\AnimalHerbs Life"
ROOT = os.path.join(PROJECT, "assets", "enemies", "boss", "javali")
MODELS = os.path.join(ROOT, "models")
IMAGES = os.path.join(ROOT, "images")
TEXTURES = os.path.join(ROOT, "textures")
ANIMATIONS = os.path.join(ROOT, "animations")
for folder in (MODELS, IMAGES, TEXTURES, ANIMATIONS):
    os.makedirs(folder, exist_ok=True)

SCALE = 0.16
KEEP_ACTIONS = {
    "Idle": "Idle",
    "Walk": "Walk",
    "Gallop": "Run",
    "Attack_Headbutt": "Attack",
    "Idle_HitReact1": "Damage",
    "Death": "Death",
}
IMAGE_NAMES = {
    "texture_pbr_20250901": "javali_basecolor",
    "texture_pbr_20250901_normal": "javali_normal",
    "texture_pbr_20250901_metallic-texture_pbr_20250901_roughness": "javali_orm",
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


def setup_render():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.display.shading.show_shadows = True
    scene.display.shading.show_cavity = True
    scene.render.resolution_x = 768
    scene.render.resolution_y = 768
    scene.render.film_transparent = False
    if scene.world is None:
        scene.world = bpy.data.worlds.new("World")
    scene.world.color = (0.07, 0.07, 0.07)

    camera_data = bpy.data.cameras.new("PreviewCam")
    camera = bpy.data.objects.new("PreviewCam", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = 1.35
    return scene, camera


def render_view(scene, camera, path, location, target):
    camera.location = location
    camera.rotation_euler = (Vector(target) - Vector(location)).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("RENDER", path)


# --- armadura do touro ------------------------------------------------------
reset()
bpy.ops.import_scene.gltf(filepath=BULL)
armature = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
bull_meshes = [obj for obj in bpy.data.objects if obj.type == "MESH"]
cow = next(obj for obj in bull_meshes if obj.name == "Cow")
bull_min, bull_max = world_bounds(cow)
print("BULL_BOUNDS", tuple(round(v, 3) for v in bull_min), tuple(round(v, 3) for v in bull_max))
for obj in bull_meshes:
    bpy.data.objects.remove(obj, do_unlink=True)

# --- malha do javali -------------------------------------------------------
bpy.ops.import_scene.gltf(filepath=BOAR)
boar = next(obj for obj in bpy.data.objects if obj.type == "MESH")
select_only([boar], boar)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
boar_min, boar_max = world_bounds(boar)
print("BOAR_BOUNDS", tuple(round(v, 3) for v in boar_min), tuple(round(v, 3) for v in boar_max))

# --- encaixe uniforme da armadura -----------------------------------------
armature.scale = (SCALE, SCALE, SCALE)
bull_center = (bull_min + bull_max) * 0.5
boar_center = (boar_min + boar_max) * 0.5
armature.location = Vector((
    boar_center.x - bull_center.x * SCALE,
    boar_center.y - bull_center.y * SCALE,
    -bull_min.z * SCALE,
))
select_only([armature], armature)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

# As trilhas de location sao pequenas (Body e IK), mas precisam acompanhar a escala.
for action in bpy.data.actions:
    for curve in fcurves(action):
        if curve.data_path.endswith(".location"):
            for point in curve.keyframe_points:
                point.co.y *= SCALE
                point.handle_left.y *= SCALE
                point.handle_right.y *= SCALE
            curve.update()

# --- pesos manuais por distancia aos ossos deformaveis ---------------------
boar.parent = None
for modifier in list(boar.modifiers):
    if modifier.type == "ARMATURE":
        boar.modifiers.remove(modifier)
for group in list(boar.vertex_groups):
    boar.vertex_groups.remove(group)

skip_tags = ("IK", "PoleTarget", "FF")
deform_bones = [
    bone for bone in armature.data.bones
    if bone.use_deform and not any(tag in bone.name for tag in skip_tags)
]
print("DEFORM_BONES", len(deform_bones), [bone.name for bone in deform_bones])
groups = {bone.name: boar.vertex_groups.new(name=bone.name) for bone in deform_bones}
segments = [(bone.name, bone.head_local.copy(), bone.tail_local.copy()) for bone in deform_bones]

for vertex in boar.data.vertices:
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

boar.parent = armature
modifier = boar.modifiers.new("Armature", "ARMATURE")
modifier.object = armature
print("PARENT", boar.parent.name, "VGROUPS", len(boar.vertex_groups))

# --- texturas: 1024 e copia em textures/ -----------------------------------
# As imagens vem packed do GLB. Escalar + salvar grava o PNG reduzido, mas o
# exportador ainda leria os bytes packed originais (4096). Por isso as imagens
# sao trocadas por versoes carregadas do disco antes de exportar.
for image in list(bpy.data.images):
    base_name = IMAGE_NAMES.get(image.name)
    if base_name is None:
        continue
    if image.size[0] > 1024 or image.size[1] > 1024:
        image.scale(1024, 1024)
    path = os.path.join(TEXTURES, base_name + ".png")
    image.filepath_raw = path
    image.file_format = "PNG"
    image.save()
    print("TEXTURE", path, image.size[0], image.size[1])

for old_name, base_name in IMAGE_NAMES.items():
    old = bpy.data.images.get(old_name)
    if old is None:
        continue
    path = os.path.join(TEXTURES, base_name + ".png")
    colorspace = old.colorspace_settings.name
    alpha_mode = old.alpha_mode
    fresh = bpy.data.images.load(path, check_existing=False)
    fresh.name = base_name
    fresh.colorspace_settings.name = colorspace
    fresh.alpha_mode = alpha_mode
    old.user_remap(fresh)
    bpy.data.images.remove(old)
    print("RELOADED", base_name, fresh.size[0], fresh.size[1])

# --- acoes: manter so as seis e renomear -----------------------------------
armature.animation_data_create()
for action in list(bpy.data.actions):
    if action.name not in KEEP_ACTIONS:
        bpy.data.actions.remove(action)
for old_name, new_name in KEEP_ACTIONS.items():
    action = bpy.data.actions.get(old_name)
    if action is not None:
        action.name = new_name
print("ACTIONS", [action.name for action in bpy.data.actions])

# --- previews --------------------------------------------------------------
scene, camera = setup_render()
scene.render.resolution_x = 512
scene.render.resolution_y = 512
preview_dir = os.path.join(IMAGES, "previews")
os.makedirs(preview_dir, exist_ok=True)

action_preview = [
    ("Idle", 20),
    ("Walk", 7),
    ("Run", 4),
    ("Attack", 12),
    ("Damage", 8),
    ("Death", 12),
]
for action_name, frame in action_preview:
    action = bpy.data.actions.get(action_name)
    if action is None:
        print("MISSING_ACTION", action_name)
        continue
    armature.animation_data.action = action
    if hasattr(armature.animation_data, "action_slot") and action.slots:
        armature.animation_data.action_slot = action.slots[0]
    scene.frame_set(frame)
    bpy.context.view_layer.update()
    render_view(scene, camera, os.path.join(preview_dir, action_name.lower() + ".png"),
                (1.9, 2.2, 1.25), (0.0, 0.02, 0.38))

armature.animation_data.action = bpy.data.actions.get("Idle")
if hasattr(armature.animation_data, "action_slot") and armature.animation_data.action.slots:
    armature.animation_data.action_slot = armature.animation_data.action.slots[0]
scene.frame_set(20)
bpy.context.view_layer.update()
scene.render.resolution_x = 768
scene.render.resolution_y = 768
render_view(scene, camera, os.path.join(IMAGES, "javali_preview_3q.png"),
            (1.9, 2.2, 1.25), (0.0, 0.02, 0.38))
render_view(scene, camera, os.path.join(IMAGES, "javali_preview_top.png"),
            (0.0, 0.0, 3.0), (0.0, 0.02, 0.0))

# --- salvar .blend e exportar ---------------------------------------------
blend_path = os.path.join(MODELS, "javali.blend")
bpy.ops.wm.save_as_mainfile(filepath=blend_path)
print("BLEND", blend_path)

main_glb = os.path.join(MODELS, "javali.glb")
select_only([armature, boar], armature)
bpy.ops.export_scene.gltf(
    filepath=main_glb,
    export_format="GLB",
    use_selection=True,
    export_apply=False,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_yup=True,
    export_materials="EXPORT",
    export_image_format="AUTO",
)
print("GLB", main_glb)

anim_glb = os.path.join(ANIMATIONS, "javali_animations.glb")
select_only([armature], armature)
bpy.ops.export_scene.gltf(
    filepath=anim_glb,
    export_format="GLB",
    use_selection=True,
    export_apply=False,
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_yup=True,
)
print("ANIM_GLB", anim_glb)
