#!/usr/bin/env python3
"""
Render clean, high-contrast studio thumbnails of the OGRE defender miniatures
(red) and Command Post (metallic copper) from stl/*.stl using Blender Cycles.

Usage:
    blender --background --python reference_card/render_units.py
"""

import math
import os
import bpy
from mathutils import Vector

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STL_DIR = os.path.join(REPO_ROOT, "stl")
OUT_DIR = os.path.join(REPO_ROOT, "reference_card", "thumbnails")
os.makedirs(OUT_DIR, exist_ok=True)

# Material presets (linear RGB, metallic, roughness, coat)
MAT_RED = {
    "rgb": (0.62, 0.018, 0.018),
    "metallic": 0.14,
    "roughness": 0.34,
    "coat": 0.16,
}
MAT_COPPER = {
    "rgb": (0.84, 0.35, 0.12),
    "metallic": 0.80,
    "roughness": 0.26,
    "coat": 0.10,
}

# Unit render specs: (name, stl_file, material_preset, azimuth_deg, elevation_deg)
UNITS = [
    ("heavy_tank",   "heavy_tank.stl",   MAT_RED,    40.0, 27.0),
    ("missile_tank", "missile_tank.stl", MAT_RED,    40.0, 27.0),
    ("gev",          "gev.stl",          MAT_RED,    42.0, 29.0),
    ("howitzer",     "howitzer.stl",     MAT_RED,    40.0, 28.0),
    ("infantry_bot", "infantry_bot.stl", MAT_RED,    36.0, 24.0),
    ("command_post", "command_post.stl", MAT_COPPER, 36.0, 27.0),
]


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(scene, width=640, height=480, samples=44):
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.02
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 6
    scene.cycles.diffuse_bounces = 3
    scene.cycles.glossy_bounces = 4
    scene.cycles.transparent_max_bounces = 4

    scene.render.resolution_x = width
    scene.render.resolution_y = height
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"

    scene.view_settings.view_transform = "AgX"
    try:
        scene.view_settings.look = "AgX - Medium High Contrast"
    except Exception:
        scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.32


def setup_world(scene):
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    bg = nt.nodes.new("ShaderNodeBackground")
    bg.inputs["Color"].default_value = (0.90, 0.90, 0.92, 1.0)
    bg.inputs["Strength"].default_value = 0.60
    out = nt.nodes.new("ShaderNodeOutputWorld")
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])


