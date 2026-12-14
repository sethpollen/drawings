// Baseless Heavy Tank (4/2 D3 M3) — Solid Flat-Deck Hull Edition
// Lowered armored treads (~7.2 mm), SOLID FLAT LEVEL HULL DECK flush between
// the tops of the treads (no front trough gap!), raised independent turret with
// overhanging rear bustle, and heavy octagonal railgun with sturdy underside fillet.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default, unchanged)
//   - "split_body"   : Central armored hull + turret + railgun with recessed underside
//                      channel for the tread cradle (flat on z=0)
//   - "split_treads" : Both armored track sponsons joined by a flat under-hull bridge
//                      so they print as one piece & self-align when glued (support-free on z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Heavy Tank dimensions (pre-scale)
HT_HULL_LEN   = 31.0;
HT_SPONSON_W  = 5.2;
HT_SPONSON_X  = 6.8;  // 18.8 mm total width (pre-scale)
HT_SPONSON_H  = 7.2;

// Split-assembly tolerances (pre-scale so post-scale is exact)
HT_FIT_CLEAR  = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY glue clearance per side
HT_Z_CLEAR    = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside bridge ceiling
HT_SPLIT_X    = 5.00;               // Inner vertical tread plane for lower belly
HT_FENDER_Z   = 5.00;               // Horizontal M1-style armor skirt seam (gold top fender >= 5.00)
HT_TREAD_Z    = 4.88;               // Top rim of gray treads (0.11 mm hairline glue seam below fender)
HT_BRIDGE_Y1  = -7.5;               // Rear edge of wide under-hull joining bridge (15.0 mm pre-scale)
HT_BRIDGE_Y2  =  7.5;               // Front edge of wide under-hull joining bridge
HT_BRIDGE_H   =  2.0;               // Bridge thickness on z=0 (~1.90 mm post-scale)

module track_sponson(side = 1, w = HT_SPONSON_W, len = HT_HULL_LEN, h = HT_SPONSON_H) {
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

// Central hull + cooling vents + turret + railgun (pre-scale, without track sponsons)
module heavy_tank_core_raw(max_lower_x = 10.0) {
    hull_len  = HT_HULL_LEN;
    sponson_x = HT_SPONSON_X;
    sponson_h = HT_SPONSON_H;

    union() {
        // 2. Solid, Flat, Level Central Armored Hull Flush with Top of Treads (z = 7.2 mm!)
        //    Lower belly (< HT_FENDER_Z) trimmed to clear gray treads; upper deck stays full width!
        difference() {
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
            if (max_lower_x < 9.5) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 5.0), 0, HT_FENDER_Z / 2 - 0.05])
                        cube([10.0, hull_len + 4.0, HT_FENDER_Z + 0.1], center = true);
                }
            }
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

// Original one-piece Heavy Tank (unchanged geometry)
module heavy_tank() {
    scale(ARMOR_SCALE)
    union() {
        // 1. Twin lowered heavy armored track sponsons
        for (side = [-1, 1]) {
            translate([side * HT_SPONSON_X, 0, 0])
                track_sponson(side = side, w = HT_SPONSON_W, len = HT_HULL_LEN, h = HT_SPONSON_H);
        }
        heavy_tank_core_raw(max_lower_x = 10.0);
    }
}

