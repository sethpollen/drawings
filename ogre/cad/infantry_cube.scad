// Infantry Squad Token — Beveled 9 mm Cube with Recessed Faces
// Simple, stable tabletop infantry token (1 cube = 1 infantry squad).
// Target process: PLA FDM, 0.4 mm nozzle, 0.20 mm layers, support-free.

CUBE_SIZE    = 9.0;  // Flat-to-flat cube size (mm)
BEVEL        = 0.6;  // 45-deg outer edge bevel on all 12 edges (mm; 3 layers at 0.20 mm)
RECESS_OPEN  = 5.2;  // Square recess opening width on each face (mm; leaves 1.3 mm flat rim)
RECESS_DEPTH = 0.8;  // 45-deg beveled recess depth (mm; 4 layers at 0.20 mm, 3.6 mm inner floor)

// 45-degree edge-beveled cube centered at origin
module beveled_cube_body(size = CUBE_SIZE, bevel = BEVEL) {
    f = size - 2 * bevel;
    hull() {
        cube([f, f, size], center = true);
        cube([f, size, f], center = true);
        cube([size, f, f], center = true);
    }
}

// 45-degree beveled square frustum cutter for the +Z face (extends past face by eps)
module square_recess_cutter(size = CUBE_SIZE, open = RECESS_OPEN, depth = RECESS_DEPTH) {
    eps   = 0.05;
    inner = open - 2 * depth;
    outer = open + 2 * eps;
    translate([0, 0, size / 2 - depth])
        linear_extrude(height = depth + eps, scale = outer / inner)
            square([inner, inner], center = true);
}

// Complete token centered in XY, resting flat on z = 0
module infantry_cube() {
    face_rotations = [
        [0, 0, 0],     // +Z (top)
        [180, 0, 0],   // -Z (bottom)
        [90, 0, 0],    // -Y (front)
        [-90, 0, 0],   // +Y (back)
        [0, 90, 0],    // +X (right)
        [0, -90, 0],   // -X (left)
    ];

    translate([0, 0, CUBE_SIZE / 2])
        difference() {
            beveled_cube_body();
            for (r = face_rotations)
                rotate(r)
                    square_recess_cutter();
        }
}

infantry_cube();
