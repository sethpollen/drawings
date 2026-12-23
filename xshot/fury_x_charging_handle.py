"""
X-Shot Pro Fury X — Drop-Down Perpendicular Octagonal Charging Handle (Rev 3)
=============================================================================
Parametric Build123d model for FDM 3D printing (PLA, 0.4 mm nozzle).
Mounts to a standard MIL-STD-1913 Picatinny rail on the rear of the priming slide
using two #8-32 SAE machine screws (1-1/4" or 1-1/2") and two #8-32 hex nuts.

Rev 3 Geometry (User-Specified):
  - Blaster slide clearance envelope: 45.0 mm slide width (+ 4.0 mm left side gap)
  - 90° vertical wrap-around drop bracket (1-piece monolithic body + handle)
  - Vertical drop: 30.0 mm below Picatinny rail top (handle centerline Z = -30.0 mm)
  - Perpendicular (0° sweep) 18.0 mm regular octagonal prism handle, no finger contours
  - Clamping hardware: 2x #8-32 machine screws + 2x #8-32 hex nuts (fits both 1-1/4" and 1-1/2")

Coordinate Convention (Blaster Frame):
  +X : Right side of blaster (removable clamping jaw & #8-32 screw heads)
  -X : Left side of blaster (wrap-down arm & perpendicular octagonal handle)
  +Y : Forward toward muzzle (front pulling face of handle)
  -Y : Rearward toward shooter (priming pull direction)
  +Z : Upward (Z = 0.0 is the Picatinny rail top flat)

Print Orientation (exported *_print.stl / *_print.step files):
  - fury_x_handle_body_print.stl: Flipped 180° around X so the flat top bridge (56 x 44 mm)
    sits flush on Z = 0. Continuous XY filament loops carry the entire priming pull load.
    Requires support ONLY under the elevated horizontal octagonal bar (zero supports in rail
    dovetail, hex nut pockets, or bolt holes!).
  - fury_x_clamp_jaw_print.stl: Flat on Z = 0 top face, 100% support-free.
  - fury_x_rail_gauge_plate_print.stl: Quick 24 mm fit-test gauge, 100% support-free.
"""

import math
from pathlib import Path
from build123d import (
    Box,
    BuildPart,
    BuildSketch,
    Circle,
    Color,
    Compound,
    Cylinder,
    Location,
    Locations,
    Mode,
    Plane,
    Polygon,
    Rectangle,
    RegularPolygon,
    Rot,
    chamfer,
    export_step,
    export_stl,
    extrude,
    fillet,
    loft,
)

# =============================================================================
# 1. PARAMETRIC DIMENSIONS (Edit here to tune fit for your exact Fury X)
# =============================================================================

# --- MIL-STD-1913 Picatinny Rail Reference ---
RAIL_WIDTH_PEAK = 21.21       # Width across widest 45° dovetail peaks (mm)
RAIL_WIDTH_TOP = 15.67        # Width of top flat (mm)
RAIL_BEVEL_H = 2.77           # Vertical height of upper and lower 45° dovetail bevels (mm)
RAIL_NECK_H = 3.68            # Vertical neck height below lower bevel to slide deck (mm)
RAIL_BASE_Z = -(2.0 * RAIL_BEVEL_H + RAIL_NECK_H)  # -9.22 mm
RAIL_SLOT_PITCH = 10.00       # Center-to-center cross-slot pitch (mm)
RAIL_SLOT_WIDTH = 5.23        # Transverse recoil slot width (mm)
RAIL_SLOT_DEPTH = 3.00        # Slot depth below Z = 0 top flat (mm)

# --- Fury X Slide Clearance Envelope & 90° Wrap-Around Drop Bracket ---
# Tuned from physical test-gauge print on Fury X: moved L-leg 4.0 mm inward (-26.5 -> -22.5 mm)
SLIDE_WIDTH_X = 41.00         # Reference schematic slide width (actual left face ~ -20.5 mm)
SIDE_CLEARANCE_X = 2.00       # Close-hugging side clearance gap to drop leg inner face (-22.5 mm)
DROP_INNER_X = -(SLIDE_WIDTH_X / 2.0 + SIDE_CLEARANCE_X)  # -22.50 mm (4.0 mm inward from Rev 3)
DROP_LEG_THICK_X = 12.00      # Sturdy 90° drop leg thickness in X (mm)
DROP_OUTER_X = DROP_INNER_X - DROP_LEG_THICK_X            # -34.50 mm
DROP_LEG_LOWER_Y = 44.00      # Lower drop leg width in Y (tapers smoothly from 64.0 mm rail mount)
HANDLE_DROP_Z = -30.00        # Handle centerline Z: 30.0 mm below Picatinny rail top (Z = 0)

# --- FDM Fit & Clamping Clearances (PLA, 0.4 mm nozzle) ---
RAIL_FIT_CLR_X = 0.20         # Horizontal fit clearance on left fixed dovetail (mm)
JAW_FIT_CLR_X = 0.15          # Nominal horizontal clearance on right movable dovetail (mm)
JAW_CLAMP_GAP_X = 0.60        # Tightened another 0.10 mm (0.70 -> 0.60 mm) to eliminate remaining clamp gap
JAW_TOP_CLR_Z = 0.20          # Vertical clearance between jaw top and body pocket ceiling (mm)

