#!/usr/bin/env python3
"""
Generate precision 1.00 mm thick glue-in LEGO stud plates for:
  1. Front Wall Walk + Gatehouse Top Deck (single T-shaped plate, 58 studs)
  2. Front Turret Access Stair Steps 4b (symmetric single-step plate, 3 studs — print 4x)

All stud coordinates, heights, chamfers, and clearances match castle_sculptor.cpp
and generate_turret_plates.py exactly.
"""

import argparse
import os
from collections import Counter

import numpy as np
import trimesh
from shapely.geometry import Polygon, box
from shapely.ops import unary_union

from generate_turret_plates import (
    LEGO_PITCH,
    build_conformal_plate_mesh,
)

# Exact constants from CastleSpec in castle_sculptor.cpp
Z_WALL_DECK = 75.0
Z_STAIR_4B = (83.67, 92.33)

WALL_WALK_OUT_Y0 = -99.9    # inner face of front curtain parapet
WALL_WALK_IN_Y0 = -74.0     # open courtyard edge of front walk & 4b stairs
STAIR_4B_X0 = 57.5          # first 4b stair riser |x|
STAIR_4B_TREAD = 8.5        # 8.50 mm tread width (|x| = 57.5 -> 66.0 -> 74.5)

GH_WALK_HALF_X = 32.9       # inner face of gatehouse side parapets
GH_WALK_Y_MIN = -113.9      # inner face of gatehouse front parapet


def build_front_walk_polygon(wall_clear: float, edge_inset: float) -> tuple[Polygon, tuple[float, float]]:
    """
    Build the T-shaped 2D outline of the Front Wall Walk + Gatehouse Top Deck,
    centered nicely at (0, 0) for build-plate export.
    Returns (local_polygon, (world_cx, world_cy)).
    """
    wcx = 0.0
    wcy = 0.5 * (GH_WALK_Y_MIN + WALL_WALK_IN_Y0)  # -93.95

    main_walk = box(
        -STAIR_4B_X0 + wall_clear,
        WALL_WALK_OUT_Y0 + wall_clear,
        +STAIR_4B_X0 - wall_clear,
        WALL_WALK_IN_Y0 - edge_inset,
    )
    gatehouse = box(
        -GH_WALK_HALF_X + wall_clear,
        GH_WALK_Y_MIN + wall_clear,
        +GH_WALK_HALF_X - wall_clear,
        WALL_WALK_OUT_Y0 + wall_clear + 2.0,  # overlaps main_walk cleanly for union
    )
    poly_world = unary_union([main_walk, gatehouse])
    # Gentle 0.4 mm fillet on outer corners (leaves re-entrant corners sharp & clear of parapet corners)
    poly_world = poly_world.buffer(-0.4, join_style=1).buffer(0.4, join_style=1, quad_segs=12)
    poly_world = poly_world.simplify(0.02, preserve_topology=True)

    coords_local = [(x - wcx, y - wcy) for x, y in poly_world.exterior.coords]
    poly_local = Polygon(coords_local)
    if not poly_local.exterior.is_ccw:
        poly_local = Polygon(list(poly_local.exterior.coords)[::-1])
    return poly_local, (wcx, wcy)


def get_front_walk_studs(world_center: tuple[float, float]) -> list[tuple[float, float]]:
    """Exact 58 stud centers matching castle_sculptor.cpp lines 771-773."""
    wcx, wcy = world_center
    studs = []
    # Front wall walk: 3 rows x 14 cols (x = -52..+52, y = -93.9, -85.9, -77.9)
    for iy in range(3):
        wy = -93.9 + iy * LEGO_PITCH
        for ix in range(14):
            wx = -52.0 + ix * LEGO_PITCH
            studs.append((wx - wcx, wy - wcy))
    # Gatehouse bulge: 2 rows x 8 cols (x = -28..+28, y = -109.9, -101.9)
    for iy in range(2):
        wy = -109.9 + iy * LEGO_PITCH
        for ix in range(8):
            wx = -28.0 + ix * LEGO_PITCH
            studs.append((wx - wcx, wy - wcy))
    return studs


