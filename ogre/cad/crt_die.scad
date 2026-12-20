// OGRE Combat Results Table (CRT) Die — Minimalist Dot-Row Notation
// Encodes the official OGRE 6th Edition CRT directly on a single d6:
//   Each face (1-5) shows rows of dots for the odds that produce a "D" result;
//   better odds = "X", worse odds = "NE". Face 6 ("X") is X at all odds.
//   Every face is rotationally unambiguous without needing orientation bars.
//
// Face mapping (standard opposite pairs summing to 7):
//   Roll 1 (Top,   +Z): rows of 3 & 4 dots  (3-1 and 4-1 -> D; 5-1+ -> X; <=2-1 -> NE)
//   Roll 6 (Bot,   -Z): "X"                 (all legal odds 1-2+ -> X; open glyph on bed)
//   Roll 2 (Front, -Y): rows of 2 & 3 dots  (2-1 and 3-1 -> D; 4-1+ -> X; <=1-1 -> NE)
//   Roll 5 (Back,  +Y): 1/2 dot (semicircle)(1-2 -> D; 1-1+ -> X; <1-2 -> NE)
//   Roll 3 (Right, +X): rows of 1 & 2 dots  (1-1 and 2-1 -> D; 3-1+ -> X; <=1-2 -> NE)
//   Roll 4 (Left,  -X): 1 dot               (1-1 -> D; 2-1+ -> X; <=1-2 -> NE)
//
// Target process: PLA FDM, 0.4 mm nozzle, 0.16-0.20 mm layers, 90% infill (~6.2 g).
// Print single-piece with no supports ("X" face on bed); black paint infill in 1.0 mm debosses.
// All edges use 45-deg chamfers (and 54.7-deg corners) for clean support-free
// bed adhesion and smooth rolling. Flat-bottomed recesses give crisp paint edges.

// --- Primary Parametric Dimensions (mm) ---
DIE_SIZE      = 18.0;   // Flat-to-flat cube size (18 mm: chunky tabletop d6)
EDGE_CHAMFER  = 1.20;   // 45-deg edge bevel -> 15.6 x 15.6 mm flat face plateau
DEBOSS_DEPTH  = 1.00;   // Deep recess for crisp black paint infill

// --- Per-Face Enlarged Dot Sizing (fills each 15.6 mm flat face boldly) ---
// Roll 1 (3 & 4 dots, rotated 45 deg to use the full face diagonal):
//   4-dot row sits slightly below main diagonal, 3-dot row parallel above it
R34_DOT_D     = 3.30;   // r = 1.65 mm (+34% area vs horizontal 2.85 mm!)
R34_DOT_PITCH = 4.10;   // 0.80 mm solid wall between dots in same row
R34_ROW_PITCH = 5.20;   // 1.90 mm perp band (2.29 mm actual dot-to-dot gap across rows)
R34_S4_OFFSET = -1.60;  // Perpendicular offset of 4-dot row from main diagonal
R34_ANGLE     = 45;     // Diagonal orientation on the 15.6 x 15.6 mm flat face

// Roll 2 (2 & 3 dots): 3-dot row = 12.70 mm wide
R23_DOT_D     = 3.50;
R23_DOT_PITCH = 4.60;   // 1.10 mm wall between dots
R23_ROW_PITCH = 7.10;   // 3.60 mm open band between rows

// Roll 3 (1 & 2 dots): 2-dot row = 9.70 mm wide, 11.40 mm tall
R12_DOT_D     = 4.10;
R12_DOT_PITCH = 5.60;   // 1.50 mm wall between dots
R12_ROW_PITCH = 7.30;   // 3.20 mm open band between rows

// Roll 4 (1 dot) & Roll 5 (1/2 semicircle): matching large canonical unit diameter
SINGLE_DOT_D  = 7.20;   // 7.2 mm full circle ("1") and 7.2 x 3.6 mm semicircle ("1/2")

// --- Roll 6 ("X") Geometry ---
FONT_X        = "Noto Sans:style=Black";
X_SIZE        = 10.6;

// Preview mode: set PREVIEW_PAINT=true via -D for dark-recess inspection renders
PREVIEW_PAINT = false;

$fn = 56;