# --- #8-32 SAE Machine Screw & Hex Nut Hardware ---
# ASME B18.6.3 / B18.2.2: #8 major dia = 4.166 mm (0.164"), pan head max = 8.18 mm (0.322")
# #8-32 hex nut WAF = 8.731 mm (11/32"), corner dia = 10.08 mm, thick = 3.175 mm (1/8")
BOLT_POSITIONS_Y = (-25.0, 25.0)  # 50.0 mm spacing (engages outermost Picatinny grooves 1 & 6)
BOLT_Z = -0.60                # Clears 3.00 mm slot floor (screw bottom at -2.68 mm)
BOLT_HOLE_DIA = 4.55          # FDM clearance hole for #8 screw (mm)
NUT_WAF = 9.00                # Snug hex nut trap width across flats (mm)
NUT_SLOT_THICK = 3.70         # Axial slot width for 3.175 mm thick #8-32 hex nut (mm)
NUT_SEAT_X = -14.50           # Load-bearing seating face (3.70 mm wall outside left rail peak)
SCREW_TIP_BORE_DIA = 4.80     # Through-clearance bore behind nut (exits left outer face)
SCREW_TIP_BORE_END_X = DROP_OUTER_X - 2.0  # Passes all the way through (-34.5 mm) for any screw length!

# --- Top Mount Block & Integral Recoil Lugs (Full 6-Groove / 7-Tooth Engagement) ---
MOUNT_LENGTH_Y = 64.0         # Covers all 6 grooves (-25..-5,+5..+25) and all 7 teeth (-30..+30)
MOUNT_TOP_Z = 12.10           # Flat top face (bed face when printed upside down)
MOUNT_BOTTOM_Z = -5.90        # Underside of top bridge & left rail hook (recesses #8 hex nut)
MOUNT_RIGHT_OUTER_X = 16.00   # +2.0 mm thicker jaw (5.25 mm solid wall outside rail peak; 7.4 mm total)
BODY_RIGHT_STEP_X = 9.00      # Shifted +0.10 mm rightward (8.90 -> 9.00 mm) for zero-cant flush clamp stop
JAW_POCKET_CEIL_Z = 5.80      # Ceiling of right jaw pocket (clears up to 11.1 mm #8 flat washer)
JAW_TOP_Z = JAW_POCKET_CEIL_Z - JAW_TOP_CLR_Z  # +5.60 mm
JAW_BOTTOM_Z = -7.00          # Flat landing down to -6.20 mm for up to 11.1 mm (7/16") flat washers
JAW_INNER_LIP_Z = -5.90       # Matches body bottom for sturdy jaw hook tip wall

LUG_POSITIONS_Y = (-15.0, -5.0, 5.0, 15.0)  # 4x integral solid recoil lugs in inner grooves 2..5
LUG_WIDTH_Y = 4.90            # +0.30 mm wider than Rev 3 (4.60 -> 4.90 mm) for snug recoil-slot fit
LUG_DEPTH_Z = 2.30            # Clears 3.00 mm slot floor by 0.70 mm
LUG_LEFT_X = -13.00           # Extends deep into solid left body wall (continuous XY-fused ribs!)
LUG_RIGHT_X = 8.00            # Stops 1.0 mm clear of BODY_RIGHT_STEP_X (9.0) & movable clamping jaw

# --- Perpendicular Octagonal Prism Charging Handle (-X Left Side, 0° Sweep) ---
HANDLE_AF = 26.00             # Octagon width across flats (26.0 mm flats / 28.14 mm across corners)
HANDLE_TOP_Z = HANDLE_DROP_Z + HANDLE_AF / 2.0  # -17.00 mm
HANDLE_BOT_Z = HANDLE_DROP_Z - HANDLE_AF / 2.0  # -43.00 mm
HANDLE_STICKOUT_X = 65.00     # Clear perpendicular stick-out past drop leg outer face (-34.5 -> -99.5)
HANDLE_ROOT_FLARE_Y = 30.00   # Compact root stress-relief flare (2.0 mm/side -> keeps hand tight to gun)
HANDLE_ROOT_FLARE_LEN = 3.50  # Short 3.5 mm axial flare (61.5 mm straight 26 mm octagonal grip)
HANDLE_END_CHAMFER = 2.00     # 45° perimeter chamfer on outer octagonal tip

# --- Vertical PLA Reinforcing Pins ("Rebar" against Z-layer delamination in drop leg) ---
# Printed lying flat on the bed so continuous longitudinal PLA extrusions stitch the lower
# handle root directly into the solid top Picatinny bridge.
PIN_X = (DROP_INNER_X + DROP_OUTER_X) / 2.0  # -28.50 mm (dead center of 12.0 mm drop leg)
PIN_POSITIONS_Y = (-13.00, 0.00, 13.00)      # 3x wide-spaced pins between #8-32 bolts (>=5.8 mm walls)
PIN_SIZE = 6.00                              # 6.0 x 6.0 mm thick chamfered square pin
PIN_CHAMFER = 1.20                           # 45° corner chamfers (also act as glue/air relief channels)
PIN_SOCKET_CLR = 0.20                        # Per-side slip/glue clearance (socket = 6.40 x 6.40 mm)
PIN_SOCKET_TOP_Z = 8.10                      # Anchors 14 mm into top bridge (leaves 4.0 mm unbroken roof)
PIN_LENGTH = (PIN_SOCKET_TOP_Z - HANDLE_BOT_Z) - 0.60  # 46.50 mm pin in 47.10 mm deep blind socket

OUT_DIR = Path("/home/pollen/drawings/xshot")
STL_DIR = OUT_DIR / "stl"            # Final production-run print STLs only
STL_TEST_DIR = OUT_DIR / "stl_test"  # Test-fit gauge STLs
STEP_DIR = OUT_DIR / "step"          # All B-Rep STEP files


# =============================================================================
# 2. HELPER BUILDERS
# =============================================================================

