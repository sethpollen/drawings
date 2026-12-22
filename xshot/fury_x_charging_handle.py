"""
X-Shot Pro Fury X — Extra-Large Left-Side Horizontal Charging Handle
====================================================================
Parametric Build123d model for FDM 3D printing (PLA, 0.4 mm nozzle).
Mounts to a standard MIL-STD-1913 Picatinny rail on the rear of the priming slide
using two #6-32 SAE machine screws (1-1/4" or 1-1/2") and two #6-32 hex nuts.

Coordinate Convention (Blaster Frame):
  +X : Right side of blaster (removable clamping jaw & screw heads)
  -X : Left side of blaster (extra-large horizontal charging handle, for left/support hand)
  +Y : Forward toward muzzle (front pulling face of handle)
  -Y : Rearward toward shooter (priming pull direction)
  +Z : Upward (Z = 0.0 is the Picatinny rail top flat)

Print Orientation (exported *_print.stl / *_print.step files):
  Both printable parts are flipped 180° around X so their broad flat top faces
  sit flush on Z = 0 of the build plate: 100% support-free, zero brim required,
  with continuous XY filament perimeters carrying both priming pull and clamping loads.
"""

import math
from pathlib import Path
from build123d import (
    Align,
    Axis,
    Box,
    BuildLine,
    BuildPart,
    BuildSketch,
    Circle,
    Color,
    Compound,
    Cylinder,
    GeomType,
    Line,
    Location,
    Locations,
    Mode,
    Plane,
    Polygon,
    Pos,
    Rectangle,
    RegularPolygon,
    Rot,
    SlotOverall,
    Vector,
    chamfer,
    export_step,
    export_stl,
    extrude,
    fillet,
    make_face,
)

# =============================================================================
# 1. PARAMETRIC DIMENSIONS (Edit here to tune fit for your exact Fury X rail)
# =============================================================================

# --- MIL-STD-1913 Picatinny Rail Reference ---
RAIL_WIDTH_PEAK = 21.21       # Width across widest 45° dovetail peaks (mm)
RAIL_WIDTH_TOP = 15.67        # Width of top flat (mm)
RAIL_BEVEL_H = 2.77           # Vertical height of upper and lower 45° dovetail bevels (mm)
RAIL_NECK_H = 3.68            # Vertical neck height below lower bevel to slide deck (mm)
RAIL_SLOT_PITCH = 10.00       # Center-to-center cross-slot pitch (mm)
RAIL_SLOT_WIDTH = 5.23        # Transverse recoil slot width (mm)
RAIL_SLOT_DEPTH = 3.00        # Slot depth below Z = 0 top flat (mm)

# --- FDM Fit & Clamping Clearances (PLA, 0.4 mm nozzle) ---
RAIL_FIT_CLR_X = 0.20         # Horizontal fit clearance on left fixed dovetail (mm)
JAW_FIT_CLR_X = 0.15          # Nominal horizontal clearance on right movable dovetail (mm)
JAW_CLAMP_GAP_X = 1.40        # Clamping travel gap between body and jaw (mm)
JAW_TOP_CLR_Z = 0.20          # Vertical clearance between jaw top and body pocket ceiling (mm)

# --- #6-32 SAE Machine Screw & Hex Nut Hardware ---
# Standard #6 major dia = 3.505 mm (0.138"); #6-32 hex nut WAF = 7.938 mm (5/16"), thick = 2.78 mm
BOLT_POSITIONS_Y = (-15.0, 15.0)  # 30.0 mm spacing (engages Picatinny slots 1 & 4)
BOLT_Z = -0.95                # Clears 3.00 mm slot floor (screw bottom at -2.70 mm)
BOLT_HOLE_DIA = 3.90          # FDM clearance hole for #6 screw (mm)
BOLT_CBORE_DIA = 7.80         # Fits #6 pan head (6.86 mm), button head, or SHCS (5.74 mm)
BOLT_CBORE_DEPTH = 3.50       # Counterbore depth from outer jaw face (mm)
NUT_WAF = 8.20                # Snug hex nut trap width across flats (mm)
NUT_SLOT_THICK = 3.30         # Axial slot width for 2.78 mm thick #6-32 hex nut (mm)
NUT_SEAT_X = -14.50           # Load-bearing seating face (3.70 mm wall outside left rail peak)
SCREW_TIP_BORE_DIA = 4.20     # Blind clearance bore behind nut
SCREW_TIP_BORE_END_X = -19.50 # Closed blind clearance for 1-1/4" (31.75 mm) #6-32 screw (2.0 mm wall)

