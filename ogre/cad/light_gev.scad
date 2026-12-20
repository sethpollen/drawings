// Baseless Light GEV (LGEV: 1/2 D1 M4-3, 0.5 AU) — Sleek Single-Seat Hover-Dart Edition
// Compact, narrow, high-speed scout hovercraft (~16.0 x 23.5 x 9.6 mm post-scale)
// immediately distinguishable from the twin-sponson Gatling GEV (22.4 x 31.2 mm):
// pointed dart-nose fuselage, swept lateral hover-skirts, single central dorsal tail-fin,
// recessed rear lift-fan, low central bubble canopy, and a crisp centerline nose autocannon.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Original one-piece model (default)
//   - "split_body"     : Gold dart fuselage + canopy + nose gun + lift-fan & dorsal fin (z=0)
//   - "split_sponsons" : Gray swept side hover-skirts joined by flat under-hull bridge (z=0)
//   - "assembled"      : Two-color assembled preview (gold body + gray sponsons)
//   - "exploded"       : Two-color exploded assembly preview
//   - "print_plate"    : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"

// Split-assembly tolerances (pre-scale so post-scale is exact)
LGEV_FIT_CLEAR    = 0.20 / ARMOR_SCALE;
LGEV_Z_CLEAR      = 0.30 / ARMOR_SCALE;
LGEV_BRIDGE_Y1    = -2.2;
LGEV_BRIDGE_Y2    =  3.4;               // 5.6 mm wide flat joining bridge
LGEV_BRIDGE_H     =  2.6;               // Sturdy bridge height on z=0 (~2.47 mm post-scale)
LGEV_SPONSON_IN_X =  4.52;              // Inner clearance plane (fuselage max |x|=4.30 -> 0.21 mm gap)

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

module lgev_core_body_raw() {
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

        // 5. Centerline Nose Autocannon (chunky Ø >= 2.2 mm post-scale, zero fragility!)
        translate([0, 6.2, 4.4]) {
            // Compact dorsal receiver fairing smoothly into nose
            hull() {
                translate([0, -1.0, 0.2]) cube([3.2, 3.4, 2.2], center = true);
                translate([0,  3.0, -0.4]) cube([2.2, 3.4, 1.8], center = true);
            }
            // Crisp octagonal autocannon barrel projecting cleanly past nose prow
            translate([0, 2.0, 0.1])
                rotate([-90, 0, 0])
                    rotate([0, 0, 22.5]) {
                        difference() {
                            union() {
                                cylinder(h = 4.6, r1 = 1.38, r2 = 1.25, $fn = 8);
                                translate([0, 0, 4.0])
                                    cylinder(h = 1.6, r1 = 1.55, r2 = 1.45, $fn = 8);
                            }
                            translate([0, 0, 4.7])
                                cylinder(h = 1.1, r = 0.65, $fn = 16);
                        }
                    }
        }
    }
}

module light_gev() {
    scale(ARMOR_SCALE)
    union() {
        lgev_core_body_raw();
        lgev_side_skirt(1, include_junction = true);
        lgev_side_skirt(-1, include_junction = true);
    }
}

module lgev_split_body() {
    slot_yc  = (LGEV_BRIDGE_Y1 + LGEV_BRIDGE_Y2) / 2;
    slot_len = (LGEV_BRIDGE_Y2 - LGEV_BRIDGE_Y1) + 2 * LGEV_FIT_CLEAR;
    slot_h   = LGEV_BRIDGE_H + LGEV_Z_CLEAR;
    entry_c  = 0.30;

    scale(ARMOR_SCALE)
    difference() {
        lgev_core_body_raw();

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

    scale(ARMOR_SCALE)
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
