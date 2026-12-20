// Baseless Mobile Howitzer (MHWZ: 6/6 D2 M1, 2 AU) — Self-Propelled Siege Gun Edition
// Heavy tracked artillery chassis (~20.1 x 34.5 x 21.0 mm post-scale) with forward driver cab,
// rear-mounted boxy SPG casemate turret, folded rear hydraulic recoil spades, and an elevated
// 28-deg heavy siege artillery barrel with twin recoil cylinders & octagonal muzzle brake
// (echoing howitzer.scad so it reads immediately as a tracked Howitzer).
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold hull + top fenders + SPG casemate + elevated siege barrel (z=0)
//   - "split_treads" : Gray armored track sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Mobile Howitzer dimensions (pre-scale)
MHWZ_HULL_LEN   = 32.0;
MHWZ_SPONSON_W  = 5.6;
MHWZ_SPONSON_X  = 7.8;   // 21.2 mm total width pre-scale (~20.1 mm post-scale)
MHWZ_SPONSON_H  = 7.2;
MHWZ_GUN_ELEV   = 28;    // Elevated siege artillery angle (deg)

// Split-assembly tolerances (pre-scale so post-scale is exact)
MHWZ_FIT_CLEAR  = 0.20 / ARMOR_SCALE;
MHWZ_Z_CLEAR    = 0.30 / ARMOR_SCALE;
MHWZ_SPLIT_X    = 5.60;
MHWZ_FENDER_Z   = 5.00;
MHWZ_TREAD_Z    = 4.88;
MHWZ_BRIDGE_Y1  = -7.5;
MHWZ_BRIDGE_Y2  =  7.5;
MHWZ_BRIDGE_H   =  2.0;

module mhwz_track_sponson(side = 1, w = MHWZ_SPONSON_W, len = MHWZ_HULL_LEN, h = MHWZ_SPONSON_H) {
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
            for (iy = [-11.6 : 3.85 : 11.6]) {
                translate([0, iy, h + 0.1])
                    cube([w - 1.5, 1.8, 1.0], center = true);
            }
        }
        // 5 recessed track-bogie pockets along outer flank
        for (iy = [-10.0 : 5.0 : 10.0]) {
            translate([side * (w/2 - 0.15), iy, 3.2])
                cube([1.4, 2.6, 2.0], center = true);
        }
    }
}

// Central hull + forward driver cab + rear recoil spades + rear SPG casemate + elevated siege barrel
module mhwz_core_raw(max_lower_x = 12.0) {
    hull_len  = MHWZ_HULL_LEN;
    sponson_x = MHWZ_SPONSON_X;
    sponson_h = MHWZ_SPONSON_H;

