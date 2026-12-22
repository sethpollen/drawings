// Baseless Superheavy Tank (SHVY: 6*/3 + 2 AP, D5, M3) — Modern MBT Full-Width Sloped Edition
// Wide fortress hull (~24.7 x 35.2 x 14.5 mm post-scale) topped by a sleek, full-hull-width
// modern MBT sloped wedge turret whose upper armor slopes run ALL THE WAY DOWN to the tread tops
// with ZERO undercut slopes (100% self-supporting!), thicker twin heavy octagonal main railguns
// (split-fire 6*/3), twin front-glacis AP blisters (2 AP), and low-profile MBT roof hatches/optics.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"         : Original one-piece model (default)
//   - "split_body"   : Gold central hull + M1-style top fenders + undercut-free sloped turret (z=0)
//   - "split_treads" : Wide gray armored track sponsons joined by flat under-hull bridge (z=0)
//   - "assembled"    : Two-color assembled preview (gold body + gray treads)
//   - "exploded"     : Two-color exploded assembly preview
//   - "print_plate"  : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_treads" | "assembled" | "exploded" | "print_plate"

// Shared Superheavy Tank dimensions (pre-scale) — -11% width, -2% hull length, -0.5 mm guns, +1.0 mm height
SHVY_HULL_LEN     = 33.32;             // -2% hull length (34.0 -> 33.32 pre-scale)
SHVY_SPONSON_W    = 5.74;
SHVY_SPONSON_X    = 8.70;              // 23.14 mm total width pre-scale (~21.98 mm post-scale = exact -11%!)
SHVY_HULL_DZ      = 0.4 / ARMOR_SCALE; // Exact +0.40 mm post-scale hull deck height increase
SHVY_TURRET_DZ    = 0.6 / ARMOR_SCALE; // Exact +0.60 mm post-scale turret height increase (+1.00 mm total!)
SHVY_GUN_LOCAL_DZ = 0.4 / ARMOR_SCALE; // Exact +0.40 mm post-scale gun height above deck (+0.80 mm total!)
SHVY_SPONSON_H    = 7.6 + SHVY_HULL_DZ;
SHVY_GUN_SHORTEN  = 0.5 / ARMOR_SCALE; // Exact 0.50 mm post-scale main gun shortening
SHVY_WALL_DZ      = 0.8 / ARMOR_SCALE; // Previous +0.80 mm post-scale vertical turret side-wall height increase

// Split-assembly tolerances (pre-scale so post-scale is exact)
SHVY_FIT_CLEAR  = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY glue clearance per side
SHVY_Z_CLEAR    = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside bridge ceiling
SHVY_SPLIT_X    = 6.55;               // Inner vertical tread plane for lower belly
SHVY_FENDER_Z   = 5.30;               // Horizontal armor skirt seam (gold top fender >= 5.30)
SHVY_TREAD_Z    = 5.18;               // Top rim of gray treads (0.11 mm hairline glue seam)
SHVY_BRIDGE_Y1  = -8.3;               // Rear edge of wide under-hull joining bridge (16.6 mm)
SHVY_BRIDGE_Y2  =  8.3;               // Front edge of wide under-hull joining bridge
SHVY_BRIDGE_H   =  2.0;               // Bridge thickness on z=0 (~1.90 mm post-scale)

module shvy_track_sponson(side = 1, w = SHVY_SPONSON_W, len = SHVY_HULL_LEN, h = SHVY_SPONSON_H) {
    difference() {
        union() {
            hull() {
                translate([0, 0, 0.5])
                    cube([w - 0.9, len - 6.0, 1.0], center = true);
                translate([0, 0, 3.5])
                    cube([w, len, 2.4], center = true);
                translate([0, 0, h - 0.6])
                    cube([w - 1.2, len - 2.6, 1.2], center = true);
            }
            // Heavy armored fender ribs along top of treads (visible fore & aft of full-width turret)
            for (iy = [-12.3 : 4.1 : 12.4]) {
                translate([0, iy, h + 0.12])
                    cube([w - 1.4, 2.0, 1.0], center = true);
            }
            // Heavy front armored mudguard brow
            translate([0, len/2 - 2.0, h + 0.20])
                cube([w - 1.3, 2.6, 1.2], center = true);
        }
        // Row of 6 recessed track-bogie / mud-chute pockets along outer flank
        for (iy = [-12.0 : 4.8 : 12.1]) {
            translate([side * (w/2 - 0.15), iy, 3.3])
                cube([1.5, 2.6, 2.2], center = true);
        }
    }
}

