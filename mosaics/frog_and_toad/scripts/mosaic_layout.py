#!/usr/bin/env python3
"""
Parametric 2D stained-glass mosaic layout for Frog & Toad (8" / 203.2 mm frame).

Revision 3:
- Frog's mouth corner groove curves gently UPWARD like a smile (matching original).
- Toad's entire face + chin is ONE continuous tan piece (T_HEAD):
    * Both eyes (right eye peeking cleanly beside his raised hand + prominent left eye)
      sit side-by-side atop his head with deep carved closed-eyelid grooves.
    * Far-right bump stays his natural ear/cheek contour (NOT an eye).
    * Curved mouth is a partial-width black cutout stopping cleanly inside both cheeks
      so the entire face stays one solid piece (just like Frog's mouth).
- Both figures shifted DOWN by 3.0 mm away from the top of the frame.
- Sky-blue background pieces cover the frame field and wrap around the sides,
  leaving a crisp 3.6 mm outer black border, top-center black nail boss (5.0 mm
  through-hole), and 1.10 mm black leading walls separating all colored pieces.
"""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
from shapely.geometry import Polygon, MultiPolygon, Point, LineString, box
from shapely.ops import unary_union
from shapely.validation import make_valid


# ---------------------------------------------------------------------------
# Global physical & manufacturing parameters (mm)
# ---------------------------------------------------------------------------
FRAME_HEIGHT_MM = 203.2          # 8.00 inches exact
FRAME_WIDTH_MM = 172.0           # 6.77 inches
FRAME_EDGE_THICKNESS_MM = 6.0    # Flush 6.0 mm surface at edges & leading
FRAME_BASE_THICKNESS_MM = 2.6    # Backing floor thickness under glued tiles
OUTER_BORDER_MM = 3.6            # Crisp outer black frame rim around sky-blue
CLEARANCE_MM = 0.16              # XY clearance per side around every tile
LEADING_HALF_MM = 0.55           # 1.10 mm minimum black leading wall between tiles
CORNER_SMOOTH_MM = 0.35          # Small corner rounding for 0.4 mm nozzle

# Top-center hanging through-hole (clean cylindrical bore through 6.0 mm border)
HANG_HOLE_X_MM = FRAME_WIDTH_MM / 2.0
HANG_HOLE_Y_MM = FRAME_HEIGHT_MM - 9.0   # 9.0 mm below top edge
HANG_HOLE_DIAMETER_MM = 5.0              # 5.0 mm through-hole for wall nail
HANG_BOSS_RADIUS_MM = 5.2                # Solid black collar around through-hole

# Mapping from source.jpg pixel coords (x_px, y_px) -> frame coords (x_mm, y_mm)
SRC_X_MIN, SRC_X_MAX = 66.0, 286.0
SRC_Y_MIN, SRC_Y_MAX = 129.0, 388.0

# Keep exact figure scale from Rev 2, shifted DOWN by 3.0 mm!
ART_HEIGHT_MM = 175.0
TOP_MARGIN_MM = 21.0             # Was 18.0 mm -> shifted down 3.0 mm
BOTTOM_MARGIN_MM = FRAME_HEIGHT_MM - TOP_MARGIN_MM - ART_HEIGHT_MM  # 7.2 mm
MM_PER_PX = ART_HEIGHT_MM / (SRC_Y_MAX - SRC_Y_MIN)                 # ~0.6757 mm/px
ART_WIDTH_MM = (SRC_X_MAX - SRC_X_MIN) * MM_PER_PX                  # ~148.65 mm
LEFT_MARGIN_MM = (FRAME_WIDTH_MM - ART_WIDTH_MM) / 2.0              # ~11.68 mm


def px_to_mm(pts_px: List[Tuple[float, float]]) -> List[Tuple[float, float]]:
    out = []
    for x, y in pts_px:
        xm = LEFT_MARGIN_MM + (x - SRC_X_MIN) * MM_PER_PX
        ym = BOTTOM_MARGIN_MM + (SRC_Y_MAX - y) * MM_PER_PX
        out.append((xm, ym))
    return out


def mm_to_px(pts_mm: List[Tuple[float, float]]) -> List[Tuple[float, float]]:
    out = []
    for xm, ym in pts_mm:
        x = SRC_X_MIN + (xm - LEFT_MARGIN_MM) / MM_PER_PX
        y = SRC_Y_MAX - (ym - BOTTOM_MARGIN_MM) / MM_PER_PX
        out.append((x, y))
    return out


def catmull_rom_closed(points: List[Tuple[float, float]], samples_per_seg: int = 12, alpha: float = 0.5) -> List[Tuple[float, float]]:
    pts = np.asarray(points, dtype=float)
    n = len(pts)
    if n < 3:
        return list(points)
    result: List[Tuple[float, float]] = []
    for i in range(n):
        p0 = pts[(i - 1) % n]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n]

        def tj(ti, pa, pb):
            d = np.linalg.norm(pb - pa)
            return ti + max(d, 1e-4) ** alpha

        t0 = 0.0
        t1 = tj(t0, p0, p1)
        t2 = tj(t1, p1, p2)
        t3 = tj(t2, p2, p3)
        ts = np.linspace(t1, t2, samples_per_seg, endpoint=False)
        for t in ts:
            A1 = (t1 - t) / (t1 - t0) * p0 + (t - t0) / (t1 - t0) * p1
            A2 = (t2 - t) / (t2 - t1) * p1 + (t - t1) / (t2 - t1) * p2
            A3 = (t3 - t) / (t3 - t2) * p2 + (t - t2) / (t3 - t2) * p3
            B1 = (t2 - t) / (t2 - t0) * A1 + (t - t0) / (t2 - t0) * A2
            B2 = (t3 - t) / (t3 - t1) * A2 + (t - t1) / (t3 - t1) * A3
            C = (t2 - t) / (t2 - t1) * B1 + (t - t1) / (t2 - t1) * B2
            result.append((float(C[0]), float(C[1])))
    return result


def catmull_rom_open(points: List[Tuple[float, float]], samples_per_seg: int = 12, alpha: float = 0.5) -> List[Tuple[float, float]]:
    pts = np.asarray(points, dtype=float)
    n = len(pts)
    if n < 2:
        return list(points)
    if n == 2:
        return [tuple(pts[0]), tuple(pts[1])]
    p_start = 2 * pts[0] - pts[1]
    p_end = 2 * pts[-1] - pts[-2]
    ext = np.vstack([p_start, pts, p_end])
    result: List[Tuple[float, float]] = []
    for i in range(1, n):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]

        def tj(ti, pa, pb):
            d = np.linalg.norm(pb - pa)
            return ti + max(d, 1e-4) ** alpha

        t0 = 0.0
        t1 = tj(t0, p0, p1)
        t2 = tj(t1, p1, p2)
        t3 = tj(t2, p2, p3)
        ts = np.linspace(t1, t2, samples_per_seg, endpoint=(i == n - 1))
        for t in ts:
            A1 = (t1 - t) / (t1 - t0) * p0 + (t - t0) / (t1 - t0) * p1
            A2 = (t2 - t) / (t2 - t1) * p1 + (t - t1) / (t2 - t1) * p2
            A3 = (t3 - t) / (t3 - t2) * p2 + (t - t2) / (t3 - t2) * p3
            B1 = (t2 - t) / (t2 - t0) * A1 + (t - t0) / (t2 - t0) * A2
            B2 = (t3 - t) / (t3 - t1) * A2 + (t - t1) / (t3 - t1) * A3
            C = (t2 - t) / (t2 - t1) * B1 + (t - t1) / (t2 - t1) * B2
            result.append((float(C[0]), float(C[1])))
    return result