    union() {
        // 1. Heavy Tracked SPG Central Hull
        difference() {
            hull() {
                translate([0, 0, 0.45])
                    cube([sponson_x * 2 - 2.2, hull_len - 5.6, 0.9], center = true);
                translate([0, 0, 3.6])
                    cube([sponson_x * 2 - 1.6, hull_len - 1.0, 2.2], center = true);
                translate([0, 0, sponson_h - 0.6])
                    cube([sponson_x * 2 - 1.8, hull_len - 3.6, 1.2], center = true);
            }
            if (max_lower_x < 10.5) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 5.5), 0, MHWZ_FENDER_Z / 2 - 0.05])
                        cube([11.0, hull_len + 4.0, MHWZ_FENDER_Z + 0.1], center = true);
                }
            }
        }

        // Forward engine hood louvers (right front) & armored driver cab blister (left front)
        translate([3.2, 8.8, sponson_h + 0.45])
            for (dy = [-2.2, 0.2, 2.6])
                translate([0, dy, 0])
                    cube([4.4, 1.4, 1.0], center = true);

        translate([-3.4, 8.4, sponson_h + 0.9])
            hull() {
                cube([4.8, 6.2, 1.8], center = true);
                translate([0, -0.4, 1.2]) cube([3.8, 4.6, 1.0], center = true);
            }

        // Chunky barrel travel-lock yoke on front glacis prow (low, unmistakable SPG detail!)
        translate([0, 12.6, sponson_h + 0.6])
            hull() {
                cube([4.6, 2.2, 1.4], center = true);
                translate([0, 0.2, 1.4]) cube([3.4, 1.6, 1.0], center = true);
            }

        // Twin chunky folded rear hydraulic recoil spades (self-supporting angled from rear transom)
        for (sx = [-3.8, 3.8]) {
            hull() {
                translate([sx, -hull_len/2 + 2.2, 3.2]) cube([2.6, 2.2, 4.4], center = true);
                translate([sx, -hull_len/2 - 0.5, 4.4]) cube([2.4, 2.0, 5.2], center = true);
            }
        }

        // 2. Rear-Mounted Tall Boxy Armored SPG Artillery Casemate Turret (Paladin-style!)
        translate([0, -5.6, sponson_h - 0.3]) {
            // Solid broad armored turret base seated cleanly onto rear deck (zero trapped gap!)
            hull() {
                translate([0, 0.0, 1.0]) cube([14.4, 14.4, 2.0], center = true);
                translate([0, 0.2, 4.2]) cube([15.2, 14.8, 4.2], center = true);
                translate([0, -0.4, 7.6]) cube([12.6, 13.0, 2.4], center = true);
            }
            // Sloped heavy armored side cheek sponson plates
            for (sx = [-7.3, 7.3]) {
                hull() {
                    translate([sx, -0.4, 4.0]) cube([1.8, 12.0, 4.4], center = true);
                    translate([sx * 0.92, -0.6, 6.8]) cube([1.4, 10.2, 1.6], center = true);
                }
            }
            // Heavy armored front gun-shield collar wings flanking the elevating breech
            for (sx = [-4.6, 4.6]) {
                hull() {
                    translate([sx, 6.2, 4.4]) cube([2.6, 3.8, 6.8], center = true);
                    translate([sx * 1.04, 8.2, 4.8]) cube([2.0, 2.2, 5.6], center = true);
                }
            }
            // Commander's armored cupola & panoramic fire-control housing on casemate roof
            translate([3.4, -2.0, 8.7])
                cylinder(h = 1.6, r1 = 2.1, r2 = 1.65);
            translate([-3.4, -1.8, 9.2])
                cube([3.2, 4.0, 1.4], center = true);

            // 3. Elevated Heavy Siege Artillery Barrel + Twin Underside Recoil Cylinders
            //    Pivots inside tall breech housing, reaching forward over the low front hull!
            translate([0, 4.8, 5.6]) {
                rotate([MHWZ_GUN_ELEV, 0, 0]) {
                    rotate([-90, 0, 0]) {
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    // Heavy armored barrel jacket
                                    cylinder(h = 8.4, r1 = 2.45, r2 = 2.20, $fn = 12);
                                    // Extended heavy siege artillery barrel tube
                                    translate([0, 0, 8.2])
                                        cylinder(h = 10.2, r1 = 1.90, r2 = 1.75, $fn = 12);
                                    // Chunky octagonal siege muzzle brake (matches static Howitzer!)
                                    translate([0, 0, 16.8])
                                        cylinder(h = 2.8, r1 = 2.55, r2 = 2.38, $fn = 8);
                                }
                                // Shallow muzzle bore
                                translate([0, 0, 18.4])
                                    cylinder(h = 1.4, r = 1.08, $fn = 24);
                            }
                        }
                        // Twin exposed hydraulic recoil cylinders slung underneath barrel
                        for (rx = [-1.35, 1.35]) {
                            translate([rx, 1.95, 1.0])
                                cylinder(h = 10.6, r = 0.82, $fn = 10);
                        }
                    }
                }
            }
        }
    }
}