// Reusable oversized armored AP mini-turret (origin at bottom center of turret ring, facing +Y)
module shvy_ap_turret_unit(yaw_deg = 0) {
    // Sturdy armored turret ring seated directly onto mounting surface
    cylinder(h = 1.0, r1 = 2.45, r2 = 2.35, $fn = 24);
    rotate([0, 0, yaw_deg]) {
        // Chunky sloped armored mini-turret housing (octagonal/faceted)
        translate([0, -0.2, 0.9]) {
            hull() {
                rotate([0, 0, 22.5])
                    cylinder(h = 1.4, r1 = 2.35, r2 = 2.15, $fn = 8);
                translate([0, -0.9, 0.9])
                    cube([3.2, 2.2, 1.5], center = true); // crisp mini rear bustle
            }
            // Sloped upper cupola roof & micro sensor hatch
            translate([0, -0.1, 1.35])
                rotate([0, 0, 22.5])
                    cylinder(h = 0.75, r1 = 1.95, r2 = 1.35, $fn = 8);
            // Bold forward-pointing AP autocannon barrel + muzzle collar
            translate([0, 1.4, 0.85])
                rotate([-90, 0, 0])
                    rotate([0, 0, 22.5]) {
                        difference() {
                            union() {
                                cylinder(h = 3.6, r1 = 1.28, r2 = 1.12, $fn = 8);
                                translate([0, 0, 3.0])
                                    cylinder(h = 1.1, r1 = 1.42, r2 = 1.32, $fn = 8);
                            }
                            translate([0, 0, 3.5])
                                cylinder(h = 0.8, r = 0.58, $fn = 16);
                        }
                    }
            // Subtle tucked-in 45-deg chin recoil strut under AP barrel -> zero supports needed!
            hull() {
                translate([0, 2.2, -0.85]) cube([1.05, 2.4, 0.4], center = true);
                translate([0, 3.2,  0.20]) cube([1.05, 2.4, 0.6], center = true);
            }
        }
    }
}

// Fender-mounted AP mini-turret centered over front of treads, angled 13 deg outward
// (identical gun/turret size; stays strictly inside both the narrowed outer & front chassis edges!)
module shvy_ap_blister(side = 1) {
    translate([side * SHVY_SPONSON_X, SHVY_HULL_LEN/2 - 6.8, SHVY_SPONSON_H - 0.1])
        shvy_ap_turret_unit(yaw_deg = -side * 13);
}

// Heavy, thicker octagonal railgun barrel (pointing +Y from origin; breech extends -3.2 mm back
// so the top-back of both barrels fuses cleanly into the sloped turret face with zero gap!)
module shvy_main_barrel() {
    rotate([-90, 0, 0])
        rotate([0, 0, 22.5]) {
            difference() {
                union() {
                    // Massive reinforced armored barrel jacket extending solidly into turret body
                    translate([0, 0, -3.2])
                        cylinder(h = 9.6, r1 = 2.45, r2 = 2.30, $fn = 8);
                    // Thick heavy main railgun tube (~Ø4.0 mm post-scale, shortened 0.50 mm post-scale)
                    translate([0, 0, 6.2])
                        cylinder(h = 7.4 - SHVY_GUN_SHORTEN, r1 = 2.12, r2 = 2.02, $fn = 8);
                    // Chunky oversized octagonal muzzle brake (~Ø5.0 mm post-scale!)
                    translate([0, 0, 12.2 - SHVY_GUN_SHORTEN])
                        cylinder(h = 2.6, r1 = 2.65, r2 = 2.48, $fn = 8);
                }
                // Deep crisp cannon muzzle bore
                translate([0, 0, 13.5 - SHVY_GUN_SHORTEN])
                    cylinder(h = 1.5, r = 1.15, $fn = 20);
            }
        }
}