def _make_truncated_teardrop_profile(radius: float, apex_extra: float = 0.50):
    """2D teardrop sketch on YZ plane pointing toward -Z (+Z UP when printed upside down)."""
    r = radius
    s = r / math.sqrt(2.0)
    z_peak = -(r + min(apex_extra, r * (math.sqrt(2.0) - 1.0)))
    y_peak = max(0.25, z_peak + r * math.sqrt(2.0))

    with BuildSketch(Plane.YZ) as sk:
        Circle(r)
        Polygon(
            (-s, -s),
            (-y_peak, z_peak),
            (y_peak, z_peak),
            (s, -s),
            (0.0, 0.0),
            align=None,
        )
    return sk.sketch


def _make_bolt_teardrop_cutter(
    radius: float, x_start: float, x_end: float, y_pos: float, z_pos: float, apex_extra: float = 0.50
):
    x_min, x_max = min(x_start, x_end), max(x_start, x_end)
    length = x_max - x_min
    sk = _make_truncated_teardrop_profile(radius, apex_extra=apex_extra)
    face = sk.moved(Location((x_min, y_pos, z_pos)))
    return extrude(face, amount=length)


def _make_captive_hex_nut_cutter(y_pos: float, z_pos: float, x_seat: float, slot_thick: float):
    """
    Downward-opening (-Z) captive #8-32 hex nut pocket.
    Points straight UP when printed upside down (zero supports / zero overhangs).
    """
    half_waf = NUT_WAF / 2.0
    z_corner = half_waf * math.tan(math.radians(30.0))
    z_apex = half_waf / math.cos(math.radians(30.0))
    z_exit = MOUNT_BOTTOM_Z - 2.0

    with BuildSketch(Plane.YZ) as sk:
        Polygon(
            (-half_waf, z_exit - z_pos),
            (-half_waf, z_corner),
            (0.0, z_apex),
            (half_waf, z_corner),
            (half_waf, z_exit - z_pos),
            align=None,
        )
    face = sk.sketch.moved(Location((x_seat - slot_thick, y_pos, z_pos)))
    return extrude(face, amount=slot_thick)


def _make_rail_and_jaw_pocket_cutter(length_y: float):
    """XZ profile cutter for left Picatinny dovetail hook, rail bearing flat, and right jaw pocket."""
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0

    x_top_l = -(half_top + RAIL_FIT_CLR_X)
    x_peak_l = -(half_peak + RAIL_FIT_CLR_X)
    z_peak = -RAIL_BEVEL_H
    z_bot = MOUNT_BOTTOM_Z
    z_lower_end = z_bot + 0.75
    dz_lower = (z_peak - 0.15) - z_lower_end
    x_neck_l = x_peak_l + dz_lower * math.tan(math.radians(44.0))
    x_relief = x_peak_l - 0.15

    pts = [
        (x_neck_l, z_bot - 2.0),
        (x_neck_l, z_lower_end),
        (x_peak_l, z_peak - 0.15),
        (x_relief, z_peak - 0.15),
        (x_relief, z_peak + 0.15),
        (x_peak_l, z_peak + 0.15),
        (x_top_l, 0.0),
        (BODY_RIGHT_STEP_X, 0.0),
        (BODY_RIGHT_STEP_X, JAW_POCKET_CEIL_Z),
        (MOUNT_RIGHT_OUTER_X + 5.0, JAW_POCKET_CEIL_Z),
        (MOUNT_RIGHT_OUTER_X + 5.0, z_bot - 2.0),
    ]

    with BuildSketch(Plane.XZ) as sk:
        Polygon(*pts, align=None)
    half_ext = length_y / 2.0 + 3.0
    face = sk.sketch.moved(Location((0.0, half_ext, 0.0)))
    return extrude(face, amount=2.0 * half_ext)


def _make_octagon_yz_face(x_pos: float, width_y: float, height_z: float, center_z: float):
    """
    Flat-top / flat-bottom octagon Face on YZ plane at x_pos.
    Uses 44.5° upper bevel (strictly self-supporting when printed upside down)
    and exact 45° lower bevel.
    """
    hy = width_y / 2.0
    hz = height_z / 2.0
    c_z = hz * (2.0 - math.sqrt(2.0))
    c_y_top = c_z * math.tan(math.radians(44.5))
    c_y_bot = c_z

    pts = [
        (-hy + c_y_top, hz),
        (hy - c_y_top, hz),
        (hy, hz - c_z),
        (hy, -hz + c_z),
        (hy - c_y_bot, -hz),
        (-hy + c_y_bot, -hz),
        (-hy, -hz + c_z),
        (-hy, hz - c_z),
    ]
    with BuildSketch(Plane.YZ) as sk:
        Polygon(*pts, align=None)
    return sk.sketch.moved(Location((x_pos, 0.0, center_z)))


# =============================================================================
# 3. BUILD 1-PIECE 90° DROP-DOWN OCTAGONAL CHARGING HANDLE BODY
# =============================================================================

