// Baseless Command Post (CP — D0) — Supports-Unlocked Edition
// Fortified hexagonal sci-fi command bunker with crisp overhanging roof eaves,
// recessed blast doors & side viewports, twin sensor domes, upper control deck,
// and a clean FREE-STANDING gimbal-mounted tilted parabolic radar dish!

include <dimensions.scad>
$fn = 48;

module command_post() {
    base_ftf = 28.5;

    union() {
        // 1. Heavy Sloped Hexagonal Armored Bunker Plinth
        difference() {
            hull() {
                linear_extrude(height = 1.6)
                    hex2d(base_ftf);
                translate([0, 0, 7.6])
                    linear_extrude(height = 0.8)
                        hex2d(base_ftf - 4.4);
            }

            // Recessed armored blast-door alcove on front (+Y)
            translate([0, base_ftf/2 - 1.2, 3.2])
                cube([7.6, 4.0, 5.2], center = true);

            // Recessed armored viewport louvers on the other 5 bunker faces
            for (a = [60 : 60 : 300]) {
                rotate([0, 0, a])
                    translate([0, base_ftf/2 - 1.0, 4.4])
                        cube([6.4, 3.2, 2.0], center = true);
            }
        }

        // Crisp overhanging hexagonal armored roof eave cap!
        translate([0, 0, 7.8])
            linear_extrude(height = 1.1)
                hex2d(base_ftf - 2.8);

        // Reinforced armored blast-door ribs
        translate([0, base_ftf/2 - 2.6, 3.0]) {
            cube([6.8, 1.4, 4.6], center = true);
            for (dx = [-2.2, 0, 2.2])
                translate([dx, 0.7, 0])
                    cube([0.8, 0.8, 4.4], center = true);
        }

        // 6 heavy corner armored buttresses
        for (a = [0 : 60 : 300]) {
            rotate([0, 0, a])
                hull() {
                    translate([hex_r(base_ftf) - 1.4, 0, 1.0])
                        cube([3.0, 3.2, 2.0], center = true);
                    translate([hex_r(base_ftf - 4.4) - 1.2, 0, 7.6])
                        cube([2.4, 2.4, 1.8], center = true);
                }
        }

        // 2. Upper Tier Armored Command Deck with Overhanging Observation Visor Roof
        translate([-2.2, -1.6, 8.8]) {
            hull() {
                cube([13.2, 13.6, 1.4], center = true);
                translate([0, 0, 4.2])
                    cube([10.4, 10.8, 1.4], center = true);
            }
            // Recessed command bridge neck
            translate([0, 0, 5.4])
                cube([8.0, 8.2, 1.8], center = true);
            // Overhanging armored bridge roof slab
            translate([0, 0, 6.8])
                cube([9.8, 10.0, 1.3], center = true);
        }

        // 3. Twin Armored Comm / Sensor Domes on right roof deck
        translate([6.4, 2.6, 8.8]) {
            cylinder(h = 2.6, r1 = 3.4, r2 = 3.0);
            translate([0, 0, 2.6])
                scale([1, 1, 0.75])
                    sphere(r = 3.0);
        }
        translate([6.2, -4.4, 8.8]) {
            cylinder(h = 2.0, r1 = 2.4, r2 = 2.1);
            translate([0, 0, 2.0])
                scale([1, 1, 0.75])
                    sphere(r = 2.1);
        }

        // 4. Low-Mounted Gimbal Radar Dish (bottom rim seats directly on roof slab -> minimal support!)
        translate([-2.6, -3.4, 15.6]) {
            // Compact sturdy armored pedestal & gimbal knuckle
            cylinder(h = 2.0, r1 = 2.6, r2 = 2.0, $fn = 8);
            translate([0, 0, 1.8])
                rotate([0, 90, 0])
                    cylinder(h = 4.6, r = 1.35, center = true, $fn = 16);
            // Tilted parabolic radar dish lowered so its bottom lip rests squarely on the roof (z=16.25)
            translate([0, 0.4, 1.9])
                rotate([-38, 0, 0]) {
                    difference() {
                        cylinder(h = 2.5, r1 = 2.8, r2 = 5.6, $fn = 32);
                        translate([0, 0, 1.1])
                            cylinder(h = 1.8, r1 = 2.0, r2 = 4.5, $fn = 32);
                    }
                    // Rear armored receiver housing
                    translate([0, 0, -0.5])
                        cube([3.4, 3.4, 1.4], center = true);
                    // Chunky central receiver feed horn
                    translate([0, 0, 1.0])
                        cylinder(h = 3.0, r1 = 1.35, r2 = 0.8, $fn = 12);
                }
        }
    }
}

command_post();