def build_front_stair_step_polygon(wall_clear: float, edge_inset: float) -> tuple[Polygon, float]:
    """
    Build the X-symmetric 2D outline of a single 4b front turret stair step
    (identical for Left Step 1, Left Step 2, Right Step 1, Right Step 2 — print 4x).
    Centered at (0, 0) on the build plate.
    Returns (local_polygon, world_cy).
    """
    wcy = 0.5 * (WALL_WALK_OUT_Y0 + WALL_WALK_IN_Y0)  # -86.95
    half_x = 0.5 * STAIR_4B_TREAD - wall_clear  # symmetric clearance on both riser & nose

    poly_world_y = box(
        -half_x,
        WALL_WALK_OUT_Y0 + wall_clear - wcy,
        +half_x,
        WALL_WALK_IN_Y0 - edge_inset - wcy,
    )
    poly_local = poly_world_y.buffer(-0.4, join_style=1).buffer(0.4, join_style=1, quad_segs=12)
    poly_local = poly_local.simplify(0.02, preserve_topology=True)
    if not poly_local.exterior.is_ccw:
        poly_local = Polygon(list(poly_local.exterior.coords)[::-1])
    return poly_local, wcy


def get_front_stair_step_studs(world_cy: float) -> list[tuple[float, float]]:
    """Exact 3 stud centers matching castle_sculptor.cpp lines 789-790."""
    return [(0.0, (-93.9 + iy * LEGO_PITCH) - world_cy) for iy in range(3)]


def export_verified_stl(mesh: trimesh.Trimesh, out_path: str, n_studs: int, min_margin: float) -> None:
    edges = np.sort(mesh.edges_sorted, axis=1)
    _, cnts = np.unique(edges, axis=0, return_counts=True)
    val = dict(Counter(cnts))
    euler = len(mesh.vertices) - len(cnts) + len(mesh.faces)
    ext = mesh.extents

    assert mesh.is_watertight, f"{out_path} not watertight!"
    assert mesh.is_winding_consistent, f"{out_path} winding inconsistent!"
    assert list(val.keys()) == [2], f"{out_path} non-manifold edges: {val}"
    assert euler == 2, f"{out_path} unexpected Euler={euler}"

    mesh.export(out_path, file_type="stl")
    kb = os.path.getsize(out_path) / 1024.0
    fname = os.path.basename(out_path)
    print(
        f"Wrote {fname:28s} | {n_studs:2d} studs | "
        f"{ext[0]:6.2f}x{ext[1]:5.2f}x{ext[2]:.2f} mm | "
        f"{len(mesh.faces):5d} tris ({kb:6.1f} KB) | "
        f"watertight=True | valence={{2:{val[2]}}} | min_stud_edge_margin={min_margin:.2f} mm"
    )