def build_main_handle_body():
    """
    Build the 1-piece wrap-around 90° drop bracket + perpendicular 18 mm octagonal handle.
    Clears a 45.0 mm wide Fury X slide with a 4.0 mm left side air gap and drops the handle
    centerline 30.0 mm below the Picatinny rail top.
    """
    # --- 3.1 Top Clamp Bridge + 90° Vertical Wrap-Around Drop Leg (XZ Profile) ---
    # 2.5 mm inner shoulder chamfer from (-20.0, -5.9) to (-22.5, -8.4):
    # leaves 1.8 mm flat ceiling outside the #8-32 nut pocket (-18.2 mm) while reinforcing the 90° bend.
    shoulder_chamfer_x = DROP_INNER_X + 2.50   # -20.00 mm
    shoulder_chamfer_z = MOUNT_BOTTOM_Z - 2.50 # -8.40 mm

    arm_pts = [
        (MOUNT_RIGHT_OUTER_X, MOUNT_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, MOUNT_BOTTOM_Z),
        (shoulder_chamfer_x, MOUNT_BOTTOM_Z),
        (DROP_INNER_X, shoulder_chamfer_z),
        (DROP_INNER_X, HANDLE_BOT_Z + 2.0),
        (DROP_INNER_X - 2.0, HANDLE_BOT_Z),
        (DROP_OUTER_X, HANDLE_BOT_Z),
        (DROP_OUTER_X, MOUNT_TOP_Z - 3.5),
        (DROP_OUTER_X + 3.5, MOUNT_TOP_Z),
    ]
    with BuildSketch(Plane.XZ) as sk_arm:
        Polygon(*arm_pts, align=None)
    arm_solid = extrude(
        sk_arm.sketch.moved(Location((0.0, MOUNT_LENGTH_Y / 2.0, 0.0))),
        amount=MOUNT_LENGTH_Y,
    )

    # Smoothly taper the lower vertical drop leg width in Y from 44.0 mm (at Z = -6.0)
    # to DROP_LEG_LOWER_Y (36.0 mm, at Z = -20.0 down to -39.0).
    # In upside-down print orientation, this taper narrows going upward -> zero overhang!
    half_top_y = MOUNT_LENGTH_Y / 2.0          # 22.0 mm
    half_low_y = DROP_LEG_LOWER_Y / 2.0        # 18.0 mm
    for sign_y in (-1.0, 1.0):
        with BuildSketch(Plane.YZ) as sk_taper:
            y_out = sign_y * (half_top_y + 2.0)
            y_hi = sign_y * half_top_y
            y_lo = sign_y * half_low_y
            Polygon(
                (y_out, MOUNT_BOTTOM_Z),
                (y_hi, MOUNT_BOTTOM_Z),
                (y_lo, HANDLE_TOP_Z + 1.0),
                (y_lo, HANDLE_BOT_Z - 2.0),
                (y_out, HANDLE_BOT_Z - 2.0),
                align=None,
            )
        taper_cut = extrude(
            sk_taper.sketch.moved(Location((DROP_OUTER_X - 2.0, 0.0, 0.0))),
            amount=DROP_LEG_THICK_X + 6.0,
        )
        arm_solid = arm_solid - taper_cut

    # Clean vertical edge chamfers on mount outer corners (X = +17.6 and X = -38.5)
    # Wait: chamfer the 4 vertical corners on the right side (+17.6) for a finished look
    right_vert_e = arm_solid.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(abs(e.center().Y) - half_top_y) < 0.05
    )
    if right_vert_e:
        arm_solid = chamfer(right_vert_e, length=1.5)

    # --- 3.2 Perpendicular 18 mm Regular Octagonal Handle (at Z = -30.0 mm) ---
    x_root_anchor = DROP_OUTER_X + 2.5                 # -36.00 mm (overlap inside drop leg)
    x_flare_start = DROP_OUTER_X                       # -38.50 mm
    x_flare_end = DROP_OUTER_X - HANDLE_ROOT_FLARE_LEN # -46.50 mm
    x_tip = DROP_OUTER_X - HANDLE_STICKOUT_X           # -93.50 mm (55.0 mm clear bar)

    f_anchor = _make_octagon_yz_face(x_root_anchor, HANDLE_ROOT_FLARE_Y, HANDLE_AF, HANDLE_DROP_Z)
    f_flare0 = _make_octagon_yz_face(x_flare_start, HANDLE_ROOT_FLARE_Y, HANDLE_AF, HANDLE_DROP_Z)
    f_flare1 = _make_octagon_yz_face(x_flare_end, HANDLE_AF, HANDLE_AF, HANDLE_DROP_Z)
    root_solid = loft([f_anchor, f_flare0], ruled=True) + loft([f_flare0, f_flare1], ruled=True)

    prism_len = abs(x_tip - x_flare_end)
    f_prism_start = _make_octagon_yz_face(x_tip, HANDLE_AF, HANDLE_AF, HANDLE_DROP_Z)
    handle_prism = extrude(f_prism_start, amount=prism_len)

    tip_edges = handle_prism.edges().filter_by(lambda e: abs(e.center().X - x_tip) < 0.05)
    handle_prism = chamfer(tip_edges, length=HANDLE_END_CHAMFER)

    base_solid = arm_solid + root_solid + handle_prism

    # --- 3.3 Cut Picatinny Rail Groove & Right Clamping Jaw Pocket ---
    rail_cutter = _make_rail_and_jaw_pocket_cutter(MOUNT_LENGTH_Y)
    body = base_solid - rail_cutter

    # --- 3.4 Add Integral Solid Recoil Lugs (merged laterally into left body wall!) ---
    lug_w_x = LUG_RIGHT_X - LUG_LEFT_X
    lug_cx = (LUG_LEFT_X + LUG_RIGHT_X) / 2.0
    for y_lug in LUG_POSITIONS_Y:
        with BuildPart() as bp_lug:
            lug_h = 1.0 + LUG_DEPTH_Z
            with Locations((lug_cx, y_lug, 1.0 - lug_h / 2.0)):
                Box(lug_w_x, LUG_WIDTH_Y, lug_h)
            bot_e = bp_lug.edges().filter_by(
                lambda e: abs(e.center().Z - (-LUG_DEPTH_Z)) < 0.05
            )
            chamfer(bot_e, length=0.6)
        body = body + bp_lug.part

    # --- 3.5 Cut #8-32 Cross-Bolt Bores, Captive Hex Nut Traps & Blind Tip Bores ---
    for y_bolt in BOLT_POSITIONS_Y:
        bolt_hole = _make_bolt_teardrop_cutter(
            radius=BOLT_HOLE_DIA / 2.0,
            x_start=NUT_SEAT_X - 0.2,
            x_end=BODY_RIGHT_STEP_X + 2.0,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.50,
        )
        nut_pocket = _make_captive_hex_nut_cutter(
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            x_seat=NUT_SEAT_X,
            slot_thick=NUT_SLOT_THICK,
        )
        # Through-clearance bore exiting left outer face (-38.50 mm) so any long #8-32 screw fits uncut
        tip_bore = _make_bolt_teardrop_cutter(
            radius=SCREW_TIP_BORE_DIA / 2.0,
            x_start=SCREW_TIP_BORE_END_X,
            x_end=NUT_SEAT_X - NUT_SLOT_THICK + 0.2,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.50,
        )
        body = body - bolt_hole - nut_pocket - tip_bore

    # --- 3.6 Cut 2x Vertical Reinforcing Pin Sockets (opening from bottom Z = -39.0 up to +8.1) ---
    # When printed upside down, these open straight UP (zero overhangs / zero supports).
    socket_size = PIN_SIZE + 2.0 * PIN_SOCKET_CLR  # 6.40 mm
    socket_depth = PIN_SOCKET_TOP_Z - HANDLE_BOT_Z # 47.10 mm
    for y_pin in PIN_POSITIONS_Y:
        with BuildSketch(Plane.XY) as sk_sock:
            with Locations((PIN_X, y_pin)):
                Rectangle(socket_size, socket_size)
            chamfer(sk_sock.vertices(), length=0.60)
        sock_cut = extrude(
            sk_sock.sketch.moved(Location((0.0, 0.0, HANDLE_BOT_Z - 1.0))),
            amount=socket_depth + 1.0,
        )
        # Subtle 0.8 mm entry lead-in bevel at Z = HANDLE_BOT_Z for easy glue-in insertion
        with BuildSketch(Plane.XY) as sk_lead:
            with Locations((PIN_X, y_pin)):
                Rectangle(socket_size + 1.4, socket_size + 1.4)
            chamfer(sk_lead.vertices(), length=0.90)
        lead_cut = loft(
            [
                sk_lead.sketch.moved(Location((0.0, 0.0, HANDLE_BOT_Z - 0.1))),
                sk_sock.sketch.moved(Location((0.0, 0.0, HANDLE_BOT_Z + 0.7))),
            ],
            ruled=True,
        )
        body = body - sock_cut - lead_cut

    # --- 3.7 Subtle 42° Longitudinal Sight Alignment Groove on Top Bridge ---
    with BuildSketch(Plane.XZ) as sk_sight:
        Polygon(
            (-2.0, MOUNT_TOP_Z + 0.5),
            (2.0, MOUNT_TOP_Z + 0.5),
            (0.0, MOUNT_TOP_Z - 2.2),
            align=None,
        )
    sight_cut = extrude(
        sk_sight.sketch.moved(Location((0.0, MOUNT_LENGTH_Y / 2.0 + 2.0, 0.0))),
        amount=MOUNT_LENGTH_Y + 4.0,
    )
    body = body - sight_cut

    body.label = "main_handle_body"
    body.color = Color(0.18, 0.20, 0.24)  # Tactical charcoal slate
    return body


