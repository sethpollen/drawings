// Baseless GEV-PC — Hover Personnel Carrier (1/2 D2 M3-2, carries 3 Infantry, 1 AU)
// Wide, flat-deck armored LCAC-style hover-barge (~24.7 x 31.8 x 11.4 mm post-scale):
// forward armored bridge cab with recessed visor + light pintle defense autocannon (1/2),
// open armored central troop bay with sturdy side coaming rails & sloped rear boarding ramp
// (sized so an actual 11.5 x 11.5 mm infantry_bot can sit right inside to show loaded squads!),
// twin rear ducted lift-fans & stubby hover-rudders, and full-length gray hover-skirt pontoons.
//
// Two-color split mode (-D 'PART="..."'):
//   - "full"           : Original one-piece model (default)
//   - "split_body"     : Gold armored troop-barge hull + cab + gun + rear fans/rudders (z=0)
//   - "split_sponsons" : Gray full-length lateral hover-skirt pontoons + under-hull bridge (z=0)
//   - "assembled"      : Two-color assembled preview (gold body + gray sponsons)
//   - "exploded"       : Two-color exploded assembly preview
//   - "print_plate"    : Both split parts in print orientation on z=0

include <dimensions.scad>

$fn = 36;

PART = "full"; // "full" | "split_body" | "split_sponsons" | "assembled" | "exploded" | "print_plate"

// Split-assembly tolerances (pre-scale so post-scale is exact)
GEVPC_FIT_CLEAR    = 0.20 / ARMOR_SCALE;
GEVPC_Z_CLEAR      = 0.30 / ARMOR_SCALE;
GEVPC_BRIDGE_Y1    = -5.5;
GEVPC_BRIDGE_Y2    =  5.5;               // 11.0 mm wide flat under-hull bridge
GEVPC_BRIDGE_H     =  2.4;               // Sturdy bridge height on z=0 (~2.28 mm post-scale)
GEVPC_SPONSON_IN_X =  8.42;              // Inner flank clearance plane (deck hull max |x|=8.20)

module gevpc_side_pontoon(side = 1, include_junction = true) {
    // Full-length chunky LCAC hover-skirt side pontoon (x = 8.4..13.0, flat on z=0)
    hull() {
        translate([side * 10.6, -0.5, 0.5]) cube([4.0, 24.4, 1.0], center = true);
        translate([side * 10.8, -0.5, 2.8]) cube([4.6, 27.6, 2.4], center = true);
        translate([side * 10.6, -0.5, 5.0]) cube([3.8, 25.4, 1.2], center = true);
    }
    if (include_junction) {
        translate([side * 8.6, -0.5, 2.6])
            cube([3.6, 23.0, 3.0], center = true);
    }
    // Armored skirt bumper ribs along pontoon top
    for (iy = [-10.0 : 5.0 : 10.0]) {
        translate([side * 10.6, iy, 5.8])
            cube([3.0, 1.8, 0.8], center = true);
    }
}

module gevpc_rear_fan(side = 1) {
    // Twin rear ducted lift-fan nacelles + stubby outboard hover-rudders
    translate([side * 5.2, -11.4, 5.2]) {
        difference() {
            cylinder(h = 2.8, r1 = 3.1, r2 = 3.3);
            translate([0, 0, 0.9])
                cylinder(h = 2.3, r = 2.2);
        }
        cylinder(h = 2.2, r = 1.0);
        for (a = [0, 60, 120]) {
            rotate([0, 0, a])
                translate([0, 0, 1.5])
                    cube([4.4, 0.75, 1.4], center = true);
        }
    }
    // Stubby armored outboard hover-rudder fin
    hull() {
        translate([side * 7.2, -11.2, 6.2]) cube([2.0, 5.2, 2.2], center = true);
        translate([side * 7.2, -13.0, 9.6]) cube([1.8, 3.2, 1.4], center = true);
    }
}

module gevpc_core_body_raw() {
    union() {
        // 1. Broad Flat-Deck Hover-Barge Main Hull (max |x| = 8.20 mm, flat on z=0)
        hull() {
            // Flat hover-skirt lower hull plate
            translate([0,  0.4, 0.5]) cube([15.2, 28.6, 1.0], center = true);
            // Mid widest chine (|x| = 8.20 -> width 16.4 mm)
            translate([0,  0.6, 2.9]) cube([16.4, 31.8, 2.4], center = true);
            // Flat armored troop deck top at z = 5.4 mm
            translate([0,  0.2, 4.9]) cube([16.0, 29.6, 1.0], center = true);
        }