def make_miniature_material(name, preset, ao_dist):
    base_rgb = preset["rgb"]
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = preset["roughness"]
    bsdf.inputs["Metallic"].default_value = preset["metallic"]
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.55
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = preset["coat"]
        bsdf.inputs["Coat Roughness"].default_value = 0.25

    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 16
    ao.inputs["Distance"].default_value = ao_dist
    ao.inputs["Color"].default_value = (*base_rgb, 1.0)

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.16
    ramp.color_ramp.elements[0].color = (0.16, 0.14, 0.14, 1.0)
    ramp.color_ramp.elements[1].position = 0.86
    ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)

    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs["Factor"].default_value = 0.85
    mix.inputs[6].default_value = (*base_rgb, 1.0)

    nt.links.new(ao.outputs["AO"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mix.inputs[7])
    nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def add_area_light(name, location, target, energy, size, color=(1.0, 1.0, 1.0)):
    ld = bpy.data.lights.new(name=name, type="AREA")
    ld.energy = energy
    ld.size = size
    ld.color = color
    obj = bpy.data.objects.new(name, ld)
    bpy.context.collection.objects.link(obj)
    obj.location = Vector(location)
    direction = Vector(target) - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    return obj


def render_unit(unit_name, stl_filename, preset, azimuth_deg, elevation_deg):
    clear_scene()
    scene = bpy.context.scene
    setup_render(scene, width=640, height=480, samples=44)
    setup_world(scene)

    stl_path = os.path.join(STL_DIR, stl_filename)
    bpy.ops.wm.stl_import(filepath=stl_path)
    obj = bpy.context.selected_objects[0]
    obj.name = unit_name

    bpy.context.view_layer.update()
    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in verts), min(v.y for v in verts), min(v.z for v in verts)))
    max_v = Vector((max(v.x for v in verts), max(v.y for v in verts), max(v.z for v in verts)))
    center_xy = Vector(((min_v.x + max_v.x) * 0.5, (min_v.y + max_v.y) * 0.5, min_v.z))
    obj.location -= center_xy
    bpy.context.view_layer.update()

    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in verts), min(v.y for v in verts), min(v.z for v in verts)))
    max_v = Vector((max(v.x for v in verts), max(v.y for v in verts), max(v.z for v in verts)))
    extents = max_v - min_v
    max_dim = max(extents.x, extents.y, extents.z)
    target = Vector((0.0, 0.0, extents.z * 0.45))

    for poly in obj.data.polygons:
        poly.use_smooth = False

    mat = make_miniature_material(f"Mat_{unit_name}", preset, ao_dist=max_dim * 0.16)
    obj.data.materials.clear()
    obj.data.materials.append(mat)

    cam_data = bpy.data.cameras.new("Camera")
    cam_data.lens = 85.0
    cam_data.sensor_width = 36.0
    cam_obj = bpy.data.objects.new("Camera", cam_data)
    bpy.context.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    az = math.radians(azimuth_deg)
    el = math.radians(elevation_deg)
    cam_dir = Vector((
        math.sin(az) * math.cos(el),
        math.cos(az) * math.cos(el),
        math.sin(el),
    )).normalized()

    cam_obj.location = target + cam_dir * 100.0
    cam_obj.rotation_euler = (-cam_dir).to_track_quat("-Z", "Y").to_euler()
    bpy.context.view_layer.update()

    aspect = scene.render.resolution_x / scene.render.resolution_y
    fov_x = cam_data.angle_x
    fov_y = 2.0 * math.atan(math.tan(fov_x * 0.5) / aspect)
    half_tan_x = math.tan(fov_x * 0.5)
    half_tan_y = math.tan(fov_y * 0.5)

    cam_right = cam_obj.matrix_world.to_3x3() @ Vector((1, 0, 0))
    cam_up = cam_obj.matrix_world.to_3x3() @ Vector((0, 1, 0))

    xs = [(v - target).dot(cam_right) for v in verts]
    ys = [(v - target).dot(cam_up) for v in verts]
    cx = 0.5 * (min(xs) + max(xs))
    cy = 0.5 * (min(ys) + max(ys))
    target = target + cam_right * cx + cam_up * cy

    fill_ratio = 0.82
    req_dist = 0.0
    for v in verts:
        rel = v - target
        vx = abs(rel.dot(cam_right))
        vy = abs(rel.dot(cam_up))
        vz = rel.dot(cam_dir)
        dx = vx / (half_tan_x * fill_ratio) + vz
        dy = vy / (half_tan_y * fill_ratio) + vz
        req_dist = max(req_dist, dx, dy)

    cam_obj.location = target + cam_dir * req_dist
    cam_obj.rotation_euler = (-cam_dir).to_track_quat("-Z", "Y").to_euler()

    s = max_dim
    key_pos = target + cam_dir * (2.6 * s) - cam_right * (1.8 * s) + Vector((0, 0, 2.2 * s))
    fill_pos = target + cam_dir * (2.2 * s) + cam_right * (2.4 * s) + Vector((0, 0, 1.0 * s))
    rim_pos = target - cam_dir * (2.2 * s) + cam_right * (0.8 * s) + Vector((0, 0, 2.5 * s))

    base_energy = (s / 25.0) ** 2
    add_area_light("KeyLight",  key_pos,  target, energy=280.0 * base_energy, size=1.8 * s, color=(1.0, 0.98, 0.95))
    add_area_light("FillLight", fill_pos, target, energy=115.0 * base_energy, size=2.4 * s, color=(0.94, 0.96, 1.0))
    add_area_light("RimLight",  rim_pos,  target, energy=200.0 * base_energy, size=1.4 * s, color=(1.0, 0.95, 0.88))

    out_path = os.path.join(OUT_DIR, f"{unit_name}.png")
    scene.render.filepath = out_path
    bpy.ops.render.render(write_still=True)
    print(f"Rendered {out_path}")


def main():
    for unit_name, stl_file, preset, az, el in UNITS:
        render_unit(unit_name, stl_file, preset, az, el)


if __name__ == "__main__":
    main()