# =============================================================================
# 4. BUILD REMOVABLE RIGHT CLAMPING JAW (Flat Outer Face — No Counterbore)
# =============================================================================

def build_right_clamp_jaw(length_y: float = MOUNT_LENGTH_Y, bolt_ys=BOLT_POSITIONS_Y):
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0

    x_inner_top = BODY_RIGHT_STEP_X + JAW_CLAMP_GAP_X
    x_peak_r = half_peak + JAW_FIT_CLR_X
    z_peak = -RAIL_BEVEL_H
    z_upper_meet = (half_top + JAW_FIT_CLR_X) - x_inner_top
    x_relief = x_peak_r + 0.15

    z_jaw_lower_end = JAW_INNER_LIP_Z + 0.75
    dz_jaw_lower = (z_peak - 0.15) - z_jaw_lower_end
    x_inner_lip = x_peak_r - dz_jaw_lower * math.tan(math.radians(44.0))

    pts = [
        (x_inner_top, JAW_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, JAW_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, JAW_BOTTOM_Z),
        (12.20, JAW_BOTTOM_Z),
        (11.10, JAW_INNER_LIP_Z),
        (x_inner_lip, JAW_INNER_LIP_Z),
        (x_inner_lip, z_jaw_lower_end),
        (x_peak_r, z_peak - 0.15),
        (x_relief, z_peak - 0.15),
        (x_relief, z_peak + 0.15),
        (x_peak_r, z_peak + 0.15),
        (x_inner_top, z_upper_meet),
    ]

    with BuildSketch(Plane.XZ) as sk_jaw:
        Polygon(*pts, align=None)

    jaw = extrude(sk_jaw.sketch.moved(Location((0.0, length_y / 2.0, 0.0))), amount=length_y)

    # Subtle 0.8 mm edge chamfers leaving a wide flat seating face for up to 11.1 mm #8 washers
    outer_vert = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(abs(e.center().Y) - length_y / 2.0) < 0.05
    )
    if outer_vert:
        jaw = chamfer(outer_vert, length=0.8)

    outer_bot = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(e.center().Z - JAW_BOTTOM_Z) < 0.05
    )
    if outer_bot:
        jaw = chamfer(outer_bot, length=0.8)

    # Straight circular through-holes (no counterbore, no teardrop needed since jaw prints flat on outer face!)
    for y_bolt in bolt_ys:
        hole_len = (MOUNT_RIGHT_OUTER_X + 2.0) - (x_inner_lip - 2.0)
        hole_cx = ((MOUNT_RIGHT_OUTER_X + 2.0) + (x_inner_lip - 2.0)) / 2.0
        hole = Cylinder(radius=BOLT_HOLE_DIA / 2.0, height=hole_len).moved(
            Location((hole_cx, y_bolt, BOLT_Z), (0, 90, 0))
        )
        jaw = jaw - hole

    jaw.label = "right_clamp_jaw"
    jaw.color = Color(0.92, 0.36, 0.10)  # X-Shot Pro accent orange
    return jaw


