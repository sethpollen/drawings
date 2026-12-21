// OGRE Combat Results Table (CRT) Die — Minimalist Dot-Row Notation (Rounded Pips)
// Encodes the official OGRE 6th Edition CRT directly on a single d6:
//   Each face (1-5) shows rows of rounded-profile dots for the odds that produce a "D";
//   better odds = "X", worse odds = "NE". Face 6 ("X") is X at all odds.
//   Every face is rotationally unambiguous without needing orientation bars.
//
// Face mapping (standard opposite pairs summing to 7; simple faces on Z, detailed on sides):
//   Roll 4 (Top,   +Z): 1 dot (rounded bowl)        (1-1 -> D; 2-1+ -> X; <=1-2 -> NE)
//   Roll 3 (Bot,   -Z): rows of 1 & 2 dots (on bed) (1-1, 2-1 -> D; 3-1+ -> X; <=1-2 -> NE)
//   Roll 1 (Front, -Y): rows of 3 & 4 dots (45 deg) (3-1, 4-1 -> D; 5-1+ -> X; <=2-1 -> NE)
//   Roll 6 (Back,  +Y): "X" (rounded trough)        (all legal odds 1-2+ -> X)
//   Roll 2 (Right, +X): rows of 2 & 3 dots          (2-1, 3-1 -> D; 4-1+ -> X; <=1-1 -> NE)
//   Roll 5 (Left,  -X): 1/2 dot (rounded semicircle)(1-2 -> D; 1-1+ -> X; <1-2 -> NE)
//
// Target process: PLA FDM, 0.4 mm nozzle, 0.16-0.20 mm layers, 3 walls, 96% infill (~4.6 g).
// Print single-piece with no supports (1-dot face on top, 1&2-dot face on bed, detailed
// faces printed cleanly on vertical side walls); black paint infill in rounded recesses.

// --- Primary Size & Uniform Aspect-Ratio Scale ---
DIE_SIZE      = 16.0;             // Final flat-to-flat cube size (standard 16 mm d6)
REF_SIZE      = 18.0;             // Reference proportion basis (all ratios preserved exactly)
DIE_SCALE     = DIE_SIZE / REF_SIZE; // 8/9 = 0.8889 uniform scale

// --- Proportioned Dimensions (in 18 mm reference units, scaled uniformly by DIE_SCALE) ---
EDGE_CHAMFER_ORIG = 1.20;
EDGE_CHAMFER      = EDGE_CHAMFER_ORIG * 0.60; // 40% narrower (0.72 ref -> 0.640 mm at 16 mm)
CORNER_CHAMFER_K  = 2 * EDGE_CHAMFER_ORIG;    // Unchanged corner depth (2.40 ref -> hexagonal corners!)
DEBOSS_DEPTH      = 1.60;                     // -> 1.422 mm center depth of rounded pips

// Roll 1 (3 & 4 dots, rotated 45 deg to use the full face diagonal):
R34_DOT_D     = 3.30;   // -> 2.933 mm dia (r = 1.467 mm)
R34_DEPTH     = 1.40;   // -> 1.244 mm pip depth on the dense 3 & 4 face
R34_DOT_PITCH = 4.10;   // -> 3.644 mm pitch (0.711 mm wall between dots)
R34_ROW_PITCH = 5.20;   // -> 4.622 mm perp row pitch
R34_S4_OFFSET = -1.60;  // Perpendicular offset of 4-dot row from main diagonal
R34_ANGLE     = 45;

// Roll 2 (2 & 3 dots):
R23_DOT_D     = 3.50;   // -> 3.111 mm dia (r = 1.556 mm)
R23_DOT_PITCH = 4.60;   // -> 4.089 mm pitch (0.978 mm wall)
R23_ROW_PITCH = 7.10;

// Roll 3 (1 & 2 dots):
R12_DOT_D     = 4.10;   // -> 3.644 mm dia (r = 1.822 mm)
R12_DOT_PITCH = 5.60;   // -> 4.978 mm pitch (1.333 mm wall)
R12_ROW_PITCH = 7.30;

// Roll 4 (1 dot) & Roll 5 (1/2 semicircle): matching large canonical unit diameter
SINGLE_DOT_D  = 7.20;   // -> 6.400 mm dia (r = 3.200 mm)

// Roll 6 ("X") Rounded-Trough Geometry:
X_HEIGHT      = 10.4;              // -> 9.244 mm tall
X_ARM_W       = 2.65;              // -> 2.356 mm stroke width
X_ARM_ANGLE   = 34.0;              // 56 deg from horizontal on vertical side wall -> self-supporting
X_DEPTH       = 1.25 / DIE_SCALE;  // -> exact 1.250 mm center trough depth at 16 mm scale

// Preview mode: set PREVIEW_PAINT=true via -D for dark-recess inspection renders
PREVIEW_PAINT = false;

$fn = 44;

// --- Chamfered Cube Body with Hexagonal Corner Chamfers (centered at origin, REF_SIZE units) ---
// Intersecting the 45-deg edge-chamfered cube (edge bevel = c_edge) with the exact regular
// octahedron |x|+|y|+|z| <= 1.5*s - k_corner keeps the deeper corner chamfer plane intact
// while narrowing the edge chamfers, yielding crisp 6-sided hexagonal corner facets.
module regular_octahedron(r) {
    hull() {
        cylinder(r1 = r, r2 = 0, h = r, $fn = 4);
        mirror([0, 0, 1]) cylinder(r1 = r, r2 = 0, h = r, $fn = 4);
    }
}

