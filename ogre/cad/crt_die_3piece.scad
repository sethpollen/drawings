// OGRE Combat Results Table (CRT) Die — 3-Piece Single-Extruder Dual-Color Design
// Target: 0.4 mm FDM nozzle, 0.20 mm layer height, 100% support-free PLA
//
// Architecture:
//   1. CORE (Dark PLA, 100% infill): Solid symmetric chamfered cube (17.70 mm)
//      - Provides ~70% of total die weight for a hefty feel and natural balance
//      - Shows cleanly through the outer shell's through-cut numerals
//   2. SHELL A (Light/Yellow PLA): 3-face corner cup (X, 3,4, 1,2)
//      - Prints flat on its X face (z = 0) with 3,4 and 1,2 standing vertically
//   3. SHELL B (Light/Yellow PLA): Opposite 3-face corner cup (1, 2,3, 1/2)
//      - Prints flat on its 1 face (z = 0) with 2,3 and 1/2 standing vertically
//
// Key Engineering Details:
//   - Diagonal 3-face split hides the glue seam along 6 of the 12 chamfered edges
//     (never crossing a face or numeral) and meets at a blunt 90-deg, 1.0 mm-thick edge.
//   - All 6 seam chamfers run parallel to the (+1, -1, +1) corner diagonal, so both
//     shells slip smoothly onto the dark core with zero binding (0.15 mm clearance/side).
//   - Open-top "4" eliminates the only stencil island across all six faces.
//
// Export individual STLs via OpenSCAD `-D 'PART="core"'`, `"shell_a"`, `"shell_b"`:
PART = "assembled"; // "core" | "shell_a" | "shell_b" | "assembled" | "exploded" | "print_plate"

// --- Tunable Parameters (mm) ---
DIE_SIZE     = 20.0;  // Final assembled flat-to-flat dimension
EDGE_CHAMFER = 1.5;   // 45-deg exterior edge bevel -> 17.0 x 17.0 mm flat faces
SHELL_T      = 1.0;   // Uniform outer shell wall thickness (all faces & chamfers)
FIT_CLEAR    = 0.15;  // Per-side glue clearance between dark core and inner shell
FONT_NAME    = "Roboto:style=Black";

// Derived uniform-offset cavity & core dimensions
// Shifting a 45-deg bevel inward by `t` changes the chamfer parameter by -t*(2 - sqrt(2))
CAVITY_SIZE    = DIE_SIZE - 2 * SHELL_T;                             // 18.00 mm
CAVITY_CHAMFER = EDGE_CHAMFER - SHELL_T * (2 - sqrt(2));             // 0.914 mm
CORE_SIZE      = CAVITY_SIZE - 2 * FIT_CLEAR;                        // 17.70 mm
CORE_CHAMFER   = CAVITY_CHAMFER - FIT_CLEAR * (2 - sqrt(2));         // 0.826 mm

// Typography sizing (scales proportionally with DIE_SIZE)
SCALE_F    = DIE_SIZE / 20.0;
PAIR_SZ    = 7.8 * SCALE_F;   // Bold font height for "3,4", "2,3", "1,2"
FRAC_SZ    = 7.6 * SCALE_F;   // Bold font height for "1/2"
SINGLE_SZ  = 12.2 * SCALE_F;  // Giant bold "1" on Roll-4 face
X_SIZE     = 12.4 * SCALE_F;  // Giant bold "X" on Roll-6 face

// --- Chamfered Cube Body (centered at origin, exact dimensions) ---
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

// --- 2D Face Artwork Modules (100% Island-Free!) ---
module text_face_2d(str, sz, sp = 0.96) {
    text(str, size = sz, font = FONT_NAME,
         halign = "center", valign = "center", spacing = sp, $fn = 32);
}

// Crisp geometric open-top "4" matched to Roboto Black's exact numeral height & stroke weight.
// Drawn sitting on baseline y = 0..cap_h so it aligns identically with text(..., valign="baseline").
module open_four_2d(h = PAIR_SZ) {
    cap_h = h * 0.99;                 // Matches OpenSCAD Roboto Black numeral height
    w     = cap_h * 0.74;             // Clean proportional width matching "3"
    sw    = cap_h * 0.235;            // Bold stroke width (~1.8 mm at 20 mm die size)
    bar_y = cap_h * 0.23;             // Crossbar bottom Y above baseline
    stem_right_inset = cap_h * 0.11;  // Crossbar extends slightly past right stem

    union() {
        // Left vertical leg (open at top -> zero stencil island!)
        translate([-w / 2, bar_y])
            square([sw, cap_h - bar_y]);
        // Horizontal crossbar
        translate([-w / 2, bar_y])
            square([w, sw]);
        // Full-height right vertical stem
        translate([w / 2 - stem_right_inset - sw, 0])
            square([sw, cap_h]);
    }
}

// Roll 1 face ("3,4") with baseline-aligned island-free open-top "4"
module face_3_4_2d() {
    // Center numerals vertically (comma descender hangs cleanly below baseline like on 2,3 / 1,2)
    y_base  = -PAIR_SZ * 0.44;
    x_shift = -0.30 * SCALE_F;
    translate([x_shift - 2.65 * SCALE_F, y_base])
        text("3,", size = PAIR_SZ, font = FONT_NAME,
             halign = "center", valign = "baseline", spacing = 0.94, $fn = 32);
    translate([x_shift + 3.95 * SCALE_F, y_base])
        open_four_2d(PAIR_SZ);
}