# =============================================================================
# 4B. BUILD VERTICAL PLA REINFORCING PINS (Printed Flat for Max Longitudinal Strength)
# =============================================================================

def build_reinforcing_pins():
    """
    Build 2x thick 6.0 x 6.0 mm chamfered PLA reinforcing pins (46.5 mm long).
    - Returned in assembled vertical position inside the drop leg for assembly verification.
    - Exported lying flat on Z = 0 (fury_x_reinforcing_pins_print.stl) so continuous XY
      filament extrusions run along the full 46.5 mm pin length!
    """
    pins_assembled = []
    pins_flat = []

    for idx, y_pin in enumerate(PIN_POSITIONS_Y, start=1):
        with BuildSketch(Plane.XY) as sk_pin:
            Rectangle(PIN_SIZE, PIN_SIZE)
            chamfer(sk_pin.vertices(), length=PIN_CHAMFER)
        pin_raw = extrude(sk_pin.sketch, amount=PIN_LENGTH)
        # 0.8 mm end chamfers on top & bottom for effortless glue-in insertion
        end_e = pin_raw.edges().filter_by(
            lambda e: abs(e.center().Z) < 0.05 or abs(e.center().Z - PIN_LENGTH) < 0.05
        )
        if end_e:
            pin_raw = chamfer(end_e, length=0.80)

        # Assembled position inside drop leg (flush with bottom Z = -39.0, 0.6 mm glue clearance at top)
        pin_asm = pin_raw.moved(Location((PIN_X, y_pin, HANDLE_BOT_Z + 0.10)))
        pin_asm.label = f"reinforcing_pin_{idx}"
        pin_asm.color = Color(0.20, 0.56, 0.85)  # Accent blue to distinguish reinforcing pins
        pins_assembled.append(pin_asm)

        # Print orientation: rotate 90° around Y so pin lies flat along +X on Z = 0
        pin_p = pin_raw.moved(Rot(0, 90, 0))
        bb = pin_p.bounding_box()
        y_offset = (idx - 1) * (PIN_SIZE + 6.0)
        pin_p = pin_p.moved(Location((-bb.min.X, y_offset, -bb.min.Z)))
        pin_p.label = f"reinforcing_pin_{idx}_print"
        pins_flat.append(pin_p)

    return pins_assembled, pins_flat


# =============================================================================
# 5. REFERENCE VISUALIZATION HARDWARE (45 mm Slide + Picatinny Rail + #8-32)
# =============================================================================

def build_reference_rail_and_slide(length_y: float = 65.0):
    """Reference MIL-STD-1913 Picatinny rail (6 grooves / 7 teeth) + schematic Fury X slide."""
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0
    z_peak = -RAIL_BEVEL_H
    z_neck_top = -2.0 * RAIL_BEVEL_H

    pts = [
        (-half_top, 0.0),
        (half_top, 0.0),
        (half_peak, z_peak),
        (half_top, z_neck_top),
        (half_top, RAIL_BASE_Z),
        (-half_top, RAIL_BASE_Z),
        (-half_top, z_neck_top),
        (-half_peak, z_peak),
    ]
    with BuildSketch(Plane.XZ) as sk:
        Polygon(*pts, align=None)
    rail = extrude(sk.sketch.moved(Location((0.0, length_y / 2.0, 0.0))), amount=length_y)

    # Cut all 6 standard recoil grooves (-25, -15, -5, +5, +15, +25) leaving 7 full teeth (-30..+30)
    for y_slot in (-25.0, -15.0, -5.0, 5.0, 15.0, 25.0):
        if abs(y_slot) < length_y / 2.0:
            slot_box = Box(RAIL_WIDTH_PEAK + 4.0, RAIL_SLOT_WIDTH, RAIL_SLOT_DEPTH + 1.0).moved(
                Location((0.0, y_slot, -(RAIL_SLOT_DEPTH - 1.0) / 2.0))
            )
            rail = rail - slot_box

    # Schematic upper slide body below rail base (slightly longer than rail for visual context)
    slide_len = length_y + 16.0
    sw = SLIDE_WIDTH_X / 2.0
    with BuildSketch(Plane.XZ) as sk_s:
        Polygon(
            (-sw + 4.0, RAIL_BASE_Z),
            (sw - 4.0, RAIL_BASE_Z),
            (sw, RAIL_BASE_Z - 4.0),
            (sw, RAIL_BASE_Z - 42.0),
            (-sw, RAIL_BASE_Z - 42.0),
            (-sw, RAIL_BASE_Z - 4.0),
            align=None,
        )
    slide = extrude(sk_s.sketch.moved(Location((0.0, slide_len / 2.0, 0.0))), amount=slide_len)

    blaster_ref = rail + slide
    blaster_ref.label = "ref_fury_x_45mm_slide_and_rail"
    blaster_ref.color = Color(0.55, 0.59, 0.65)
    return blaster_ref


