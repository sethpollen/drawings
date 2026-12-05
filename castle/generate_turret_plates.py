#!/usr/bin/env python3
"""
Generate exact, watertight, strict 2-manifold 1.0 mm glue-in LEGO stud plates
for all four corner turrets of Ironcrest Keep (medieval_castle_290x215.stl).

Each plate matches the exact 8.00 mm turret stud pattern (37 studs on front turrets,
32 studs on rear turrets), drops cleanly inside the printed turret battlements with
configurable fit clearance, and uses exact 64-sided analytical chamfered studs
topologically stitched into the 1.0 mm base plate (zero self-intersections).

Usage:
    python3 generate_turret_plates.py
    python3 generate_turret_plates.py --stud-dia 5.00 --clearance 0.45
"""

import argparse
import math
import os
from collections import Counter

import mapbox_earcut as earcut
import numpy as np
import trimesh
from shapely.geometry import Point, Polygon, box
from shapely.ops import unary_union


# Exact turret constants mirrored from CastleSpec in castle_sculptor.cpp
TWR_X = 110.0
TWR_F_Y = -91.0
TWR_R_Y = 110.0
TWR_F_R_IN = 28.1
TWR_R_R_IN = 28.6
TWR_F_R_CR = 35.5
TWR_R_R_CR = 36.0

LEGO_PITCH = 8.00
LEGO_STUD_H = 1.70
LEGO_CHAMFER = 0.20


def sector_polygon(radius: float, ang0_deg: float, ang1_deg: float, n_arc: int = 128) -> Polygon:
    """Circular pie sector from ang0_deg to ang1_deg centered at (0, 0)."""
    angs = np.linspace(math.radians(ang0_deg), math.radians(ang1_deg), n_arc)
    pts = [(0.0, 0.0)] + [(radius * math.cos(a), radius * math.sin(a)) for a in angs]
    return Polygon(pts)


def build_front_left_polygon(wall_clear: float, edge_inset: float) -> Polygon:
    """
    2D outline of the Front-Left turret deck in local turret-centered coords
    (origin at (-110, -91), +X toward castle center, +Y toward rear).
    """
    r_in = TWR_F_R_IN - wall_clear          # drops inside printed 28.1 mm circular parapet
    r_cr = TWR_F_R_CR - edge_inset          # inset slightly from outer curved rim (35.5 mm)
    ang_inset = math.degrees(wall_clear / 29.0)  # ~0.89 deg -> >= wall_clear against radial merlon faces

    # Core circular turret floor inside battlements
    core = Point(0.0, 0.0).buffer(r_in, quad_segs=48)

    # Open battlement-free threshold sector (nominal gap [-19, +109] deg)
    gap = sector_polygon(50.0, -19.0 + ang_inset, 109.0 - ang_inset, n_arc=160)

    # Curved outer crown threshold + flat square top landings for 4b (+X) and 4a (+Y)
    # In local FL coords:
    #   front curtain inner parapet is at y = -99.9 - (-91.0) = -8.9
    #   side  curtain inner parapet is at x = -118.9 - (-110.0) = -8.9
    #   front walk inner edge       is at y = -74.0 - (-91.0) = +17.0
    #   side  walk inner edge       is at x = -93.0 - (-110.0) = +17.0
    #   4b top riser                is at x = -74.5 - (-110.0) = +35.5
    #   4a top riser                is at y = -55.5 - (-91.0) = +35.5
    outer_circle = Point(0.0, 0.0).buffer(r_cr, quad_segs=64)
    pad_4b = box(0.0, -8.9 + wall_clear, 35.5 - edge_inset, 17.0 - edge_inset)
    pad_4a = box(-8.9 + wall_clear, 0.0, 17.0 - edge_inset, 35.5 - edge_inset)
    threshold = unary_union([outer_circle, pad_4b, pad_4a]).intersection(gap)

    poly = unary_union([core, threshold])
    # Gentle 0.4 mm fillet on outer corners so edges are crisp, print-friendly, and burr-free
    poly = poly.buffer(-0.4, join_style=1).buffer(0.4, join_style=1, quad_segs=12)
    poly = poly.simplify(0.02, preserve_topology=True)
    return poly