def make_spline_poly(pts_px: List[Tuple[float, float]], smooth: bool = True, samples: int = 10) -> Polygon:
    pts_mm = px_to_mm(pts_px)
    if smooth:
        pts_mm = catmull_rom_closed(pts_mm, samples_per_seg=samples)
    poly = Polygon(pts_mm)
    if not poly.is_valid:
        poly = make_valid(poly)
    if isinstance(poly, MultiPolygon):
        poly = max(poly.geoms, key=lambda g: g.area)
    return poly


def make_stroke_poly(pts_px: List[Tuple[float, float]], width_mm: float = 1.6) -> Polygon:
    pts_mm = catmull_rom_open(px_to_mm(pts_px), samples_per_seg=14)
    return LineString(pts_mm).buffer(width_mm / 2.0, cap_style=1, join_style=1)


@dataclass
class GrooveSpec:
    """Deep carved groove into a single tile without cutting all the way through."""
    label: str
    points_mm: List[Tuple[float, float]]
    width_mm: float = 1.15
    depth_mm: float = 1.45


def make_groove(label: str, pts_px: List[Tuple[float, float]], width_mm: float = 1.15, depth_mm: float = 1.45) -> GrooveSpec:
    pts_mm = catmull_rom_open(px_to_mm(pts_px), samples_per_seg=12)
    return GrooveSpec(label=label, points_mm=pts_mm, width_mm=width_mm, depth_mm=depth_mm)


@dataclass
class PieceSpec:
    piece_id: str
    num: int
    label: str
    color_key: str
    z_order: int                # Higher clips lower (painter's order)
    relief_height_mm: float     # Peak thickness above 2.6 mm floor
    texture: str
    raw_poly: Polygon
    cutouts: List[Polygon] = field(default_factory=list)
    grooves: List[GrooveSpec] = field(default_factory=list)
    pocket_poly: Polygon | None = None
    tile_poly: Polygon | None = None


PALETTE = {
    "sky_blue":   {"name": "Sky Blue PLA (Background)",    "hex": "#8AC3E0"},
    "green":      {"name": "Green PLA (Frog)",             "hex": "#6E9438"},
    "white":      {"name": "White PLA (Eyes)",             "hex": "#F4F2EA"},
    "ochre":      {"name": "Warm Brown PLA (Frog Jacket)", "hex": "#A17429"},
    "dark_brown": {"name": "Dark Brown PLA (Belt)",        "hex": "#5E4325"},
    "grey":       {"name": "Dull Grey PLA (Trousers)",     "hex": "#9B968A"},
    "tan":        {"name": "Tan Brown PLA (Toad)",         "hex": "#C89D54"},
    "gray_brown": {"name": "Grayish-Brown PLA (Pajamas)",  "hex": "#8D8572"},
    "black":      {"name": "Black PLA (Frame & Leading)",  "hex": "#1B1B1D"},
}