def build_reference_no8_hardware():
    """Reference 2x #8-32 x 1-1/2" pan-head screws + SAE flat washers + #8-32 hex nuts."""
    parts = []
    seat_x = MOUNT_RIGHT_OUTER_X  # +14.00 mm flat outer jaw face
    washer_od = 9.53              # Standard #8 SAE flat washer (3/8" OD)
    washer_thick = 1.00
    screw_len = 38.10             # 1-1/2" screw (shows room for washers + full nut engagement)
    screw_dia = 4.166
    head_dia = 8.10
    head_h = 2.90
    nut_waf_nom = 8.731
    nut_thick_nom = 3.175

    for idx, y_bolt in enumerate(BOLT_POSITIONS_Y, start=1):
        # Reference #8 SAE flat washer seated on flat outer jaw face
        with BuildSketch(Plane.YZ) as sk_w:
            Circle(radius=washer_od / 2.0)
            Circle(radius=screw_dia / 2.0, mode=Mode.SUBTRACT)
        washer = extrude(
            sk_w.sketch.moved(Location((seat_x, y_bolt, BOLT_Z))),
            amount=washer_thick,
        )
        washer.label = f"ref_no8_washer_{idx}"
        washer.color = Color(0.70, 0.74, 0.79)
        parts.append(washer)

        # #8-32 pan-head screw seated against outer face of washer
        head_seat_x = seat_x + washer_thick
        with BuildPart() as bp_scr:
            with Locations(Location((head_seat_x - screw_len / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=screw_dia / 2.0, height=screw_len)
            with Locations(Location((head_seat_x + head_h / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=head_dia / 2.0, height=head_h)
        scr = bp_scr.part
        scr.label = f"ref_no8_screw_{idx}"
        scr.color = Color(0.78, 0.81, 0.86)
        parts.append(scr)

        with BuildSketch(Plane.YZ) as sk_nut:
            RegularPolygon(radius=(nut_waf_nom / 2.0) / math.cos(math.radians(30.0)), side_count=6, rotation=30)
            Circle(radius=screw_dia / 2.0, mode=Mode.SUBTRACT)
        nut = extrude(
            sk_nut.sketch.moved(Location((NUT_SEAT_X - nut_thick_nom, y_bolt, BOLT_Z))),
            amount=nut_thick_nom,
        )
        nut.label = f"ref_no8_nut_{idx}"
        nut.color = Color(0.68, 0.71, 0.76)
        parts.append(nut)

    return parts


# =============================================================================
# 6. QUICK 24 MM RAIL & CLEARANCE TEST GAUGE (100% support-free, ~15 min PLA)
# =============================================================================

def build_rail_test_gauge():
    """
    24 mm long compact fit-test slice (1x #8-32 bolt slot + 1x recoil lug + short 45 mm slide
    clearance drop stub so you can verify BOTH rail/screw fit AND the 4 mm slide clearance!).
    """
    gauge_len_y = 24.0
    gauge_bolt_y = -5.0
    gauge_lug_y = 5.0

    # Include the over-shoulder arm and a 20 mm drop stub (down to Z = -26 mm) so the user
    # can also physically verify the updated inward drop-leg clearance on their Fury X slide!
    shoulder_chamfer_x = DROP_INNER_X + 2.50
    shoulder_chamfer_z = MOUNT_BOTTOM_Z - 2.50
    stub_bot_z = -26.0

    g_pts = [
        (MOUNT_RIGHT_OUTER_X, MOUNT_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, MOUNT_BOTTOM_Z),
        (shoulder_chamfer_x, MOUNT_BOTTOM_Z),
        (DROP_INNER_X, shoulder_chamfer_z),
        (DROP_INNER_X, stub_bot_z),
        (DROP_INNER_X - 6.0, stub_bot_z),
        (DROP_INNER_X - 6.0, MOUNT_TOP_Z - 3.0),
        (DROP_INNER_X - 3.0, MOUNT_TOP_Z),
    ]
    with BuildSketch(Plane.XZ) as sk_g:
        Polygon(*g_pts, align=None)
    g_base = extrude(sk_g.sketch.moved(Location((0.0, gauge_len_y / 2.0, 0.0))), amount=gauge_len_y)

    g_body = g_base - _make_rail_and_jaw_pocket_cutter(gauge_len_y)

    lug_w_x = LUG_RIGHT_X - LUG_LEFT_X
    lug_cx = (LUG_LEFT_X + LUG_RIGHT_X) / 2.0
    with BuildPart() as bp_lug:
        lug_h = 1.0 + LUG_DEPTH_Z
        with Locations((lug_cx, gauge_lug_y, 1.0 - lug_h / 2.0)):
            Box(lug_w_x, LUG_WIDTH_Y, lug_h)
        bot_e = bp_lug.edges().filter_by(lambda e: abs(e.center().Z - (-LUG_DEPTH_Z)) < 0.05)
        chamfer(bot_e, length=0.6)
    g_body = g_body + bp_lug.part

    bolt_hole = _make_bolt_teardrop_cutter(
        radius=BOLT_HOLE_DIA / 2.0,
        x_start=NUT_SEAT_X - 0.2,
        x_end=BODY_RIGHT_STEP_X + 2.0,
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        apex_extra=0.50,
    )
    nut_pocket = _make_captive_hex_nut_cutter(
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        x_seat=NUT_SEAT_X,
        slot_thick=NUT_SLOT_THICK,
    )
    tip_bore = _make_bolt_teardrop_cutter(
        radius=SCREW_TIP_BORE_DIA / 2.0,
        x_start=DROP_INNER_X - 8.0,
        x_end=NUT_SEAT_X - NUT_SLOT_THICK + 0.2,
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        apex_extra=0.50,
    )
    g_body = g_body - bolt_hole - nut_pocket - tip_bore
    g_body.label = "test_gauge_body"
    g_body.color = Color(0.18, 0.20, 0.24)

    g_jaw = build_right_clamp_jaw(length_y=gauge_len_y, bolt_ys=(gauge_bolt_y,))
    g_jaw.label = "test_gauge_jaw"
    return g_body, g_jaw


def orient_for_print(part, flat_top_z: float):
    """Flip part 180° around X so its flat top face rests on Z = 0."""
    flipped = part.moved(Rot(180, 0, 0))
    bb = flipped.bounding_box()
    return flipped.moved(Location((0.0, 0.0, -bb.min.Z)))


def orient_jaw_flat_on_outer_face(jaw_part):
    """
    Rotate clamping jaw +90° around Y so its broad flat outer washer face (+X)
    sits flush on Z = 0 (Picatinny dovetail groove facing straight UP: 0% overhangs,
    vertical round screw holes, continuous XY strands along clamping bend!).
    """
    rotated = jaw_part.moved(Rot(0, 90, 0))
    bb = rotated.bounding_box()
    return rotated.moved(Location((-bb.min.X, 0.0, -bb.min.Z)))


# =============================================================================
# 7. GENERATE, ASSERT & EXPORT ALL DELIVERABLES
# =============================================================================

OUT_DIR.mkdir(parents=True, exist_ok=True)
STL_DIR.mkdir(parents=True, exist_ok=True)
STL_TEST_DIR.mkdir(parents=True, exist_ok=True)
STEP_DIR.mkdir(parents=True, exist_ok=True)

main_body = build_main_handle_body()
clamp_jaw = build_right_clamp_jaw()
pins_assembled, pins_flat = build_reinforcing_pins()
ref_blaster = build_reference_rail_and_slide()
ref_hw = build_reference_no8_hardware()

gauge_body, gauge_jaw = build_rail_test_gauge()

# --- Sanity assertions on real B-Rep geometry ---
bb_body = main_body.bounding_box()
bb_jaw = clamp_jaw.bounding_box()
assert abs(bb_body.min.X - (DROP_OUTER_X - HANDLE_STICKOUT_X)) < 0.05, f"Unexpected tip X: {bb_body.min.X:.2f}"
assert abs(bb_body.min.Z - HANDLE_BOT_Z) < 0.05, f"Unexpected bottom Z: {bb_body.min.Z:.2f}"
assert abs(bb_body.max.Z - MOUNT_TOP_Z) < 0.05, f"Unexpected top Z: {bb_body.max.Z:.2f}"
assert abs((bb_body.max.Y - bb_body.min.Y) - MOUNT_LENGTH_Y) < 0.05, "Mount length mismatch"
assert bb_jaw.max.Z < JAW_POCKET_CEIL_Z - 0.15, "Jaw vertical clearance violated"

# --- Export Final Production-Run Print Parts (STLs -> stl/, STEPs -> step/) ---
body_print = orient_for_print(main_body, MOUNT_TOP_Z)
body_print.label = "fury_x_handle_body_print"
jaw_print = orient_jaw_flat_on_outer_face(clamp_jaw)
jaw_print.label = "fury_x_clamp_jaw_print"

export_step(body_print, str(STEP_DIR / "fury_x_handle_body_print.step"))
export_stl(body_print, str(STL_DIR / "fury_x_handle_body_print.stl"), tolerance=0.02, angular_tolerance=0.08)

export_step(jaw_print, str(STEP_DIR / "fury_x_clamp_jaw_print.step"))
export_stl(jaw_print, str(STL_DIR / "fury_x_clamp_jaw_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# Export Print-Ready Reinforcing Pins (3x lying flat on Z = 0 for maximum longitudinal PLA strength!)
pins_plate = Compound(children=pins_flat, label="fury_x_reinforcing_pins_print")
export_step(pins_plate, str(STEP_DIR / "fury_x_reinforcing_pins_print.step"))
export_stl(pins_plate, str(STL_DIR / "fury_x_reinforcing_pins_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# --- Export Test-Fit Rail & Slide-Clearance Gauge (STLs -> stl_test/, STEPs -> step/) ---
g_body_print = orient_for_print(gauge_body, MOUNT_TOP_Z)
g_body_print.label = "fury_x_rail_gauge_body_print"
g_jaw_print = orient_jaw_flat_on_outer_face(gauge_jaw)
g_jaw_print.label = "fury_x_rail_gauge_jaw_print"

export_step(g_body_print, str(STEP_DIR / "fury_x_rail_gauge_body_print.step"))
export_stl(g_body_print, str(STL_TEST_DIR / "fury_x_rail_gauge_body_print.stl"), tolerance=0.02, angular_tolerance=0.08)

export_step(g_jaw_print, str(STEP_DIR / "fury_x_rail_gauge_jaw_print.step"))
export_stl(g_jaw_print, str(STL_TEST_DIR / "fury_x_rail_gauge_jaw_print.stl"), tolerance=0.02, angular_tolerance=0.08)

g_jaw_plate = g_jaw_print.moved(Location((24.0, 0.0, 0.0)))
gauge_plate = Compound(children=[g_body_print, g_jaw_plate], label="fury_x_rail_gauge_plate")
export_stl(gauge_plate, str(STL_TEST_DIR / "fury_x_rail_gauge_plate_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# --- Return Full Assembly (with reinforcing pins + reference slide/rail + #8-32 hardware) ---
assembly = Compound(
    children=[main_body, clamp_jaw, *pins_assembled, ref_blaster, *ref_hw],
    label="fury_x_charging_handle_assembly",
)
result = assembly