module x_face_2d() {
    arm_len = X_SIZE * 1.24;
    arm_w   = 3.1 * SCALE_F;
    union() {
        rotate([0, 0,  45]) square([arm_len, arm_w], center = true);
        rotate([0, 0, -45]) square([arm_len, arm_w], center = true);
    }
}

// Through-cut extrusion punching completely through the SHELL_T wall from z = +DIE_SIZE/2
module through_cutout() {
    h = DIE_SIZE / 2;
    translate([0, 0, h - SHELL_T - 0.6])
        linear_extrude(height = SHELL_T + 1.2)
            children();
}

// All 6 through-cut face stencils (centered at origin)
module all_face_cutouts() {
    // Top (+Z): Roll 6 -> X
    through_cutout() x_face_2d();

    // Bottom (-Z): Roll 4 -> 1
    rotate([180, 0, 0])
        through_cutout() text_face_2d("1", SINGLE_SZ);

    // Front (-Y): Roll 1 -> 3,4 (open-top 4)
    rotate([90, 0, 0])
        through_cutout() face_3_4_2d();

    // Back (+Y): Roll 2 -> 2,3
    rotate([90, 0, 180])
        through_cutout() text_face_2d("2,3", PAIR_SZ, sp = 0.96);

    // Right (+X): Roll 3 -> 1,2
    rotate([90, 0, 90])
        through_cutout() text_face_2d("1,2", PAIR_SZ, sp = 0.96);

    // Left (-X): Roll 5 -> 1/2
    rotate([90, 0, -90])
        through_cutout() text_face_2d("1/2", FRAC_SZ, sp = 0.92);
}

// --- Diagonal 3-Face Partition Masks ---
// Pyramid covering the +Z face sector (z >= |x| and z >= |y|)
module sector_pos_z(L = DIE_SIZE) {
    polyhedron(
        points = [
            [0, 0, 0],
            [-L, -L, L],
            [ L, -L, L],
            [ L,  L, L],
            [-L,  L, L]
        ],
        faces = [
            [0, 1, 2],
            [0, 2, 3],
            [0, 3, 4],
            [0, 4, 1],
            [1, 4, 3, 2]
        ]
    );
}

// Shell A sector: +Z (X), -Y (3,4), +X (1,2) meeting at corner (+1, -1, +1)
module sector_shell_a() {
    union() {
        sector_pos_z();                      // +Z
        rotate([90, 0, 0])  sector_pos_z();  // -Y
        rotate([0, 90, 0])  sector_pos_z();  // +X
    }
}

// Shell B sector: -Z (1), +Y (2,3), -X (1/2) meeting at corner (-1, +1, -1)
module sector_shell_b() {
    union() {
        rotate([180, 0, 0]) sector_pos_z();  // -Z
        rotate([-90, 0, 0]) sector_pos_z();  // +Y
        rotate([0, -90, 0]) sector_pos_z();  // -X
    }
}

// Complete hollow pierced outer shell (centered at origin)
module pierced_shell_full() {
    difference() {
        chamfered_cube(DIE_SIZE, EDGE_CHAMFER);
        chamfered_cube(CAVITY_SIZE, CAVITY_CHAMFER);
        all_face_cutouts();
    }
}

// --- Centered Assembly Modules ---
module core_centered() {
    chamfered_cube(CORE_SIZE, CORE_CHAMFER);
}

module shell_a_centered() {
    intersection() {
        pierced_shell_full();
        sector_shell_a();
    }
}

module shell_b_centered() {
    intersection() {
        pierced_shell_full();
        sector_shell_b();
    }
}

// --- Print-Oriented Modules (flat on z = 0, 100% support-free) ---
module core_print() {
    translate([0, 0, CORE_SIZE / 2])
        core_centered();
}

// Shell A printed flat on its +Z (X) face; 3,4 and 1,2 walls stand vertically
module shell_a_print() {
    translate([0, 0, DIE_SIZE / 2])
        rotate([180, 0, 0])
            shell_a_centered();
}

// Shell B printed flat on its -Z (1) face; 2,3 and 1/2 walls stand vertically
module shell_b_print() {
    translate([0, 0, DIE_SIZE / 2])
        shell_b_centered();
}

// --- Scene Dispatcher ---
if (PART == "core") {
    core_print();
} else if (PART == "shell_a") {
    shell_a_print();
} else if (PART == "shell_b") {
    shell_b_print();
} else if (PART == "assembled") {
    color([0.14, 0.14, 0.16]) core_centered();
    color([0.93, 0.75, 0.14]) shell_a_centered();
    color([0.93, 0.75, 0.14]) shell_b_centered();
} else if (PART == "exploded") {
    d = 7.5;
    color([0.14, 0.14, 0.16]) core_centered();
    translate([ d, -d,  d]) color([0.95, 0.78, 0.16]) shell_a_centered();
    translate([-d,  d, -d]) color([0.86, 0.68, 0.11]) shell_b_centered();
} else if (PART == "print_plate") {
    translate([-26, 0, 0]) color([0.95, 0.78, 0.16]) shell_a_print();
    translate([  0, 0, 0]) color([0.14, 0.14, 0.16]) core_print();
    translate([ 26, 0, 0]) color([0.95, 0.78, 0.16]) shell_b_print();
}