def build_rear_left_polygon(wall_clear: float, edge_inset: float) -> Polygon:
    """
    2D outline of the Rear-Left turret deck in local turret-centered coords
    (origin at (-110, +110), +X toward castle center, -Y toward front).
    """
    r_in = TWR_R_R_IN - wall_clear          # drops inside printed 28.6 mm circular parapet
    r_cr = TWR_R_R_CR - edge_inset          # inset slightly from outer curved rim (36.0 mm)
    ang_inset = math.degrees(wall_clear / 29.5)

    core = Point(0.0, 0.0).buffer(r_in, quad_segs=48)
    # Open battlement-free threshold sector (nominal gap [-109, -52] deg)
    gap = sector_polygon(50.0, -109.0 + ang_inset, -52.0 - ang_inset, n_arc=120)

    # In local RL coords:
    #   side curtain inner parapet is at x = -118.9 - (-110.0) = -8.9
    #   side walk inner edge       is at x = -93.0 - (-110.0) = +17.0
    #   4c top riser               is at y = +74.0 - 110.0 = -36.0
    outer_circle = Point(0.0, 0.0).buffer(r_cr, quad_segs=64)
    pad_4c = box(-8.9 + wall_clear, -36.0 + edge_inset, 17.0 - edge_inset, 0.0)
    threshold = unary_union([outer_circle, pad_4c]).intersection(gap)

    poly = unary_union([core, threshold])
    poly = poly.buffer(-0.4, join_style=1).buffer(0.4, join_style=1, quad_segs=12)
    poly = poly.simplify(0.02, preserve_topology=True)
    return poly


def get_turret_stud_centers(is_front: bool, mirror_x: bool) -> list[tuple[float, float]]:
    """
    Exact stud centers in local turret-centered (x, y) coordinates, matching
    sdTurretStuds() in castle_sculptor.cpp (37 front studs, 32 rear studs).
    """
    centers = []
    for gy in range(-4, 5):
        for gx_in in range(-4, 5):
            valid = (gx_in * gx_in + gy * gy <= 9)
            if not valid:
                if is_front:
                    valid = (
                        (gx_in == 3 and gy in (1, 2))
                        or (gy == 3 and gx_in in (1, 2))
                        or (gx_in == 4 and gy in (0, 1))
                        or (gy == 4 and gx_in in (0, 1))
                    )
                else:
                    valid = (gx_in == 1 and gy in (-3, -4)) or (gx_in == 0 and gy == -4)
            if valid:
                # For Left turrets (mirror_x=False), +X is inward (+gx_in).
                # For Right turrets (mirror_x=True), -X is inward (-gx_in).
                lx = (-gx_in if mirror_x else gx_in) * LEGO_PITCH
                ly = gy * LEGO_PITCH
                centers.append((lx, ly))
    return centers


def mirror_polygon_x(poly: Polygon) -> Polygon:
    """Mirror a shapely Polygon across X = 0 while preserving CCW exterior winding."""
    coords = [(-x, y) for (x, y) in poly.exterior.coords]
    p = Polygon(coords)
    if not p.exterior.is_ccw:
        p = Polygon(list(p.exterior.coords)[::-1])
    return p