// Self-supporting ~48-deg tapered wedge under each M1-style gold top armor fender
// (nests into the matching recessed cradle pocket in heavy_tank_split_treads)
module ht_fender_wedge(side = 1, x_in = 4.2, x_bot = 4.79, x_top = 8.05, y_bot = 10.6, y_top = 13.25, z_bot = HT_BRIDGE_H, z_top = HT_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

// Split Body: gold central hull + M1-style gold top track armor plates & fender lugs + turret + gun
module heavy_tank_split_body() {
    slot_yc  = (HT_BRIDGE_Y1 + HT_BRIDGE_Y2) / 2;
    slot_len = (HT_BRIDGE_Y2 - HT_BRIDGE_Y1) + 2 * HT_FIT_CLEAR;
    slot_h   = HT_BRIDGE_H + HT_Z_CLEAR;
    entry_c  = 0.35; // Anti-elephant's-foot chamfer along underside channel entry edges

    scale(ARMOR_SCALE)
    difference() {
        union() {
            // Central hull + turret + gun (lower belly trimmed to clear gray treads)
            heavy_tank_core_raw(max_lower_x = HT_SPLIT_X - HT_FIT_CLEAR);

            // Gold M1-style top armored fender plates & fender lugs covering both treads (z >= HT_FENDER_Z)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * HT_SPONSON_X, 0, 0])
                            track_sponson(side = side, w = HT_SPONSON_W, len = HT_HULL_LEN, h = HT_SPONSON_H);
                    }
                }
                translate([0, 0, HT_FENDER_Z + 5.0])
                    cube([30.0, HT_HULL_LEN + 2.0, 10.0], center = true);
            }

            // Hidden ~48-deg self-supporting underside wedges bridging central hull out under gold fenders
            for (side = [-1, 1]) {
                ht_fender_wedge(side = side);
            }
        }

        // Recessed under-hull channel accepting the tread cradle bridge (~7.05 mm post-scale span)
        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([22, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([22, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([22, slot_len, 0.02], center = true);
            }
        }
    }
}

// Split Treads Cradle: lower gray tracks (visible on sides, front/rear ends & bottom) joined by
// a flat bed-seated under-hull bridge, with recessed 48-deg cradle pockets for the gold fenders
module heavy_tank_split_treads() {
    bridge_yc  = (HT_BRIDGE_Y1 + HT_BRIDGE_Y2) / 2;
    bridge_len = HT_BRIDGE_Y2 - HT_BRIDGE_Y1;
    chamfer    = 0.35; // Top lead-in bevel so the main body drops smoothly onto the bridge

    scale(ARMOR_SCALE)
    union() {
        difference() {
            // Lower portion of both track sponsons (z = 0..HT_TREAD_Z, preserving all mud chutes & ends)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * HT_SPONSON_X, 0, 0])
                            track_sponson(side = side, w = HT_SPONSON_W, len = HT_HULL_LEN, h = HT_SPONSON_H);
                    }
                }
                translate([0, 0, HT_TREAD_Z / 2])
                    cube([30.0, HT_HULL_LEN + 2.0, HT_TREAD_Z], center = true);
            }

            // Inner vertical clearance channel for the gold central hull belly
            translate([0, 0, HT_TREAD_Z / 2 + 0.5])
                cube([HT_SPLIT_X * 2, HT_HULL_LEN + 2.0, HT_TREAD_Z + 2.0], center = true);

            // Recessed 48-deg self-centering cradle pockets (keeps solid gray front, rear & outer track walls!)
            for (side = [-1, 1]) {
                ht_fender_wedge(
                    side  = side,
                    x_in  = 4.6,
                    x_bot = HT_SPLIT_X + 0.05,
                    x_top = 8.20,
                    y_bot = 10.9,
                    y_top = 13.55,
                    z_bot = HT_BRIDGE_H,
                    z_top = HT_TREAD_Z + 0.15
                );
            }
        }

        // Solid flat-on-z=0 joining bridge spanning continuously between both track sponsons
        hull() {
            translate([0, bridge_yc, (HT_BRIDGE_H - chamfer) / 2])
                cube([HT_SPONSON_X * 2 + 1.2, bridge_len, HT_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, HT_BRIDGE_H - 0.01])
                cube([HT_SPONSON_X * 2 + 1.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    heavy_tank();
} else if (PART == "split_body") {
    heavy_tank_split_body();
} else if (PART == "split_treads") {
    heavy_tank_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() heavy_tank_split_body();
    color(PREVIEW_GRAY) render() heavy_tank_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 9])
        color(PREVIEW_GOLD) heavy_tank_split_body();
    color(PREVIEW_GRAY) heavy_tank_split_treads();
} else if (PART == "print_plate") {
    translate([-13, 0, 0])
        color(PREVIEW_GOLD) heavy_tank_split_body();
    translate([13, 0, 0])
        color(PREVIEW_GRAY) heavy_tank_split_treads();
}