# --- Mount Clamp Body & Integral Recoil Lugs ---
MOUNT_LENGTH_Y = 44.0         # Spans 4 Picatinny slots (-15, -5, +5, +15)
MOUNT_TOP_Z = 12.20           # Flat top face (bed face when printed upside down)
MOUNT_BOTTOM_Z = -5.80        # Bottom of handle & left jaw (18.0 mm tall; fully recesses #6 hex nut)
MOUNT_LEFT_FLANK_X = -21.50   # Solid flank wall behind #6-32 nut traps (2.0 mm behind blind bore)
MOUNT_RIGHT_OUTER_X = 17.5    # Outer right face of top bridge & clamping jaw
BODY_RIGHT_STEP_X = 8.20      # Inner vertical wall of right jaw pocket
JAW_POCKET_CEIL_Z = 5.20      # Ceiling of right jaw pocket (7.0 mm top bridge above jaw)
JAW_TOP_Z = JAW_POCKET_CEIL_Z - JAW_TOP_CLR_Z  # +5.00 mm
JAW_BOTTOM_Z = -7.00          # Leaves >= 1.65 mm solid wall below teardrop counterbore
JAW_INNER_LIP_Z = -5.80       # Matches body bottom for sturdy >1.2 mm jaw tip wall

LUG_POSITIONS_Y = (-5.0, 5.0) # Two integral solid recoil lugs in inner Picatinny slots
LUG_WIDTH_Y = 4.60            # Clears 5.23 mm slot with 0.315 mm per side
LUG_DEPTH_Z = 2.30            # Clears 3.00 mm slot floor by 0.70 mm
LUG_WIDTH_X = 15.20           # Width across rail top flat

# --- Extra-Large Horizontal Charging Handle (-X Left Side) ---
HANDLE_ROOT_X = -20.5         # Handle sweep origin X
HANDLE_LENGTH_S = 46.0        # Swept length (tip at X ~ -78 mm -> ~67 mm past rail / ~57 mm grip)
HANDLE_SWEEP_DEG = 8.0        # Slight rearward sweep toward shooter (-Y) for wrist ergonomics
HANDLE_BAR_WIDTH_Y = 18.0     # Contoured grip bar front-to-back thickness (mm)
HANDLE_END_KNOB_R = 12.0      # Flared outer end-stop radius (24 mm wide palm/pinky stop)
HANDLE_END_KNOB_FWD = 1.5     # Slight forward hook at outer tip for secure pull
HANDLE_TOP_CHAMFER = 1.8      # 45° bed-side chamfer (prints cleanly with zero overhang droop)
HANDLE_BOT_FILLET = 3.5       # Generous print-top ergonomic palm fillet

OUT_DIR = Path("/home/pollen/drawings/xshot")


# =============================================================================
# 2. HELPER BUILDERS
# =============================================================================

def _make_truncated_teardrop_profile(radius: float, apex_extra: float = 0.45):
    """
    2D teardrop sketch on YZ plane centered at (0, 0), pointing toward -Z
    (which becomes +Z UPWARD when parts are flipped upside-down for printing).
    Truncated slightly at the peak so horizontal holes print cleanly without
    unnecessarily encroaching on thin bottom walls.
    """
    r = radius
    # Tangent points at 45° below horizontal (in -Z): y = ±r/sqrt(2), z = -r/sqrt(2)
    s = r / math.sqrt(2.0)
    # Full 45° apex would be at z = -r * sqrt(2); truncate at -(r + apex_extra)
    z_peak = -(r + min(apex_extra, r * (math.sqrt(2.0) - 1.0)))
    # Horizontal half-width at z_peak along the 45° tangent lines:
    # Line equation: z = -r*sqrt(2) + |y| => |y| = z_peak + r*sqrt(2)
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
    radius: float, x_start: float, x_end: float, y_pos: float, z_pos: float, apex_extra: float = 0.45
):
    """Extrude a horizontal teardrop hole cutter along X from x_start to x_end."""
    x_min, x_max = min(x_start, x_end), max(x_start, x_end)
    length = x_max - x_min
    sk = _make_truncated_teardrop_profile(radius, apex_extra=apex_extra)
    # Plane.YZ normal is +X, local X is +Y, local Y is +Z
    face = sk.moved(Location((x_min, y_pos, z_pos)))
    return extrude(face, amount=length)


