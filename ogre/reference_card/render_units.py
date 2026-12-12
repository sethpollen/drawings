#!/usr/bin/env python3
"""
Render clean, high-contrast studio thumbnails of the 3D-printed OGRE miniatures
from stl/*.stl using Blender Cycles for the printable reference card.

Usage:
    blender --background --python reference_card/render_units.py
"""

import math
import os
import sys
import bpy
from mathutils import Vector

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STL_DIR = os.path.join(REPO_ROOT, "stl")
OUT_DIR = os.path.join(REPO_ROOT, "reference_card", "thumbnails")
os.makedirs(OUT_DIR, exist_ok=True)

# Unit render specs: (name, stl_file, linear_base_rgb, azimuth_deg, elevation_deg)
# Azimuth > 0 places camera in +X/+Y quadrant so the +Y nose points cleanly right-forward.
UNITS = [
    ("ogre",         "ogre.stl",         (0.72, 0.085, 0.075), 34.0, 22.0),
    ("heavy_tank",   "heavy_tank.stl",   (0.08, 0.27, 0.62),   40.0, 27.0),
    ("missile_tank", "missile_tank.stl", (0.08, 0.27, 0.62),   40.0, 27.0),
    ("gev",          "gev.stl",          (0.08, 0.27, 0.62),   42.0, 29.0),
    ("howitzer",     "howitzer.stl",     (0.08, 0.27, 0.62),   40.0, 28.0),
    ("infantry_bot", "infantry_bot.stl", (0.08, 0.27, 0.62),   36.0, 24.0),
    ("command_post", "command_post.stl", (0.10, 0.31, 0.68),   36.0, 27.0),
]


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(scene, width=640, height=480, samples=40):
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.02
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 6
    scene.cycles.diffuse_bounces = 3
    scene.cycles.glossy_bounces = 3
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
    scene.view_settings.exposure = 0.55


def setup_world(scene):
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    bg = nt.nodes.new("ShaderNodeBackground")
    bg.inputs["Color"].default_value = (0.85, 0.88, 0.94, 1.0)
    bg.inputs["Strength"].default_value = 0.55
    out = nt.nodes.new("ShaderNodeOutputWorld")
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])


def make_miniature_material(name, base_rgb, ao_dist):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.38
    bsdf.inputs["Metallic"].default_value = 0.12
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.55
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = 0.12
        bsdf.inputs["Coat Roughness"].default_value = 0.25

    # Ambient occlusion crevice shading makes chunky PLA facets pop sharply at small print sizes
    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 16
    ao.inputs["Distance"].default_value = ao_dist
    ao.inputs["Color"].default_value = (*base_rgb, 1.0)

    # Darken crevices cleanly using a color mix between dark-tinted base and bright base
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.18
    ramp.color_ramp.elements[0].color = (0.14, 0.14, 0.16, 1.0)
    ramp.color_ramp.elements[1].position = 0.88
    ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)

    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs["Factor"].default_value = 0.88
    mix.inputs[6].default_value = (*base_rgb, 1.0)  # A

    nt.links.new(ao.outputs["AO"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mix.inputs[7])  # B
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


def add_shadow_catcher(size, z=0.0):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0.0, 0.0, z))
    plane = bpy.context.active_object
    plane.name = "ShadowCatcher"
    plane.is_shadow_catcher = True
    return plane


