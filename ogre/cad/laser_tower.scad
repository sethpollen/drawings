// Baseless Laser Tower (Section 12.03 — 20 SP, Range 60, intercepts Ogre missiles on 10+)
// Dramatic tall fortified octagonal armored pylon tower (~24.9 x 29.0 x 30.4 mm post-scale)
// with 4 heavy structural corner buttresses, mid-tower capacitor gallery ring, and flared
// armored crown deck topped by the exact same HORIZONTAL laser emitter dome as laser_turret.scad!
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"          : Original one-piece model (default)
//   - "split_base"    : Gray tall buttressed armored pylon tower with chamfered D-keyed
//                       center alignment peg (100% support-free on z=0)
//   - "split_emitter" : Gold faceted laser emitter dome (identical & interchangeable with
//                       laser_turret_split_emitter.stl, flat on z=0)
//   - "assembled"     : Two-color assembled preview (gold emitter + gray tower)
//   - "exploded"      : Two-color exploded assembly preview
//   - "print_plate"   : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 48;

PART = "full"; // "full" | "split_base" | "split_emitter" | "assembled" | "exploded" | "print_plate"

// Shared Laser Tower / Turret interface constants (pre-scale)
LTWR_PAD_R       = 14.2;  // 28.4 mm point-to-point base (~24.9 mm flat-to-flat post-scale)
LTWR_TOWER_H     = 22.0;  // Tall tower crown deck height (pre-scale -> ~20.9 mm base)
LTWR_FIT_CLEAR   = 0.20 / ARMOR_SCALE;
LTWR_PEG_R       = 3.8;   // Matches laser_turret.scad D-keyed peg exactly!
LTWR_PEG_H       = 2.2;
LTWR_PEG_FLAT_Y  = 2.9;
LTWR_ELEV_DEG    = 0;     // Straight-ahead horizontal laser cannon!

module ltwr_peg_profile_2d(r = LTWR_PEG_R, flat_y = LTWR_PEG_FLAT_Y) {
    intersection() {
        circle(r = r);
        translate([0, flat_y - r - 1])
            square([r * 2 + 2, (r + 1) * 2], center = true);
    }
}

// Tall fortified octagonal armored laser tower pylon (pre-scale, top deck at z = LTWR_TOWER_H)
module laser_tower_base_raw() {
    pad_r = LTWR_PAD_R;
    h     = LTWR_TOWER_H;

    union() {
        // 1. Heavy Broad Armored Ground Plinth (z = 0..5.0)
        difference() {
            rotate([0, 0, 22.5])
                cylinder(h = 5.0, r1 = pad_r, r2 = pad_r - 2.2, $fn = 8);
            translate([0, pad_r - 1.5, 2.2])
                cube([5.4, 2.8, 3.6], center = true);
        }

        // 2. Tapered Armored Octagonal Tower Shaft (z = 4.6..18.6)
        difference() {
            translate([0, 0, 4.6])
                rotate([0, 0, 22.5])
                    cylinder(h = 14.2, r1 = 10.6, r2 = 8.4, $fn = 8);

            for (a = [0 : 90 : 270]) {
                rotate([0, 0, a])
                    translate([0, 9.2, 11.4])
                        cube([3.4, 2.4, 8.6], center = true);
            }
        }

        // 3. 4 Heavy Swept Diagonal Structural Buttress Fins (self-supporting!)
        for (a = [45 : 90 : 315]) {
            rotate([0, 0, a])
                hull() {
                    translate([0, pad_r - 1.1, 1.2])
                        cube([3.8, 3.2, 2.4], center = true);
                    translate([0, 10.8, 8.5])
                        cube([3.2, 3.2, 3.6], center = true);
                    translate([0, 8.2, 18.6])
                        cube([2.8, 2.4, 2.2], center = true);
                }
        }