def build_conformal_plate_mesh(
    poly: Polygon,
    stud_centers: list[tuple[float, float]],
    plate_thick: float,
    stud_dia: float,
    stud_segs: int = 64,
) -> trimesh.Trimesh:
    """
    Build a 100% watertight, strict 2-manifold, zero-self-intersection CAD mesh:
      - Bottom face (z = 0)
      - Perimeter wall (z = 0 -> plate_thick)
      - Top face (z = plate_thick) triangulated with exact circular holes for every stud
      - Each stud stitched directly to its circular hole (vertical wall + 45-deg top chamfer + flat cap)
    """
    stud_r = 0.5 * stud_dia
    top_r = stud_r - LEGO_CHAMFER
    z0 = 0.0
    z1 = plate_thick
    z_chamf0 = plate_thick + (LEGO_STUD_H - LEGO_CHAMFER)
    z_top = plate_thick + LEGO_STUD_H

    # Ensure outer ring is CCW and has no duplicate closing vertex
    if not poly.exterior.is_ccw:
        outer_2d = np.array(list(poly.exterior.coords)[:-1][::-1], dtype=np.float64)
    else:
        outer_2d = np.array(list(poly.exterior.coords)[:-1], dtype=np.float64)
    n_out = len(outer_2d)

    # Verify every stud fits strictly inside the plate polygon with margin
    min_margin = 1e9
    for sx, sy in stud_centers:
        d_edge = poly.exterior.distance(Point(sx, sy)) - stud_r
        if not poly.contains(Point(sx, sy)) or d_edge < 0.25:
            raise ValueError(f"Stud at ({sx:.2f}, {sy:.2f}) too close to plate edge (margin={d_edge:.3f} mm)!")
        min_margin = min(min_margin, d_edge)

    verts = []
    faces = []

    # 1. Outer perimeter bottom & top rings
    idx_bot_out = len(verts)
    for x, y in outer_2d:
        verts.append([x, y, z0])
    idx_top_out = len(verts)
    for x, y in outer_2d:
        verts.append([x, y, z1])

    # 2. Bottom face (z = 0, normal -Z -> reverse CW)
    bot_tris = earcut.triangulate_float64(outer_2d, np.array([n_out], dtype=np.uint32)).reshape(-1, 3)
    for a, b, c in bot_tris:
        faces.append([idx_bot_out + a, idx_bot_out + c, idx_bot_out + b])

    # 3. Outer perimeter vertical wall (outward normal)
    for i in range(n_out):
        j = (i + 1) % n_out
        b0, b1 = idx_bot_out + i, idx_bot_out + j
        t0, t1 = idx_top_out + i, idx_top_out + j
        faces.append([b0, b1, t1])
        faces.append([b0, t1, t0])

    # 4. Prepare circular holes in the z = plate_thick top face (CW winding for holes in earcut)
    #    and stitch each exact 64-sided chamfered stud directly onto its hole ring!
    angs = np.linspace(0.0, 2.0 * math.pi, stud_segs, endpoint=False)
    cos_a = np.cos(angs)
    sin_a = np.sin(angs)

    top_pts_2d = [outer_2d]
    top_v_map = list(range(idx_top_out, idx_top_out + n_out))
    ring_ends = [n_out]

    for sx, sy in stud_centers:
        # Base ring at z = z1 (CW order for earcut hole; i -> (i+1)%N goes CW around stud!)
        # Wait: let's store stud rings in CCW order in 3D, and reverse order only when feeding earcut!
        base_idx = len(verts)
        for k in range(stud_segs):
            verts.append([sx + stud_r * cos_a[k], sy + stud_r * sin_a[k], z1])

        chamf_idx = len(verts)
        for k in range(stud_segs):
            verts.append([sx + stud_r * cos_a[k], sy + stud_r * sin_a[k], z_chamf0])

        top_idx = len(verts)
        for k in range(stud_segs):
            verts.append([sx + top_r * cos_a[k], sy + top_r * sin_a[k], z_top])

        center_idx = len(verts)
        verts.append([sx, sy, z_top])

        # Hole ring for earcut (CW order = reversed CCW)
        hole_2d = np.column_stack([sx + stud_r * cos_a[::-1], sy + stud_r * sin_a[::-1]])
        top_pts_2d.append(hole_2d)
        top_v_map.extend([base_idx + (stud_segs - 1 - k) for k in range(stud_segs)])
        ring_ends.append(ring_ends[-1] + stud_segs)

        # Stitch stud vertical cylinder (outward normal: CCW k -> k+1 -> chamf+1 -> chamf)
        for k in range(stud_segs):
            kn = (k + 1) % stud_segs
            b0, b1 = base_idx + k, base_idx + kn
            c0, c1 = chamf_idx + k, chamf_idx + kn
            t0, t1 = top_idx + k, top_idx + kn
            # Cylinder side
            faces.append([b0, b1, c1])
            faces.append([b0, c1, c0])
            # 45-deg top chamfer frustum
            faces.append([c0, c1, t1])
            faces.append([c0, t1, t0])
            # Flat top cap (normal +Z)
            faces.append([center_idx, t0, t1])

    # 5. Triangulate holed top deck face (z = z1, normal +Z -> CCW)
    all_top_2d = np.vstack(top_pts_2d)
    top_tris = earcut.triangulate_float64(all_top_2d, np.array(ring_ends, dtype=np.uint32)).reshape(-1, 3)
    for a, b, c in top_tris:
        faces.append([top_v_map[a], top_v_map[b], top_v_map[c]])

    mesh = trimesh.Trimesh(vertices=np.array(verts, dtype=np.float64), faces=np.array(faces, dtype=np.int64), process=False)
    mesh.fix_normals()
    return mesh, min_margin


