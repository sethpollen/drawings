// Baseless Howitzer (6/8 D1 M0) — Supports-Unlocked Heroic Edition
// Increased circular armored emplacement diameter (+2 mm -> 31.0 mm diameter!),
// taller pedestal & overhanging armored gun shield, menacing ~25-deg FREE-FLOATING
// heavy siege artillery barrel with twin hydraulic recoil cylinders underneath!

include <dimensions.scad>

$fn = 48;

module howitzer() {
    pad_r = 15.5;  // 31.0 mm diameter (pre-scale)
    pad_h = 4.2;   // Reduced by 1.0 mm (5.2 -> 4.2 mm), lowering the entire emplacement 1.0 mm!

    scale(ARMOR_SCALE)
    union() {
        // 1. Monumental 31 mm Circular Armored Emplacement Base
        difference() {
            cylinder(h = pad_h, r1 = pad_r, r2 = pad_r - 1.2);

            // Clean concentric armor ring groove
            translate([0, 0, pad_h - 0.8])
                difference() {
                    cylinder(h = 1.0, r = 11.0);
                    cylinder(h = 1.0, r = 9.8);
                }
        }

        // Tall stepped armored rear blast shield apron (echoes red arc on Combine counter!)
        intersection() {
            translate([0, 0, pad_h - 0.1])
                difference() {
                    cylinder(h = 3.0, r1 = pad_r - 1.2, r2 = pad_r - 2.0);
                    cylinder(h = 3.4, r = 10.4);
                }
            rotate([0, 0, 180])
                translate([0, 6.4, pad_h + 1.4])
                    cube([27.0, 19.0, 6.4], center = true);
        }

        // 2. Heavy Armored Turret Pedestal & 4 Exaggerated Stabilizer Buttresses
        translate([0, 0, pad_h - 0.1]) {
            cylinder(h = 4.0, r1 = 8.2, r2 = 7.4);
            // Crisp recessed turret ring neck (shortened 1.0 mm to seat turret lower)
            translate([0, 0, 3.8])
                cylinder(h = 0.8, r = 6.2);

            // 4 chunky radial stabilizer/recoil buttresses
            for (a = [0, 90, 180, 270]) {
                rotate([0, 0, a])
                    hull() {
                        translate([5.6, 0, 2.4])
                            cube([3.8, 3.0, 4.4], center = true);
                        translate([10.6, 0, 1.0])
                            cube([2.8, 2.4, 1.8], center = true);
                    }
            }
        }

        // 3. Overhanging Armored Siege Breech & Gun-Shield Turret Housing (lowered 1.0 mm)
        translate([0, -1.0, pad_h + 4.4]) {
            // Heavy armored breech housing with rear counterweight overhang!
            hull() {
                translate([0, -1.2, 2.6]) cube([8.6, 9.6, 5.2], center = true);
                translate([0, -1.8, 5.8]) cube([7.0, 7.8, 2.2], center = true);
                translate([0, -7.2, 3.4]) cube([6.8, 3.6, 4.2], center = true);
            }
            // Wide sloped overhanging armored front gun-shield wings!
            for (sx = [-5.0, 5.0]) {
                hull() {
                    translate([sx, 1.6, 3.4]) cube([2.2, 5.8, 6.6], center = true);
                    translate([sx * 1.15, 3.6, 4.2]) cube([1.8, 2.4, 5.8], center = true);
                }
            }
        }

        // 4. Menacing FREE-FLOATING 25-Deg Siege Artillery Barrel + Twin Recoil Cylinders (lowered 1.0 mm)
        translate([0, -0.4, pad_h + 8.2]) {
            rotate([25, 0, 0]) {
                rotate([-90, 0, 0]) {
                    // Barrel rotated 22.5 deg (1/16 rev) around axis so octagonal muzzle brake sits flat-top/bottom!
                    rotate([0, 0, 22.5]) {
                        difference() {
                            union() {
                                // Massive armored barrel jacket (5.2 mm across!)
                                cylinder(h = 9.2, r1 = 2.6, r2 = 2.35, $fn = 12);
                                // Extended heavy siege cannon tube (3.8 mm across!)
                                translate([0, 0, 9.0])
                                    cylinder(h = 10.6, r1 = 2.0, r2 = 1.85, $fn = 12);
                                // Huge chunky octagonal muzzle brake (5.4 mm across!)
                                translate([0, 0, 18.0])
                                    cylinder(h = 2.8, r1 = 2.7, r2 = 2.5, $fn = 8);
                            }
                            // Shallow gun muzzle bore (~2.2 mm dia x 1.14 mm deep post-scale)
                            translate([0, 0, 19.6])
                                cylinder(h = 1.4, r = 1.15, $fn = 24);
                        }
                    }
                    // Twin exposed hydraulic recoil cylinders slung underneath the barrel!
                    for (rx = [-1.45, 1.45]) {
                        translate([rx, 2.1, 1.0])
                            cylinder(h = 11.4, r = 0.85, $fn = 10);
                    }
                }
            }
        }
    }
}

howitzer();
