#!/usr/bin/env python3
"""
Parametric 2D stained-glass bas-relief mosaic layout for Truman (8.00" x 6.77" portrait).

Rev 2 refinements:
- Soft, soulful almond eyes (less round/wide-eyed) with warm brown irises, large dark pupils,
  and crisp white upper-left catchlights overlapping the pupil edge.
- Scalloped, curly poodle-ear outer silhouettes with natural organic silver-gray frost locks
  that meet the outer ear/crown boundary cleanly (no awkward thin charcoal halos or spikes).
- Eliminated the large black void around the lower cheeks/mouth: tight, happy open-mouth
  cavity hugging the pink tongue, with fluffy white neck/jaw fur meeting the teal collar cleanly.
- Refined pillowy white muzzle & authentic dog-nose silhouette (removed droopy cheek grooves;
  kept clean philtrum + subtle whisker dimples in 3D).
- Snug, natural curved teal collar + neat silver metal ID tag.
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
FRAME_CORNER_RADIUS_MM = 8.0     # Gentle rounded portrait corners
OUTER_BORDER_MM = 4.2            # Crisp black outer frame rim all around
FRAME_BASE_THICKNESS_MM = 3.0    # Solid backing floor thickness under glued tiles
FENCE_TOP_HEIGHT_MM = 5.4        # Raised black fence height (2.4 mm pocket walls above 3.0 mm floor)
CLEARANCE_MM = 0.20              # XY clearance per side where tiles meet black walls (GEMINI.md)
LEADING_HALF_MM = 0.58           # ~1.16 mm nominal black leading wall between adjacent pockets
CORNER_SMOOTH_MM = 0.35          # Subtle corner rounding for 0.4 mm nozzle

# Top-center hanging through-hole (6.0 mm bore through background + black backing)
HANG_HOLE_X_MM = FRAME_WIDTH_MM / 2.0
HANG_HOLE_Y_MM = FRAME_HEIGHT_MM - 11.5
HANG_HOLE_DIAMETER_MM = 6.0

# Mapping from source.jpg pixel coords (577 x 1024) -> frame coords (x_mm, y_mm)
SRC_CENTER_X = 348.0
SRC_CROWN_Y = 160.0
SRC_BOTTOM_Y = 716.0

TOP_MARGIN_MM = 24.5             # Breathing room above crown (clears hanging hole cleanly)
BOTTOM_BORDER_MM = OUTER_BORDER_MM
ART_HEIGHT_MM = FRAME_HEIGHT_MM - TOP_MARGIN_MM - BOTTOM_BORDER_MM  # 174.5 mm
MM_PER_PX = ART_HEIGHT_MM / (SRC_BOTTOM_Y - SRC_CROWN_Y)            # ~0.3138 mm/px


def px_to_mm(pts_px: List[Tuple[float, float]]) -> List[Tuple[float, float]]:
    out = []
    for x, y in pts_px:
        xm = (FRAME_WIDTH_MM / 2.0) + (x - SRC_CENTER_X) * MM_PER_PX
        ym = BOTTOM_BORDER_MM + (SRC_BOTTOM_Y - y) * MM_PER_PX
        out.append((xm, ym))
    return out


def mm_to_px(pts_mm: List[Tuple[float, float]]) -> List[Tuple[float, float]]:
    out = []
    for xm, ym in pts_mm:
        x = SRC_CENTER_X + (xm - FRAME_WIDTH_MM / 2.0) / MM_PER_PX
        y = SRC_BOTTOM_Y - (ym - BOTTOM_BORDER_MM) / MM_PER_PX
        out.append((x, y))
    return out


def catmull_rom_closed(
    points: List[Tuple[float, float]], samples_per_seg: int = 12, alpha: float = 0.5
) -> List[Tuple[float, float]]:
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


def catmull_rom_open(
    points: List[Tuple[float, float]], samples_per_seg: int = 12, alpha: float = 0.5
) -> List[Tuple[float, float]]:
    pts = np.asarray(points, dtype=float)
    n = len(pts)
    if n < 2:
        return list(points)
    if n == 2:
        t = np.linspace(0, 1, samples_per_seg + 1)
        return [(float(pts[0][0] * (1 - s) + pts[1][0] * s), float(pts[0][1] * (1 - s) + pts[1][1] * s)) for s in t]
    p_start = 2 * pts[0] - pts[1]
    p_end = 2 * pts[-1] - pts[-2]
    ext = np.vstack([p_start, pts, p_end])
    result: List[Tuple[float, float]] = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]

        def tj(ti, pa, pb):
            d = np.linalg.norm(pb - pa)
            return ti + max(d, 1e-4) ** alpha

        t0 = 0.0
        t1 = tj(t0, p0, p1)
        t2 = tj(t1, p1, p2)
        t3 = tj(t2, p2, p3)
        end_flag = i == len(ext) - 3
        ts = np.linspace(t1, t2, samples_per_seg + (1 if end_flag else 0), endpoint=end_flag)
        for t in ts:
            A1 = (t1 - t) / (t1 - t0) * p0 + (t - t0) / (t1 - t0) * p1
            A2 = (t2 - t) / (t2 - t1) * p1 + (t - t1) / (t2 - t1) * p2
            A3 = (t3 - t) / (t3 - t2) * p2 + (t - t2) / (t3 - t2) * p3
            B1 = (t2 - t) / (t2 - t0) * A1 + (t - t0) / (t2 - t0) * A2
            B2 = (t3 - t) / (t3 - t1) * A2 + (t - t1) / (t3 - t1) * A3
            C = (t2 - t) / (t2 - t1) * B1 + (t - t1) / (t2 - t1) * B2
            result.append((float(C[0]), float(C[1])))
    return result


def poly_from_px(pts_px: List[Tuple[float, float]], samples: int = 12) -> Polygon:
    pts_mm = px_to_mm(pts_px)
    smooth = catmull_rom_closed(pts_mm, samples_per_seg=samples)
    p = Polygon(smooth)
    if not p.is_valid:
        p = make_valid(p)
    if isinstance(p, MultiPolygon):
        p = max(p.geoms, key=lambda g: g.area)
    return p


def ellipse_from_px(cx_px: float, cy_px: float, rx_px: float, ry_px: float, angle_deg: float = 0.0, n: int = 48) -> Polygon:
    ang = math.radians(angle_deg)
    ca, sa = math.cos(ang), math.sin(ang)
    pts_px = []
    for i in range(n):
        th = 2.0 * math.pi * i / n
        lx = rx_px * math.cos(th)
        ly = ry_px * math.sin(th)
        px = cx_px + lx * ca - ly * sa
        py = cy_px + lx * sa + ly * ca
        pts_px.append((px, py))
    return Polygon(px_to_mm(pts_px))


def rounded_rect(x0: float, y0: float, x1: float, y1: float, r: float, quad_segs: int = 24) -> Polygon:
    return box(x0 + r, y0 + r, x1 - r, y1 - r).buffer(r, quad_segs=quad_segs)


def keep_largest(geom) -> Polygon:
    if geom.is_empty:
        return Polygon()
    if isinstance(geom, Polygon):
        return geom
    if isinstance(geom, MultiPolygon):
        return max(geom.geoms, key=lambda g: g.area)
    if hasattr(geom, "geoms"):
        polys = [g for g in geom.geoms if isinstance(g, Polygon)]
        if polys:
            return max(polys, key=lambda g: g.area)
    return Polygon()


# ---------------------------------------------------------------------------
# Color Palette
# ---------------------------------------------------------------------------
PALETTE: Dict[str, Dict[str, str]] = {
    "black": {
        "name": "Black PLA",
        "hex": "#1D1E22",
        "desc": "Backing frame, fences, mouth, eye pupils & 3D sculpted nose",
    },
    "gray_blue": {
        "name": "Gray-Blue PLA",
        "hex": "#6E8598",
        "desc": "Solid background field (texture options attached)",
    },
    "charcoal": {
        "name": "Charcoal Dark Gray PLA",
        "hex": "#3B3F46",
        "desc": "Main head fur, cheeks & curly ears",
    },
    "silver_gray": {
        "name": "Silver / Light Gray PLA",
        "hex": "#9CA4AE",
        "desc": "Organic frosty curl locks on ears & crown + metal ID tag",
    },
    "white": {
        "name": "White PLA",
        "hex": "#F4F2EC",
        "desc": "Forehead blaze, pillowy muzzle, chin, fluffy chest & catchlights",
    },
    "pink": {
        "name": "Pink PLA",
        "hex": "#DF8190",
        "desc": "Happy smiling tongue",
    },
    "warm_brown": {
        "name": "Warm Brown PLA",
        "hex": "#6E4326",
        "desc": "Soulful warm-brown irises",
    },
    "teal": {
        "name": "Teal Blue PLA",
        "hex": "#3B8EA5",
        "desc": "Curved collar strap",
    },
}


@dataclass
class GrooveSpec:
    name: str
    points_mm: List[Tuple[float, float]]
    width_mm: float = 1.2
    depth_mm: float = 0.65


@dataclass
class PieceSpec:
    num: int
    piece_id: str
    label: str
    color_key: str
    texture: str
    z_tier: float
    raw_poly: Polygon
    pocket_poly: Polygon = None
    tile_poly: Polygon = None
    grooves: List[GrooveSpec] = field(default_factory=list)
    fence_inset_mm: float = LEADING_HALF_MM
    keep_sharp: bool = False


def compute_mosaic_geometry():
    """Build exact 2D stained-glass polygons for Truman (Rev 2)."""
    frame_rect = rounded_rect(0.0, 0.0, FRAME_WIDTH_MM, FRAME_HEIGHT_MM, FRAME_CORNER_RADIUS_MM)
    inner_field = rounded_rect(
        OUTER_BORDER_MM,
        OUTER_BORDER_MM,
        FRAME_WIDTH_MM - OUTER_BORDER_MM,
        FRAME_HEIGHT_MM - OUTER_BORDER_MM,
        max(1.5, FRAME_CORNER_RADIUS_MM - OUTER_BORDER_MM),
    )

    # -----------------------------------------------------------------------
    # 1. Master Silhouettes (refined from Rev 1 overlay check)
    # -----------------------------------------------------------------------

    # Main head silhouette — softly fluffy crown, cheeks hugging cleanly down to jaw/collar
    head_main_px = [
        (345, 161),  # top center crown
        (386, 162),  # gentle fluffy wave right
        (424, 178),
        (456, 212),  # right ear root top
        (466, 278),  # right cheek beside ear
        (462, 358),
        (452, 434),  # lower right cheek (stays full right beside muzzle)
        (434, 494),  # right lower jaw meeting collar
        (398, 536),
        (342, 550),  # behind chin
        (286, 536),
        (250, 494),  # left lower jaw meeting collar
        (232, 434),  # lower left cheek
        (224, 358),
        (224, 278),  # left temple beside ear
        (236, 210),  # left ear root top
        (268, 178),
        (308, 164),
    ]
    head_raw = poly_from_px(head_main_px, samples=12)

    # Left Ear — scalloped, wavy curly poodle silhouette!
    ear_l_px = [
        (246, 210),  # top attachment
        (206, 222),
        (178, 250),  # curl lobe 1
        (166, 272),  # gentle indent
        (144, 298),  # curl lobe 2
        (138, 326),  # gentle indent
        (122, 356),  # curl lobe 3
        (124, 386),  # gentle indent
        (118, 418),  # curl lobe 4 (widest fluffy curl)
        (134, 452),
        (142, 476),  # curl lobe 5
        (168, 502),
        (198, 514),  # bottom curl lobe
        (228, 502),
        (246, 468),  # inner ear bottom
        (244, 408),
        (238, 336),
        (240, 266),
    ]
    ear_l_raw = poly_from_px(ear_l_px, samples=10)

    # Left Ear Silver-Gray organic outer frosty curl lock (extends PAST outer edge before intersection!)
    ear_l_frost_cut_px = [
        (228, 218),
        (110, 220),
        (95, 392),
        (146, 392),
        (164, 356),
        (176, 316),
        (200, 282),
        (222, 248),
    ]
    ear_l_frost_raw = keep_largest(poly_from_px(ear_l_frost_cut_px, samples=10).intersection(ear_l_raw))

    # Left Ear lower-outer frosty curl lock (also extends cleanly past outer curl!)
    ear_l_frost_low_cut_px = [
        (158, 408),
        (100, 412),
        (110, 526),
        (204, 526),
        (202, 480),
        (184, 448),
    ]
    ear_l_frost_low_raw = keep_largest(poly_from_px(ear_l_frost_low_cut_px, samples=10).intersection(ear_l_raw))

    # Right Ear — matching scalloped, wavy curly poodle silhouette (completed smoothly past photo edge)
    ear_r_px = [
        (444, 212),  # top attachment
        (484, 224),
        (512, 252),  # curl lobe 1
        (524, 274),
        (546, 300),  # curl lobe 2
        (552, 328),
        (568, 358),  # curl lobe 3
        (566, 388),
        (574, 418),  # curl lobe 4
        (558, 452),
        (550, 478),  # curl lobe 5
        (524, 502),
        (494, 514),  # bottom curl lobe
        (466, 500),
        (448, 466),  # inner ear bottom
        (448, 406),
        (454, 334),
        (450, 264),
    ]
    ear_r_raw = poly_from_px(ear_r_px, samples=10)

    # Right Ear Silver-Gray organic frosty curl locks (extend cleanly to outer ear edge!)
    ear_r_frost_cut_px = [
        (466, 220),
        (590, 224),
        (600, 394),
        (542, 394),
        (524, 356),
        (510, 318),
        (488, 282),
        (468, 248),
    ]
    ear_r_frost_raw = keep_largest(poly_from_px(ear_r_frost_cut_px, samples=10).intersection(ear_r_raw))

    ear_r_frost_low_cut_px = [
        (534, 410),
        (595, 412),
        (586, 526),
        (488, 526),
        (492, 478),
        (510, 446),
    ]
    ear_r_frost_low_raw = keep_largest(poly_from_px(ear_r_frost_low_cut_px, samples=10).intersection(ear_r_raw))

    # Crown Silver-Gray frost wave (extending cleanly to top crown boundary so it feels like light hitting his curls!)
    crown_frost_r_cut_px = [
        (356, 145),
        (458, 155),
        (452, 206),
        (414, 204),
        (382, 194),
        (356, 192),
    ]
    crown_frost_r_raw = keep_largest(poly_from_px(crown_frost_r_cut_px, samples=10).intersection(head_raw))

    crown_frost_l_cut_px = [
        (312, 146),
        (240, 158),
        (246, 206),
        (280, 204),
        (312, 194),
    ]
    crown_frost_l_raw = keep_largest(poly_from_px(crown_frost_l_cut_px, samples=10).intersection(head_raw))

    # White Forehead Blaze (distinctive top-center white streak, cleanly touching top crown)
    blaze_cut_px = [
        (314, 146),
        (344, 146),
        (350, 190),
        (348, 224),
        (336, 234),
        (322, 216),
        (314, 186),
    ]
    blaze_raw = keep_largest(poly_from_px(blaze_cut_px, samples=10).intersection(head_raw))

    # White Muzzle — closely matched to Truman's gentle smiling muzzle puffs!
    muzzle_px = [
        (340, 286),  # soft white bridge between eyes
        (372, 294),
        (400, 316),
        (424, 352),
        (434, 390),  # right muzzle puff
        (424, 424),
        (398, 452),  # smiling right lip corner
        (372, 444),
        (342, 438),  # upper lip arch right above tongue
        (312, 444),
        (284, 452),  # smiling left lip corner
        (260, 424),
        (250, 390),  # left muzzle puff
        (262, 352),
        (286, 316),
        (312, 294),
    ]
    muzzle_raw = poly_from_px(muzzle_px, samples=12)

    # 3D Sculpted Black Nose — authentic dog nose shape with gentle upper bridge dip
    nose_px = [
        (342, 349),  # subtle center bridge dip
        (368, 345),
        (390, 360),  # right wing
        (388, 386),
        (368, 405),
        (342, 412),  # lower philtrum notch
        (316, 405),
        (296, 386),
        (294, 360),  # left wing
        (316, 345),
    ]
    nose_raw = poly_from_px(nose_px, samples=12)

    # Soulful Almond Eyes (warmer, gentler expression — not startled circles!)
    # Left eye centered at (268, 266), Right eye centered at (412, 268)
    eye_l_outer_px = [
        (246, 267),  # outer corner
        (256, 252),  # soft upper lid arch
        (273, 250),
        (288, 262),  # inner corner
        (284, 276),
        (268, 282),  # gentle lower lid
        (253, 278),
    ]
    eye_l_outer = poly_from_px(eye_l_outer_px, samples=10)
    eye_l_pupil = ellipse_from_px(268, 265, 9.8, 9.8)
    eye_l_catch = ellipse_from_px(262, 260, 4.3, 4.3)  # sits cleanly on upper-left pupil edge!

    eye_r_outer_px = [
        (434, 269),  # outer corner
        (424, 254),  # soft upper lid arch
        (407, 252),
        (392, 264),  # inner corner
        (396, 278),
        (412, 284),  # gentle lower lid
        (427, 280),
    ]
    eye_r_outer = poly_from_px(eye_r_outer_px, samples=10)
    eye_r_pupil = ellipse_from_px(412, 267, 9.8, 9.8)
    eye_r_catch = ellipse_from_px(406, 262, 4.3, 4.3)

    # Open Mouth Black Cavity — hugs the happy smile tightly (no giant black neck void!)
    mouth_cavity_px = [
        (284, 448),
        (312, 442),
        (342, 436),
        (372, 442),
        (400, 448),
        (398, 492),
        (386, 534),
        (366, 560),
        (342, 566),
        (318, 560),
        (298, 534),
        (286, 492),
    ]
    mouth_cavity_raw = poly_from_px(mouth_cavity_px, samples=12)

    # Happy Pink Tongue
    tongue_px = [
        (312, 446),
        (342, 442),
        (372, 446),
        (383, 478),
        (380, 520),
        (368, 548),
        (343, 558),
        (318, 548),
        (305, 518),
        (302, 478),
    ]
    tongue_raw = poly_from_px(tongue_px, samples=12)

    # White Lower Chin & Jowl Tuft hugging the bottom of his smile
    chin_px = [
        (286, 520),
        (304, 552),
        (342, 564),
        (380, 552),
        (398, 520),
        (406, 544),
        (386, 574),
        (342, 588),
        (298, 574),
        (278, 544),
    ]
    chin_raw = poly_from_px(chin_px, samples=12)

    # Snug Curved Teal Collar — sits naturally under his chin & ears
    collar_px = [
        (224, 498),
        (254, 546),
        (296, 576),
        (342, 586),  # right below chin
        (388, 576),
        (430, 546),
        (462, 498),
        (472, 526),
        (444, 572),
        (398, 604),
        (342, 616),  # bottom of collar curve
        (286, 604),
        (240, 572),
        (214, 526),
    ]
    collar_raw = poly_from_px(collar_px, samples=12)

    # Hanging Silver Metal ID Tag (classic rounded shield tag slightly right of center)
    id_tag_px = [
        (366, 624),
        (384, 632),
        (390, 660),
        (380, 684),
        (362, 688),
        (344, 678),
        (342, 650),
        (350, 628),
    ]
    id_tag_raw = poly_from_px(id_tag_px, samples=10)

    # Fluffy White Chest / Shoulders (sweeps cleanly down to bottom frame border)
    chest_px = [
        (216, 514),
        (208, 562),
        (212, 616),
        (220, 672),
        (228, 728),
        (508, 728),
        (516, 668),
        (508, 606),
        (490, 552),
        (468, 508),
    ]
    chest_raw = poly_from_px(chest_px, samples=12).intersection(inner_field)

    # -----------------------------------------------------------------------
    # 2. Clean Non-Overlapping Z-Order Partitioning
    # -----------------------------------------------------------------------
    ear_l_main_raw = keep_largest(ear_l_raw.difference(ear_l_frost_raw.union(ear_l_frost_low_raw)))
    ear_r_main_raw = keep_largest(ear_r_raw.difference(ear_r_frost_raw.union(ear_r_frost_low_raw)))

    # Head face: charcoal crown, forehead, and cheeks hugging cleanly around muzzle & down to collar
    head_exclusions = unary_union([
        ear_l_raw,
        ear_r_raw,
        blaze_raw,
        crown_frost_l_raw,
        crown_frost_r_raw,
        eye_l_outer,
        eye_r_outer,
        muzzle_raw,
        mouth_cavity_raw,
        chin_raw,
        collar_raw,
    ])
    head_face_raw = keep_largest(head_raw.difference(head_exclusions))

    # Muzzle excludes nose & mouth cavity
    muzzle_clean_raw = keep_largest(muzzle_raw.difference(unary_union([nose_raw, mouth_cavity_raw])))

    # Eyes: iris excludes pupil & catchlight
    eye_l_iris_raw = keep_largest(eye_l_outer.difference(eye_l_pupil.union(eye_l_catch)))
    eye_r_iris_raw = keep_largest(eye_r_outer.difference(eye_r_pupil.union(eye_r_catch)))

    # Collar excludes chin, mouth, ears
    collar_clean_raw = keep_largest(collar_raw.difference(unary_union([chin_raw, mouth_cavity_raw, ear_l_raw, ear_r_raw])))

    # Chest excludes collar, chin, mouth, ears, ID tag & tiny ring join tab
    tag_ring_zone = poly_from_px([(356, 606), (376, 606), (376, 632), (356, 632)], samples=4)
    chest_clean_raw = keep_largest(
        chest_raw.difference(
            unary_union([collar_raw, chin_raw, mouth_cavity_raw, ear_l_raw, ear_r_raw, id_tag_raw, tag_ring_zone])
        )
    )

    # Gray-Blue Background
    truman_union = unary_union([
        head_raw, ear_l_raw, ear_r_raw, muzzle_raw, mouth_cavity_raw,
        chin_raw, collar_raw, chest_raw, id_tag_raw,
    ])
    hang_hole_boss = Point(HANG_HOLE_X_MM, HANG_HOLE_Y_MM).buffer(HANG_HOLE_DIAMETER_MM / 2.0 + 1.8, quad_segs=32)
    bg_raw = keep_largest(inner_field.difference(truman_union.union(hang_hole_boss)))

    # -----------------------------------------------------------------------
    # 3. Assemble Piece List with Grooves & Texture Assignments
    # -----------------------------------------------------------------------
    pieces: List[PieceSpec] = [
        PieceSpec(
            num=1, piece_id="BG_MAIN", label="Gray-Blue Background",
            color_key="gray_blue", texture="bg_tbd", z_tier=1.0,
            raw_poly=bg_raw, fence_inset_mm=LEADING_HALF_MM,
        ),
        PieceSpec(
            num=2, piece_id="CHEST", label="Fluffy White Chest",
            color_key="white", texture="clipped_lambswool_curls", z_tier=2.0,
            raw_poly=chest_clean_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("chest_left_fold", catmull_rom_open(px_to_mm([(252, 610), (264, 655), (272, 700)])), 1.3, 0.55),
                GrooveSpec("chest_right_fold", catmull_rom_open(px_to_mm([(454, 606), (446, 654), (442, 700)])), 1.3, 0.55),
            ],
        ),
        PieceSpec(
            num=3, piece_id="COLLAR", label="Teal Collar Strap",
            color_key="teal", texture="woven_strap", z_tier=2.5,
            raw_poly=collar_clean_raw, fence_inset_mm=LEADING_HALF_MM,
        ),
        PieceSpec(
            num=4, piece_id="ID_TAG", label="Silver Metal ID Tag",
            color_key="silver_gray", texture="beveled_metal_tag", z_tier=2.8,
            raw_poly=id_tag_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=5, piece_id="EAR_L_MAIN", label="Left Ear (Charcoal Curls)",
            color_key="charcoal", texture="poodle_ear_curls", z_tier=2.4,
            raw_poly=ear_l_main_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("ear_l_wave1", catmull_rom_open(px_to_mm([(226, 305), (206, 344), (192, 386)])), 1.4, 0.70),
                GrooveSpec("ear_l_wave2", catmull_rom_open(px_to_mm([(228, 398), (212, 434), (198, 466)])), 1.4, 0.70),
            ],
        ),
        PieceSpec(
            num=6, piece_id="EAR_L_FROST_TOP", label="Left Ear Upper Frost",
            color_key="silver_gray", texture="poodle_ear_curls", z_tier=2.5,
            raw_poly=ear_l_frost_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=7, piece_id="EAR_L_FROST_LOW", label="Left Ear Lower Frost",
            color_key="silver_gray", texture="poodle_ear_curls", z_tier=2.5,
            raw_poly=ear_l_frost_low_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=8, piece_id="EAR_R_MAIN", label="Right Ear (Charcoal Curls)",
            color_key="charcoal", texture="poodle_ear_curls", z_tier=2.4,
            raw_poly=ear_r_main_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("ear_r_wave1", catmull_rom_open(px_to_mm([(464, 305), (484, 344), (498, 388)])), 1.4, 0.70),
                GrooveSpec("ear_r_wave2", catmull_rom_open(px_to_mm([(462, 398), (480, 436), (496, 466)])), 1.4, 0.70),
            ],
        ),
        PieceSpec(
            num=9, piece_id="EAR_R_FROST_TOP", label="Right Ear Upper Frost",
            color_key="silver_gray", texture="poodle_ear_curls", z_tier=2.5,
            raw_poly=ear_r_frost_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=10, piece_id="EAR_R_FROST_LOW", label="Right Ear Lower Frost",
            color_key="silver_gray", texture="poodle_ear_curls", z_tier=2.5,
            raw_poly=ear_r_frost_low_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=11, piece_id="HEAD_FACE", label="Charcoal Head & Cheeks",
            color_key="charcoal", texture="directional_face_fur", z_tier=2.8,
            raw_poly=head_face_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("brow_left", catmull_rom_open(px_to_mm([(244, 240), (268, 229), (294, 238)])), 1.1, 0.60),
                GrooveSpec("brow_right", catmull_rom_open(px_to_mm([(386, 238), (412, 230), (436, 242)])), 1.1, 0.60),
                GrooveSpec("forehead_dip", catmull_rom_open(px_to_mm([(335, 248), (341, 260), (347, 248)])), 1.0, 0.55),
            ],
        ),
        PieceSpec(
            num=12, piece_id="CROWN_FROST_L", label="Left Crown Frost",
            color_key="silver_gray", texture="directional_face_fur", z_tier=2.7,
            raw_poly=crown_frost_l_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=13, piece_id="CROWN_FROST_R", label="Right Crown Frost",
            color_key="silver_gray", texture="directional_face_fur", z_tier=2.7,
            raw_poly=crown_frost_r_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=14, piece_id="BLAZE", label="White Forehead Blaze",
            color_key="white", texture="soft_radial_fur", z_tier=2.9,
            raw_poly=blaze_raw, fence_inset_mm=0.55,
        ),
        PieceSpec(
            num=15, piece_id="EYE_L_IRIS", label="Left Eye (Warm Brown)",
            color_key="warm_brown", texture="smooth_domed_iris", z_tier=3.0,
            raw_poly=eye_l_iris_raw, fence_inset_mm=0.40, keep_sharp=True,
        ),
        PieceSpec(
            num=16, piece_id="EYE_L_CATCH", label="Left Eye Catchlight",
            color_key="white", texture="glossy_dot", z_tier=3.2,
            raw_poly=eye_l_catch, fence_inset_mm=0.0, keep_sharp=True,
        ),
        PieceSpec(
            num=17, piece_id="EYE_R_IRIS", label="Right Eye (Warm Brown)",
            color_key="warm_brown", texture="smooth_domed_iris", z_tier=3.0,
            raw_poly=eye_r_iris_raw, fence_inset_mm=0.40, keep_sharp=True,
        ),
        PieceSpec(
            num=18, piece_id="EYE_R_CATCH", label="Right Eye Catchlight",
            color_key="white", texture="glossy_dot", z_tier=3.2,
            raw_poly=eye_r_catch, fence_inset_mm=0.0, keep_sharp=True,
        ),
        PieceSpec(
            num=19, piece_id="MUZZLE", label="Pillowy White Muzzle",
            color_key="white", texture="muzzle_radial_tufts", z_tier=3.4,
            raw_poly=muzzle_clean_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("philtrum", catmull_rom_open(px_to_mm([(342, 415), (342, 434)])), 1.2, 0.70),
            ],
        ),
        PieceSpec(
            num=20, piece_id="NOSE", label="3D Sculpted Black Nose",
            color_key="black", texture="leather_pebble_nose", z_tier=4.2,
            raw_poly=nose_raw, fence_inset_mm=0.50,
        ),
        PieceSpec(
            num=21, piece_id="TONGUE", label="Happy Pink Tongue",
            color_key="pink", texture="cupped_tongue", z_tier=3.1,
            raw_poly=tongue_raw, fence_inset_mm=0.55,
            grooves=[
                GrooveSpec("tongue_crease", catmull_rom_open(px_to_mm([(342, 452), (343, 498), (343, 540)])), 1.6, 0.80),
            ],
        ),
        PieceSpec(
            num=22, piece_id="CHIN", label="White Lower Chin",
            color_key="white", texture="soft_radial_fur", z_tier=2.9,
            raw_poly=chin_raw, fence_inset_mm=0.55,
        ),
    ]

    # -----------------------------------------------------------------------
    # 4. Compute Recessed Pockets & 0.20 mm Clearance Tiles + Printability Audit
    # -----------------------------------------------------------------------
    stats = {"frame_mm": [FRAME_WIDTH_MM, FRAME_HEIGHT_MM], "clearance_mm": CLEARANCE_MM, "pieces": [], "warnings": []}

    for p in pieces:
        if p.piece_id in ("EYE_L_CATCH", "EYE_R_CATCH"):
            center = p.raw_poly.centroid
            p.pocket_poly = center.buffer(1.40, quad_segs=24)
            p.tile_poly = center.buffer(1.40 - CLEARANCE_MM, quad_segs=24)  # 2.40 mm diameter pin
        else:
            pocket = p.raw_poly.buffer(-p.fence_inset_mm, join_style=1)
            if not p.keep_sharp and CORNER_SMOOTH_MM > 0:
                pocket = pocket.buffer(-CORNER_SMOOTH_MM, join_style=1).buffer(CORNER_SMOOTH_MM, join_style=1)
            pocket = keep_largest(pocket)
            p.pocket_poly = pocket
            p.tile_poly = keep_largest(pocket.buffer(-CLEARANCE_MM, join_style=1))

        area = p.tile_poly.area if p.tile_poly and not p.tile_poly.is_empty else 0.0
        core = p.tile_poly.buffer(-0.6) if p.tile_poly else Polygon()
        if core.is_empty:
            stats["warnings"].append(f"#{p.num} {p.piece_id}: thin/small core (area={area:.1f} mm2)")

        stats["pieces"].append({
            "num": p.num,
            "id": p.piece_id,
            "label": p.label,
            "color": p.color_key,
            "texture": p.texture,
            "area_mm2": round(area, 1),
            "interior_holes": len(p.tile_poly.interiors) if p.tile_poly else 0,
            "grooves": [g.name for g in p.grooves],
        })

    return frame_rect, pieces, stats


# ---------------------------------------------------------------------------
# Visualization Helpers
# ---------------------------------------------------------------------------
def _fill_poly_with_holes(ax, poly: Polygon, **kwargs):
    from matplotlib.path import Path as MplPath
    from matplotlib.patches import PathPatch

    if poly is None or poly.is_empty:
        return
    polys = [poly] if isinstance(poly, Polygon) else [g for g in poly.geoms if isinstance(g, Polygon)]
    for g in polys:
        verts = []
        codes = []
        ext = list(g.exterior.coords)
        verts.extend(ext)
        codes.extend([MplPath.MOVETO] + [MplPath.LINETO] * (len(ext) - 2) + [MplPath.CLOSEPOLY])
        for hole in g.interiors:
            hcoords = list(hole.coords)
            verts.extend(hcoords)
            codes.extend([MplPath.MOVETO] + [MplPath.LINETO] * (len(hcoords) - 2) + [MplPath.CLOSEPOLY])
        patch = PathPatch(MplPath(verts, codes), **kwargs)
        ax.add_patch(patch)


def render_previews(src_img_path: Path, out_dir: Path):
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
    print(f"Total tiles: {len(pieces)} (0.20 mm XY clearance)")
    if stats["warnings"]:
        print("WARNINGS:", stats["warnings"])
    else:
        print("All pieces pass minimum printability core check!")

    # -----------------------------------------------------------------------
    # 1. OVERLAY PROOF on Truman's photo
    # -----------------------------------------------------------------------
    arr = np.array(Image.open(src_img_path))
    fig, ax = plt.subplots(figsize=(8.0, 9.8), dpi=160)
    ax.imshow(arr)
    ax.set_xlim(95, 590)
    ax.set_ylim(745, 130)

    fx, fy = zip(*mm_to_px(list(frame_rect.exterior.coords)))
    ax.plot(fx, fy, color="#FF5252", linewidth=2.0, linestyle="--", zorder=3)

    for p in pieces:
        if p.piece_id == "BG_MAIN" or p.tile_poly is None or p.tile_poly.is_empty:
            continue
        ext_px = mm_to_px(list(p.tile_poly.exterior.coords))
        holes_px = [mm_to_px(list(inter.coords)) for inter in p.tile_poly.interiors]
        poly_px = Polygon(ext_px, holes_px)
        _fill_poly_with_holes(
            ax, poly_px, facecolor=PALETTE[p.color_key]["hex"],
            edgecolor="#00E5FF", linewidth=1.2, alpha=0.40, zorder=4
        )
        for g in p.grooves:
            gpx = mm_to_px(g.points_mm)
            gxs, gys = zip(*gpx)
            ax.plot(gxs, gys, color="#FFEA00", linewidth=2.2, solid_capstyle="round", zorder=6)

        rp = p.tile_poly.representative_point()
        cx, cy = mm_to_px([(rp.x, rp.y)])[0]
        if p.piece_id not in ("EYE_L_CATCH", "EYE_R_CATCH"):
            ax.text(
                cx, cy, str(p.num), color="white", fontsize=7.5, fontweight="bold",
                ha="center", va="center", zorder=8,
                bbox=dict(boxstyle="circle,pad=0.16", facecolor="black", edgecolor="cyan", alpha=0.80, lw=0.6)
            )

    ax.set_title("Truman Overlay Alignment Proof (Rev 2) — Yellow = Etched Grooves", fontsize=10.5, fontweight="bold")
    ax.axis("off")
    plt.tight_layout()
    plt.savefig(out_dir / "overlay_proof.png", dpi=160)
    plt.close()

    # -----------------------------------------------------------------------
    # 2. CLEAN 2D STAINED-GLASS MOSAIC PREVIEW
    # -----------------------------------------------------------------------
    fig = plt.figure(figsize=(14.0, 10.2), dpi=180, facecolor="#F5F3EE")
    gs = GridSpec(2, 2, width_ratios=[1.52, 1.0], height_ratios=[1.48, 1.0], wspace=0.14, hspace=0.18)

    ax_main = fig.add_subplot(gs[:, 0])
    ax_main.set_facecolor("#F5F3EE")

    shadow = mpatches.FancyBboxPatch(
        (2.8, -2.8), FRAME_WIDTH_MM, FRAME_HEIGHT_MM,
        boxstyle=f"round,pad=0.0,rounding_size={FRAME_CORNER_RADIUS_MM}",
        facecolor="#00000028", edgecolor="none", zorder=1
    )
    ax_main.add_patch(shadow)

    frame_patch = mpatches.FancyBboxPatch(
        (0.0, 0.0), FRAME_WIDTH_MM, FRAME_HEIGHT_MM,
        boxstyle=f"round,pad=0.0,rounding_size={FRAME_CORNER_RADIUS_MM}",
        facecolor=PALETTE["black"]["hex"], edgecolor="#333336", linewidth=1.0, zorder=2
    )
    ax_main.add_patch(frame_patch)

    hole_outer = mpatches.Circle((HANG_HOLE_X_MM, HANG_HOLE_Y_MM), HANG_HOLE_DIAMETER_MM / 2.0,
                                 facecolor="#F5F3EE", edgecolor="#444", lw=0.8, zorder=10)
    ax_main.add_patch(hole_outer)

    groove_colors = {
        "charcoal": "#1A1C20",
        "white": "#C4C0B5",
        "pink": "#A84E5D",
    }

    for p in pieces:
        if p.pocket_poly is None or p.pocket_poly.is_empty:
            continue
        _fill_poly_with_holes(ax_main, p.pocket_poly, facecolor="#101114", edgecolor="#101114", linewidth=0.3, zorder=4)
        if p.tile_poly is None or p.tile_poly.is_empty:
            continue
        col = PALETTE[p.color_key]["hex"]
        edge_col = "#4A4E56" if p.color_key == "black" else "#00000038"
        _fill_poly_with_holes(ax_main, p.tile_poly, facecolor=col, edgecolor=edge_col, linewidth=0.6, zorder=6)

        if p.piece_id == "NOSE":
            for nx, ny, ang in [(324, 376, 26), (360, 376, -26)]:
                n_poly = ellipse_from_px(nx, ny, 7.2, 4.6, angle_deg=ang, n=24)
                _fill_poly_with_holes(ax_main, n_poly, facecolor="#0B0B0D", edgecolor="#3E424A", lw=0.7, zorder=7)
            nh = ellipse_from_px(342, 358, 13.5, 4.5, angle_deg=0, n=24)
            _fill_poly_with_holes(ax_main, nh, facecolor="#FFFFFF", edgecolor="none", alpha=0.14, zorder=7)

        # Subtle whisker/freckle dimples hint on white muzzle
        if p.piece_id == "MUZZLE":
            for wx, wy in [(274, 392), (284, 410), (266, 408), (410, 392), (400, 410), (418, 408)]:
                mx, my = px_to_mm([(wx, wy)])[0]
                dot = mpatches.Circle((mx, my), 0.75, facecolor="#CFCBC0", edgecolor="none", alpha=0.85, zorder=6.8)
                ax_main.add_patch(dot)

        if p.texture == "poodle_ear_curls":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            for cy in np.arange(miny + 4.5, maxy - 3.0, 7.2):
                xs_c = np.linspace(minx + 1.0, maxx - 1.0, 50)
                ys_c = cy + 1.8 * np.sin(xs_c * 0.35 + cy * 0.25)
                cline = LineString(list(zip(xs_c, ys_c))).intersection(p.tile_poly.buffer(-1.0))
                if not cline.is_empty:
                    geoms = [cline] if cline.geom_type == "LineString" else list(cline.geoms)
                    lcol = "#565B64" if p.color_key == "charcoal" else "#BCC2CB"
                    for seg in geoms:
                        if seg.geom_type == "LineString" and seg.length > 2.5:
                            sxs, sys_ = zip(*seg.coords)
                            ax_main.plot(sxs, sys_, color=lcol, lw=0.8, alpha=0.55, zorder=6.5)

        if p.texture == "clipped_lambswool_curls":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            for row, gy in enumerate(np.arange(miny + 4.0, maxy - 3.0, 7.2)):
                off = 3.6 if row % 2 else 0.0
                for gx in np.arange(minx + 4.0 + off, maxx - 3.0, 7.2):
                    if p.tile_poly.buffer(-2.2).contains(Point(gx, gy)):
                        arc = mpatches.Arc((gx, gy), 3.6, 3.0, angle=(row * 35) % 180,
                                           theta1=20, theta2=230, color="#D8D4C9", lw=0.75, alpha=0.75, zorder=6.5)
                        ax_main.add_patch(arc)

        for g in p.grooves:
            gxs, gys = zip(*g.points_mm)
            gcol = groove_colors.get(p.color_key, "#333333")
            ax_main.plot(gxs, gys, color=gcol, linewidth=1.9, solid_capstyle="round", zorder=8)

        if p.piece_id not in ("EYE_L_CATCH", "EYE_R_CATCH"):
            rp = p.tile_poly.representative_point()
            lx, ly = rp.x, rp.y
            if p.piece_id == "BG_MAIN":
                lx, ly = 26.0, 182.0
            elif p.piece_id == "HEAD_FACE":
                lx, ly = px_to_mm([(342, 266)])[0]
            elif p.piece_id == "MUZZLE":
                lx, ly = px_to_mm([(342, 316)])[0]
            elif p.piece_id == "CHEST":
                lx, ly = px_to_mm([(295, 668)])[0]
            elif p.piece_id == "COLLAR":
                lx, ly = px_to_mm([(274, 580)])[0]
            elif p.piece_id in ("EYE_L_IRIS", "EYE_R_IRIS"):
                lx, ly = px_to_mm([(268, 277) if p.piece_id == "EYE_L_IRIS" else (412, 279)])[0]
            txt_col = "#FFFFFF" if p.color_key in ("black", "charcoal", "warm_brown", "teal", "gray_blue") else "#222222"
            ax_main.text(lx, ly, str(p.num), color=txt_col, fontsize=6.8, fontweight="bold",
                         ha="center", va="center", zorder=11, alpha=0.88)

    ax_main.annotate("", xy=(-11, 0), xytext=(-11, FRAME_HEIGHT_MM),
                     arrowprops=dict(arrowstyle="<->", color="#333", lw=1.0))
    ax_main.text(-16, FRAME_HEIGHT_MM / 2.0, f'{FRAME_HEIGHT_MM/25.4:.2f}" ({FRAME_HEIGHT_MM:.1f} mm)',
                 rotation=90, ha="center", va="center", fontsize=9.0, fontweight="bold", color="#222")
    ax_main.annotate("", xy=(0, -11), xytext=(FRAME_WIDTH_MM, -11),
                     arrowprops=dict(arrowstyle="<->", color="#333", lw=1.0))
    ax_main.text(FRAME_WIDTH_MM / 2.0, -17, f'{FRAME_WIDTH_MM/25.4:.2f}" ({FRAME_WIDTH_MM:.1f} mm)',
                 ha="center", va="center", fontsize=9.0, fontweight="bold", color="#222")

    ax_main.annotate("6.0 mm hanging hole", xy=(HANG_HOLE_X_MM + 4.0, HANG_HOLE_Y_MM),
                     xytext=(HANG_HOLE_X_MM + 24.0, HANG_HOLE_Y_MM + 3.0),
                     fontsize=7.8, fontweight="bold", color="#222",
                     arrowprops=dict(arrowstyle="->", color="#222", lw=0.8), zorder=12)

    ax_main.set_xlim(-26, FRAME_WIDTH_MM + 12)
    ax_main.set_ylim(-24, FRAME_HEIGHT_MM + 14)
    ax_main.set_aspect("equal")
    ax_main.axis("off")
    ax_main.set_title("Truman Stained-Glass Bas-Relief Mosaic — Rev 2 (22 Tiles + Rounded 8\" Frame)",
                      fontsize=11.0, fontweight="bold", pad=10, color="#1D1E22")

    # Right Top: Filament Color Legend & Piece Map
    ax_leg = fig.add_subplot(gs[0, 1])
    ax_leg.set_facecolor("#FFFFFF")
    ax_leg.set_xlim(0, 10)
    ax_leg.set_ylim(0, 10)
    ax_leg.axis("off")
    card1 = mpatches.FancyBboxPatch((0.1, 0.1), 9.8, 9.8, boxstyle="round,pad=0.05,rounding_size=0.35",
                                    facecolor="#FFFFFF", edgecolor="#D8D4C9", lw=1.0)
    ax_leg.add_patch(card1)
    ax_leg.text(0.50, 9.25, "Filament Colors & Piece Map (8 Colors, 22 Tiles)",
                fontsize=9.1, fontweight="bold", color="#1D1E22")

    color_groups = [
        ("black", "Frame, fences, mouth, pupils & #20 3D sculpted nose"),
        ("gray_blue", "#1 Solid gray-blue background (texture options attached)"),
        ("charcoal", "#5, #8 Curly ears; #11 Head & cheeks (with brow grooves)"),
        ("silver_gray", "#6-7, #9-10 Ear frost curls; #12-13 Crown frost; #4 ID tag"),
        ("white", "#2 Chest; #14 Blaze; #19 Muzzle; #22 Chin; #16,#18 Catchlights"),
        ("pink", "#21 Happy cupped tongue (with carved center crease)"),
        ("warm_brown", "#15, #17 Soulful warm-brown domed irises"),
        ("teal", "#3 Clean curved collar strap (no bulky receiver box)"),
    ]
    y_cur = 8.35
    for ckey, desc in color_groups:
        sw = mpatches.FancyBboxPatch((0.55, y_cur - 0.34), 0.72, 0.56,
                                     boxstyle="round,pad=0.02,rounding_size=0.10",
                                     facecolor=PALETTE[ckey]["hex"], edgecolor="#555", lw=0.7)
        ax_leg.add_patch(sw)
        ax_leg.text(1.50, y_cur + 0.04, PALETTE[ckey]["name"], fontsize=8.3, fontweight="bold", color="#1D1E22")
        ax_leg.text(1.50, y_cur - 0.32, desc, fontsize=7.2, color="#4E4E52")
        y_cur -= 1.02

    # Right Bottom: Original Photo Thumbnail + Fit & Construction Notes
    ax_bot = fig.add_subplot(gs[1, 1])
    ax_bot.set_facecolor("#FFFFFF")
    ax_bot.set_xlim(0, 10)
    ax_bot.set_ylim(0, 10)
    ax_bot.axis("off")
    card2 = mpatches.FancyBboxPatch((0.1, 0.1), 9.8, 9.8, boxstyle="round,pad=0.05,rounding_size=0.35",
                                    facecolor="#FFFFFF", edgecolor="#D8D4C9", lw=1.0)
    ax_bot.add_patch(card2)
    ax_bot.text(0.55, 9.0, "Reference & Print Specifications", fontsize=9.8, fontweight="bold", color="#1D1E22")

    ax_ins = ax_bot.inset_axes([0.05, 0.10, 0.36, 0.74])
    ax_ins.imshow(arr[145:730, 105:577])
    ax_ins.axis("off")
    ax_ins.set_title("Reference Crop", fontsize=7.5, color="#555", pad=3)

    notes = [
        "• XY Fit Clearance: 0.20 mm all sides",
        "• Black Leading Walls: ~1.16 mm wide",
        "• Backing Frame: 3.0 mm floor + 2.4 mm",
        "  raised fences + 0.4×8 mm corner",
        "  adhesion tags for warp-free printing",
        "• 3D Relief Hierarchy (low → high):",
        "  Background → Chest → Collar/Ears →",
        "  Head/Eyes → Pillowy Muzzle → Nose!",
        "• Etched Grooves (no heavy black lines):",
        "  Brow arches, ear curls, philtrum,",
        "  tongue crease, whisker dimples & chest",
    ]
    yn = 7.95
    for line in notes:
        ax_bot.text(4.35, yn, line, fontsize=7.3, color="#2D2E32", va="top")
        yn -= 0.70

    plt.savefig(out_dir / "mosaic_2d_preview.png", dpi=180, bbox_inches="tight", facecolor="#F5F3EE")
    plt.close()


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    render_previews(root / "reference" / "source.jpg", root / "preview")