def _make_captive_hex_nut_cutter(y_pos: float, z_pos: float, x_seat: float, slot_thick: float):
    """
    Downward-opening (-Z) captive #6-32 hex nut pocket.
    When printed upside down, this slot opens straight UPWARD (zero overhangs).
    Upper 120° V-roof seats two hex flats cleanly to center the nut at z_pos.
    """
    half_waf = NUT_WAF / 2.0
    z_corner = half_waf * math.tan(math.radians(30.0))  # ~2.367 mm above bolt center
    z_apex = half_waf / math.cos(math.radians(30.0))    # ~4.734 mm above bolt center
    z_exit = MOUNT_BOTTOM_Z - 2.0                       # Exits cleanly out the bottom face

    with BuildSketch(Plane.YZ) as sk:
        Polygon(
            (-half_waf, z_exit - z_pos),
            (-half_waf, z_corner),
            (0.0, z_apex),
            (half_waf, z_corner),
            (half_waf, z_exit - z_pos),
            align=None,
        )
    # Extrude from x_seat - slot_thick to x_seat along +X
    face = sk.sketch.moved(Location((x_seat - slot_thick, y_pos, z_pos)))
    return extrude(face, amount=slot_thick)


def _make_rail_and_jaw_pocket_cutter(length_y: float):
    """
    XZ profile cutter subtracted from main body to form:
      1. Left fixed Picatinny dovetail hook (with exact RAIL_FIT_CLR_X clearance)
      2. Flat rail top bearing surface (Z = 0)
      3. Stepped right-side pocket housing the removable clamping jaw
    """
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0

    # Left fixed dovetail coordinates (exact offset outward by RAIL_FIT_CLR_X)
    # Use a 44.0° lower bevel (strictly self-supporting <45° when printed upside down)
    # ending in a sturdy 0.7 mm vertical flat down to MOUNT_BOTTOM_Z (-5.80 mm)
    x_top_l = -(half_top + RAIL_FIT_CLR_X)
    x_peak_l = -(half_peak + RAIL_FIT_CLR_X)
    z_peak = -RAIL_BEVEL_H
    z_bot = MOUNT_BOTTOM_Z
    z_lower_end = z_bot + 0.70  # -5.10 mm
    dz_lower = (z_peak - 0.15) - z_lower_end  # 2.18 mm
    x_neck_l = x_peak_l + dz_lower * math.tan(math.radians(44.0))

    # Small corner relief at peak (-0.15 mm outward, ±0.15 mm in Z) so molded rail peaks never bind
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
    # Plane.XZ normal is -Y; move to +half_len and extrude along -Y
    half_ext = length_y / 2.0 + 3.0
    face = sk.sketch.moved(Location((0.0, half_ext, 0.0)))
    return extrude(face, amount=2.0 * half_ext)


# =============================================================================
# 3. BUILD MAIN CHARGING HANDLE BODY
# =============================================================================

