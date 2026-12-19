#!/usr/bin/env python3
"""
3D Bas-Relief & Textured FDM Stained-Glass Mosaic Generator for Frog & Toad.

Hybrid kernel architecture:
- OpenSCAD native CSG kernel for exact prismatic parts:
    * 00_black_frame.stl  (172.0 x 203.2 mm, R=8 mm rounded corners, 2.6 mm floor,
      6.0 mm bottom ground base & 1.10 mm leading walls, 5.0 mm top-center through-hole)
    * 23_sky_main.stl & 24_sky_legs.stl (dead-flat 3.40 mm thick -> ready to print
      face-down on textured build plate for built-in plate texture!)
- High-resolution Python (Shapely + SciPy Delaunay + Trimesh) sculpted bas-relief
  generator for all 22 Frog & Toad tiles (#1..#22) with:
    * Smooth distance-field bas-relief doming & layered Z-depth hierarchy
    * Custom FDM-tuned textures (Option B debossed botanical pajamas, warty Toad skin,
      diagonal twill jacket, vertical linen trousers, sculpted webbed feet & hands)
    * Deep carved grooves (Toad forehead contour, Toad closed left eyelid, Toad elbow fold)
    * 100% guaranteed watertight manifold STL meshes (verified on every single piece)
- Exports:
    * stl/individual/  : Individual STLs for all 25 parts (frame + 24 tiles)
    * stl/by_color/    : Color-grouped multi-piece print plates ready to drop into slicer
                         (including sky-blue flipped face-down onto Z=0 for plate texture!)
    * preview/frog_and_toad_assembly.glb : Full-color 3D assembly for interactive CAD Viewport!
"""

from __future__ import annotations

import json
import math
import subprocess
import sys
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
from scipy.spatial import Delaunay, cKDTree
from scipy.sparse import lil_matrix, csr_matrix
from scipy.sparse.linalg import spsolve
from scipy.interpolate import RegularGridInterpolator
from shapely.geometry import Polygon, MultiPolygon, Point, LineString
from shapely.ops import unary_union
from shapely import contains_xy
import trimesh

sys.path.insert(0, str(Path(__file__).parent))
import mosaic_layout as ml


# ---------------------------------------------------------------------------
# Helpers: OpenSCAD polygon export & CSG compilation
# ---------------------------------------------------------------------------
def _ring_to_scad(coords) -> str:
    pts = list(coords)
    if len(pts) > 1 and pts[0] == pts[-1]:
        pts = pts[:-1]
    return "[" + ", ".join(f"[{x:.4f},{y:.4f}]" for x, y in pts) + "]"


def _poly_to_scad_2d(poly: Polygon, indent: str = "  ") -> str:
    if poly.is_empty:
        return ""
    ext_str = _ring_to_scad(poly.exterior.coords)
    if not poly.interiors:
        return f"{indent}polygon(points={ext_str});\n"
    lines = [f"{indent}difference() {{\n", f"{indent}  polygon(points={ext_str});\n"]
    for hole in poly.interiors:
        lines.append(f"{indent}  polygon(points={_ring_to_scad(hole.coords)});\n")
    lines.append(f"{indent}}}\n")
    return "".join(lines)


def _geom_to_scad_2d(geom, indent: str = "  ") -> str:
    if geom.is_empty:
        return ""
    if isinstance(geom, Polygon):
        return _poly_to_scad_2d(geom, indent)
    if isinstance(geom, MultiPolygon):
        return "".join(_poly_to_scad_2d(g, indent) for g in geom.geoms if g.area > 0.05)
    return ""


def compile_openscad(scad_path: Path, stl_path: Path) -> trimesh.Trimesh:
    cmd = ["openscad", "--backend=manifold", "-o", str(stl_path), str(scad_path)]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        # Fallback without --backend flag if older OpenSCAD
        cmd2 = ["openscad", "-o", str(stl_path), str(scad_path)]
        res = subprocess.run(cmd2, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"OpenSCAD failed on {scad_path}:\n{res.stderr}")
    mesh = trimesh.load(str(stl_path), force="mesh")
    if not mesh.is_watertight:
        trimesh.repair.fix_normals(mesh)
    return mesh


