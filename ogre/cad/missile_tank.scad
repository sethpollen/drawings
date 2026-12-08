// Baseless Missile Tank (3/4 D2 M2) — Faceted Low-Turret Edition (Void-Free)
// Restores the classic sloped forward glacis prow, triple rear engine blocks, and
// beveled turret saddle, while filling only the invisible trapped voids behind and
// underneath the tilted turret so it slices cleanly and fast.

include <dimensions.scad>

$fn = 32;

module msl_track_sponson(side = 1, w = 5.4, len = 27.0, h = 7.0) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.45])
                    cube([w - 0.8, len - 5.0, 0.9], center = true);
                translate([0, 0, 3.2])
                    cube([w, len, 2.0], center = true);
                translate([0, -0.3, h - 0.6])
                    cube([w - 1.0, len - 2.2, 1.2], center = true);
            }
            for (iy = [-9.4 : 3.75 : 9.5]) {
                translate([0, iy, h + 0.1])
                    cube([w - 1.5, 1.9, 1.0], center = true);
            }
            translate([0, len/2 - 1.8, h + 0.3])
                cube([w - 1.4, 2.6, 1.6], center = true);
        }
        // Row of 4 small rectangular mud-chute depressions along outer tread flank
        for (iy = [-7.5 : 5.0 : 7.5]) {
            translate([side * (w/2 - 0.15), iy, 3.1])
                cube([1.4, 2.6, 1.9], center = true); // 0.85 mm deep into outer face
        }
    }
}

module missile_tank() {
    hull_len = 27.0;
    sponson_w = 5.4;
    sponson_x = 7.8; // 21.0 mm outer width (pre-scale)
    sponson_h = 7.0;

    scale(ARMOR_SCALE)
    union() {
        // 1. Lowered twin armored track sponsons
        for (side = [-1, 1]) {
            translate([side * sponson_x, 0, 0])
                msl_track_sponson(side = side, w = sponson_w, len = hull_len, h = sponson_h);
        }

        // 2. Central armored hull + sloped forward glacis prow + triple rear engine deck
        hull() {
            translate([0, 0, 0.45])
                cube([sponson_x * 2 - 2.0, hull_len - 5.2, 0.9], center = true);
            translate([0, 0, 4.8])
                cube([sponson_x * 2 - 1.6, hull_len - 3.4, 2.4], center = true);
        }

        // Classic sloped forward armored glacis prow (wedge & bevels preserved!)
        hull() {
            translate([0, hull_len/2 - 3.4, 5.2])
                cube([sponson_x * 2 - 3.0, 5.2, 2.0], center = true);
            translate([0, hull_len/2 - 2.4, 6.8])
                cube([8.2, 3.6, 1.4], center = true);
        }

        // Rear armored deck (extended forward cleanly under the turret rear to eliminate
        // the hidden trench behind the turret!) + classic triple rear engine blocks on top
        translate([0, -hull_len/2 + 4.4, 6.0])
            cube([sponson_x * 2 - 2.4, 7.2, 2.6], center = true);
        for (bx = [-3.6, 0, 3.6]) {
            translate([bx, -hull_len/2 + 2.8, 7.6])
                cube([2.6, 3.8, 1.2], center = true);
        }

        // 3. Low-Seated Faceted Armored Missile Turret (beveled saddle preserved, hidden voids filled!)
        translate([0, -1.0, 5.4]) {
            // Low turret bearing collar seated right into the central hull
            cylinder(h = 1.6, r1 = 6.6, r2 = 6.3);

            // Compact sloped/beveled turret saddle hugging the deck
            hull() {
                translate([0, 0, 1.4]) cylinder(h = 1.0, r = 6.4);
                translate([0, -0.4, 3.2]) cube([12.2, 12.0, 1.6], center = true);
            }

            // Internal tucked-in wedge filler bridging the rear underside of the +20-deg turret
            // straight down to the rear deck (eliminates enclosed back/under-turret void without
            // protruding outside the beveled turret silhouette!)
            hull() {
                translate([0, -3.2, 1.2]) cube([11.8, 7.6, 2.4], center = true);
                translate([0, -0.6, 4.4])
                    rotate([20, 0, 0])
                        translate([0, -2.0, -1.6])
                            cube([12.4, 7.2, 2.2], center = true);
            }

            // Heavy armored launcher pod tilted +20 deg, sitting low & integrated!
            translate([0, -0.6, 4.4])
                rotate([20, 0, 0]) {
                    difference() {
                        hull() {
                            translate([0, 0, 0]) cube([12.8, 11.4, 5.4], center = true);
                            translate([0, -0.8, 3.0]) cube([11.2, 9.6, 1.6], center = true);
                        }
                        // Recessed front missile bay mouth
                        translate([0, 4.8, 0.2])
                            cube([10.6, 3.4, 3.8], center = true);
                    }

                    // Armored side turret cheek plates
                    for (sx = [-6.6, 6.6]) {
                        translate([sx, -0.4, -0.2])
                            cube([1.4, 8.6, 4.0], center = true);
                    }
                    // Top armored turret hatch / fire-control radar block
                    translate([0, -1.2, 4.0])
                        cube([6.8, 5.4, 1.3], center = true);

                    // Three bold pointed nuclear missile warheads emerging cleanly from turret bay
                    for (mx = [-3.55, 0.0, 3.55]) {
                        translate([mx, 2.4, 0.2])
                            rotate([-90, 0, 0]) {
                                cylinder(h = 5.4, r = 1.65, $fn = 16);
                                translate([0, 0, 5.4])
                                    cylinder(h = 3.8, r1 = 1.65, r2 = 0.5, $fn = 16);
                            }
                    }
                }
        }
    }
}

missile_tank();