module chamfered_die_body(s = REF_SIZE, c_edge = EDGE_CHAMFER, k_corner = CORNER_CHAMFER_K) {
    f = s - 2 * c_edge;
    intersection() {
        hull() {
            cube([f, f, s], center = true);
            cube([f, s, f], center = true);
            cube([s, f, f], center = true);
        }
        regular_octahedron(1.5 * s - k_corner);
    }
}

// --- 3D Rounded-Profile Cutters (positioned on the +Z face, z = REF_SIZE/2) ---
module rounded_pip_cutter(d, depth = DEBOSS_DEPTH) {
    r = d / 2;
    eps = 0.02; // lifts sphere equator outside face to avoid coplanar CGAL slivers
    translate([0, 0, REF_SIZE / 2 + eps])
        scale([r, r, depth + eps])
            sphere(r = 1);
}

module dot_row_3d(n, d, pitch, depth = DEBOSS_DEPTH) {
    for (i = [0 : n - 1]) {
        x = (i - (n - 1) / 2) * pitch;
        translate([x, 0, 0])
            rounded_pip_cutter(d, depth);
    }
}

module cutter_two_rows(n_top, n_bot, d, dot_pitch, row_pitch, bot_offset = undef, depth = DEBOSS_DEPTH) {
    y_bot = (bot_offset == undef) ? -row_pitch / 2 : bot_offset;
    y_top = y_bot + row_pitch;
    translate([0, y_top, 0]) dot_row_3d(n_top, d, dot_pitch, depth);
    translate([0, y_bot, 0]) dot_row_3d(n_bot, d, dot_pitch, depth);
}

module cutter_one_dot() {
    rounded_pip_cutter(SINGLE_DOT_D);
}

module cutter_half_dot() {
    r = SINGLE_DOT_D / 2;
    // Visually center the semicircle's vertical bounding box (height = r) on y = 0
    translate([0, -r / 2, 0])
        intersection() {
            rounded_pip_cutter(SINGLE_DOT_D);
            translate([-r - 1, 0, REF_SIZE / 2 - DEBOSS_DEPTH - 1])
                cube([2 * r + 2, r + 1, 2 * DEBOSS_DEPTH + 3]);
        }
}

module cutter_x(depth = X_DEPTH) {
    eps = 0.02;
    arm_len = X_HEIGHT * 1.6;
    intersection() {
        union() {
            for (ang = [-X_ARM_ANGLE, X_ARM_ANGLE]) {
                translate([0, 0, REF_SIZE / 2 + eps])
                    rotate([0, 0, ang])
                        rotate([90, 0, 0])
                            scale([X_ARM_W / 2, depth + eps, 1])
                                cylinder(r = 1, h = arm_len, center = true);
            }
        }
        translate([0, 0, REF_SIZE / 2])
            cube([REF_SIZE, X_HEIGHT, 2 * depth + 2], center = true);
    }
}

// Position all 6 rounded face cutters onto the die (centered at origin)
// Opposite faces sum to 7: 4(+Z)/3(-Z), 1(-Y)/6(+Y), 2(+X)/5(-X)
module all_face_cutters() {
    // Roll 4 (+Z Top): single large rounded pip (cleanest top-layer print)
    cutter_one_dot();

    // Roll 3 (-Z Bottom, on build plate): 1 & 2 dots (3 big spaced pips, strong bed grip)
    rotate([180, 0, 0])
        cutter_two_rows(1, 2, R12_DOT_D, R12_DOT_PITCH, R12_ROW_PITCH);

    // Roll 1 (-Y Front side): diagonal rows of 3 & 4 rounded pips (45 deg)
    rotate([90, 0, 0])
        rotate([0, 0, R34_ANGLE])
            cutter_two_rows(3, 4, R34_DOT_D, R34_DOT_PITCH, R34_ROW_PITCH, R34_S4_OFFSET, R34_DEPTH);

    // Roll 6 (+Y Back side): rounded-trough "X" (steep 56-deg diagonal arms)
    rotate([90, 0, 180])
        cutter_x();

    // Roll 2 (+X Right side): rows of 2 & 3 rounded pips
    rotate([90, 0, 90])
        cutter_two_rows(2, 3, R23_DOT_D, R23_DOT_PITCH, R23_ROW_PITCH);

    // Roll 5 (-X Left side): rounded 1/2 dot (semicircle, arch facing +Z)
    rotate([90, 0, -90])
        cutter_half_dot();
}

// Final die scaled uniformly to DIE_SIZE (16 mm) and resting flat on z = 0
module crt_die() {
    translate([0, 0, DIE_SIZE / 2])
        scale(DIE_SCALE) {
            if (PREVIEW_PAINT) {
                difference() {
                    color([0.92, 0.90, 0.85]) chamfered_die_body();
                    color([0.14, 0.16, 0.19]) all_face_cutters();
                }
            } else {
                difference() {
                    chamfered_die_body();
                    all_face_cutters();
                }
            }
        }
}

crt_die();