        // 2. Forward Armored Command Cab / Bridge (y = +7.4..+14.4)
        difference() {
            hull() {
                translate([0, 10.4, 6.2]) cube([15.4, 6.8, 1.8], center = true);
                translate([0, 10.8, 9.2]) cube([12.8, 5.2, 1.8], center = true);
            }
            // Crisp recessed armored windshield visor slit (+Y prow!)
            translate([0, 13.4, 8.2])
                cube([9.6, 2.0, 1.5], center = true);
        }
        // Center windshield armored mullion
        translate([0, 12.8, 8.2])
            cube([1.1, 1.4, 1.7], center = true);

        // Compact roof-mounted remote defense autocannon (1/2 light gun, right side of cab)
        translate([3.4, 10.8, 9.8]) {
            cylinder(h = 1.8, r1 = 2.0, r2 = 1.7, $fn = 16);
            translate([0, 1.4, 1.0])
                rotate([-90, 0, 0])
                    rotate([0, 0, 22.5])
                        cylinder(h = 4.6, r1 = 1.25, r2 = 1.15, $fn = 8);
        }
        // Low hatch cupola on left side of cab roof
        translate([-3.4, 10.4, 9.8])
            cylinder(h = 1.4, r1 = 1.9, r2 = 1.6, $fn = 18);

        // 3. Open Armored Troop Bay Side Coaming Walls (creates a ~12.8 x 14.4 mm clear cargo well!)
        //    Big enough for an actual infantry_bot (11.5 x 11.5 mm footprint) to ride visibly inside!
        for (side = [-1, 1]) {
            hull() {
                translate([side * 7.35, -0.4, 6.2]) cube([1.7, 14.6, 1.8], center = true);
                translate([side * 7.40, -0.4, 7.6]) cube([1.6, 13.8, 1.2], center = true);
            }
        }
        // Subtle low non-slip floor deck ribs inside troop bay (z = 5.4..5.85)
        for (iy = [-4.2, -0.4, 3.4]) {
            translate([0, iy, 5.6])
                cube([11.4, 1.0, 0.5], center = true);
        }

        // Sloped armored rear infantry boarding ramp between the twin rear fans
        hull() {
            translate([0, -9.2, 5.8])  cube([4.4, 3.2, 1.2], center = true);
            translate([0, -14.2, 4.6]) cube([4.4, 2.0, 1.4], center = true);
        }

        // 4. Twin Rear Ducted Lift-Fans & Stubby Rudders
        gevpc_rear_fan(-1);
        gevpc_rear_fan(1);
    }
}

module gev_pc() {
    scale(ARMOR_SCALE)
    union() {
        gevpc_core_body_raw();
        gevpc_side_pontoon(1, include_junction = true);
        gevpc_side_pontoon(-1, include_junction = true);
    }
}

module gevpc_split_body() {
    slot_yc  = (GEVPC_BRIDGE_Y1 + GEVPC_BRIDGE_Y2) / 2;
    slot_len = (GEVPC_BRIDGE_Y2 - GEVPC_BRIDGE_Y1) + 2 * GEVPC_FIT_CLEAR;
    slot_h   = GEVPC_BRIDGE_H + GEVPC_Z_CLEAR;
    entry_c  = 0.35;

    scale(ARMOR_SCALE)
    difference() {
        gevpc_core_body_raw();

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

module gevpc_split_sponsons() {
    bridge_yc  = (GEVPC_BRIDGE_Y1 + GEVPC_BRIDGE_Y2) / 2;
    bridge_len = GEVPC_BRIDGE_Y2 - GEVPC_BRIDGE_Y1;
    chamfer    = 0.35;

    scale(ARMOR_SCALE)
    union() {
        difference() {
            union() {
                gevpc_side_pontoon(1, include_junction = false);
                gevpc_side_pontoon(-1, include_junction = false);
            }
            translate([0, -0.5, 4.0])
                cube([GEVPC_SPONSON_IN_X * 2, 30.0, 10.0], center = true);
        }

        hull() {
            translate([0, bridge_yc, (GEVPC_BRIDGE_H - chamfer) / 2])
                cube([21.6, bridge_len, GEVPC_BRIDGE_H - chamfer], center = true);
            translate([0, bridge_yc, GEVPC_BRIDGE_H - 0.01])
                cube([21.6, bridge_len - 2 * chamfer, 0.02], center = true);
        }
    }
}

// --- Scene Dispatcher ---
if (PART == "full") {
    gev_pc();
} else if (PART == "split_body") {
    gevpc_split_body();
} else if (PART == "split_sponsons") {
    gevpc_split_sponsons();
} else if (PART == "assembled") {
    color(PREVIEW_GOLD) gevpc_split_body();
    color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "exploded") {
    translate([0, 0, 9])
        color(PREVIEW_GOLD) gevpc_split_body();
    color(PREVIEW_GRAY) gevpc_split_sponsons();
} else if (PART == "print_plate") {
    translate([-16, 0, 0])
        color(PREVIEW_GOLD) gevpc_split_body();
    translate([16, 0, 0])
        color(PREVIEW_GRAY) gevpc_split_sponsons();
}
