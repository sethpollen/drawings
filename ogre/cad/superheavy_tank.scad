// Baseless Superheavy Tank (SHVY: 6*/3 + 2 AP, D5, M3) — Twin-Railgun Fortress Edition
// Wider, heavier armored chassis than Heavy Tank (~24.7 x 36.8 x 17.5 mm post-scale),
// twin front-glacis AP gun blisters (2 AP), massive wide angular turret with ERA cheeks,
// twin side-by-side heavy octagonal main railguns (split-fire 6*/3), and dual roof cupolas.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Central armored hull + M1-style top fenders + twin-gun turret (z=0)
//   - "split_treads" : Wide gray armored track sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Superheavy Tank dimensions (pre-scale)
SHVY_HULL_LEN   = 34.0;
SHVY_SPONSON_W  = 6.4;
SHVY_SPONSON_X  = 9.8;   // 26.0 mm total width pre-scale (~24.7 mm post-scale)
SHVY_SPONSON_H  = 7.8;

// Split-assembly tolerances (pre-scale so post-scale is exact)
SHVY_FIT_CLEAR  = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY glue clearance per side
SHVY_Z_CLEAR    = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside bridge ceiling
SHVY_SPLIT_X    = 7.40;               // Inner vertical tread plane for lower belly
SHVY_FENDER_Z   = 5.40;               // Horizontal armor skirt seam (gold top fender >= 5.40)
SHVY_TREAD_Z    = 5.28;               // Top rim of gray treads (0.11 mm hairline glue seam)
SHVY_BRIDGE_Y1  = -8.5;               // Rear edge of wide under-hull joining bridge (17.0 mm)
SHVY_BRIDGE_Y2  =  8.5;               // Front edge of wide under-hull joining bridge
SHVY_BRIDGE_H   =  2.0;               // Bridge thickness on z=0 (~1.90 mm post-scale)

module shvy_track_sponson(side = 1, w = SHVY_SPONSON_W, len = SHVY_HULL_LEN, h = SHVY_SPONSON_H) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.5])
                    cube([w - 0.9, len - 6.0, 1.0], center = true);
                translate([0, 0, 3.6])
                    cube([w, len, 2.4], center = true);
                translate([0, 0, h - 0.6])
                    cube([w - 1.2, len - 2.6, 1.2], center = true);
            }
            // Heavy armored fender ribs along top of treads
            for (iy = [-12.6 : 4.2 : 12.6]) {
                translate([0, iy, h + 0.15])
                    cube([w - 1.5, 2.0, 1.2], center = true);
            }
            // Heavy front armored mudguard brow
            translate([0, len/2 - 2.0, h + 0.25])
                cube([w - 1.4, 2.6, 1.4], center = true);
        }
        // Row of 6 recessed track-bogie / mud-chute pockets along outer flank
        for (iy = [-12.5 : 5.0 : 12.5]) {
            translate([side * (w/2 - 0.15), iy, 3.4])
                cube([1.5, 2.7, 2.2], center = true);
        }
    }
}

// Twin front-hull AP weapon blisters (visually marking SHVY's 2 AP weapons)
module shvy_ap_blister(side = 1) {
    translate([side * 4.7, SHVY_HULL_LEN/2 - 4.2, SHVY_SPONSON_H + 0.5]) {
        hull() {
            cube([3.2, 3.6, 1.4], center = true);
            translate([0, -0.3, 1.1])
                cylinder(h = 1.0, r1 = 1.45, r2 = 1.1, $fn = 16);
        }
        // Stubby armored AP gun barrel pointing +Y
        translate([0, 1.2, 0.8])
            rotate([-90, 0, 0])
                cylinder(h = 2.6, r1 = 1.0, r2 = 0.85, $fn = 12);
    }
}

// Single heavy octagonal railgun barrel (pointing +Y from origin)
module shvy_main_barrel() {
    rotate([-90, 0, 0])
        rotate([0, 0, 22.5]) {
            difference() {
                union() {
                    cylinder(h = 6.4, r1 = 1.95, r2 = 1.80, $fn = 8);
                    translate([0, 0, 6.2])
                        cylinder(h = 7.4, r1 = 1.62, r2 = 1.52, $fn = 8);
                    translate([0, 0, 12.2])
                        cylinder(h = 2.5, r1 = 2.15, r2 = 1.98, $fn = 8);
                }
                // Shallow cannon muzzle bore
                translate([0, 0, 13.5])
                    cylinder(h = 1.4, r = 0.90, $fn = 20);
            }
        }
}

