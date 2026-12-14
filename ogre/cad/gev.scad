// Baseless GEV — Ground Effect Vehicle (2/2 D2 M4-3) — Sleek A-10 Gatling Edition
// Clean torpedo main hull (no awkward side belt protrusions!) + 4 bed-seated sponsons
// (front intake nacelles & rear hover-rudders), solid rear hull, circular rear lift-fan,
// and a simple low-slung superstructure: offset 5-barrel rotary Gatling cannon seated
// directly onto the top of the torpedo hull alongside a sleek low cockpit canopy!
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Original one-piece model (default, unchanged)
//   - "split_body"     : Main hull, rear rudders, lift-fan, Gatling & canopy with
//                        recessed underside channel (support-free on z=0)
//   - "split_sponsons" : Both front intake sponsons joined by a flat under-hull bridge
//                        so they print as one piece & self-align when glued (support-free on z=0)
//   - "assembled"      : Two-color assembled preview
//   - "exploded"       : Two-color exploded assembly preview
//   - "print_plate"    : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"

// Split-assembly tolerances (pre-scale so post-scale is exact)
GEV_FIT_CLEAR    = 0.20 / ARMOR_SCALE; // 0.20 mm post-scale XY clearance per side
GEV_Z_CLEAR      = 0.30 / ARMOR_SCALE; // 0.30 mm post-scale Z headroom for underside bridge
GEV_BRIDGE_Y1    = 1.4;                // Rear edge of under-hull joining bridge (pre-scale)
GEV_BRIDGE_Y2    = 7.4;                // Front edge of under-hull joining bridge (6.0 mm wide)
GEV_BRIDGE_H     = 3.6;                // Sturdy bridge height on z=0 (~3.42 mm post-scale, stays hidden under hull belt)
GEV_SPONSON_IN_X = 6.32;               // Inner flank clearance plane (hull max |x|=6.10 -> 0.21 mm post-scale gap)

module gev_side_nacelle(side = 1, include_junction_cube = true) {
    // Bed-seated front intake sponson (flat on z=0)
    hull() {
        translate([side * 8.2, 4.4, 0.5]) cube([4.0, 9.2, 1.0], center = true);
        translate([side * 8.6, 4.6, 3.4]) cube([5.2, 11.2, 2.4], center = true);
        translate([side * 8.3, 4.4, 5.8]) cube([4.2, 9.8, 1.2], center = true);
    }
    if (include_junction_cube) {
        // Clean structural bridge tucked inside sponson/hull junction (one-piece version)
        translate([side * 6.4, 4.4, 2.8])
            cube([4.4, 8.2, 3.2], center = true);
    }
    for (iy = [0.8, 4.4, 8.0]) {
        translate([side * 8.3, iy, 6.6])
            cube([3.4, 1.7, 0.9], center = true);
    }
}

module gev_rear_rudder(side = 1) {
    // Bed-seated rear thruster sponson (flat on z=0) + compact hover-rudder fin
    hull() {
        translate([side * 4.9, -11.1, 0.5]) cube([3.2, 6.2, 1.0], center = true);
        translate([side * 5.4, -11.1, 4.0]) cube([4.0, 7.8, 2.6], center = true);
        translate([side * 5.2, -10.9, 6.8]) cube([3.2, 6.2, 1.8], center = true);
    }
    // Low, chunky hovercraft rudder fin (+0.6 mm taller -> 11.5 mm)
    hull() {
        translate([side * 5.2, -10.4, 7.4]) cube([2.4, 5.8, 1.6], center = true);
        translate([side * 5.2, -12.6, 10.8]) cube([2.0, 3.8, 1.4], center = true);
    }
}