def build_raw_pieces() -> List[PieceSpec]:
    """
    Define all foreground Frog & Toad pieces (23 figure pieces).
    Sky-blue background pieces are derived automatically around them!
    """
    pieces: List[PieceSpec] = []

    # -----------------------------------------------------------------------
    # 1. FEET (background figure layer)
    # -----------------------------------------------------------------------
    f_foot_l_pts = [
        (181, 344), (195, 348), (204, 353), (200, 359),
        (190, 366), (174, 376), (166, 380), (160, 379),
        (165, 373), (154, 378), (149, 377), (155, 370),
        (144, 375), (140, 373), (150, 365), (164, 356), (174, 348),
    ]
    pieces.append(PieceSpec(
        "F_FOOT_L", 7, "Frog Left Foot", "green", z_order=10,
        relief_height_mm=3.3, texture="sculpted_webbed_foot",
        raw_poly=make_spline_poly(f_foot_l_pts, smooth=True, samples=8),
    ))

    f_foot_r_pts = [
        (152, 342), (172, 344), (186, 347), (186, 352),
        (170, 358), (150, 366), (138, 373), (131, 374),
        (134, 368), (124, 373), (118, 372), (125, 365),
        (114, 370), (110, 367), (118, 360), (134, 353), (145, 346),
    ]
    pieces.append(PieceSpec(
        "F_FOOT_R", 6, "Frog Right Foot", "green", z_order=12,
        relief_height_mm=3.4, texture="sculpted_webbed_foot",
        raw_poly=make_spline_poly(f_foot_r_pts, smooth=True, samples=8),
    ))

    t_foot_r_pts = [
        (206, 351), (226, 351), (235, 355), (228, 363),
        (212, 374), (199, 383), (193, 382), (198, 375),
        (188, 382), (182, 380), (190, 372), (178, 379),
        (174, 376), (184, 367), (196, 358),
    ]
    pieces.append(PieceSpec(
        "T_FOOT_R", 16, "Toad Right Foot", "tan", z_order=14,
        relief_height_mm=3.6, texture="sculpted_webbed_foot",
        raw_poly=make_spline_poly(t_foot_r_pts, smooth=True, samples=8),
    ))

    t_foot_l_pts = [
        (236, 353), (258, 351), (269, 349), (272, 355),
        (265, 363), (249, 371), (234, 380), (225, 387),
        (219, 386), (224, 379), (213, 387), (208, 385),
        (216, 376), (204, 382), (200, 379), (212, 369), (226, 359),
    ]
    pieces.append(PieceSpec(
        "T_FOOT_L", 17, "Toad Left Foot", "tan", z_order=16,
        relief_height_mm=3.7, texture="sculpted_webbed_foot",
        raw_poly=make_spline_poly(t_foot_l_pts, smooth=True, samples=8),
    ))

    # -----------------------------------------------------------------------
    # 2. FROG'S TROUSERS, JACKET & BELT
    # -----------------------------------------------------------------------
    f_pants_l_pts = [
        (164, 240), (188, 238), (195, 265), (196, 295),
        (195, 326), (193, 348), (180, 347), (176, 325),
        (171, 304), (166, 282), (165, 262),
    ]
    pieces.append(PieceSpec(
        "F_PANTS_L", 12, "Frog Trousers (Left Leg)", "grey", z_order=20,
        relief_height_mm=3.1, texture="vertical_linen",
        raw_poly=make_spline_poly(f_pants_l_pts),
    ))

    f_pants_r_pts = [
        (144, 238), (170, 240), (168, 261), (162, 282),
        (161, 302), (169, 324), (177, 345), (151, 345),
        (153, 325), (144, 306), (140, 286), (141, 263),
    ]
    pieces.append(PieceSpec(
        "F_PANTS_R", 11, "Frog Trousers (Right Leg)", "grey", z_order=22,
        relief_height_mm=3.2, texture="vertical_linen",
        raw_poly=make_spline_poly(f_pants_r_pts),
    ))

    f_belt_pts = [
        (143, 231), (160, 235), (183, 233),
        (184, 241), (160, 243), (143, 239),
    ]
    pieces.append(PieceSpec(
        "F_BELT", 10, "Frog Belt", "dark_brown", z_order=25,
        relief_height_mm=3.4, texture="smooth_leather",
        raw_poly=make_spline_poly(f_belt_pts),
    ))

    f_jacket_tail_pts = [
        (137, 212), (143, 218), (142, 238), (146, 252),
        (141, 258), (133, 255), (129, 245), (133, 230),
    ]
    pieces.append(PieceSpec(
        "F_JACKET_TAIL", 9, "Frog Jacket Lapel", "ochre", z_order=26,
        relief_height_mm=3.3, texture="diagonal_twill",
        raw_poly=make_spline_poly(f_jacket_tail_pts),
    ))

    f_jacket_sleeve_pts = [
        (89, 179), (98, 171), (106, 166), (112, 179),
        (124, 195), (135, 200), (144, 196), (144, 219),
        (134, 223), (121, 216), (109, 200), (96, 188),
    ]
    pieces.append(PieceSpec(
        "F_JACKET_SLEEVE", 8, "Frog Jacket Sleeve", "ochre", z_order=28,
        relief_height_mm=3.3, texture="diagonal_twill",
        raw_poly=make_spline_poly(f_jacket_sleeve_pts),
    ))

    # -----------------------------------------------------------------------
    # 3. FROG'S CONTINUOUS HEAD+BODY, WAVING HAND & EYES
    # -----------------------------------------------------------------------
    f_hand_r_pts = [
        (89, 176), (82, 168), (74, 164), (67, 163), (68, 159),
        (76, 158), (82, 158), (72, 150), (70, 146), (76, 146),
        (85, 152), (80, 140), (80, 135), (85, 136), (92, 148),
        (95, 148), (97, 139), (101, 138), (103, 144), (104, 155),
        (104, 166), (97, 172),
    ]
    pieces.append(PieceSpec(
        "F_HAND_R", 4, "Frog Waving Hand", "green", z_order=30,
        relief_height_mm=3.6, texture="sculpted_hand",
        raw_poly=make_spline_poly(f_hand_r_pts, smooth=True, samples=6),
    ))

    # Continuous green Frog head + body
    f_body_pts = [
        (137, 168), (139, 158), (145, 149), (156, 141),
        (165, 136), (173, 136),
        (191, 133), (197, 140), (199, 148), (206, 156),
        (214, 168), (221, 181), (226, 192),
        (212, 214), (193, 234), (170, 236), (146, 234),
        (141, 218), (140, 197), (141, 184), (139, 176),
    ]
    f_mouth_cutout = make_spline_poly([
        (144, 171), (146, 163), (152, 158), (162, 157),
        (173, 159), (185, 163), (195, 168), (197, 170),
        (185, 170), (170, 171), (156, 173), (147, 173),
    ], smooth=True, samples=10)
    # Smile groove curving gently UPWARD at the corner of Frog's mouth!
    f_mouth_corner_groove = make_groove(
        "Frog upturned smile crease",
        [(195, 169), (202, 173), (209, 173), (213, 169)],
        width_mm=1.15, depth_mm=1.5,
    )
    pieces.append(PieceSpec(
        "F_BODY", 3, "Frog Head & Body (Continuous)", "green", z_order=33,
        relief_height_mm=3.8, texture="smooth_frog_skin",
        raw_poly=make_spline_poly(f_body_pts),
        cutouts=[f_mouth_cutout],
        grooves=[f_mouth_corner_groove],
    ))

    # Frog's white eyes
    f_eye_l_raw = make_spline_poly([
        (142, 148), (142, 140), (149, 134), (159, 134),
        (162, 140), (156, 147), (148, 151),
    ])
    f_pupil_l = make_spline_poly([
        (143, 141), (144, 136), (149, 134), (155, 136), (153, 141), (147, 142),
    ])
    pieces.append(PieceSpec(
        "F_EYE_L", 1, "Frog Right Eye", "white", z_order=38,
        relief_height_mm=4.2, texture="domed_eye",
        raw_poly=f_eye_l_raw, cutouts=[f_pupil_l],
    ))

    f_eye_r_raw = make_spline_poly([
        (170, 143), (172, 134), (179, 129), (189, 131),
        (193, 139), (190, 148), (182, 152), (174, 150),
    ])
    f_pupil_r = make_spline_poly([
        (174, 138), (176, 131), (182, 129), (188, 132), (186, 138), (179, 139),
    ])
    pieces.append(PieceSpec(
        "F_EYE_R", 2, "Frog Left Eye", "white", z_order=38,
        relief_height_mm=4.3, texture="domed_eye",
        raw_poly=f_eye_r_raw, cutouts=[f_pupil_r],
    ))

    # -----------------------------------------------------------------------
    # 4. TOAD'S PAJAMAS (Grayish-Brown, Option B debossed botanical print)
    # -----------------------------------------------------------------------
    t_pj_leg_r_pts = [
        (202, 298), (229, 302), (233, 326), (234, 353),
        (220, 355), (205, 354), (203, 330), (201, 312),
    ]
    pieces.append(PieceSpec(
        "T_PJ_LEG_R", 22, "Toad Pajama Leg (Right)", "gray_brown", z_order=42,
        relief_height_mm=3.6, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_leg_r_pts),
    ))

    t_pj_leg_l_pts = [
        (228, 300), (259, 300), (265, 308), (261, 323),
        (265, 349), (251, 356), (235, 355), (232, 330), (229, 312),
    ]
    pieces.append(PieceSpec(
        "T_PJ_LEG_L", 23, "Toad Pajama Leg (Left)", "gray_brown", z_order=44,
        relief_height_mm=3.7, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_leg_l_pts),
    ))

    t_pj_sleeve_r_pts = [
        (184, 232), (195, 234), (198, 256), (198, 276),
        (190, 273), (182, 266), (180, 250),
    ]
    pieces.append(PieceSpec(
        "T_PJ_SLEEVE_R", 18, "Toad Pajama Right Sleeve", "gray_brown", z_order=48,
        relief_height_mm=3.7, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_sleeve_r_pts),
    ))

    t_pj_torso_pts = [
        (194, 262), (222, 266), (255, 270), (259, 286),
        (257, 305), (239, 309), (222, 305), (202, 300),
        (192, 296), (191, 278),
    ]
    pieces.append(PieceSpec(
        "T_PJ_TORSO", 21, "Toad Pajama Torso", "gray_brown", z_order=50,
        relief_height_mm=3.8, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_torso_pts),
    ))

    t_pj_coat_back_pts = [
        (268, 252), (281, 252), (283, 265), (284, 278),
        (283, 290), (279, 298), (272, 304), (262, 306),
        (257, 302), (256, 293), (257, 282), (258, 272),
    ]
    pieces.append(PieceSpec(
        "T_PJ_COAT_BACK", 20, "Toad Pajama Jacket Back", "gray_brown", z_order=51,
        relief_height_mm=3.8, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_coat_back_pts),
    ))

    t_pj_sleeve_l_pts = [
        (234, 260), (247, 253), (257, 243), (265, 238),
        (271, 247), (271, 258), (268, 266), (261, 272),
        (251, 276), (240, 279), (239, 270),
    ]
    pieces.append(PieceSpec(
        "T_PJ_SLEEVE_L", 19, "Toad Pajama Left Sleeve", "gray_brown", z_order=53,
        relief_height_mm=4.0, texture="pajama_debossed_botanical",
        raw_poly=make_spline_poly(t_pj_sleeve_l_pts),
    ))

    # -----------------------------------------------------------------------
    # 5. TOAD'S SINGLE CONTINUOUS FACE (BOTH EYES + PARTIAL MOUTH) & HANDS
    # -----------------------------------------------------------------------
    # Toad's raised right hand: tucked naturally beside his cheek, shifted ~3 px
    # left/lower so Toad's RIGHT eye dome peeks out cleanly beside his left eye!
    t_hand_r_pts = [
        (184, 234), (184, 215), (188, 200), (194, 191),
        (199, 192), (198, 202), (203, 198), (208, 201),
        (206, 209), (199, 220), (195, 231), (190, 237),
    ]
    pieces.append(PieceSpec(
        "T_HAND_R", 14, "Toad Raised Hand", "tan", z_order=59,
        relief_height_mm=4.2, texture="sculpted_hand",
        raw_poly=make_spline_poly(t_hand_r_pts, smooth=True, samples=8),
    ))

    # SINGLE CONTINUOUS TAN PIECE for Toad's entire head, BOTH eyes, ear bump, and puffed chin!
    # - Right eye dome (viewer's left, peeking beside raised hand): x=208..226, y=191..204
    # - Left eye dome (viewer's right, prominent): x=228..249, y=187..201
    # - Far-right natural ear/cheek bump (NO eyelid groove!): x=252..266, y=202..216
    t_head_pts = [
        # Left cheek rising to Toad's right eye dome
        (195, 235), (198, 221), (205, 209),
        # Right eye dome (partially behind raised hand on its far left edge)
        (210, 196), (217, 192), (225, 194),
        # Slight bridge between the two eyes, then prominent left eye dome
        (229, 188), (237, 187), (245, 191), (249, 199),
        # Natural far-right ear/cheek bump (NOT an eye)
        (253, 203), (259, 203), (264, 207), (266, 216),
        # Right jaw & big puffed Toad chin/throat
        (266, 230), (263, 241), (253, 253), (238, 261),
        (221, 274), (208, 278), (197, 270), (195, 252),
    ]
    # Toad's mouth: partial-width black cutout arching part of the way across his face
    # (stops ~6 mm inside BOTH cheeks so the entire face stays ONE sturdy piece!)
    # Width 1.55 mm -> after 2*0.55 leading? Wait: cutouts are subtracted BEFORE leading erosion!
    # So a 2.5 mm tall stroke cutout -> eroded by 0.55 mm on each side? Wait:
    # For an interior hole in `base`, `base.buffer(-LEADING_HALF_MM)` EXPANDS the hole outward
    # by LEADING_HALF_MM (0.55 mm) on each side, making the black fin 2*0.55 + cutout_width!
    # So to get a crisp ~1.25 mm wide black mouth rib (plus 0.16 mm clearance each side = 1.57 mm slot),
    # the raw cutout stroke only needs width_mm = 0.25 mm! Let's verify exact rib width!
    t_mouth_cutout = make_stroke_poly(
        [(205, 222), (215, 216), (228, 214), (241, 216), (252, 222)],
        width_mm=0.35,
    )
    # Deep carved grooves for BOTH of Toad's closed eyelids (sitting side-by-side on top of his head!)
    toad_eye_groove_right = make_groove(
        "Toad closed right eyelid (beside hand)",
        [(210, 200), (216, 203), (222, 202)],
        width_mm=1.05, depth_mm=1.4,
    )
    toad_eye_groove_left = make_groove(
        "Toad closed left eyelid",
        [(229, 196), (235, 200), (242, 200), (247, 198)],
        width_mm=1.1, depth_mm=1.45,
    )
    pieces.append(PieceSpec(
        "T_HEAD", 13, "Toad Face & Chin (Continuous, Both Eyes)", "tan", z_order=57,
        relief_height_mm=4.3, texture="toad_warty_skin",
        raw_poly=make_spline_poly(t_head_pts, smooth=True, samples=10),
        cutouts=[t_mouth_cutout],
        grooves=[toad_eye_groove_right, toad_eye_groove_left],
    ))

    # Toad's belly hand
    t_hand_l_pts = [
        (224, 261), (236, 261), (242, 268), (241, 278),
        (235, 286), (231, 282), (227, 288), (223, 283),
        (218, 287), (214, 282), (213, 275), (217, 267),
    ]
    pieces.append(PieceSpec(
        "T_HAND_L", 15, "Toad Belly Hand", "tan", z_order=64,
        relief_height_mm=4.3, texture="sculpted_hand",
        raw_poly=make_spline_poly(t_hand_l_pts, smooth=True, samples=6),
    ))

    # -----------------------------------------------------------------------
    # 6. FROG'S LEFT HAND HUGGING TOAD'S SHOULDER
    # -----------------------------------------------------------------------
    f_hand_l_pts = [
        (264, 220), (273, 222), (279, 228), (284, 238),
        (286, 249), (282, 250), (279, 241), (277, 253),
        (272, 253), (271, 242), (267, 247), (264, 243),
        (265, 231),
    ]
    pieces.append(PieceSpec(
        "F_HAND_L", 5, "Frog Hand on Shoulder", "green", z_order=68,
        relief_height_mm=4.4, texture="sculpted_hand",
        raw_poly=make_spline_poly(f_hand_l_pts, smooth=True, samples=6),
    ))

    return pieces