def build_main_handle_body():
    """Build the extra-large left-side charging handle + Picatinny clamp body."""
    theta = math.radians(HANDLE_SWEEP_DEG)
    ux, uy = -math.cos(theta), -math.sin(theta)  # Outward along swept handle
    nx, ny = -math.sin(theta), math.cos(theta)   # Forward-normal (+Y-ish) to handle

    def grip_pt(s: float, w: float):
        return (HANDLE_ROOT_X + s * ux + w * nx, s * uy + w * ny)

    half_bar = HANDLE_BAR_WIDTH_Y / 2.0
    knob_cx, knob_cy = grip_pt(HANDLE_LENGTH_S, HANDLE_END_KNOB_FWD)

    # --- 3.1 Base 2D XY Footprint (Mount + Reinforced Root + Swept Grip + End Knob) ---
    with BuildSketch(Plane.XY) as sk_plan:
        # Picatinny mount block
        mount_cx = (MOUNT_LEFT_FLANK_X + MOUNT_RIGHT_OUTER_X) / 2.0
        mount_w = MOUNT_RIGHT_OUTER_X - MOUNT_LEFT_FLANK_X
        with Locations((mount_cx, 0.0)):
            Rectangle(mount_w, MOUNT_LENGTH_Y)

        # Swept reinforced root gusset + straight grip bar (starts cleanly inside mount at X=-15)
        Polygon(
            (-15.0, 18.0),
            (-15.0, -18.0),
            (MOUNT_LEFT_FLANK_X, -18.0),
            grip_pt(12.0, -half_bar),
            grip_pt(HANDLE_LENGTH_S, -half_bar),
            grip_pt(HANDLE_LENGTH_S, half_bar),
            grip_pt(12.0, half_bar),
            (MOUNT_LEFT_FLANK_X, 18.0),
            align=None,
        )

        # Flared outer end-stop knob (completely encloses bar tip, zero grazing slivers)
        with Locations((knob_cx, knob_cy)):
            Circle(HANDLE_END_KNOB_R)

        # 3 ergonomic finger-indexing scallops along the front (+Y) pulling face
        # sc_r=6.5, sc_depth=1.1 -> chord=7.2 mm on 12.0 mm pitch -> 4.8 mm clean lands
        for s_sc in (15.0, 27.0, 39.0):
            sc_r = 6.5
            sc_depth = 1.1
            sx, sy = grip_pt(s_sc, half_bar + sc_r - sc_depth)
            with Locations((sx, sy)):
                Circle(sc_r, mode=Mode.SUBTRACT)

        # Fillet 2D plan corners cleanly by group
        verts = list(sk_plan.vertices())
        outer_right_verts = [v for v in verts if v.X > 15.0]
        flank_corners = [v for v in verts if -22.5 < v.X < -20.0 and abs(v.Y) > 20.5]
        root_gusset_verts = [v for v in verts if -35.0 < v.X < -20.5 and abs(v.Y) <= 20.0]
        knob_join_verts = [v for v in verts if v.X < -52.0]
        scallop_verts = [
            v for v in verts
            if v not in outer_right_verts
            and v not in flank_corners
            and v not in root_gusset_verts
            and v not in knob_join_verts
        ]
        if outer_right_verts:
            fillet(outer_right_verts, radius=2.5)
        if flank_corners:
            fillet(flank_corners, radius=2.0)
        if root_gusset_verts:
            fillet(root_gusset_verts, radius=3.0)
        if knob_join_verts:
            fillet(knob_join_verts, radius=4.0)
        if scallop_verts:
            fillet(scallop_verts, radius=1.6)

    # --- 3.2 Extrude Main Solid (Z = -5.0 to +13.0) ---
    base_solid = extrude(sk_plan.sketch.moved(Location((0, 0, MOUNT_BOTTOM_Z))), amount=MOUNT_TOP_Z - MOUNT_BOTTOM_Z)

    # Apply bed-side 45° chamfer on top face (Z = MOUNT_TOP_Z) BEFORE internal cuts
    # so handle & mount top edges have crisp zero-droop 45° bevels on the build plate
    top_edges = base_solid.edges().filter_by(lambda e: abs(e.center().Z - MOUNT_TOP_Z) < 0.05)
    base_solid = chamfer(top_edges, length=HANDLE_TOP_CHAMFER)

    # Apply generous ergonomic fillet ONLY on the handle's bottom edges (X < -22.0, Z = MOUNT_BOTTOM_Z)
    # leaving the mount's bottom rail edges crisp before cutting the Picatinny dovetail
    handle_bot_edges = base_solid.edges().filter_by(
        lambda e: abs(e.center().Z - MOUNT_BOTTOM_Z) < 0.05 and e.center().X < -22.0
    )
    if handle_bot_edges:
        base_solid = fillet(handle_bot_edges, radius=HANDLE_BOT_FILLET)

    # --- 3.3 Cut Picatinny Rail Groove & Right Clamping Jaw Pocket ---
    rail_cutter = _make_rail_and_jaw_pocket_cutter(MOUNT_LENGTH_Y)
    body = base_solid - rail_cutter

    # --- 3.4 Add Integral Solid Recoil Lugs (in inner two Picatinny slots) ---
    for y_lug in LUG_POSITIONS_Y:
        with BuildPart() as bp_lug:
            # Start at Z = +1.0 inside bridge down to Z = -LUG_DEPTH_Z for solid overlap
            lug_h = 1.0 + LUG_DEPTH_Z
            with Locations((0.0, y_lug, 1.0 - lug_h / 2.0)):
                Box(LUG_WIDTH_X, LUG_WIDTH_Y, lug_h)
            # Lead-in chamfer on bottom edges for effortless drop-in onto rail slots
            bot_e = bp_lug.edges().filter_by(
                lambda e: abs(e.center().Z - (-LUG_DEPTH_Z)) < 0.05
            )
            chamfer(bot_e, length=0.6)
        body = body + bp_lug.part

    # --- 3.5 Cut #6-32 Cross-Bolt Bores, Captive Hex Nut Traps & Blind Tip Bores ---
    for y_bolt in BOLT_POSITIONS_Y:
        # Cross-bolt clearance bore from right pocket into left nut seat
        bolt_hole = _make_bolt_teardrop_cutter(
            radius=BOLT_HOLE_DIA / 2.0,
            x_start=NUT_SEAT_X - 0.2,
            x_end=BODY_RIGHT_STEP_X + 2.0,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.45,
        )
        # Downward-opening captive #6-32 hex nut pocket
        nut_pocket = _make_captive_hex_nut_cutter(
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            x_seat=NUT_SEAT_X,
            slot_thick=NUT_SLOT_THICK,
        )
        # Blind screw-tip clearance bore behind nut (fits both 1-1/4" and 1-1/2" #6 screws)
        tip_bore = _make_bolt_teardrop_cutter(
            radius=SCREW_TIP_BORE_DIA / 2.0,
            x_start=SCREW_TIP_BORE_END_X,
            x_end=NUT_SEAT_X - NUT_SLOT_THICK + 0.2,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.45,
        )
        body = body - bolt_hole - nut_pocket - tip_bore

    # --- 3.6 Tactile Grip Chamfer / Subtle Longitudinal Sight Groove on Top Bridge ---
    # 42° V-channel (4.0 mm wide x 2.2 mm deep) along rail centerline (X=0) on top face:
    # strictly <45° self-supporting when printed upside down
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
# 4. BUILD REMOVABLE RIGHT CLAMPING JAW
# =============================================================================