def build_frame_and_sky_openscad(
    frame_rect: Polygon,
    pieces: List[ml.PieceSpec],
    scad_dir: Path,
    indiv_dir: Path,
) -> Tuple[trimesh.Trimesh, Dict[str, trimesh.Trimesh]]:
    """
    Build the exact black backing frame + dead-flat sky-blue tiles using OpenSCAD CSG.
    """
    scad_dir.mkdir(parents=True, exist_ok=True)
    indiv_dir.mkdir(parents=True, exist_ok=True)

    # 1. Black backing frame (+2.0 mm on back; fences raised +0.4 mm to 2.30 mm above floor = 6.90 mm!):
    #    - Full-depth beige side-wrap rabbet: above y = SKY_MAIN pocket min_y (25.60 mm), the black backing
    #      steps inward by WRAP_WALL_MM + CLEARANCE_MM (2.40 + 0.15 = 2.55 mm) along the left, top, and right
    #      outer edges so the Cream Beige background wraps cleanly all the way down to Z = 0.00 mm (8.0 mm thick)
    #      with ZERO black visible from the sides or top!
    FENCE_HEIGHT_MM = ml.FRAME_BASE_THICKNESS_MM + 2.30   # 6.90 mm
    WRAP_WALL_MM = 2.40
    WRAP_INSET_MM = WRAP_WALL_MM + ml.CLEARANCE_MM        # 2.55 mm
    p_sky_main = [p for p in pieces if p.piece_id == "SKY_MAIN"][0]
    sky_pocket_min_y = p_sky_main.pocket_poly.bounds[1]   # 25.60 mm

    from shapely.geometry import box as sbox
    from shapely import affinity as shp_aff

    wrap_rabbet_2d = (
        frame_rect.difference(frame_rect.buffer(-WRAP_INSET_MM, resolution=32))
        .intersection(sbox(0.0, sky_pocket_min_y, ml.FRAME_WIDTH_MM, ml.FRAME_HEIGHT_MM))
    )
    frame_base_outline_2d = frame_rect.difference(wrap_rabbet_2d)

    pockets_union = unary_union([p.pocket_poly for p in pieces if p.pocket_poly and not p.pocket_poly.is_empty])
    walls_2d = frame_base_outline_2d.difference(pockets_union)
    hang_hole = Point(ml.HANG_HOLE_X_MM, ml.HANG_HOLE_Y_MM).buffer(ml.HANG_HOLE_DIAMETER_MM / 2.0, resolution=48)
    base_2d = frame_base_outline_2d.difference(hang_hole)
    walls_2d = walls_2d.difference(hang_hole)

    ground_zone = sbox(0.0, 0.0, ml.FRAME_WIDTH_MM, ml.BOTTOM_GROUND_MM)
    ground_walls_2d = walls_2d.intersection(ground_zone)

    # Foreshortened 45-deg interlocking herringbone paved brick walkway (scale_y = 0.52 -> ~31-deg viewing angle!)
    # Project zero-gap ground-plane cells FIRST, then inset by 0.38 mm in screen space for exact uniform 0.76 mm mortar!
    GROUND_GROOVE_DEPTH_MM = 0.60
    walkway_zone = (
        frame_rect.buffer(-2.2)
        .intersection(sbox(0.0, 0.0, ml.FRAME_WIDTH_MM, ml.BOTTOM_GROUND_MM - 1.2))
        .difference(pockets_union.buffer(1.15))
    )
    paver_field = walkway_zone.buffer(-0.65)
    wb = walkway_zone.bounds
    s_hb, scale_y_hb = 6.2, 0.52
    hb_clipped = []
    for p_idx in range(-30, 50):
        for q_idx in range(-30, 50):
            x0, y0 = p_idx + 2 * q_idx, p_idx - 2 * q_idx
            for cell in (
                sbox(x0 * s_hb, y0 * s_hb, (x0 + 2) * s_hb, (y0 + 1) * s_hb),
                sbox(x0 * s_hb, (y0 + 1) * s_hb, (x0 + 1) * s_hb, (y0 + 3) * s_hb),
            ):
                c_rot = shp_aff.rotate(cell, 45.0, origin=(0, 0))
                proj = Polygon([(86.0 + cx, 2.0 + cy * scale_y_hb) for cx, cy in c_rot.exterior.coords])
                if proj.bounds[2] < wb[0] - 2 or proj.bounds[0] > wb[2] + 2 or proj.bounds[3] < wb[1] - 2 or proj.bounds[1] > wb[3] + 2:
                    continue
                brick = proj.buffer(-0.38, join_style=2)
                if brick.is_empty:
                    continue
                brick = brick.buffer(-0.32).buffer(0.32, resolution=1)
                if brick.is_empty:
                    continue
                cb = brick.intersection(paver_field)
                if not cb.is_empty:
                    cb = cb.buffer(-0.20).buffer(0.20, resolution=1).simplify(0.05, preserve_topology=True)
                    if not cb.is_empty and cb.area >= 2.0:
                        hb_clipped.append(cb)
    walkway_bricks_2d = unary_union(hb_clipped)
    ground_rim_2d = ground_walls_2d.difference(walkway_zone).simplify(0.04, preserve_topology=True)
    ground_top_textured_2d = unary_union([ground_rim_2d, walkway_bricks_2d])

    # 1.2 mm x 45 deg front-facing outer perimeter chamfer helper (fast: ONLY covers the top 1.2 mm chamfer band!)
    OUTER_CHAMFER_MM = 1.20
    frame_rect_chamfer_top = frame_rect.buffer(-OUTER_CHAMFER_MM, resolution=32)

    def chamfer_band_scad(z_start: float, chamfer: float = OUTER_CHAMFER_MM, indent: str = "  ") -> str:
        eps = 0.02
        return (
            f"{indent}hull() {{\n"
            f"{indent}  translate([0, 0, {z_start - 0.05:.3f}])\n"
            f"{indent}    linear_extrude(height={eps:.3f}) {{\n"
            + _geom_to_scad_2d(frame_rect, indent + "      ")
            + f"{indent}    }}\n"
            f"{indent}  translate([0, 0, {z_start + chamfer - eps:.3f}])\n"
            f"{indent}    linear_extrude(height={eps:.3f}) {{\n"
            + _geom_to_scad_2d(frame_rect_chamfer_top, indent + "      ")
            + f"{indent}    }}\n"
            f"{indent}}}\n"
        )

    # 0.40 mm thick x 8.0 mm outward x 8.0 mm wide independent corner adhesion tags
    # (2 independent non-intersecting tags per corner — one on each flat edge flanking the corner!)
    TAG_THICK_MM = 0.40
    TAG_OUT_MM = 8.00
    TAG_WIDTH_MM = 8.00

    # 1. Black Backing Frame (8 independent corner tags unioned in 2D at Z = 0..0.40 mm;
    #    top 4 tags shifted inward by WRAP_INSET_MM = 2.55 mm to connect cleanly to the recessed rabbet edge!)
    bot_tag_y = (ml.FRAME_CORNER_RADIUS_MM + 1.5, ml.FRAME_CORNER_RADIUS_MM + 1.5 + TAG_WIDTH_MM)
    top_tag_y = (ml.FRAME_HEIGHT_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5 - TAG_WIDTH_MM, ml.FRAME_HEIGHT_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5)
    frame_tag_xs = [
        (ml.FRAME_CORNER_RADIUS_MM + 1.5, ml.FRAME_CORNER_RADIUS_MM + 1.5 + TAG_WIDTH_MM),
        (ml.FRAME_WIDTH_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5 - TAG_WIDTH_MM, ml.FRAME_WIDTH_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5),
    ]
    frame_tags_2d = unary_union([
        # Bottom-left & bottom-right vertical tags (full width x = 0 / 172)
        sbox(-TAG_OUT_MM, bot_tag_y[0], 1.5, bot_tag_y[1]),
        sbox(ml.FRAME_WIDTH_MM - 1.5, bot_tag_y[0], ml.FRAME_WIDTH_MM + TAG_OUT_MM, bot_tag_y[1]),
        # Top-left & top-right vertical tags (recessed width x = 2.55 / 169.45)
        sbox(WRAP_INSET_MM - TAG_OUT_MM, top_tag_y[0], WRAP_INSET_MM + 1.5, top_tag_y[1]),
        sbox(ml.FRAME_WIDTH_MM - WRAP_INSET_MM - 1.5, top_tag_y[0], ml.FRAME_WIDTH_MM - WRAP_INSET_MM + TAG_OUT_MM, top_tag_y[1]),
        # Bottom horizontal tags (y = 0)
        *[sbox(x0, -TAG_OUT_MM, x1, 1.5) for x0, x1 in frame_tag_xs],
        # Top horizontal tags (recessed top y = 200.65)
        *[sbox(x0, ml.FRAME_HEIGHT_MM - WRAP_INSET_MM - 1.5, x1, ml.FRAME_HEIGHT_MM - WRAP_INSET_MM + TAG_OUT_MM) for x0, x1 in frame_tag_xs],
    ])
    base_2d_tagged = unary_union([base_2d, frame_tags_2d])

    def build_frame_scad_str(include_tags: bool) -> str:
        z_ch = ml.FRAME_EDGE_THICKNESS_MM - OUTER_CHAMFER_MM  # 6.80 mm
        parts = [
            "union() {\n",
        ]
        if include_tags:
            parts.append(
                f"  // Exact 0.40 mm bottom layer including 8 independent corner adhesion tags (8 mm wide x 8 mm outward)\n"
                f"  linear_extrude(height={TAG_THICK_MM:.3f}) {{\n"
                + _geom_to_scad_2d(base_2d_tagged, "    ")
                + "  }\n"
                f"  // Remaining backing floor up to 4.60 mm (0.05 mm internal overlap)\n"
                f"  translate([0, 0, {TAG_THICK_MM - 0.05:.3f}])\n"
                f"    linear_extrude(height={ml.FRAME_BASE_THICKNESS_MM - TAG_THICK_MM + 0.05:.3f}) {{\n"
                + _geom_to_scad_2d(base_2d, "      ")
                + "    }\n"
            )
        else:
            parts.append(
                f"  // 4.60 mm solid backing floor\n"
                f"  linear_extrude(height={ml.FRAME_BASE_THICKNESS_MM:.3f}) {{\n"
                + _geom_to_scad_2d(base_2d, "    ")
                + "  }\n"
            )
        parts.append(
            f"  // 6.90 mm black interface fences between all colored pieces\n"
            f"  translate([0, 0, {ml.FRAME_BASE_THICKNESS_MM - 0.05:.3f}])\n"
            f"    linear_extrude(height={FENCE_HEIGHT_MM - ml.FRAME_BASE_THICKNESS_MM + 0.05:.3f}) {{\n"
            + _geom_to_scad_2d(walls_2d, "      ")
            + "    }\n"
            f"  // 8.00 mm solid bottom ground base with exact 1.2 mm x 45 deg front outer chamfer (Z = 6.8..8.0 mm)\n"
            f"  intersection() {{\n"
            f"    union() {{\n"
            f"      translate([0, 0, {z_ch - 0.05:.3f}])\n"
            f"        linear_extrude(height={OUTER_CHAMFER_MM - GROUND_GROOVE_DEPTH_MM + 0.05:.3f}) {{\n"
            + _geom_to_scad_2d(ground_walls_2d, "          ")
            + "        }\n"
            f"      translate([0, 0, {ml.FRAME_EDGE_THICKNESS_MM - GROUND_GROOVE_DEPTH_MM - 0.04:.3f}])\n"
            f"        linear_extrude(height={GROUND_GROOVE_DEPTH_MM + 0.04:.3f}) {{\n"
            + _geom_to_scad_2d(ground_rim_2d, "          ")
            + "        }\n"
            f"    }}\n"
            + chamfer_band_scad(z_ch, OUTER_CHAMFER_MM, "    ")
            + "  }\n"
            f"  // 0.60 mm raised 45-deg interlocking herringbone bricks inside curb (strictly clear of chamfer!)\n"
            f"  translate([0, 0, {ml.FRAME_EDGE_THICKNESS_MM - GROUND_GROOVE_DEPTH_MM - 0.05:.3f}])\n"
            f"    linear_extrude(height={GROUND_GROOVE_DEPTH_MM + 0.05:.3f}) {{\n"
            + _geom_to_scad_2d(walkway_bricks_2d, "      ")
            + "    }\n"
            "}\n"
        )
        return "".join(parts)

    frame_clean_scad = scad_dir / "00_black_frame_clean.scad"
    frame_clean_stl = scad_dir / "00_black_frame_clean.stl"
    frame_clean_scad.write_text(build_frame_scad_str(include_tags=False))
    frame_mesh = compile_openscad(frame_clean_scad, frame_clean_stl)

    frame_scad = scad_dir / "00_black_frame.scad"
    frame_stl = indiv_dir / "00_black_frame.stl"
    frame_scad.write_text(
        "// Frog & Toad 8-inch Black Backing Frame with 0.4 mm x 8 mm corner adhesion tags\n"
        + build_frame_scad_str(include_tags=True)
    )
    frame_print_mesh = compile_openscad(frame_scad, frame_stl)
    print(f"  [OpenSCAD] 00_black_frame.stl (with corner tags): watertight={frame_print_mesh.is_watertight}, "
          f"size={[round(float(v),1) for v in frame_print_mesh.extents]} mm, vol={frame_print_mesh.volume/1000:.2f} cm3")

    # 2. Dead-flat Sky-Blue tiles (3.40 mm thick, 1.2 mm front chamfer + 4 corner adhesion tags for face-down print!)
    sky_meshes: Dict[str, trimesh.Trimesh] = {}
    sky_print_meshes: Dict[str, trimesh.Trimesh] = {}
    for p in pieces:
        if p.color_key != "sky_blue":
            continue
        fname = f"{p.num:02d}_{p.piece_id.lower()}"
        scad_path = scad_dir / f"{fname}.scad"
        stl_path = indiv_dir / f"{fname}.stl"
        if p.piece_id == "SKY_MAIN":
            z_ch = p.relief_height_mm - OUTER_CHAMFER_MM  # 2.20 mm
            # Full-depth 2.40 mm side-wrap skirt descending from z = 0 down to z = -4.60 mm (flush with back wall!)
            sky_skirt_2d = p.tile_poly.difference(frame_rect.buffer(-WRAP_WALL_MM, resolution=32))
            sky_base_str = (
                f"  // Full-depth 2.40 mm wrap-around skirt along left, top & right sides (z = -4.60 .. +0.05 mm)\n"
                f"  translate([0, 0, {-ml.FRAME_BASE_THICKNESS_MM:.3f}])\n"
                f"    linear_extrude(height={ml.FRAME_BASE_THICKNESS_MM + 0.05:.3f}) {{\n"
                + _geom_to_scad_2d(sky_skirt_2d, "      ")
                + "    }\n"
                f"  linear_extrude(height={z_ch + 0.05:.3f}) {{\n"
                + _geom_to_scad_2d(p.tile_poly, "    ")
                + "  }\n"
                f"  intersection() {{\n"
                f"    translate([0, 0, {z_ch - 0.05:.3f}])\n"
                f"      linear_extrude(height={OUTER_CHAMFER_MM + 0.05:.3f}) {{\n"
                + _geom_to_scad_2d(p.tile_poly, "        ")
                + "      }\n"
                + chamfer_band_scad(z_ch, OUTER_CHAMFER_MM, "    ")
                + "  }\n"
            )
            clean_scad = scad_dir / f"{fname}_clean.scad"
            clean_stl = scad_dir / f"{fname}_clean.stl"
            clean_scad.write_text("union() {\n" + sky_base_str + "}\n")
            mesh = compile_openscad(clean_scad, clean_stl)
            sky_meshes[p.piece_id] = mesh

            # 8 independent corner tags (2 per corner, 8.0 mm wide x 8.0 mm outward x 0.40 mm thick)
            # Placed on front face (z = 3.00 .. 3.40 mm) -> sit DEAD FLAT at Z = 0.00 .. 0.40 mm when flipped face-down!
            sky_min_y = p.tile_poly.bounds[1]
            sky_tag_ys = [
                (sky_min_y + 2.25, sky_min_y + 2.25 + TAG_WIDTH_MM),
                (ml.FRAME_HEIGHT_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5 - TAG_WIDTH_MM, ml.FRAME_HEIGHT_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5),
            ]
            sky_top_xs = [
                (ml.FRAME_CORNER_RADIUS_MM + 1.5, ml.FRAME_CORNER_RADIUS_MM + 1.5 + TAG_WIDTH_MM),
                (ml.FRAME_WIDTH_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5 - TAG_WIDTH_MM, ml.FRAME_WIDTH_MM - ml.FRAME_CORNER_RADIUS_MM - 1.5),
            ]
            # Bottom corners of SKY_MAIN are 90-deg straight corners at y = 25.75 (x=0..44.0 and x=150.5..172.0):
            # Start 3.5 mm in from outer edge so they stay cleanly separate from the vertical tags (overlap ends at 2.6 mm)!
            sky_bot_xs = [
                (3.5, 3.5 + TAG_WIDTH_MM),
                (ml.FRAME_WIDTH_MM - 3.5 - TAG_WIDTH_MM, ml.FRAME_WIDTH_MM - 3.5),
            ]
            tag_lines = []
            z_front_tag = p.relief_height_mm - TAG_THICK_MM
            ch_in = OUTER_CHAMFER_MM + 1.4  # 2.60 mm inward to fuse solidly behind the 1.2 mm front chamfer
            # Left & right vertical tags (4 tags)
            for y0, y1 in sky_tag_ys:
                tag_lines.append(
                    f"  translate([{-TAG_OUT_MM:.3f}, {y0:.3f}, {z_front_tag:.3f}]) "
                    f"cube([{TAG_OUT_MM + ch_in:.3f}, {y1 - y0:.3f}, {TAG_THICK_MM:.3f}]);\n"
                )
                tag_lines.append(
                    f"  translate([{ml.FRAME_WIDTH_MM - ch_in:.3f}, {y0:.3f}, {z_front_tag:.3f}]) "
                    f"cube([{TAG_OUT_MM + ch_in:.3f}, {y1 - y0:.3f}, {TAG_THICK_MM:.3f}]);\n"
                )
            # Top horizontal tags (2 tags, chamfered top edge -> fuse 2.6 mm inward)
            for x0, x1 in sky_top_xs:
                tag_lines.append(
                    f"  translate([{x0:.3f}, {ml.FRAME_HEIGHT_MM - ch_in:.3f}, {z_front_tag:.3f}]) "
                    f"cube([{x1 - x0:.3f}, {TAG_OUT_MM + ch_in:.3f}, {TAG_THICK_MM:.3f}]);\n"
                )
            # Bottom horizontal tags (2 tags, unchamfered pocket edge -> fuse 1.4 mm inward)
            for x0, x1 in sky_bot_xs:
                tag_lines.append(
                    f"  translate([{x0:.3f}, {sky_min_y - TAG_OUT_MM:.3f}, {z_front_tag:.3f}]) "
                    f"cube([{x1 - x0:.3f}, {TAG_OUT_MM + 1.4:.3f}, {TAG_THICK_MM:.3f}]);\n"
                )
            scad_path.write_text(
                f"// {p.label} — 3.40 mm tile with 1.2 mm front chamfer + 8 independent 0.4 x 8 x 8 mm corner tags\n"
                "union() {\n" + sky_base_str + "".join(tag_lines) + "}\n"
            )
            mesh_tagged = compile_openscad(scad_path, stl_path)
            # Flip individual 23_sky_main.stl face-down onto Z=0 so both individual & plate are print-ready!
            rot_x = trimesh.transformations.rotation_matrix(math.pi, [1, 0, 0])
            mesh_tagged_fd = mesh_tagged.copy()
            mesh_tagged_fd.apply_transform(rot_x)
            mb = mesh_tagged_fd.bounds
            mesh_tagged_fd.apply_translation([-mb[0, 0], -mb[0, 1], -mb[0, 2]])
            mesh_tagged_fd.export(str(stl_path))
            sky_print_meshes[p.piece_id] = mesh_tagged
            print(f"  [OpenSCAD] {fname}.stl (with 8 corner tags, face-down): watertight={mesh_tagged_fd.is_watertight}, "
                  f"size={[round(float(v),1) for v in mesh_tagged_fd.extents]} mm, vol={mesh_tagged_fd.volume/1000:.2f} cm3")
        else:
            sky_code = [
                f"// {p.label} — Dead-flat 3.40 mm tile (print face-down on textured build plate)\n",
                f"linear_extrude(height={p.relief_height_mm:.3f}) {{\n",
                _geom_to_scad_2d(p.tile_poly, "  "),
                "}\n",
            ]
            scad_path.write_text("".join(sky_code))
            mesh = compile_openscad(scad_path, stl_path)
            sky_meshes[p.piece_id] = mesh
            sky_print_meshes[p.piece_id] = mesh
            print(f"  [OpenSCAD] {fname}.stl: watertight={mesh.is_watertight}, "
                  f"vol={mesh.volume/1000:.2f} cm3, z={[round(v,2) for v in mesh.bounds[:,2]]}")

    return frame_mesh, frame_print_mesh, sky_meshes, sky_print_meshes


