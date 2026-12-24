#!/usr/bin/env python3
"""
Render clean, high-contrast two-color (Gold + Gunmetal Gray) studio thumbnails
for all 14 non-OGRE miniatures in INVENTORY.md & TO_PRINT.md using Blender Cycles.

Outputs tightly cropped RGBA PNGs to reference_card/thumbnails_gold/.

Usage:
    blender --background --python reference_card/render_all_units.py
"""

import math
import os
import bpy
from mathutils import Vector

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STL_DIR = os.path.join(REPO_ROOT, "stl")
OUT_DIR = os.path.join(REPO_ROOT, "reference_card", "thumbnails_gold")
os.makedirs(OUT_DIR, exist_ok=True)

# Material presets (linear RGB, metallic, roughness, coat)
MAT_GOLD = {
    "rgb": (0.76, 0.44, 0.035),
    "metallic": 0.52,
    "roughness": 0.30,
    "coat": 0.16,
}
MAT_GRAY = {
    "rgb": (0.14, 0.16, 0.19),
    "metallic": 0.25,
    "roughness": 0.38,
    "coat": 0.12,
}

# Unit render specs:
# (unit_name, parts_list, azimuth_deg, elevation_deg)
# Each part is (stl_filename, material_preset, z_offset_mm)
UNITS = [
    ("light_tank", [
        ("light_tank_split_body.stl",   MAT_GOLD, 0.0),
        ("light_tank_split_wheels.stl", MAT_GRAY, 0.0),
    ], 40.0, 26.0),
    ("heavy_tank", [
        ("heavy_tank_split_body.stl",   MAT_GOLD, 0.0),
        ("heavy_tank_split_treads.stl", MAT_GRAY, 0.0),
    ], 40.0, 27.0),
    ("superheavy_tank", [
        ("superheavy_tank_split_body.stl",   MAT_GOLD, 0.0),
        ("superheavy_tank_split_treads.stl", MAT_GRAY, 0.0),
    ], 40.0, 27.0),
    ("missile_tank", [
        ("missile_tank_split_body.stl",   MAT_GOLD, 0.0),
        ("missile_tank_split_treads.stl", MAT_GRAY, 0.0),
    ], 40.0, 27.0),
    ("light_gev", [
        ("light_gev_split_body.stl",     MAT_GOLD, 0.0),
        ("light_gev_split_sponsons.stl", MAT_GRAY, 0.0),
    ], 42.0, 28.0),
    ("gev", [
        ("gev_split_body.stl",     MAT_GOLD, 0.0),
        ("gev_split_sponsons.stl", MAT_GRAY, 0.0),
    ], 42.0, 29.0),
    ("gev_pc", [
        ("gev_pc_split_body.stl",     MAT_GOLD, 0.0),
        ("gev_pc_split_sponsons.stl", MAT_GRAY, 0.0),
    ], 40.0, 32.0),
    ("howitzer", [
        ("howitzer_split_base.stl", MAT_GRAY, 0.0),
        ("howitzer_split_gun.stl",  MAT_GOLD, 4.2 * 0.95),
    ], 40.0, 28.0),
    ("mobile_howitzer", [
        ("mobile_howitzer_split_base.stl", MAT_GRAY, 0.0),
        ("mobile_howitzer_split_gun.stl",  MAT_GOLD, 7.4 * 0.95),
    ], 40.0, 27.0),
    ("lad", [
        ("lad_split_base.stl", MAT_GRAY, 0.0),
        ("lad_split_gun.stl",  MAT_GOLD, 3.8 * 0.95),
    ], 40.0, 28.0),
    ("laser_turret", [
        ("laser_turret_split_base.stl",    MAT_GRAY, 0.0),
        ("laser_turret_split_emitter.stl", MAT_GOLD, 7.2 * 1.254),
    ], 38.0, 26.0),
    ("infantry_cube", [
        ("infantry_cube.stl", MAT_GOLD, 0.0),
    ], 38.0, 28.0),
    ("command_post", [
        ("command_post.stl", MAT_GOLD, 0.0),
    ], 36.0, 27.0),
    ("mobile_cp", [
        ("mobile_cp_split_body.stl",   MAT_GOLD, 0.0),
        ("mobile_cp_split_treads.stl", MAT_GRAY, 0.0),
    ], 40.0, 27.0),
]


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(scene, width=640, height=440, samples=36):
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.025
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
    scene.view_settings.exposure = 0.28