def compute_mosaic_geometry() -> Tuple[Polygon, List[PieceSpec], Dict]:
    """
    Compute exact non-overlapping stained-glass pockets and 0.16 mm clearance tiles,
    including the sky-blue background piece(s) wrapping around Frog & Toad inside
    the 3.6 mm black rectangular frame rim!
    """
    figure_pieces = build_raw_pieces()
    frame_rect = box(0.0, 0.0, FRAME_WIDTH_MM, FRAME_HEIGHT_MM)

    # Sort figure pieces back-to-front by z_order
    figure_pieces.sort(key=lambda p: p.z_order)

    # Build the sky-blue background raw domain:
    # Inner rectangle inset by (OUTER_BORDER_MM - LEADING_HALF_MM) so after LEADING_HALF_MM erosion
    # the outer black border is EXACTLY OUTER_BORDER_MM (3.6 mm) wide!
    sky_inset = OUTER_BORDER_MM - LEADING_HALF_MM
    inner_rect = box(sky_inset, sky_inset, FRAME_WIDTH_MM - sky_inset, FRAME_HEIGHT_MM - sky_inset)
    # Black boss collar around the top-center 5.0 mm through-hole, bridged cleanly to top border
    hole_boss = unary_union([
        Point(HANG_HOLE_X_MM, HANG_HOLE_Y_MM).buffer(HANG_BOSS_RADIUS_MM - LEADING_HALF_MM, resolution=32),
        box(HANG_HOLE_X_MM - 3.6, HANG_HOLE_Y_MM, HANG_HOLE_X_MM + 3.6, FRAME_HEIGHT_MM),
    ])
    # Full union of all foreground figures (including Frog's eyes & filled figure silhouette)
    all_figures_union = unary_union([p.raw_poly for p in figure_pieces])
    # Slightly bridge micro-gaps between fingers/toes (< 2.5 mm) so sky-blue stays clean & sturdy!
    figures_closed_gaps = all_figures_union.buffer(1.4, join_style=1).buffer(-1.4, join_style=1)
    figures_mask = unary_union([all_figures_union, figures_closed_gaps])

    sky_raw_all = inner_rect.difference(figures_mask).difference(hole_boss)
    if not sky_raw_all.is_valid:
        sky_raw_all = make_valid(sky_raw_all)

    # Split into clean connected sky-blue regions, keeping only sturdy pieces (area >= 60 mm^2)
    sky_geoms: List[Polygon] = []
    if isinstance(sky_raw_all, Polygon):
        sky_geoms = [sky_raw_all]
    elif isinstance(sky_raw_all, MultiPolygon):
        sky_geoms = sorted([g for g in sky_raw_all.geoms if g.area >= 60.0], key=lambda g: g.area, reverse=True)

    sky_pieces: List[PieceSpec] = []
    sky_names = [
        ("SKY_MAIN", "Sky-Blue Background (Main Wrap)"),
        ("SKY_LEGS", "Sky-Blue Inset (Between Legs)"),
        ("SKY_CORNER", "Sky-Blue Lower Corner"),
    ]
    next_num = max(p.num for p in figure_pieces) + 1
    for idx, sg in enumerate(sky_geoms):
        sid, slabel = sky_names[idx] if idx < len(sky_names) else (f"SKY_{idx+1}", f"Sky-Blue Region {idx+1}")
        sky_pieces.append(PieceSpec(
            sid, next_num + idx, slabel, "sky_blue", z_order=1 + idx,
            relief_height_mm=2.9,  # 2.6 + 2.9 = 5.5 mm (recessed 0.5 mm below 6.0 mm black frame!)
            texture="sky_cathedral_ripple",
            raw_poly=sg,
        ))

    all_pieces = sky_pieces + figure_pieces
    all_pieces.sort(key=lambda p: p.z_order)

    clipped: Dict[str, Polygon] = {}
    for i, p in enumerate(all_pieces):
        if p.color_key == "sky_blue":
            geom = p.raw_poly
        else:
            geom = p.raw_poly
            higher_figs = [q.raw_poly for q in all_pieces[i + 1:] if q.color_key != "sky_blue"]
            if higher_figs:
                geom = geom.difference(unary_union(higher_figs))
            for cut in p.cutouts:
                geom = geom.difference(cut)
        if not geom.is_valid:
            geom = make_valid(geom)
        if isinstance(geom, MultiPolygon):
            parts = [g for g in geom.geoms if g.area >= 4.0]
            geom = max(parts, key=lambda g: g.area) if parts else Polygon()
        clipped[p.piece_id] = geom

    stats = {
        "frame_mm": [FRAME_WIDTH_MM, FRAME_HEIGHT_MM],
        "frame_in": [round(FRAME_WIDTH_MM / 25.4, 2), round(FRAME_HEIGHT_MM / 25.4, 2)],
        "frame_edge_thickness_mm": FRAME_EDGE_THICKNESS_MM,
        "frame_base_thickness_mm": FRAME_BASE_THICKNESS_MM,
        "outer_black_border_mm": OUTER_BORDER_MM,
        "hang_hole_type": "through_hole",
        "hang_hole_diameter_mm": HANG_HOLE_DIAMETER_MM,
        "clearance_mm": CLEARANCE_MM,
        "min_leading_mm": 2 * LEADING_HALF_MM,
        "pieces": [],
        "warnings": [],
    }

    final_pieces: List[PieceSpec] = []
    for p in all_pieces:
        base = clipped[p.piece_id]
        pocket = base.buffer(-LEADING_HALF_MM, join_style=1)
        if not pocket.is_empty:
            smooth_r = 0.55 if p.color_key == "sky_blue" else CORNER_SMOOTH_MM
            pocket = pocket.buffer(-smooth_r, join_style=1).buffer(smooth_r, join_style=1)
            pocket = pocket.intersection(base.buffer(-LEADING_HALF_MM + 0.05, join_style=1))
        if isinstance(pocket, MultiPolygon):
            pocket = max(pocket.geoms, key=lambda g: g.area)

        tile = pocket.buffer(-CLEARANCE_MM, join_style=1) if not pocket.is_empty else Polygon()
        if isinstance(tile, MultiPolygon):
            tile = max(tile.geoms, key=lambda g: g.area)

        if p.color_key == "sky_blue" and (tile.is_empty or tile.area < 45.0):
            continue

        p.pocket_poly = pocket
        p.tile_poly = tile
        final_pieces.append(p)

        core = tile.buffer(-0.6) if not tile.is_empty else Polygon()
        min_bbox = tile.bounds if not tile.is_empty else (0, 0, 0, 0)
        w = min_bbox[2] - min_bbox[0]
        h = min_bbox[3] - min_bbox[1]
        info = {
            "num": p.num,
            "id": p.piece_id,
            "label": p.label,
            "color": p.color_key,
            "area_mm2": round(tile.area, 1),
            "size_mm": [round(w, 1), round(h, 1)],
            "relief_height_mm": p.relief_height_mm,
            "texture": p.texture,
            "interior_holes": len(list(tile.interiors)) if not tile.is_empty else 0,
            "grooves": [g.label for g in p.grooves],
            "printable_core_ok": not core.is_empty,
        }
        stats["pieces"].append(info)
        if tile.is_empty or core.is_empty:
            stats["warnings"].append(f"{p.piece_id} ({p.label}) has thin/empty geometry!")

    final_pieces.sort(key=lambda p: p.num)
    return frame_rect, final_pieces, stats


