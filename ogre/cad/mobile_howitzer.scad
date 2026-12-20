// Baseless Mobile Howitzer (MHWZ: 6/6 D2 M1, 2 AU) — Wide Open Tracked Gun Carriage Edition
// Inspired directly by the 6th Edition counter chits: broad, squat, lightly armored open-deck
// tracked artillery platform (~23.8 x 31.2 x 23.4 mm post-scale), offset front-left driver cab,
// wide front engine louvers, open flatbed crew deck with low stowage rails, broad rear recoil
// spade, and an OPEN-MOUNTED exposed heavy siege cannon on twin trunnion cheeks.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold wide open carriage deck + fenders + open trunnion siege gun (z=0)
//   - "split_treads" : Gray wide tracked carriage sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold carriage/gun + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Mobile Howitzer wide carriage dimensions (pre-scale) — broad & squat like the 6th Ed. chits!
MHWZ_HULL_LEN   = 30.0;
MHWZ_SPONSON_W  = 5.8;
MHWZ_SPONSON_X  = 9.6;   // 25.0 mm total width pre-scale (~23.75 mm post-scale!)
MHWZ_SPONSON_H  = 6.0;   // Low open flatbed carriage deck height
MHWZ_GUN_ELEV   = 28;    // Elevated siege artillery angle (deg)

// Split-assembly tolerances (pre-scale so post-scale is exact)
MHWZ_FIT_CLEAR  = 0.20 / ARMOR_SCALE;
MHWZ_Z_CLEAR    = 0.30 / ARMOR_SCALE;
MHWZ_SPLIT_X    = 7.20;
MHWZ_FENDER_Z   = 4.20;
MHWZ_TREAD_Z    = 4.08;
MHWZ_BRIDGE_Y1  = -7.5;
MHWZ_BRIDGE_Y2  =  7.5;
MHWZ_BRIDGE_H   =  1.8;

module mhwz_track_sponson(side = 1, w = MHWZ_SPONSON_W, len = MHWZ_HULL_LEN, h = MHWZ_SPONSON_H) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.4])
                    cube([w - 0.8, len - 5.2, 0.8], center = true);
                translate([0, 0, 2.8])
                    cube([w, len, 2.0], center = true);
                translate([0, 0, h - 0.5])
                    cube([w - 1.1, len - 2.4, 1.0], center = true);
            }
            // Light stamped fender ribs along top of wide tracks
            for (iy = [-10.8 : 3.6 : 10.8]) {
                translate([0, iy, h + 0.08])
                    cube([w - 1.6, 1.4, 0.8], center = true);
            }
        }
        // 5 exposed road-wheel / bogie recesses along outer track flank
        for (iy = [-9.6 : 4.8 : 9.6]) {
            translate([side * (w/2 - 0.15), iy, 2.7])
                cube([1.3, 2.5, 1.8], center = true);
        }
    }
}

// Broad open-deck tracked carriage + offset driver cab + wide rear recoil spade + open trunnion siege gun
module mhwz_core_raw(max_lower_x = 14.0) {
    hull_len  = MHWZ_HULL_LEN;
    sponson_x = MHWZ_SPONSON_X;
    sponson_h = MHWZ_SPONSON_H;