def render_fit_check(
    castle_stl: str,
    walk_poly: Polygon,
    walk_center: tuple[float, float],
    walk_studs: list[tuple[float, float]],
    step_poly: Polygon,
    step_wcy: float,
    step_studs: list[tuple[float, float]],
    stud_r: float,
    out_png: str,
) -> None:
    """Render an engineering fit-check overlay against actual slices of medieval_castle_290x215.stl."""
    from PIL import Image, ImageDraw

    m = trimesh.load(castle_stl, process=False)

    # Top panel: Front Wall Walk + Gatehouse (1280 x 500, scale = 9.0 px/mm)
    W_TOP, H_TOP = 1280, 500
    top_im = Image.new("RGB", (W_TOP, H_TOP), (248, 249, 250))
    draw = ImageDraw.Draw(top_im)
    sc = 9.0
    wcx, wcy = walk_center

    def to_px_top(wx, wy):
        return (W_TOP * 0.5 + (wx - wcx) * sc, H_TOP * 0.54 - (wy - wcy) * sc)

    # Draw deck below (z=74.5) in gray, walls/risers at z=77.2 in black
    for z_sl, col, lw in [(Z_WALL_DECK - 0.5, (175, 180, 188), 2), (Z_WALL_DECK + 2.2, (35, 40, 48), 3)]:
        sec = m.section(plane_origin=[0, 0, z_sl], plane_normal=[0, 0, 1])
        for ent in sec.entities:
            pts = ent.discrete(sec.vertices)
            if np.max(pts[:, 0]) < -72 or np.min(pts[:, 0]) > 72 or np.max(pts[:, 1]) < -126 or np.min(pts[:, 1]) > -66:
                continue
            px = [to_px_top(p[0], p[1]) for p in pts]
            if len(px) >= 2:
                draw.line(px, fill=col, width=lw)

    # Plate + studs
    p_px = [to_px_top(x + wcx, y + wcy) for x, y in walk_poly.exterior.coords]
    draw.polygon(p_px, fill=(210, 232, 255), outline=(20, 95, 210))
    draw.line(p_px, fill=(20, 95, 210), width=3)
    for sx, sy in walk_studs:
        cx, cy = to_px_top(sx + wcx, sy + wcy)
        rr = stud_r * sc
        draw.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(120, 175, 245), outline=(15, 65, 165), width=2)

    # Re-draw walls on top at z=77.2 so any collision would stand out immediately
    sec_w = m.section(plane_origin=[0, 0, Z_WALL_DECK + 2.2], plane_normal=[0, 0, 1])
    for ent in sec_w.entities:
        pts = ent.discrete(sec_w.vertices)
        if np.max(pts[:, 0]) < -72 or np.min(pts[:, 0]) > 72 or np.max(pts[:, 1]) < -126 or np.min(pts[:, 1]) > -66:
            continue
        px = [to_px_top(p[0], p[1]) for p in pts]
        if len(px) >= 2:
            draw.line(px, fill=(20, 25, 32), width=3)

    draw.text((18, 14), f"Front Wall Walk + Gatehouse Top Plate ({len(walk_studs)} studs, z=75.0 mm)", fill=(20, 25, 32))
    draw.text((18, 32), "Black: printed parapets & stair risers  |  Gray: deck edge  |  Blue: 1.00 mm plate", fill=(70, 75, 85))

    # Bottom row: 4 step panels (320 x 440 each = 1280 x 440)
    W_ST, H_ST = 320, 440
    bot_im = Image.new("RGB", (W_TOP, H_ST), (245, 246, 248))
    step_placements = [
        ("Left Step 2 (upper, z=92.33)", -70.25, Z_STAIR_4B[1]),
        ("Left Step 1 (lower, z=83.67)", -61.75, Z_STAIR_4B[0]),
        ("Right Step 1 (lower, z=83.67)", +61.75, Z_STAIR_4B[0]),
        ("Right Step 2 (upper, z=92.33)", +70.25, Z_STAIR_4B[1]),
    ]
    sc_s = 11.5

    for idx, (title, wcx_s, z_s) in enumerate(step_placements):
        im = Image.new("RGB", (W_ST, H_ST), (248, 249, 250))
        d = ImageDraw.Draw(im)

        def to_px_s(wx, wy):
            return (W_ST * 0.5 + (wx - wcx_s) * sc_s, H_ST * 0.54 - (wy - step_wcy) * sc_s)

        for z_sl, col, lw in [(z_s - 0.4, (175, 180, 188), 2), (z_s + 2.2, (35, 40, 48), 3)]:
            sec = m.section(plane_origin=[0, 0, z_sl], plane_normal=[0, 0, 1])
            for ent in sec.entities:
                pts = ent.discrete(sec.vertices)
                if np.max(pts[:, 0]) < wcx_s - 15 or np.min(pts[:, 0]) > wcx_s + 15:
                    continue
                if np.max(pts[:, 1]) < -108 or np.min(pts[:, 1]) > -68:
                    continue
                px = [to_px_s(p[0], p[1]) for p in pts]
                if len(px) >= 2:
                    d.line(px, fill=col, width=lw)

        p_px = [to_px_s(x + wcx_s, y + step_wcy) for x, y in step_poly.exterior.coords]
        d.polygon(p_px, fill=(210, 232, 255), outline=(20, 95, 210))
        d.line(p_px, fill=(20, 95, 210), width=3)
        for sx, sy in step_studs:
            cx, cy = to_px_s(sx + wcx_s, sy + step_wcy)
            rr = stud_r * sc_s
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(120, 175, 245), outline=(15, 65, 165), width=2)

        # Re-draw walls/risers on top
        sec_w = m.section(plane_origin=[0, 0, z_s + 2.2], plane_normal=[0, 0, 1])
        for ent in sec_w.entities:
            pts = ent.discrete(sec_w.vertices)
            if np.max(pts[:, 0]) < wcx_s - 15 or np.min(pts[:, 0]) > wcx_s + 15:
                continue
            if np.max(pts[:, 1]) < -108 or np.min(pts[:, 1]) > -68:
                continue
            px = [to_px_s(p[0], p[1]) for p in pts]
            if len(px) >= 2:
                d.line(px, fill=(20, 25, 32), width=3)

        d.text((12, 12), title, fill=(20, 25, 32))
        d.text((12, 28), "Same STL (print 4x) | 3 studs", fill=(70, 75, 85))
        d.rectangle([0, 0, W_ST - 1, H_ST - 1], outline=(215, 220, 226), width=1)
        bot_im.paste(im, (idx * W_ST, 0))

    full = Image.new("RGB", (W_TOP, H_TOP + H_ST), (245, 246, 248))
    full.paste(top_im, (0, 0))
    full.paste(bot_im, (0, H_TOP))
    full.save(out_png)
    print(f"Saved fit-check overlay: {out_png}")