// Central hull + AP blisters + cooling vents + FULL-WIDTH UNDERCUT-FREE SLOPED MBT TURRET
module shvy_core_raw(max_lower_x = 14.0) {
    hull_len  = SHVY_HULL_LEN;
    sponson_x = SHVY_SPONSON_X;
    sponson_h = SHVY_SPONSON_H;

    union() {
        // 1. Massive Broad Armored Central Hull Flush with Top of Treads
        difference() {
            hull() {
                translate([0, 0, 0.5])
                    cube([sponson_x * 2 - 2.4, hull_len - 6.0, 1.0], center = true);
                translate([0, 0, 3.7])
                    cube([sponson_x * 2 - 1.8, hull_len - 1.0, 2.4], center = true);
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

        // Twin forward hull AP mini-turrets centered over treads, angled 13 deg outward
        shvy_ap_blister(-1);
        shvy_ap_blister(1);

        // Sleek armored front driver periscope hood between AP blisters
        translate([0, hull_len/2 - 2.6, sponson_h + 0.35])
            hull() {
                cube([4.4, 2.8, 1.1], center = true);
                translate([0, -0.3, 0.8]) cube([3.4, 2.0, 0.7], center = true);
            }

        // Rear heavy reactor cooling deck louvers behind turret bustle
        translate([0, -14.0, sponson_h + 0.45])
            cube([10.8, 1.4, 1.0], center = true);

        // 2. FULL-HULL-WIDTH MODERN MBT SLOPED TURRET — ZERO UNDERCUTS (+0.4 mm hull deck, +0.6 mm turret)!
        //    Base sits flat & full-width (21.6 mm) right down onto the raised tread/fender tops,
        //    preserving the ~52-deg side & rear slopes while gaining +0.60 mm turret height!
        translate([0, -2.40, sponson_h - 0.15]) {
            turret_wall_add = SHVY_WALL_DZ + 0.4 / ARMOR_SCALE; // +0.40 mm vertical wall + +0.20 mm slope = +0.60 mm
            hull() {
                // Full-width bottom perimeter seated directly onto hull & gold tread fender tops (z_local = 0..0.8)
                translate([0,  6.0, 0.4])  cube([12.4,  2.4, 0.8], center = true); // front glacis wedge nose (fits mantlet)
                translate([0,  1.2, 0.4])  cube([21.6,  4.8, 0.8], center = true); // full hull width down to tread tops!
                translate([0, -5.6, 0.4])  cube([21.2,  5.8, 0.8], center = true); // full-width armored side skirts
                translate([0, -10.2, 0.4]) cube([18.6,  2.2, 0.8], center = true); // broad sloped rear bustle base

                // Vertical armored skirt wall (scales proportionally with taller turret, zero undercut!)
                translate([0,  5.8, 1.2 + turret_wall_add])  cube([12.2,  2.4, 0.8], center = true);
                translate([0,  1.2, 1.2 + turret_wall_add])  cube([21.4,  4.8, 0.8], center = true);
                translate([0, -5.6, 1.2 + turret_wall_add])  cube([21.0,  5.8, 0.8], center = true);
                translate([0, -10.0, 1.2 + turret_wall_add]) cube([18.2,  2.2, 0.8], center = true);

                // Inward-sloping modern MBT upper glacis/cheek/bustle roof deck (+0.60 mm post-scale turret height!)
                translate([0,  3.8, 5.4 + SHVY_TURRET_DZ])  cube([ 9.8,  2.6, 0.9], center = true);
                translate([0,  0.2, 5.6 + SHVY_TURRET_DZ])  cube([15.2,  5.4, 1.0], center = true);
                translate([0, -4.85, 5.6 + SHVY_TURRET_DZ]) cube([14.6,  5.1, 1.0], center = true);
                translate([0, -7.4, 5.6 + SHVY_TURRET_DZ])  cube([13.2,  1.6, 1.0], center = true);
            }

            // Crisp stepped composite side-cheek armor slabs preserving ~52-deg upper slope (zero undercut!)
            for (side = [-1, 1]) {
                hull() {
                    translate([side * 10.1, -2.2, 0.8 + turret_wall_add / 2])
                        cube([1.6, 12.6, 1.4 + turret_wall_add], center = true);
                    translate([side *  7.6, -1.925, 5.0 + SHVY_TURRET_DZ])
                        cube([1.3, 9.65, 1.0], center = true);
                }
            }

            // Low-profile modern MBT roof details: twin flush hatches & offset CITV thermal sight pod
            for (cx = [-3.9, 3.9]) {
                translate([cx, -1.0, 5.9 + SHVY_TURRET_DZ])
                    cylinder(h = 1.1, r1 = 2.15, r2 = 1.85, $fn = 24);
            }
            // Modern panoramic CITV commander's thermal sight pod (offset right-front)
            translate([2.0, 2.3, 6.3 + SHVY_TURRET_DZ])
                hull() {
                    cube([2.6, 2.6, 1.2], center = true);
                    translate([0, -0.2, 0.9]) cylinder(h = 0.8, r1 = 1.1, r2 = 0.85, $fn = 16);
                }
            // Twin armored rear ammo-bustle blowout hatches (moderately shrunk to fit rear slope)
            for (bx = [-3.1, 3.1]) {
                translate([bx, -5.65, 6.2 + SHVY_TURRET_DZ])
                    cube([4.4, 3.1, 0.65], center = true);
            }

            // 3. Wide Armored Twin-Gun Mantlet seated flush into hull deck & wrapping raised gun breeches (+0.4 mm local)
            hull() {
                translate([0, 5.4, 2.4 + SHVY_GUN_LOCAL_DZ]) cube([12.0, 5.2, 4.6], center = true);
                translate([0, 7.6, 2.2 + SHVY_GUN_LOCAL_DZ]) cube([11.0, 2.2, 3.6], center = true);
                translate([0, 5.8, 0.2])                     cube([11.6, 4.8, 1.0], center = true);
            }

            for (bx = [-3.25, 3.25]) {
                // Tucked-in narrow armored recoil-cradle spine (15% narrower: 1.66 mm wide, matching the
                // barrel's octagonal bottom flat; raised +0.40 mm above deck with guns & stops behind bore!)
                hull() {
                    // Seated flat into the raised upper front glacis deck
                    translate([bx, 12.2 - SHVY_GUN_SHORTEN / 2, 0.2])
                        cube([1.66, 10.8 - SHVY_GUN_SHORTEN, 0.9], center = true);
                    // Meets the raised barrel bottom flat continuously up to the rear of the muzzle brake
                    translate([bx, 13.4 - SHVY_GUN_SHORTEN / 2, 1.45 + SHVY_GUN_LOCAL_DZ])
                        cube([1.66, 13.2 - SHVY_GUN_SHORTEN, 1.0], center = true);
                    // 45-deg front bevel stepping cleanly into solid underside of muzzle brake (behind bore!)
                    translate([bx, 19.6 - SHVY_GUN_SHORTEN, 1.40 + SHVY_GUN_LOCAL_DZ])
                        cube([1.87, 1.6, 0.7], center = true);
                }
                // Thicker heavy octagonal main railgun barrel (+0.80 mm total Z = +0.40 mm extra deck spacing!)
                translate([bx, 7.2, 3.0 + SHVY_GUN_LOCAL_DZ])
                    shvy_main_barrel();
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

// Self-supporting ~43-deg tapered wedge under each gold top armor fender
module shvy_fender_wedge(side = 1, x_in = 5.6, x_bot = 6.34, x_top = 9.65, y_bot = 11.3, y_top = 14.3, z_bot = SHVY_BRIDGE_H, z_top = SHVY_FENDER_Z + 0.2) {
    hull() {
        translate([side * (x_in + x_bot) / 2, 0, z_bot + 0.01])
            cube([x_bot - x_in, y_bot * 2, 0.02], center = true);
        translate([side * (x_in + x_top) / 2, 0, z_top - 0.01])
            cube([x_top - x_in, y_top * 2, 0.02], center = true);
    }
}

// Split Body: gold central hull + top track armor fenders + AP blisters + undercut-free sloped turret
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
                    x_in  = 6.0,
                    x_bot = SHVY_SPLIT_X + 0.05,
                    x_top = 9.85,
                    y_bot = 11.6,
                    y_top = 14.6,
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