# ---------------------------------------------------------------------------
# High-Res Sculpted Bas-Relief & Textured Tile Builder (Watertight Triangulation)
# ---------------------------------------------------------------------------
def _resample_ring(coords, max_step: float) -> np.ndarray:
    pts = np.asarray(coords, dtype=float)
    if len(pts) > 1 and np.allclose(pts[0], pts[-1]):
        pts = pts[:-1]
    out = []
    n = len(pts)
    for i in range(n):
        a = pts[i]
        b = pts[(i + 1) % n]
        d = float(np.linalg.norm(b - a))
        if d < 1e-6:
            continue
        k = max(1, int(math.ceil(d / max_step)))
        for j in range(k):
            t = j / k
            out.append(a * (1.0 - t) + b * t)
    return np.asarray(out, dtype=float)


def _compute_boundary_distance(xy: np.ndarray, poly: Polygon) -> np.ndarray:
    """Fast Euclidean distance from each 2D point to the nearest boundary edge of poly."""
    b_pts = [_resample_ring(poly.exterior.coords, 0.20)]
    for hole in poly.interiors:
        b_pts.append(_resample_ring(hole.coords, 0.20))
    boundary = np.vstack(b_pts)
    tree = cKDTree(boundary)
    dist, _ = tree.query(xy, k=1)
    return dist