def main():
    ap = argparse.ArgumentParser(description="Generate 1.0 mm glue-in plates for front wall walk, gatehouse, and 4b stair steps.")
    ap.add_argument("--out-dir", default="/home/pollen/drawings/castle")
    ap.add_argument("--plate-thick", type=float, default=1.00, help="Base plate thickness in mm (without studs)")
    ap.add_argument("--stud-dia", type=float, default=5.05, help="Modeled LEGO stud diameter in mm")
    ap.add_argument("--clearance", type=float, default=0.45, help="Drop-in clearance against printed parapets & risers (mm)")
    ap.add_argument("--edge-inset", type=float, default=0.35, help="Inset from open courtyard edge (mm)")
    args = ap.parse_args()

    # 1. Front Wall Walk + Gatehouse Top Deck plate (58 studs)
    walk_poly, walk_center = build_front_walk_polygon(args.clearance, args.edge_inset)
    walk_studs = get_front_walk_studs(walk_center)
    walk_mesh, walk_margin = build_conformal_plate_mesh(walk_poly, walk_studs, args.plate_thick, args.stud_dia)
    export_verified_stl(
        walk_mesh,
        os.path.join(args.out_dir, "front_wall_walk_plate.stl"),
        len(walk_studs),
        walk_margin,
    )

    # 2. Front Turret Access Stair Step plate (3 studs, X-symmetric -> print 4x)
    step_poly, step_wcy = build_front_stair_step_polygon(args.clearance, args.edge_inset)
    step_studs = get_front_stair_step_studs(step_wcy)
    step_mesh, step_margin = build_conformal_plate_mesh(step_poly, step_studs, args.plate_thick, args.stud_dia)
    export_verified_stl(
        step_mesh,
        os.path.join(args.out_dir, "front_stair_step_plate.stl"),
        len(step_studs),
        step_margin,
    )

    castle_stl = os.path.join(args.out_dir, "medieval_castle_290x215.stl")
    if os.path.exists(castle_stl):
        render_fit_check(
            castle_stl,
            walk_poly,
            walk_center,
            walk_studs,
            step_poly,
            step_wcy,
            step_studs,
            0.5 * args.stud_dia,
            os.path.join(args.out_dir, "front_walk_plates_fit_check.png"),
        )


if __name__ == "__main__":
    main()
