"""Procedural rainy-window mood scene for Blender 4.x.

Run from Blender's Scripting workspace or:
    blender -b --python animation/scene_bootstrap.py

This is a starter environment, not the finished character shot. It uses only
built-in Blender primitives and materials so it can be iterated without assets.
"""
import bpy
import math
import random
from mathutils import Vector

SEED = 27
FPS = 24
DURATION_SECONDS = 5
FRAME_END = FPS * DURATION_SECONDS


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.materials, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        # Keep datablocks that are still used by objects; unused data is safe to remove.
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)


def principled_material(name, color, metallic=0.0, roughness=0.6, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def add_cube(name, location, scale, material, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(material)
    if bevel:
        mod = obj.modifiers.new("Soft edge highlights", "BEVEL")
        mod.width = bevel
        mod.segments = 3
    return obj


def point_camera(camera, target):
    direction = Vector(target) - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def build_scene():
    random.seed(SEED)
    clear_scene()
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 854
    scene.render.resolution_y = 480
    scene.render.resolution_percentage = 100
    scene.render.fps = FPS
    scene.frame_start = 1
    scene.frame_end = FRAME_END
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False

    # Midnight amber interior against a cold blue storm outside.
    wall = principled_material("Interior | deep warm charcoal", (0.075, 0.052, 0.045), roughness=0.82)
    wood = principled_material("Window frame | dark walnut", (0.12, 0.065, 0.035), roughness=0.42)
    glass = principled_material("Glass | storm blue", (0.012, 0.055, 0.12), metallic=0.18, roughness=0.2)
    amber = principled_material("Lamp | amber glow", (0.8, 0.34, 0.08), roughness=0.35, emission=(1.0, 0.24, 0.045), emission_strength=2.2)
    rain_mat = principled_material("Rain | blue silver", (0.12, 0.35, 0.62), metallic=0.15, roughness=0.25, emission=(0.08, 0.24, 0.55), emission_strength=0.45)

    # Simple room shell and a large window centered on the back wall.
    add_cube("Floor", (0, 0, -0.12), (8, 8, 0.24), wall)
    add_cube("Back wall left", (-3.45, 2.2, 2.1), (1.1, 0.25, 4.2), wall)
    add_cube("Back wall right", (3.45, 2.2, 2.1), (1.1, 0.25, 4.2), wall)
    add_cube("Wall above window", (0, 2.2, 3.75), (5.8, 0.25, 0.9), wall)
    add_cube("Wall below window", (0, 2.2, 0.35), (5.8, 0.25, 0.7), wall)
    add_cube("Window glass", (0, 2.27, 2.05), (5.7, 0.035, 2.7), glass)
    # Frame and central mullions.
    add_cube("Frame top", (0, 2.17, 3.42), (5.85, 0.16, 0.12), wood, 0.025)
    add_cube("Frame bottom", (0, 2.17, 0.68), (5.85, 0.16, 0.12), wood, 0.025)
    add_cube("Frame left", (-2.86, 2.17, 2.05), (0.12, 0.16, 2.8), wood, 0.025)
    add_cube("Frame right", (2.86, 2.17, 2.05), (0.12, 0.16, 2.8), wood, 0.025)
    add_cube("Window center vertical", (0, 2.14, 2.05), (0.065, 0.18, 2.7), wood, 0.018)
    add_cube("Window center horizontal", (0, 2.14, 2.05), (5.7, 0.18, 0.065), wood, 0.018)

    # A restrained desk silhouette anchors the foreground.
    add_cube("Desk top", (0, -0.35, 0.92), (3.2, 1.0, 0.13), wood, 0.06)
    for x in (-1.38, 1.38):
        add_cube("Desk leg", (x, -0.35, 0.44), (0.12, 0.85, 0.95), wall, 0.025)

    # Rain streaks live just beyond the glass. Animate them vertically for a looping drift.
    rain_collection = bpy.data.collections.new("RAIN | procedural streaks")
    scene.collection.children.link(rain_collection)
    for i in range(150):
        x = random.uniform(-2.72, 2.72)
        z = random.uniform(0.78, 3.30)
        length = random.uniform(0.10, 0.34)
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, 2.31, z))
        drop = bpy.context.object
        drop.name = f"Rain streak {i:03d}"
        drop.dimensions = (random.uniform(0.006, 0.014), 0.012, length)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        drop.data.materials.append(rain_mat)
        for collection in list(drop.users_collection):
            collection.objects.unlink(drop)
        rain_collection.objects.link(drop)
        drop.rotation_euler[1] = random.uniform(-0.12, 0.12)
        z0 = z
        drop.location.z = z0
        drop.keyframe_insert(data_path="location", frame=1)
        drop.location.z = z0 - 0.55
        drop.keyframe_insert(data_path="location", frame=FRAME_END + 1)
        if drop.animation_data and drop.animation_data.action:
            for fc in drop.animation_data.action.fcurves:
                for key in fc.keyframe_points:
                    key.interpolation = "LINEAR"
                fc.modifiers.new("CYCLES")

    # Warm practical light and cool storm fill.
    bpy.ops.object.light_add(type="AREA", location=(-2.3, -1.2, 2.8))
    key = bpy.context.object
    key.name = "Warm practical | amber"
    key.data.energy = 520
    key.data.color = (1.0, 0.42, 0.16)
    key.data.shape = "DISK"
    key.data.size = 3.0
    point_camera(key, (0, 1.8, 1.8))

    bpy.ops.object.light_add(type="AREA", location=(0, 3.6, 2.5))
    fill = bpy.context.object
    fill.name = "Storm fill | electric blue"
    fill.data.energy = 380
    fill.data.color = (0.12, 0.32, 1.0)
    fill.data.shape = "RECTANGLE"
    fill.data.size = 4.0
    fill.data.size_y = 2.5
    point_camera(fill, (0, -0.5, 1.5))

    # Camera frames the rainy window and a hint of the desk.
    bpy.ops.object.camera_add(location=(0.0, -7.8, 2.65))
    camera = bpy.context.object
    camera.name = "Camera | rainy window master"
    camera.data.lens = 42
    point_camera(camera, (0, 1.9, 2.0))
    scene.camera = camera

    # Low-key world and gentle compositor glow.
    world = bpy.data.worlds.new("Midnight blue world") if not bpy.data.worlds else bpy.data.worlds[0]
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.006, 0.012, 0.035, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.22
    scene.use_nodes = True
    nodes = scene.node_tree.nodes
    nodes.clear()
    render_layers = nodes.new("CompositorNodeRLayers")
    glare = nodes.new("CompositorNodeGlare")
    glare.glare_type = "FOG_GLOW"
    glare.threshold = 1.5
    glare.quality = "MEDIUM"
    composite = nodes.new("CompositorNodeComposite")
    scene.node_tree.links.new(render_layers.outputs["Image"], glare.inputs["Image"])
    scene.node_tree.links.new(glare.outputs["Image"], composite.inputs["Image"])

    # Render-friendly color management.
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.frame_set(1)
    return scene


if __name__ == "__main__":
    build_scene()
    print("Rainy-window starter scene created. Set an output path and render when ready.")