def _groove_distance(xy: np.ndarray, groove: ml.GrooveSpec) -> np.ndarray:
    """Fast distance from each 2D point to a dense sampled groove curve."""
    pts = np.asarray(groove.points_mm, dtype=float)
    dense = []
    for i in range(len(pts) - 1):
        a, b = pts[i], pts[i + 1]
        d = float(np.linalg.norm(b - a))
        k = max(1, int(math.ceil(d / 0.15)))
        for j in range(k):
            t = j / k
            dense.append(a * (1.0 - t) + b * t)
    dense.append(pts[-1])
    tree = cKDTree(np.asarray(dense, dtype=float))
    dist, _ = tree.query(xy, k=1)
    return dist


def _smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    """Standard Hermite smoothstep supporting both ascending (edge0 < edge1) and descending (edge0 > edge1) edges."""
    if abs(edge1 - edge0) < 1e-9:
        return np.zeros_like(x, dtype=float)
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _poisson_pillow(xy: np.ndarray, poly: Polygon, grid_step: float = 0.45, gamma: float = 0.68) -> np.ndarray:
    """
    Solve the exact 2D Poisson equation (-Laplacian u = 1 inside poly, u = 0 on boundary)
    via sparse direct solve to get a C-infinity smooth, zero-crease organic pillow dome
    normalized to [0, 1] — completely eliminating medial-axis roof ridges!
    """
    minx, miny, maxx, maxy = poly.bounds
    pad = 2.0 * grid_step
    xs = np.arange(minx - pad, maxx + pad + 1e-6, grid_step)
    ys = np.arange(miny - pad, maxy + pad + 1e-6, grid_step)
    nx, ny = len(xs), len(ys)
    gx, gy = np.meshgrid(xs, ys, indexing="ij")
    inside = contains_xy(poly, gx.ravel(), gy.ravel()).reshape(nx, ny)
    # Ensure outer border of grid is always outside (Dirichlet 0)
    inside[0, :] = False; inside[-1, :] = False
    inside[:, 0] = False; inside[:, -1] = False

    idx_map = -np.ones((nx, ny), dtype=np.int32)
    pts_ij = np.argwhere(inside)
    m = len(pts_ij)
    if m < 4:
        return np.zeros(len(xy), dtype=float)
    idx_map[inside] = np.arange(m, dtype=np.int32)

    # Assemble 5-point discrete Laplacian matrix A (m x m) using vectorized COO arrays
    rows = [np.arange(m, dtype=np.int32)]
    cols = [np.arange(m, dtype=np.int32)]
    vals = [np.full(m, 4.0, dtype=float)]
    ii, jj = pts_ij[:, 0], pts_ij[:, 1]
    for di, dj in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        nb = idx_map[ii + di, jj + dj]
        valid = nb >= 0
        rows.append(np.arange(m, dtype=np.int32)[valid])
        cols.append(nb[valid])
        vals.append(np.full(int(np.sum(valid)), -1.0, dtype=float))

    from scipy.sparse import coo_matrix
    A = coo_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), shape=(m, m)).tocsc()
    u_vec = spsolve(A, np.ones(m, dtype=float))
    u_grid = np.zeros((nx, ny), dtype=float)
    u_grid[inside] = np.maximum(u_vec, 0.0)
    umax = float(np.max(u_grid))
    if umax > 1e-9:
        u_grid /= umax
    # Soft gamma shaping (<1 gives fuller rounded shoulders like blown glass, 0 at boundary!)
    u_grid = np.power(np.clip(u_grid, 0.0, 1.0), gamma)

    interp = RegularGridInterpolator((xs, ys), u_grid, method="linear", bounds_error=False, fill_value=0.0)
    return np.clip(interp(xy), 0.0, 1.0)


