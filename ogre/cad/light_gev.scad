// Baseless Light GEV (LGEV: 1/2 D1 M4-3, 0.5 AU) — Cheek-Pod Hover-Dart Edition
// Compact, narrow, high-speed scout hovercraft (~16.4 x 25.7 x 10.7 mm post-scale)
// immediately distinguishable from the twin-sponson Gatling GEV (21.3 x 30.4 mm):
// pointed dart-nose fuselage, swept lateral hover-skirts, single central dorsal tail-fin,
// recessed rear lift-fan, centered bubble canopy, and a starboard cheek-pod autocannon.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Original one-piece model (default)
//   - "split_body"     : Gold dart fuselage + canopy + cheek-pod gun + lift-fan & dorsal fin (z=0)
//   - "split_sponsons" : Gray swept side hover-skirts joined by flat under-hull bridge (z=0)
//   - "assembled"      : Two-color assembled preview (gold body + gray sponsons)
//   - "exploded"       : Two-color exploded assembly preview
//   - "print_plate"    : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"

// Model scale factors: +3% uniform enlargement, plus +10% vertical stretch on chassis/sponsons/fan/fin
// (nose autocannon stays uniformly scaled at 1.03x so its octagonal barrel & bore keep true 1:1 aspect ratio)
LGEV_SCALE        = 1.03;
LGEV_Z_STRETCH    = 1.10;
LGEV_XY_SCALE     = ARMOR_SCALE * LGEV_SCALE;                  // 0.9785
LGEV_Z_SCALE      = ARMOR_SCALE * LGEV_SCALE * LGEV_Z_STRETCH; // 1.07635

// Split-assembly tolerances (pre-scale so post-scale clearances are exact)
LGEV_FIT_CLEAR    = 0.20 / LGEV_XY_SCALE;
LGEV_Z_CLEAR      = 0.30 / LGEV_Z_SCALE;
LGEV_BRIDGE_Y1    = -2.2;
LGEV_BRIDGE_Y2    =  3.4;               // 5.6 mm pre-scale flat joining bridge
LGEV_BRIDGE_H     =  2.6;               // Sturdy bridge height on z=0 (~2.80 mm post-scale)
LGEV_SPONSON_IN_X =  4.30 + 0.20 / LGEV_XY_SCALE; // Inner clearance plane (fuselage max |x|=4.30 -> 0.20 mm gap)

module lgev_side_skirt(side = 1, include_junction = true) {
    // Sleek swept-back bed-seated hover-skirt nacelle (flat on z=0)
    hull() {
        translate([side * 6.1, -0.4, 0.45]) cube([3.2, 8.6, 0.9], center = true);
        translate([side * 6.4, -0.2, 2.6])  cube([4.0, 10.4, 2.0], center = true);
        translate([side * 6.0, -0.6, 4.4])  cube([3.2, 8.8, 1.0], center = true);
    }
    if (include_junction) {
        translate([side * 4.8, -0.2, 2.2])
            cube([3.4, 7.6, 2.6], center = true);
    }
    // Twin crisp top intake ribs
    for (iy = [-2.4, 1.4]) {
        translate([side * 6.0, iy, 5.1])
            cube([2.4, 1.6, 0.8], center = true);
    }
}

// Chassis + lift-fan + dorsal fin + canopy (pre-scale; receives both 3% enlargement and 10% Z stretch)
module lgev_chassis_raw() {
    union() {
        // 1. Sleek Pointed Dart-Nose Torpedo Fuselage (max |x| = 4.30 mm, flat on z=0)
        hull() {
            // Lower hover-skirt footprint on z=0
            translate([0,  8.6, 0.0]) cylinder(h = 0.9, r1 = 2.0, r2 = 2.6);
            translate([0,  1.2, 0.0]) cylinder(h = 0.9, r1 = 3.5, r2 = 4.0);
            translate([0, -7.2, 0.0]) cylinder(h = 0.9, r1 = 3.5, r2 = 4.0);
            // Mid widest fuselage chine (max |x| = 4.30)
            translate([0,  9.2, 1.4]) cylinder(h = 2.2, r1 = 2.7, r2 = 2.4);
            translate([0,  1.2, 1.4]) cylinder(h = 2.4, r1 = 4.3, r2 = 4.1);
            translate([0, -7.2, 1.4]) cylinder(h = 2.4, r1 = 4.3, r2 = 4.1);
            // Tapered upper dorsal hull deck (z = 4.2..5.8)
            translate([0,  7.4, 3.8]) cylinder(h = 1.4, r1 = 2.2, r2 = 1.5);
            translate([0,  0.8, 4.5]) cube([6.8, 9.6, 1.5], center = true);
            translate([0, -7.2, 3.8]) cylinder(h = 2.0, r1 = 4.0, r2 = 3.6);
        }

        // 2. Recessed Circular Rear Lift-Fan Shroud & Turbofan Blades
        translate([0, -6.8, 4.8]) {
            difference() {
                cylinder(h = 2.4, r1 = 3.4, r2 = 3.6);
                translate([0, 0, 0.8])
                    cylinder(h = 2.0, r = 2.4);
            }
            cylinder(h = 2.0, r = 1.1);
            for (a = [0, 60, 120]) {
                rotate([0, 0, a])
                    translate([0, 0, 1.35])
                        cube([4.9, 0.75, 1.3], center = true);
            }
        }

