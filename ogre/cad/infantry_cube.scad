// 10.8 mm True Cube Infantry Squad Token
// Chunky sci-fi/battlesuit greebling on all 4 sides and a recessed directional
// chevron pocket on top for a contrasting-color glued PLA facing insert.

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

module side_slot_y(w, h, d) {
    hull() {
        translate([0, 0.2, 0])
            cube([w, 0.4, h], center = true);
        translate([0, -d, -d/2])
            cube([w - 0.5, 0.02, max(0.2, h - d)], center = true);
    }
}

module infantry_cube() {
    s = INF_CUBE_SIZE;
    d = INF_GREEBLE_DEPTH;

    difference() {
        chamfered_cube(s, INF_EDGE_CHAMFER);

        // --- TOP FACE (+Z): Glued Contrasting-Color Facing Chevron Pocket ---
        translate([0, 0.0, s - INF_INSERT_DEPTH])
            linear_extrude(height = INF_INSERT_DEPTH + 0.4)
                chevron_2d(w = 6.8, l = 6.8, arm_dy = 3.1, inset = 0.0);

        // Subtle recessed sci-fi top frame groove around chevron
        translate([0, 0, s - 0.4])
            linear_extrude(height = 0.6)
                difference() {
                    square([s - 1.8, s - 1.8], center = true);
                    square([s - 2.6, s - 2.6], center = true);
                }

        // --- FRONT FACE (+Y): Battlesuit Armored Visor & Twin Intake Slits ---
        translate([0, s/2, s * 0.68])
            side_slot_y(w = 6.6, h = 1.9, d = d + 0.15);
        for (sx = [-2.0, 2.0]) {
            translate([sx, s/2, s * 0.30])
                side_slot_y(w = 2.2, h = 3.0, d = d);
        }

        // --- BACK FACE (-Y): Jump-Jet / Power-Pack Grille ---
        rotate([0, 0, 180]) {
            translate([0, s/2, s * 0.50])
                side_slot_y(w = 1.5, h = 6.8, d = d);
            for (sz = [2.9, 5.4, 7.9]) {
                for (sx = [-2.6, 2.6]) {
                    translate([sx, s/2, sz])
                        side_slot_y(w = 2.2, h = 1.15, d = d);
                }
            }
        }

        // --- LEFT & RIGHT FACES (+/-X): Armored Side Panels & Tech Louvers ---
        for (ang = [90, -90]) {
            rotate([0, 0, ang]) {
                translate([0, s/2, s * 0.72])
                    side_slot_y(w = 6.8, h = 1.2, d = d);
                translate([0, s/2, s * 0.28])
                    side_slot_y(w = 6.8, h = 1.2, d = d);
                for (sx = [-2.0, 2.0]) {
                    translate([sx, s/2, s * 0.50])
                        side_slot_y(w = 2.0, h = 2.0, d = d);
                }
            }
        }
    }
}

infantry_cube();
