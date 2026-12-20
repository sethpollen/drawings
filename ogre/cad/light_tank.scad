// Baseless Light Tank (LT: 2/2 D2 M3, 0.5 AU) — Nimble Scout Tank Edition
// Deliberately compact, short, low-slung hull (~14.4 x 23.8 x 11.6 mm post-scale)
// so it reads immediately as a 0.5 AU light scout next to the 19.3 x 32.7 mm Heavy Tank.
// Sloped scout glacis, sleek forward-set faceted scout turret (no bulky rear bustle or
// heavy ERA cheeks), and a short chunky octagonal autocannon/light railgun.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Compact gold hull + top fenders + scout turret + gun (z=0)
//   - "split_treads" : Compact gray track sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Light Tank dimensions (pre-scale)
LT_HULL_LEN   = 22.0;
LT_SPONSON_W  = 4.0;
LT_SPONSON_X  = 5.6;   // 15.2 mm total width pre-scale (~14.4 mm post-scale)
LT_SPONSON_H  = 5.4;

// Split-assembly tolerances (pre-scale so post-scale is exact)
LT_FIT_CLEAR  = 0.20 / ARMOR_SCALE;
LT_Z_CLEAR    = 0.30 / ARMOR_SCALE;
LT_SPLIT_X    = 4.10;
LT_FENDER_Z   = 3.80;
LT_TREAD_Z    = 3.68;
LT_BRIDGE_Y1  = -5.5;
LT_BRIDGE_Y2  =  5.5;
LT_BRIDGE_H   =  1.6;

module lt_track_sponson(side = 1, w = LT_SPONSON_W, len = LT_HULL_LEN, h = LT_SPONSON_H) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.4])
                    cube([w - 0.7, len - 4.4, 0.8], center = true);
                translate([0, 0, 2.6])
                    cube([w, len, 1.8], center = true);
                translate([0, 0, h - 0.5])
                    cube([w - 1.0, len - 2.2, 1.0], center = true);
            }
            // Compact fender armor lugs
            for (iy = [-7.2 : 3.6 : 7.2]) {
                translate([0, iy, h + 0.08])
                    cube([w - 1.3, 1.5, 0.8], center = true);
            }
        }
        // 3 recessed bogie pockets along outer flank
        for (iy = [-5.6, 0, 5.6]) {
            translate([side * (w/2 - 0.15), iy, 2.5])
                cube([1.2, 2.4, 1.6], center = true);
        }
    }
}

// Compact central hull + sloped glacis + nimble scout turret + autocannon
module lt_core_raw(max_lower_x = 9.0) {
    hull_len  = LT_HULL_LEN;
    sponson_x = LT_SPONSON_X;
    sponson_h = LT_SPONSON_H;

    union() {
        // 1. Sleek Compact Central Armored Hull with Sloped Front Glacis
        difference() {
            hull() {
                translate([0, 0, 0.4])
                    cube([sponson_x * 2 - 1.6, hull_len - 4.4, 0.8], center = true);
                translate([0, 0.2, 2.8])
                    cube([sponson_x * 2 - 1.2, hull_len - 0.8, 1.8], center = true);
                translate([0, -0.8, sponson_h - 0.5])
                    cube([sponson_x * 2 - 1.6, hull_len - 4.2, 1.0], center = true);
            }
            if (max_lower_x < 8.5) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 4.5), 0, LT_FENDER_Z / 2 - 0.05])
                        cube([9.0, hull_len + 4.0, LT_FENDER_Z + 0.1], center = true);
                }
            }
        }

        // Rear engine deck louver
        translate([0, -7.8, sponson_h + 0.35])
            cube([6.2, 2.6, 0.8], center = true);

        // 2. Nimble Forward-Set Faceted Scout Turret (compact, no heavy ERA/bustle!)
        translate([0, -0.4, sponson_h - 0.25]) {
            cylinder(h = 1.0, r = 3.8);

            translate([0, 0, 0.85]) {
                // Sleek tapered wedge turret
                hull() {
                    translate([0, -0.4, 0.7]) cube([8.6, 6.2, 1.4], center = true);
                    translate([0,  3.2, 1.1]) cube([5.4, 2.6, 2.0], center = true);
                    translate([0, -0.4, 3.6]) cube([6.8, 6.2, 1.4], center = true);
                    translate([0,  2.4, 3.3]) cube([4.4, 2.2, 1.2], center = true);
                }
                // Compact stubby rear stowage/radio box (much smaller than Heavy Tank bustle)
                hull() {
                    translate([0, -3.2, 0.2]) cube([5.4, 1.8, 0.8], center = true);
                    translate([0, -4.2, 2.4]) cube([5.8, 2.4, 2.4], center = true);
                }
                // Low scout commander hatch & compact recon optics blister
                translate([-1.2, -0.8, 4.3])
                    cylinder(h = 1.2, r1 = 1.65, r2 = 1.35);
                translate([1.8, 0.8, 4.2])
                    cube([1.6, 2.0, 1.2], center = true);

                // 3. Compact Breech Block Seated to Hull + Snappy Light Autocannon (Ø >= 2.4 mm!)
                translate([0, 3.8, 1.3])
                    cube([3.8, 3.4, 4.2], center = true);
                hull() {
                    translate([0, 4.2, 1.1]) cube([3.2, 2.8, 3.6], center = true);
                    translate([0, 7.2, 1.3]) cube([2.0, 2.8, 1.2], center = true);
                    translate([0, 5.2, -0.35]) cube([2.8, 3.8, 0.8], center = true);
                }
                translate([0, 4.6, 2.2])
                    rotate([-90, 0, 0])
                        rotate([0, 0, 22.5]) {
                            difference() {
                                union() {
                                    cylinder(h = 4.2, r1 = 1.55, r2 = 1.42, $fn = 8);
                                    translate([0, 0, 4.0])
                                        cylinder(h = 4.4, r1 = 1.32, r2 = 1.25, $fn = 8);
                                    // Crisp stepped muzzle flash-hider collar
                                    translate([0, 0, 7.6])
                                        cylinder(h = 1.7, r1 = 1.65, r2 = 1.55, $fn = 8);
                                }
                                translate([0, 0, 8.4])
                                    cylinder(h = 1.1, r = 0.72, $fn = 18);
                            }
                        }
            }
        }
    }
}

