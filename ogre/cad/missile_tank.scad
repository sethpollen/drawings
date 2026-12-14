// Baseless Missile Tank (3/4 D2 M2) — Faceted Low-Turret Edition (Void-Free)
// Restores the classic sloped forward glacis prow, triple rear engine blocks, and
// beveled turret saddle, while filling only the invisible trapped voids behind and
// underneath the tilted turret so it slices cleanly and fast.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default, unchanged)
//   - "split_body"   : Gold central hull, M1-style top track armor plates, turret & integral
//                      missiles, with recessed underside channel for the tread cradle (z=0)
//   - "split_treads" : Lower gray tracks joined by a wide flat under-hull bridge for generous
//                      gluing surface area (support-free on z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 32;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Missile Tank dimensions (pre-scale)
MSL_HULL_LEN   = 27.0;
MSL_SPONSON_W  = 5.4;
MSL_SPONSON_X  = 7.8;  // 21.0 mm outer width (pre-scale)
MSL_SPONSON_H  = 7.0;

// Split-assembly tolerances (pre-scale so post-scale is exact)
MSL_FIT_CLEAR  = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY glue clearance per side
MSL_Z_CLEAR    = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside bridge ceiling
MSL_SPLIT_X    = 5.60;               // Inner vertical tread plane for lower belly
MSL_FENDER_Z   = 5.00;               // Horizontal M1-style armor skirt seam (gold top fender >= 5.00)
MSL_TREAD_Z    = 4.88;               // Top rim of gray treads (0.11 mm hairline glue seam below fender)
MSL_BRIDGE_Y1  = -6.5;               // Rear edge of wide under-hull joining bridge (13.0 mm pre-scale)
MSL_BRIDGE_Y2  =  6.5;               // Front edge of wide under-hull joining bridge
MSL_BRIDGE_H   =  2.0;               // Bridge thickness on z=0 (~1.90 mm post-scale)

module msl_track_sponson(side = 1, w = MSL_SPONSON_W, len = MSL_HULL_LEN, h = MSL_SPONSON_H) {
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

// Central hull + glacis + rear deck + turret + launcher pod + integral missiles (pre-scale, without treads)
module missile_tank_core_raw(max_lower_x = 12.0) {
    hull_len  = MSL_HULL_LEN;
    sponson_x = MSL_SPONSON_X;

    union() {
        // 2. Central armored hull + sloped forward glacis prow + triple rear engine deck
        //    Lower belly (< MSL_FENDER_Z) trimmed to clear gray treads; upper deck stays full width!
        difference() {
            union() {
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
            }
            if (max_lower_x < 10.5) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 5.0), 0, MSL_FENDER_Z / 2 - 0.05])
                        cube([10.0, hull_len + 4.0, MSL_FENDER_Z + 0.1], center = true);
                }
            }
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

// Self-supporting ~48-deg tapered wedge under each M1-style gold top armor fender
// (nests into the matching recessed cradle pocket in missile_tank_split_treads)
module msl_fender_wedge(side = 1, x_in = 4.8, x_bot = 5.39, x_top = 8.90, y_bot1 = -9.2, y_bot2 = 9.2, y_top1 = -11.75, y_top2 = 11.55, z_bot = MSL_BRIDGE_H, z_top = MSL_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, (y_bot1 + y_bot2) / 2, z_bot + 0.01])
            cube([x_bot - x_in, y_bot2 - y_bot1, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, (y_top1 + y_top2) / 2, z_top - 0.01])
            cube([x_top - x_in, y_top2 - y_top1, 0.02], center = true);
    }
}

// Original one-piece Missile Tank (unchanged geometry)
module missile_tank() {
    scale(ARMOR_SCALE)
    union() {
        // 1. Lowered twin armored track sponsons
        for (side = [-1, 1]) {
            translate([side * MSL_SPONSON_X, 0, 0])
                msl_track_sponson(side = side, w = MSL_SPONSON_W, len = MSL_HULL_LEN, h = MSL_SPONSON_H);
        }

        missile_tank_core_raw(max_lower_x = 12.0);
    }
}

// Split Body: gold central hull + M1-style gold top track armor plates & fender lugs + turret
// with integral missiles and recessed underside channel for the wide tread cradle bridge
module missile_tank_split_body() {
    slot_yc  = (MSL_BRIDGE_Y1 + MSL_BRIDGE_Y2) / 2;
    slot_len = (MSL_BRIDGE_Y2 - MSL_BRIDGE_Y1) + 2 * MSL_FIT_CLEAR;
    slot_h   = MSL_BRIDGE_H + MSL_Z_CLEAR;
    entry_c  = 0.35; // Anti-elephant's-foot chamfer along underside channel entry edges