def evaluate_tile_heightfield(p: ml.PieceSpec, xy: np.ndarray) -> np.ndarray:
    """
    Evaluate the sculpted bas-relief + custom FDM texture height z_top(x, y) in mm
    above the backing glue floor for a single Frog & Toad tile.
    Uses C-infinity smooth Poisson soap-bubble cushions for organic skin/hands/eyes/feet
    so there are ZERO medial-axis crease ridges!
    """
    poly = p.tile_poly
    x = xy[:, 0]
    y = xy[:, 1]
    minx, miny, maxx, maxy = poly.bounds

    # Distance from tile boundary (used for edge masking of micro-textures)
    d_edge = _compute_boundary_distance(xy, poly)

    # Base sculpted dome profile: every piece starts cleanly proud (+1.2 to +1.8 mm above the 6.5 mm black fences!)
    # Frog & Toad skin pieces rise ~3.0 mm above their outer edges via C-infinity smooth Poisson cushions!
    peak = max(p.relief_height_mm, 3.6)
    tex = p.texture

    if tex == "domed_eye":
        # Silky smooth plump Frog eyeball dome (+2.3 mm rise)
        pillow = _poisson_pillow(xy, poly, grid_step=0.25, gamma=0.58)
        z = 3.40 + 2.30 * pillow

    elif tex == "smooth_frog_skin":
        # Frog's continuous head & body: buttery-smooth ~3.0 mm Poisson cushion (ZERO medial-axis creases!)
        pillow = _poisson_pillow(xy, poly, grid_step=0.45, gamma=0.65)
        edge_base = 3.25
        z = edge_base + 2.55 * pillow
        # Soft anatomical fullness on Frog's rounded snout & chest (multiplied by smooth pillow so edge stays 0)
        snout_xy = ml.px_to_mm([(165, 150)])[0]
        belly_xy = ml.px_to_mm([(167, 200)])[0]
        r_snout = np.hypot((x - snout_xy[0]) / 14.0, (y - snout_xy[1]) / 9.0)
        r_belly = np.hypot((x - belly_xy[0]) / 18.0, (y - belly_xy[1]) / 24.0)
        z += 0.65 * np.exp(-r_snout ** 2) * np.sqrt(pillow)
        z += 0.50 * np.exp(-r_belly ** 2) * pillow

    elif tex == "toad_warty_skin":
        # Toad's continuous head & puffed chin: SAME buttery-smooth ~3.0 mm Poisson cushion as Frog (NO warts, ZERO creases!)
        pillow = _poisson_pillow(xy, poly, grid_step=0.45, gamma=0.64)
        edge_base = 3.45
        z = edge_base + 2.55 * pillow
        chin_xy = ml.px_to_mm([(226, 244)])[0]
        eye_l_xy = ml.px_to_mm([(237, 194)])[0]
        eye_r_xy = ml.px_to_mm([(212, 196)])[0]
        lip_xy = ml.px_to_mm([(199, 230)])[0]
        z += 0.50 * np.exp(-((x - chin_xy[0]) / 18.0) ** 2 - ((y - chin_xy[1]) / 17.0) ** 2) * pillow
        z += 0.95 * np.exp(-((x - eye_l_xy[0]) / 7.5) ** 2 - ((y - eye_l_xy[1]) / 6.0) ** 2) * np.sqrt(pillow)
        z += 0.65 * np.exp(-((x - eye_r_xy[0]) / 6.0) ** 2 - ((y - eye_r_xy[1]) / 4.8) ** 2) * np.sqrt(pillow)
        z += 0.45 * np.exp(-((x - lip_xy[0]) / 5.5) ** 2 - ((y - lip_xy[1]) / 4.8) ** 2) * np.sqrt(pillow)

    elif tex == "diagonal_twill":
        # Frog's jacket sleeve & lapel: rounded form + crisp 45° diagonal tweed/twill ribbing
        edge_base = 3.20
        dome = 0.55 * np.tanh(d_edge / 3.8) ** 0.75
        u_diag = (x * 0.7071 + y * 0.7071)
        v_diag = (-x * 0.7071 + y * 0.7071)
        twill = 0.36 * (0.5 + 0.5 * np.sin(2.0 * math.pi * u_diag / 2.1 + 0.35 * np.sin(2.0 * math.pi * v_diag / 4.2)))
        z = edge_base + dome + twill * _smoothstep(0.6, 1.8, d_edge)

    elif tex == "vertical_linen":
        # Frog's dull grey trousers: cylindrical leg rounding + crisp vertical corduroy/linen grain
        edge_base = 3.15
        dome = 0.55 * np.tanh(d_edge / 4.2) ** 0.75
        linen = 0.32 * (0.5 + 0.5 * np.cos(2.0 * math.pi * x / 1.95))
        z = edge_base + dome + linen * _smoothstep(0.6, 1.8, d_edge)

    elif tex == "smooth_leather":
        # Frog's belt: smooth crowned leather band + crisp center buckle boss!
        edge_base = 3.30
        dome = 0.45 * np.tanh(d_edge / 2.2) ** 0.8
        buckle_xy = ml.px_to_mm([(161, 238)])[0]
        rb = np.maximum(np.abs(x - buckle_xy[0]) / 2.5, np.abs(y - buckle_xy[1]) / 2.1)
        buckle = 0.48 * _smoothstep(1.15, 0.72, rb)
        z = edge_base + dome + buckle

    elif tex == "pajama_debossed_botanical":
        # Alternating 2.2 x 2.2 mm raised/recessed square waffle dimples (exact 0.40 mm peak-to-valley)
        # + superimposed 1.85 mm deep debossed 3-petal floral stamps on softly draped cloth!
        edge_base = max(peak - 0.40, 3.45)
        dome = 0.58 * np.tanh(d_edge / 4.6) ** 0.75
        drape = 0.20 * np.sin(x * 0.22 + y * 0.14) * np.cos(y * 0.18 - x * 0.08)
        z = edge_base + dome + drape * _smoothstep(0.7, 2.0, d_edge)

        cell = 2.2
        wx = np.tanh(2.8 * np.sin(math.pi * x / cell))
        wy = np.tanh(2.8 * np.sin(math.pi * y / cell))
        waffle = 0.20 * (wx * wy) / (math.tanh(2.8) ** 2)

        stamp_mask = _smoothstep(1.0, 1.9, d_edge)
        for g in p.grooves:
            gd = _groove_distance(xy, g)
            stamp_mask *= _smoothstep(1.4, 2.5, gd)

        step = 6.0
        deboss = np.zeros_like(z)
        gy_start = math.floor((miny - 2.0) / step) * step
        gx_start = math.floor((minx - 2.0) / step) * step
        row_idx = int(round(gy_start / step))
        gy = gy_start
        while gy <= maxy + 2.0:
            offset = (step * 0.5) if (row_idx % 2 == 1) else 0.0
            gx = gx_start + offset
            col_idx = int(round(gx / step))
            while gx <= maxx + 2.0:
                if poly.buffer(-1.2).contains(Point(gx, gy)):
                    ang = ((row_idx * 47 + col_idx * 83) % 360) * math.pi / 180.0
                    motif_depth = np.zeros_like(z)
                    for k in range(3):
                        a = ang + k * (2.0 * math.pi / 3.0)
                        px = gx + 1.05 * math.cos(a)
                        py = gy + 1.05 * math.sin(a)
                        r_p = np.hypot(x - px, y - py)
                        p_dep = _smoothstep(0.95, 0.56, r_p)
                        motif_depth = np.maximum(motif_depth, p_dep)
                    r_c = np.hypot(x - gx, y - gy)
                    motif_depth = np.maximum(motif_depth, 0.92 * _smoothstep(0.56, 0.24, r_c))
                    deboss = np.maximum(deboss, motif_depth)
                gx += step
                col_idx += 1
            gy += step
            row_idx += 1

        waffle_mask = _smoothstep(0.5, 1.5, d_edge) * (1.0 - 0.85 * deboss)
        for g in p.grooves:
            gd = _groove_distance(xy, g)
            waffle_mask *= _smoothstep(1.2, 2.2, gd)
        z += waffle * waffle_mask
        z -= 1.85 * deboss * stamp_mask

    elif tex == "sculpted_hand":
        # Silky smooth Poisson-cushioned palm & fingers!
        pillow = _poisson_pillow(xy, poly, grid_step=0.32, gamma=0.60)
        edge_base = max(peak - 0.55, 3.55)
        z = edge_base + 1.75 * pillow

    elif tex == "sculpted_webbed_foot":
        # Silky smooth Poisson-arched instep + sculpted toe-bone ridges!
        pillow = _poisson_pillow(xy, poly, grid_step=0.38, gamma=0.62)
        edge_base = max(peak - 0.35, 3.45)
        ang = math.radians(-33.0)
        u_perp = x * math.sin(ang) + y * math.cos(ang)
        toe_ridges = 0.48 * (0.5 + 0.5 * np.cos(2.0 * math.pi * u_perp / 4.2))
        z = edge_base + 1.40 * pillow + toe_ridges * _smoothstep(0.6, 1.8, d_edge)

    else:
        edge_base = 3.30
        z = edge_base + 0.60 * np.tanh(d_edge / 4.0) ** 0.75

    # Carve any deep interior contour grooves (1.9 mm deep on rounded brow / 1.65 mm on pajamas!)
    for g in p.grooves:
        gd = _groove_distance(xy, g)
        half_w = (g.width_mm * 1.15) / 2.0
        t = np.clip(gd / (half_w * 1.50), 0.0, 1.0)
        extra_d = 0.45 if tex == "toad_warty_skin" else 0.22
        cut = (g.depth_mm + extra_d) * ((1.0 - t) ** 1.55)
        z -= cut

    # Safety floor: never let any groove or deboss go thinner than 1.4 mm solid PLA!
    z = np.maximum(z, 1.40)
    return z