        // 3. Single Central Swept Dorsal Tail-Fin (instantly distinct from twin-rudder GEV!)
        hull() {
            translate([0, -9.2, 4.6]) cube([2.2, 3.6, 2.2], center = true);
            translate([0, -10.8, 9.2]) cube([1.8, 3.0, 1.4], center = true);
        }

        // 4. Sleek Central Single-Seat Armored Fighter Canopy
        translate([0, 1.0, 5.2]) {
            hull() {
                translate([0, -1.2, 0.5]) cube([4.8, 7.6, 1.4], center = true);
                translate([0,  3.2, 0.3]) cube([3.4, 2.8, 1.0], center = true);
                translate([0, -0.8, 2.2]) cube([3.2, 5.2, 1.2], center = true);
                translate([0,  1.8, 1.6]) cube([2.2, 2.0, 0.9], center = true);
            }
        }
    }
}

// 5. Starboard Cheek-Pod Autocannon (local origin at cheek mount; uniformly scaled 1:1!)
module lgev_cheek_gun_raw() {
    // Sleek armored cheek fairing blending into starboard forward hull (stays |x| <= 4.20,
    // clearing gray sponson inner plane at 4.50 and sitting well above the underside bridge slot!)
    hull() {
        translate([-0.9, -2.6,  0.0]) cube([2.4, 4.2, 2.0], center = true);
        translate([ 0.0,  0.4,  0.0]) cube([2.6, 4.6, 2.3], center = true);
        translate([ 0.0,  3.2, -0.2]) cube([2.3, 2.4, 2.0], center = true);
    }
    // Crisp octagonal autocannon barrel projecting cleanly alongside the dart nose (Ø >= 2.3 mm post-scale)
    translate([0.1, 2.8, 0.0])
        rotate([-90, 0, 0])
            rotate([0, 0, 22.5]) {
                difference() {
                    union() {
                        cylinder(h = 5.4, r1 = 1.32, r2 = 1.18, $fn = 8);
                        translate([0, 0, 4.4])
                            cylinder(h = 1.6, r1 = 1.48, r2 = 1.40, $fn = 8);
                    }
                    translate([0, 0, 5.05])
                        cylinder(h = 1.1, r = 0.64, $fn = 16);
                }
            }
}

module lgev_core_body_scaled() {
    union() {
        // Chassis, lift-fan, dorsal fin & canopy: +3% uniform, then +10% vertical stretch
        scale([LGEV_XY_SCALE, LGEV_XY_SCALE, LGEV_Z_SCALE])
            lgev_chassis_raw();

        // Starboard cheek-pod autocannon: +3% uniform scale only (preserves 1:1 barrel cross-section),
        // welded cleanly to the starboard forward flank at stretched hull height
        translate([2.90 * LGEV_XY_SCALE, 5.2 * LGEV_XY_SCALE, 4.15 * LGEV_Z_SCALE])
            scale(LGEV_XY_SCALE)
                lgev_cheek_gun_raw();
    }
}

module light_gev() {
    union() {
        lgev_core_body_scaled();
        scale([LGEV_XY_SCALE, LGEV_XY_SCALE, LGEV_Z_SCALE]) {
            lgev_side_skirt(1, include_junction = true);
            lgev_side_skirt(-1, include_junction = true);
        }
    }
}

module lgev_split_body() {
    slot_yc  = (LGEV_BRIDGE_Y1 + LGEV_BRIDGE_Y2) / 2;
    slot_len = (LGEV_BRIDGE_Y2 - LGEV_BRIDGE_Y1) + 2 * LGEV_FIT_CLEAR;
    slot_h   = LGEV_BRIDGE_H + LGEV_Z_CLEAR;
    entry_c  = 0.30;

    difference() {
        lgev_core_body_scaled();

        scale([LGEV_XY_SCALE, LGEV_XY_SCALE, LGEV_Z_SCALE])
        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([14, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([14, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([14, slot_len, 0.02], center = true);
            }
        }
    }
}

module lgev_split_sponsons() {
    bridge_yc  = (LGEV_BRIDGE_Y1 + LGEV_BRIDGE_Y2) / 2;
    bridge_len = LGEV_BRIDGE_Y2 - LGEV_BRIDGE_Y1;
    chamfer    = 0.30;

    scale([LGEV_XY_SCALE, LGEV_XY_SCALE, LGEV_Z_SCALE])
    union() {
        difference() {
            union() {
                lgev_side_skirt(1, include_junction = false);
                lgev_side_skirt(-1, include_junction = false);
            }
            translate([0, 0, 4.0])
                cube([LGEV_SPONSON_IN_X * 2, 16.0, 10.0], center = true);
        }

        hull() {
            translate([0, bridge_yc, (LGEV_BRIDGE_H - chamfer) / 2])
                cube([13.2, bridge_len, LGEV_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, LGEV_BRIDGE_H - 0.01])
                cube([13.2, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    light_gev();
} else if (PART == "split_body") {
    lgev_split_body();
} else if (PART == "split_sponsons") {
    lgev_split_sponsons();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) lgev_split_body();
    color(PREVIEW_GRAY) lgev_split_sponsons();
} else if (PART == "exploded") {
    translate([0, 0, 8])
        color(PREVIEW_GOLD) lgev_split_body();
    color(PREVIEW_GRAY) lgev_split_sponsons();
} else if (PART == "print_plate") {
    translate([-12, 0, 0])
        color(PREVIEW_GOLD) lgev_split_body();
    translate([12, 0, 0])
        color(PREVIEW_GRAY) lgev_split_sponsons();
}
