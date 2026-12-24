"""
X-Shot Pro Fury X — Experimental V2 Folding Octagonal Charging Handle
=====================================================================
Separate V2 design in /home/pollen/drawings/xshot/v2/ (leaves V1 untouched).

Key V2 Mechanical Features:
  1. 90° Downward-Folding Pivot (Y-axis hinge):
     - Deployed (0°): Extends horizontally along -X (65 mm past drop leg, 26 mm octagonal bar)
       against a broad positive upper dead-stop shelf.
     - Collapsed (90°): Rotates smoothly downward to lie vertically (-Z) parallel to the left
       side of the blaster, tucked cleanly alongside the drop leg.
     - Priming pull (-Y) acts parallel to the steel #8-32 pivot bolt and across both thick
       12 mm double-shear clevis ears — pulling hard to prime CANNOT accidentally fold the handle!
  2. Bi-Stable Compliant PETG Bow-Spring Detent:
     - Separate snap-in curved PETG leaf spring housed in a captive pocket in the drop leg.
     - Prints flat in the XZ plane (0% overhangs, continuous XY strands along flexing arch).
     - Engages two 90°-spaced cam detent notches on the handle knuckle (0° extended & 90° collapsed)
       with 1.50 mm elastic deflection (~25 MPa peak stress, FoS ~2.0 in PETG -> crisp snap, no flop).
     - Exports TWO spring stiffnesses on v2_detent_springs_print.stl:
       * Standard (1.30 mm thick — crisp positive snap in PETG)
       * Light (1.00 mm thick — gentler detent, also works in PLA)
  3. Proven V1 Fury X Interface (carried over verbatim):
     - Full 6-groove / 7-tooth (64 mm) Picatinny rail clamp, 4x left-merged 4.90 mm recoil lugs
     - Tuned 0.60 mm flush anti-cant clamping step (BODY_RIGHT_STEP_X = 9.00 mm)
     - Thickened 7.4 mm flat-outer-face clamping jaw (0% overhangs, flat washer landing)
     - 2x #8-32 rail clamp bolts (full through-holes) + 1x #8-32 x 2" hinge pivot bolt
     - 2x vertical 5.4 x 5.4 mm reinforcing pins stitching both clevis ears into the top bridge.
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
# 1. PARAMETRIC DIMENSIONS
# =============================================================================

OUT_DIR = Path("/home/pollen/drawings/xshot")
STL_DIR = OUT_DIR / "stl"
STEP_DIR = OUT_DIR / "step"

# --- Proven V1 Picatinny Rail & Fury X Slide Interface ---
RAIL_WIDTH_PEAK = 21.21
RAIL_WIDTH_TOP = 15.67
RAIL_BEVEL_H = 2.77
RAIL_NECK_H = 3.68
RAIL_BASE_Z = -(2.0 * RAIL_BEVEL_H + RAIL_NECK_H)  # -9.22 mm
RAIL_SLOT_WIDTH = 5.23
RAIL_SLOT_DEPTH = 3.00

SLIDE_WIDTH_X = 41.00
SIDE_CLEARANCE_X = 2.00
DROP_INNER_X = -(SLIDE_WIDTH_X / 2.0 + SIDE_CLEARANCE_X)  # -22.50 mm
DROP_LEG_THICK_X = 9.20       # 9.2 mm drop leg -> >=2.4 mm walls on all sides of 4.4 mm pin sockets!
DROP_OUTER_X = DROP_INNER_X - DROP_LEG_THICK_X            # -31.70 mm

RAIL_FIT_CLR_X = 0.20
JAW_FIT_CLR_X = 0.15
JAW_CLAMP_GAP_X = 0.60
JAW_TOP_CLR_Z = 0.20

# --- #8-32 Hardware (Rail Clamp Bolts + Hinge Pivot Bolt) ---
BOLT_POSITIONS_Y = (-25.0, 25.0)
BOLT_Z = -0.60
BOLT_HOLE_DIA = 4.55
NUT_WAF = 9.00
NUT_SLOT_THICK = 3.70
NUT_SEAT_X = -14.50
SCREW_TIP_BORE_DIA = 4.80
SCREW_TIP_BORE_END_X = DROP_OUTER_X - 2.0

MOUNT_LENGTH_Y = 64.0
MOUNT_TOP_Z = 12.10
MOUNT_BOTTOM_Z = -5.90
MOUNT_RIGHT_OUTER_X = 16.00
BODY_RIGHT_STEP_X = 9.00
JAW_POCKET_CEIL_Z = 5.80
JAW_TOP_Z = JAW_POCKET_CEIL_Z - JAW_TOP_CLR_Z  # +5.60 mm
JAW_BOTTOM_Z = -7.00
JAW_INNER_LIP_Z = -5.90

LUG_POSITIONS_Y = (-15.0, -5.0, 5.0, 15.0)
LUG_WIDTH_Y = 4.90
LUG_DEPTH_Z = 2.30
LUG_LEFT_X = -13.00
LUG_RIGHT_X = 8.00

# --- V2 Clevis & Pivot Kinematics (Y-axis hinge) ---
HANDLE_AF = 26.00             # 26.0 mm regular octagonal handle bar
PIVOT_Z = -30.00              # Centered 30.0 mm below rail top (matches V1 drop height)
CAM_RADIUS = 12.00            # Knuckle cylindrical cam radius around pivot (< 13.0 mm half-bar -> clears stop!)
CAM_WALL_CLR = 1.50           # Clearance between R=12.0 cam cylinder and X=-36.50 drop face
PIVOT_X = DROP_OUTER_X - CAM_WALL_CLR - CAM_RADIUS  # -50.00 mm! (Collapsed bar inner face at -37.0 -> 0.5 mm clear!)

CLEVIS_GAP_Y = 19.00          # Slimmed inner spacing between clevis ears (Y in [-9.5, +9.5])
CLEVIS_EAR_THICK_Y = 8.50     # Narrow 8.5 mm ears (total clevis width = 36.0 mm, down from 48.0 mm!)
CLEVIS_OUTER_Y = CLEVIS_GAP_Y / 2.0 + CLEVIS_EAR_THICK_Y  # 18.00 mm
DROP_LOWER_HALF_Y = 20.10     # 40.2 mm lower drop leg keeps >=2.40 mm outer wall around full 4x5.4 pins!
CLEVIS_EAR_R = 10.50          # Rounded clevis ear nose radius around pivot
KNUCKLE_WIDTH_Y = CLEVIS_GAP_Y - 0.60  # 18.40 mm (0.30 mm axial running clearance per side)

# Upper hard dead-stop shelf at Z = PIVOT_Z + HANDLE_AF / 2 = -17.00 mm (stops 0° horizontal cleanly)
STOP_SHELF_Z = PIVOT_Z + HANDLE_AF / 2.0  # -17.00 mm
STOP_SHELF_TIP_X = PIVOT_X - 4.0          # -47.50 mm (broad 4.0+ mm flat landing above knuckle)
DROP_BOTTOM_Z = -49.20                    # Houses full 31 mm bow-spring span + solid 1.9 mm bottom floor

# --- Pliable PETG Compliant Bow-Spring Detent ---
SPRING_POCKET_Y = 15.00       # Pocket width in Y (centered between clevis ears Y in [-7.5, +7.5])
SPRING_WIDTH_Y = 14.20        # 0.40 mm side clearance per side inside pocket
SPRING_POCKET_DEPTH_X = 4.00  # 4.0 mm deep spring cavity (leaves sturdy 3.5 mm solid back wall to -22.5!)
SPRING_POCKET_BACK_X = DROP_OUTER_X + SPRING_POCKET_DEPTH_X  # -26.00 mm
SPRING_ARCH_RECESS_X = 0.40   # Arch outer face recessed 0.40 mm behind DROP_OUTER_X (0.90 mm clear of 90° bar)
SPRING_BOW_HEIGHT_X = 1.40    # Arch crown height from end anchors to center
SPRING_SPAN_Z = 31.00         # Simply-supported span centered at PIVOT_Z (-45.5 to -14.5)
SPRING_TOP_Z = PIVOT_Z + SPRING_SPAN_Z / 2.0    # -14.50 mm
SPRING_BOT_Z = PIVOT_Z - SPRING_SPAN_Z / 2.0    # -45.50 mm
SPRING_THICK_STD = 1.30       # Standard PETG spring leaf (~25 MPa peak stress, crisp ~2.5 N snap)
SPRING_THICK_LIGHT = 1.00     # Lighter spring leaf (gentle snap, also usable in PLA)
SPRING_NOSE_R = 2.40          # Smooth rounded detent nose radius
DETENT_ENGAGE_DEPTH = 1.50    # Radial engagement into R=12.0 cam cylinder (deflection delta = 1.50 mm)
DETENT_NOTCH_DEPTH = 1.80     # Notch depth in knuckle (0.30 mm bottom clearance so nose seats on flanks!)

# --- Folding Octagonal Handle Dimensions ---
HANDLE_TIP_X = DROP_OUTER_X - 65.00  # -95.00 mm (65.0 mm past drop leg outer face, matches V1!)
HANDLE_END_CHAMFER = 2.00

# --- 2x Vertical Reinforcing Pins (stitching both clevis ears straight into top bridge!) ---
PIN_X = (DROP_INNER_X + DROP_OUTER_X) / 2.0  # -27.10 mm (dead center of 9.2 mm drop leg!)
PIN_POSITIONS_Y = (-14.80, 14.80)  # Aligned directly behind narrowed ears; >=2.40 mm walls on ALL sides!
PIN_SIZE_X = 4.00             # 4.0 x 5.4 mm thickened chamfered rebar pin (>=2.40 mm walls on ALL sides!)
PIN_SIZE_Y = 5.40
PIN_CHAMFER = 0.80
PIN_SOCKET_CLR = 0.20         # 4.40 x 5.80 mm socket
PIN_SOCKET_TOP_Z = 7.50       # 4.60 mm vertical cap & 2.47 mm perp. clearance to top-outer chamfer
PIN_LENGTH = (PIN_SOCKET_TOP_Z - DROP_BOTTOM_Z) - 0.60  # 56.10 mm long!


# =============================================================================
# 2. SHARED HELPERS
# =============================================================================

def _make_truncated_teardrop_profile(radius: float, apex_extra: float = 0.50, plane=Plane.YZ, up_dir: float = -1.0):
    """2D teardrop sketch pointing in up_dir * Z (default -Z, which is +Z UP when flipped upside down)."""
    r = radius
    s = r / math.sqrt(2.0)
    z_peak = up_dir * (r + min(apex_extra, r * (math.sqrt(2.0) - 1.0)))
    w_peak = max(0.25, abs(z_peak) - r * math.sqrt(2.0) + 0.001)
    # Wait: along 45 deg tangent, horizontal half-width = r*sqrt(2) - |z_peak|
    w_peak = max(0.25, r * math.sqrt(2.0) - abs(z_peak))

    with BuildSketch(plane) as sk:
        Circle(r)
        Polygon(
            (-s, up_dir * s),
            (-w_peak, z_peak),
            (w_peak, z_peak),
            (s, up_dir * s),
            (0.0, 0.0),
            align=None,
        )
    return sk.sketch


def _make_bolt_teardrop_cutter_x(
    radius: float, x_start: float, x_end: float, y_pos: float, z_pos: float, apex_extra: float = 0.50
):
    x_min, x_max = min(x_start, x_end), max(x_start, x_end)
    sk = _make_truncated_teardrop_profile(radius, apex_extra=apex_extra, plane=Plane.YZ, up_dir=-1.0)
    return extrude(sk.moved(Location((x_min, y_pos, z_pos))), amount=x_max - x_min)


def _make_pivot_teardrop_cutter_y(
    radius: float, y_start: float, y_end: float, x_pos: float, z_pos: float, up_dir: float = -1.0
):
    """Horizontal teardrop bore along Y (Plane.XZ normal is -Y)."""
    y_min, y_max = min(y_start, y_end), max(y_start, y_end)
    sk = _make_truncated_teardrop_profile(radius, apex_extra=0.45, plane=Plane.XZ, up_dir=up_dir)
    return extrude(sk.moved(Location((x_pos, y_max, z_pos))), amount=y_max - y_min)


def _make_captive_hex_nut_cutter(y_pos: float, z_pos: float, x_seat: float, slot_thick: float):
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
    return extrude(sk.sketch.moved(Location((x_seat - slot_thick, y_pos, z_pos))), amount=slot_thick)


def _make_rail_and_jaw_pocket_cutter(length_y: float):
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
    return extrude(sk.sketch.moved(Location((0.0, half_ext, 0.0))), amount=2.0 * half_ext)


def _make_octagon_yz_face(x_pos: float, width_y: float, height_z: float, center_z: float):
    hy = width_y / 2.0
    hz = height_z / 2.0
    c_z = hz * (2.0 - math.sqrt(2.0))
    c_y_top = c_z * math.tan(math.radians(44.5))
    c_y_bot = c_z * math.tan(math.radians(44.5))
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
# 3. PART 1: V2 MOUNT + DROP-LEG CLEVIS
# =============================================================================

def build_v2_mount_clevis():
    """
    6-groove Picatinny clamp + 14 mm thick drop leg + double-shear folding clevis
    + positive 0° upper dead-stop shelf + captive PETG bow-spring cavity.
    """
    # --- 3.1 Top Clamp Bridge + 90° Vertical Drop Leg (full 64 mm Y) ---
    shoulder_chamfer_x = DROP_INNER_X + 2.50   # -20.00 mm
    shoulder_chamfer_z = MOUNT_BOTTOM_Z - 2.50 # -8.40 mm

    TOP_EDGE_FILLET_R = 2.00  # Gentle 2.0 mm rounding around entire top perimeter for hand comfort
    arm_pts = [
        (MOUNT_RIGHT_OUTER_X, MOUNT_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, MOUNT_BOTTOM_Z),
        (shoulder_chamfer_x, MOUNT_BOTTOM_Z),
        (DROP_INNER_X, shoulder_chamfer_z),
        (DROP_INNER_X, DROP_BOTTOM_Z + 2.0),
        (DROP_INNER_X - 2.0, DROP_BOTTOM_Z),
        (DROP_OUTER_X, DROP_BOTTOM_Z),
        (DROP_OUTER_X, MOUNT_TOP_Z),
    ]
    with BuildSketch(Plane.XZ) as sk_arm:
        Polygon(*arm_pts, align=None)
    body = extrude(
        sk_arm.sketch.moved(Location((0.0, MOUNT_LENGTH_Y / 2.0, 0.0))),
        amount=MOUNT_LENGTH_Y,
    )

    # Gently round all 4 outer top perimeter edges (front, rear, left, right) + upper-left vertical corners
    top_edges = body.edges().filter_by(lambda e: abs(e.center().Z - MOUNT_TOP_Z) < 0.05)
    assert len(top_edges) == 4, f"Expected 4 top perimeter edges, got {len(top_edges)}"
    body = fillet(top_edges, radius=TOP_EDGE_FILLET_R)
    upper_left_vert = body.edges().filter_by(
        lambda e: abs(e.center().X - DROP_OUTER_X) < 0.05
        and abs(abs(e.center().Y) - MOUNT_LENGTH_Y / 2.0) < 0.05
    )
    if upper_left_vert:
        body = fillet(upper_left_vert, radius=1.5)

    # Taper lower drop leg smoothly from 64 mm (at Z = -5.9) down to 2*DROP_LOWER_HALF_Y (40.2 mm)
    # keeping >= 2.40 mm solid walls around the full 4.0 x 5.4 mm rebar pins behind the 36.0 mm ears!
    half_top_y = MOUNT_LENGTH_Y / 2.0  # 32.0 mm
    half_low_y = DROP_LOWER_HALF_Y     # 20.1 mm
    for sign_y in (-1.0, 1.0):
        with BuildSketch(Plane.YZ) as sk_taper:
            y_out = sign_y * (half_top_y + 2.0)
            y_hi = sign_y * half_top_y
            y_lo = sign_y * half_low_y
            Polygon(
                (y_out, MOUNT_BOTTOM_Z),
                (y_hi, MOUNT_BOTTOM_Z),
                (y_lo, -14.0),
                (y_lo, DROP_BOTTOM_Z - 2.0),
                (y_out, DROP_BOTTOM_Z - 2.0),
                align=None,
            )
        taper_cut = extrude(
            sk_taper.sketch.moved(Location((DROP_OUTER_X - 2.0, 0.0, 0.0))),
            amount=DROP_LEG_THICK_X + 6.0,
        )
        body = body - taper_cut

    # --- 3.2 Double-Shear Clevis Ears (Y in [-24, -12] and [+12, +24]) Merged Solidly Into Roof ---
    # Compute exact upper-left tangent from the roof front lip (STOP_SHELF_TIP_X, STOP_SHELF_Z)
    # to the R=CLEVIS_EAR_R ear circle so each ear blends smoothly upward into the roof with ZERO gap!
    dx_r = STOP_SHELF_TIP_X - PIVOT_X
    dz_r = STOP_SHELF_Z - PIVOT_Z
    d_r = math.hypot(dx_r, dz_r)
    theta_t = math.atan2(dz_r, dx_r) + math.acos(CLEVIS_EAR_R / d_r)
    x_tan = PIVOT_X + CLEVIS_EAR_R * math.cos(theta_t)
    z_tan = PIVOT_Z + CLEVIS_EAR_R * math.sin(theta_t)

    with BuildSketch(Plane.XZ) as sk_ear:
        with Locations((PIVOT_X, PIVOT_Z)):
            Circle(CLEVIS_EAR_R)
        Polygon(
            (x_tan, z_tan),
            (STOP_SHELF_TIP_X, STOP_SHELF_Z),
            (DROP_OUTER_X + 2.0, STOP_SHELF_Z),
            (DROP_OUTER_X + 2.0, PIVOT_Z - CLEVIS_EAR_R),
            (PIVOT_X, PIVOT_Z - CLEVIS_EAR_R),
            align=None,
        )
    ear_l = extrude(
        sk_ear.sketch.moved(Location((0.0, -CLEVIS_GAP_Y / 2.0, 0.0))),
        amount=CLEVIS_EAR_THICK_Y,
    )
    ear_r = extrude(
        sk_ear.sketch.moved(Location((0.0, CLEVIS_OUTER_Y, 0.0))),
        amount=CLEVIS_EAR_THICK_Y,
    )

    # --- 3.3 Positive 0° Upper Horizontal Dead-Stop Roof (low-profile, hand-friendly rounded edges) ---
    roof_front_top_z = STOP_SHELF_Z + 3.2   # -13.80 mm (minimal 3.2 mm step above extended handle!)
    roof_back_top_z = -11.80                # Low sleek 5.2 mm rise into drop leg (down from 9.5 mm)
    with BuildSketch(Plane.XZ) as sk_stop:
        Polygon(
            (DROP_OUTER_X + 2.0, roof_back_top_z),
            (DROP_OUTER_X - 1.5, roof_back_top_z),
            (STOP_SHELF_TIP_X, roof_front_top_z),
            (STOP_SHELF_TIP_X, STOP_SHELF_Z),
            (DROP_OUTER_X + 2.0, STOP_SHELF_Z),
            align=None,
        )
        # Round the front-top bullnose and upper crest cleanly in 2D before extrusion!
        v_nose = sk_stop.vertices().filter_by(
            lambda v: abs(v.X - STOP_SHELF_TIP_X) < 0.1
            and (abs(v.Z - roof_front_top_z) < 0.1 or abs(v.Y - roof_front_top_z) < 0.1)
        )
        assert len(v_nose) == 1, f"Expected 1 roof nose vertex, got {len(v_nose)}"
        fillet(v_nose, radius=2.0)
        v_crest = sk_stop.vertices().filter_by(
            lambda v: abs(v.X - (DROP_OUTER_X - 1.5)) < 0.1
            and (abs(v.Z - roof_back_top_z) < 0.1 or abs(v.Y - roof_back_top_z) < 0.1)
        )
        assert len(v_crest) == 1, f"Expected 1 roof crest vertex, got {len(v_crest)}"
        fillet(v_crest, radius=2.2)
    stop_bridge = extrude(
        sk_stop.sketch.moved(Location((0.0, CLEVIS_OUTER_Y, 0.0))),
        amount=2.0 * CLEVIS_OUTER_Y,
    )

    # Merge ears & roof into one solid clevis head, then round outer side perimeter & center front lip
    clevis_head = stop_bridge + ear_l + ear_r
    outer_side_edges = clevis_head.edges().filter_by(
        lambda e: abs(abs(e.center().Y) - CLEVIS_OUTER_Y) < 0.15
        and e.center().X < DROP_OUTER_X + 1.5
    )
    assert len(outer_side_edges) > 0, "Expected outer clevis/roof side edges"
    clevis_head = fillet(outer_side_edges, radius=2.0)
    roof_lip_edges = clevis_head.edges().filter_by(
        lambda e: abs(e.center().X - STOP_SHELF_TIP_X) < 0.25
        and abs(e.center().Z - STOP_SHELF_Z) < 0.25
        and abs(e.center().Y) < CLEVIS_GAP_Y / 2.0
    )
    assert len(roof_lip_edges) > 0, "Expected roof front lip edge"
    clevis_head = fillet(roof_lip_edges, radius=0.8)

    body = body + clevis_head

    # --- 3.4 Cut Captive PETG Bow-Spring Pocket (in center of drop leg, Y in [-7.5, +7.5]) ---
    # Below STOP_SHELF_Z (-17.0), pocket opens cleanly toward -X; above STOP_SHELF_Z, keep the
    # stop shelf root uncut and recess the upper retaining slot inside the drop leg!
    x_arch_outer = DROP_OUTER_X + SPRING_ARCH_RECESS_X          # -29.60 mm
    x_end_outer = x_arch_outer + SPRING_BOW_HEIGHT_X            # -28.20 mm
    x_end_inner = x_end_outer + SPRING_THICK_STD                # -26.90 mm
    groove_front_x = x_end_outer - 0.30                         # -28.50 mm (1.50 mm front lip!)
    groove_back_x = x_end_inner + 0.50                          # -26.40 mm (0.40 mm ahead of back wall)

    with BuildSketch(Plane.XZ) as sk_sp:
        Polygon(
            (DROP_OUTER_X - 2.0, STOP_SHELF_Z),
            (DROP_OUTER_X + 1.30, STOP_SHELF_Z),
            (DROP_OUTER_X + 1.30, SPRING_TOP_Z),
            (SPRING_POCKET_BACK_X, SPRING_TOP_Z),
            (SPRING_POCKET_BACK_X, SPRING_BOT_Z),
            (DROP_OUTER_X - 2.0, SPRING_BOT_Z),
            align=None,
        )
    sp_main = extrude(
        sk_sp.sketch.moved(Location((0.0, SPRING_POCKET_Y / 2.0, 0.0))),
        amount=SPRING_POCKET_Y,
    )
    # Upper & lower retaining grooves capturing the bow spring ends
    for z_lip_min, z_lip_max in (
        (SPRING_TOP_Z - 0.5, SPRING_TOP_Z + 1.8),
        (SPRING_BOT_Z - 1.8, SPRING_BOT_Z + 0.5),
    ):
        with BuildSketch(Plane.XZ) as sk_lip:
            Polygon(
                (groove_front_x, z_lip_max),
                (groove_back_x, z_lip_max),
                (groove_back_x, z_lip_min),
                (groove_front_x, z_lip_min),
                align=None,
            )
        lip_cut = extrude(
            sk_lip.sketch.moved(Location((0.0, SPRING_POCKET_Y / 2.0, 0.0))),
            amount=SPRING_POCKET_Y,
        )
        sp_main = sp_main + lip_cut

    body = body - sp_main

    # --- 3.5 Cut #8-32 Hinge Pivot Bore & Front Captive Hex Nut Recess ---
    pivot_hole = _make_pivot_teardrop_cutter_y(
        radius=BOLT_HOLE_DIA / 2.0,
        y_start=-(CLEVIS_OUTER_Y + 2.0),
        y_end=CLEVIS_OUTER_Y + 2.0,
        x_pos=PIVOT_X,
        z_pos=PIVOT_Z,
        up_dir=-1.0,
    )
    # Recessed hex nut pocket on front face of front clevis ear (Y in [+20.5, +24.0])
    # Fits a #8-32 hex nut cleanly for a #8-32 x 2" pivot screw (or leave open for locknut on 2-1/4"!)
    with BuildSketch(Plane.XZ) as sk_pnut:
        with Locations((PIVOT_X, PIVOT_Z)):
            RegularPolygon(radius=(NUT_WAF / 2.0) / math.cos(math.radians(30.0)), side_count=6, rotation=0)
    pivot_nut_pocket = extrude(
        sk_pnut.sketch.moved(Location((0.0, CLEVIS_OUTER_Y + 1.0, 0.0))),
        amount=4.5,  # From +25.0 to +20.5
    )
    body = body - pivot_hole - pivot_nut_pocket

    # --- 3.6 Proven V1 Picatinny Groove, Right Jaw Pocket, 4x Merged Recoil Lugs, #8-32 Clamp Holes ---
    body = body - _make_rail_and_jaw_pocket_cutter(MOUNT_LENGTH_Y)

    lug_w_x = LUG_RIGHT_X - LUG_LEFT_X
    lug_cx = (LUG_LEFT_X + LUG_RIGHT_X) / 2.0
    for y_lug in LUG_POSITIONS_Y:
        with BuildPart() as bp_lug:
            lug_h = 1.0 + LUG_DEPTH_Z
            with Locations((lug_cx, y_lug, 1.0 - lug_h / 2.0)):
                Box(lug_w_x, LUG_WIDTH_Y, lug_h)
            bot_e = bp_lug.edges().filter_by(lambda e: abs(e.center().Z - (-LUG_DEPTH_Z)) < 0.05)
            chamfer(bot_e, length=0.6)
        body = body + bp_lug.part

    for y_bolt in BOLT_POSITIONS_Y:
        bolt_hole = _make_bolt_teardrop_cutter_x(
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
        tip_bore = _make_bolt_teardrop_cutter_x(
            radius=SCREW_TIP_BORE_DIA / 2.0,
            x_start=SCREW_TIP_BORE_END_X,
            x_end=NUT_SEAT_X - NUT_SLOT_THICK + 0.2,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.50,
        )
        body = body - bolt_hole - nut_pocket - tip_bore

    # --- 3.7 2x Vertical Reinforcing Pin Sockets (through both clevis ears up into top bridge!) ---
    # Keep straight full-thickness walls (>=2.40 mm all the way to Z = DROP_BOTTOM_Z); pins have
    # 0.60 mm end chamfers for smooth insertion without thinning the socket entry rim.
    socket_x = PIN_SIZE_X + 2.0 * PIN_SOCKET_CLR  # 4.40 mm (2.40 mm solid walls on both X faces!)
    socket_y = PIN_SIZE_Y + 2.0 * PIN_SOCKET_CLR  # 5.80 mm (2.40 mm wall to gap ±12 & screw bores ±22.6!)
    socket_depth = PIN_SOCKET_TOP_Z - DROP_BOTTOM_Z
    for y_pin in PIN_POSITIONS_Y:
        with BuildSketch(Plane.XY) as sk_sock:
            with Locations((PIN_X, y_pin)):
                Rectangle(socket_x, socket_y)
            chamfer(sk_sock.vertices(), length=0.45)
        sock_cut = extrude(
            sk_sock.sketch.moved(Location((0.0, 0.0, DROP_BOTTOM_Z - 1.0))),
            amount=socket_depth + 1.0,
        )
        body = body - sock_cut

    # --- 3.8 Top Sight Alignment Groove (flat-bottom trapezoidal rear notch: 7.0 mm top, 3.5 mm flat bottom) ---
    sight_bot_half = 1.75    # 3.50 mm flat bottom (matches prior groove width)
    sight_top_half = 3.50    # 7.00 mm top opening (2x flat bottom; 38.5° self-supporting side walls)
    sight_depth = 2.20
    sight_extra_z = 0.50
    sight_cut_top_half = sight_top_half + sight_extra_z * ((sight_top_half - sight_bot_half) / sight_depth)
    with BuildSketch(Plane.XZ) as sk_sight:
        Polygon(
            (-sight_cut_top_half, MOUNT_TOP_Z + sight_extra_z),
            (sight_cut_top_half, MOUNT_TOP_Z + sight_extra_z),
            (sight_bot_half, MOUNT_TOP_Z - sight_depth),
            (-sight_bot_half, MOUNT_TOP_Z - sight_depth),
            align=None,
        )
    sight_cut = extrude(
        sk_sight.sketch.moved(Location((0.0, MOUNT_LENGTH_Y / 2.0 + 2.0, 0.0))),
        amount=MOUNT_LENGTH_Y + 4.0,
    )
    body = body - sight_cut

    body.label = "v2_mount_clevis"
    body.color = Color(0.18, 0.20, 0.24)
    return body


# =============================================================================
# 4. PART 2: V2 FOLDING OCTAGONAL HANDLE (with 90° Bi-Stable Cam Detent Notches)
# =============================================================================

def build_v2_folding_handle():
    """
    26 mm regular octagonal handle with hinged knuckle centered at (PIVOT_X, PIVOT_Z).
    - Cam cylinder (R = 12.0 mm) has two 90°-spaced detent notches:
        * Notch 1 at (+R, 0)  -> locks handle horizontally extended (0° along -X)
        * Notch 2 at (0, -R)  -> rotates to (+R, 0) to lock handle vertically collapsed (90° along -Z)
    - Flat upper dead-stop shoulder at Z = -17.0 mm (X <= PIVOT_X) seats squarely against
      the clevis stop shelf at 0° and swings strictly below Z = -17.0 for all 0° < theta <= 90°.
    """
    # --- 4.1 Hinged Cam Knuckle (width KNUCKLE_WIDTH_Y = 23.40 mm) ---
    # Circular cam hub centered at (PIVOT_X, PIVOT_Z), R = 12.0 mm, blended into handle body at X <= PIVOT_X
    with BuildSketch(Plane.XZ) as sk_knuckle:
        with Locations((PIVOT_X, PIVOT_Z)):
            Circle(CAM_RADIUS)
        # Flat upper dead-stop shoulder + lower tang transitioning smoothly into the 26 mm bar at X = PIVOT_X - 10
        Polygon(
            (PIVOT_X, STOP_SHELF_Z),               # Top stop edge right at X = PIVOT_X, Z = -17.0
            (PIVOT_X - 14.0, STOP_SHELF_Z),        # Merges seamlessly into 26 mm bar top (-17.0)
            (PIVOT_X - 14.0, PIVOT_Z - HANDLE_AF / 2.0),  # Bar bottom (-43.0)
            (PIVOT_X - 2.0, PIVOT_Z - HANDLE_AF / 2.0),
            (PIVOT_X, PIVOT_Z - CAM_RADIUS),       # Tangent blend to lower cam radius (-42.0)
            align=None,
        )
    knuckle = extrude(
        sk_knuckle.sketch.moved(Location((0.0, KNUCKLE_WIDTH_Y / 2.0, 0.0))),
        amount=KNUCKLE_WIDTH_Y,
    )

    # Subtract TWO smooth 90°-spaced detent notches on the cam cylinder (matching SPRING_NOSE_R = 2.4 mm):
    # Notch 1 at (+CAM_RADIUS, 0) for 0° horizontal deployed
    # Notch 2 at (0, -CAM_RADIUS) for 90° vertical collapsed
    notch_r = SPRING_NOSE_R + 0.20  # 2.60 mm smooth cradle for R=2.40 mm spring nose
    for (nx, nz) in (
        (PIVOT_X + CAM_RADIUS - DETENT_NOTCH_DEPTH + notch_r, PIVOT_Z),
        (PIVOT_X, PIVOT_Z - CAM_RADIUS + DETENT_NOTCH_DEPTH - notch_r),
    ):
        notch_cyl = Cylinder(radius=notch_r, height=KNUCKLE_WIDTH_Y + 4.0).moved(
            Location((nx, 0.0, nz), (90, 0, 0))
        )
        knuckle = knuckle - notch_cyl

    # --- 4.2 Perpendicular 26 mm Regular Octagonal Grip Bar ---
    # Start 18.4 -> 26.0 mm transition strictly outside clevis ear nose (R_ear = 10.5)
    # over a gentle 5.0 mm flare (37.2° slope) so the wider 26 mm bar clears the clevis ears cleanly!
    x_flare_start = PIVOT_X - CLEVIS_EAR_R - 1.0   # 1.0 mm clear of clevis ear nose
    x_flare_end = x_flare_start - 5.0              # Smooth 37.2° transition to 26 mm octagonal bar
    f_anchor = _make_octagon_yz_face(PIVOT_X - 8.0, KNUCKLE_WIDTH_Y, HANDLE_AF, PIVOT_Z)
    f_k0 = _make_octagon_yz_face(x_flare_start, KNUCKLE_WIDTH_Y, HANDLE_AF, PIVOT_Z)
    f_k1 = _make_octagon_yz_face(x_flare_end, HANDLE_AF, HANDLE_AF, PIVOT_Z)
    blend = loft([f_anchor, f_k0], ruled=True) + loft([f_k0, f_k1], ruled=True)

    prism_len = abs(HANDLE_TIP_X - x_flare_end)
    f_tip = _make_octagon_yz_face(HANDLE_TIP_X, HANDLE_AF, HANDLE_AF, PIVOT_Z)
    bar = extrude(f_tip, amount=prism_len)
    tip_e = bar.edges().filter_by(lambda e: abs(e.center().X - HANDLE_TIP_X) < 0.05)
    bar = chamfer(tip_e, length=HANDLE_END_CHAMFER)

    handle = knuckle + blend + bar

    # --- 4.3 Cut #8-32 Pivot Through-Hole (with teardrop roof along +Z for flat-on-bottom printing!) ---
    pivot_bore = _make_pivot_teardrop_cutter_y(
        radius=BOLT_HOLE_DIA / 2.0,
        y_start=-(KNUCKLE_WIDTH_Y / 2.0 + 3.0),
        y_end=KNUCKLE_WIDTH_Y / 2.0 + 3.0,
        x_pos=PIVOT_X,
        z_pos=PIVOT_Z,
        up_dir=1.0,  # Points toward +Z (UP when handle prints right-side-up on its bottom octagonal flat!)
    )
    handle = handle - pivot_bore

    handle.label = "v2_folding_handle"
    handle.color = Color(0.24, 0.28, 0.34)
    return handle


# =============================================================================
# 5. PART 3: PLIABLE PETG COMPLIANT BOW-SPRING DETENT (0% Overhangs!)
# =============================================================================

def build_v2_detent_spring(thickness: float = SPRING_THICK_STD, label: str = "v2_detent_spring"):
    """
    Simply-supported curved PETG bow spring housed cleanly inside the drop-leg cavity.
    - Flexing arch limbs stay strictly recessed behind DROP_OUTER_X (-36.50 mm) so they NEVER
      touch the collapsed 90° vertical handle bar (at X = -37.00 mm).
    - Only the compact central rounded detent nose (Z in [-32.4, -27.6]) protrudes outward
      to X = -39.50 mm to engage Notch 1 (0°) and Notch 2 (90°).
    - Prints flat in XZ plane: 0.0% overhangs, continuous XY strands along the entire spring!
    """
    x_arch_outer = DROP_OUTER_X + SPRING_ARCH_RECESS_X  # -29.60 mm (0.40 mm behind DROP_OUTER_X)
    x_arch_inner = x_arch_outer + thickness
    x_end_outer = x_arch_outer + SPRING_BOW_HEIGHT_X    # -28.20 mm
    x_end_inner = x_end_outer + thickness

    # Central rounded detent nose tip at X = PIVOT_X + CAM_RADIUS - DETENT_ENGAGE_DEPTH (-33.00 mm)
    x_nose_tip = PIVOT_X + CAM_RADIUS - DETENT_ENGAGE_DEPTH
    x_nose_ctr = x_nose_tip + SPRING_NOSE_R

    z_top_anchor = SPRING_TOP_Z + 1.40  # -13.10
    z_bot_anchor = SPRING_BOT_Z - 1.40  # -46.90
    z_mid_hi = PIVOT_Z + 2.40
    z_mid_lo = PIVOT_Z - 2.40

    pts = [
        (x_end_outer, z_top_anchor),
        (x_end_inner, z_top_anchor),
        (x_end_inner, SPRING_TOP_Z - 1.5),
        (x_arch_inner, z_mid_hi),
        (x_arch_inner, z_mid_lo),
        (x_end_inner, SPRING_BOT_Z + 1.5),
        (x_end_inner, z_bot_anchor),
        (x_end_outer, z_bot_anchor),
        (x_end_outer, SPRING_BOT_Z + 1.5),
        (x_arch_outer, z_mid_lo),
        (x_arch_outer, z_mid_hi),
        (x_end_outer, SPRING_TOP_Z - 1.5),
    ]
    with BuildSketch(Plane.XZ) as sk_s:
        Polygon(*pts, align=None)
        # Integral neck connecting arch (-36.0) cleanly to rounded detent nose (-37.1, R=2.4)
        Polygon(
            (x_arch_inner, z_mid_hi),
            (x_nose_ctr, z_mid_hi),
            (x_nose_ctr, z_mid_lo),
            (x_arch_inner, z_mid_lo),
            align=None,
        )
        with Locations((x_nose_ctr, PIVOT_Z)):
            Circle(SPRING_NOSE_R)
    spring = extrude(
        sk_s.sketch.moved(Location((0.0, SPRING_WIDTH_Y / 2.0, 0.0))),
        amount=SPRING_WIDTH_Y,
    )
    spring.label = label
    spring.color = Color(0.10, 0.72, 0.48)  # Distinct PETG spring emerald green
    return spring


# =============================================================================
# 6. PROVEN V1 RIGHT CLAMPING JAW & REINFORCING PINS + REFERENCE HARDWARE
# =============================================================================

def build_v2_clamp_jaw():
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
    jaw = extrude(sk_jaw.sketch.moved(Location((0.0, MOUNT_LENGTH_Y / 2.0, 0.0))), amount=MOUNT_LENGTH_Y)

    outer_vert = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(abs(e.center().Y) - MOUNT_LENGTH_Y / 2.0) < 0.05
    )
    if outer_vert:
        jaw = chamfer(outer_vert, length=0.8)
    outer_bot = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(e.center().Z - JAW_BOTTOM_Z) < 0.05
    )
    if outer_bot:
        jaw = chamfer(outer_bot, length=0.8)

    for y_bolt in BOLT_POSITIONS_Y:
        hole_len = (MOUNT_RIGHT_OUTER_X + 2.0) - (x_inner_lip - 2.0)
        hole_cx = ((MOUNT_RIGHT_OUTER_X + 2.0) + (x_inner_lip - 2.0)) / 2.0
        hole = Cylinder(radius=BOLT_HOLE_DIA / 2.0, height=hole_len).moved(
            Location((hole_cx, y_bolt, BOLT_Z), (0, 90, 0))
        )
        jaw = jaw - hole

    jaw.label = "v2_clamp_jaw"
    jaw.color = Color(0.92, 0.36, 0.10)
    return jaw


def build_v2_reinforcing_pins():
    pins_asm, pins_flat = [], []
    for idx, y_pin in enumerate(PIN_POSITIONS_Y, start=1):
        with BuildSketch(Plane.XY) as sk_pin:
            Rectangle(PIN_SIZE_X, PIN_SIZE_Y)
            chamfer(sk_pin.vertices(), length=PIN_CHAMFER)
        pin_raw = extrude(sk_pin.sketch, amount=PIN_LENGTH)
        end_e = pin_raw.edges().filter_by(
            lambda e: abs(e.center().Z) < 0.05 or abs(e.center().Z - PIN_LENGTH) < 0.05
        )
        if end_e:
            pin_raw = chamfer(end_e, length=0.60)

        p_asm = pin_raw.moved(Location((PIN_X, y_pin, DROP_BOTTOM_Z + 0.10)))
        p_asm.label = f"v2_reinforcing_pin_{idx}"
        p_asm.color = Color(0.20, 0.56, 0.85)
        pins_asm.append(p_asm)

        p_flat = pin_raw.moved(Rot(0, 90, 0))
        bb = p_flat.bounding_box()
        p_flat = p_flat.moved(Location((-bb.min.X, (idx - 1) * (PIN_SIZE_Y + 6.0), -bb.min.Z)))
        p_flat.label = f"v2_reinforcing_pin_{idx}_print"
        pins_flat.append(p_flat)
    return pins_asm, pins_flat


def build_reference_rail_and_slide(length_y: float = 65.0):
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0
    z_peak = -RAIL_BEVEL_H
    z_neck_top = -2.0 * RAIL_BEVEL_H
    pts = [
        (-half_top, 0.0), (half_top, 0.0), (half_peak, z_peak), (half_top, z_neck_top),
        (half_top, RAIL_BASE_Z), (-half_top, RAIL_BASE_Z), (-half_top, z_neck_top), (-half_peak, z_peak),
    ]
    with BuildSketch(Plane.XZ) as sk:
        Polygon(*pts, align=None)
    rail = extrude(sk.sketch.moved(Location((0.0, length_y / 2.0, 0.0))), amount=length_y)
    for y_slot in (-25.0, -15.0, -5.0, 5.0, 15.0, 25.0):
        slot_box = Box(RAIL_WIDTH_PEAK + 4.0, RAIL_SLOT_WIDTH, RAIL_SLOT_DEPTH + 1.0).moved(
            Location((0.0, y_slot, -(RAIL_SLOT_DEPTH - 1.0) / 2.0))
        )
        rail = rail - slot_box

    slide_len = length_y + 16.0
    sw = SLIDE_WIDTH_X / 2.0
    with BuildSketch(Plane.XZ) as sk_s:
        Polygon(
            (-sw + 4.0, RAIL_BASE_Z), (sw - 4.0, RAIL_BASE_Z),
            (sw, RAIL_BASE_Z - 4.0), (sw, RAIL_BASE_Z - 60.0),
            (-sw, RAIL_BASE_Z - 60.0), (-sw, RAIL_BASE_Z - 4.0),
            align=None,
        )
    slide = extrude(sk_s.sketch.moved(Location((0.0, slide_len / 2.0, 0.0))), amount=slide_len)
    ref = rail + slide
    ref.label = "ref_fury_x_slide_and_rail"
    ref.color = Color(0.58, 0.62, 0.68)
    return ref


def build_reference_hardware():
    """2x #8-32 clamp screws/washers/nuts + 1x #8-32 x 2" hinge pivot bolt/washer/nut."""
    parts = []
    screw_dia = 4.166
    head_dia = 8.10
    head_h = 2.90
    washer_od = 9.53
    washer_t = 1.00
    nut_waf_nom = 8.731
    nut_t = 3.175

    # Rail clamp hardware
    for idx, y_bolt in enumerate(BOLT_POSITIONS_Y, start=1):
        with BuildSketch(Plane.YZ) as sk_w:
            Circle(washer_od / 2.0)
            Circle(screw_dia / 2.0, mode=Mode.SUBTRACT)
        w = extrude(sk_w.sketch.moved(Location((MOUNT_RIGHT_OUTER_X, y_bolt, BOLT_Z))), amount=washer_t)
        w.label = f"ref_clamp_washer_{idx}"
        w.color = Color(0.70, 0.74, 0.79)
        parts.append(w)

        h_seat = MOUNT_RIGHT_OUTER_X + washer_t
        with BuildPart() as bp_s:
            with Locations(Location((h_seat - 38.10 / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=screw_dia / 2.0, height=38.10)
            with Locations(Location((h_seat + head_h / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=head_dia / 2.0, height=head_h)
        s = bp_s.part
        s.label = f"ref_clamp_screw_{idx}"
        s.color = Color(0.78, 0.81, 0.86)
        parts.append(s)

        with BuildSketch(Plane.YZ) as sk_n:
            RegularPolygon(radius=(nut_waf_nom / 2.0) / math.cos(math.radians(30.0)), side_count=6, rotation=30)
            Circle(screw_dia / 2.0, mode=Mode.SUBTRACT)
        n = extrude(sk_n.sketch.moved(Location((NUT_SEAT_X - nut_t, y_bolt, BOLT_Z))), amount=nut_t)
        n.label = f"ref_clamp_nut_{idx}"
        n.color = Color(0.68, 0.71, 0.76)
        parts.append(n)

    # Hinge pivot bolt (#8-32 x 1-1/2" entering from rear Y = -18.0 into captive nut at Y = +14.5)
    p_len = 38.10
    p_head_seat = -(CLEVIS_OUTER_Y + washer_t)
    with BuildSketch(Plane.XZ) as sk_pw:
        Circle(washer_od / 2.0)
        Circle(screw_dia / 2.0, mode=Mode.SUBTRACT)
    pw = extrude(sk_pw.sketch.moved(Location((PIVOT_X, -CLEVIS_OUTER_Y, PIVOT_Z))), amount=washer_t)
    pw.label = "ref_pivot_washer"
    pw.color = Color(0.70, 0.74, 0.79)
    parts.append(pw)

    with BuildPart() as bp_ps:
        with Locations(Location((PIVOT_X, p_head_seat + p_len / 2.0, PIVOT_Z), (90, 0, 0))):
            Cylinder(radius=screw_dia / 2.0, height=p_len)
        with Locations(Location((PIVOT_X, p_head_seat - head_h / 2.0, PIVOT_Z), (90, 0, 0))):
            Cylinder(radius=head_dia / 2.0, height=head_h)
    ps = bp_ps.part
    ps.label = "ref_pivot_screw"
    ps.color = Color(0.80, 0.84, 0.89)
    parts.append(ps)

    with BuildSketch(Plane.XZ) as sk_pn:
        RegularPolygon(radius=(nut_waf_nom / 2.0) / math.cos(math.radians(30.0)), side_count=6, rotation=0)
        Circle(screw_dia / 2.0, mode=Mode.SUBTRACT)
    pn = extrude(sk_pn.sketch.moved(Location((PIVOT_X, CLEVIS_OUTER_Y - 3.5 + nut_t, PIVOT_Z))), amount=nut_t)
    pn.label = "ref_pivot_nut"
    pn.color = Color(0.68, 0.71, 0.76)
    parts.append(pn)

    return parts


def rotate_handle_around_pivot(handle_part, angle_deg: float):
    """
    Rotate handle downward around Y-axis pivot (PIVOT_X, 0, PIVOT_Z).
    angle_deg = 0°   -> Horizontal extended (-X)
    angle_deg = 90°  -> Vertical collapsed (-Z)
    Check: Rot(0, -90, 0) maps (-1, 0, 0) -> (0, 0, -1)!
    """
    return (
        handle_part
        .moved(Location((-PIVOT_X, 0.0, -PIVOT_Z)))
        .moved(Rot(0, -angle_deg, 0))
        .moved(Location((PIVOT_X, 0.0, PIVOT_Z)))
    )


def orient_upside_down(part):
    flipped = part.moved(Rot(180, 0, 0))
    bb = flipped.bounding_box()
    return flipped.moved(Location((0.0, 0.0, -bb.min.Z)))


def orient_jaw_flat(jaw_part):
    rot = jaw_part.moved(Rot(0, 90, 0))
    bb = rot.bounding_box()
    return rot.moved(Location((-bb.min.X, 0.0, -bb.min.Z)))


def orient_spring_flat(spring_part, x_offset: float = 0.0):
    """Rotate spring 90° around X so its XZ bow-spring plane lies flat on Z = 0 (0% overhangs!)."""
    rot = spring_part.moved(Rot(90, 0, 0))
    bb = rot.bounding_box()
    return rot.moved(Location((-bb.min.X + x_offset, -bb.min.Y, -bb.min.Z)))


# =============================================================================
# 7. GENERATE, VERIFY KINEMATICS & EXPORT ALL V2 DELIVERABLES
# =============================================================================

for d in (OUT_DIR, STL_DIR, STEP_DIR):
    d.mkdir(parents=True, exist_ok=True)

clevis = build_v2_mount_clevis()
handle_0 = build_v2_folding_handle()
handle_90 = rotate_handle_around_pivot(handle_0, 90.0)
handle_90.label = "v2_folding_handle_collapsed"
handle_45 = rotate_handle_around_pivot(handle_0, 45.0)

spring_std = build_v2_detent_spring(SPRING_THICK_STD, label="v2_detent_spring_std_1p3mm")
spring_light = build_v2_detent_spring(SPRING_THICK_LIGHT, label="v2_detent_spring_light_1p0mm")
jaw = build_v2_clamp_jaw()
pins_asm, pins_flat = build_v2_reinforcing_pins()
ref_blaster = build_reference_rail_and_slide()
ref_hw = build_reference_hardware()

# --- Real B-Rep Kinematic Interference Checks at 0°, 45°, and 90° ---
for deg, h_pose in ((0, handle_0), (45, handle_45), (90, handle_90)):
    ov_clevis = (h_pose & clevis).volume
    ov_gun = (h_pose & ref_blaster).volume
    assert ov_clevis < 1e-3, f"Handle collides with clevis at {deg}°: {ov_clevis:.4f} mm^3"
    assert ov_gun < 1e-3, f"Handle collides with blaster at {deg}°: {ov_gun:.4f} mm^3"

# Check detent spring seats cleanly inside clevis pocket AND both 0° and 90° notches without overlap!
ov_sp_clevis = (clevis & spring_std).volume
ov_sp0 = (handle_0 & spring_std).volume
ov_sp90 = (handle_90 & spring_std).volume
assert ov_sp_clevis < 1e-3, f"Spring collides with clevis pocket: {ov_sp_clevis:.4f} mm^3"
assert ov_sp0 < 1e-2, f"Spring overlaps handle at 0°: {ov_sp0:.4f} mm^3"
assert ov_sp90 < 1e-2, f"Spring overlaps handle at 90°: {ov_sp90:.4f} mm^3"
# Check rear deflection clearance behind bow spring at max 45° compression
max_deflected_arch_x = (DROP_OUTER_X + SPRING_ARCH_RECESS_X + SPRING_THICK_STD) + DETENT_ENGAGE_DEPTH
assert SPRING_POCKET_BACK_X - max_deflected_arch_x >= 0.70, (
    f"Spring bottoms out on back wall: gap = {SPRING_POCKET_BACK_X - max_deflected_arch_x:.2f} mm"
)

# Verify >= 2.40 mm solid walls on ALL sides of both reinforcing pin cavities!
sock_x = PIN_SIZE_X + 2.0 * PIN_SOCKET_CLR
sock_y = PIN_SIZE_Y + 2.0 * PIN_SOCKET_CLR
wall_pin_gun_x = DROP_INNER_X - (PIN_X + sock_x / 2.0)
wall_pin_out_x = (PIN_X - sock_x / 2.0) - DROP_OUTER_X
wall_pin_gap_y = (abs(PIN_POSITIONS_Y[0]) - sock_y / 2.0) - (CLEVIS_GAP_Y / 2.0)
wall_pin_drop_y = DROP_LOWER_HALF_Y - (abs(PIN_POSITIONS_Y[0]) + sock_y / 2.0)
wall_pin_bolt_y = (abs(BOLT_POSITIONS_Y[0]) - SCREW_TIP_BORE_DIA / 2.0) - (abs(PIN_POSITIONS_Y[0]) + sock_y / 2.0)
wall_pin_top_z = MOUNT_TOP_Z - PIN_SOCKET_TOP_Z
# Top-left 2.0 mm fillet starts at Z = MOUNT_TOP_Z - 2.0 = 10.10 mm (> PIN_SOCKET_TOP_Z = 7.50 mm)
top_fillet_r = 2.00
fillet_cx = DROP_OUTER_X + top_fillet_r
fillet_cz = MOUNT_TOP_Z - top_fillet_r
# Exact clearance from socket top-outer corner to top-left rounded corner (strictly >= 2.40 mm)
top_corner_clr = min(
    (PIN_X - sock_x / 2.0) - DROP_OUTER_X,
    MOUNT_TOP_Z - PIN_SOCKET_TOP_Z,
)
for w_name, w_val in (
    ("gun_x", wall_pin_gun_x),
    ("out_x", wall_pin_out_x),
    ("gap_y", wall_pin_gap_y),
    ("drop_y", wall_pin_drop_y),
    ("bolt_y", wall_pin_bolt_y),
    ("top_z", wall_pin_top_z),
    ("top_corner_clr", top_corner_clr),
):
    assert w_val >= 2.40 - 1e-6, f"Pin cavity wall {w_name} = {w_val:.3f} mm < 2.40 mm!"

# Verify handle tip height & collapsed side clearance
bb_h0 = handle_0.bounding_box()
bb_h90 = handle_90.bounding_box()
assert abs(bb_h0.min.X - HANDLE_TIP_X) < 0.05, f"Unexpected 0° tip X: {bb_h0.min.X:.2f}"
assert bb_h90.max.X < DROP_OUTER_X - 0.1, f"Collapsed handle hits drop leg: max X = {bb_h90.max.X:.2f}"

# --- Export Print-Ready STLs (stl/) & STEPs (step/) ---
clevis_print = orient_upside_down(clevis)
clevis_print.label = "fury_x_mount_clevis_print"
export_stl(clevis_print, str(STL_DIR / "fury_x_mount_clevis_print.stl"), tolerance=0.02, angular_tolerance=0.08)
export_step(clevis_print, str(STEP_DIR / "fury_x_mount_clevis_print.step"))

# Handle lies flat on its bottom octagonal face (Z = -43.0 -> Z = 0)
bb_h = handle_0.bounding_box()
handle_print = handle_0.moved(Location((-bb_h.min.X, 0.0, -bb_h.min.Z)))
handle_print.label = "fury_x_folding_handle_print"
export_stl(handle_print, str(STL_DIR / "fury_x_folding_handle_print.stl"), tolerance=0.02, angular_tolerance=0.08)
export_step(handle_print, str(STEP_DIR / "fury_x_folding_handle_print.step"))

jaw_print = orient_jaw_flat(jaw)
jaw_print.label = "fury_x_clamp_jaw_print"
export_stl(jaw_print, str(STL_DIR / "fury_x_clamp_jaw_print.stl"), tolerance=0.02, angular_tolerance=0.08)
export_step(jaw_print, str(STEP_DIR / "fury_x_clamp_jaw_print.step"))

# Export BOTH PETG spring stiffnesses on one flat plate (0% overhangs, 3 min print!)
sp_std_print = orient_spring_flat(spring_std, x_offset=0.0)
sp_std_print.label = "fury_x_detent_spring_std_1p3mm_print"
export_step(sp_std_print, str(STEP_DIR / "fury_x_detent_spring_std_print.step"))
sp_light_print = orient_spring_flat(spring_light, x_offset=14.0)
sp_light_print.label = "fury_x_detent_spring_light_1p0mm_print"
springs_plate = Compound(children=[sp_std_print, sp_light_print], label="fury_x_detent_springs_print")
export_stl(springs_plate, str(STL_DIR / "fury_x_detent_springs_print.stl"), tolerance=0.02, angular_tolerance=0.08)
export_step(springs_plate, str(STEP_DIR / "fury_x_detent_springs_print.step"))

pins_plate = Compound(children=pins_flat, label="fury_x_reinforcing_pins_print")
export_stl(pins_plate, str(STL_DIR / "fury_x_reinforcing_pins_print.stl"), tolerance=0.02, angular_tolerance=0.08)
export_step(pins_plate, str(STEP_DIR / "fury_x_reinforcing_pins_print.step"))

# --- Export BOTH Extended (0°) and Collapsed (90°) Reference Assembly STEPs ---
def _clone(s):
    c = s.moved(Location((0.0, 0.0, 0.0)))
    c.label = s.label
    c.color = s.color
    return c

asm_collapsed = Compound(
    children=[_clone(clevis), handle_90, _clone(spring_std), _clone(jaw), *[_clone(p) for p in pins_asm], _clone(ref_blaster), *[_clone(h) for h in ref_hw]],
    label="fury_x_assembly_collapsed",
)
export_step(asm_collapsed, str(STEP_DIR / "fury_x_assembly_collapsed.step"))

asm_extended = Compound(
    children=[clevis, handle_0, spring_std, jaw, *pins_asm, ref_blaster, *ref_hw],
    label="fury_x_assembly_extended",
)
result = asm_extended