// Chunky PLA-durable 5-barrel rotary Gatling cannon (pointing +Y from origin)
module gatling_cannon(len = 11.2) {
    rotate([-90, 0, 0]) {
        // Solid central structural core (zero snapped barrels in PLA!)
        cylinder(h = len - 0.6, r = 0.95, $fn = 18);

        // 5 thicker rotary barrels arrayed around core (r=0.80 mm -> Ø1.60 mm each, deep 5-lobe fluting!)
        for (i = [0 : 4]) {
            rotate([0, 0, 90 + i * 72])
                translate([1.15, 0, 0])
                    cylinder(h = len, r = 0.80, $fn = 14);
        }

        // Rear rotary breech collar + twin iconic rotary barrel clamp rings
        cylinder(h = 2.0, r = 2.12, $fn = 24);
        translate([0, 0, len * 0.48])
            cylinder(h = 1.3, r = 2.08, $fn = 24);
        translate([0, 0, len - 1.9])
            cylinder(h = 1.3, r = 2.08, $fn = 24);
    }
}

// Core torpedo hull + rear rudders + lift-fan + Gatling + canopy (pre-scale, without front sponsons)
module gev_core_body_raw() {
    union() {
        // 1. Clean Sleek Torpedo Main Hull (sits flat on z=0, no flat side protrusions!)
        //    Smooth rounded torpedo profile from front nose cone to rear lift-fan tail!
        hull() {
            // Lower beveled hover-skirt bottom (z = 0..1.0)
            translate([0, 10.4, 0.0]) cylinder(h = 1.0, r1 = 3.8, r2 = 4.6);
            translate([0,  2.0, 0.0]) scale([1.0, 0.9, 1.0]) cylinder(h = 1.0, r1 = 5.0, r2 = 5.8);
            translate([0, -7.6, 0.0]) scale([1.0, 0.85, 1.0]) cylinder(h = 1.0, r1 = 5.0, r2 = 5.8);
            // Mid torpedo widest belt (z = 1.4..4.4, ~12.0 mm sleek width — zero side tabs!)
            translate([0, 11.2, 1.6]) cylinder(h = 2.8, r1 = 5.0, r2 = 4.6);
            translate([0,  2.0, 1.6]) cylinder(h = 3.2, r1 = 6.1, r2 = 5.9);
            translate([0, -7.6, 1.6]) cylinder(h = 3.2, r1 = 6.1, r2 = 5.9);
            // Upper torpedo deck tapering smoothly to z = 7.2 mm
            translate([0,  9.6, 4.8]) cylinder(h = 1.8, r1 = 3.9, r2 = 2.8);
            translate([0,  1.2, 5.4]) cube([10.0, 11.4, 1.8], center = true);
            translate([0, -7.6, 4.6]) cylinder(h = 2.6, r1 = 5.8, r2 = 5.3);
        }

        // 3. Bed-Seated Rear Hover-Rudder Sponsons
        gev_rear_rudder(1);
        gev_rear_rudder(-1);

        // 4. Prominent Rear Circular Lift-Fan Shroud & Turbofan Blades (lowered 0.8 mm -> rim at z=9.2 mm)
        translate([0, -7.2, 6.2]) {
            difference() {
                cylinder(h = 3.0, r1 = 4.3, r2 = 4.6);
                translate([0, 0, 0.9])
                    cylinder(h = 2.5, r = 3.2);
            }
            cylinder(h = 2.5, r = 1.4);
            for (a = [0, 60, 120]) {
                rotate([0, 0, a])
                    translate([0, 0, 1.65])
                        cube([6.6, 0.85, 1.7], center = true);
            }
        }

        // 5. Simple Low-Slung Superstructure Seated Directly on the Torpedo Hull (z = 7.0..7.2 mm):
        //    - RIGHT OFFSET (+X): Gatling rotary drum housing & cannon lowered ~1.6 mm right onto hull!
        //    - LEFT OFFSET (-X): Clean, simple low armored fighter canopy blister beside the gun!
        translate([2.0, 2.2, 7.9]) {
            // Simple beveled rotary drum receiver seated directly into the torpedo hull top
            hull() {
                translate([0, -1.4, 0.0]) cube([4.4, 7.8, 2.4], center = true);
                translate([0, -2.0, 1.7]) cube([3.6, 6.2, 1.2], center = true);
                translate([0,  3.0, 0.0]) cube([4.2, 2.2, 2.4], center = true);
            }
            // Compact underside cradle meeting the sloped torpedo nose cleanly
            hull() {
                translate([0, 3.8, -0.6]) cube([3.0, 3.6, 1.6], center = true);
                translate([0, 7.4, -1.6]) cube([2.2, 3.4, 1.2], center = true);
            }
            // Iconic 5-barrel rotary Gatling cannon projecting forward (+3 deg)
            translate([0, 3.6, 0.6])
                rotate([3, 0, 0])
                    gatling_cannon(len = 11.2);
        }

