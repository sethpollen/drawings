// 10.0 mm True Cube Infantry Squad Token — Stylized Battlesuit Faceplate Edition
// Clean, minimal 2D stylized MJOLNIR-style faceplate visor, cheek respirator intakes,
// and chin-guard bar recessed on all 4 vertical faces, with a smooth top face and
// recessed directional chevron pocket for a contrasting glued PLA facing insert.

include <dimensions.scad>

// True chamfered cube sitting on z = 0..s, centered in X/Y
module chamfered_cube(s, ch) {
    intersection() {
        translate([0, 0, s/2])
            cube([s, s, s], center = true);
        translate([0, 0, -1])
            linear_extrude(height = s + 2)
                rotate([0, 0, 45])
                    square([s * sqrt(2) - ch * sqrt(2), s * sqrt(2) - ch * sqrt(2)], center = true);
        translate([0, 0, s/2])
            rotate([90, 0, 0])
                linear_extrude(height = s + 2, center = true)
                    rotate([0, 0, 45])
                        square([s * sqrt(2) - ch * sqrt(2), s * sqrt(2) - ch * sqrt(2)], center = true);
        translate([0, 0, s/2])
            rotate([0, 90, 0])
                linear_extrude(height = s + 2, center = true)
                    rotate([0, 0, 45])
                        square([s * sqrt(2) - ch * sqrt(2), s * sqrt(2) - ch * sqrt(2)], center = true);
    }
}

// Stylized MJOLNIR / sci-fi infantry faceplate visor, cheek intakes & chin guard
module helmet_faceplate_recess_2d() {
    union() {
        // Bold iconic angular wrap-around faceplate visor (brow peak + swept cheeks + nose bridge)
        polygon([
            [ 0.0,  1.85], // Center brow frown peak
            [ 2.35, 2.35], // Upper right brow corner
            [ 3.55, 1.35], // Outer right temple
            [ 3.00,-0.25], // Lower right cheek sweep
            [ 1.30,-0.35], // Inner right lower visor
            [ 0.0,  0.25], // Central nose-bridge rise
            [-1.30,-0.35],
            [-3.00,-0.25],
            [-3.55, 1.35],
            [-2.35, 2.35]
        ]);

        // Stylized twin angled cheek respirator intakes
        for (sx = [-1, 1]) {
            scale([sx, 1])
                polygon([
                    [1.50, -1.35],
                    [3.05, -1.45],
                    [2.50, -2.90],
                    [1.45, -2.65]
                ]);
        }

        // Stylized central chin-guard vocalizer bar
        translate([0, -2.60])
            square([1.85, 0.85], center = true);
    }
}

// Carves a 2D relief pattern into the +Y face (y = s/2), centered at z = s/2
// Gentle outward flare keeps the engraving bold on the outer face while preserving
// thick >= 0.5 mm internal corner walls between adjacent 1.2 mm deep faces!
module apply_face_relief(s, d) {
    translate([0, s/2 - d, s/2])
        rotate([-90, 0, 0])
            linear_extrude(height = d + 0.3, scale = [1.24, 1.14])
                scale([1, -1]) // map +V to +Z after rotate([-90,0,0])
                    children();
}

module infantry_cube() {
    s = INF_CUBE_SIZE;
    d = 1.20; // Bold 1.20 mm deep engraving

    difference() {
        chamfered_cube(s, INF_EDGE_CHAMFER);

        // --- TOP FACE (+Z): Smooth Top with Glued Contrasting-Color Facing Chevron Pocket ---
        translate([0, 0.0, s - INF_INSERT_DEPTH])
            linear_extrude(height = INF_INSERT_DEPTH + 0.4)
                chevron_2d(w = INF_CHEV_W, l = INF_CHEV_L, arm_dy = INF_CHEV_ARM, inset = 0.0);

        // --- ALL 4 VERTICAL FACES: Identical Bold Stylized Battlesuit Faceplate ---
        for (ang = [0, 90, 180, 270]) {
            rotate([0, 0, ang])
                apply_face_relief(s, d)
                    translate([0, 0.25])
                        scale([0.92, 1.05])
                            helmet_faceplate_recess_2d();
        }
    }
}

infantry_cube();
