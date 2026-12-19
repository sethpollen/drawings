#!/usr/bin/env python3
"""
Quick 10-minute FDM Fit-Test Kit for the Frog & Toad Stained-Glass Mosaic.

Prints TWO tiny parts (~10 minutes total on a 0.4 mm nozzle):
1. fit_test_01_black_tray.stl  (~70 x 30 x 4.5 mm, Black PLA):
   - Exact same 2.6 mm floor + 1.9 mm tall pocket walls (4.5 mm fence height)
     and 1.10 mm wall thickness as the full mosaic!
   - 3 pockets with exact XY clearances: 0.12 mm ("12"), 0.16 mm ("16", current design),
     and 0.20 mm ("20").
   - 4.5 mm push-out holes in the bottom of each pocket so a snug tile pops out easily.
2. fit_test_02_colored_tile.stl (~16 x 17 x 4.2 mm, any PLA — try Grayish-Brown!):
   - Organic stained-glass tile shape with both smooth curves and an inward notch
     (matching real mosaic pocket geometry).
   - Includes a live mini sample of the Option B debossed botanical clover stamp +
     pressed linen weave + smooth beveled dome so you test fit AND texture together!
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from shapely.geometry import Polygon, Point, box
import trimesh

sys.path.insert(0, str(Path(__file__).parent))
import mosaic_layout as ml
import build_3d_mosaic as b3d


def make_test_tile_polygon() -> Polygon:
    """
    Organic stained-glass test tile (~15.5 x 16.5 mm) combining:
    - Smooth convex curve (like Frog/Toad faces)
    - Tighter rounded lobe + subtle inward pinch (like hands/pajama corners)
    """
    pts = [
        (-7.0, -7.2), (-1.5, -7.8), (5.5, -7.2), (7.6, -3.0),
        (7.2, 3.0), (4.5, 7.6), (-0.8, 8.0), (-5.8, 6.2),
        (-7.4, 2.2), (-5.4, -0.5), (-7.6, -3.5),
    ]
    smooth = ml.catmull_rom_closed(pts, samples_per_seg=10)
    poly = Polygon(smooth)
    # Apply same corner smoothing as the real mosaic tiles
    poly = poly.buffer(-0.35, join_style=1).buffer(0.35, join_style=1)
    return poly


def build_fit_test():
    base = Path("/home/pollen/drawings/mosaics/frog_and_toad")
    scad_dir = base / "scad"
    fit_dir = base / "stl/fit_test"
    preview_dir = base / "preview"
    for d in (scad_dir, fit_dir, preview_dir):
        d.mkdir(parents=True, exist_ok=True)

    tile_poly = make_test_tile_polygon()
    clearances = [0.12, 0.16, 0.20]
    labels = ["12", "16", "20"]
    slot_xs = [16.5, 39.0, 61.5]
    tray_w, tray_h = 78.0, 32.0
    slot_y = 13.5

    # 1. Build Black Fit-Test Tray in OpenSCAD (2.6 mm floor + 1.9 mm walls = 4.5 mm)
    tray_rect = box(3.0, 3.0, tray_w - 3.0, tray_h - 3.0).buffer(3.0, resolution=24)

    # Pockets at exact +0.12, +0.16, +0.20 mm outward clearance around tile_poly
    from shapely.affinity import translate
    from shapely.ops import unary_union
    pockets = [
        translate(tile_poly.buffer(c, join_style=1), xoff=sx, yoff=slot_y)
        for c, sx in zip(clearances, slot_xs)
    ]
    push_holes = unary_union([Point(sx, slot_y).buffer(2.25, resolution=24) for sx in slot_xs])

    base_2d = tray_rect.difference(push_holes)
    walls_2d = tray_rect.difference(unary_union(pockets)).difference(push_holes)

    tray_scad = scad_dir / "fit_test_01_black_tray.scad"
    tray_stl = fit_dir / "fit_test_01_black_tray.stl"
    lines = [
        "// Frog & Toad Mosaic — 3-Clearance Fit-Test Tray (0.12 / 0.16 / 0.20 mm)\n",
        "// 2.6 mm floor + 1.9 mm pocket walls (exact match to mosaic fence height!)\n",
        "difference() {\n",
        "  union() {\n",
        "    linear_extrude(height=2.600) {\n",
        b3d._geom_to_scad_2d(base_2d, "      "),
        "    }\n",
        "    translate([0, 0, 2.550])\n",
        "      linear_extrude(height=1.950) {\n",
        b3d._geom_to_scad_2d(walls_2d, "        "),
        "      }\n",
        "  }\n",
    ]
    # Crisp 0.6 mm deep debossed labels ("12", "16", "20") along the top rim above each pocket
    for lbl, sx in zip(labels, slot_xs):
        lines.append(
            f'  translate([{sx:.2f}, {tray_h - 4.4:.2f}, 3.90])\n'
            f'    linear_extrude(height=0.80)\n'
            f'      text("{lbl}", size=4.6, font="DejaVu Sans:style=Bold", halign="center", valign="center", $fn=24);\n'
        )
    lines.append("}\n")
    tray_scad.write_text("".join(lines))
    tray_mesh = b3d.compile_openscad(tray_scad, tray_stl)
    assert tray_mesh.is_watertight, "Fit test tray not watertight!"
    print(f"  [Fit-Test Tray] fit_test_01_black_tray.stl: watertight={tray_mesh.is_watertight}, "
          f"size={[round(float(v),1) for v in tray_mesh.extents]} mm, vol={tray_mesh.volume/1000:.2f} cm3")

    # 2. Build Colored Test Tile (exact Option B debossed botanical clover + linen weave + smooth dome!)
    spec = ml.PieceSpec(
        piece_id="FIT_TEST_TILE",
        num=99,
        label="Fit Test Tile",
        color_key="gray_brown",
        z_order=1,
        relief_height_mm=3.9,
        texture="pajama_debossed_botanical",
        raw_poly=tile_poly,
        pocket_poly=tile_poly.buffer(0.16, join_style=1),
        tile_poly=tile_poly,
    )
    tile_mesh = b3d.build_textured_tile_mesh(spec, spacing_mm=0.25)
    # Center tile neatly at XY origin >= 0 for slicing
    tile_stl_mesh = tile_mesh.copy()
    tb = tile_stl_mesh.bounds
    tile_stl_mesh.apply_translation([-tb[0, 0], -tb[0, 1], -tb[0, 2]])
    tile_stl = fit_dir / "fit_test_02_colored_tile.stl"
    tile_stl_mesh.export(str(tile_stl))
    assert tile_stl_mesh.is_watertight, "Fit test tile not watertight!"
    print(f"  [Fit-Test Tile] fit_test_02_colored_tile.stl: watertight={tile_stl_mesh.is_watertight}, "
          f"size={[round(float(v),1) for v in tile_stl_mesh.extents]} mm, vol={tile_stl_mesh.volume/1000:.2f} cm3")

    # Verify exact clearances mathematically!
    for c, pk, lbl in zip(clearances, pockets, labels):
        sx = slot_xs[labels.index(lbl)]
        placed_tile = translate(tile_poly, xoff=sx, yoff=slot_y)
        gap = placed_tile.distance(pk.exterior)
        ov = placed_tile.difference(pk).area
        print(f"  Slot '{lbl}' (target {c:.2f} mm): measured clearance = {gap:.4f} mm, overlap = {ov:.6f} mm2")

    # 3. Export colored assembly GLB (tile seated in middle "16" slot so user can inspect!)
    def make_pla_mat(name, hex_str, roughness=0.46):
        rgba = b3d.hex_to_rgba(hex_str)
        lin = [((v / 255.0) ** 2.2) for v in rgba[:3]] + [1.0]
        return trimesh.visual.material.PBRMaterial(name=name, baseColorFactor=lin, roughnessFactor=roughness, metallicFactor=0.0)

    scene = trimesh.Scene()
    tm_vis = tray_mesh.copy()
    tm_vis.visual = trimesh.visual.TextureVisuals(material=make_pla_mat("PLA_Black", "#1A1B1E", 0.52))
    scene.add_geometry(tm_vis, node_name="FitTest_Tray", geom_name="FitTest_Tray")

    # Place tile seated in center "16" pocket (Z = 2.60 mm)
    t_vis = tile_mesh.copy()
    t_vis.apply_translation([slot_xs[1], slot_y, 2.60])
    t_vis.visual = trimesh.visual.TextureVisuals(material=make_pla_mat("PLA_GrayBrown", ml.PALETTE["gray_brown"]["hex"], 0.48))
    scene.add_geometry(t_vis, node_name="FitTest_Tile_In_16", geom_name="FitTest_Tile_In_16")

    glb_path = preview_dir / "fit_test_assembly.glb"
    scene.export(str(glb_path))
    print(f"Saved fit-test assembly GLB: {glb_path}")


if __name__ == "__main__":
    build_fit_test()