        // Simple low offset cockpit canopy sitting flush on the left side of the torpedo hull
        translate([-2.0, 2.0, 7.2]) {
            hull() {
                translate([0, -1.6, 0.4]) cube([4.2, 6.8, 1.4], center = true);
                translate([0,  2.8, 0.2]) cube([3.2, 2.6, 1.0], center = true);
                translate([0, -0.8, 1.8]) cube([2.8, 4.6, 1.0], center = true);
                translate([0,  1.6, 1.3]) cube([2.0, 1.8, 0.8], center = true);
            }
        }
    }
}

// Original one-piece GEV (unchanged geometry)
module gev() {
    scale(ARMOR_SCALE)
    union() {
        gev_core_body_raw();
        // 2. Bed-Seated Front Lateral Intake Sponsons
        gev_side_nacelle(1, include_junction_cube = true);
        gev_side_nacelle(-1, include_junction_cube = true);
    }
}

// Split Body: main hull + rear rudders + lift-fan + superstructure with recessed underside channel
module gev_split_body() {
    slot_yc  = (GEV_BRIDGE_Y1 + GEV_BRIDGE_Y2) / 2;
    slot_len = (GEV_BRIDGE_Y2 - GEV_BRIDGE_Y1) + 2 * GEV_FIT_CLEAR;
    slot_h   = GEV_BRIDGE_H + GEV_Z_CLEAR;
    entry_c  = 0.35; // Anti-elephant's-foot chamfer along underside slot edges

    scale(ARMOR_SCALE)
    difference() {
        gev_core_body_raw();

        // Recessed under-hull channel accepting the sponson bridge (~6.1 mm post-scale span)
        union() {
            translate([0, slot_yc, slot_h / 2 - 0.05])
                cube([20, slot_len, slot_h + 0.1], center = true);
            hull() {
                translate([0, slot_yc, -0.05])
                    cube([20, slot_len + 2 * entry_c, 0.1], center = true);
                translate([0, slot_yc, entry_c])
                    cube([20, slot_len, 0.02], center = true);
            }
        }
    }
}

// Split Front Sponsons: both intake sponsons joined by a flat bed-seated under-hull bridge
module gev_split_sponsons() {
    bridge_yc  = (GEV_BRIDGE_Y1 + GEV_BRIDGE_Y2) / 2;
    bridge_len = GEV_BRIDGE_Y2 - GEV_BRIDGE_Y1;
    chamfer    = 0.35; // Top lead-in bevel so the hull drops smoothly onto the bridge

    scale(ARMOR_SCALE)
    union() {
        // Left & right front sponsons with vertical inner clearance planes (zero undercut)
        difference() {
            union() {
                gev_side_nacelle(1, include_junction_cube = false);
                gev_side_nacelle(-1, include_junction_cube = false);
            }
            translate([0, 4.4, 5.0])
                cube([GEV_SPONSON_IN_X * 2, 16.0, 12.0], center = true);
        }

        // Solid flat-on-z=0 joining bridge spanning continuously between both sponsons
        hull() {
            translate([0, bridge_yc, (GEV_BRIDGE_H - chamfer) / 2])
                cube([16.8, bridge_len, GEV_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, GEV_BRIDGE_H - 0.01])
                cube([16.8, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    gev();
} else if (PART == "split_body") {
    gev_split_body();
} else if (PART == "split_sponsons") {
    gev_split_sponsons();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) gev_split_body();
    color(PREVIEW_GRAY) gev_split_sponsons();
} else if (PART == "exploded") {
    translate([0, 0, 8])
        color(PREVIEW_GOLD) gev_split_body();
    color(PREVIEW_GRAY) gev_split_sponsons();
} else if (PART == "print_plate") {
    translate([-15, 0, 0])
        color(PREVIEW_GOLD) gev_split_body();
    translate([15, 0, 0])
        color(PREVIEW_GRAY) gev_split_sponsons();
}