module mobile_howitzer() {
    scale(ARMOR_SCALE)
    union() {
        for (side = [-1, 1]) {
            translate([side * MHWZ_SPONSON_X, 0, 0])
                mhwz_track_sponson(side = side);
        }
        mhwz_core_raw(max_lower_x = 12.0);
    }
}

// Self-supporting ~46-deg tapered wedge under each gold top armor fender
module mhwz_fender_wedge(side = 1, x_in = 4.8, x_bot = 5.39, x_top = 8.80, y_bot = 10.8, y_top = 13.6, z_bot = MHWZ_BRIDGE_H, z_top = MHWZ_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

module mhwz_split_body() {
    slot_yc  = (MHWZ_BRIDGE_Y1 + MHWZ_BRIDGE_Y2) / 2;
    slot_len = (MHWZ_BRIDGE_Y2 - MHWZ_BRIDGE_Y1) + 2 * MHWZ_FIT_CLEAR;
    slot_h   = MHWZ_BRIDGE_H + MHWZ_Z_CLEAR;
    entry_c  = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        union() {
            mhwz_core_raw(max_lower_x = MHWZ_SPLIT_X - MHWZ_FIT_CLEAR);

            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MHWZ_SPONSON_X, 0, 0])
                            mhwz_track_sponson(side = side);
                    }
                }
                translate([0, 0, MHWZ_FENDER_Z + 5.0])
                    cube([30.0, MHWZ_HULL_LEN + 2.0, 10.0], center = true);
            }

            for (side = [-1, 1]) {
                mhwz_fender_wedge(side = side);
            }
        }

        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([24, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([24, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([24, slot_len, 0.02], center = true);
            }
        }
    }
}

module mhwz_split_treads() {
    bridge_yc  = (MHWZ_BRIDGE_Y1 + MHWZ_BRIDGE_Y2) / 2;
    bridge_len = MHWZ_BRIDGE_Y2 - MHWZ_BRIDGE_Y1;
    chamfer    = 0.35;

    scale(ARMOR_SCALE)
    union() {
        difference() {
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MHWZ_SPONSON_X, 0, 0])
                            mhwz_track_sponson(side = side);
                    }
                }
                translate([0, 0, MHWZ_TREAD_Z / 2])
                    cube([30.0, MHWZ_HULL_LEN + 2.0, MHWZ_TREAD_Z], center = true);
            }

            translate([0, 0, MHWZ_TREAD_Z / 2 + 0.5])
                cube([MHWZ_SPLIT_X * 2, MHWZ_HULL_LEN + 2.0, MHWZ_TREAD_Z + 2.0], center = true);

            for (side = [-1, 1]) {
                mhwz_fender_wedge(
                    side  = side,
                    x_in  = 5.2,
                    x_bot = MHWZ_SPLIT_X + 0.05,
                    x_top = 9.00,
                    y_bot = 11.1,
                    y_top = 13.9,
                    z_bot = MHWZ_BRIDGE_H,
                    z_top = MHWZ_TREAD_Z + 0.15
                );
            }
        }

        hull() {
            translate([0, bridge_yc, (MHWZ_BRIDGE_H - chamfer) / 2])
                cube([MHWZ_SPONSON_X * 2 + 1.2, bridge_len, MHWZ_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, MHWZ_BRIDGE_H - 0.01])
                cube([MHWZ_SPONSON_X * 2 + 1.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    mobile_howitzer();
} else if (PART == "split_body") {
    mhwz_split_body();
} else if (PART == "split_treads") {
    mhwz_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() mhwz_split_body();
    color(PREVIEW_GRAY) render() mhwz_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 10])
        color(PREVIEW_GOLD) mhwz_split_body();
    color(PREVIEW_GRAY) mhwz_split_treads();
} else if (PART == "print_plate") {
    translate([-15, 0, 0])
        color(PREVIEW_GOLD) mhwz_split_body();
    translate([15, 0, 0])
        color(PREVIEW_GRAY) mhwz_split_treads();
}