// --- Chamfered Cube Body (centered at origin) ---
// Convex hull of 3 orthogonal reduced boxes produces exact 45-deg edge chamfers
// and 54.7-deg corner facets, with exact (DIE_SIZE - 2*EDGE_CHAMFER)^2 flat faces.
module chamfered_die_body(s = DIE_SIZE, c = EDGE_CHAMFER) {
    f = s - 2 * c;
    hull() {
        cube([f, f, s], center = true);
        cube([f, s, f], center = true);
        cube([s, f, f], center = true);
    }
}

// --- 2D Face Glyphs ---
// Centered horizontal row of n dots
module dot_row(n, d, pitch) {
    for (i = [0 : n - 1]) {
        x = (i - (n - 1) / 2) * pitch;
        translate([x, 0])
            circle(d = d);
    }
}

// Two clearly separated rows of dots (upper row n_top, lower row n_bot)
module glyph_two_rows(n_top, n_bot, d, dot_pitch, row_pitch, bot_offset = undef) {
    y_bot = (bot_offset == undef) ? -row_pitch / 2 : bot_offset;
    y_top = y_bot + row_pitch;
    translate([0, y_top]) dot_row(n_top, d, dot_pitch);
    translate([0, y_bot]) dot_row(n_bot, d, dot_pitch);
}

// Single unit dot ("1" -> 1-1 odds)
module glyph_one_dot() {
    circle(d = SINGLE_DOT_D);
}

// Half unit dot ("1/2" -> 1-2 odds): crisp semicircle with flat chord at bottom
// (arch faces +Z during printing on the vertical side wall for self-supporting bridges)
module glyph_half_dot() {
    r = SINGLE_DOT_D / 2;
    // Visually center the semicircle's vertical bounding box (height = r) on y = 0
    translate([0, -r / 2])
        intersection() {
            circle(r = r);
            translate([-r - 0.1, 0])
                square([2 * r + 0.2, r + 0.1]);
        }
}

// Roll 6: All odds = X
module glyph_x() {
    text("X", size = X_SIZE, font = FONT_X, halign = "center", valign = "center");
}

// Extrude a 2D face glyph into a deboss cutter seated on the +Z face (z = DIE_SIZE/2)
module deboss_cutter_on_top() {
    eps = 0.25;
    translate([0, 0, DIE_SIZE / 2 - DEBOSS_DEPTH])
        linear_extrude(height = DEBOSS_DEPTH + eps, convexity = 6)
            children();
}

// Position all 6 face cutters onto the die (centered at origin)
module all_face_cutters() {
    // Roll 1 (+Z Top): diagonal rows of 3 & 4 dots (45 deg)
    deboss_cutter_on_top()
        rotate([0, 0, R34_ANGLE])
            glyph_two_rows(3, 4, R34_DOT_D, R34_DOT_PITCH, R34_ROW_PITCH, R34_S4_OFFSET);

    // Roll 6 (-Z Bottom, on build plate): "X"
    rotate([180, 0, 0])
        deboss_cutter_on_top() glyph_x();

    // Roll 2 (-Y Front): rows of 2 & 3 dots
    rotate([90, 0, 0])
        deboss_cutter_on_top()
            glyph_two_rows(2, 3, R23_DOT_D, R23_DOT_PITCH, R23_ROW_PITCH);

    // Roll 5 (+Y Back): 1/2 dot (semicircle, arch facing +Z)
    rotate([90, 0, 180])
        deboss_cutter_on_top() glyph_half_dot();

    // Roll 3 (+X Right): rows of 1 & 2 dots
    rotate([90, 0, 90])
        deboss_cutter_on_top()
            glyph_two_rows(1, 2, R12_DOT_D, R12_DOT_PITCH, R12_ROW_PITCH);

    // Roll 4 (-X Left): 1 dot
    rotate([90, 0, -90])
        deboss_cutter_on_top() glyph_one_dot();
}

// Final die resting flat on z = 0
module crt_die() {
    translate([0, 0, DIE_SIZE / 2]) {
        if (PREVIEW_PAINT) {
            color([0.92, 0.90, 0.85])
            difference() {
                chamfered_die_body();
                all_face_cutters();
            }
            // Thin dark paint coat on the floor of the deboss (keeps 3D recess visible)
            color([0.10, 0.11, 0.13])
            intersection() {
                chamfered_die_body(DIE_SIZE - 2 * DEBOSS_DEPTH + 0.16, EDGE_CHAMFER);
                all_face_cutters();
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
