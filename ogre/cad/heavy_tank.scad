// Baseless Heavy Tank (4/2 D3 M3) — Solid Flat-Deck Hull Edition
// Lowered armored treads (~7.2 mm), SOLID FLAT LEVEL HULL DECK flush between
// the tops of the treads (no front trough gap!), raised independent turret with
// overhanging rear bustle, and heavy octagonal railgun with sturdy underside fillet.

include <dimensions.scad>

$fn = 36;

module track_sponson(side = 1, w = 5.2, len = 31.0, h = 7.2) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.45])
                    cube([w - 0.8, len - 5.6, 0.9], center = true);
                translate([0, 0, 3.4])
                    cube([w, len, 2.2], center = true);
                translate([0, 0, h - 0.6])
                    cube([w - 1.2, len - 2.6, 1.2], center = true);
            }
            // Bold armored fender lugs along top of treads
            for (iy = [-11.4 : 3.8 : 11.4]) {
                translate([0, iy, h + 0.1])
                    cube([w - 1.6, 1.8, 1.1], center = true);
            }
        }
        // Row of 5 small rectangular mud-chute depressions along outer tread flank
        for (iy = [-10.0 : 5.0 : 10.0]) {
            translate([side * (w/2 - 0.15), iy, 3.2])
                cube([1.4, 2.6, 2.0], center = true); // 0.85 mm deep into outer face
        }
    }
}

module heavy_tank() {
    hull_len = 31.0;
    sponson_w = 5.2;
    sponson_x = 6.8;  // 18.8 mm total width (pre-scale)
    sponson_h = 7.2;

    scale(ARMOR_SCALE)
    union() {
        // 1. Twin lowered heavy armored track sponsons
        for (side = [-1, 1]) {
            translate([side * sponson_x, 0, 0])
                track_sponson(side = side, w = sponson_w, len = hull_len, h = sponson_h);
        }

        // 2. Solid, Flat, Level Central Armored Hull Flush with Top of Treads (z = 7.2 mm!)
        hull() {
            // Bottom belly plate
            translate([0, 0, 0.45])
                cube([sponson_x * 2 - 2.0, hull_len - 5.6, 0.9], center = true);
            // Mid full-length armored front/rear nose plates
            translate([0, 0, 3.6])
                cube([sponson_x * 2 - 1.6, hull_len - 1.0, 2.2], center = true);
            // Flat, level upper hull glacis deck flush at z = 7.2 mm all the way forward!
            translate([0, 0, sponson_h - 0.6])
                cube([sponson_x * 2 - 1.8, hull_len - 3.6, 1.2], center = true);
        }

        // Rear engine deck cooling vents
        for (iy = [-11.6, -9.2]) {
            translate([0, iy, sponson_h + 0.45])
                cube([8.0, 1.4, 1.0], center = true);
        }

        // 3. M1 Abrams-Style Heavy Armored Turret (~14.4 mm total width across ERA cheeks)
        translate([0, -2.6, sponson_h - 0.3]) {
            // Sturdy turret bearing neck (embedded 0.3 mm into hull deck -> 1 solid shell!)
            cylinder(h = 1.3, r = 5.0);

            // Faceted turret hull (base sits at z = 8.0 mm; hull top = 7.2 mm -> z_local = -0.8)
            translate([0, 0, 1.1]) {
                // Abrams-style sloped angular armored turret (reduced 2.0 mm in width)
                hull() {
                    // Faceted lower turret cheeks
                    translate([0, -0.6, 0.8]) cube([12.8, 7.6, 1.6], center = true);
                    // Tapered heavy front armor wedge flanking the gun breech
                    translate([0, 3.8, 1.4]) cube([8.6, 3.2, 2.4], center = true);
                    // Sloped upper turret roof deck
                    translate([0, -0.2, 4.6]) cube([10.2, 8.2, 1.8], center = true);
                    translate([0, 3.2, 4.2]) cube([6.6, 3.0, 1.6], center = true);
                }
                // Overhanging Abrams-style rear ammo bustle (full length, ~36-deg self-supporting bevel)
                hull() {
                    // Base anchor seated cleanly onto hull deck behind turret ring
                    translate([0, -3.6, -0.5]) cube([8.4, 2.4, 0.8], center = true);
                    translate([0, -4.4, 3.0]) cube([9.8, 3.8, 3.8], center = true);
                    translate([0, -7.2, 3.4]) cube([8.4, 2.4, 3.2], center = true);
                }
                // Heavy armored side cheek ERA blocks (~14.4 mm total turret width)
                for (sx = [-6.3, 6.3]) {
                    translate([sx, -0.6, 2.6])
                        cube([1.8, 6.4, 3.4], center = true);
                }
                // Commander's armored cupola (height reduced by 0.4 mm: 2.2 -> 1.8 mm) & panoramic sight
                translate([0, -1.4, 5.4])
                    cylinder(h = 1.8, r1 = 2.4, r2 = 1.85);
                translate([2.6, 1.2, 5.2])
                    cube([1.8, 2.4, 1.6], center = true);

                // 4. Heavy Breech Block Extended Down to Hull Deck (zero trapped support gap!)
                //    + Sturdy Underside Mantlet Fillet & Heavy Octagonal Railgun Barrel
                translate([0, 4.8, 1.75])
                    cube([5.2, 4.4, 5.5], center = true); // z_local = -1.0..+4.5 -> fused cleanly into hull deck!
                hull() {
                    translate([0, 5.2, 1.4]) cube([4.4, 3.6, 4.8], center = true);
                    translate([0, 9.6, 1.6]) cube([2.4, 4.2, 1.4], center = true);
                    translate([0, 6.6, -0.5]) cube([3.6, 5.6, 1.0], center = true);
                }
                translate([0, 6.0, 2.8])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    cylinder(h = 6.2, r1 = 2.15, r2 = 1.95, $fn = 8);
                                    translate([0, 0, 6.0])
                                        cylinder(h = 6.8, r1 = 1.75, r2 = 1.65, $fn = 8);
                                    translate([0, 0, 11.4])
                                        cylinder(h = 2.4, r1 = 2.35, r2 = 2.15, $fn = 8);
                                }
                                // Shallow cannon muzzle bore (~1.90 mm dia x 1.05 mm deep post-scale)
                                translate([0, 0, 12.7])
                                    cylinder(h = 1.3, r = 1.0, $fn = 24);
                            }
                        }
            }
        }
    }
}

heavy_tank();