// Central hull + AP blisters + cooling vents + wide twin-gun turret (pre-scale, without treads)
module shvy_core_raw(max_lower_x = 14.0) {
    hull_len  = SHVY_HULL_LEN;
    sponson_x = SHVY_SPONSON_X;
    sponson_h = SHVY_SPONSON_H;

    union() {
        // 1. Massive Broad Armored Central Hull Flush with Top of Treads
        difference() {
            hull() {
                // Bottom belly plate
                translate([0, 0, 0.5])
                    cube([sponson_x * 2 - 2.4, hull_len - 6.0, 1.0], center = true);
                // Mid full-length armored front/rear glacis plates
                translate([0, 0, 3.8])
                    cube([sponson_x * 2 - 1.8, hull_len - 1.0, 2.4], center = true);
                // Flat, heavy upper hull deck flush at z = 7.8 mm
                translate([0, 0, sponson_h - 0.6])
                    cube([sponson_x * 2 - 2.0, hull_len - 3.8, 1.2], center = true);
            }
            if (max_lower_x < 13.0) {
                for (side = [-1, 1]) {
                    translate([side * (max_lower_x + 6.0), 0, SHVY_FENDER_Z / 2 - 0.05])
                        cube([12.0, hull_len + 4.0, SHVY_FENDER_Z + 0.1], center = true);
                }
            }
        }

        // Twin forward hull AP weapon blisters (2 AP)
        shvy_ap_blister(-1);
        shvy_ap_blister(1);

        // Heavy armored front driver viewport block between AP blisters
        translate([0, hull_len/2 - 3.0, sponson_h + 0.4])
            hull() {
                cube([4.4, 3.0, 1.2], center = true);
                translate([0, -0.3, 0.9]) cube([3.4, 2.2, 0.8], center = true);
            }

        // Triple rear heavy reactor cooling louvers
        for (iy = [-13.4, -11.0, -8.6]) {
            translate([0, iy, sponson_h + 0.5])
                cube([11.8, 1.4, 1.1], center = true);
        }

        // 2. Massive Broad Twin-Gun Armored Fortress Turret (~19.2 mm across ERA cheeks)
        translate([0, -2.4, sponson_h - 0.3]) {
            // Heavy armored turret ring neck embedded into deck
            cylinder(h = 1.4, r = 6.8);

            translate([0, 0, 1.1]) {
                // Broad sloped angular turret hull
                hull() {
                    translate([0, -0.6, 0.9]) cube([16.8, 8.8, 1.8], center = true);
                    translate([0,  4.4, 1.6]) cube([12.8, 3.6, 2.8], center = true);
                    translate([0, -0.2, 5.2]) cube([14.0, 9.2, 2.0], center = true);
                    translate([0,  3.8, 4.8]) cube([10.4, 3.4, 1.8], center = true);
                }
                // Massive overhanging rear ammo & reactor bustle (self-supporting underside ramp)
                hull() {
                    translate([0, -4.0, -0.6]) cube([12.2, 2.8, 1.0], center = true);
                    translate([0, -5.0,  3.4]) cube([13.6, 4.2, 4.4], center = true);
                    translate([0, -8.4,  3.9]) cube([11.8, 2.6, 3.6], center = true);
                }
                // Heavy slab ERA side cheek armor blocks (~19.2 mm total width)
                for (sx = [-8.4, 8.4]) {
                    translate([sx, -0.6, 2.9])
                        cube([2.4, 7.6, 4.0], center = true);
                }
                // Dual roof commander/gunner cupolas + center fire-control prism
                for (cx = [-3.6, 3.6]) {
                    translate([cx, -1.6, 6.1])
                        cylinder(h = 1.9, r1 = 2.35, r2 = 1.80);
                }
                translate([0, 2.0, 6.2])
                    cube([3.2, 2.8, 1.8], center = true);

                // 3. Full-Width Armored Twin-Gun Breech Block seated down into hull deck
                //    (zero trapped underside gap!) + twin underside mantlet fillets
                translate([0, 5.6, 2.0])
                    cube([10.2, 4.6, 6.2], center = true);

                for (bx = [-2.85, 2.85]) {
                    // Self-supporting angled underside fillet under each barrel
                    hull() {
                        translate([bx, 5.8, 1.8]) cube([3.6, 3.6, 4.8], center = true);
                        translate([bx, 10.6, 2.1]) cube([2.2, 4.4, 1.4], center = true);
                        translate([bx, 7.4, -0.6]) cube([3.0, 5.6, 1.0], center = true);
                    }
                    // Heavy octagonal main railgun barrel
                    translate([bx, 6.8, 3.2])
                        shvy_main_barrel();
                }
            }
        }
    }
}