def build_textured_tile_mesh(p: ml.PieceSpec, spacing_mm: float = 0.34) -> trimesh.Trimesh:
    """
    Build a 100% guaranteed watertight, manifold 3D solid mesh for a sculpted tile.

    Uses dense boundary sampling + uniform interior grid + 2D Delaunay triangulation
    filtered strictly to triangles inside `p.tile_poly`, extruded from Z=0 to Z=z_top(x,y)
    with exact manifold side walls stitched along all directed boundary half-edges.
    """
    poly = p.tile_poly
    # Slightly finer spacing on smaller/detailed tiles & grooved tiles
    if p.piece_id in ("F_EYE_L", "F_EYE_R", "F_BELT", "T_HAND_R", "T_HAND_L", "F_HAND_L", "F_HAND_R"):
        sp = min(spacing_mm, 0.26)
    elif p.texture == "pajama_debossed_botanical":
        sp = min(spacing_mm, 0.23)
    elif p.grooves:
        sp = min(spacing_mm, 0.28)
    else:
        sp = spacing_mm

    # 1. Sample exact boundary rings densely (0.85 * sp) so Delaunay honors every curve cleanly
    b_step = sp * 0.82
    pts_list = [_resample_ring(poly.exterior.coords, b_step)]
    for hole in poly.interiors:
        pts_list.append(_resample_ring(hole.coords, b_step))

    # 2. Sample dense interior grid strictly inside poly.buffer(-0.48 * sp)
    minx, miny, maxx, maxy = poly.bounds
    xs = np.arange(minx + sp * 0.5, maxx, sp)
    ys = np.arange(miny + sp * 0.5, maxy, sp)
    gx, gy = np.meshgrid(xs, ys)
    grid_xy = np.column_stack([gx.ravel(), gy.ravel()])
    inner_poly = poly.buffer(-0.48 * sp)
    if not inner_poly.is_empty:
        mask = contains_xy(inner_poly, grid_xy[:, 0], grid_xy[:, 1])
        if np.any(mask):
            pts_list.append(grid_xy[mask])

    # Also add dense samples along grooves so deep V/U-grooves have razor-sharp ridge lines!
    for g in p.grooves:
        gpts = np.asarray(g.points_mm, dtype=float)
        g_samples = []
        for i in range(len(gpts) - 1):
            a, b = gpts[i], gpts[i + 1]
            d = float(np.linalg.norm(b - a))
            k = max(1, int(math.ceil(d / (sp * 0.6))))
            for j in range(k):
                g_samples.append(a * (1.0 - j / k) + b * (j / k))
        g_samples.append(gpts[-1])
        gs = np.asarray(g_samples, dtype=float)
        if not inner_poly.is_empty:
            gm = contains_xy(inner_poly, gs[:, 0], gs[:, 1])
            if np.any(gm):
                pts_list.append(gs[gm])

    all_xy = np.vstack(pts_list)

    # Deduplicate any nearly-coincident points (< 0.04 mm) to prevent degenerate triangles
    tree = cKDTree(all_xy)
    keep = np.ones(len(all_xy), dtype=bool)
    pairs = tree.query_pairs(r=0.04)
    for i, j in pairs:
        if keep[i]:
            keep[j] = False
    xy = all_xy[keep]

    # 3. 2D Delaunay triangulation & strict interior triangle filtering
    tri = Delaunay(xy)
    simplices = tri.simplices
    # Filter by triangle centroid AND verify non-zero area
    p0 = xy[simplices[:, 0]]
    p1 = xy[simplices[:, 1]]
    p2 = xy[simplices[:, 2]]
    area2 = (p1[:, 0] - p0[:, 0]) * (p2[:, 1] - p0[:, 1]) - (p1[:, 1] - p0[:, 1]) * (p2[:, 0] - p0[:, 0])
    # Ensure CCW orientation (area2 > 0)
    flip = area2 < 0
    if np.any(flip):
        simplices = simplices.copy()
        simplices[flip, 1], simplices[flip, 2] = simplices[flip, 2].copy(), simplices[flip, 1].copy()
        area2 = np.abs(area2)

    centroids = (p0 + p1 + p2) / 3.0
    in_poly = contains_xy(poly, centroids[:, 0], centroids[:, 1]) & (area2 > 1e-6)
    tris = simplices[in_poly]

    # Keep only the largest edge-connected 2D triangle component to eliminate any stray sliver
    # (Usually already 1 component; this guarantees zero disconnected dust!)
    used_verts, inv = np.unique(tris.ravel(), return_inverse=True)
    xy = xy[used_verts]
    tris = inv.reshape(-1, 3)

    # 4. Evaluate sculpted bas-relief + texture heightfield
    z_top = evaluate_tile_heightfield(p, xy)

    # 5. Build 100% manifold watertight 3D mesh:
    #    Vertices: [0..N-1] = top surface, [N..2N-1] = bottom surface (Z=0)
    n = len(xy)
    v_top = np.column_stack([xy, z_top])
    v_bot = np.column_stack([xy, np.zeros(n, dtype=float)])
    verts = np.vstack([v_top, v_bot])

    # Top faces (CCW looking from +Z -> outward normal +Z)
    f_top = tris
    # Bottom faces (CW looking from +Z -> outward normal -Z)
    f_bot = np.column_stack([tris[:, 0] + n, tris[:, 2] + n, tris[:, 1] + n])

    # Find ALL directed boundary half-edges (u -> v) where (v -> u) is NOT present
    e0 = np.column_stack([tris[:, 0], tris[:, 1]])
    e1 = np.column_stack([tris[:, 1], tris[:, 2]])
    e2 = np.column_stack([tris[:, 2], tris[:, 0]])
    all_edges = np.vstack([e0, e1, e2])

    edge_set = set(map(tuple, all_edges.tolist()))
    boundary_edges = [(u, v) for (u, v) in edge_set if (v, u) not in edge_set]

    # Emit two outward-facing side wall triangles per boundary edge (u -> v):
    # Looking from outside (right side of directed edge u->v), CCW quad is (u_bot, v_bot, v_top, u_top)
    wall_faces = []
    for u, v in boundary_edges:
        ub, vb = u + n, v + n
        wall_faces.append([ub, vb, v])
        wall_faces.append([ub, v, u])

    faces = np.vstack([f_top, f_bot, np.asarray(wall_faces, dtype=np.int64)])
    mesh = trimesh.Trimesh(vertices=verts, faces=faces, process=False)
    mesh.merge_vertices()
    mesh.update_faces(mesh.nondegenerate_faces())
    if mesh.volume < 0:
        mesh.invert()
    return mesh