module light_tank() {
    scale(ARMOR_SCALE)
    union() {
        for (side = [-1, 1]) {
            translate([side * LT_SPONSON_X, 0, 0])
                lt_track_sponson(side = side);
        }
        lt_core_raw(max_lower_x = 9.0);
    }
}

// Self-supporting ~44-deg tapered wedge under each gold top fender
module lt_fender_wedge(side = 1, x_in = 3.3, x_bot = 3.89, x_top = 6.20, y_bot = 6.8, y_top = 8.8, z_bot = LT_BRIDGE_H, z_top = LT_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

module lt_split_body() {
    slot_yc  = (LT_BRIDGE_Y1 + LT_BRIDGE_Y2) / 2;
    slot_len = (LT_BRIDGE_Y2 - LT_BRIDGE_Y1) + 2 * LT_FIT_CLEAR;
    slot_h   = LT_BRIDGE_H + LT_Z_CLEAR;
    entry_c  = 0.30;

    scale(ARMOR_SCALE)
    difference() {
        union() {
            lt_core_raw(max_lower_x = LT_SPLIT_X - LT_FIT_CLEAR);

            // Gold top fender plates covering both treads (z >= LT_FENDER_Z)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * LT_SPONSON_X, 0, 0])
                            lt_track_sponson(side = side);
                    }
                }
                translate([0, 0, LT_FENDER_Z + 4.0])
                    cube([24.0, LT_HULL_LEN + 2.0, 8.0], center = true);
            }

            for (side = [-1, 1]) {
                lt_fender_wedge(side = side);
            }
        }

        // Recessed under-hull channel accepting the tread cradle bridge
        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([18, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([18, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([18, slot_len, 0.02], center = true);
            }
        }
    }
}

module lt_split_treads() {
    bridge_yc  = (LT_BRIDGE_Y1 + LT_BRIDGE_Y2) / 2;
    bridge_len = LT_BRIDGE_Y2 - LT_BRIDGE_Y1;
    chamfer    = 0.30;

    scale(ARMOR_SCALE)
    union() {
        difference() {
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * LT_SPONSON_X, 0, 0])
                            lt_track_sponson(side = side);
                    }
                }
                translate([0, 0, LT_TREAD_Z / 2])
                    cube([24.0, LT_HULL_LEN + 2.0, LT_TREAD_Z], center = true);
            }

            translate([0, 0, LT_TREAD_Z / 2 + 0.5])
                cube([LT_SPLIT_X * 2, LT_HULL_LEN + 2.0, LT_TREAD_Z + 2.0], center = true);

            for (side = [-1, 1]) {
                lt_fender_wedge(
                    side  = side,
                    x_in  = 3.6,
                    x_bot = LT_SPLIT_X + 0.05,
                    x_top = 6.38,
                    y_bot = 7.1,
                    y_top = 9.1,
                    z_bot = LT_BRIDGE_H,
                    z_top = LT_TREAD_Z + 0.15
                );
            }
        }

        hull() {
            translate([0, bridge_yc, (LT_BRIDGE_H - chamfer) / 2])
                cube([LT_SPONSON_X * 2 + 1.0, bridge_len, LT_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, LT_BRIDGE_H - 0.01])
                cube([LT_SPONSON_X * 2 + 1.0, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    light_tank();
} else if (PART == "split_body") {
    lt_split_body();
} else if (PART == "split_treads") {
    lt_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() lt_split_body();
    color(PREVIEW_GRAY) render() lt_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 8])
        color(PREVIEW_GOLD) lt_split_body();
    color(PREVIEW_GRAY) lt_split_treads();
} else if (PART == "print_plate") {
    translate([-11, 0, 0])
        color(PREVIEW_GOLD) lt_split_body();
    translate([11, 0, 0])
        color(PREVIEW_GRAY) lt_split_treads();
}