// Original one-piece Superheavy Tank
module superheavy_tank() {
    scale(ARMOR_SCALE)
    union() {
        for (side = [-1, 1]) {
            translate([side * SHVY_SPONSON_X, 0, 0])
                shvy_track_sponson(side = side);
        }
        shvy_core_raw(max_lower_x = 14.0);
    }
}

// Self-supporting ~45-deg tapered wedge under each gold top armor fender
module shvy_fender_wedge(side = 1, x_in = 6.4, x_bot = 7.19, x_top = 10.80, y_bot = 11.6, y_top = 14.6, z_bot = SHVY_BRIDGE_H, z_top = SHVY_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

// Split Body: gold central hull + top track armor fenders + AP blisters + twin-gun turret
module shvy_split_body() {
    slot_yc  = (SHVY_BRIDGE_Y1 + SHVY_BRIDGE_Y2) / 2;
    slot_len = (SHVY_BRIDGE_Y2 - SHVY_BRIDGE_Y1) + 2 * SHVY_FIT_CLEAR;
    slot_h   = SHVY_BRIDGE_H + SHVY_Z_CLEAR;
    entry_c  = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        union() {
            shvy_core_raw(max_lower_x = SHVY_SPLIT_X - SHVY_FIT_CLEAR);

            // Gold top armored fender plates & ribs covering both treads (z >= SHVY_FENDER_Z)
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * SHVY_SPONSON_X, 0, 0])
                            shvy_track_sponson(side = side);
                    }
                }
                translate([0, 0, SHVY_FENDER_Z + 5.0])
                    cube([34.0, SHVY_HULL_LEN + 2.0, 10.0], center = true);
            }

            // Hidden ~45-deg self-supporting underside wedges bridging central hull under fenders
            for (side = [-1, 1]) {
                shvy_fender_wedge(side = side);
            }
        }

        // Recessed under-hull channel accepting the tread cradle bridge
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

// Split Treads Cradle: lower gray tracks joined by flat bed-seated under-hull bridge
module shvy_split_treads() {
    bridge_yc  = (SHVY_BRIDGE_Y1 + SHVY_BRIDGE_Y2) / 2;
    bridge_len = SHVY_BRIDGE_Y2 - SHVY_BRIDGE_Y1;
    chamfer    = 0.35;

    scale(ARMOR_SCALE)
    union() {
        difference() {
            intersection() {
                union() {
                    for (side = [-1, 1]) {
                        translate([side * SHVY_SPONSON_X, 0, 0])
                            shvy_track_sponson(side = side);
                    }
                }
                translate([0, 0, SHVY_TREAD_Z / 2])
                    cube([34.0, SHVY_HULL_LEN + 2.0, SHVY_TREAD_Z], center = true);
            }

            // Inner vertical clearance channel for gold central hull belly
            translate([0, 0, SHVY_TREAD_Z / 2 + 0.5])
                cube([SHVY_SPLIT_X * 2, SHVY_HULL_LEN + 2.0, SHVY_TREAD_Z + 2.0], center = true);

            // Recessed self-centering cradle pockets for fender wedges
            for (side = [-1, 1]) {
                shvy_fender_wedge(
                    side  = side,
                    x_in  = 6.8,
                    x_bot = SHVY_SPLIT_X + 0.05,
                    x_top = 11.00,
                    y_bot = 11.9,
                    y_top = 14.9,
                    z_bot = SHVY_BRIDGE_H,
                    z_top = SHVY_TREAD_Z + 0.15
                );
            }
        }

        // Solid flat-on-z=0 joining bridge spanning continuously between both track sponsons
        hull() {
            translate([0, bridge_yc, (SHVY_BRIDGE_H - chamfer) / 2])
                cube([SHVY_SPONSON_X * 2 + 1.4, bridge_len, SHVY_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, SHVY_BRIDGE_H - 0.01])
                cube([SHVY_SPONSON_X * 2 + 1.4, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    superheavy_tank();
} else if (PART == "split_body") {
    shvy_split_body();
} else if (PART == "split_treads") {
    shvy_split_treads();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) render() shvy_split_body();
    color(PREVIEW_GRAY) render() shvy_split_treads();
} else if (PART == "exploded") {
    translate([0, 0, 10])
        color(PREVIEW_GOLD) shvy_split_body();
    color(PREVIEW_GRAY) shvy_split_treads();
} else if (PART == "print_plate") {
    translate([-16, 0, 0])
        color(PREVIEW_GOLD) shvy_split_body();
    translate([16, 0, 0])
        color(PREVIEW_GRAY) shvy_split_treads();
}