def build_right_clamp_jaw(length_y: float = MOUNT_LENGTH_Y, bolt_ys=BOLT_POSITIONS_Y):
    """
    Build the removable right-side Picatinny clamping jaw.
    Tucks neatly under the main body's Z = +5.20 mm pocket ceiling (anti-canting ledge)
    and cinches across the 1.40 mm clamping gap via two #6-32 machine screws.
    """
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0

    x_inner_top = BODY_RIGHT_STEP_X + JAW_CLAMP_GAP_X  # +9.60 mm
    x_peak_r = half_peak + JAW_FIT_CLR_X               # +10.755 mm
    z_peak = -RAIL_BEVEL_H                             # -2.77 mm

    # Upper right rail bevel + JAW_FIT_CLR_X: X + Z = half_top + JAW_FIT_CLR_X
    z_upper_meet = (half_top + JAW_FIT_CLR_X) - x_inner_top  # ~ -1.615 mm

    # Peak corner relief
    x_relief = x_peak_r + 0.15

    # Lower right dovetail hook: exact 44.0° slope (strictly self-supporting <45° in print orientation)
    # terminating in a sturdy 0.70 mm vertical flat down to JAW_INNER_LIP_Z (-5.80 mm)
    z_jaw_lower_end = JAW_INNER_LIP_Z + 0.70  # -5.10 mm
    dz_jaw_lower = (z_peak - 0.15) - z_jaw_lower_end  # 2.18 mm
    x_inner_lip = x_peak_r - dz_jaw_lower * math.tan(math.radians(44.0))

    pts = [
        (x_inner_top, JAW_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, JAW_TOP_Z),
        (MOUNT_RIGHT_OUTER_X, JAW_BOTTOM_Z),
        (12.60, JAW_BOTTOM_Z),
        (11.40, JAW_INNER_LIP_Z),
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

    # Outer edge chamfers on right face for comfort and clean printability
    outer_vert = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(abs(e.center().Y) - length_y / 2.0) < 0.05
    )
    if outer_vert:
        jaw = chamfer(outer_vert, length=1.2)

    outer_bot = jaw.edges().filter_by(
        lambda e: abs(e.center().X - MOUNT_RIGHT_OUTER_X) < 0.05
        and abs(e.center().Z - JAW_BOTTOM_Z) < 0.05
    )
    if outer_bot:
        jaw = chamfer(outer_bot, length=1.2)

    # Cut #6-32 cross-bolt holes & counterbores (with truncated teardrop roofs for support-free printing)
    cbore_seat_x = MOUNT_RIGHT_OUTER_X - BOLT_CBORE_DEPTH  # +14.00 mm
    for y_bolt in bolt_ys:
        hole = _make_bolt_teardrop_cutter(
            radius=BOLT_HOLE_DIA / 2.0,
            x_start=x_inner_lip - 2.0,
            x_end=MOUNT_RIGHT_OUTER_X + 2.0,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.45,
        )
        cbore = _make_bolt_teardrop_cutter(
            radius=BOLT_CBORE_DIA / 2.0,
            x_start=cbore_seat_x,
            x_end=MOUNT_RIGHT_OUTER_X + 2.0,
            y_pos=y_bolt,
            z_pos=BOLT_Z,
            apex_extra=0.55,
        )
        jaw = jaw - hole - cbore

    jaw.label = "right_clamp_jaw"
    jaw.color = Color(0.92, 0.36, 0.10)  # X-Shot Pro accent orange
    return jaw