def render_unit(unit_name, stl_filename, base_rgb, azimuth_deg, elevation_deg):
    clear_scene()
    scene = bpy.context.scene
    setup_render(scene, width=640, height=480, samples=40)
    setup_world(scene)

    stl_path = os.path.join(STL_DIR, stl_filename)
    bpy.ops.wm.stl_import(filepath=stl_path)
    obj = bpy.context.selected_objects[0]
    obj.name = unit_name

    # Compute world-space bounds & center X/Y with Z resting at 0
    bpy.context.view_layer.update()
    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in verts), min(v.y for v in verts), min(v.z for v in verts)))
    max_v = Vector((max(v.x for v in verts), max(v.y for v in verts), max(v.z for v in verts)))
    center_xy = Vector(((min_v.x + max_v.x) * 0.5, (min_v.y + max_v.y) * 0.5, min_v.z))
    obj.location -= center_xy
    bpy.context.view_layer.update()

    # Recompute centered bounds
    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    min_v = Vector((min(v.x for v in verts), min(v.y for v in verts), min(v.z for v in verts)))
    max_v = Vector((max(v.x for v in verts), max(v.y for v in verts), max(v.z for v in verts)))
    extents = max_v - min_v
    max_dim = max(extents.x, extents.y, extents.z)
    target = Vector((0.0, 0.0, extents.z * 0.45))

    # Flat shading keeps crisp machined bevels & chunky armor facets razor sharp
    for poly in obj.data.polygons:
        poly.use_smooth = False

    mat = make_miniature_material(f"Mat_{unit_name}", base_rgb, ao_dist=max_dim * 0.16)
    obj.data.materials.clear()
    obj.data.materials.append(mat)

    # Pure crisp transparent background (no grainy shadow catcher) for print clarity

    # Camera setup: crisp 85mm telephoto for miniature tabletop look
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

    # Exact vertex projection framing so every unit fills ~80% of frame consistently
    # Place camera temporarily at unit distance to get basis vectors
    cam_obj.location = target + cam_dir * 100.0
    cam_obj.rotation_euler = (-cam_dir).to_track_quat("-Z", "Y").to_euler()
    bpy.context.view_layer.update()

    cam_mat_inv = cam_obj.matrix_world.inverted()
    # In camera space: X right, Y up, -Z forward
    aspect = scene.render.resolution_x / scene.render.resolution_y
    fov_x = cam_data.angle_x
    fov_y = 2.0 * math.atan(math.tan(fov_x * 0.5) / aspect)
    half_tan_x = math.tan(fov_x * 0.5)
    half_tan_y = math.tan(fov_y * 0.5)

    # Project all vertices relative to target along camera right/up/forward
    cam_right = cam_obj.matrix_world.to_3x3() @ Vector((1, 0, 0))
    cam_up = cam_obj.matrix_world.to_3x3() @ Vector((0, 1, 0))

    # Center target in screen space
    xs = [(v - target).dot(cam_right) for v in verts]
    ys = [(v - target).dot(cam_up) for v in verts]
    zs = [(v - target).dot(cam_dir) for v in verts]  # positive toward camera

    cx = 0.5 * (min(xs) + max(xs))
    cy = 0.5 * (min(ys) + max(ys))
    target = target + cam_right * cx + cam_up * cy

    # Compute minimum distance so every vertex fits inside fill_ratio of screen
    fill_ratio = 0.80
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

    # Studio 3-point lighting scaled to model size
    s = max_dim
    # Energy scales with distance^2
    key_pos = target + cam_dir * (2.6 * s) - cam_right * (1.8 * s) + Vector((0, 0, 2.2 * s))
    fill_pos = target + cam_dir * (2.2 * s) + cam_right * (2.4 * s) + Vector((0, 0, 1.0 * s))
    rim_pos = target - cam_dir * (2.2 * s) + cam_right * (0.8 * s) + Vector((0, 0, 2.5 * s))

    base_energy = (s / 25.0) ** 2
    add_area_light("KeyLight",  key_pos,  target, energy=260.0 * base_energy, size=1.8 * s, color=(1.0, 0.98, 0.95))
    add_area_light("FillLight", fill_pos, target, energy=95.0  * base_energy, size=2.4 * s, color=(0.86, 0.93, 1.0))
    add_area_light("RimLight",  rim_pos,  target, energy=170.0 * base_energy, size=1.4 * s, color=(1.0, 0.95, 0.88))

    out_path = os.path.join(OUT_DIR, f"{unit_name}.png")
    scene.render.filepath = out_path
    bpy.ops.render.render(write_still=True)
    print(f"Rendered {out_path}")


def main():
    for unit_name, stl_file, rgb, az, el in UNITS:
        render_unit(unit_name, stl_file, rgb, az, el)


if __name__ == "__main__":
    main()