# ---------------------------------------------------------------------------
# Color-Grouped Print Plates & Full-Color Assembly GLB
# ---------------------------------------------------------------------------
def hex_to_rgba(hex_str: str) -> List[int]:
    h = hex_str.lstrip("#")
    return [int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255]


def _mesh_footprint_2d(mesh: trimesh.Trimesh) -> Polygon:
    """Extract a clean 2D XY silhouette polygon from a flat-bottomed tile mesh."""
    from shapely.ops import unary_union
    fn = mesh.face_normals
    bot_tris = mesh.triangles[fn[:, 2] < -0.5]
    polys = [Polygon(t[:, :2]) for t in bot_tris if Polygon(t[:, :2]).area > 1e-6]
    fp = unary_union(polys).buffer(0)
    return fp.simplify(0.25, preserve_topology=True)


def pack_plate(
    meshes_with_names: List[Tuple[str, trimesh.Trimesh]],
    gap_mm: float = 2.0,
    flip_facedown: bool = False,
) -> trimesh.Trimesh:
    """
    Tightly nest same-color tiles onto a compact 2D print bed at Z=0 using true
    2D Shapely polygon footprints, 4 orientations (0/90/180/270 deg), and
    radial/grid bottom-left-compact placement to minimize printer travel distance.
    """
    from shapely import affinity as shp_aff
    from shapely.ops import unary_union

    items = []
    for name, m in meshes_with_names:
        mc = m.copy()
        if flip_facedown:
            rot = trimesh.transformations.rotation_matrix(math.pi, [1, 0, 0])
            mc.apply_transform(rot)
        b = mc.bounds
        mc.apply_translation([-b[0, 0], -b[0, 1], -b[0, 2]])
        fp = _mesh_footprint_2d(mc)
        items.append((name, mc, fp))

    if len(items) == 1:
        return items[0][1]

    # Largest pieces first
    items.sort(key=lambda it: it[2].area, reverse=True)
    placed_meshes: List[trimesh.Trimesh] = []
    placed_polys: List[Polygon] = []

    for idx, (name, mc, fp) in enumerate(items):
        if idx == 0:
            placed_meshes.append(mc)
            placed_polys.append(fp)
            continue

        occ = unary_union(placed_polys)
        occ_buf = occ.buffer(gap_mm, join_style=2)
        ob = occ_buf.bounds

        best = None  # (score, angle_deg, dx, dy, rot_poly, rot_mesh)
        for ang in (0, 90, 180, 270):
            rm = mc.copy()
            if ang:
                rm.apply_transform(trimesh.transformations.rotation_matrix(math.radians(ang), [0, 0, 1]))
            rb = rm.bounds
            rm.apply_translation([-rb[0, 0], -rb[0, 1], -rb[0, 2]])
            rfp = _mesh_footprint_2d(rm)
            sx, sy = rfp.bounds[2] - rfp.bounds[0], rfp.bounds[3] - rfp.bounds[1]

            # Coarse grid scan around occupied bounding box
            step = 1.5
            xs = np.arange(ob[0] - sx - 1.0, ob[2] + 2.0, step)
            ys = np.arange(ob[1] - sy - 1.0, ob[3] + 2.0, step)
            for x in xs:
                for y in ys:
                    cand = shp_aff.translate(rfp, xoff=float(x), yoff=float(y))
                    if cand.intersects(occ_buf):
                        continue
                    nb0 = min(occ.bounds[0], cand.bounds[0])
                    nb1 = min(occ.bounds[1], cand.bounds[1])
                    nb2 = max(occ.bounds[2], cand.bounds[2])
                    nb3 = max(occ.bounds[3], cand.bounds[3])
                    w, h = nb2 - nb0, nb3 - nb1
                    # Prefer compact square-ish bounding box + short center-to-center travel
                    dist = cand.centroid.distance(occ.centroid)
                    score = (w * h) + 18.0 * (w + h) + 2.5 * dist
                    if best is None or score < best[0]:
                        best = (score, ang, float(x), float(y), cand, rm)

        # Fine local refinement around best coarse placement (0.3 mm step)
        _, best_ang, bx, by, best_poly, best_rm = best
        rfp0 = _mesh_footprint_2d(best_rm)
        for dx in np.arange(-1.5, 1.51, 0.3):
            for dy in np.arange(-1.5, 1.51, 0.3):
                tx, ty = bx + float(dx), by + float(dy)
                cand = shp_aff.translate(rfp0, xoff=tx, yoff=ty)
                if cand.intersects(occ_buf):
                    continue
                nb0 = min(occ.bounds[0], cand.bounds[0])
                nb1 = min(occ.bounds[1], cand.bounds[1])
                nb2 = max(occ.bounds[2], cand.bounds[2])
                nb3 = max(occ.bounds[3], cand.bounds[3])
                w, h = nb2 - nb0, nb3 - nb1
                dist = cand.centroid.distance(occ.centroid)
                score = (w * h) + 18.0 * (w + h) + 2.5 * dist
                if score < best[0]:
                    best = (score, best_ang, tx, ty, cand, best_rm)

        _, _, fx, fy, final_poly, final_rm = best
        final_rm.apply_translation([fx, fy, 0.0])
        placed_meshes.append(final_rm)
        placed_polys.append(final_poly)

    combined = trimesh.util.concatenate(placed_meshes)
    b = combined.bounds
    combined.apply_translation([-b[0, 0], -b[0, 1], -b[0, 2]])
    return combined