# =============================================================================
# 5. REFERENCE VISUALIZATION HARDWARE (Not printed — for assembly verification)
# =============================================================================

def build_reference_picatinny_rail(length_y: float = 54.0):
    """Reference MIL-STD-1913 Picatinny rail stub (5 slots) for fit visualization."""
    half_top = RAIL_WIDTH_TOP / 2.0
    half_peak = RAIL_WIDTH_PEAK / 2.0
    z_peak = -RAIL_BEVEL_H
    z_neck_top = -2.0 * RAIL_BEVEL_H
    z_base = z_neck_top - RAIL_NECK_H

    pts = [
        (-half_top, 0.0),
        (half_top, 0.0),
        (half_peak, z_peak),
        (half_top, z_neck_top),
        (half_top, z_base),
        (-half_top, z_base),
        (-half_top, z_neck_top),
        (-half_peak, z_peak),
    ]
    with BuildSketch(Plane.XZ) as sk:
        Polygon(*pts, align=None)
    rail = extrude(sk.sketch.moved(Location((0.0, length_y / 2.0, 0.0))), amount=length_y)

    # Cut standard transverse recoil slots at Y = -25, -15, -5, +5, +15, +25
    for y_slot in (-25.0, -15.0, -5.0, 5.0, 15.0, 25.0):
        if abs(y_slot) < length_y / 2.0:
            slot_box = Box(RAIL_WIDTH_PEAK + 4.0, RAIL_SLOT_WIDTH, RAIL_SLOT_DEPTH + 1.0).moved(
                Location((0.0, y_slot, -(RAIL_SLOT_DEPTH - 1.0) / 2.0))
            )
            rail = rail - slot_box

    rail.label = "ref_picatinny_rail"
    rail.color = Color(0.45, 0.48, 0.52)
    return rail