def setup_world(scene):
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    bg = nt.nodes.new("ShaderNodeBackground")
    bg.inputs["Color"].default_value = (0.92, 0.92, 0.94, 1.0)
    bg.inputs["Strength"].default_value = 0.65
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
    ramp.color_ramp.elements[0].position = 0.14
    ramp.color_ramp.elements[0].color = (0.14, 0.13, 0.12, 1.0)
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


def render_unit(unit_name, parts, azimuth_deg, elevation_deg):
    clear_scene()
    scene = bpy.context.scene
    setup_render(scene, width=640, height=440, samples=36)
    setup_world(scene)

    objs = []
    for idx, (stl_filename, preset, z_off) in enumerate(parts):
        stl_path = os.path.join(STL_DIR, stl_filename)
        bpy.ops.wm.stl_import(filepath=stl_path)
        obj = bpy.context.selected_objects[0]
        obj.name = f"{unit_name}_{idx}"
        obj.location.z += z_off
        for poly in obj.data.polygons:
            poly.use_smooth = False
        objs.append((obj, preset))

    bpy.context.view_layer.update()
    all_verts = [obj.matrix_world @ v.co for obj, _ in objs for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in all_verts), min(v.y for v in all_verts), min(v.z for v in all_verts)))
    max_v = Vector((max(v.x for v in all_verts), max(v.y for v in all_verts), max(v.z for v in all_verts)))
    center_xy = Vector(((min_v.x + max_v.x) * 0.5, (min_v.y + max_v.y) * 0.5, min_v.z))
    for obj, _ in objs:
        obj.location -= center_xy
    bpy.context.view_layer.update()

    all_verts = [obj.matrix_world @ v.co for obj, _ in objs for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in all_verts), min(v.y for v in all_verts), min(v.z for v in all_verts)))
    max_v = Vector((max(v.x for v in all_verts), max(v.y for v in all_verts), max(v.z for v in all_verts)))
    extents = max_v - min_v
    max_dim = max(extents.x, extents.y, extents.z)
    target = Vector((0.0, 0.0, extents.z * 0.45))

    for idx, (obj, preset) in enumerate(objs):
        mat = make_miniature_material(f"Mat_{unit_name}_{idx}", preset, ao_dist=max_dim * 0.16)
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

    xs = [(v - target).dot(cam_right) for v in all_verts]
    ys = [(v - target).dot(cam_up) for v in all_verts]
    cx = 0.5 * (min(xs) + max(xs))
    cy = 0.5 * (min(ys) + max(ys))
    target = target + cam_right * cx + cam_up * cy

    fill_ratio = 0.88
    req_dist = 0.0
    for v in all_verts:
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
    add_area_light("KeyLight",  key_pos,  target, energy=290.0 * base_energy, size=1.8 * s, color=(1.0, 0.98, 0.95))
    add_area_light("FillLight", fill_pos, target, energy=125.0 * base_energy, size=2.4 * s, color=(0.94, 0.96, 1.0))
    add_area_light("RimLight",  rim_pos,  target, energy=210.0 * base_energy, size=1.4 * s, color=(1.0, 0.95, 0.88))

    out_path = os.path.join(OUT_DIR, f"{unit_name}.png")
    scene.render.filepath = out_path
    bpy.ops.render.render(write_still=True)
    print(f"Rendered {out_path}", flush=True)


def main():
    for unit_name, parts, az, el in UNITS:
        render_unit(unit_name, parts, az, el)


if __name__ == "__main__":
    main()