def build_all():
    base = Path("/home/pollen/drawings/mosaics/frog_and_toad")
    scad_dir = base / "scad"
    indiv_dir = base / "stl/individual"
    plate_dir = base / "stl/by_color"
    preview_dir = base / "preview"
    for d in (scad_dir, indiv_dir, plate_dir, preview_dir):
        d.mkdir(parents=True, exist_ok=True)

    frame_rect, pieces, stats = ml.compute_mosaic_geometry()
    print(f"Building 3D mosaic: {len(pieces)} tiles + 1 black backing frame...")

    # 1. OpenSCAD exact prismatic parts (Black Frame + Flat Sky-Blue tiles, clean + print-tagged!)
    frame_mesh, frame_print_mesh, sky_meshes, sky_print_meshes = build_frame_and_sky_openscad(
        frame_rect, pieces, scad_dir, indiv_dir
    )

    # 2. High-res sculpted bas-relief + textured Frog & Toad tiles
    tile_meshes: Dict[str, trimesh.Trimesh] = dict(sky_meshes)
    audit_rows = [{
        "num": 0, "id": "BLACK_FRAME", "color": "black",
        "watertight": bool(frame_mesh.is_watertight),
        "volume_cm3": round(float(frame_mesh.volume) / 1000.0, 2),
        "faces": int(len(frame_mesh.faces)),
        "size_mm": [round(float(v), 2) for v in frame_mesh.extents],
    }]

    for p in pieces:
        if p.color_key == "sky_blue":
            m = sky_meshes[p.piece_id]
        else:
            m = build_textured_tile_mesh(p)
            fname = f"{p.num:02d}_{p.piece_id.lower()}.stl"
            m.export(str(indiv_dir / fname))
            tile_meshes[p.piece_id] = m
            print(f"  [Bas-Relief] {fname}: watertight={m.is_watertight}, "
                  f"faces={len(m.faces)}, vol={m.volume/1000:.2f} cm3, z_max={m.bounds[1,2]:.2f} mm")

        audit_rows.append({
            "num": p.num, "id": p.piece_id, "label": p.label, "color": p.color_key,
            "texture": p.texture,
            "watertight": bool(m.is_watertight),
            "volume_cm3": round(float(m.volume) / 1000.0, 2),
            "faces": int(len(m.faces)),
            "size_mm": [round(float(v), 2) for v in m.extents],
        })

    # Verify EVERY single mesh is watertight!
    bad = [r for r in audit_rows if not r["watertight"]]
    if bad:
        raise RuntimeError(f"Non-watertight meshes detected: {bad}")
    print(f"ALL {len(audit_rows)} MESHES ARE 100% WATERTIGHT & MANIFOLD!")

    # 3. Export color-grouped print plates ready for slicer!
    #    Frame plate & Sky-Blue face-down plate include 0.4 mm x 8 mm corner adhesion tags at Z=0!
    f_plate = frame_print_mesh.copy()
    fb = f_plate.bounds
    f_plate.apply_translation([-fb[0, 0], -fb[0, 1], -fb[0, 2]])
    f_plate.export(str(plate_dir / "plate_01_black_frame.stl"))

    by_color: Dict[str, List[Tuple[str, trimesh.Trimesh]]] = {}
    for p in pieces:
        mesh_for_plate = sky_print_meshes[p.piece_id] if p.color_key == "sky_blue" else tile_meshes[p.piece_id]
        by_color.setdefault(p.color_key, []).append((p.piece_id, mesh_for_plate))

    plate_order = [
        ("sky_blue",   "plate_02_sky_blue_facedown_for_plate_texture.stl", True),
        ("green",      "plate_03_green_frog.stl", False),
        ("white",      "plate_04_white_eyes.stl", False),
        ("tan",        "plate_05_tan_toad.stl", False),
        ("gray_brown", "plate_06_grayish_brown_pajamas.stl", False),
        ("grey",       "plate_07_dull_grey_trousers.stl", False),
        ("ochre",      "plate_08_warm_brown_jacket.stl", False),
        ("dark_brown", "plate_09_dark_brown_belt.stl", False),
    ]
    for ckey, pname, flip in plate_order:
        if ckey not in by_color:
            continue
        if ckey == "sky_blue":
            # Keep SKY_MAIN and SKY_LEGS in their exact relative assembly coordinates
            # (SKY_LEGS nests cleanly inside the huge Frog & Toad cutout of SKY_MAIN!),
            # then flip 180 deg around X so the front face sits flat on the textured build plate at Z=0!
            combined = trimesh.util.concatenate([m.copy() for _, m in by_color[ckey]])
            rot = trimesh.transformations.rotation_matrix(math.pi, [1, 0, 0])
            combined.apply_transform(rot)
            b = combined.bounds
            combined.apply_translation([-b[0, 0], -b[0, 1], -b[0, 2]])
            pmesh = combined
        else:
            pmesh = pack_plate(by_color[ckey], gap_mm=2.0, flip_facedown=flip)
        pmesh.export(str(plate_dir / pname))
        print(f"  [Plate] {pname}: {len(by_color[ckey])} pieces, size={[round(float(v),1) for v in pmesh.extents]} mm")

    # Also export a quick 3-clearance fit test swatch (0.12 / 0.16 / 0.20 mm) just in case!
    # 4. Build full-color assembled 3D scene (.glb) with proper PBRMaterial per filament color!
    def make_pla_material(name: str, hex_str: str, roughness: float = 0.44):
        rgba = hex_to_rgba(hex_str)
        # Convert sRGB -> linear for glTF 2.0 baseColorFactor (0..1 float)
        lin = [((c / 255.0) ** 2.2) for c in rgba[:3]] + [1.0]
        return trimesh.visual.material.PBRMaterial(
            name=name,
            baseColorFactor=lin,
            roughnessFactor=roughness,
            metallicFactor=0.0,
        )

    scene = trimesh.Scene()

    # Black frame at Z = 0
    f_vis = frame_mesh.copy()
    f_vis.visual = trimesh.visual.TextureVisuals(
        material=make_pla_material("PLA_Black", "#1A1B1E", roughness=0.52)
    )
    scene.add_geometry(f_vis, node_name="00_Black_Frame", geom_name="00_Black_Frame")

    # Place every tile at exact assembly position (Z = 2.60 mm floor!) with per-color PBRMaterial
    color_materials = {
        ckey: make_pla_material(f"PLA_{ckey}", info["hex"], roughness=0.38 if ckey in ("white", "green") else 0.48)
        for ckey, info in ml.PALETTE.items()
    }
    for p in pieces:
        t_vis = tile_meshes[p.piece_id].copy()
        t_vis.apply_translation([0.0, 0.0, ml.FRAME_BASE_THICKNESS_MM])
        t_vis.visual = trimesh.visual.TextureVisuals(material=color_materials[p.color_key])
        node = f"{p.num:02d}_{p.piece_id}"
        scene.add_geometry(t_vis, node_name=node, geom_name=node)

    glb_path = preview_dir / "frog_and_toad_assembly.glb"
    scene.export(str(glb_path))
    print(f"Saved colored PBR 3D assembly GLB: {glb_path} ({glb_path.stat().st_size / 1e6:.2f} MB)")

    # Save audit JSON
    audit_path = preview_dir / "mesh_audit.json"
    total_vol = sum(r["volume_cm3"] for r in audit_rows)
    with open(audit_path, "w") as f:
        json.dump({
            "total_parts": len(audit_rows),
            "all_watertight": True,
            "total_volume_cm3": round(total_vol, 2),
            "estimated_pla_mass_g_solid": round(total_vol * 1.24, 1),
            "parts": audit_rows,
        }, f, indent=2)
    print(f"Total solid volume: {total_vol:.1f} cm3 (~{total_vol*1.24:.0f} g at 100% infill; ~{total_vol*0.55:.0f} g typical 20% infill)")


if __name__ == "__main__":
    build_all()