def build_reference_no6_hardware():
    """Reference 2x #6-32 x 1-1/4" pan-head screws + 2x #6-32 hex nuts."""
    parts = []
    cbore_seat_x = MOUNT_RIGHT_OUTER_X - BOLT_CBORE_DEPTH  # +14.00 mm
    screw_len = 31.75  # 1-1/4 inch
    screw_dia = 3.505  # #6 nominal major dia
    head_dia = 6.80    # #6 pan head
    head_h = 2.40
    nut_waf_nom = 7.94 # 5/16"
    nut_thick_nom = 2.78

    for idx, y_bolt in enumerate(BOLT_POSITIONS_Y, start=1):
        # Pan-head screw entering from +X
        with BuildPart() as bp_scr:
            # Shank from cbore_seat_x toward -X
            with Locations(Location((cbore_seat_x - screw_len / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=screw_dia / 2.0, height=screw_len)
            # Head from cbore_seat_x toward +X
            with Locations(Location((cbore_seat_x + head_h / 2.0, y_bolt, BOLT_Z), (0, 90, 0))):
                Cylinder(radius=head_dia / 2.0, height=head_h)
        scr = bp_scr.part
        scr.label = f"ref_no6_screw_{idx}"
        scr.color = Color(0.75, 0.78, 0.82)
        parts.append(scr)

        # Hex nut seated flush against NUT_SEAT_X
        with BuildSketch(Plane.YZ) as sk_nut:
            # Vertex at top/bottom so vertical flats align with Y = ±nut_waf_nom/2
            RegularPolygon(radius=(nut_waf_nom / 2.0) / math.cos(math.radians(30.0)), side_count=6, rotation=30)
            Circle(radius=screw_dia / 2.0, mode=Mode.SUBTRACT)
        nut = extrude(
            sk_nut.sketch.moved(Location((NUT_SEAT_X - nut_thick_nom, y_bolt, BOLT_Z))),
            amount=nut_thick_nom,
        )
        nut.label = f"ref_no6_nut_{idx}"
        nut.color = Color(0.68, 0.71, 0.76)
        parts.append(nut)

    return parts


# =============================================================================
# 6. QUICK 20 MM RAIL FIT-TEST GAUGE (Exact same interface, ~15 min PLA print)
# =============================================================================

def build_rail_test_gauge():
    """
    20 mm long compact fit-test slice (1x #6-32 bolt slot at Y=-5 + 1x recoil lug at Y=+5).
    Tests exact Fury X rail width, 10 mm slot pitch, and #6-32 screw/nut fit before printing
    the full 60 mm charging handle.
    """
    gauge_len_y = 20.0
    gauge_bolt_y = -5.0
    gauge_lug_y = 5.0

    # Simple rectangular test block with exact same mount cross-section (no 60 mm handle)
    with BuildSketch(Plane.XY) as sk_g:
        cx = (MOUNT_LEFT_FLANK_X + MOUNT_RIGHT_OUTER_X) / 2.0
        w = MOUNT_RIGHT_OUTER_X - MOUNT_LEFT_FLANK_X
        with Locations((cx, 0.0)):
            Rectangle(w, gauge_len_y)
        fillet(sk_g.vertices(), radius=2.0)

    g_base = extrude(sk_g.sketch.moved(Location((0, 0, MOUNT_BOTTOM_Z))), amount=MOUNT_TOP_Z - MOUNT_BOTTOM_Z)
    top_e = g_base.edges().filter_by(lambda e: abs(e.center().Z - MOUNT_TOP_Z) < 0.05)
    g_base = chamfer(top_e, length=1.5)

    g_body = g_base - _make_rail_and_jaw_pocket_cutter(gauge_len_y)

    # Single integral recoil lug at Y = +5.0
    with BuildPart() as bp_lug:
        lug_h = 1.0 + LUG_DEPTH_Z
        with Locations((0.0, gauge_lug_y, 1.0 - lug_h / 2.0)):
            Box(LUG_WIDTH_X, LUG_WIDTH_Y, lug_h)
        bot_e = bp_lug.edges().filter_by(lambda e: abs(e.center().Z - (-LUG_DEPTH_Z)) < 0.05)
        chamfer(bot_e, length=0.6)
    g_body = g_body + bp_lug.part

    # Single #6-32 cross-bolt + captive hex nut trap at Y = -5.0
    bolt_hole = _make_bolt_teardrop_cutter(
        radius=BOLT_HOLE_DIA / 2.0,
        x_start=NUT_SEAT_X - 0.2,
        x_end=BODY_RIGHT_STEP_X + 2.0,
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        apex_extra=0.45,
    )
    nut_pocket = _make_captive_hex_nut_cutter(
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        x_seat=NUT_SEAT_X,
        slot_thick=NUT_SLOT_THICK,
    )
    # Through-clearance hole exiting left side of gauge so any screw length works for fit testing
    tip_bore = _make_bolt_teardrop_cutter(
        radius=SCREW_TIP_BORE_DIA / 2.0,
        x_start=MOUNT_LEFT_FLANK_X - 2.0,
        x_end=NUT_SEAT_X - NUT_SLOT_THICK + 0.2,
        y_pos=gauge_bolt_y,
        z_pos=BOLT_Z,
        apex_extra=0.45,
    )
    g_body = g_body - bolt_hole - nut_pocket - tip_bore
    g_body.label = "test_gauge_body"
    g_body.color = Color(0.18, 0.20, 0.24)

    g_jaw = build_right_clamp_jaw(length_y=gauge_len_y, bolt_ys=(gauge_bolt_y,))
    g_jaw.label = "test_gauge_jaw"
    return g_body, g_jaw


def orient_for_print(part, flat_top_z: float):
    """
    Flip part 180° around X so its flat top face (Z = flat_top_z) rests on Z = 0
    for 100% support-free FDM printing.
    """
    flipped = part.moved(Rot(180, 0, 0))
    bb = flipped.bounding_box()
    return flipped.moved(Location((0.0, 0.0, -bb.min.Z)))


# =============================================================================
# 7. GENERATE, ASSERT & EXPORT ALL DELIVERABLES
# =============================================================================

OUT_DIR.mkdir(parents=True, exist_ok=True)

main_body = build_main_handle_body()
clamp_jaw = build_right_clamp_jaw()
ref_rail = build_reference_picatinny_rail()
ref_hw = build_reference_no6_hardware()

gauge_body, gauge_jaw = build_rail_test_gauge()

# --- Sanity assertions on real B-Rep geometry ---
bb_body = main_body.bounding_box()
bb_jaw = clamp_jaw.bounding_box()
assert bb_body.min.X < -70.0, f"Handle stick-out too short: min X = {bb_body.min.X:.2f}"
assert abs((bb_body.max.Z - bb_body.min.Z) - 18.0) < 0.05, "Handle height must be 18.0 mm"
assert abs((bb_body.max.Y - bb_body.min.Y) - MOUNT_LENGTH_Y) < 0.05, "Mount length mismatch"
assert bb_jaw.max.Z < JAW_POCKET_CEIL_Z - 0.15, "Jaw vertical clearance violated"

# --- Export Print-Ready Parts (oriented flat on Z = 0, support-free) ---
body_print = orient_for_print(main_body, MOUNT_TOP_Z)
body_print.label = "fury_x_handle_body_print"
jaw_print = orient_for_print(clamp_jaw, JAW_TOP_Z)
jaw_print.label = "fury_x_clamp_jaw_print"

export_step(body_print, str(OUT_DIR / "fury_x_handle_body_print.step"))
export_stl(body_print, str(OUT_DIR / "fury_x_handle_body_print.stl"), tolerance=0.02, angular_tolerance=0.08)

export_step(jaw_print, str(OUT_DIR / "fury_x_clamp_jaw_print.step"))
export_stl(jaw_print, str(OUT_DIR / "fury_x_clamp_jaw_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# Export Print-Ready Test-Fit Rail Gauge (both pieces side-by-side on build plate + individual files)
g_body_print = orient_for_print(gauge_body, MOUNT_TOP_Z)
g_body_print.label = "fury_x_rail_gauge_body_print"
g_jaw_print = orient_for_print(gauge_jaw, JAW_TOP_Z)
g_jaw_print.label = "fury_x_rail_gauge_jaw_print"

export_step(g_body_print, str(OUT_DIR / "fury_x_rail_gauge_body_print.step"))
export_stl(g_body_print, str(OUT_DIR / "fury_x_rail_gauge_body_print.stl"), tolerance=0.02, angular_tolerance=0.08)

export_step(g_jaw_print, str(OUT_DIR / "fury_x_rail_gauge_jaw_print.step"))
export_stl(g_jaw_print, str(OUT_DIR / "fury_x_rail_gauge_jaw_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# Combined build-plate layout for the 2-piece test gauge (spaced 8 mm apart on Z=0)
g_jaw_plate = g_jaw_print.moved(Location((24.0, 0.0, 0.0)))
gauge_plate = Compound(children=[g_body_print, g_jaw_plate], label="fury_x_rail_gauge_plate")
export_stl(gauge_plate, str(OUT_DIR / "fury_x_rail_gauge_plate_print.stl"), tolerance=0.02, angular_tolerance=0.08)

# --- Return Full Assembly (with reference Picatinny rail + #6-32 hardware) for inspection ---
assembly = Compound(
    children=[main_body, clamp_jaw, ref_rail, *ref_hw],
    label="fury_x_charging_handle_assembly",
)
result = assembly