def render_fit_check_image(castle_stl: str, plates_info: list, out_png: str) -> None:
    """Render a crisp 2x2 engineering fit-check overlay against the actual castle STL slices."""
    from PIL import Image, ImageDraw

    m = trimesh.load(castle_stl, process=False)
    W, H = 640, 640
    grid = Image.new("RGB", (W * 2, H * 2), (245, 246, 248))
    scale = 7.0  # pixels per mm

    def to_px(x, y):
        return (W * 0.5 + x * scale, H * 0.5 - y * scale)

    for idx, (label, tcx, tcy, z_deck, poly, studs, stud_r) in enumerate(plates_info):
        im = Image.new("RGB", (W, H), (248, 249, 250))
        draw = ImageDraw.Draw(im)

        # Draw castle deck support below (z_deck - 0.4) in light gray and parapet walls above (z_deck + 2.2) in dark charcoal
        for z_slice, col, width in [(z_deck - 0.4, (175, 180, 188), 2), (z_deck + 2.2, (35, 40, 48), 3)]:
            sec = m.section(plane_origin=[0, 0, z_slice], plane_normal=[0, 0, 1])
            for ent in sec.entities:
                pts = ent.discrete(sec.vertices)
                if np.min(np.hypot(pts[:, 0] - tcx, pts[:, 1] - tcy)) > 43.0:
                    continue
                px_pts = [to_px(p[0] - tcx, p[1] - tcy) for p in pts]
                if len(px_pts) >= 2:
                    draw.line(px_pts, fill=col, width=width)

        # Draw glue-in plate outline in bright royal blue
        p_pts = [to_px(x, y) for x, y in poly.exterior.coords]
        draw.polygon(p_pts, fill=(210, 232, 255), outline=(20, 95, 210))
        draw.line(p_pts, fill=(20, 95, 210), width=3)

        # Draw all studs in crisp blue circles
        for sx, sy in studs:
            cx, cy = to_px(sx, sy)
            rr = stud_r * scale
            draw.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(120, 175, 245), outline=(15, 65, 165), width=2)

        # Re-draw castle parapet walls on top so any collision would be immediately obvious in black!
        sec_w = m.section(plane_origin=[0, 0, z_deck + 2.2], plane_normal=[0, 0, 1])
        for ent in sec_w.entities:
            pts = ent.discrete(sec_w.vertices)
            if np.min(np.hypot(pts[:, 0] - tcx, pts[:, 1] - tcy)) > 43.0:
                continue
            px_pts = [to_px(p[0] - tcx, p[1] - tcy) for p in pts]
            if len(px_pts) >= 2:
                draw.line(px_pts, fill=(20, 25, 32), width=3)

        draw.text((16, 14), f"{label} ({len(studs)} studs)", fill=(20, 25, 32))
        draw.text((16, 32), "Black: printed battlements  |  Gray: deck edge  |  Blue: 1mm plate", fill=(70, 75, 85))
        grid.paste(im, ((idx % 2) * W, (idx // 2) * H))

    grid.save(out_png)
    print(f"Saved fit-check overlay: {out_png}")


def main():
    ap = argparse.ArgumentParser(description="Generate 1.0 mm glue-in turret stud plates.")
    ap.add_argument("--out-dir", default="/home/pollen/drawings/castle")
    ap.add_argument("--plate-thick", type=float, default=1.00, help="Base plate thickness in mm (without studs)")
    ap.add_argument("--stud-dia", type=float, default=5.05, help="Modeled LEGO stud diameter in mm")
    ap.add_argument("--clearance", type=float, default=0.45, help="Drop-in clearance against printed battlements (mm)")
    ap.add_argument("--edge-inset", type=float, default=0.35, help="Inset from open stair/rim edges (mm)")
    args = ap.parse_args()

    poly_fl = build_front_left_polygon(args.clearance, args.edge_inset)
    poly_fr = mirror_polygon_x(poly_fl)
    poly_rl = build_rear_left_polygon(args.clearance, args.edge_inset)
    poly_rr = mirror_polygon_x(poly_rl)

    specs = [
        ("Front-Left Turret Plate",  "turret_plate_front_left.stl",  -TWR_X, TWR_F_Y, 101.0, True,  False, poly_fl),
        ("Front-Right Turret Plate", "turret_plate_front_right.stl", +TWR_X, TWR_F_Y, 101.0, True,  True,  poly_fr),
        ("Rear-Left Turret Plate",   "turret_plate_rear_left.stl",   -TWR_X, TWR_R_Y, 109.0, False, False, poly_rl),
        ("Rear-Right Turret Plate",  "turret_plate_rear_right.stl",  +TWR_X, TWR_R_Y, 109.0, False, True,  poly_rr),
    ]

    plates_info = []
    for label, fname, tcx, tcy, z_deck, is_front, mirror_x, poly in specs:
        studs = get_turret_stud_centers(is_front, mirror_x)
        mesh, min_margin = build_conformal_plate_mesh(poly, studs, args.plate_thick, args.stud_dia)

        # Strict topology verification
        edges = np.sort(mesh.edges_sorted, axis=1)
        _, cnts = np.unique(edges, axis=0, return_counts=True)
        val = dict(Counter(cnts))
        euler = len(mesh.vertices) - len(cnts) + len(mesh.faces)
        ext = mesh.extents
        assert mesh.is_watertight, f"{fname} not watertight!"
        assert mesh.is_winding_consistent, f"{fname} winding inconsistent!"
        assert list(val.keys()) == [2], f"{fname} non-manifold edges: {val}"
        assert euler == 2, f"{fname} unexpected Euler={euler}"

        out_path = os.path.join(args.out_dir, fname)
        mesh.export(out_path, file_type="stl")
        kb = os.path.getsize(out_path) / 1024.0
        print(
            f"Wrote {fname:29s} | {len(studs):2d} studs | "
            f"{ext[0]:.2f}x{ext[1]:.2f}x{ext[2]:.2f} mm | "
            f"{len(mesh.faces):5d} tris ({kb:5.1f} KB) | "
            f"watertight=True | valence={{2:{val[2]}}} | min_stud_edge_margin={min_margin:.2f} mm"
        )
        plates_info.append((label, tcx, tcy, z_deck, poly, studs, 0.5 * args.stud_dia))

    castle_stl = os.path.join(args.out_dir, "medieval_castle_290x215.stl")
    if os.path.exists(castle_stl):
        render_fit_check_image(castle_stl, plates_info, os.path.join(args.out_dir, "turret_plates_fit_check.png"))


if __name__ == "__main__":
    main()