    scale(ARMOR_SCALE)
    difference() {
        union() {
            // Central hull + turret + integral missiles (lower belly trimmed to clear gray treads)
            missile_tank_core_raw(max_lower_x = MSL_SPLIT_X - MSL_FIT_CLEAR);

            // Gold M1-style top armored fender plates, fender lugs & front mudguards (z >= MSL_FENDER_Z)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MSL_SPONSON_X, 0, 0])
                            msl_track_sponson(side = side, w = MSL_SPONSON_W, len = MSL_HULL_LEN, h = MSL_SPONSON_H);
                    }
                }
                translate([0, 0, MSL_FENDER_Z + 5.0])
                    cube([30.0, MSL_HULL_LEN + 2.0, 10.0], center = true);
            }

            // Hidden ~48-deg self-supporting underside wedges bridging central hull out under gold fenders
            for (side = [-1, 1]) {
                msl_fender_wedge(side = side);
            }
        }

        // Recessed under-hull channel accepting the wide tread cradle bridge (~12.75 mm post-scale span)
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

// Split Treads Cradle: lower gray tracks (visible on sides, front/rear ends & bottom) joined by
// a wide flat bed-seated under-hull bridge, with recessed 48-deg cradle pockets for the gold fenders
module missile_tank_split_treads() {
    bridge_yc  = (MSL_BRIDGE_Y1 + MSL_BRIDGE_Y2) / 2;
    bridge_len = MSL_BRIDGE_Y2 - MSL_BRIDGE_Y1;
    chamfer    = 0.35; // Top lead-in bevel so the hull drops smoothly onto the bridge

    scale(ARMOR_SCALE)
    union() {
        difference() {
            // Lower portion of both track sponsons (z = 0..MSL_TREAD_Z, preserving all mud chutes & ends)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * MSL_SPONSON_X, 0, 0])
                            msl_track_sponson(side = side, w = MSL_SPONSON_W, len = MSL_HULL_LEN, h = MSL_SPONSON_H);
                    }
                }
                translate([0, 0, MSL_TREAD_Z / 2])
                    cube([30.0, MSL_HULL_LEN + 2.0, MSL_TREAD_Z], center = true);
            }

            // Inner vertical clearance channel for the gold central hull belly
            translate([0, 0, MSL_TREAD_Z / 2 + 0.5])
                cube([MSL_SPLIT_X * 2, MSL_HULL_LEN + 2.0, MSL_TREAD_Z + 2.0], center = true);

            // Recessed 48-deg self-centering cradle pockets (keeps solid gray front, rear & outer track walls!)
            for (side = [-1, 1]) {
                msl_fender_wedge(
                    side   = side,
                    x_in   = 5.2,
                    x_bot  = MSL_SPLIT_X + 0.05,
                    x_top  = 9.05,
                    y_bot1 = -9.5,
                    y_bot2 =  9.5,
                    y_top1 = -12.05,
                    y_top2 =  11.85,
                    z_bot  = MSL_BRIDGE_H,
                    z_top  = MSL_TREAD_Z + 0.15
                );
            }
        }

        // Wide flat-on-z=0 joining bridge spanning continuously between both track sponsons
        hull() {
            translate([0, bridge_yc, (MSL_BRIDGE_H - chamfer) / 2])
                cube([MSL_SPONSON_X * 2 + 1.2, bridge_len, MSL_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, MSL_BRIDGE_H - 0.01])
                cube([MSL_SPONSON_X * 2 + 1.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    missile_tank();
} else if (PART == "split_body") {
    missile_tank_split_body();
} else if (PART == "split_treads") {
    missile_tank_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() missile_tank_split_body();
    color(PREVIEW_GRAY) render() missile_tank_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 9])
        color(PREVIEW_GOLD) missile_tank_split_body();
    color(PREVIEW_GRAY) missile_tank_split_treads();
} else if (PART == "print_plate") {
    translate([-13, 0, 0])
        color(PREVIEW_GOLD) missile_tank_split_body();
    translate([13, 0, 0])
        color(PREVIEW_GRAY) missile_tank_split_treads();
}
