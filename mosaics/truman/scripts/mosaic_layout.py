#!/usr/bin/env python3
"""
Parametric 2D stained-glass bas-relief mosaic layout for Truman (8.00" x 6.77" portrait).

Rev 4 (Anatomical Head Width & Full Body Continuation):
- Widened the head/cheeks to match Truman's true photo width (ear-to-head creases moved
  out to the actual shadow folds at x ~ 204..235 on left and x ~ 488..455 on right).
- Re-framed horizontal scale (SRC_CENTER_X = 341.0, inner width spanning x_px = 88..594)
  and extended Truman's fluffy white shoulder/body naturally off the right-hand frame edge
  (below his right ear, y_px ~ 472..705) so his body matches the photo instead of looking
  stunted inside the frame.
- Preserves all Rev 3 high-precision lifelike facial landmarks (eyes, slanted blaze, muzzle,
  nose, exact tongue shape, broad chin pad, snug teal collar, silver ID tag) and all-black
  contoured head & curly ears (7 filament colors, 16 tiles, 0.20 mm XY clearance).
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
CORNER_SMOOTH_MM = 0.30          # Subtle corner rounding for 0.4 mm nozzle

# Top-center hanging through-hole (6.0 mm bore through background + black backing)
HANG_HOLE_X_MM = FRAME_WIDTH_MM / 2.0
HANG_HOLE_Y_MM = FRAME_HEIGHT_MM - 11.5
HANG_HOLE_DIAMETER_MM = 6.0

# Mapping from source.jpg pixel coords (577 x 1024) -> frame coords (x_mm, y_mm)
# Inner frame width = 163.6 mm spans x_px in [88, 594] (centered on face x=341),
# giving ~12 mm breathing room left of left ear, ~6.5 mm right of right ear,
# and letting Truman's white shoulder/body sweep naturally off the right-hand edge!
SRC_CENTER_X = 341.0
SRC_CROWN_Y = 164.0
SRC_BOTTOM_Y = 704.0

TOP_MARGIN_MM = 24.5             # Breathing room above crown (clears hanging hole cleanly)
BOTTOM_BORDER_MM = OUTER_BORDER_MM
ART_HEIGHT_MM = FRAME_HEIGHT_MM - TOP_MARGIN_MM - BOTTOM_BORDER_MM  # 174.5 mm
MM_PER_PX = ART_HEIGHT_MM / (SRC_BOTTOM_Y - SRC_CROWN_Y)            # ~0.32315 mm/px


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
# Color Palette (7 Filament Colors)
# ---------------------------------------------------------------------------
PALETTE: Dict[str, Dict[str, str]] = {
    "black": {
        "name": "Black PLA",
        "hex": "#1B1C20",
        "tile_hex": "#272930",
        "desc": "Frame, fences, mouth, pupils; #5-6 ears, #7 head, #14 nose",
    },
    "gray_blue": {
        "name": "Gray-Blue PLA",
        "hex": "#6E8598",
        "desc": "Solid background field",
    },
    "white": {
        "name": "White PLA",
        "hex": "#F4F2EC",
        "desc": "Chest/body, slanted blaze, muzzle, chin pad & eye catchlights",
    },
    "pink": {
        "name": "Pink PLA",
        "hex": "#DF8190",
        "desc": "Photo-faithful happy tongue (sculpted center crease)",
    },
    "warm_brown": {
        "name": "Warm Brown PLA",
        "hex": "#6E4326",
        "desc": "Lifelike dark-brown domed irises",
    },
    "teal": {
        "name": "Teal Blue PLA",
        "hex": "#3B8EA5",
        "desc": "Snug curved collar strap",
    },
    "silver_gray": {
        "name": "Silver / Light Gray PLA",
        "hex": "#A8B0BA",
        "desc": "Hanging metal ID tag",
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
    """Build exact, photo-faithful 2D stained-glass polygons for Truman (Rev 4)."""
    frame_rect = rounded_rect(0.0, 0.0, FRAME_WIDTH_MM, FRAME_HEIGHT_MM, FRAME_CORNER_RADIUS_MM)
    inner_field = rounded_rect(
        OUTER_BORDER_MM,
        OUTER_BORDER_MM,
        FRAME_WIDTH_MM - OUTER_BORDER_MM,
        FRAME_HEIGHT_MM - OUTER_BORDER_MM,
        max(1.5, FRAME_CORNER_RADIUS_MM - OUTER_BORDER_MM),
    )

    # -----------------------------------------------------------------------
    # 1. Exact Photo-Traced Silhouettes (Rev 4: True Wide Head + Right-Edge Body!)
    # -----------------------------------------------------------------------

    # Main head silhouette — broad, plush poodle skull & full cheeks following the
    # real cheek-to-ear shadow fold (x ~ 204..235 on left, x ~ 488..455 on right!)
    head_main_px = [
        (332, 172),  # gentle crown dip near blaze
        (358, 167),
        (386, 165),  # natural slightly higher right crown dome
        (420, 174),
        (452, 195),
        (476, 224),  # wide right upper temple
        (490, 260),  # wide right temple/ear fold
        (488, 304),  # broad right upper cheek
        (482, 348),  # full mid-right cheek
        (474, 392),  # curves gently inward beside muzzle
        (462, 434),
        (448, 474),  # right lower cheek meeting inner ear
        (424, 512),  # right jaw meeting collar
        (394, 540),
        (344, 558),  # behind chin
        (292, 536),
        (264, 498),  # left jaw meeting collar
        (244, 464),  # left lower cheek meeting inner ear
        (230, 424),
        (218, 382),  # curves gently inward beside muzzle
        (208, 338),  # full mid-left cheek
        (204, 294),  # broad left upper cheek
        (206, 256),  # wide left temple/ear fold
        (220, 224),  # wide left upper temple
        (244, 196),
        (276, 177),
        (312, 169),
    ]
    head_raw = poly_from_px(head_main_px, samples=12)

    # Left Ear (viewer's left) — hangs naturally OUTSIDE the broad left cheek!
    ear_l_px = [
        (210, 250),  # emerges cleanly from broad left temple
        (184, 272),
        (160, 302),
        (142, 338),
        (131, 378),
        (127, 418),  # widest natural curly swell
        (138, 456),
        (158, 486),
        (186, 504),
        (216, 508),  # soft curly bottom lobe
        (240, 496),
        (246, 466),  # inner ear bottom meeting cheek
        (230, 424),
        (218, 382),
        (208, 338),
        (204, 294),
    ]
    ear_l_raw = poly_from_px(ear_l_px, samples=12)

    # Right Ear (viewer's right) — hangs naturally OUTSIDE the broad right cheek!
    ear_r_px = [
        (486, 252),  # emerges cleanly from broad right temple
        (512, 274),
        (536, 306),
        (556, 342),
        (570, 382),
        (575, 422),  # gently rounded outer curl
        (565, 460),
        (544, 490),
        (514, 508),  # soft curly bottom lobe
        (484, 508),
        (456, 492),
        (448, 468),  # inner ear bottom meeting cheek
        (462, 434),
        (474, 392),
        (482, 348),
        (488, 304),
    ]
    ear_r_raw = poly_from_px(ear_r_px, samples=12)

    # Exact Slanted White Forehead Blaze (traced from zoom_eyes_crown.png!)
    blaze_cut_px = [
        (312, 152),
        (338, 154),
        (336, 178),
        (334, 198),
        (339, 214),
        (334, 222),
        (322, 206),
        (315, 186),
    ]
    blaze_raw = keep_largest(poly_from_px(blaze_cut_px, samples=10).intersection(head_raw))

    # Exact White Muzzle (traced from zoom_eyes_crown.png + zoom_muzzle_tongue_chin.png!)
    muzzle_px = [
        (334, 286),
        (356, 290),
        (382, 306),
        (408, 324),
        (424, 348),
        (428, 372),
        (426, 386),
        (438, 404),
        (438, 426),
        (424, 448),
        (408, 466),
        (392, 470),
        (372, 460),
        (346, 456),
        (318, 460),
        (294, 466),
        (276, 462),
        (262, 444),
        (252, 422),
        (252, 398),
        (264, 372),
        (272, 344),
        (288, 318),
        (310, 296),
    ]
    muzzle_raw = poly_from_px(muzzle_px, samples=12)

    # Exact 3D Sculpted Black Nose (y=362..430)
    nose_px = [
        (345, 362),
        (368, 364),
        (386, 376),
        (390, 394),
        (383, 413),
        (366, 426),
        (346, 430),
        (325, 425),
        (308, 411),
        (302, 392),
        (308, 374),
        (325, 364),
    ]
    nose_raw = poly_from_px(nose_px, samples=12)

    # Exact Lifelike Eyes (traced from zoom_eyes_crown.png)
    eye_l_outer_px = [
        (255, 275),
        (262, 260),
        (274, 256),
        (287, 262),
        (292, 273),
        (286, 281),
        (274, 284),
        (261, 282),
    ]
    eye_l_outer = poly_from_px(eye_l_outer_px, samples=10)
    eye_l_pupil = ellipse_from_px(275, 268, 8.2, 8.2)
    eye_l_catch = ellipse_from_px(276, 263, 4.0, 4.0)

    eye_r_outer_px = [
        (395, 273),
        (400, 262),
        (413, 258),
        (425, 264),
        (431, 276),
        (425, 284),
        (412, 286),
        (400, 282),
    ]
    eye_r_outer = poly_from_px(eye_r_outer_px, samples=10)
    eye_r_pupil = ellipse_from_px(412, 270, 8.2, 8.2)
    eye_r_catch = ellipse_from_px(412, 265, 4.0, 4.0)

    # Exact Open Mouth Cavity
    mouth_cavity_px = [
        (276, 462),
        (308, 458),
        (346, 454),
        (382, 460),
        (406, 468),
        (400, 502),
        (394, 534),
        (384, 554),
        (366, 569),
        (344, 574),
        (320, 569),
        (300, 554),
        (292, 530),
        (284, 496),
    ]
    mouth_cavity_raw = poly_from_px(mouth_cavity_px, samples=12)

    # Exact Lifelike Pink Tongue
    tongue_px = [
        (298, 464),
        (322, 460),
        (346, 458),
        (370, 460),
        (388, 465),
        (385, 482),
        (381, 498),
        (386, 512),
        (385, 530),
        (379, 547),
        (369, 559),
        (356, 566),
        (342, 568),
        (326, 565),
        (313, 557),
        (305, 542),
        (301, 524),
        (297, 511),
        (303, 501),
        (301, 482),
    ]
    tongue_raw = poly_from_px(tongue_px, samples=10)

    # Exact Broad Furry Lower Chin Pad
    chin_px = [
        (283, 522),
        (292, 532),
        (300, 554),
        (320, 570),
        (344, 575),
        (368, 569),
        (385, 552),
        (395, 528),
        (402, 540),
        (392, 564),
        (376, 581),
        (354, 591),
        (332, 591),
        (308, 583),
        (292, 568),
        (282, 546),
    ]
    chin_raw = poly_from_px(chin_px, samples=12)

    # Snug Curved Teal Collar
    collar_px = [
        (232, 504),
        (258, 548),
        (292, 578),
        (338, 592),
        (382, 582),
        (420, 554),
        (452, 512),
        (462, 536),
        (434, 576),
        (394, 604),
        (344, 616),
        (292, 606),
        (250, 578),
        (224, 534),
    ]
    collar_raw = poly_from_px(collar_px, samples=12)

    # Exact Silver Metal ID Tag (x=356..395, y=636..696)
    id_tag_px = [
        (372, 636),
        (390, 646),
        (395, 672),
        (386, 694),
        (368, 697),
        (354, 684),
        (354, 658),
        (360, 640),
    ]
    id_tag_raw = poly_from_px(id_tag_px, samples=10)

    # Fluffy White Chest & Body — faithfully extending OFF the right-hand boundary
    # AND bottom boundary of the frame, just like the original photograph!
    chest_px = [
        (222, 512),  # left neck under left ear
        (210, 556),  # natural fluffy chest tuft on left
        (220, 600),
        (230, 646),
        (244, 690),
        (254, 730),  # extends past bottom border so intersection is crisp & flush
        (615, 730),  # extends PAST right frame edge (x_px=594) all the way across!
        (615, 466),  # right shoulder/flank extends cleanly off the right-hand edge below right ear!
        (572, 474),  # right shoulder emerging seamlessly behind lower right ear
        (526, 496),
        (472, 508),  # right neck under right ear
    ]
    chest_raw = poly_from_px(chest_px, samples=12).intersection(inner_field)

    # -----------------------------------------------------------------------
    # 2. Clean Non-Overlapping Z-Order Partitioning
    # -----------------------------------------------------------------------
    # Note: Head & Ears share the exact anatomical boundary curve so subtracting
    # ears from head produces a razor-clean, uniform ~1.16 mm shadow crease!
    head_exclusions = unary_union([
        ear_l_raw,
        ear_r_raw,
        blaze_raw,
        eye_l_outer,
        eye_r_outer,
        muzzle_raw,
        mouth_cavity_raw,
        chin_raw,
        collar_raw,
    ])
    head_face_raw = keep_largest(head_raw.difference(head_exclusions))

    muzzle_clean_raw = keep_largest(muzzle_raw.difference(unary_union([nose_raw, mouth_cavity_raw])))

    eye_l_iris_raw = keep_largest(eye_l_outer.difference(eye_l_pupil.union(eye_l_catch)))
    eye_r_iris_raw = keep_largest(eye_r_outer.difference(eye_r_pupil.union(eye_r_catch)))

    collar_clean_raw = keep_largest(collar_raw.difference(unary_union([chin_raw, mouth_cavity_raw, ear_l_raw, ear_r_raw])))

    tag_ring_zone = poly_from_px([(360, 606), (382, 606), (382, 642), (360, 642)], samples=4)
    chest_clean_raw = keep_largest(
        chest_raw.difference(
            unary_union([collar_raw, chin_raw, mouth_cavity_raw, ear_l_raw, ear_r_raw, id_tag_raw, tag_ring_zone])
        )
    )

    truman_union = unary_union([
        head_raw, ear_l_raw, ear_r_raw, muzzle_raw, mouth_cavity_raw,
        chin_raw, collar_raw, chest_raw, id_tag_raw,
    ])
    hang_hole_boss = Point(HANG_HOLE_X_MM, HANG_HOLE_Y_MM).buffer(HANG_HOLE_DIAMETER_MM / 2.0 + 1.8, quad_segs=32)
    bg_raw = keep_largest(inner_field.difference(truman_union.union(hang_hole_boss)))

    # -----------------------------------------------------------------------
    # 3. Assemble Piece List (16 Sculpted Tiles, 7 Filament Colors)
    # -----------------------------------------------------------------------
    pieces: List[PieceSpec] = [
        PieceSpec(
            num=1, piece_id="BG_MAIN", label="Gray-Blue Background",
            color_key="gray_blue", texture="bg_tbd", z_tier=1.0,
            raw_poly=bg_raw, fence_inset_mm=LEADING_HALF_MM,
        ),
        PieceSpec(
            num=2, piece_id="CHEST", label="Fluffy White Chest & Body",
            color_key="white", texture="clipped_lambswool_curls", z_tier=2.0,
            raw_poly=chest_clean_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("chest_left_fold", catmull_rom_open(px_to_mm([(274, 620), (284, 658), (294, 694)])), 1.2, 0.50),
                GrooveSpec("chest_shoulder_sweep", catmull_rom_open(px_to_mm([(490, 560), (478, 624), (470, 690)])), 1.3, 0.55),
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
            num=5, piece_id="EAR_L", label="Left Ear (Black Curly Relief)",
            color_key="black", texture="poodle_ear_curls", z_tier=2.6,
            raw_poly=ear_l_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("ear_l_curl1", catmull_rom_open(px_to_mm([(192, 290), (164, 336), (148, 386)])), 1.3, 0.70),
                GrooveSpec("ear_l_curl2", catmull_rom_open(px_to_mm([(206, 386), (186, 434), (174, 476)])), 1.3, 0.70),
            ],
        ),
        PieceSpec(
            num=6, piece_id="EAR_R", label="Right Ear (Black Curly Relief)",
            color_key="black", texture="poodle_ear_curls", z_tier=2.6,
            raw_poly=ear_r_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("ear_r_curl1", catmull_rom_open(px_to_mm([(506, 292), (534, 338), (550, 388)])), 1.3, 0.70),
                GrooveSpec("ear_r_curl2", catmull_rom_open(px_to_mm([(492, 388), (512, 436), (524, 478)])), 1.3, 0.70),
            ],
        ),
        PieceSpec(
            num=7, piece_id="HEAD_FACE", label="Broad Head & Cheeks (Black Relief)",
            color_key="black", texture="directional_face_fur", z_tier=2.9,
            raw_poly=head_face_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("brow_left", catmull_rom_open(px_to_mm([(252, 244), (274, 234), (298, 242)])), 1.1, 0.60),
                GrooveSpec("brow_right", catmull_rom_open(px_to_mm([(388, 244), (412, 235), (436, 246)])), 1.1, 0.60),
                GrooveSpec("forehead_curl", catmull_rom_open(px_to_mm([(334, 244), (344, 246), (356, 242)])), 1.1, 0.60),
            ],
        ),
        PieceSpec(
            num=8, piece_id="BLAZE", label="Slanted White Blaze",
            color_key="white", texture="soft_radial_fur", z_tier=3.0,
            raw_poly=blaze_raw, fence_inset_mm=0.50,
        ),
        PieceSpec(
            num=9, piece_id="EYE_L_IRIS", label="Left Eye (Warm Brown)",
            color_key="warm_brown", texture="smooth_domed_iris", z_tier=3.0,
            raw_poly=eye_l_iris_raw, fence_inset_mm=0.35, keep_sharp=True,
        ),
        PieceSpec(
            num=10, piece_id="EYE_L_CATCH", label="Left Eye Catchlight",
            color_key="white", texture="glossy_dot", z_tier=3.2,
            raw_poly=eye_l_catch, fence_inset_mm=0.0, keep_sharp=True,
        ),
        PieceSpec(
            num=11, piece_id="EYE_R_IRIS", label="Right Eye (Warm Brown)",
            color_key="warm_brown", texture="smooth_domed_iris", z_tier=3.0,
            raw_poly=eye_r_iris_raw, fence_inset_mm=0.35, keep_sharp=True,
        ),
        PieceSpec(
            num=12, piece_id="EYE_R_CATCH", label="Right Eye Catchlight",
            color_key="white", texture="glossy_dot", z_tier=3.2,
            raw_poly=eye_r_catch, fence_inset_mm=0.0, keep_sharp=True,
        ),
        PieceSpec(
            num=13, piece_id="MUZZLE", label="Pillowy White Muzzle",
            color_key="white", texture="muzzle_radial_tufts", z_tier=3.4,
            raw_poly=muzzle_clean_raw, fence_inset_mm=LEADING_HALF_MM,
            grooves=[
                GrooveSpec("philtrum", catmull_rom_open(px_to_mm([(346, 434), (346, 452)])), 1.2, 0.70),
            ],
        ),
        PieceSpec(
            num=14, piece_id="NOSE", label="3D Sculpted Black Nose",
            color_key="black", texture="leather_pebble_nose", z_tier=4.3,
            raw_poly=nose_raw, fence_inset_mm=0.50,
        ),
        PieceSpec(
            num=15, piece_id="TONGUE", label="Lifelike Pink Tongue",
            color_key="pink", texture="cupped_tongue", z_tier=3.1,
            raw_poly=tongue_raw, fence_inset_mm=0.55,
            grooves=[
                GrooveSpec("tongue_crease", catmull_rom_open(px_to_mm([(344, 464), (344, 506), (344, 548)])), 1.6, 0.85),
            ],
        ),
        PieceSpec(
            num=16, piece_id="CHIN", label="White Lower Chin Pad",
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
            p.pocket_poly = center.buffer(1.30, quad_segs=24)
            p.tile_poly = center.buffer(1.30 - CLEARANCE_MM, quad_segs=24)
        else:
            pocket = p.raw_poly.buffer(-p.fence_inset_mm, join_style=1)
            if not p.keep_sharp and CORNER_SMOOTH_MM > 0:
                pocket = pocket.buffer(-CORNER_SMOOTH_MM, join_style=1).buffer(CORNER_SMOOTH_MM, join_style=1)
            pocket = keep_largest(pocket)
            p.pocket_poly = pocket
            p.tile_poly = keep_largest(pocket.buffer(-CLEARANCE_MM, join_style=1))

        area = p.tile_poly.area if p.tile_poly and not p.tile_poly.is_empty else 0.0
        core = p.tile_poly.buffer(-0.55) if p.tile_poly else Polygon()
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
    for info in stats["pieces"]:
        print(f"  #{info['num']:2d} {info['id']:12s} ({info['color']:11s}): area={info['area_mm2']:7.1f} mm2, holes={info['interior_holes']}")
    if stats["warnings"]:
        print("WARNINGS:", stats["warnings"])
    else:
        print("All pieces pass minimum printability core check!")

    # -----------------------------------------------------------------------
    # 1. FULL + ZOOMED OVERLAY ALIGNMENT PROOF on Truman's photo
    # -----------------------------------------------------------------------
    arr = np.array(Image.open(src_img_path))
    fig, (ax_full, ax_face) = plt.subplots(1, 2, figsize=(14.0, 8.6), dpi=160)

    for ax, xlim, ylim, title in [
        (ax_full, (75, 610), (725, 130), "Full Portrait Overlay Proof (Rev 4)"),
        (ax_face, (185, 515), (605, 155), "Wide Head, Ear Creases & Facial Alignment"),
    ]:
        ax.imshow(arr)
        ax.set_xlim(*xlim)
        ax.set_ylim(*ylim)
        fx, fy = zip(*mm_to_px(list(frame_rect.exterior.coords)))
        ax.plot(fx, fy, color="#FF5252", linewidth=2.0, linestyle="--", zorder=3)

        for p in pieces:
            if p.piece_id == "BG_MAIN" or p.tile_poly is None or p.tile_poly.is_empty:
                continue
            rext = mm_to_px(list(p.raw_poly.exterior.coords))
            rxs, rys = zip(*rext)
            ax.plot(rxs, rys, color="#76FF03", linewidth=1.0, linestyle=":", alpha=0.85, zorder=5)

            ext_px = mm_to_px(list(p.tile_poly.exterior.coords))
            holes_px = [mm_to_px(list(inter.coords)) for inter in p.tile_poly.interiors]
            poly_px = Polygon(ext_px, holes_px)
            _fill_poly_with_holes(
                ax, poly_px, facecolor=PALETTE[p.color_key]["hex"],
                edgecolor="#00E5FF", linewidth=1.3, alpha=0.25, zorder=4
            )
            for g in p.grooves:
                gpx = mm_to_px(g.points_mm)
                gxs, gys = zip(*gpx)
                ax.plot(gxs, gys, color="#FFEA00", linewidth=2.0, solid_capstyle="round", zorder=6)

            if ax is ax_full and p.piece_id not in ("EYE_L_CATCH", "EYE_R_CATCH"):
                rp = p.tile_poly.representative_point()
                cx, cy = mm_to_px([(rp.x, rp.y)])[0]
                ax.text(
                    cx, cy, str(p.num), color="white", fontsize=7.5, fontweight="bold",
                    ha="center", va="center", zorder=8,
                    bbox=dict(boxstyle="circle,pad=0.15", facecolor="black", edgecolor="cyan", alpha=0.80, lw=0.6)
                )
        ax.set_title(title, fontsize=10.5, fontweight="bold")
        ax.axis("off")

    plt.suptitle("Red Dashed = Frame Border | Green Dotted = Exact Traced Contour | Cyan = Tile Edge | Yellow = Etched Grooves",
                 fontsize=9.3, color="#333", y=0.98)
    plt.tight_layout(rect=[0, 0, 1, 0.95])
    plt.savefig(out_dir / "overlay_proof.png", dpi=160)
    plt.close()

    # -----------------------------------------------------------------------
    # 2. CLEAN 2D STAINED-GLASS MOSAIC PREVIEW (Rev 4)
    # -----------------------------------------------------------------------
    fig = plt.figure(figsize=(14.0, 10.2), dpi=180, facecolor="#F5F3EE")
    gs = GridSpec(2, 2, width_ratios=[1.52, 1.0], height_ratios=[1.42, 1.0], wspace=0.14, hspace=0.18)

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
        "black": "#4D525D",
        "white": "#C4C0B5",
        "pink": "#A84E5D",
    }

    for p in pieces:
        if p.pocket_poly is None or p.pocket_poly.is_empty:
            continue
        _fill_poly_with_holes(ax_main, p.pocket_poly, facecolor="#111216", edgecolor="#111216", linewidth=0.3, zorder=4)
        if p.tile_poly is None or p.tile_poly.is_empty:
            continue
        col = PALETTE[p.color_key].get("tile_hex", PALETTE[p.color_key]["hex"])
        edge_col = "#474B54" if p.color_key == "black" else "#00000038"
        _fill_poly_with_holes(ax_main, p.tile_poly, facecolor=col, edgecolor=edge_col, linewidth=0.65, zorder=6)

        if p.piece_id == "NOSE":
            for nx, ny, ang in [(326, 394, 28), (365, 394, -28)]:
                n_poly = ellipse_from_px(nx, ny, 7.2, 4.6, angle_deg=ang, n=24)
                _fill_poly_with_holes(ax_main, n_poly, facecolor="#0B0B0D", edgecolor="#474C56", lw=0.7, zorder=7)
            nh = ellipse_from_px(345, 376, 14.0, 4.8, angle_deg=0, n=24)
            _fill_poly_with_holes(ax_main, nh, facecolor="#FFFFFF", edgecolor="none", alpha=0.14, zorder=7)

        if p.texture == "poodle_ear_curls":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            for cy in np.arange(miny + 3.5, maxy - 2.5, 5.8):
                xs_c = np.linspace(minx + 1.0, maxx - 1.0, 60)
                ys_c = cy + 1.9 * np.sin(xs_c * 0.36 + cy * 0.28)
                cline = LineString(list(zip(xs_c, ys_c))).intersection(p.tile_poly.buffer(-1.0))
                if not cline.is_empty:
                    geoms = [cline] if cline.geom_type == "LineString" else list(cline.geoms)
                    for seg in geoms:
                        if seg.geom_type == "LineString" and seg.length > 2.0:
                            sxs, sys_ = zip(*seg.coords)
                            ax_main.plot(sxs, sys_, color="#6E7482", lw=0.75, alpha=0.45, zorder=6.5)

        if p.texture == "directional_face_fur":
            minx, miny, maxx, maxy = p.tile_poly.bounds
            for cy in np.arange(miny + 3.5, maxy - 2.5, 6.0):
                xs_c = np.linspace(minx + 1.0, maxx - 1.0, 60)
                ys_c = cy + 1.2 * np.sin(xs_c * 0.25 + cy * 0.15)
                cline = LineString(list(zip(xs_c, ys_c))).intersection(p.tile_poly.buffer(-1.2))
                if not cline.is_empty:
                    geoms = [cline] if cline.geom_type == "LineString" else list(cline.geoms)
                    for seg in geoms:
                        if seg.geom_type == "LineString" and seg.length > 2.0:
                            sxs, sys_ = zip(*seg.coords)
                            ax_main.plot(sxs, sys_, color="#636976", lw=0.65, alpha=0.38, zorder=6.5)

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
            ax_main.plot(gxs, gys, color=gcol, linewidth=1.8, solid_capstyle="round", zorder=8)

        if p.piece_id not in ("EYE_L_CATCH", "EYE_R_CATCH", "EYE_L_IRIS", "EYE_R_IRIS"):
            rp = p.tile_poly.representative_point()
            lx, ly = rp.x, rp.y
            if p.piece_id == "BG_MAIN":
                lx, ly = 26.0, 182.0
            elif p.piece_id == "HEAD_FACE":
                lx, ly = px_to_mm([(344, 266)])[0]
            elif p.piece_id == "MUZZLE":
                lx, ly = px_to_mm([(344, 326)])[0]
            elif p.piece_id == "CHEST":
                lx, ly = px_to_mm([(300, 668)])[0]
            elif p.piece_id == "COLLAR":
                lx, ly = px_to_mm([(276, 580)])[0]
            elif p.piece_id == "CHIN":
                lx, ly = px_to_mm([(343, 581)])[0]
            txt_col = "#FFFFFF" if p.color_key in ("black", "warm_brown", "teal", "gray_blue") else "#222222"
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
    ax_main.set_title("Truman Stained-Glass Bas-Relief Mosaic — Rev 4 Lifelike (16 Tiles, 7 Colors)",
                      fontsize=10.8, fontweight="bold", pad=10, color="#1D1E22")

    # Right Top: Filament Color Legend & Piece Map (7 Colors)
    ax_leg = fig.add_subplot(gs[0, 1])
    ax_leg.set_facecolor("#FFFFFF")
    ax_leg.set_xlim(0, 10)
    ax_leg.set_ylim(0, 10)
    ax_leg.axis("off")
    card1 = mpatches.FancyBboxPatch((0.1, 0.1), 9.8, 9.8, boxstyle="round,pad=0.05,rounding_size=0.35",
                                    facecolor="#FFFFFF", edgecolor="#D8D4C9", lw=1.0)
    ax_leg.add_patch(card1)
    ax_leg.text(0.50, 9.20, "Filament Colors & Piece Map (7 Colors, 16 Tiles)",
                fontsize=9.1, fontweight="bold", color="#1D1E22")

    color_groups = [
        ("black", "Frame, fences, mouth, pupils; #5-6 ears, #7 head, #14 nose"),
        ("gray_blue", "#1 Solid gray-blue background (texture option TBD)"),
        ("white", "#2 Chest/body, #8 blaze, #13 muzzle, #16 chin, catchlights"),
        ("pink", "#15 Photo-faithful happy tongue (sculpted center crease)"),
        ("warm_brown", "#9, #11 Lifelike dark-brown domed irises"),
        ("teal", "#3 Snug curved collar strap (no receiver box)"),
        ("silver_gray", "#4 Hanging metal ID tag"),
    ]
    y_cur = 8.20
    for ckey, desc in color_groups:
        sw = mpatches.FancyBboxPatch((0.55, y_cur - 0.36), 0.72, 0.58,
                                     boxstyle="round,pad=0.02,rounding_size=0.10",
                                     facecolor=PALETTE[ckey]["hex"], edgecolor="#555", lw=0.7)
        ax_leg.add_patch(sw)
        ax_leg.text(1.50, y_cur + 0.04, PALETTE[ckey]["name"], fontsize=8.4, fontweight="bold", color="#1D1E22")
        ax_leg.text(1.50, y_cur - 0.34, desc, fontsize=7.1, color="#4E4E52")
        y_cur -= 1.15

    # Right Bottom: Reference Crop + Print Specs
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
    ax_ins.imshow(arr[150:715, 90:577])
    ax_ins.axis("off")
    ax_ins.set_title("Reference Crop", fontsize=7.5, color="#555", pad=3)

    notes = [
        "• XY Fit Clearance: 0.20 mm all sides",
        "• Black Leading Walls: ~1.16 mm wide",
        "• Rev 4 Anatomical Fixes:",
        "  - Full wide head/cheeks matching",
        "    actual ear-to-head shadow fold",
        "  - White body/shoulder extends off",
        "    right-hand edge just like photo!",
        "• Backing Frame: 3.0 mm floor + 2.4 mm",
        "  fences + 0.4×8 mm adhesion tags",
        "• 3D Relief Hierarchy (low → high):",
        "  Bg → Body → Collar/Ears → Head → Nose",
    ]
    yn = 7.95
    for line in notes:
        ax_bot.text(4.35, yn, line, fontsize=7.2, color="#2D2E32", va="top")
        yn -= 0.69

    plt.savefig(out_dir / "mosaic_2d_preview.png", dpi=180, bbox_inches="tight", facecolor="#F5F3EE")
    plt.close()


if __name__ == "__main__":
    root = Path(__file__).resolve().parent.parent
    render_previews(root / "reference" / "source.jpg", root / "preview")