    union() {
        // 1. Broad, Squat, Low Open-Deck Gun Carriage Chassis (6th Ed. chit silhouette!)
        difference() {
            hull() {
                translate([0, 0, 0.4])
                    cube([sponson_x * 2 - 2.2, hull_len - 5.2, 0.8], center = true);
                translate([0, 0, 3.0])
                    cube([sponson_x * 2 - 1.6, hull_len - 1.0, 2.0], center = true);
                translate([0, 0, sponson_h - 0.5])
                    cube([sponson_x * 2 - 1.8, hull_len - 3.4, 1.0], center = true);
            }
            if (max_lower_x < 12.0) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 6.0), 0, MHWZ_FENDER_Z / 2 - 0.05])
                        cube([12.0, hull_len + 4.0, MHWZ_FENDER_Z + 0.1], center = true);
                }
            }
        }

        // Compact low offset front-left armored driver's cab
        translate([-5.4, 8.2, sponson_h + 1.1]) {
            difference() {
                hull() {
                    cube([5.4, 6.4, 2.2], center = true);
                    translate([0, -0.5, 1.3]) cube([4.4, 4.6, 1.0], center = true);
                }
                translate([0, 3.0, 0.4])
                    cube([3.4, 1.2, 1.0], center = true);
            }
        }

        // Wide low front-right engine louver deck & radiator grill
        translate([4.8, 8.2, sponson_h + 0.45]) {
            cube([6.6, 6.4, 1.0], center = true);
            for (dy = [-2.0, 0.0, 2.0])
                translate([0, dy, 0.65])
                    cube([5.4, 1.1, 0.5], center = true);
        }

        // Chunky open A-frame barrel travel-lock support on front prow centerline
        translate([0, 12.2, sponson_h + 0.8]) {
            for (sx = [-2.0, 2.0]) {
                hull() {
                    translate([sx * 1.15, -0.2, -0.4]) cube([1.4, 1.8, 1.2], center = true);
                    translate([sx * 0.90,  0.1,  1.6]) cube([1.2, 1.4, 1.2], center = true);
                }
            }
            translate([0, 0.0, 0.8])
                cube([4.8, 1.4, 1.0], center = true);
        }

        // Wide open flatbed crew-deck side stowage rails & rear ready-ammo lockers (open deck!)
        for (side = [-1, 1]) {
            translate([side * 8.4, -4.6, sponson_h + 0.85])
                cube([1.8, 15.2, 1.8], center = true);
            translate([side * 7.6, -10.8, sponson_h + 1.35])
                cube([3.2, 3.6, 2.8], center = true);
        }

        // Broad Rear Ground-Anchored Hydraulic Recoil Spade Blade & Twin Struts (classic SPG tail!)
        hull() {
            translate([0, -hull_len/2 + 1.4, 2.8]) cube([12.6, 1.8, 3.8], center = true);
            translate([0, -hull_len/2 - 1.2, 2.6]) cube([13.2, 1.8, 4.4], center = true);
        }
        for (sx = [-4.6, 4.6]) {
            hull() {
                translate([sx, -hull_len/2 + 3.2, 5.2]) cube([2.0, 2.6, 1.8], center = true);
                translate([sx, -hull_len/2 - 0.8, 3.8]) cube([2.0, 1.8, 2.2], center = true);
            }
        }

        // 2. OPEN-MOUNTED Heavy Siege Artillery Carriage on Wide Flatbed Deck (NO enclosed turret!)
        translate([0, -4.0, sponson_h - 0.2]) {
            // Broad open circular traverse ring seated flat on rear flatbed deck
            cylinder(h = 1.5, r1 = 6.8, r2 = 6.4, $fn = 36);
            // Central pedestal pivot column
            translate([0, 0, 1.2])
                cylinder(h = 2.6, r1 = 4.4, r2 = 3.8, $fn = 24);

            // Twin sculpted OPEN trunnion stanchion arms flanking the exposed gun cradle
            for (side = [-1, 1]) {
                hull() {
                    translate([side * 4.2, -1.0, 1.8]) cube([2.4, 7.8, 2.4], center = true);
                    translate([side * 4.0,  0.4, 5.6]) cube([2.3, 5.6, 3.0], center = true);
                    translate([side * 3.7,  1.2, 7.8]) cube([2.1, 3.8, 2.2], center = true);
                }
                // Compact light open-top cheek gun-shield wings
                hull() {
                    translate([side * 5.6,  2.2, 5.4]) cube([1.6, 3.2, 5.2], center = true);
                    translate([side * 6.2,  3.6, 6.2]) cube([1.4, 1.8, 4.4], center = true);
                }
                // Exposed side elevation gear-arc quadrant housing
                translate([side * 4.9, -1.8, 5.2])
                    rotate([0, 90, 0])
                        cylinder(h = 1.5, r = 2.1, center = true, $fn = 16);
            }

            // Heavy trunnion axle beam bridging both open stanchions & carrying the gun cradle
            translate([0, 1.2, 7.0])
                rotate([0, 90, 0])
                    cylinder(h = 9.0, r = 1.95, center = true, $fn = 16);

            // 3. Exposed Heavy Siege Artillery Gun, Recoil Cradle & Rear Breech Block (28 deg!)
            translate([0, 1.2, 7.2]) {
                rotate([MHWZ_GUN_ELEV, 0, 0]) {
                    rotate([-90, 0, 0]) {
                        // Exposed heavy rear breech block & sliding recoil cradle rail
                        translate([0, 0, -6.2]) {
                            rotate([0, 0, 22.5])
                                cylinder(h = 6.6, r1 = 2.6, r2 = 2.8, $fn = 8);
                            translate([0, 0, -1.0])
                                cylinder(h = 1.2, r1 = 1.75, r2 = 2.15, $fn = 12);
                            translate([0, 1.85, 3.2])
                                cube([4.0, 1.8, 9.6], center = true);
                        }

                        // Massive Forward Siege Artillery Barrel
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    cylinder(h = 8.2, r1 = 2.50, r2 = 2.20, $fn = 12);
                                    translate([0, 0, 8.0])
                                        cylinder(h = 11.4, r1 = 1.92, r2 = 1.76, $fn = 12);
                                    translate([0, 0, 17.8])
                                        cylinder(h = 2.8, r1 = 2.60, r2 = 2.42, $fn = 8);
                                }
                                translate([0, 0, 19.4])
                                    cylinder(h = 1.4, r = 1.10, $fn = 24);
                            }
                        }

                        // Twin prominent exposed hydraulic recoil/recuperator cylinders flanking cradle
                        for (rx = [-1.60, 1.60]) {
                            translate([rx, 2.0, -3.2])
                                cylinder(h = 14.8, r = 0.88, $fn = 12);
                        }
                        // Upper recuperator cylinder riding cleanly atop breech jacket
                        translate([0, -2.30, -2.0])
                            cylinder(h = 10.0, r = 0.88, $fn = 12);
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
        mhwz_core_raw(max_lower_x = 14.0);
    }
}