def _fill_poly_with_holes(ax, poly: Polygon, facecolor, edgecolor, linewidth=0.5, alpha=1.0, zorder=5):
    from matplotlib.path import Path as MplPath
    from matplotlib.patches import PathPatch

    verts = []
    codes = []

    def ring_area(c):
        a = 0.0
        for i in range(len(c) - 1):
            a += c[i][0] * c[i + 1][1] - c[i + 1][0] * c[i][1]
        return 0.5 * a

    def add_ring(coords, reverse=False):
        pts = list(coords)
        if reverse:
            pts = pts[::-1]
        verts.extend(pts)
        codes.append(MplPath.MOVETO)
        codes.extend([MplPath.LINETO] * (len(pts) - 2))
        codes.append(MplPath.CLOSEPOLY)

    ext = list(poly.exterior.coords)
    add_ring(ext, reverse=(ring_area(ext) < 0))
    for interior in poly.interiors:
        ic = list(interior.coords)
        add_ring(ic, reverse=(ring_area(ic) > 0))

    path = MplPath(verts, codes)
    patch = PathPatch(path, facecolor=facecolor, edgecolor=edgecolor, linewidth=linewidth, alpha=alpha, zorder=zorder)
    ax.add_patch(patch)


def render_previews(out_dir: Path, src_img_path: Path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    import matplotlib.patches as mpatches
    from matplotlib.gridspec import GridSpec
    from PIL import Image

    out_dir.mkdir(parents=True, exist_ok=True)
    frame_rect, pieces, stats = compute_mosaic_geometry()

    with open(out_dir / "layout_stats.json", "w") as f:
        json.dump(stats, f, indent=2)

    print(f"Frame: {FRAME_WIDTH_MM:.1f} x {FRAME_HEIGHT_MM:.1f} mm ({FRAME_WIDTH_MM/25.4:.2f}\" x {FRAME_HEIGHT_MM/25.4:.2f}\")")
    print(f"Total pieces: {len(pieces)}")
    for info in stats["pieces"]:
        if info["color"] == "sky_blue" or info["interior_holes"] or info["grooves"]:
            print(f"  #{info['num']} {info['id']} ({info['color']}): area={info['area_mm2']} mm2, holes={info['interior_holes']}, grooves={info['grooves']}")
    if stats["warnings"]:
        print("WARNINGS:", stats["warnings"])
    else:
        print("All pieces pass minimum printability core check!")

    # -----------------------------------------------------------------------
    # 1. OVERLAY PROOF on original drawing (foreground figures only)
    # -----------------------------------------------------------------------
    arr = np.array(Image.open(src_img_path))
    fig, ax = plt.subplots(figsize=(8.5, 10.5), dpi=160)
    ax.imshow(arr)
    ax.set_xlim(55, 300)
    ax.set_ylim(398, 120)
    for p in pieces:
        if p.color_key == "sky_blue" or p.tile_poly is None or p.tile_poly.is_empty:
            continue
        ext_px = mm_to_px(list(p.tile_poly.exterior.coords))
        holes_px = [mm_to_px(list(inter.coords)) for inter in p.tile_poly.interiors]
        poly_px = Polygon(ext_px, holes_px)
        _fill_poly_with_holes(ax, poly_px, facecolor=PALETTE[p.color_key]["hex"],
                              edgecolor="#00E5FF", linewidth=1.2, alpha=0.38, zorder=4)
        for g in p.grooves:
            gpx = mm_to_px(g.points_mm)
            gxs, gys = zip(*gpx)
            ax.plot(gxs, gys, color="#FFEA00", linewidth=2.2, linestyle="-", solid_capstyle="round", zorder=6)

        rp = p.tile_poly.representative_point()
        cx, cy = mm_to_px([(rp.x, rp.y)])[0]
        if p.piece_id == "T_HEAD":
            cx, cy = 228, 244
        ax.text(cx, cy, str(p.num), color="white", fontsize=7.5, fontweight="bold",
                ha="center", va="center", zorder=8,
                bbox=dict(boxstyle="circle,pad=0.18", facecolor="black", edgecolor="cyan", alpha=0.78, lw=0.6))
    ax.set_title("Overlay Alignment Proof (Rev 3) — Yellow = Deep Carved Grooves (No Split)", fontsize=10.5, fontweight="bold")
    ax.axis("off")
    plt.tight_layout()
    plt.savefig(out_dir / "overlay_proof.png", dpi=160)
    plt.close()

    # -----------------------------------------------------------------------
    # 2. CLEAN 2D STAINED-GLASS MOSAIC PREVIEW (Rev 3)
    # -----------------------------------------------------------------------
    fig = plt.figure(figsize=(13.8, 10.4), dpi=180, facecolor="#F5F3EE")
    gs = GridSpec(2, 2, width_ratios=[1.55, 1.0], height_ratios=[1.42, 1.0], wspace=0.14, hspace=0.20)

    ax_main = fig.add_subplot(gs[:, 0])
    ax_main.set_facecolor("#F5F3EE")

    # Drop shadow behind rectangular black frame
    shadow = mpatches.FancyBboxPatch(
        (2.5, -2.5), FRAME_WIDTH_MM, FRAME_HEIGHT_MM,
        boxstyle="round,pad=0.0,rounding_size=2.0",
        facecolor="#00000028", edgecolor="none", zorder=1
    )
    ax_main.add_patch(shadow)

    # Flush 6.0 mm black rectangular frame
    frame_patch = mpatches.FancyBboxPatch(
        (0.0, 0.0), FRAME_WIDTH_MM, FRAME_HEIGHT_MM,
        boxstyle="round,pad=0.0,rounding_size=2.0",
        facecolor=PALETTE["black"]["hex"], edgecolor="#333336", linewidth=1.2, zorder=2
    )
    ax_main.add_patch(frame_patch)

    # Draw recessed pockets + colored tiles + textures + deep grooves
    groove_colors = {
        "green": "#395218",
        "tan":   "#6F4F1C",
    }
    for p in pieces:
        if p.pocket_poly is None or p.pocket_poly.is_empty:
            continue
        _fill_poly_with_holes(ax_main, p.pocket_poly, facecolor="#0B0B0C", edgecolor="#0B0B0C", linewidth=0.3, zorder=5)

        if p.tile_poly is None or p.tile_poly.is_empty:
            continue
        col = PALETTE[p.color_key]["hex"]
        _fill_poly_with_holes(ax_main, p.tile_poly, facecolor=col, edgecolor="#00000044", linewidth=0.5, zorder=6)

        # Subtle cathedral-glass ripple lines on sky-blue background
        if p.color_key == "sky_blue":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            for wy in np.arange(miny + 6.0, maxy - 4.0, 9.5):
                xs_w = np.linspace(minx, maxx, 120)
                ys_w = wy + 1.8 * np.sin(xs_w * 0.06 + wy * 0.1)
                wline = LineString(list(zip(xs_w, ys_w))).intersection(p.tile_poly.buffer(-0.8))
                if not wline.is_empty:
                    geoms = [wline] if wline.geom_type == "LineString" else list(wline.geoms)
                    for seg in geoms:
                        if seg.geom_type == "LineString" and seg.length > 3.0:
                            sxs, sys_ = zip(*seg.coords)
                            ax_main.plot(sxs, sys_, color="#A9D6EC", lw=0.7, alpha=0.45, zorder=6.5)

        # Option B debossed botanical clover stamps on Toad's pajama tiles
        if p.texture == "pajama_debossed_botanical":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            step = 5.4
            for row, gy in enumerate(np.arange(miny + 2.0, maxy - 1.5, step)):
                offset = (step / 2.0) if (row % 2 == 1) else 0.0
                for gx in np.arange(minx + 2.0 + offset, maxx - 1.5, step):
                    pt = Point(gx, gy)
                    if p.tile_poly.buffer(-1.2).contains(pt):
                        ang = ((row * 37 + int(gx * 13)) % 360) * math.pi / 180.0
                        for k in range(3):
                            a = ang + k * (2 * math.pi / 3)
                            dx, dy = 0.85 * math.cos(a), 0.85 * math.sin(a)
                            c = mpatches.Circle((gx + dx, gy + dy), 0.62, facecolor="#5C5546", edgecolor="none", alpha=0.72, zorder=7)
                            ax_main.add_patch(c)

        # Deep carved grooves (no full split!)
        for g in p.grooves:
            gxs, gys = zip(*g.points_mm)
            gcol = groove_colors.get(p.color_key, "#333333")
            ax_main.plot(gxs, gys, color=gcol, linewidth=2.2, solid_capstyle="round", zorder=8)
            ax_main.plot(gxs, gys, color="#1B1B1D", linewidth=0.85, solid_capstyle="round", alpha=0.65, zorder=8)

        # Piece ID label
        rp = p.tile_poly.representative_point()
        lx, ly = rp.x, rp.y
        if p.piece_id == "F_BODY":
            lx, ly = px_to_mm([(168, 200)])[0]
        elif p.piece_id == "T_HEAD":
            lx, ly = px_to_mm([(228, 244)])[0]
        elif p.piece_id == "SKY_MAIN":
            lx, ly = 26.0, FRAME_HEIGHT_MM - 22.0
        txt_col = "#1B1B1D" if p.color_key in ("white", "tan", "sky_blue") else "#F5F3EE"
        ax_main.text(lx, ly, str(p.num), fontsize=6.5, fontweight="bold",
                     color=txt_col, ha="center", va="center", alpha=0.88, zorder=9)

    # Top-center THROUGH-HOLE inside the solid black collar
    hang_hole = mpatches.Circle((HANG_HOLE_X_MM, HANG_HOLE_Y_MM), radius=HANG_HOLE_DIAMETER_MM / 2.0,
                                facecolor="#F5F3EE", edgecolor="#44444A", linewidth=1.1, zorder=10)
    ax_main.add_patch(hang_hole)
    ax_main.annotate("5.0 mm through-hole\n(in black collar)",
                     xy=(HANG_HOLE_X_MM + 3.2, HANG_HOLE_Y_MM),
                     xytext=(HANG_HOLE_X_MM + 24.0, HANG_HOLE_Y_MM - 1.0),
                     fontsize=7.6, color="#1B1B1D", fontweight="bold",
                     arrowprops=dict(arrowstyle="->", color="#1B1B1D", lw=0.9), zorder=11)

    # Dimension callouts
    ax_main.annotate("", xy=(-9.0, 0), xytext=(-9.0, FRAME_HEIGHT_MM),
                     arrowprops=dict(arrowstyle="<->", color="#333333", lw=1.2))
    ax_main.text(-13.5, FRAME_HEIGHT_MM / 2.0, '8.00"  (203.2 mm)',
                 rotation=90, va="center", ha="center", fontsize=9.5, fontweight="bold", color="#222222")

    ax_main.annotate("", xy=(0, -9.0), xytext=(FRAME_WIDTH_MM, -9.0),
                     arrowprops=dict(arrowstyle="<->", color="#333333", lw=1.2))
    ax_main.text(FRAME_WIDTH_MM / 2.0, -14.5, f'{FRAME_WIDTH_MM/25.4:.2f}"  ({FRAME_WIDTH_MM:.1f} mm)',
                 va="center", ha="center", fontsize=9.5, fontweight="bold", color="#222222")

    ax_main.set_xlim(-22, FRAME_WIDTH_MM + 10)
    ax_main.set_ylim(-22, FRAME_HEIGHT_MM + 10)
    ax_main.set_aspect("equal")
    ax_main.axis("off")
    ax_main.set_title(f"Frog & Toad Stained-Glass Bas-Relief Mosaic — Rev 3 ({len(pieces)} Tiles + Flush 6 mm Frame)",
                      fontsize=10.8, fontweight="bold", pad=8, color="#1D1D1F")

    # Top-Right: Color Palette & Piece Key
    ax_leg = fig.add_subplot(gs[0, 1])
    ax_leg.set_facecolor("#FFFFFF")
    ax_leg.set_xlim(0, 10)
    ax_leg.set_ylim(0, 10.6)
    ax_leg.axis("off")
    ax_leg.add_patch(mpatches.FancyBboxPatch((0.05, 0.05), 9.9, 10.5, boxstyle="round,pad=0.05,rounding_size=0.3",
                                             facecolor="#FFFFFF", edgecolor="#D6D3CB", lw=1.0))
    ax_leg.text(0.45, 9.95, f"Filament Colors & Piece Map ({len(pieces)} Tiles)", fontsize=10.2, fontweight="bold", color="#1D1D1F")

    sky_nums = [p.num for p in pieces if p.color_key == "sky_blue"]
    sky_desc = f"{sky_nums[0]}–{sky_nums[-1]} Sky Wrap & Insets (cathedral glass)" if len(sky_nums) > 1 else f"{sky_nums[0]} Sky-Blue Wrap (cathedral glass)"
    color_groups = [
        ("black",      "Flush 6 mm rim + 1.1 mm leading + mouths/pupils"),
        ("sky_blue",   sky_desc),
        ("green",      "3 Continuous Body (smile groove), 4–5 Hands, 6–7 Feet"),
        ("white",      "1–2 Frog Eyes (drop around black pupils)"),
        ("ochre",      "8 Jacket Sleeve, 9 Jacket Lapel (twill)"),
        ("dark_brown", "10 Belt (or print in Jacket Brown)"),
        ("grey",       "11–12 Frog Trousers (vertical linen)"),
        ("tan",        "13 One-Piece Face (both eyes+mouth), 14–15 Hands, 16–17 Feet"),
        ("gray_brown", "18–23 Toad Pajamas (Option B debossed)"),
    ]
    y_pos = 9.10
    for ckey, desc in color_groups:
        ax_leg.add_patch(mpatches.FancyBboxPatch((0.45, y_pos - 0.34), 0.62, 0.52,
                                                 boxstyle="round,pad=0.02,rounding_size=0.1",
                                                 facecolor=PALETTE[ckey]["hex"], edgecolor="#333", lw=0.7))
        ax_leg.text(1.25, y_pos + 0.04, PALETTE[ckey]["name"], fontsize=8.0, fontweight="bold", color="#222")
        ax_leg.text(1.25, y_pos - 0.32, desc, fontsize=7.1, color="#555")
        y_pos -= 0.99

    # Bottom-Right: Cross-Section & Option B Zoom
    ax_det = fig.add_subplot(gs[1, 1])
    ax_det.set_facecolor("#FFFFFF")
    ax_det.set_xlim(0, 10)
    ax_det.set_ylim(0, 10)
    ax_det.axis("off")
    ax_det.add_patch(mpatches.FancyBboxPatch((0.05, 0.05), 9.9, 9.9, boxstyle="round,pad=0.05,rounding_size=0.3",
                                             facecolor="#FFFFFF", edgecolor="#D6D3CB", lw=1.0))

    ax_det.text(0.45, 9.25, "Cross-Section: Flush 6 mm Frame, Sky & Relief", fontsize=9.5, fontweight="bold", color="#1D1D1F")
    z0 = 5.25
    s = 0.40
    # 2.6 mm black floor + 6.0 mm outer edge + 6.0 mm leading wall
    ax_det.add_patch(mpatches.Rectangle((0.55, z0), 8.9, 2.6 * s, facecolor="#1B1B1D", edgecolor="none"))
    ax_det.add_patch(mpatches.Rectangle((0.55, z0), 0.65, 6.0 * s, facecolor="#1B1B1D", edgecolor="none"))
    ax_det.add_patch(mpatches.Rectangle((3.55, z0), 0.42, 6.0 * s, facecolor="#1B1B1D", edgecolor="none"))
    ax_det.add_patch(mpatches.Rectangle((6.55, z0), 0.42, 6.0 * s, facecolor="#1B1B1D", edgecolor="none"))
    ax_det.add_patch(mpatches.Rectangle((8.80, z0), 0.65, 6.0 * s, facecolor="#1B1B1D", edgecolor="none"))

    # Sky-Blue tile (recessed slightly at 5.5 mm total so figures pop!)
    xs_sky = np.linspace(1.30, 3.45, 50)
    ys_sky = z0 + 2.6 * s + (2.9 + 0.12 * np.sin(xs_sky * 9.0)) * s
    ax_det.add_patch(mpatches.Polygon([(1.30, z0 + 2.6 * s)] + list(zip(xs_sky, ys_sky)) + [(3.45, z0 + 2.6 * s)],
                                      facecolor=PALETTE["sky_blue"]["hex"], edgecolor="#467B96", lw=0.7))

    # Toad Face tile (domed proud to ~6.9 mm with deep carved eyelid groove!)
    xs_t1 = np.linspace(4.07, 6.45, 70)
    base_t1 = 3.7 + 0.6 * np.sin(np.pi * (xs_t1 - 4.07) / (6.45 - 4.07))
    groove_dip = -1.45 * np.exp(-((xs_t1 - 5.25) / 0.12) ** 2)
    ys_t1 = z0 + 2.6 * s + (base_t1 + groove_dip) * s
    ax_det.add_patch(mpatches.Polygon([(4.07, z0 + 2.6 * s)] + list(zip(xs_t1, ys_t1)) + [(6.45, z0 + 2.6 * s)],
                                      facecolor=PALETTE["tan"]["hex"], edgecolor="#6F4F1C", lw=0.7))

    # Pajama tile (debossed botanical pockets)
    xs_t2 = np.linspace(7.07, 8.70, 50)
    base_h = 3.5 + 0.35 * np.sin(np.pi * (xs_t2 - 7.07) / (8.70 - 7.07))
    dip = -0.45 * np.exp(-((xs_t2 - 7.88) / 0.13) ** 2)
    ys_t2 = z0 + 2.6 * s + (base_h + dip) * s
    ax_det.add_patch(mpatches.Polygon([(7.07, z0 + 2.6 * s)] + list(zip(xs_t2, ys_t2)) + [(8.70, z0 + 2.6 * s)],
                                      facecolor=PALETTE["gray_brown"]["hex"], edgecolor="#4B4539", lw=0.7))

    ax_det.text(0.88, z0 + 6.4 * s, "6 mm\nrim", ha="center", va="bottom", fontsize=6.5, color="#222")
    ax_det.text(2.38, z0 + 6.4 * s, "Sky\n(5.5 mm)", ha="center", va="bottom", fontsize=6.5, color="#2E6784")
    ax_det.text(5.25, z0 + 7.4 * s, "Deep groove\n(1 piece)", ha="center", va="bottom", fontsize=6.5, color="#6F4F1C")
    ax_det.text(7.88, z0 + 6.6 * s, "Pajama\n(0.16 gap)", ha="center", va="bottom", fontsize=6.5, color="#4B4539")
    ax_det.text(5.0, z0 + 1.3 * s, "2.6 mm black floor", ha="center", va="center", fontsize=6.9, color="white")

    # Lower half: Option B Pajama Texture Zoom-In
    ax_det.text(0.45, 4.45, "Option B Zoom: Debossed Botanical Pajamas", fontsize=9.2, fontweight="bold", color="#1D1D1F")
    ax_det.add_patch(mpatches.FancyBboxPatch((0.55, 0.55), 8.9, 3.5, boxstyle="round,pad=0.02,rounding_size=0.2",
                                             facecolor=PALETTE["gray_brown"]["hex"], edgecolor="#524C40", lw=0.9))
    for ly in np.linspace(0.75, 3.85, 16):
        ax_det.plot([0.65, 9.35], [ly, ly], color="#7A7361", lw=0.4, alpha=0.45)
    for row, cy in enumerate([1.25, 2.30, 3.35]):
        for col_i, cx in enumerate(np.linspace(1.4 + (row % 2) * 0.85, 8.6, 5)):
            ang = (row * 55 + col_i * 41) * math.pi / 180.0
            for k in range(3):
                a = ang + k * (2 * math.pi / 3)
                dx, dy = 0.24 * math.cos(a), 0.24 * math.sin(a)
                ax_det.add_patch(mpatches.Circle((cx + dx, cy + dy), 0.20, facecolor="#554E40", edgecolor="#A39B88", lw=0.5))
            ax_det.add_patch(mpatches.Circle((cx, cy), 0.08, facecolor="#4B4437", edgecolor="none"))
    ax_det.text(5.0, 0.72, "0.45 mm debossed clover/leaf stamps + soft cloth folds (≥1.0 mm printable features)",
                ha="center", va="bottom", fontsize=6.9, color="#F5F3EE",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#2B2821", alpha=0.75, edgecolor="none"))

    plt.subplots_adjust(left=0.05, right=0.98, top=0.94, bottom=0.06)
    plt.savefig(out_dir / "mosaic_2d_preview.png", dpi=180)
    plt.close()
    print("Saved Rev 3 overlay_proof.png and mosaic_2d_preview.png")


if __name__ == "__main__":
    base = Path("/home/pollen/drawings/mosaics/frog_and_toad")
    render_previews(base / "preview", base / "reference/source.jpg")
