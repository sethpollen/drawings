// OGRE Combat Results Table (CRT) Die — PLA FDM (0.4 mm nozzle, support-free)
//
// Design concept:
//   Each face shows ONLY the attack odds (as a simplified number) that produce a "D" result.
//   - Lower odds than shown -> NE (No Effect)
//   - Odds shown on face    -> D  (Disabled / reduce 1 infantry squad)
//   - Higher odds than shown -> X (Destroyed)
//   - Face "X" (roll of 6)  -> X  on ALL legal odds (1/2 and up)
//
//   Because <1/2 is auto-NE and 5+ is auto-X, this encodes the entire
//   OGRE 6th Edition CRT with minimal ink:
//     Roll 1: 3, 4
//     Roll 2: 2, 3
//     Roll 3: 1, 2
//     Roll 4: 1
//     Roll 5: 1/2
//     Roll 6: X
//
//   Opposite faces are paired by engraving area for uniform mass balance:
//     Bottom (-Z): 1     <->  Top (+Z):   X
//     Front  (-Y): 3, 4  <->  Back (+Y):  2, 3
//     Right  (+X): 1, 2  <->  Left (-X):  1/2
//
// Print recommendation:
//   - Yellow PLA (matches Yellow Combat-Disabled disks) with optional black acrylic paint-fill wipe
//   - 100% infill (or 5+ walls with uniform gyroid/concentric infill) for fair balance
//   - 0.16-0.20 mm layer height, no supports needed (all bottom chamfers >= 45 deg)

// --- Tunable Parameters (mm) ---
DIE_SIZE      = 20.0;  // Flat-to-flat cube dimension (try 18.0-22.0)
EDGE_CHAMFER  = 1.5;   // 45-deg edge bevel -> 17.0 x 17.0 mm flat face on all 6 sides
ENGRAVE_DEPTH = 0.6;   // Recessed text depth (3 layers at 0.20 mm; clean & paint-fillable)
FONT_NAME     = "Roboto:style=Black";

// Typography sizing (scales proportionally with DIE_SIZE)
SCALE_F       = DIE_SIZE / 20.0;
PAIR_SZ       = 7.8 * SCALE_F;   // Bold font height for "3,4", "2,3", "1,2"
FRAC_SZ       = 7.6 * SCALE_F;   // Bold font height for "1/2"
SINGLE_SZ     = 12.2 * SCALE_F;  // Giant bold "1" on Roll-4 face
X_SIZE        = 12.4 * SCALE_F;  // Giant bold "X" on Roll-6 face

// --- Chamfered Cube Body (centered at origin) ---
// Convex hull of the 24 flat-face square corners gives exact 45-deg edge bevels
// and clean equilateral triangular corner facets (35.3-deg overhang from vertical).
module chamfered_cube(size = DIE_SIZE, c = EDGE_CHAMFER) {
    eps = 0.001;
    h = size / 2 - eps / 2;
    f = size / 2 - c - eps / 2;
    hull() {
        for (sx = [-1, 1], sy = [-1, 1], sz = [-1, 1]) {
            translate([sx * f, sy * f, sz * h]) cube(eps, center = true);
            translate([sx * f, sy * h, sz * f]) cube(eps, center = true);
            translate([sx * h, sy * f, sz * f]) cube(eps, center = true);
        }
    }
}

// --- 2D Face Artwork Modules ---
module text_face_2d(str, sz, sp = 0.96) {
    text(str, size = sz, font = FONT_NAME,
         halign = "center", valign = "center", spacing = sp, $fn = 32);
}

module x_face_2d() {
    // Crisp geometric bold X matching the chamfered industrial style
    arm_len = X_SIZE * 1.24;
    arm_w   = 3.1 * SCALE_F;
    union() {
        rotate([0, 0,  45]) square([arm_len, arm_w], center = true);
        rotate([0, 0, -45]) square([arm_len, arm_w], center = true);
    }
}

// Extrude 2D artwork inward from a face located at z = +DIE_SIZE/2
module face_cutout(depth = ENGRAVE_DEPTH) {
    h = DIE_SIZE / 2;
    translate([0, 0, h - depth])
        linear_extrude(height = depth + 0.25)
            children();
}

// All 6 face cutouts (centered at origin)
module crt_die_cutouts() {
    // Top (+Z): Roll 6 -> X (all odds destroy)
    face_cutout() x_face_2d();

    // Bottom (-Z): Roll 4 -> 1
    rotate([180, 0, 0])
        face_cutout() text_face_2d("1", SINGLE_SZ);

    // Front (-Y): Roll 1 -> 3,4
    rotate([90, 0, 0])
        face_cutout() text_face_2d("3,4", PAIR_SZ, sp = 0.96);

    // Back (+Y): Roll 2 -> 2,3
    rotate([90, 0, 180])
        face_cutout() text_face_2d("2,3", PAIR_SZ, sp = 0.96);

    // Right (+X): Roll 3 -> 1,2
    rotate([90, 0, 90])
        face_cutout() text_face_2d("1,2", PAIR_SZ, sp = 0.96);

    // Left (-X): Roll 5 -> 1/2
    rotate([90, 0, -90])
        face_cutout() text_face_2d("1/2", FRAC_SZ, sp = 0.92);
}

// --- Complete CRT Die (centered at origin) ---
module crt_die_centered() {
    difference() {
        chamfered_cube(DIE_SIZE, EDGE_CHAMFER);
        crt_die_cutouts();
    }
}

// Bed-seated CRT die (flat on z = 0)
module crt_die() {
    translate([0, 0, DIE_SIZE / 2])
        crt_die_centered();
}

crt_die();