        // 4. Mid-Tower Stepped Armored Capacitor Gallery Ring (z = 11.0..14.6, 45-deg underside flare!)
        hull() {
            translate([0, 0, 10.6])
                rotate([0, 0, 22.5])
                    cylinder(h = 0.6, r = 9.4, $fn = 8);
            translate([0, 0, 12.2])
                rotate([0, 0, 22.5])
                    cylinder(h = 2.0, r = 11.0, $fn = 8);
            translate([0, 0, 14.8])
                rotate([0, 0, 22.5])
                    cylinder(h = 0.6, r = 9.0, $fn = 8);
        }

        // 5. Flared Upper Armored Crown Platform Deck (z = 18.0..LTWR_TOWER_H, 45-deg self-supporting flare!)
        difference() {
            hull() {
                translate([0, 0, 17.8])
                    rotate([0, 0, 22.5])
                        cylinder(h = 0.6, r = 8.4, $fn = 8);
                translate([0, 0, 20.2])
                    rotate([0, 0, 22.5])
                        cylinder(h = 1.8, r = 10.8, $fn = 8);
            }
            translate([0, 0, h - 0.65])
                difference() {
                    cylinder(h = 0.9, r = 9.6, $fn = 36);
                    cylinder(h = 0.9, r = 8.6, $fn = 36);
                }
        }
    }
}

// Identical horizontal armored laser emitter dome as laser_turret.scad (flat bottom at local z = 0)
module ltwr_emitter_turret_raw() {
    union() {
        cylinder(h = 1.6, r1 = 8.4, r2 = 8.0, $fn = 36);

        translate([0, -0.4, 1.4]) {
            rotate([0, 0, 22.5])
                cylinder(h = 4.4, r1 = 7.6, r2 = 6.8, $fn = 8);
            translate([0, 0, 4.3])
                rotate([0, 0, 22.5])
                    cylinder(h = 3.2, r1 = 6.8, r2 = 3.8, $fn = 8);
            translate([0, -1.0, 7.3])
                cylinder(h = 1.3, r1 = 2.6, r2 = 1.8, $fn = 16);
        }

        for (sx = [-7.2, 7.2]) {
            hull() {
                translate([sx * 0.86, -0.8, 1.2]) cube([2.8, 8.2, 2.4], center = true);
                translate([sx, -1.0, 3.8])        cube([3.2, 8.8, 3.8], center = true);
                translate([sx * 0.90, -1.2, 6.2]) cube([2.4, 7.0, 1.4], center = true);
            }
            for (iy = [-3.6, -1.2, 1.2]) {
                translate([sx + (sx > 0 ? 1.4 : -1.4), iy, 3.8])
                    cube([0.9, 1.2, 3.4], center = true);
            }
        }

        hull() {
            translate([0, -5.8, 1.2]) cube([7.6, 3.6, 2.4], center = true);
            translate([0, -7.8, 4.0]) cube([7.2, 4.0, 4.2], center = true);
            translate([0, -6.6, 6.4]) cube([5.8, 3.2, 1.6], center = true);
        }

        // Self-supporting angled underside emitter cradle strut
        hull() {
            translate([0,  6.2, 0.9]) cube([4.4, 3.2, 1.8], center = true);
            translate([0,  9.2, 3.4]) cube([3.4, 6.4, 2.2], center = true);
            translate([0, 12.8, 4.0]) cube([2.4, 4.6, 1.4], center = true);
        }

        // Straight-ahead horizontal hexagonal laser emitter cannon
        translate([0, 2.6, 4.5]) {
            rotate([LTWR_ELEV_DEG, 0, 0]) {
                rotate([-90, 0, 0]) {
                    rotate([0, 0, 30])
                        cylinder(h = 5.4, r1 = 3.5, r2 = 3.1, $fn = 6);
                    for (rz = [5.2, 7.6, 10.0]) {
                        translate([0, 0, rz])
                            rotate([0, 0, 30])
                                cylinder(h = 1.3, r = 3.1, $fn = 6);
                    }
                    translate([0, 0, 5.0])
                        cylinder(h = 7.2, r = 2.4, $fn = 24);
                    translate([0, 0, 11.2]) {
                        difference() {
                            rotate([0, 0, 30])
                                cylinder(h = 3.2, r1 = 2.8, r2 = 3.55, $fn = 6);
                            translate([0, 0, 1.3])
                                cylinder(h = 2.2, r1 = 1.4, r2 = 2.7, $fn = 24);
                        }
                        translate([0, 0, 1.1])
                            cylinder(h = 2.2, r1 = 1.15, r2 = 0.55, $fn = 12);
                    }
                }
            }
        }
    }
}