// Self-supporting 45-deg tapered wedge under each gold top fender
module mhwz_fender_wedge(side = 1, x_in = 6.2, x_bot = 6.99, x_top = 9.70, y_bot = 10.2, y_top = 12.6, z_bot = MHWZ_BRIDGE_H, z_top = MHWZ_FENDER_Z + 0.2) {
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
                    cube([34.0, MHWZ_HULL_LEN + 2.0, 10.0], center = true);
            }

            for (side = [-1, 1]) {
                mhwz_fender_wedge(side = side);
            }
        }

        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([28, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([28, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([28, slot_len, 0.02], center = true);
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
                    cube([34.0, MHWZ_HULL_LEN + 2.0, MHWZ_TREAD_Z], center = true);
            }

            translate([0, 0, MHWZ_TREAD_Z / 2 + 0.5])
                cube([MHWZ_SPLIT_X * 2, MHWZ_HULL_LEN + 2.0, MHWZ_TREAD_Z + 2.0], center = true);

            for (side = [-1, 1]) {
                mhwz_fender_wedge(
                    side  = side,
                    x_in  = 6.6,
                    x_bot = MHWZ_SPLIT_X + 0.05,
                    x_top = 9.90,
                    y_bot = 10.5,
                    y_top = 12.9,
                    z_bot = MHWZ_BRIDGE_H,
                    z_top = MHWZ_TREAD_Z + 0.15
                );
            }
        }

        hull() {
            translate([0, bridge_yc, (MHWZ_BRIDGE_H - chamfer) / 2])
                cube([MHWZ_SPONSON_X * 2 + 1.4, bridge_len, MHWZ_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, MHWZ_BRIDGE_H - 0.01])
                cube([MHWZ_SPONSON_X * 2 + 1.4, bridge_len - 2 * chamfer, 0.02], center = true);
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
    translate([-16, 0, 0])
        color(PREVIEW_GOLD) mhwz_split_body();
    translate([16, 0, 0])
        color(PREVIEW_GRAY) mhwz_split_treads();
}