module laser_tower() {
    scale(ARMOR_SCALE)
    union() {
        laser_tower_base_raw();
        translate([0, 0, LTWR_TOWER_H - 0.2])
            ltwr_emitter_turret_raw();
    }
}

module laser_tower_split_base() {
    h       = LTWR_TOWER_H;
    chamfer = 0.5;

    scale(ARMOR_SCALE)
    union() {
        laser_tower_base_raw();

        translate([0, 0, h - 0.5])
            linear_extrude(height = LTWR_PEG_H + 0.5 - chamfer)
                ltwr_peg_profile_2d(r = LTWR_PEG_R, flat_y = LTWR_PEG_FLAT_Y);
        hull() {
            translate([0, 0, h + LTWR_PEG_H - chamfer - 0.01])
                linear_extrude(height = 0.02)
                    ltwr_peg_profile_2d(r = LTWR_PEG_R, flat_y = LTWR_PEG_FLAT_Y);
            translate([0, 0, h + LTWR_PEG_H - 0.01])
                linear_extrude(height = 0.02)
                    ltwr_peg_profile_2d(r = LTWR_PEG_R - chamfer, flat_y = LTWR_PEG_FLAT_Y - chamfer);
        }
    }
}

module laser_tower_split_emitter_print() {
    hole_r  = LTWR_PEG_R + LTWR_FIT_CLEAR;
    hole_fy = LTWR_PEG_FLAT_Y + LTWR_FIT_CLEAR;
    hole_h  = LTWR_PEG_H + 0.35;
    entry_c = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        ltwr_emitter_turret_raw();

        union() {
            hull() {
                translate([0, 0, -0.05])
                    linear_extrude(height = 0.02)
                        ltwr_peg_profile_2d(r = hole_r + entry_c, flat_y = hole_fy + entry_c);
                translate([0, 0, entry_c])
                    linear_extrude(height = 0.02)
                        ltwr_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            }
            linear_extrude(height = hole_h)
                ltwr_peg_profile_2d(r = hole_r, flat_y = hole_fy);
            hull() {
                translate([0, 0, hole_h - 0.01])
                    linear_extrude(height = 0.02)
                        ltwr_peg_profile_2d(r = hole_r, flat_y = hole_fy);
                translate([0, 0, hole_h + hole_r])
                    cylinder(h = 0.02, r = 0.05);
            }
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    laser_tower();
} else if (PART == "split_base") {
    laser_tower_split_base();
} else if (PART == "split_emitter") {
    laser_tower_split_emitter_print();
} else if (PART == "assembled") {
    color(PREVIEW_GRAY) laser_tower_split_base();
    translate([0, 0, LTWR_TOWER_H * ARMOR_SCALE + 0.02])
        color(PREVIEW_GOLD) laser_tower_split_emitter_print();
} else if (PART == "exploded") {
    color(PREVIEW_GRAY) laser_tower_split_base();
    translate([0, 0, LTWR_TOWER_H * ARMOR_SCALE + 9])
        color(PREVIEW_GOLD) laser_tower_split_emitter_print();
} else if (PART == "print_plate") {
    translate([-16, 0, 0])
        color(PREVIEW_GRAY) laser_tower_split_base();
    translate([16, 0, 0])
        color(PREVIEW_GOLD) laser_tower_split_emitter_print();
}
